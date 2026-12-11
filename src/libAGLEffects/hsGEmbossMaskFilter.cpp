// hsGEmbossMaskFilter: turns an alpha mask into a 3D (embossed) mask, the
// emboss radius scaled by the matrix.

#include "hsGEmbossMaskFilter.h"
#include "hsGBitmap.h"
#include "hsStream.h"
#include "hsExceptions.h"

const char* hsGEmbossMaskFilter::ClassName()
{
	return "hsGEmbossMaskFilter";
}

static void* Create_hsGEmbossMaskFilter(hsInputStream* stream, hsScalar textSize)
{
	return new hsGEmbossMaskFilter(nil, stream, textSize);
}

hsGEmbossMaskFilter::hsGEmbossMaskFilter(hsScalar stdSize)
	: hsGMaskFilter(hsGMask::kA3D_MaskType, stdSize)
{
	fRec.Reset();
}

hsGEmbossMaskFilter::hsGEmbossMaskFilter(const hsGEmbossRecord* rec, hsScalar stdSize)
	: hsGMaskFilter(hsGMask::kA3D_MaskType, stdSize)
{
	hsThrowIfNilParam(rec);

	fRec = *rec;
	fRec.Normalize();
}

hsGEmbossMaskFilter::hsGEmbossMaskFilter(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGMaskFilter(reg, stream, textSize)
{
	fRec.Read(stream);
}

void hsGEmbossMaskFilter::Filter(const hsMatrix33* matrix, const hsGMask* src, hsGMask* dst) const
{
	hsThrowIfFalse(src && dst && src->GetMaskType() == hsGMask::kAlpha_MaskType && src->fImage != nil);

	hsGBitmap		srcBitmap, dstBitmap;
	hsVector		radius[2];
	hsGEmbossRecord	rec;

	radius[0].Set(fRec.fRadius, 0);
	radius[1].Set(0, fRec.fRadius);
	matrix->MapVectors(2, radius, radius);
	rec = fRec;
	rec.fRadius = (hsMagnitude32(radius[0].fX, radius[0].fY) + hsMagnitude32(radius[1].fX, radius[1].fY)) / 2;

	dst->fBounds = src->fBounds;
	dst->fRowBytes = src->fRowBytes;
	dst->fMaskType = hsGMask::kA3D_MaskType;
	dst->fImage = new UInt8[dst->GetImageSize()];

	src->GetBitmap(&srcBitmap);
	dst->GetBitmap(&dstBitmap);
	rec.EmbossAlpha(&srcBitmap, &dstBitmap);
}

const char* hsGEmbossMaskFilter::GetName()
{
	return hsGEmbossMaskFilter::ClassName();
}

void hsGEmbossMaskFilter::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGMaskFilter::Write(stream, flags);
	fRec.Write(stream);
}

hsGStdSizeable::CreateProc hsGEmbossMaskFilter::GetCreateProc()
{
	return Create_hsGEmbossMaskFilter;
}
