// hsGBlurMaskFilter: blurs an alpha mask with a distance kernel between the
// (matrix-scaled) inner and outer radii, growing it by the outer radius.

#include "hsGBlurMaskFilter.h"
#include "hsGDistanceKernel.h"
#include "hsGBitmap.h"
#include "hsMemory.h"
#include "hsStream.h"
#include "hsExceptions.h"

const char* hsGBlurMaskFilter::ClassName()
{
	return "hsGBlurMaskFilter";
}

static void* Create_hsGBlurMaskFilter(hsInputStream* stream, hsScalar textSize)
{
	return new hsGBlurMaskFilter(nil, stream, textSize);
}

hsGBlurMaskFilter::hsGBlurMaskFilter(hsScalar innerRadius, hsScalar outerRadius,
										hsBool doFill, hsScalar stdSize)
	: hsGMaskFilter(hsGMask::kAlpha_MaskType, stdSize)
{
	fInnerRadius = innerRadius;
	fOuterRadius = outerRadius;
	fFillBlur = doFill;
}

hsGBlurMaskFilter::hsGBlurMaskFilter(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGMaskFilter(reg, stream, textSize)
{
	fInnerRadius = stream->ReadSwap32();
	fOuterRadius = stream->ReadSwap32();
	fFillBlur = stream->ReadByte() != 0;
}

void hsGBlurMaskFilter::ScaleRadii(const hsMatrix33* matrix) const
{
	hsScalar	inner = this->ScaleParam(fInnerRadius);
	hsScalar	outer = this->ScaleParam(fOuterRadius);
	hsVector	radii[4];

	radii[0].Set(inner, 0);
	radii[1].Set(0, inner);
	radii[2].Set(outer, 0);
	radii[3].Set(0, outer);
	matrix->MapVectors(4, radii, radii);

	fDevInnerRadius = (hsMagnitude32(radii[0].fX, radii[0].fY) + hsMagnitude32(radii[1].fX, radii[1].fY) + 0x8000) >> 17;
	fDevOuterRadius = (hsMagnitude32(radii[2].fX, radii[2].fY) + hsMagnitude32(radii[3].fX, radii[3].fY) + 0x8000) >> 17;
	if (fDevInnerRadius >= fDevOuterRadius)
		fDevInnerRadius = fDevOuterRadius - 1;
}

void hsGBlurMaskFilter::FilterBounds(const hsMatrix33* matrix, hsIntRect* bounds) const
{
	this->ScaleRadii(matrix);
	bounds->Inset(-fDevOuterRadius, -fDevOuterRadius);
}

void hsGBlurMaskFilter::Filter(const hsMatrix33* matrix, const hsGMask* src, hsGMask* dst) const
{
	hsThrowIfFalse(src && dst && src->GetMaskType() == hsGMask::kAlpha_MaskType && src->fImage != nil);

	this->ScaleRadii(matrix);

	dst->fBounds = src->fBounds;
	if (fDevOuterRadius > 0)
		dst->fBounds.Inset(-fDevOuterRadius, -fDevOuterRadius);
	dst->fRowBytes = dst->fBounds.Width();
	dst->fMaskType = hsGMask::kAlpha_MaskType;
	dst->fImage = new UInt8[dst->fRowBytes * dst->fBounds.Height()];

	if (fDevOuterRadius > 0)
	{	HS_MEMCLR(dst->fImage, dst->fRowBytes * dst->fBounds.Height());

		hsGDistanceKernel	kernel(fDevInnerRadius, fDevOuterRadius, dst->fImage, dst->fRowBytes, 255);
		hsGBitmap			bitmap;

		src->GetBitmap(&bitmap);
		kernel.Apply(&bitmap, fFillBlur);
	}
	else
		HS_MEMCPY(dst->fImage, src->fImage, src->GetImageSize());
}

const char* hsGBlurMaskFilter::GetName()
{
	return hsGBlurMaskFilter::ClassName();
}

void hsGBlurMaskFilter::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGMaskFilter::Write(stream, flags);
	stream->WriteSwap32(fInnerRadius);
	stream->WriteSwap32(fOuterRadius);
	stream->WriteByte(fFillBlur);
}

hsGStdSizeable::CreateProc hsGBlurMaskFilter::GetCreateProc()
{
	return Create_hsGBlurMaskFilter;
}
