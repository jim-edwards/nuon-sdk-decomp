// hsGOffscreenDevice: a raster device over an offscreen of a given size
// and pixel depth. NUON has no screen to copy it to, nor pixel handles.

#include "hsGOffscreenDevice.h"

hsGOffscreenDevice::hsGOffscreenDevice()
{
	fPixels = nil;
}

hsGOffscreenDevice::hsGOffscreenDevice(int width, int height, int pixelSize)
{
	fPixels = nil;
	this->SetSize(width, height, pixelSize);
}

hsGOffscreenDevice::~hsGOffscreenDevice()
{
	if (fPixels)
		fOffscreen.UnlockPixels();
}

void hsGOffscreenDevice::SetSize(int width, int height, int pixelSize)
{
	if (fBounds.Width() == width && fBounds.Height() == height &&
	    (pixelSize == 0 || pixelSize == (int)fOffscreen.GetDimensions(nil, nil, nil)))
		return;

	fBounds.Set(0, 0, width, height);
	if (fPixels)
		fOffscreen.UnlockPixels();
	fOffscreen.UseRect(&fBounds, pixelSize, pixelSize == 4);
	fPixels = fOffscreen.LockPixels();
	pixelSize = fOffscreen.GetDimensions(nil, nil, nil);

	hsGBitmap	bm;

	fOffscreen.GetBitmap(&bm);
	if (pixelSize == 8) {
		bm.SetColorTable(new hsGColorTable);
		bm.GetColorTable()->UnRef();
		bm.GetColorTable()->SetDefaultColorTable();
	}
	this->hsGRasterDevice::SetPixels(&bm);
}

void hsGOffscreenDevice::CopyToScreen(int x, int y, void* screen, hsBool doDither)
{
}

void hsGOffscreenDevice::CopyToScreen(const hsIntRect* src, const hsIntRect* dst,
				      void* screen, hsBool doDither)
{
}

// (its pixels are its own)
void hsGOffscreenDevice::SetPixels(const hsGBitmap* pixels)
{
}

void hsGOffscreenDevice::SetPixelHandle(void* handle)
{
}
