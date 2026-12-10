// hsGMask: a mask's image size, and a bitmap that shows its image.

#include "hsGMask.h"
#include "hsGBitmap.h"

UInt32 hsGMask::GetImageSize() const
{
	UInt32 size = fBounds.Height() * fRowBytes;

	if (fMaskType == kA3D_MaskType)		// a plane for each of R, G, B
		size *= 3;
	return size;
}

void hsGMask::GetBitmap(hsGBitmap* bm) const
{
	bm->SetConfig(hsGBitmap::kAlpha8Config);
	bm->fWidth = fBounds.Width();
	bm->fHeight = fBounds.Height();
	bm->fRowBytes = fRowBytes;
	bm->fImage = fImage;
}
