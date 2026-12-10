// hsGBounder: a device that draws nothing and remembers the bounds of
// what was drawn into it (within the clip, if asked).

#include "hsGBounder.h"

hsGBounder::hsGBounder(hsBool respectClip)
{
	fDevice.SetHandler(this);
	this->Reset(respectClip);
}

hsBool hsGBounder::HandleIntRect(const hsIntRect* r, const hsScanRegion* clip)
{
	hsIntRect	bounds = *r;

	if (fRespectClip && clip) {
		hsIntRect	clipBounds;

		if (clip->IsEmpty())
			return true;
		clip->GetRect(&clipBounds);
		if (bounds.Intersect(&clipBounds) == false)
			return true;
	}
	if (bounds.IsEmpty())
		return true;
	if (fIsEmpty) {
		fBounds = bounds;
		fIsEmpty = false;
	} else
		fBounds.Union(&bounds);
	return true;
}

void hsGBounder::Reset(hsBool respectClip)
{
	fIsEmpty = true;

	// (pixels it never writes to)
	hsGBitmap	bm(hsGBitmap::kRGB32Config);

	bm.fWidth = 0x7FFF;
	bm.fHeight = 0x7FFF;
	bm.fRowBytes = 0;
	bm.fImage = (void*)0x50FF8001;
	fRespectClip = respectClip;
	fDevice.SetPixels(&bm);
}

hsBool hsGBounder::GetBounds(hsIntRect* bounds)
{
	if (fIsEmpty)
		return false;
	if (bounds)
		*bounds = fBounds;
	return true;
}
