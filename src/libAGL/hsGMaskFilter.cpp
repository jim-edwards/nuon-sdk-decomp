// hsGMaskFilter: the base of the mask filters (blur, emboss and so on),
// and FilterPath, which renders a path's coverage into an alpha mask,
// lets the attribute's mask filter change it, and blits the result.

#include "hsGMaskFilter.h"
#include "hsGAttribute.h"
#include "hsGBlitter.h"
#include "hsPath.h"
#include "HSScan.h"
#include "HSScan_Region.h"
#include "RawDraw.h"
#include "hsStream.h"
#include "hsTemplates.h"
#include "hsExceptions.h"
#include <string.h>

//	Copies the antialiasing coverage straight into an alpha bitmap.
//
class SrcMode_AlphaBlitter : public hsGRasterBlitter {
public:
	SrcMode_AlphaBlitter(const hsGBitmap* device) : hsGRasterBlitter(device) {}

	virtual void	Blit(int y, int x, int count);
};

void SrcMode_AlphaBlitter::Blit(int y, int x, int count)
{
	UInt8*				dst = fDevice.GetAddr8(x, y);
	const hsGAlphaByte*	aa = this->GetAlpha();

	for (int i = 0; i < count; i++)
		dst[i] = aa[i];
}

//////////////////////////////////////////////////////////////////////////////

hsGMaskFilter::hsGMaskFilter(hsGMask::Type maskType, hsScalar stdSize) : hsGStdSizeable(stdSize)
{
	fMaskType = maskType;
}

hsGMaskFilter::hsGMaskFilter(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGStdSizeable(reg, stream, textSize)
{
	fMaskType = (hsGMask::Type)stream->ReadSwap32();
}

void hsGMaskFilter::FilterBounds(const hsMatrix* matrix, hsIntRect* bounds) const
{
}

void hsGMaskFilter::Write(hsOutputStream* stream, UInt32 flags)
{
	this->hsGStdSizeable::Write(stream, flags);
	stream->WriteSwap32(fMaskType);
}

void hsGMaskFilter::FilterPath(const AlphaMask::RawDraw* rd, const hsPath* path,
							   const hsMatrix* matrix, const hsGAttribute* attr) const
{
	hsRect		r;
	hsIntRect	bounds;

	path->GetBounds(&r, true);
	bounds.Set(hsFixedToFloorInt(r.fLeft), hsFixedToFloorInt(r.fTop),
			   hsFixedToCeilingInt(r.fRight), hsFixedToCeilingInt(r.fBottom));
	if (rd->fClip) {
		if (rd->fClip->IsEmpty() || bounds.IsEmpty())
			return;

		hsIntRect	clipBounds = rd->fClip->rgn().getBounds();

		if (bounds.Intersect(&clipBounds) == false)
			return;
	}

	hsPath		devPath;

	devPath.Translate(-hsIntToFixed(bounds.fLeft), -hsIntToFixed(bounds.fTop), path);

	hsTempMask	srcMask;
	hsTempMask	dstMask;
	hsGBitmap	bitmap;

	srcMask.fBounds = bounds;
	srcMask.fRowBytes = bounds.Width();
	srcMask.fMaskType = hsGMask::kAlpha_MaskType;
	srcMask.fImage = new UInt8[srcMask.GetImageSize()];
	::memset(srcMask.fImage, 0, bounds.Width() * bounds.Height());
	srcMask.GetBitmap(&bitmap);
	{
		SrcMode_AlphaBlitter	blitter(&bitmap);
		hsScanRegion			clip;

		clip.SetRect(0, 0, bounds.Width(), bounds.Height());
		HSScan::AntiFillPath(&devPath, &clip, &blitter, &blitter);
	}
	attr->GetMaskFilter()->Filter(matrix, &srcMask, &dstMask);

	hsTempRef<hsGRasterBlitter>	blitter(attr->ChooseColorBlitter(rd->fPixels,
														(hsGMask::Type)dstMask.fMaskType, rd->fMatrix));

	blitter->BlitMask(&dstMask, rd->fClip);
}
