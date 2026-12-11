// hsGSBitContext: draws glyphs from an sfnt font's embedded bitmaps. It
// picks the strike whose size is nearest the requested one, finds each
// glyph through the 'bloc' (or 'EBLC') index subtables, reads its metrics
// and image from 'bdat' (or 'EBDT'), and maps the image through the matrix
// from the strike's size to the requested one, filtering it when the
// context draws anti-aliased.

#include "hsGSBitContext.h"
#include "hsGBilerp.h"
#include "hsGAttribute.h"
#include "hsTemplates.h"
#include "hsExceptions.h"
#include <string.h>


//	The pixels per em of the requested size and matrix, and the matrix
//	itself scaled by the size
static int ComputePPEM(hsScalar textSize, const hsFixedMatrix& matrix, hsFixedMatrix* result)
{
	hsFixedMatrix	size;

	size.SetScale(textSize, textSize, 0, 0);
	result->SetConcat(&matrix, &size);
	hsFixed	ppem = hsMaximum(hsMagnitude32(result->fMap[0][0], result->fMap[0][1]),
							 hsMagnitude32(result->fMap[1][0], result->fMap[1][1]));

	return hsFixedRound(ppem);
}

static const hsSfntBLOCEntry* FindBLOCEntry(const hsSfntBLOCHead* head, int ppem)
{
	const hsSfntBLOCEntry*	entry = (const hsSfntBLOCEntry*)(head + 1);
	int						count = head->numSizes;
	int						bestIndex = -1;
	int						bestDiff = 0x7FFF;

	for (int i = 0; i < count; i++) {
		int	diff = ppem - entry[i].ppemY;

		diff = diff < 0 ? -diff : diff;
		if (diff <= bestDiff) {
			bestDiff = diff;
			bestIndex = i;
		}
	}
	return &entry[bestIndex];
}

//	Apple's table, or else OpenType's
static inline UInt32 FindEitherTable(hsGSfntFont* font, UInt32 tag, UInt32 otherTag)
{
	UInt32	offset = font->FindTableOffset(tag);

	if (offset == 0)
		offset = font->FindTableOffset(otherTag);
	return offset;
}

hsGSBitContext::hsGSBitContext(hsConstDescriptor desc, hsBool unused) : hsGScalerContext(desc)
{
	fFont = (hsGSfntFont*)hsGFont::Find(fScalerRecord.fFontID);

	hsGFontAccess	access(fFont);

	fBLOCOffset = FindEitherTable(fFont, kBLocFontTableTag, kEBLCFontTableTag);
	fBDATOffset = FindEitherTable(fFont, kBDatFontTableTag, kBDATFontTableTag);

	hsFixedMatrix	ppemMatrix;
	int				ppem = ComputePPEM(fScalerRecord.fTextSize, fScalerRecord.fMatrix, &ppemMatrix);

	fUnitsPerEm = 0;
	if (fScalerRecord.fAttrFlags & hsGAttribute::kLinearMetricsText) {
		hsSfntHeadTable	head;
		hsSfntHheaTable	hhea;

		if (fFont->FindTable(kHheaFontTableTag, &hhea) && fFont->FindTable(kHeadFontTableTag, &head)) {
			fUnitsPerEm = head.upem;
			fNumLongMetrics = hhea.numLongMetrics;
		}
	}

	UInt32	size = fFont->FindTableSize(kBLocFontTableTag);

	if (size == 0)
		size = fFont->FindTableSize(kEBLCFontTableTag);

	static UInt32*	data = nil;
	static UInt32	dataNumUInt32s = 0;

	if (data == nil) {
		dataNumUInt32s = (size + 3) >> 2;
		data = new UInt32[dataNumUInt32s];
	} else if (dataNumUInt32s < (size + 3) >> 2) {
		delete data;
		dataNumUInt32s = (size + 3) >> 2;
		data = new UInt32[dataNumUInt32s];
	}
	fFont->GetChunk(fBLOCOffset, size, data);

	const hsSfntBLOCEntry*	entry = FindBLOCEntry((const hsSfntBLOCHead*)data, ppem);

	fEntry.offsetSubTable = entry->offsetSubTable;
	fEntry.lengthSubTable = entry->lengthSubTable;
	fEntry.countSubTables = entry->countSubTables;
	fEntry.horiMetric = entry->horiMetric;
	fEntry.vertMetric = entry->vertMetric;
	fEntry.startGlyph = entry->startGlyph;
	fEntry.endGlyph = entry->endGlyph;
	fEntry.ppemX = entry->ppemX;
	fEntry.ppemY = entry->ppemY;
	fEntry.bitDepth = entry->bitDepth;
	fEntry.flags = entry->flags;

	int				ppemX = fEntry.ppemX;
	int				ppemY = fEntry.ppemY;
	hsFixed			scale = hsFixDiv(hsFixed1, hsIntToFixed(ppemX));	// (unused, but computed)
	hsFixedMatrix	strike;

	strike.SetScale(hsFixDiv(hsFixed1, hsIntToFixed(ppemX)), hsFixDiv(hsFixed1, hsIntToFixed(ppemY)), 0, 0);
	fMatrix.SetConcat(&ppemMatrix, &strike);

	if (fScalerRecord.fAttrFlags & hsGAttribute::kAntiAlias)
		fMaskType = hsGMask::kAlpha_MaskType;
	else
		fMaskType = hsGMask::kBW_MaskType;
}

/////////////////////////////////////////////////////////////////////////////

struct SbitGlyphInfo {
	UInt32			offset;			// in 'bdat'
	UInt32			imageFormat;
	UInt32			size;
	UInt32			hasMetric;		// the index (format 2 or 5) holds the metrics
	UInt32			firstGlyph;
	hsSfntBigMetric	metric;
};

static const hsSfntBLOCIndex::GlyphOffsetPair* FindGlyphOffsetPair(unsigned count,
										const hsSfntBLOCIndex::GlyphOffsetPair* pairs, unsigned glyphID)
{
	for (unsigned i = 0; i < count; i++, pairs++) {
		if (pairs->glyphID > glyphID)
			break;
		if (pairs->glyphID == glyphID)
			return pairs;
	}
	return nil;
}

static inline hsBool SupportedImageFormat(unsigned format)
{
	switch (format) {
	case 1:
	case 2:
	case 5:
	case 6:
	case 7:
		return true;
	default:
		return false;
	}
}

static hsBool FindGlyphInfo(hsGSfntFont* font, unsigned glyphID, UInt32 blocOffset,
							const hsSfntBLOCEntry& entry, SbitGlyphInfo* info)
{
	const hsSfntBLOCSubTable*	sub = (const hsSfntBLOCSubTable*)font->GetChunk(blocOffset + entry.offsetSubTable,
																			entry.lengthSubTable);
	const hsSfntBLOCSubTable*	stop = (const hsSfntBLOCSubTable*)((const char*)sub + entry.lengthSubTable);

	for (; sub < stop; sub++) {
		if (glyphID < sub->firstGlyph || glyphID > sub->lastGlyph)
			continue;

		const hsSfntBLOCIndex*	index = (const hsSfntBLOCIndex*)((const char*)sub + sub->offsetToIndex);
		unsigned				firstGlyph = sub->firstGlyph;

		switch (index->arrayFormat) {
		case 1: {
			const UInt32*	offsets = index->format1() + (glyphID - firstGlyph);

			info->offset = offsets[0];
			info->size = offsets[1] - info->offset;
			info->hasMetric = false;
			break;
		}
		case 2:
			info->offset = 0;
			info->size = index->format2ImageSize();
			info->hasMetric = true;
			info->firstGlyph = firstGlyph;
			info->metric = index->format2Metric();
			break;
		case 3: {
			const UInt16*	offsets = index->format3() + (glyphID - firstGlyph);

			info->offset = offsets[0];
			info->size = offsets[1] - info->offset;
			info->hasMetric = false;
			break;
		}
		case 4: {
			const hsSfntBLOCIndex::GlyphOffsetPair*	pair = FindGlyphOffsetPair(index->format4Count(),
																				index->format4Pairs(), glyphID);
			if (pair == nil)
				return false;
			info->offset = pair[0].offset;
			info->size = pair[1].offset - info->offset;
			info->hasMetric = false;
			break;
		}
		case 5: {
			const hsSfntBLOCIndex::GlyphOffsetPair*	pair = FindGlyphOffsetPair(index->format5Count(),
																				index->format5Pairs(), glyphID);
			if (pair == nil)
				return false;
			info->offset = pair->offset;
			info->size = index->format5ImageSize();
			info->hasMetric = true;
			info->firstGlyph = firstGlyph;
			info->metric = index->format5Metric();
			break;
		}
		}
		info->offset += index->bdatOffset;
		info->imageFormat = index->imageFormat;
		return SupportedImageFormat(info->imageFormat);
	}
	return false;
}

//	Small and big metrics start alike: height, width, x and y bearing and
//	advance
static inline void SetGlyphMetric(hsGGlyph* glyph, const hsSfntSmallMetric* metric)
{
	glyph->fWidth = metric->width;
	glyph->fHeight = metric->height;
	glyph->fAdvance.fX = hsIntToFixed(metric->advance);
	glyph->fAdvance.fY = 0;
	glyph->fTopLeft.fX = hsIntToFixed(metric->sbX);
	glyph->fTopLeft.fY = -hsIntToFixed(metric->sbY);
}

static void LoadGlyphMetrics(hsGSfntFont* font, hsGGlyph* glyph, UInt32 blocOffset,
							 const hsSfntBLOCEntry& entry, UInt32 bdatOffset, SbitGlyphInfo* info)
{
	if (FindGlyphInfo(font, glyph->fGlyphID, blocOffset, entry, info) == false) {
		glyph->fWidth = glyph->fHeight = 0;
		glyph->fAdvance.fX = 0;
		glyph->fAdvance.fY = 0;
	} else if (info->hasMetric) {
		SetGlyphMetric(glyph, (const hsSfntSmallMetric*)&info->metric);
	} else {
		static UInt32*	data = nil;
		static UInt32	dataNumUInt32s = 0;

		if (data == nil) {
			dataNumUInt32s = (info->size + 3) >> 2;
			data = new UInt32[dataNumUInt32s];
		} else if (dataNumUInt32s < (info->size + 3) >> 2) {
			delete data;
			dataNumUInt32s = (info->size + 3) >> 2;
			data = new UInt32[dataNumUInt32s];
		}
		font->GetChunk(bdatOffset + info->offset, info->size, data);

		switch (info->imageFormat) {
		case 1:
		case 2:
		case 6:
		case 7:
			SetGlyphMetric(glyph, (const hsSfntSmallMetric*)data);
			break;
		}
	}
}

static void TransformMetrics(hsGGlyph* glyph, const hsFixedMatrix& matrix, hsGMask::Type maskType)
{
	if (matrix.GetType() & (kScaleMatrixType | kRotateMatrixType)) {
		hsFixedPoint	advance = glyph->fAdvance;

		matrix.MapVectors(1, &advance, &advance);
		glyph->fAdvance = advance;

		hsFixedRect	r;

		r.fLeft = glyph->fTopLeft.fX;
		r.fTop = glyph->fTopLeft.fY;
		r.fRight = r.fLeft + hsIntToFixed(glyph->fWidth);
		r.fBottom = r.fTop + hsIntToFixed(glyph->fHeight);
		matrix.MapRect(&r, &r);
		glyph->fTopLeft.fX = r.fLeft;
		glyph->fTopLeft.fY = r.fTop;
		glyph->fWidth = hsFixedRound(r.fRight - r.fLeft);
		glyph->fHeight = hsFixedRound(r.fBottom - r.fTop);
	}
}

hsGSBitContext::~hsGSBitContext()
{
}

void hsGSBitContext::GenerateMetrics(hsGGlyph* glyph)
{
	hsGFontAccess	access(fFont);

	try {
		SbitGlyphInfo	info;

		glyph->fGlyphID = fFont->Char2Glyph(glyph->fCharCode, fScalerRecord.fTextEncoding);
		LoadGlyphMetrics(fFont, glyph, fBLOCOffset, fEntry, fBDATOffset, &info);
		TransformMetrics(glyph, fMatrix, fMaskType);
		if (fMaskType == hsGMask::kAlpha_MaskType)
			glyph->fRowBytes = glyph->fWidth;
		else
			glyph->fRowBytes = (glyph->fWidth + 7) >> 3;
	} catch (...) {
		glyph->fWidth = glyph->fHeight = 0;
		glyph->fAdvance.fX = 0;
		glyph->fAdvance.fY = 0;
	}
}

//	Bit-aligned images (formats 2, 5 and 7) into byte-aligned rows
static void Load_BW_Bit_Image(int width, int height, const UInt8* src, UInt8* dst, int dstRowBytes)
{
	int			bitOffset = 0;
	unsigned	loMask = 0;
	unsigned	i;
	int			byteCount = width & ~7;

	while (height--) {
		unsigned	hiMask = 0xFF << bitOffset;
		int			loShift = 8 - bitOffset;

		loMask = ~loMask;	// (the original's: flips every row)
		for (i = 0; i < byteCount; i++) {
			dst[i] = ((src[0] << bitOffset) & hiMask) | ((src[1] >> loShift) & loMask);
			src++;
		}
		if (width & 7) {
			dst[byteCount] = src[0] & (0xFF << (-width & 7));
			src += 2;
		}
		bitOffset = (bitOffset + (width & 7)) & 7;
		dst += dstRowBytes;
	}
}

static void Load_BW_Byte_Image(int width, int height, const UInt8* src, UInt8* dst, unsigned dstRowBytes)
{
	UInt8	lastMask = 0xFF << (-width & 7);
	int		byteCount = width >> 3;

	while (height--) {
		unsigned	i;

		for (i = 0; i < byteCount; i++)
			dst[i] = *src++;
		if (width & 7)
			dst[byteCount] = *src++ & lastMask;
		dst += dstRowBytes;
	}
}

static void LoadGlyphImage(hsGSfntFont* font, const hsGGlyph& glyph, const SbitGlyphInfo& info,
						   UInt32 bdatOffset, UInt8* dst)
{
	const UInt8*	data = (const UInt8*)font->GetChunk(bdatOffset + info.offset, info.size);
	int				bitAligned;

	switch (info.imageFormat) {
	case 1:
	case 2:
		data += hsSfntSmallMetric::kSizeOf;
		bitAligned = info.imageFormat - 1;
		break;
	case 5:
		bitAligned = 1;
		break;
	case 6:
	case 7:
		data += sizeof(hsSfntBigMetric);
		bitAligned = info.imageFormat - 6;
		break;
	default:
		hsThrowString("unsupported bdat format");
	}

	int	rowBytes = (glyph.fWidth + 7) >> 3;

	if (bitAligned)
		Load_BW_Bit_Image(glyph.fWidth, glyph.fHeight, data, dst, rowBytes);
	else
		Load_BW_Byte_Image(glyph.fWidth, glyph.fHeight, data, dst, rowBytes);
}

//	Maps the strike's image (srcGlyph's, in src) through the matrix into
//	dstGlyph's, point-sampled or filtered
static void TransformImage(const hsGGlyph& dstGlyph, const hsGGlyph& srcGlyph, const hsFixedMatrix& matrix,
						   const UInt8* src, UInt8* dst, hsBool srcIsAlpha, hsBool filter)
{
	unsigned	srcWidth = srcGlyph.fWidth;
	unsigned	srcHeight = srcGlyph.fHeight;
	UInt32		srcRowBytes;

	if (srcIsAlpha)
		srcRowBytes = srcGlyph.fWidth;
	else
		srcRowBytes = (srcGlyph.fWidth + 7) >> 3;

	hsFixedMatrix	m, inverse;
	hsFixedRect		r;
	hsFixedPoint	start;

	m.SetTranslate(srcGlyph.fTopLeft.fX, srcGlyph.fTopLeft.fY);
	m.SetConcat(&matrix, &m);
	m.Invert(&inverse);
	r.Set(0, 0, hsIntToFixed(srcWidth), hsIntToFixed(srcHeight));
	m.MapRect(&r, &r);
	start.Set(r.fLeft, r.fTop);
	inverse.MapPoints(1, &start, &start);

	hsFixed	dx = inverse.fMap[0][0];
	hsFixed	dy = inverse.fMap[1][0];
	hsFixed	rowDX = inverse.fMap[0][1];
	hsFixed	rowDY = inverse.fMap[1][1];
	hsFixed	startX = start.fX;
	hsFixed	startY = start.fY;

	if (filter == false) {
		startX += 0x8000;
		startY += 0x8000;
	}

	for (int y = 0; y < dstGlyph.fHeight; y++) {
		hsFixed	fx = startX;
		hsFixed	fy = startY;

		for (int x = 0; x < dstGlyph.fWidth; x++) {
			int	ix = fx >> 16;
			int	iy = fy >> 16;

			if (srcIsAlpha) {
				if ((unsigned)ix < srcWidth && (unsigned)iy < srcHeight) {
					if (filter == false)
						dst[x] = src[iy * srcRowBytes + ix];
					else {
						int				nextX = x + 1 < srcWidth;
						const UInt8*	p10 = &src[iy * srcRowBytes + ix];
						const UInt8*	p11 = p10 + nextX;
						const UInt8*	p00 = p10;
						const UInt8*	p01 = p11;

						if (iy + 1 < srcHeight) {
							p10 += srcRowBytes;
							p11 = p10 + nextX;
						}
						dst[x] = hsBILERP(*p00, *p01, *p10, *p11, hsGetFixedBilerpFactors(fx, fy));
					}
				} else
					dst[x] = 0;
			} else if ((unsigned)ix < srcWidth && (unsigned)iy < srcHeight) {
				int	bit = (src[iy * srcRowBytes + (ix >> 3)] >> (7 - (ix & 7))) & 1;

				dst[x >> 3] |= bit << (7 - (x & 7));
			}
			fx += dx;
			fy += dy;
		}
		startX += rowDX;
		startY += rowDY;
		dst += dstGlyph.fRowBytes;
	}
}

//	One byte (0 or 0xFF) for each of the top count bits
static inline void ExpandBits(unsigned bits, UInt8* dst, int count)
{
	for (int i = 0; i < count; i++) {
		dst[i] = (bits & 0x80) ? 0xFF : 0;
		bits <<= 1;
	}
}

static void ExpandBW2AA(const UInt8* src, int width, int height, UInt8* dst)
{
	int		byteCount = width >> 3;
	int		lastBits = width & 7;
	UInt8	lastMask = 0xFF << (8 - lastBits);
	int		i;

	while (height--) {
		for (i = 0; i < byteCount; i++) {
			ExpandBits(*src++, dst, 8);
			dst += 8;
		}
		if (lastBits) {
			unsigned	bits = *src++;

			ExpandBits(bits & lastMask, dst, lastBits);
			dst += lastBits;
		}
	}
}

void hsGSBitContext::GenerateImage(const hsGGlyph* glyph, void* buffer)
{
	hsGFontAccess	access(fFont);
	hsGGlyph		g;
	SbitGlyphInfo	info;

	g.fGlyphID = glyph->fGlyphID;
	LoadGlyphMetrics(fFont, &g, fBLOCOffset, fEntry, fBDATOffset, &info);
	if (fMaskType == hsGMask::kAlpha_MaskType)
		g.fRowBytes = g.fWidth;
	else
		g.fRowBytes = (g.fWidth + 7) >> 3;

	UInt32				srcSize = g.fHeight * g.fRowBytes;
	hsTempArray<UInt8>	storage(srcSize + g.fHeight * g.fWidth + 1000);
	UInt8*				src = storage;
	UInt8*				expanded = src + srcSize;

	LoadGlyphImage(fFont, g, info, fBDATOffset, src);
	if (fMaskType == hsGMask::kAlpha_MaskType) {
		ExpandBW2AA(src, g.fWidth, g.fHeight, expanded);
		src = expanded;
	} else
		memset(buffer, 0, glyph->fHeight * glyph->fRowBytes);
	TransformImage(*glyph, g, fMatrix, src, (UInt8*)buffer, fMaskType == hsGMask::kAlpha_MaskType, true);
}

void hsGSBitContext::GeneratePath(const hsGGlyph* glyph, hsPath* path)
{
	hsFixedRect	r;

	r.fLeft = glyph->fTopLeft.fX;
	r.fTop = glyph->fTopLeft.fY;
	r.fRight = r.fLeft + hsIntToFixed(glyph->fWidth);
	r.fBottom = r.fTop + hsIntToFixed(glyph->fHeight);
	path->AddRect(&r);
	path->Transform(&fMatrix);
}

void hsGSBitContext::GenerateLineHeight(hsFixedPoint* ascent, hsFixedPoint* descent, hsFixedPoint* baseline)
{
	hsFixedPoint	pts[3];

	pts[0].Set(0, -hsIntToFixed(fEntry.horiMetric.ascent));
	pts[1].Set(0, -hsIntToFixed(fEntry.horiMetric.descent));
	pts[2].Set(hsFixed1, 0);
	fMatrix.MapVectors(3, pts, pts);
	if (ascent)
		*ascent = pts[0];
	if (descent)
		*descent = pts[1];
	if (baseline) {
		hsScalar	length = hsMagnitude32(pts[2].fX, pts[2].fY);

		baseline->Set(hsFixDiv(pts[2].fX, length), hsFixDiv(pts[2].fY, length));
	}
}
