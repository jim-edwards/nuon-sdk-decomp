// hsGCursorHandler: a software cursor drawn into a bitmap. Before the
// cursor is drawn, the pixels under it are saved in fBackgroundImage, and
// they're put back when it is hidden or moves.

#include "hsGCursorHandler.h"
#include "HSScan.h"
#include "hsExceptions.h"

hsGCursorHandler::hsGCursorHandler(const hsGBitmap* pixels)
{
	fPixels = *pixels;
	fCursorShowCount = 0;
	fCursorLoc.Set(0, 0);
	fCursorImage.fImage = nil;
	fBackgroundImage.fImage = nil;
	fCursorColor.SetARGB(0xFFFF, 0, 0, 0);
	fBG2DevBlitter = nil;
	fDev2BGBlitter = nil;
	fCurs2DevBlitter = nil;
}

hsGCursorHandler::~hsGCursorHandler()
{
	hsRefCnt_SafeUnRef(fBG2DevBlitter);
	hsRefCnt_SafeUnRef(fDev2BGBlitter);
	hsRefCnt_SafeUnRef(fCurs2DevBlitter);
	if (fBackgroundImage.fImage)
		delete[] (UInt32*)fBackgroundImage.fImage;
}

void hsGCursorHandler::GetCursorLoc(hsIntPoint* loc) const
{
	if (loc)
		*loc = fCursorLoc;
}

void hsGCursorHandler::SetCursorLoc(const hsIntPoint* loc)
{
	if (loc)
		this->SetCursorLoc(loc->fX, loc->fY);
}

// value, kept within 0 to max - 1
static inline int Pin(int value, int max)
{
	if (value < 0)
		value = 0;
	else if (value >= max)
		value = max - 1;
	return value;
}

void hsGCursorHandler::SetCursorLoc(int x, int y)
{
	x = Pin(x, fPixels.fWidth);
	y = Pin(y, fPixels.fHeight);

	hsIntPoint	newLoc = { x, y };

	if (fCursorLoc != newLoc) {
		this->RemoveCursor();
		fCursorLoc = newLoc;
		this->RestoreCursor();
	}
}

// The bytes in a row of width pixels of pixelSize bits
static inline UInt32 RowBytes(UInt32 width, int pixelSize)
{
	switch (pixelSize) {
	case 32:
		return width << 2;
	case 16:
		return width << 1;
	case 8:
		return width;
	}
	hsThrowError(hsError::kInternal);
	return 0;
}

void hsGCursorHandler::SetCursorImage(const hsGBitmap* image, int hotX, int hotY)
{
	if (image) {
		this->RemoveCursor();
		fCursorImage = *image;
		if (fBackgroundImage.fImage)
			delete[] (UInt32*)fBackgroundImage.fImage;
		fBackgroundImage.SetConfig(fPixels.GetConfig());
		fBackgroundImage.SetColorTable(fPixels.GetColorTable());
		fBackgroundImage.fWidth = image->fWidth;
		fBackgroundImage.fHeight = image->fHeight;
		fBackgroundImage.fRowBytes = RowBytes(fBackgroundImage.fWidth, fBackgroundImage.GetPixelSize());
		fBackgroundImage.fImage = new UInt32[(fBackgroundImage.ImageSize() + 3) >> 2];
		this->ChooseNewBlitters();
		this->RestoreCursor();
	}
	fCursorHotSpot.Set(hotX, hotY);
}

void hsGCursorHandler::ShowCursor()
{
	if (++fCursorShowCount == 1)
		this->RestoreCursor();
}

void hsGCursorHandler::HideCursor()
{
	if (--fCursorShowCount == 0)
		this->RemoveCursor();
}

void hsGCursorHandler::MoveCursor(int dx, int dy)
{
	this->SetCursorLoc(fCursorLoc.fX + dx, fCursorLoc.fY + dy);
}

hsBool hsGCursorHandler::IsCursorVisible() const
{
	return fCursorShowCount > 0;
}

hsIntRect* hsGCursorHandler::GetCursorBounds(hsIntRect* bounds) const
{
	if (bounds) {
		bounds->fLeft = fCursorLoc.fX - fCursorHotSpot.fX;
		bounds->fTop = fCursorLoc.fY - fCursorHotSpot.fY;
		bounds->fRight = bounds->fLeft + fCursorImage.fWidth;
		bounds->fBottom = bounds->fTop + fCursorImage.fHeight;
	}
	return bounds;
}

void hsGCursorHandler::ChooseNewBlitters()
{
	hsRefCnt_SafeUnRef(fBG2DevBlitter);
	hsRefCnt_SafeUnRef(fDev2BGBlitter);
	hsRefCnt_SafeUnRef(fCurs2DevBlitter);

	hsGColor	opaque;

	opaque.SetARGB(0xFFFF, 0, 0, 0);

	fBG2DevBlitter = hsGSpriteBlitter::ChooseBlitter(&fPixels, &fBackgroundImage, 0, 0, &opaque, nil);
	fDev2BGBlitter = hsGSpriteBlitter::ChooseBlitter(&fBackgroundImage, &fPixels, 0, 0, &opaque, nil);
	fCurs2DevBlitter = hsGSpriteBlitter::ChooseBlitter(&fPixels, &fCursorImage, 0, 0, &fCursorColor, nil);
}

void hsGCursorHandler::RemoveCursor()
{
	if (!this->IsCursorVisible() || fCursorImage.fImage == nil)
		return;

	hsScanRegion	clip;
	hsIntRect		bounds;

	this->GetCursorBounds(&bounds);

	hsGColor	opaque;

	opaque.SetARGB(0xFFFF, 0, 0, 0);

	clip.SetRect(0, 0, fPixels.fWidth, fPixels.fHeight);
	hsGSpriteBlitter::BlitSprite(&fPixels, &fBackgroundImage, bounds.fLeft, bounds.fTop,
								&opaque, nil, &clip, fBG2DevBlitter);
}

void hsGCursorHandler::RestoreCursor()
{
	if (!this->IsCursorVisible() || fCursorImage.fImage == nil)
		return;

	hsScanRegion	clip;
	hsIntRect		bounds;

	this->GetCursorBounds(&bounds);

	hsGColor	opaque;

	opaque.SetARGB(0xFFFF, 0, 0, 0);

	clip.SetRect(0, 0, fPixels.fWidth, fPixels.fHeight);
	hsGSpriteBlitter::BlitSprite(&fBackgroundImage, &fPixels, -bounds.fLeft, -bounds.fTop,
								&opaque, nil, nil, fDev2BGBlitter);
	hsGSpriteBlitter::BlitSprite(&fPixels, &fCursorImage, bounds.fLeft, bounds.fTop,
								&fCursorColor, nil, &clip, fCurs2DevBlitter);
}
