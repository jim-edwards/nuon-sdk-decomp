// hsGScalerContextT2K: draws outline fonts through T2K. A T2KEntry opens a
// font for T2K (from the font's chunks, or from a copy read into memory)
// and the cache shares one between the contexts of a font and boldness;
// the context sets T2K's transformation from its matrix and text size and
// renders each glyph's metrics, image or outline. Its LCD masks are three
// times wider, filtered here from T2K's grey scale.

#pragma implementation

#include "hsGScalerContextT2K.h"
#include "hsGFont_Internal.h"
#include "hsGFontList_Internal.h"
#include "hsGAttribute.h"
#include "hsMemory.h"
#include "hsExceptions.h"
#include "hsPoint2.h"
//	Unused here, but their inline functions advance gcc's label numbers as
//	far as the original's (as hsGSBitContext.h, included further down, does)
#include "hsGPathEffect.h"
#include "HSScan.h"

extern "C" {
extern tsiMemObject *tsi_NewMemhandler(int *errCode);
extern void tsi_DeleteMemhandler(tsiMemObject *t);
extern InputStream *New_InputStream3(tsiMemObject *mem, unsigned char *data, unsigned long length, int *errCode);
extern InputStream *New_NonRamInputStream(tsiMemObject *mem, void *nonRamID, PF_READ_TO_RAM readFunc, unsigned long length, int *errCode);
extern sfntClass *New_sfntClassLogical(tsiMemObject *mem, short fontType, long fontNum, InputStream *in, T2K_AlgStyleDescriptor *styling, int *errCode);
extern void Delete_sfntClass(sfntClass *t, int *errCode);
extern T2K *NewT2K(tsiMemObject *mem, sfntClass *font, int *errCode);
extern void DeleteT2K(T2K *t, int *errCode);
extern void T2K_NewTransformation(T2K *t, int doSetUpNow, long xRes, long yRes, T2K_TRANS_MATRIX *trans, int *errCode);
extern void T2K_RenderGlyph(T2K *t, long code, char xFracPenDelta, char yFracPenDelta, unsigned char greyScaleLevel, unsigned char cmd, int *errCode);
extern void T2K_PurgeMemory(T2K *t, int level, int *errCode);
extern void T2K_TransformXFunits(T2K *t, short xValueInFUnits, long *x, long *y);
extern unsigned long T2K_MeasureTextInX(T2K *t, unsigned short *text, short *xKernValuesInFUnits, unsigned long numChars);
extern void tsi_SHAPET_BOLD_GLYPH(GlyphClass *glyph, tsiMemObject *mem, short UPEM, F16Dot16 params[]);
extern void tsi_SHAPET_BOLD_METRICS(hmtxClass *hmtx, tsiMemObject *mem, short UPEM, F16Dot16 params[]);
}

#define FONT_TYPE_TT_OR_T2K		2

#define T2K_GRID_FIT		0x01
#define T2K_SCAN_CONVERT	0x02
#define T2K_RETURN_OUTLINES	0x04
#define T2K_SKIP_SCAN_BM	0x20

#define GREY_SCALE_BITMAP_HIGH_QUALITY	3

//	T2K's memory, each block prefixed with its size

void* t2k_malloc(unsigned long size)
{
	UInt32*	p = (UInt32*)HSMemory::SoftNew(size + sizeof(UInt32));

	if (p) {
		*p = size;
		p += 1;
	}
	return p;
}

void t2k_free(void* p)
{
	HSMemory::Delete((UInt32*)p - 1);
}

void* t2k_realloc(void* p, unsigned long size)
{
	UInt32	oldSize = ((UInt32*)p)[-1];
	void*	newP = t2k_malloc(size);

	if (newP) {
		((UInt32*)newP)[-1] = size;
		HSMemory::Copy(newP, p, size > oldSize ? oldSize : size);
		t2k_free(p);
	}
	return newP;
}

static void hsGFont_READ_TO_RAM(void* id, UInt8* data, unsigned long offset, long length)
{
	((hsGFont*)id)->getT2KChunk(offset, length, data);
}

/////////////////////////////////////////////////////////////////////////////

T2KEntry::T2KEntry(hsGFont* font, hsFixed boldness, hsBool isUnicode)
	: fT2K(nil), fData(nil), fFont(font), fBoldness(boldness), fIsUnicode(isUnicode)
{
}

T2KEntry::~T2KEntry()
{
	if (fT2K) {
		int				errCode;
		T2K*			t2k = fT2K;
		sfntClass*		font = t2k->font;
		tsiMemObject*	mem = t2k->mem;
		InputStream*	in = font->in;

		DeleteT2K(t2k, &errCode);
		Delete_sfntClass(font, &errCode);
		Delete_InputStream(in, &errCode);
		tsi_DeleteMemhandler(mem);
		this->ZapT2K();
	}
	hsGT2KCache::Remove(this);
}

T2K* T2KEntry::GetT2K()
{
	if (fT2K == nil) {
		int						errCode;
		T2K_AlgStyleDescriptor	style;
		tsiMemObject*			mem;
		InputStream*			in;
		short					fontType;
		UInt32					length;
		sfntClass*				font;

		fFont->AcquireAccess();
		mem = tsi_NewMemhandler(&errCode);
		if (fFont->GetFormat() == 'true') {
			length = fFont->getT2KDataLength();
			fontType = FONT_TYPE_TT_OR_T2K;
			in = New_NonRamInputStream(mem, fFont, (PF_READ_TO_RAM)hsGFont_READ_TO_RAM, length, &errCode);
		} else if (fFont->GetFormat() == 'sft1') {
			length = fFont->getT2KDataLength();
			fontType = 22;		// not a type T2K knows
			fData = new UInt8[length];
			fFont->getT2KChunk(0, length, fData);
			in = New_InputStream3(mem, fData, length, &errCode);
		} else if (fFont->GetFormat() == 'typ1')
			hsThrowString("unimplemented type-1 support for this platform");
		else
			hsThrowString("unknown font format");

		if (fBoldness != hsFixed1) {
			style.StyleFunc = (StyleFuncPtr)tsi_SHAPET_BOLD_GLYPH;
			style.StyleMetricsFunc = (StyleMetricsFuncPtr)tsi_SHAPET_BOLD_METRICS;
			style.params[0] = fBoldness;
			font = New_sfntClassLogical(mem, fontType, 0, in, &style, &errCode);
		} else
			font = New_sfntClassLogical(mem, fontType, 0, in, nil, &errCode);
		fT2K = NewT2K(mem, font, &errCode);

		if (this->IsUnicode())
			fT2K->font->preferedPlatformID = 0;
	}
	return fT2K;
}

void T2KEntry::ZapT2K()
{
	fT2K = nil;
	fFont->ReleaseAccess();
	delete[] fData;
	fData = nil;
}

/////////////////////////////////////////////////////////////////////////////

hsTArray<T2KEntry*>	hsGT2KCache::gT2KCache;

T2KEntry* hsGT2KCache::RefEntry(hsGFontID fontID, hsFixed boldness, hsBool isUnicode)
{
	hsGFont*	font = hsGFont::Find(fontID);

	hsThrowIfNilParam(font);

	if (gT2KCache.Count() > 0) {
		T2KEntry**	iter = gT2KCache.FirstIter();
		T2KEntry**	stop = gT2KCache.StopIter();

		for (; iter < stop; iter++)
			if ((*iter)->GetFont() == font && (*iter)->GetBoldness() == boldness && (*iter)->IsUnicode() == isUnicode) {
				(*iter)->Ref();
				return *iter;
			}
	}

	T2KEntry*	entry = new T2KEntry(font, boldness, isUnicode);

	gT2KCache.Append(entry);
	return entry;
}

void hsGT2KCache::Remove(T2KEntry* entry)
{
	T2KEntry**	iter = gT2KCache.FirstIter();
	T2KEntry**	stop = gT2KCache.StopIter();

	for (; iter < stop; iter++)
		if (*iter == entry) {
			gT2KCache.Remove(iter - gT2KCache.FirstIter());
			return;
		}
	hsThrowString("UnRefT2K failed");
}

/////////////////////////////////////////////////////////////////////////////

static void ConvertGlyphToPath(const GlyphClass* glyph, hsPath* path)
{
	int	maxPoints = 0;
	int	contours = 0;
	int	i, count;

	for (i = 0; i < glyph->contourCount; i++) {
		count = glyph->ep[i] - glyph->sp[i] + 1;
		if (count > 2) {
			contours += 1;
			if (maxPoints < count)
				maxPoints = count;
		}
	}

	if (contours) {
		hsTArray<hsPoint>	storage(maxPoints);
		hsPoint*			pts = storage.FirstIter();

		for (i = 0; i < glyph->contourCount; i++) {
			if (glyph->ep[i] - glyph->sp[i] > 1) {
				int	start = glyph->sp[i];

				count = glyph->ep[i] - start + 1;
				for (int j = 0; j < count; j++)
					pts[j].Set(glyph->x[start + j] << 10, -glyph->y[start + j] << 10);
				path->AddQuadratic(count, pts, glyph->onCurve + start, true);
			}
		}
	}
}

hsGScalerContextT2K::hsGScalerContextT2K(hsConstDescriptor desc, hsBool isUnicode)
	: hsGScalerContext(desc), fRenderFlags(0), fFracPenDelta(0), fAntiAlias(false)
{
	fEntry = hsGT2KCache::RefEntry(fScalerRecord.fFontID, fScalerRecord.fBoldness, isUnicode);

	if (fScalerRecord.fAttrFlags & hsGAttribute::kAntiAlias) {
		fGreyScaleLevel = GREY_SCALE_BITMAP_HIGH_QUALITY;
		fAntiAlias = true;
		fMaskType = hsGMask::kAlpha_MaskType;
	} else {
		fGreyScaleLevel = 0;
		fMaskType = hsGMask::kBW_MaskType;
	}
	fRenderFlags = 0;
	if (!(fScalerRecord.fAttrFlags & hsGAttribute::kLinearContourText))
		fRenderFlags = T2K_GRID_FIT;

	sfntClass*	font = fEntry->GetT2K()->font;

	fDoesKerning = font && font->kern;
}

hsGScalerContextT2K::~hsGScalerContextT2K()
{
	fEntry->UnRef();
}

T2K* hsGScalerContextT2K::SetupTrans()
{
	T2K*				t2k = fEntry->GetT2K();
	int					errCode;
	T2K_TRANS_MATRIX	trans;

	trans.t00 = hsFixMul(fScalerRecord.fMatrix.fMap[0][0], fScalerRecord.fTextSize);
	trans.t01 = -hsFixMul(fScalerRecord.fMatrix.fMap[0][1], fScalerRecord.fTextSize);
	trans.t10 = -hsFixMul(fScalerRecord.fMatrix.fMap[1][0], fScalerRecord.fTextSize);
	trans.t11 = hsFixMul(fScalerRecord.fMatrix.fMap[1][1], fScalerRecord.fTextSize);
	T2K_NewTransformation(t2k, true, 72, 72, &trans, &errCode);
	return t2k;
}

void hsGScalerContextT2K::GenerateMetrics(hsGGlyph* glyph)
{
	int		errCode;
	T2K*	t2k = this->SetupTrans();

	UInt8	cmd = fRenderFlags | T2K_SKIP_SCAN_BM | T2K_SCAN_CONVERT;

	glyph->fGlyphID = glyph->fCharCode;
	T2K_RenderGlyph(t2k, glyph->fGlyphID, 0, 0, fGreyScaleLevel, cmd, &errCode);
	if (errCode) {
		fEntry->ZapT2K();
		hsThrowError(hsError::kOSError, errCode);
	}

	if (fScalerRecord.fAttrFlags & hsGAttribute::kLinearMetricsText) {
		glyph->fAdvance.fX = t2k->xLinearAdvanceWidth16Dot16;
		glyph->fAdvance.fY = -t2k->yLinearAdvanceWidth16Dot16;
	} else {
		glyph->fAdvance.fX = t2k->xAdvanceWidth16Dot16;
		glyph->fAdvance.fY = -t2k->yAdvanceWidth16Dot16;
	}

	if (t2k->width > 0 && t2k->height > 0) {
		glyph->fWidth = t2k->width;
		glyph->fHeight = t2k->height;
		glyph->fTopLeft.fX = t2k->fLeft26Dot6 << 10;
		glyph->fTopLeft.fY = -(t2k->fTop26Dot6 << 10);
		if (fMaskType == hsGMask::kLCD_MaskType) {
			glyph->fWidth = (t2k->width + 4) / 3;
			glyph->fTopLeft.fX = glyph->fTopLeft.fX / 3 - 0xAAAA;
		}
	} else {
		glyph->fWidth = 0;
		glyph->fHeight = 0;
		glyph->fTopLeft.fX = 0;
		glyph->fTopLeft.fY = 0;
	}
	if (fMaskType == hsGMask::kLCD_MaskType)
		glyph->fAdvance.fX /= 3;
	T2K_PurgeMemory(t2k, 1, &errCode);

	//	Linear contours but hinted metrics: measure the glyph hinted too
	if ((fScalerRecord.fAttrFlags & hsGAttribute::kLinearContourText) &&
		!(fScalerRecord.fAttrFlags & hsGAttribute::kLinearMetricsText)) {
		UInt32		renderFlags = fRenderFlags;
		UInt16		attrFlags = fScalerRecord.fAttrFlags;
		hsGGlyph	hinted;

		fRenderFlags &= ~T2K_GRID_FIT;
		fScalerRecord.fAttrFlags &= ~hsGAttribute::kLinearContourText;
		hinted.fCharCode = glyph->fCharCode;
		hinted.fGlyphID = glyph->fGlyphID;
		this->GenerateMetrics(&hinted);
		fRenderFlags = renderFlags;
		fScalerRecord.fAttrFlags = attrFlags;
	}
}

void hsGScalerContextT2K::GenerateImage(const hsGGlyph* glyph, void* buffer)
{
	int		errCode;
	T2K*	t2k = this->SetupTrans();

	T2K_RenderGlyph(t2k, glyph->fGlyphID, 0, 0, fGreyScaleLevel, fRenderFlags | T2K_SCAN_CONVERT, &errCode);
	if (errCode) {
		fEntry->ZapT2K();
		hsThrowError(hsError::kOSError, errCode);
	}

	if (fMaskType == hsGMask::kLCD_MaskType) {
		UInt8*			dst = (UInt8*)buffer;
		const UInt8*	src = t2k->baseAddr;
		int				width = t2k->width;
		int				pad = glyph->fWidth * 3 - width;

		for (int y = 0; y < glyph->fHeight; y++) {
			dst[0] = 0;
			dst[1] = 0;
			dst += 2;
			for (int x = 0; x < width; x++)
				dst[x] = (src[x] + 1) >> 2;
			for (int x = 0; x < pad; x++)
				dst[width + x] = 0;
			src += t2k->rowBytes;
			dst += glyph->fRowBytes - 2;
		}
	} else
		HSMemory::Copy(buffer, t2k->baseAddr, glyph->fHeight * glyph->fRowBytes);
	T2K_PurgeMemory(t2k, 1, &errCode);
}

void hsGScalerContextT2K::GeneratePath(const hsGGlyph* glyph, hsPath* path)
{
	int		errCode;
	T2K*	t2k = this->SetupTrans();

	T2K_RenderGlyph(t2k, glyph->fCharCode, 0, 0, fGreyScaleLevel, fRenderFlags | T2K_RETURN_OUTLINES, &errCode);
	ConvertGlyphToPath(t2k->glyph, path);
	T2K_PurgeMemory(t2k, 1, &errCode);
}

//	Where the line through v along c meets the baseline b
static void ProjectUnitVector(hsFixed vx, hsFixed vy, hsFract cx, hsFract cy, hsFract bx, hsFract by,
							  hsFixedPoint* result)
{
	hsFixed	num = hsFracMul(vx, by) - hsFracMul(vy, bx);
	hsFixed	den = hsFracMul(cx, by) - hsFracMul(cy, bx);
	hsFract	t = hsFracDiv(num, den);

	result->Set(hsFracMul(cx, t), hsFracMul(cy, t));
}

static void MakeUnitFract(hsFixed x, hsFixed y, const hsFixedMatrix* matrix, hsFract* fx, hsFract* fy)
{
	hsFixedPoint	v;

	v.fX = x;
	v.fY = y;
	matrix->MapVectors(1, &v, &v);

	hsFixed	length = hsMagnitude32(v.fX, v.fY);

	*fx = hsFixDiv(v.fX, length) << 14;
	*fy = hsFixDiv(v.fY, length) << 14;
}

void hsGScalerContextT2K::GenerateLineHeight(hsFixedPoint* ascent, hsFixedPoint* descent, hsFixedPoint* baseline)
{
	T2K*	t2k = this->SetupTrans();
	hsFract	caretX, caretY;
	hsFract	baseX, baseY;
	hsFixed	length;

	length = hsMagnitude32(t2k->caretDx, t2k->caretDy);
	if (length == 0)
		MakeUnitFract(0, fScalerRecord.fTextSize, &fScalerRecord.fMatrix, &caretX, &caretY);
	else {
		caretX = hsFracDiv(t2k->caretDx, length);
		caretY = hsFracDiv(t2k->caretDy, length);
	}

	length = hsMagnitude32(t2k->xMaxLinearAdvanceWidth, t2k->yMaxLinearAdvanceWidth);
	if (length == 0)
		MakeUnitFract(fScalerRecord.fTextSize, 0, &fScalerRecord.fMatrix, &baseX, &baseY);
	else {
		baseX = hsFracDiv(t2k->xMaxLinearAdvanceWidth, length);
		baseY = hsFracDiv(t2k->yMaxLinearAdvanceWidth, length);
	}

	if (ascent)
		ProjectUnitVector(t2k->xAscender + (t2k->xLineGap >> 1), -t2k->yAscender - (t2k->yLineGap >> 1),
						  caretX, -caretY, baseX, -baseY, ascent);
	if (descent)
		ProjectUnitVector(t2k->xDescender + (t2k->xLineGap >> 1), -t2k->yDescender + (t2k->yLineGap >> 1),
						  -caretX, caretY, baseX, -baseY, descent);
	if (baseline)
		baseline->Set(baseX, -baseY);
}

void hsGScalerContextT2K::GenerateKerning(UInt32 count, const UInt16 charCodes[], hsGGlyph glyphs[],
										  hsFixedPoint positions[])
{
	T2K*				t2k = this->SetupTrans();
	hsTempArray<short>	storage(count);
	short*				kern = storage;
	long				dx, dy;
	hsFixed				sumX = 0, sumY = 0;

	T2K_MeasureTextInX(t2k, (UInt16*)charCodes, kern, count);
	for (UInt32 i = 1; i < count; i++) {
		dx = dy = 0;
		if (kern[i]) {
			T2K_TransformXFunits(t2k, kern[i], &dx, &dy);
			if (glyphs) {		// (only the kerned glyphs advance)
				glyphs += 1;
				glyphs->fTopLeft.fX += dx >> 1;
				glyphs->fTopLeft.fY += dy >> 1;
			}
		}
		positions[i].fX += sumX + (dx >> 1);
		positions[i].fY += sumY + (dy >> 1);
		sumX += dx;
		sumY += dy;
	}
	positions[count].fX += sumX - (dx >> 1);
	positions[count].fY += sumY - (dy >> 1);
}

/////////////////////////////////////////////////////////////////////////////

#include "hsGSBitContext.h"		// here, where the original's label numbers say

hsGScalerContext* hsGFontScaler::CreateContext(hsConstDescriptor desc)
{
	const hsGScalerRecord*	rec = (const hsGScalerRecord*)hsDescriptor_Find(desc, kRecord_FontScalerDesc, nil, nil);
	hsGFont*				font = hsGGlobalFontList::GetGlobalList()->FindByID(rec->fFontID);

	if (font->GetFormat() == 'DUMY')
		return new hsGSBitContext(desc, true);
	else
		return new hsGScalerContextT2K(desc, rec->fTextEncoding != hsGAttribute::kAsciiEncoding);
}
