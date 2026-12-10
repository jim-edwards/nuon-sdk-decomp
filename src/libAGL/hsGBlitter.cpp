// hsGBlitter: the blitter base classes. A blitter fills spans; the clip
// blitters pass on only the parts of a span inside a rectangle or a
// region, and the raster blitter turns masks into spans with an alpha
// row (1-bit masks are first expanded to 8 bits).

#include "hsGBlitter.h"
#include "hsGMask.h"
#include "HSScan_Region.h"

void hsGBlitter::BlitTile(int y, int x, int width, int height)
{
	do {
		this->Blit(y++, x, width);
	} while (--height != 0);
}

hsGBitmap* hsGBlitter::JustAnOpaqueColor(UInt32* colorPtr)
{
	return nil;
}

//////////////////////////////////////////////////////////////////////////////

hsGNullBlitter::hsGNullBlitter(const hsGBitmap* device) : hsGRasterBlitter(device)
{
}

void hsGNullBlitter::Blit(int y, int x, int count)
{
}

void hsGNullBlitter::BlitTile(int y, int x, int width, int height)
{
}

//////////////////////////////////////////////////////////////////////////////

hsGBlitter* hsGRectClipBlitter::set(hsGBlitter* b, const hsIntRect& rect)
{
	fBlitter = b;
	fRect = rect;
	return this;
}

void hsGRectClipBlitter::Blit(int y, int x, int count)
{
	if (y < fRect.fTop || y >= fRect.fBottom)
		return;

	int	stop = x + count;

	if (x < fRect.fLeft)
		x = fRect.fLeft;
	if (stop > fRect.fRight)
		stop = fRect.fRight;
	if (stop > x)
		fBlitter->Blit(y, x, stop - x);
}

void hsGRectClipBlitter::BlitTile(int y, int x, int width, int height)
{
	hsIntRect	r = { x, y, x + width, y + height };

	if (r.Intersect(&fRect))
		fBlitter->BlitTile(r.fTop, r.fLeft, r.fRight - r.fLeft, r.fBottom - r.fTop);
}

//////////////////////////////////////////////////////////////////////////////

hsGBlitter* hsGRgnClipBlitter::set(hsGBlitter* b, const AlphaMask::Rgn& rgn)
{
	fBlitter = b;
	fSpan.reset(&rgn);
	return this;
}

void hsGRgnClipBlitter::Blit(int y, int x, int count)
{
	AlphaMask::Rgn::Spanerator&	span = fSpan;
	Int32		left = x;
	hsGBlitter*	blitter = fBlitter;
	Int32		stop = x + count;
	Int32		right = stop;

	while (span.clipSpan(y, left, right)) {
		blitter->Blit(y, left, right - left);
		if (right + 1 >= stop)
			break;
		left = right + 1;
		right = stop;
	}
}

void hsGRgnClipBlitter::BlitTile(int y, int x, int width, int height)
{
	while (height-- != 0) {
		hsGBlitter*	blitter = fBlitter;
		Int32		stop = x + width;
		AlphaMask::Rgn::Spanerator&	span = fSpan;
		Int32		left = x;
		Int32		right = stop;

		while (span.clipSpan(y, left, right)) {
			blitter->Blit(y, left, right - left);
			if (right + 1 >= stop)
				break;
			left = right + 1;
			right = stop;
		}
		y++;
	}
}

//////////////////////////////////////////////////////////////////////////////

hsGRasterBlitter::hsGRasterBlitter(const hsGBitmap* device) : fAA(nil), fDevice(*device)
{
	UInt32	flags = device->GetFlags() & (hsGBitmap::kOddFieldFlag | hsGBitmap::kEvenFieldFlag);

	if (flags != 0 && flags != 3) {
		fDoFields = true;
		if (flags == hsGBitmap::kOddFieldFlag)
			fFieldSkip = 0;
		else
			fFieldSkip = 1;
	} else {
		fFieldSkip = -1;
		fDoFields = false;
	}
}

void hsGRasterBlitter::SetDevice(const hsGBitmap* device)
{
	fDevice = *device;

	UInt32	flags = device->GetFlags() & (hsGBitmap::kOddFieldFlag | hsGBitmap::kEvenFieldFlag);

	if (flags != 0 && flags != 3) {
		fDoFields = true;
		if (flags == hsGBitmap::kOddFieldFlag)
			fFieldSkip = 0;
		else
			fFieldSkip = 1;
	} else {
		fFieldSkip = -1;
		fDoFields = false;
	}
}

hsBool hsGRasterBlitter::SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType)
{
	return false;
}

//	Expand a 1-bit mask into an 8-bit one and blit that.
//
static void DoBWMask(hsGRasterBlitter* blitter, const hsGMask* mask, const hsScanRegion* clip)
{
	hsTempMask	alphaMask;
	int			rowBytes = (mask->fBounds.Width() + 7) & ~7;
	int			height = mask->fBounds.Height();

	alphaMask.fBounds = mask->fBounds;
	alphaMask.fRowBytes = rowBytes;
	alphaMask.fMaskType = hsGMask::kAlpha_MaskType;
	alphaMask.fImage = new UInt8[alphaMask.GetImageSize()];

	const UInt8*	src = mask->fImage;
	UInt8*			dst = alphaMask.fImage;

	rowBytes >>= 3;
	for (int y = 0; y < height; y++) {
		for (int i = 0; i < rowBytes; i++) {
			unsigned	bits = src[i];

			dst[0] = (bits & 0x80) ? 0xFF : 0;
			dst[1] = (bits & 0x40) ? 0xFF : 0;
			dst[2] = (bits & 0x20) ? 0xFF : 0;
			dst[3] = (bits & 0x10) ? 0xFF : 0;
			dst[4] = (bits & 0x08) ? 0xFF : 0;
			dst[5] = (bits & 0x04) ? 0xFF : 0;
			dst[6] = (bits & 0x02) ? 0xFF : 0;
			dst[7] = -(bits & 1);		// 0xFF or 0
			dst += 8;
		}
		src += mask->fRowBytes;
	}
	blitter->BlitMask(&alphaMask, clip);
}

void hsGRasterBlitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
{
	if (mask->GetMaskType() == hsGMask::kBW_MaskType) {
		DoBWMask(this, mask, clip);
		return;
	}

	hsIntRect	bounds = mask->fBounds;

	if (clip) {
		hsIntRect	clipBounds = clip->rgn().getBounds();

		if (clip->IsRect())
			clip = nil;
		if (bounds.Intersect(&clipBounds) == false)
			return;
	}

	hsGAlphaByte*	alpha = mask->fImage + (bounds.fTop - mask->fBounds.fTop) * mask->fRowBytes;

	alpha += bounds.fLeft - mask->fBounds.fLeft;

	int	left = bounds.fLeft;

	if (clip == nil) {
		int	width = bounds.fRight - left;

		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			this->SetAlpha(alpha);
			this->Blit(y, left, width);
			alpha += mask->fRowBytes;
		}
	} else {
		alpha -= left;
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			Int32	l = bounds.fLeft;
			Int32	r = bounds.fRight;

			while (clip->rgn().clipSpan(y, l, r)) {
				this->SetAlpha(alpha + l);
				this->Blit(y, l, r - l);
				if (r + 1 >= bounds.fRight)
					break;
				l = r + 1;
				r = bounds.fRight;
			}
			alpha += mask->fRowBytes;
		}
	}
}

void hsGRasterBlitter::BlitLCDMask(const hsGMask* mask, const hsScanRegion* clip, int lcd)
{
	this->BlitMask(mask, clip);
}
