// hsGHitTestDevice: a device that draws nothing but notes whether any
// drawing touched a target rectangle. It draws into a raster device whose
// pixels are the target, with a transfer mode that only records a hit.

#include "hsGHitTestDevice.h"
#include "hsGRasterDevice.h"
#include "hsGXferMode.h"
#include "hsGAttribute.h"
#include "hsExceptions.h"

class hsGHTDevice : public hsGRasterDevice {
	hsBool	fHit;
	hsBool	fRespectAlpha;
public:
			hsGHTDevice(hsBool respectAlpha) : fHit(false), fRespectAlpha(respectAlpha) {}

	hsBool	GetHit() const { return fHit; }
	void	SetHit(hsBool hit) { fHit = hit; }
	hsBool	GetRespectAlpha() const { return fRespectAlpha; }

	virtual void	DrawFull(const hsGAttribute* attr);
	virtual void	DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* attr);
	virtual void	DrawRect(const hsRect* r, const hsGAttribute* attr);
	virtual void	DrawPath(const hsPath* p, const hsGAttribute* attr);
	virtual void	DrawBitmap(const hsGBitmap* b, hsScalar x, hsScalar y, const hsGAttribute* attr);
	virtual void	DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y,
								  const hsGAttribute* attr);
	virtual void	DrawPosText(UInt32 length, const void* text,
								const hsPoint pos[], const hsVector tan[],
								const hsGAttribute* attr);
};

//	Records a hit for any covered pixel (with any alpha, if the device
//	respects alpha).
//
class HitTestXferMode : public hsGXferMode {
	hsGHTDevice*	fDevice;
public:
	HitTestXferMode(hsGHTDevice* device) : fDevice(device) {}

	virtual void	ResolveAlpha(int count, const UInt8 src[], UInt8 dst[], const hsGAlphaByte antialias[])
	{
		if (fDevice->GetHit() == false) {
			if (antialias) {
				for (int i = 0; i < count; i++)
					if (antialias[i] && (fDevice->GetRespectAlpha() == false || src[i])) {
						fDevice->SetHit(true);
						return;
					}
			} else {
				for (int i = 0; i < count; i++)
					if (fDevice->GetRespectAlpha() == false || src[i]) {
						fDevice->SetHit(true);
						return;
					}
			}
		}
	}
};

//	Puts a transfer mode in an attribute for the life of a block.
//
class hsGXferModeSwap {
	hsGAttribute*	fAttr;
	hsGXferMode*	fSaved;
public:
	hsGXferModeSwap(const hsGAttribute* attr, hsGXferMode* mode) : fAttr((hsGAttribute*)attr)
	{
		fSaved = fAttr->GetXferMode();
		hsRefCnt_SafeRef(fSaved);
		fAttr->SetXferMode(mode);
	}
	~hsGXferModeSwap()
	{
		fAttr->SetXferMode(fSaved);
		hsRefCnt_SafeUnRef(fSaved);
	}
};

void hsGHTDevice::DrawFull(const hsGAttribute* attr)
{
	HitTestXferMode	xfer(this);
	hsGXferModeSwap	swap(attr, &xfer);

	this->hsGRasterDevice::DrawFull(attr);
}

void hsGHTDevice::DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* attr)
{
	HitTestXferMode	xfer(this);
	hsGXferModeSwap	swap(attr, &xfer);

	this->hsGRasterDevice::DrawLine(start, stop, attr);
}

void hsGHTDevice::DrawRect(const hsRect* r, const hsGAttribute* attr)
{
	HitTestXferMode	xfer(this);
	hsGXferModeSwap	swap(attr, &xfer);

	this->hsGRasterDevice::DrawRect(r, attr);
}

void hsGHTDevice::DrawPath(const hsPath* p, const hsGAttribute* attr)
{
	HitTestXferMode	xfer(this);
	hsGXferModeSwap	swap(attr, &xfer);

	this->hsGRasterDevice::DrawPath(p, attr);
}

void hsGHTDevice::DrawBitmap(const hsGBitmap* b, hsScalar x, hsScalar y, const hsGAttribute* attr)
{
	HitTestXferMode	xfer(this);
	hsGXferModeSwap	swap(attr, &xfer);

	this->hsGRasterDevice::DrawBitmap(b, x, y, attr);
}

void hsGHTDevice::DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y,
								const hsGAttribute* attr)
{
	HitTestXferMode	xfer(this);
	hsGXferModeSwap	swap(attr, &xfer);

	this->hsGRasterDevice::DrawParamText(length, text, x, y, attr);
}

void hsGHTDevice::DrawPosText(UInt32 length, const void* text,
							  const hsPoint pos[], const hsVector tan[],
							  const hsGAttribute* attr)
{
	HitTestXferMode	xfer(this);
	hsGXferModeSwap	swap(attr, &xfer);

	this->hsGRasterDevice::DrawPosText(length, text, pos, tan, attr);
}

//////////////////////////////////////////////////////////////////////////////

hsGHitTestDevice::hsGHitTestDevice(const hsIntRect* target, hsBool respectAlpha)
{
	hsThrowIfNilParam(target);

	// (pixels it never writes to)
	hsGBitmap	bm;

	bm.SetConfig(hsGBitmap::kAlpha8Config);
	bm.fWidth = target->Width();
	bm.fHeight = target->Height();
	bm.fRowBytes = 0;
	bm.fImage = (void*)0x50FF8001;
	fHTDevice = new hsGHTDevice(respectAlpha);
	fHTDevice->SetOrigin(target->fLeft, target->fTop);
	fHTDevice->SetPixels(&bm);
}

hsGHitTestDevice::~hsGHitTestDevice()
{
	delete fHTDevice;
}

void hsGHitTestDevice::Reset()
{
	fHTDevice->SetHit(false);
}

hsBool hsGHitTestDevice::IsHit()
{
	return fHTDevice->GetHit();
}

void hsGHitTestDevice::Save()
{
	fHTDevice->Save();
}

void hsGHitTestDevice::SaveLayer(const hsRect* bounds, UInt32 flags, const hsGAttribute* attr)
{
	fHTDevice->SaveLayer(bounds, flags, attr);
}

void hsGHitTestDevice::Restore()
{
	fHTDevice->Restore();
}

void hsGHitTestDevice::Concat(const hsMatrix* matrix)
{
	fHTDevice->Concat(matrix);
}

hsMatrix* hsGHitTestDevice::GetTotalMatrix(hsMatrix* matrix)
{
	return fHTDevice->GetTotalMatrix(matrix);
}

void hsGHitTestDevice::PushInto(hsGDevice* target) const
{
	fHTDevice->PushInto(target);
}

void hsGHitTestDevice::ClipPath(const hsPath* path, hsBool applyCTM)
{
	fHTDevice->ClipPath(path, applyCTM);
}

void hsGHitTestDevice::DrawFull(const hsGAttribute* attr)
{
	fHTDevice->DrawFull(attr);
}

void hsGHitTestDevice::DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* attr)
{
	fHTDevice->DrawLine(start, stop, attr);
}

void hsGHitTestDevice::DrawRect(const hsRect* r, const hsGAttribute* attr)
{
	fHTDevice->DrawRect(r, attr);
}

void hsGHitTestDevice::DrawPath(const hsPath* p, const hsGAttribute* attr)
{
	fHTDevice->DrawPath(p, attr);
}

void hsGHitTestDevice::DrawBitmap(const hsGBitmap* b, hsScalar x, hsScalar y, const hsGAttribute* attr)
{
	fHTDevice->DrawBitmap(b, x, y, attr);
}

void hsGHitTestDevice::DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y,
									 const hsGAttribute* attr)
{
	fHTDevice->DrawParamText(length, text, x, y, attr);
}

void hsGHitTestDevice::DrawPosText(UInt32 length, const void* text,
								   const hsPoint pos[], const hsVector tan[],
								   const hsGAttribute* attr)
{
	fHTDevice->DrawPosText(length, text, pos, tan, attr);
}
