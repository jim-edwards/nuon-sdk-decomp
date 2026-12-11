// hsGFontScaler: hsGScalerContext, the base of the font scalers' contexts,
// which strokes, rasterizes and filters glyphs when the descriptor asks for
// a frame, a path effect, a rasterizer or a mask filter; ScalerRawDraw,
// which draws a glyph's path into its mask; and FindContextProc.

#include "hsExceptions.h"
#include "hsTemplates.h"
#include "hsMemory.h"
#include "hsRAMStream.h"
#include "hsGFontScaler.h"
#include "hsGScalerContext.h"
#include "hsGGlyphCache.h"
#include "hsGText.h"
#include "hsGAttribute.h"
#include "hsGPathEffect.h"
#include "hsGRasterizer.h"
#include "hsGMaskFilter.h"
#include "HSScan.h"
#include "HSScan_Region.h"
#include "RawDraw.h"

class ScalerRawDraw : public AlphaMask::RawDraw {
	hsGColor				fClearColor;
	hsGBitmap				fBitmap;
	hsScanRegion			fRegion;
	const hsFixedMatrix*	fScalerMatrix;
	hsGAttribute			fAttribute;
public:
			ScalerRawDraw(const hsFixedMatrix* matrix, hsGRasterizer* rasterizer, bool antiAlias);

	void	Draw(const hsPath* path, hsFixed dx, hsFixed dy);
	void	DrawIntoMask(const hsPath* path, const hsGMask* mask);
	void	DrawIntoGlyph(const hsPath* path, const hsGGlyph* glyph, void* buffer);
};

ScalerRawDraw::ScalerRawDraw(const hsFixedMatrix* matrix, hsGRasterizer* rasterizer, bool antiAlias)
{
	fScalerMatrix = matrix;
	fClearColor.SetARGB(0, 0, 0, 0);
	fBitmap.SetConfig(hsGBitmap::kAlpha8Config);
	fAttribute.SetRasterizer(rasterizer);
	if (antiAlias)
		fAttribute.SetFlags(hsGAttribute::kAntiAlias);

	fPixels = &fBitmap;
	fAttr = &fAttribute;
	fClip = &fRegion;
	fHandler = nil;
}

void ScalerRawDraw::Draw(const hsPath* path, hsFixed dx, hsFixed dy)
{
	hsFixedMatrix	matrix;

	fRegion.SetRect(0, 0, fBitmap.fWidth, fBitmap.fHeight);
	matrix = *fScalerMatrix;
	matrix.Translate(-dx, -dy);
	fMatrix = &matrix;
	fBitmap.Erase(&fClearColor);
	this->drawPath(*path);
}

void ScalerRawDraw::DrawIntoMask(const hsPath* path, const hsGMask* mask)
{
	fBitmap.fImage = mask->fImage;
	fBitmap.fWidth = mask->fBounds.fRight - mask->fBounds.fLeft;
	fBitmap.fHeight = mask->fBounds.fBottom - mask->fBounds.fTop;
	fBitmap.fRowBytes = mask->fRowBytes;
	this->Draw(path, hsIntToFixed(mask->fBounds.fLeft), hsIntToFixed(mask->fBounds.fTop));
}

void ScalerRawDraw::DrawIntoGlyph(const hsPath* path, const hsGGlyph* glyph, void* buffer)
{
	fBitmap.fImage = buffer;
	fBitmap.fWidth = glyph->fWidth;
	fBitmap.fHeight = glyph->fHeight;
	fBitmap.fRowBytes = glyph->fRowBytes;
	this->Draw(path, glyph->fTopLeft.fX, glyph->fTopLeft.fY);
}

/////////////////////////////////////////////////////////////////////////////

//	The descriptor's path effect, rasterizer and mask filter records hold
//	the object's create proc followed by its flattened data.
static void* InvokeStdSizeableProc(const char data[], UInt32 length, hsScalar textSize)
{
	hsFixedRAMInputStream	stream(length - sizeof(hsGStdSizeable::CreateProc), data + sizeof(hsGStdSizeable::CreateProc));

	return (*(hsGStdSizeable::CreateProc*)data)(&stream, textSize);
}

hsGScalerContext::hsGScalerContext(hsConstDescriptor desc)
	: fRD(nil), fDoesKerning(false), fStrokeDesc(nil), fPathEffect(nil), fRasterizer(nil), fMaskFilter(nil)
{
	const hsGScalerRecord*	rec = (const hsGScalerRecord*)hsDescriptor_Find(desc, kRecord_FontScalerDesc, nil, nil);

	hsThrowIfNilParam(rec);
	fScalerRecord = *rec;

	UInt32		length;
	const void*	data;

	data = hsDescriptor_Find(desc, kPathEffect_FontScalerDesc, &length, nil);
	if (data)
		fPathEffect = (hsGPathEffect*)InvokeStdSizeableProc((const char*)data, length, fScalerRecord.fTextSize);
	data = hsDescriptor_Find(desc, kRasterizer_FontScalerDesc, &length, nil);
	if (data)
		fRasterizer = (hsGRasterizer*)InvokeStdSizeableProc((const char*)data, length, fScalerRecord.fTextSize);

	if (fScalerRecord.fOutlineThickness > 0 || fPathEffect || fRasterizer) {
		fStrokeDesc = hsDescriptor_Copy(desc);
		hsDescriptor_Remove(fStrokeDesc, kPathEffect_FontScalerDesc);
		hsDescriptor_Remove(fStrokeDesc, kRasterizer_FontScalerDesc);
		hsDescriptor_Remove(fStrokeDesc, kMaskFilter_FontScalerDesc);

		hsGScalerRecord*	strokeRec = (hsGScalerRecord*)hsDescriptor_Find(fStrokeDesc, kRecord_FontScalerDesc, nil, nil);

		strokeRec->fOutlineThickness = 0;
		strokeRec->fMatrix.Reset();
		hsDescriptor_UpdateCheckSum(fStrokeDesc);

		fRD = new ScalerRawDraw(&fScalerRecord.fMatrix, fRasterizer, true);
	}

	data = hsDescriptor_Find(desc, kMaskFilter_FontScalerDesc, &length, nil);
	if (data)
		fMaskFilter = (hsGMaskFilter*)InvokeStdSizeableProc((const char*)data, length, fScalerRecord.fTextSize);
}

hsGScalerContext::~hsGScalerContext()
{
	delete[] fStrokeDesc;
	delete fRD;
	delete fPathEffect;
	delete fRasterizer;
	delete fMaskFilter;
}

hsBool hsGScalerContext::RequestLCDMask() const
{
	hsBool	lcd = false;

	if (fRD == nil && fMaskFilter == nil)
		lcd = (fScalerRecord.fAttrFlags & hsGAttribute::kLCDText) != 0;
	return lcd;
}

hsGMask::Type hsGScalerContext::GetMaskType() const
{
	if (fMaskFilter)
		return fMaskFilter->GetMaskType();
	return fMaskType;
}

//	The integer bounds of a glyph's image
static inline void GlyphBounds(const hsGGlyph* glyph, hsIntRect* bounds)
{
	int	left = hsFixedRound(glyph->fTopLeft.fX);
	int	top = hsFixedRound(glyph->fTopLeft.fY);

	bounds->Set(left, top, left + glyph->fWidth, top + glyph->fHeight);
}

void hsGScalerContext::GetMetrics(hsGGlyph* glyph)
{
	this->GenerateMetrics(glyph);

	if (glyph->fWidth != 0 && (fStrokeDesc || fMaskFilter)) {
		hsIntRect	bounds;

		if (fStrokeDesc) {
			hsPath	path;

			this->ConstructPath(glyph, &path);
			if (fRasterizer)
				fRasterizer->GetBounds(&path, &fScalerRecord.fMatrix, &bounds);
			else {
				hsFixedRect	r;

				path.Transform(&fScalerRecord.fMatrix);
				path.GetBounds(&r, true);
				r.RoundOut(&bounds);
			}
		} else {
			GlyphBounds(glyph, &bounds);
		}
		if (fMaskFilter)
			fMaskFilter->FilterBounds(&fScalerRecord.fMatrix, &bounds);

		glyph->fWidth = bounds.fRight - bounds.fLeft;
		glyph->fHeight = bounds.fBottom - bounds.fTop;
		glyph->fTopLeft.fX = hsIntToFixed(bounds.fLeft);
		glyph->fTopLeft.fY = hsIntToFixed(bounds.fTop);
	}

	switch (this->GetMaskType()) {
	case hsGMask::kBW_MaskType:
		glyph->fRowBytes = (glyph->fWidth + 7) >> 3;
		break;
	case hsGMask::kAlpha_MaskType:
	case hsGMask::kA3D_MaskType:
		glyph->fRowBytes = glyph->fWidth;
		break;
	case hsGMask::kLCD_MaskType:
		glyph->fRowBytes = glyph->fWidth * 3 + 2;
		break;
	default:
		hsThrowString("bad mask type");
	}
}

//	A mask whose image is deleted with it
struct hsGTempMask : hsGMask {
	hsGTempMask() { fImage = nil; }
	~hsGTempMask() { delete[] fImage; }
};

//	Clears the context's mask filter while the source mask is drawn
class hsGMaskFilterSaver {
	hsGMaskFilter**	fFilterPtr;
	hsGMaskFilter*	fFilter;
public:
	hsGMaskFilterSaver(hsGMaskFilter** filterPtr) : fFilterPtr(filterPtr), fFilter(*filterPtr) { *fFilterPtr = nil; }
	~hsGMaskFilterSaver() { *fFilterPtr = fFilter; }
};

void hsGScalerContext::GetImage(const hsGGlyph* glyph, void* buffer)
{
	if (fRD || fMaskFilter) {
		hsPath	path;

		if (fRD)
			this->ConstructPath(glyph, &path);

		hsGMaskFilter*	filter = fMaskFilter;

		if (filter) {
			hsGTempMask			srcMask, dstMask;
			hsGMaskFilterSaver	saver(&fMaskFilter);
			hsGGlyph			g;

			g.fCharCode = glyph->fCharCode;
			g.fGlyphID = glyph->fGlyphID;
			this->GetMetrics(&g);

			GlyphBounds(&g, &srcMask.fBounds);
			srcMask.fMaskType = hsGMask::kAlpha_MaskType;
			srcMask.fRowBytes = g.fRowBytes;
			srcMask.fImage = new UInt8[srcMask.GetImageSize()];

			if (fRD)
				fRD->DrawIntoMask(&path, &srcMask);
			else
				this->GenerateImage(&g, srcMask.fImage);

			filter->Filter(&fScalerRecord.fMatrix, &srcMask, &dstMask);
			HSMemory::Copy(buffer, dstMask.fImage, dstMask.GetImageSize());
		} else
			fRD->DrawIntoGlyph(&path, glyph, buffer);
	} else
		this->GenerateImage(glyph, buffer);
}

void hsGScalerContext::GetPath(const hsGGlyph* glyph, hsPath* path)
{
	if (path && fStrokeDesc) {
		this->ConstructPath(glyph, path);
		path->Transform(&fScalerRecord.fMatrix);
	} else
		this->GeneratePath(glyph, path);
}

void hsGScalerContext::ConstructPath(const hsGGlyph* glyph, hsPath* resultPath)
{
	hsTempRef<hsGGlyphStrike>	strike = hsGGlyphStrike::RefStrike(fStrokeDesc);
	const hsPath*				path = strike->GetPath(glyph);

	resultPath->Reset();
	if (path->IsEmpty() == false) {
		hsScalar	width = hsFixMul(fScalerRecord.fOutlineThickness, fScalerRecord.fTextSize);
		UInt32		strokeFlags = fScalerRecord.fOutlineStrokeFlags;
		hsPath		effectPath;

		if (fPathEffect) {
			hsGPathEffect::Record	input, output;

			input.fFlags = 0;
			input.fWidth = width;
			input.fPath = (hsPath*)path;
			output.fFlags = input.fFlags;
			output.fWidth = input.fWidth;
			output.fPath = &effectPath;
			if (fPathEffect->Filter(&input, &output)) {
				width = output.fWidth;
				path = &effectPath;
			}
		}

		hsScalar	radius = width / 2;

		if (radius > 0)
			HSScan::Stroke(path, radius, fScalerRecord.fOutlineMiterLimit, strokeFlags, resultPath);
		else
			*resultPath = *path;
	}
}

void hsGScalerContext::GetLineHeight(hsFixedPoint* ascent, hsFixedPoint* descent, hsFixedPoint* baseline)
{
	this->GenerateLineHeight(ascent, descent, baseline);
}

void hsGScalerContext::KernGlyphs(UInt32 count, const UInt16 charCodes[], hsGGlyph glyphs[], hsFixedPoint positions[])
{
	this->GenerateKerning(count, charCodes, glyphs, positions);
}

void hsGScalerContext::GenerateKerning(UInt32 count, const UInt16 charCodes[], hsGGlyph glyphs[], hsFixedPoint positions[])
{
}

hsGFontScaler::CreateContextProc hsGFontScaler::FindContextProc(hsGFontID fontID)
{
	return hsGFontScaler::CreateContext;
}
