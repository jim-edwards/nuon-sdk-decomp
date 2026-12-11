// hsGBloaterizer: rasterizes a path "bloated" by a radius: the outline is
// stroked at twice the radius with round joins in the bloat alpha, then the
// path is filled over it in the face alpha.

#include "hsGBloaterizer.h"
#include "hsGAttribute.h"
#include "hsGAlphaComposit.h"
#include "hsGXferMode.h"
#include "hsGBitmap.h"
#include "hsGMask.h"
#include "HSScan.h"
#include "HSScan_Region.h"
#include "RawDraw.h"
#include "hsStream.h"

hsGBloaterizer::hsGBloaterizer(hsScalar radius, hsGColorValue faceAlpha, hsGColorValue sideAlpha,
								hsScalar stdSize) : hsGRasterizer(stdSize)
{
	fRadius = radius;
	fFaceAlpha = faceAlpha;
	fBloatAlpha = sideAlpha;
}

hsGBloaterizer::hsGBloaterizer(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGRasterizer(reg, stream, textSize)
{
	fRadius = stream->ReadSwap32();
	fFaceAlpha = stream->ReadSwap16();
	fBloatAlpha = stream->ReadSwap16();
}

void hsGBloaterizer::GetBounds(const hsPath* path, const hsMatrix33* matrix, hsIntRect* bounds)
{
	hsPath		stroked;
	hsScalar	radius = this->ScaleParam(fRadius);
	UInt32		flags = hsGAttribute::ComputeScanStrokerFlags(hsGAttribute::kButtCap, hsGAttribute::kRoundJoin);

	HSScan::Stroke(path, radius, hsIntToScalar(2), flags, &stroked);
	if (matrix->GetType())
		stroked.Transform(matrix, nil);

	hsRect	r;

	stroked.GetBounds(&r, true);
	r.RoundOut(bounds);
}

void hsGBloaterizer::Rasterize(const hsPath* path, const hsMatrix33* matrix,
								const hsScanRegion* clip, hsGMask* mask)
{
	hsScalar	radius = this->ScaleParam(fRadius);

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
	rd.fAttr = &attr;
	rd.fMatrix = &m;
	rd.fClip = &rgn;
	rd.fHandler = nil;

	attr.SetFlags(hsGAttribute::kAntiAlias | hsGAttribute::kFrame);
	attr.SetARGB(fBloatAlpha, 0, 0, 0);
	attr.SetFrameSize(radius * 2);
	attr.SetJoinType(hsGAttribute::kRoundJoin);
	rd.drawPath(*path);

	hsGXferMode*	xfer = hsGAlphaComposit::ChooseXferMode(&bitmap, hsGAlphaComposit::kSrc);

	attr.SetARGB(fFaceAlpha, 0, 0, 0);
	attr.SetXferMode(xfer);
	xfer->UnRef();
	attr.SetFlags(hsGAttribute::kAntiAlias);
	rd.drawPath(*path);
}

static void* Create_hsGBloaterizer(hsInputStream* stream, hsScalar textSize)
{
	return new hsGBloaterizer(nil, stream, textSize);
}

hsGStdSizeable::CreateProc hsGBloaterizer::GetCreateProc()
{
	return Create_hsGBloaterizer;
}

const char* hsGBloaterizer::GetName()
{
	return hsGBloaterizer::ClassName();
}

void hsGBloaterizer::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGRasterizer::Write(stream, flags);
	stream->WriteSwap32(fRadius);
	stream->WriteSwap16(fFaceAlpha);
	stream->WriteSwap16(fBloatAlpha);
}

const char* hsGBloaterizer::ClassName()
{
	return "hsGBloaterizer";
}
