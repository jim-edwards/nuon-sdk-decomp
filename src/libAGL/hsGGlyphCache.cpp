// hsGGlyphCache: glyph strikes (a font's glyphs at one size and style,
// with their metrics, images and paths from the scaler context) and the
// global cache that keeps the strikes no one holds, purging the oldest.

#include "hsGGlyphCache.h"
#include "hsGAttribute.h"
#include "hsExceptions.h"
#include <stdio.h>

// The glyphs of a 16-bit strike, looked up by character code
class hsG16BitLookup {
	hsTAppender<hsGGlyph>	fGlyphs;
	hsTArray<hsGGlyph*>	fLookup;
	hsGScalerContext*	fContext;
public:
				hsG16BitLookup(hsGScalerContext* context) : fContext(context) {}

	hsGGlyph*	Lookup(UInt16 charCode);
	void		PurgeImageData();
};

hsGGlyph* hsG16BitLookup::Lookup(UInt16 charCode)
{
	int	count = fLookup.Count();

	if (count) {
		hsGGlyph**	array = fLookup.FirstIter();

		for (int i = 0; i < count; i++)
			if (array[i]->fCharCode == charCode)
				return array[i];
	}

	hsGGlyph*	glyph = fGlyphs.PushTail();

	fLookup.Append(glyph);
	glyph->fCharCode = charCode;
	glyph->fImage = nil;
	fContext->GetMetrics(glyph);
	return glyph;
}

void hsG16BitLookup::PurgeImageData()
{
	int	count = fLookup.Count();
	hsGGlyph**	array = fLookup.FirstIter();

	for (int i = 0; i < count; i++)
		array[i]->fImage = nil;
}

// A strike's glyph paths, by character code
class hsGPathCache {
	struct Rec {
		UInt16	fCharCode;
		hsPath*	fPath;
	};
	hsTAppender<Rec>	fList;
public:
			~hsGPathCache();

	hsPath*	Find(UInt16 charCode);
	void	Add(UInt16 charCode, hsPath* path);
};

hsGPathCache::~hsGPathCache()
{
	hsTAppenderIterator<Rec>	iter(&fList);
	Rec*	rec;

	while ((rec = iter.Next()) != nil)
		delete rec->fPath;
}

hsPath* hsGPathCache::Find(UInt16 charCode)
{
	hsTAppenderIterator<Rec>	iter(&fList);
	Rec*	rec;

	while ((rec = iter.Next()) != nil)
		if (rec->fCharCode == charCode)
			return rec->fPath;
	return nil;
}

void hsGPathCache::Add(UInt16 charCode, hsPath* path)
{
	Rec*	rec = fList.PushTail();

	rec->fCharCode = charCode;
	rec->fPath = path;
}

// The strikes that only the cache holds, most recently released first
class hsGGlyphCache {
public:
	int					fCount;
	hsGGlyphStrike*		fHead;
	int					fMaxSize;
	int					fSize;		// of the strikes' images

	static hsGGlyphCache*	gCache;

						hsGGlyphCache() : fCount(0), fHead(nil), fMaxSize(0x19000), fSize(0) {}
	virtual				~hsGGlyphCache();

	void				AddStrike(hsGGlyphStrike* strike)
						{
							if (fCount >= 128)
								this->Purge();
							strike->fNext = fHead;
							if (fHead)
								fHead->fPrev = strike;
							fHead = strike;
							fCount += 1;
						}
	void				RemoveStrike(hsGGlyphStrike* strike)
						{
							if (strike->fPrev)
								strike->fPrev->fNext = strike->fNext;
							else
								fHead = strike->fNext;
							if (strike->fNext) {
								strike->fNext->fPrev = strike->fPrev;
								strike->fNext = nil;
							}
							strike->fPrev = nil;
							fCount -= 1;
						}
	hsGGlyphStrike*		FindStrike(hsConstDescriptor desc)
						{
							for (hsGGlyphStrike* strike = fHead; strike; strike = strike->fNext)
								if (hsDescriptor_Equal(strike->fDesc, desc))
									return strike;
							return nil;
						}
	hsBool				Purge();

	static hsGGlyphCache*	GetGlobalCache()
						{
							if (gCache == nil)
								gCache = new hsGGlyphCache;
							return gCache;
						}
	static void			Kill();
	static hsBool		DoNewHandler();
};

hsGGlyphCache* hsGGlyphCache::gCache = nil;

hsGGlyphCache::~hsGGlyphCache()
{
	hsGGlyphStrike*	strike = fHead;

	while (strike) {
		hsGGlyphStrike*	next = strike->fNext;

		delete strike;
		strike = next;
	}
}

// Delete the unused strikes, oldest first
hsBool hsGGlyphCache::Purge()
{
	hsGGlyphStrike*	strike = fHead;

	if (strike == nil)
		return false;
	while (strike->fNext)
		strike = strike->fNext;

	hsBool	purged = false;

	while (strike) {
		hsGGlyphStrike*	prev = strike->fPrev;

		if (strike->RefCnt() == 1) {
			this->RemoveStrike(strike);
			delete strike;
			purged = true;
		}
		strike = prev;
	}
	return purged;
}

void hsGGlyphCache::Kill()
{
	if (gCache) {
		delete gCache;
		gCache = nil;
	}
}

hsBool hsGGlyphCache::DoNewHandler()
{
	return gCache != nil && gCache->Purge();
}

int GetMaxGlyphCacheSize()
{
	return hsGGlyphCache::GetGlobalCache()->fMaxSize;
}

void SetMaxGlyphCacheSize(int size)
{
	hsGGlyphCache::GetGlobalCache()->fMaxSize = size;
}

// The image memory to allocate at a time: a unit square under the
// strike's matrix, eight times over
static UInt32 EstimateChunkSize(const hsGScalerRecord* record)
{
	hsFixedRect		r;
	hsFixedPoint	quad[4];
	hsIntRect		ir;

	r.Set(0, 0, hsFixed1, hsFixed1);
	r.ToQuad(quad);
	record->fMatrix.MapPoints(4, quad, quad);
	r.Set(4, quad);
	r.RoundOut(&ir);

	UInt32	size = ir.Width() * ir.Height() << 3;

	if ((record->fAttrFlags & hsGAttribute::kAntiAlias) == 0)
		size >>= 3;
	if (size < 256)
		size = 256;
	else if (size > 4096)
		size = 4096;
	return size;
}

void hsGGlyphStrike::LoadScaler()
{
	hsGFontScaler::CreateContextProc	proc;

	proc = *(hsGFontScaler::CreateContextProc*)hsDescriptor_Find(fDesc, kScalerProc_FontScalerDesc, nil, nil);
	hsThrowIfNilParam(proc);
	fScalerContext = proc(fDesc);
	hsThrowIfNilParam(fScalerContext);
}

hsGGlyphStrike::hsGGlyphStrike(hsConstDescriptor desc) : fNext(nil), fPrev(nil), fNeedToPurge(false),
								fImageData(4096), fPathCache(nil)
{
	fDesc = hsDescriptor_Copy(desc);
	this->LoadScaler();
	fDoesKerning = fScalerContext->DoesKerning();
	fScalerContext->GetLineHeight(&fAscent, &fDescent, &fBaseline);

	const hsGScalerRecord*	record = (const hsGScalerRecord*)hsDescriptor_Find(desc, kRecord_FontScalerDesc, nil, nil);

	fImageData.SetChunkSize(EstimateChunkSize(record));
	fMaskType = fScalerContext->GetMaskType();
	fTextEncoding = record->fTextEncoding;
	if (record->fTextEncoding) {
		fCacheIs16Bit = true;
		fCache.f16Bit = new hsG16BitLookup(fScalerContext);
	} else {
		fCacheIs16Bit = false;
		fCache.f8Bit = new hsGGlyph[256];

		hsGGlyph*	glyph = fCache.f8Bit;
		hsGGlyph*	stop = glyph + 256;

		do {
			glyph->fCharCode = kSentinelCharCode;
			glyph->fWidth = 0;
		} while (++glyph < stop);
	}
}

hsGGlyphStrike::~hsGGlyphStrike()
{
	delete fPathCache;
	if (fCacheIs16Bit)
		delete fCache.f16Bit;
	else
		delete[] fCache.f8Bit;
	hsDescriptor_Delete(fDesc);
	delete fScalerContext;
}

void hsGGlyphStrike::UnRef()
{
	this->hsRefCnt::UnRef();
	if (this->RefCnt() == 1) {
		hsGGlyphCache::GetGlobalCache()->AddStrike(this);
		if (fNeedToPurge)
			hsGGlyphCache::DoNewHandler();
	}
}

UInt32 hsGGlyphStrike::GlyphImageSize(const hsGGlyph* glyph) const
{
	UInt32	size = glyph->fHeight * glyph->fRowBytes;

	if (fMaskType == hsGMask::kA3D_MaskType)
		size *= 3;

	hsGGlyphCache*	cache = hsGGlyphCache::GetGlobalCache();

	cache->fSize += size;
	if (cache->fSize > cache->fMaxSize) {
		printf("glyph cache exceeded %xH bytes with %d elements\n", cache->fSize, cache->fCount);
		fflush(stdout);
	}
	return size;
}

hsGGlyph* hsGGlyphStrike::Get16BitMetrics(UInt16 charCode)
{
	return fCache.f16Bit->Lookup(charCode);
}

// The glyphs are copied a long at a time, eight longs each
void hsGGlyphStrike::GetMetrics(UInt32 count, const UInt16 charCodes[], hsGGlyph glyphs[])
{
	UInt32*			dst = (UInt32*)glyphs;
	const UInt32*	src;
	UInt32			i;

	if (fCacheIs16Bit)
		for (i = 0; i < count; i++) {
			src = (const UInt32*)fCache.f16Bit->Lookup(charCodes[i]);
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
		}
	else
		for (i = 0; i < count; i++) {
			UInt16		charCode = charCodes[i];
			hsGGlyph*	entry = &fCache.f8Bit[charCode];

			this->Assure8BitEntry(entry, charCode);
			src = (const UInt32*)entry;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
			*dst++ = *src++;
		}
}

const void* hsGGlyphStrike::GetImage(hsGGlyph* glyph)
{
	if (glyph->fWidth != 0 && glyph->fImage == nil) {
		void*	image;

		try {
			image = fImageData.SoftAllocate(this->GlyphImageSize(glyph));
			if (image)
				fScalerContext->GetImage(glyph, image);
		} catch (...) {
			image = nil;
			fNeedToPurge = true;
		}
		glyph->fImage = image;
	}
	return glyph->fImage;
}

const hsPath* hsGGlyphStrike::GetPath(const hsGGlyph* glyph)
{
	if (fPathCache == nil)
		fPathCache = new hsGPathCache;

	hsPath*	path = fPathCache->Find(glyph->fCharCode);

	if (path == nil) {
		path = new hsPath;
		try {
			fScalerContext->GetPath(glyph, path);
		} catch (...) {
			path->Reset();
		}
		fPathCache->Add(glyph->fCharCode, path);
	}
	return path;
}

void hsGGlyphStrike::GetLineHeight(hsFixedPoint* ascent, hsFixedPoint* descent, hsFixedPoint* baseline)
{
	if (ascent)
		*ascent = fAscent;
	if (descent)
		*descent = fDescent;
	if (baseline)
		*baseline = fBaseline;
}

void hsGGlyphStrike::KernGlyphs(UInt32 count, const UInt16 charCodes[], hsGGlyph glyphs[], hsFixedPoint positions[])
{
	fScalerContext->KernGlyphs(count, charCodes, glyphs, positions);
}

hsGGlyphStrike* hsGGlyphStrike::RefStrike(hsConstDescriptor desc)
{
	hsGGlyphCache*	cache = hsGGlyphCache::GetGlobalCache();
	hsGGlyphStrike*	strike = cache->FindStrike(desc);

	if (strike)
		cache->RemoveStrike(strike);
	else
		strike = new hsGGlyphStrike(desc);
	strike->Ref();
	return strike;
}

void hsGGlyphStrike::KillGlyphCache()
{
	hsGGlyphCache::Kill();
}

void hsGGlyphStrike::PurgeImageData()
{
	if (this->RefCnt() > 1)
		hsGGlyphCache::DoNewHandler();
	fImageData.Reset();
	if (fCacheIs16Bit)
		fCache.f16Bit->PurgeImageData();
	else {
		hsGGlyph*	glyph = fCache.f8Bit;

		for (int i = 0; i < 256; i++)
			glyph[i].fImage = nil;
	}
	delete fScalerContext;
	this->LoadScaler();
}
