// hsGExtruderizer: rasterizes a path extruded along an offset: the sides
// swept by hsGDrawExtrude in the side alpha, then the path filled over them
// in the face alpha.

#include "hsGExtruderizer.h"
#include "hsGExtrude.h"
#include "hsGAttribute.h"
#include "hsGAlphaComposit.h"
#include "hsGXferMode.h"
#include "hsGBitmap.h"
#include "hsGMask.h"
#include "HSScan_Region.h"
#include "RawDraw.h"
#include "hsStream.h"

hsGExtruderizer::hsGExtruderizer(hsScalar dx, hsScalar dy, hsGColorValue faceAlpha,
									hsGColorValue sideAlpha, hsScalar stdSize) : hsGRasterizer(stdSize)
{
	fOffset.fX = dx;
	fOffset.fY = dy;
	fFaceAlpha = faceAlpha;
	fSideAlpha = sideAlpha;
}

hsGExtruderizer::hsGExtruderizer(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGRasterizer(reg, stream, textSize)
{
	stream->ReadSwapScalar(2, &fOffset.fX);
	fFaceAlpha = stream->ReadSwap16();
	fSideAlpha = stream->ReadSwap16();
}

void hsGExtruderizer::GetExtrude(hsPoint2* offset, hsGColorValue* faceA, hsGColorValue* sideA) const
{
	if (offset)
		*offset = fOffset;
	if (faceA)
		*faceA = fFaceAlpha;
	if (sideA)
		*sideA = fSideAlpha;
}

void hsGExtruderizer::SetExtrude(hsScalar dx, hsScalar dy, hsGColorValue faceA, hsGColorValue sideA)
{
	fOffset.fX = dx;
	fOffset.fY = dy;
	fFaceAlpha = faceA;
	fSideAlpha = sideA;
}

void hsGExtruderizer::GetBounds(const hsPath* path, const hsMatrix33* matrix, hsIntRect* bounds)
{
	hsPath		tmp;
	hsVector	offset;

	offset.fX = this->ScaleParam(fOffset.fX);
	offset.fY = this->ScaleParam(fOffset.fY);
	if (matrix->GetType())
	{	tmp.Transform(matrix, path);
		path = &tmp;
		matrix->MapVectors(1, &offset, &offset);
	}

	hsRect	r;

	path->GetBounds(&r, true);
	if (offset.fX > 0)
		r.fRight += offset.fX;
	else
		r.fLeft += offset.fX;
	if (offset.fY > 0)
		r.fBottom += offset.fY;
	else
		r.fTop += offset.fY;
	r.Round(bounds);
}

void hsGExtruderizer::Rasterize(const hsPath* path, const hsMatrix33* matrix,
								const hsScanRegion* clip, hsGMask* mask)
{
	hsVector	offset;

	offset.fX = this->ScaleParam(fOffset.fX);
	offset.fY = this->ScaleParam(fOffset.fY);

	mask->fBounds.Set(0, 0, 0, 0);
	mask->fRowBytes = 0;
	mask->fImage = nil;
	mask->fMaskType = hsGMask::kAlpha_MaskType;

	hsGBitmap	bitmap;
	hsIntRect	bounds;

	this->GetBounds(path, matrix, &bounds);
	if (clip)
	{	hsIntRect	clipBounds;

		clip->GetRect(&clipBounds);
		if (!bounds.Intersect(&clipBounds))
			return;
	}

	hsMatrix33		m;
	hsScanRegion	rgn;

	rgn.SetRect(0, 0, bounds.Width(), bounds.Height());
	mask->fBounds = bounds;
	mask->fRowBytes = bounds.Width();
	mask->fImage = new UInt8[mask->GetImageSize()];
	mask->GetBitmap(&bitmap);

	hsGColor	color;

	color.SetARGB(0, 0, 0, 0);
	bitmap.Erase(&color);

	m = *matrix;
	m.Translate(-hsIntToScalar(bounds.fLeft), -hsIntToScalar(bounds.fTop));

	AlphaMask::RawDraw	rd;
	hsGAttribute		attr(0);

	rd.fPixels = &bitmap;
	rd.fMatrix = &m;
	rd.fAttr = &attr;
	rd.fClip = &rgn;
	rd.fHandler = nil;

	attr.SetFlags(hsGAttribute::kAntiAlias);
	attr.SetARGB(fSideAlpha, 0, 0, 0);
	hsGDrawExtrude(path, offset.fX, offset.fY, &rd);

	hsGXferMode*	xfer = hsGAlphaComposit::ChooseXferMode(&bitmap, hsGAlphaComposit::kSrc);

	attr.SetARGB(fFaceAlpha, 0, 0, 0);
	attr.SetXferMode(xfer);
	xfer->UnRef();
	rd.drawPath(*path);
}

static void* Create_hsGExtruderizer(hsInputStream* stream, hsScalar textSize)
{
	return new hsGExtruderizer(nil, stream, textSize);
}

hsGStdSizeable::CreateProc hsGExtruderizer::GetCreateProc()
{
	return Create_hsGExtruderizer;
}

const char* hsGExtruderizer::GetName()
{
	return hsGExtruderizer::ClassName();
}

void hsGExtruderizer::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGRasterizer::Write(stream, flags);
	stream->WriteSwapScalar(2, &fOffset.fX);
	stream->WriteSwap16(fFaceAlpha);
	stream->WriteSwap16(fSideAlpha);
}

const char* hsGExtruderizer::ClassName()
{
	return "hsGExtruderizer";
}
