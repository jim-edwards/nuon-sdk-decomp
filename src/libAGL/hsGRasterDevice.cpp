// hsGRasterDevice.cpp: the device that draws into a bitmap. The device
// keeps a RawDraw pointed at its bitmap, total matrix and total clip;
// saved layers draw into bitmaps of their own and are blitted back on
// Restore().

// The original emits the header's inline getters (GetHandler, GetClipRgn,
// GetCursorHandler) as global functions at the end of the object.
#pragma implementation "hsGRasterDevice.h"

#include "hsGRasterDevice.h"
#include "hsGCursorHandler.h"
#include "hsGAttribute.h"
#include "hsGImageFilter.h"
#include "hsGColorTable.h"
#include "hsGBlitter.h"
#include "hsExceptions.h"

// The device's stack of views, from hsGDevice.cpp.
class hsGDevice_PathElem {
public:
	hsGDevice_PathElem*	fNext;
	hsPath				fPath;
};

class hsGDevice_Data {
public:
	hsGDevice_Data*		fPrev;
	hsMatrix			fMatrix;
	hsGDevice_PathElem*	fClip;
};

//////////////////////////////////////////////////////////////////////////////

//	Hides the cursor the first time something draws over it, and puts it
//	back when the drawing is done.
//
class hsGTmpCursorHandler : public HSScanHandler {
	hsGCursorHandler*	fCursor;
	HSScanHandler*		fPrevHandler;
	AlphaMask::RawDraw*	fRD;
	hsBool				fRemoved;
	hsBool				fVisible;
public:
					hsGTmpCursorHandler(hsGCursorHandler* cursor, AlphaMask::RawDraw* rd);
	virtual			~hsGTmpCursorHandler();

	virtual hsBool	HandleIntRect(const hsIntRect* r, const hsScanRegion* clip);
};

hsGTmpCursorHandler::hsGTmpCursorHandler(hsGCursorHandler* cursor, AlphaMask::RawDraw* rd)
{
	fRemoved = false;
	fVisible = false;
	if (cursor && (fVisible = cursor->IsCursorVisible()) != false) {
		fCursor = cursor;
		fRD = rd;
		fPrevHandler = rd->fHandler;
		rd->fHandler = this;
	}
}

hsGTmpCursorHandler::~hsGTmpCursorHandler()
{
	if (fVisible) {
		if (fRemoved)
			fCursor->RestoreCursor();
		fRD->fHandler = fPrevHandler;
	}
}

hsBool hsGTmpCursorHandler::HandleIntRect(const hsIntRect* r, const hsScanRegion* clip)
{
	if (fRemoved == false) {
		hsIntRect	bounds = *r;
		hsIntRect	tmp;

		if (clip) {
			if (clip->IsEmpty())
				goto PASS_ON;
			(void)clip->GetRect(&tmp);
			if (bounds.Intersect(&tmp) == false)
				goto PASS_ON;
		}
		fCursor->GetCursorBounds(&tmp);
		if (bounds && tmp) {
			fCursor->RemoveCursor();
			fRemoved = true;
		}
	}
PASS_ON:
	return fPrevHandler ? fPrevHandler->HandleIntRect(r, clip) != 0 : false;
}

//////////////////////////////////////////////////////////////////////////////

class hsGRasterLayer {
public:
	hsGRasterLayer*		fNext;
	hsGDevice_Data*		fData;
	hsGAttribute*		fAttr;
	hsGBitmap			fBitmap;
	hsIntPoint			fOrigin;

			hsGRasterLayer(const hsGBitmap* device, const hsIntRect* bounds, UInt32 flags, const hsGAttribute* attr);
			~hsGRasterLayer();
};

//////////////////////////////////////////////////////////////////////////////

hsGRasterDevice::hsGRasterDevice() : fTotalClipDirty(true), fWeOwnTheImage(false),
	fTotalMatrixDirty(true), fCursorHandler(nil)
{
	fOrigin.Set(0, 0);
	fLayerOrigin.Set(0, 0);
	fPixels.fWidth = 0;
	fPixels.fHeight = 0;
	fPixels.fImage = nil;
	fRD.fPixels = &fPixels;
	fRD.fHandler = nil;
	fRD.fMatrix = &fTotalMatrix;
	fRD.fClip = &fTotalClip;
	fClipRgn = nil;
	fCurrLayer = nil;
}

hsGRasterDevice::~hsGRasterDevice()
{
	hsRefCnt_SafeUnRef(fCursorHandler);
	hsRefCnt_SafeUnRef(fRD.fHandler);

	while (fCurrLayer) {
		hsGRasterLayer*	next = fCurrLayer->fNext;
		delete fCurrLayer;
		fCurrLayer = next;
	}
	if (fWeOwnTheImage)
		HSMemory::Delete(fPixels.fImage);
}

void hsGRasterDevice::SetCursorHandler(hsGCursorHandler* cursor)
{
	hsRefCnt_SafeAssign(fCursorHandler, cursor);
}

void hsGRasterDevice::SaveLayer(const hsRect* bounds, UInt32 flags, const hsGAttribute* attr)
{
	this->CheckDirtyMatrixClip();

	hsGBitmap	bitmap;
	hsIntRect	clipBounds, layerBounds;

	(void)this->GetTotalClip()->GetRect(&clipBounds);
	if (bounds) {
		hsMatrix	matrix;
		hsRect		r;

		this->GetTotalMatrix(&matrix)->MapRect(bounds, &r);
		r.RoundOut(&layerBounds);
		layerBounds.Intersect(&clipBounds);
	}
	else
		layerBounds = clipBounds;

	try {
		hsGRasterLayer*	layer = new hsGRasterLayer(fRD.fPixels, &layerBounds, flags, attr);

		layer->fNext = fCurrLayer;
		layer->fData = fData;
		fCurrLayer = layer;
		fLayerOrigin.fX += layer->fOrigin.fX;
		fLayerOrigin.fY += layer->fOrigin.fY;
		fRD.fPixels = &layer->fBitmap;
		fTotalMatrixDirty = true;
		fTotalClipDirty = true;
	}
	catch (...) {
	}
	this->Save();
}

static hsBool HandleImageFilter(hsGImageFilter* filter, const hsGBitmap* src, hsGBitmap* dst)
{
	hsIntRect	srcBounds, dstBounds;

	srcBounds.Set(0, 0, src->fWidth, src->fHeight);
	if (filter->FilterBounds(&srcBounds, &dstBounds) == false)
		return false;
	dst->SetConfig(hsGBitmap::kARGB32Config);
	dst->fWidth = dstBounds.fRight - dstBounds.fLeft;
	dst->fHeight = dstBounds.fBottom - dstBounds.fTop;
	dst->fRowBytes = dst->fWidth << 2;
	dst->fImage = HSMemory::SoftNew(dst->ImageSize());
	if (dst->fImage == nil)
		return false;
	if (filter->FilterImage(src, dst))
		return true;
	HSMemory::Delete(dst->fImage);
	return false;
}

void hsGRasterDevice::Restore()
{
	hsGDevice::Restore();
	fTotalMatrixDirty = true;
	fTotalClipDirty = true;

	if (fCurrLayer && fCurrLayer->fData == fData) {
		hsGAttribute		defaultAttr;
		hsGRasterLayer*		prev = fCurrLayer->fNext;
		const hsGAttribute*	attr = fCurrLayer->fAttr;

		if (attr == nil)
			attr = &defaultAttr;

		if (prev)
			fRD.fPixels = &prev->fBitmap;
		else
			fRD.fPixels = &fPixels;
		fLayerOrigin -= fCurrLayer->fOrigin;
		fTotalMatrixDirty = true;
		fTotalClipDirty = true;

		const hsGBitmap*	src = &fCurrLayer->fBitmap;
		hsGBitmap			filtered;

		filtered.fImage = nil;
		if (attr->GetImageFilter() && HandleImageFilter(attr->GetImageFilter(), src, &filtered))
			src = &filtered;
		hsGSpriteBlitter::BlitSprite(fRD.fPixels, src, fCurrLayer->fOrigin.fX, fCurrLayer->fOrigin.fY,
									attr->GetColor(), attr->GetXferMode(), this->GetTotalClip(), nil);
		HSMemory::Delete(filtered.fImage);
		delete fCurrLayer;
		fCurrLayer = prev;
	}
}

void hsGRasterDevice::Concat(const hsMatrix* matrix)
{
	hsGDevice::Concat(matrix);
	fTotalMatrixDirty = true;
}

void hsGRasterDevice::ClipPath(const hsPath* path, hsBool applyCTM)
{
	hsGDevice::ClipPath(path, applyCTM);
	fTotalClipDirty = true;
}

hsMatrix* hsGRasterDevice::GetTotalMatrix(hsMatrix* matrix)
{
	if (matrix) {
		hsGDevice::GetTotalMatrix(matrix);
		matrix->Translate(hsIntToFixed(-fOrigin.fX - fLayerOrigin.fX), hsIntToFixed(-fOrigin.fY - fLayerOrigin.fY));
	}
	return matrix;
}

void hsGRasterDevice::GetOrigin(hsIntPoint* origin) const
{
	if (origin) {
		origin->fX = fOrigin.fX;
		origin->fY = fOrigin.fY;
	}
}

void hsGRasterDevice::SetOrigin(int x, int y)
{
	if (fOrigin.fX != x || fOrigin.fY != y) {
		fTotalMatrixDirty = true;
		fOrigin.fX = x;
		fOrigin.fY = y;
	}
}

hsGBitmap* hsGRasterDevice::GetPixels(hsGBitmap* pixels) const
{
	if (pixels)
		*pixels = fPixels;
	return pixels;
}

void hsGRasterDevice::SetPixels(const hsGBitmap* pixels)
{
	if (fWeOwnTheImage) {
		HSMemory::Delete(fPixels.fImage);
		fWeOwnTheImage = false;
	}
	if (pixels) {
		if (fPixels.fWidth != pixels->fWidth || fPixels.fHeight != pixels->fHeight)
			fTotalClipDirty = true;
		fPixels = *pixels;
		if (pixels->fImage == nil) {
			fPixels.fImage = HSMemory::New(pixels->ImageSize());
			fWeOwnTheImage = true;
		}
	}
}

hsGBitmap::Config hsGRasterDevice::GetBounds(hsIntRect* bounds) const
{
	if (bounds)
		bounds->Set(fOrigin.fX, fOrigin.fY, fOrigin.fX + fPixels.fWidth, fOrigin.fY + fPixels.fHeight);
	return fPixels.GetConfig();
}

void hsGRasterDevice::SetBounds(const hsIntRect* bounds, hsGBitmap::Config config)
{
	hsGBitmap	pixels(config);

	pixels.fWidth = bounds->Width();
	pixels.fHeight = bounds->Height();
	pixels.fRowBytes = (pixels.GetPixelSize() * pixels.fWidth + 31) >> 5 << 2;
	pixels.fImage = nil;
	if (config == hsGBitmap::kIndex8Config) {
		hsGColorTable*	ctable = new hsGColorTable;

		ctable->SetDefaultColorTable();
		pixels.SetColorTable(ctable);
		ctable->UnRef();
	}
	this->SetOrigin(bounds->fLeft, bounds->fTop);
	this->SetPixels(&pixels);
}

void hsGRasterDevice::SetClipRgn(const hsScanRegion* clip)
{
	if (fClipRgn || clip) {
		fClipRgn = clip;
		fTotalClipDirty = true;
	}
}

void hsGRasterDevice::SetHandler(HSScanHandler* handler)
{
	hsRefCnt_SafeAssign(fRD.fHandler, handler);
}

void hsGRasterDevice::Scroll(const hsIntRect* srcRect, int dx, int dy, hsScanRegion* dirty)
{
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.scroll(*srcRect, dx, dy, dirty);
}

void hsGRasterDevice::Erase(const hsGColor* color)
{
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	fRD.erase(*color);
}

void hsGRasterDevice::Erase()
{
	hsGColor	color = { 0, 0, 0, 0 };

	this->Erase(&color);
}

void hsGRasterDevice::Erase(hsGColorValue red, hsGColorValue green, hsGColorValue blue)
{
	hsGColor	color;

	color.SetARGB(0xFFFF, red, green, blue);

	this->Erase(&color);
}

void hsGRasterDevice::Erase(hsGColorValue alpha, hsGColorValue red, hsGColorValue green, hsGColorValue blue)
{
	hsGColor	color;

	color.SetARGB(alpha, red, green, blue);

	this->Erase(&color);
}

//////////////////////////////////////////////////////////////////////////////

//	An attribute with an image filter draws into a layer of its own; the
//	filter runs when the layer is restored.
//
class hsGImageFilterLayer {
	hsGDevice*		fDevice;
	hsGAttribute*	fAttr;
	hsGImageFilter*	fFilter;
public:
	hsGImageFilterLayer(hsGDevice* device, const hsGAttribute* attr)
	{
		fFilter = attr->GetImageFilter();
		if (fFilter) {
			fDevice = device;
			fAttr = (hsGAttribute*)attr;
			fFilter->Ref();
			device->SaveLayer(nil, hsGDevice::kTranspLayer | hsGDevice::k32BitConfigLayer, attr);
			fAttr->SetImageFilter(nil);
		}
	}
	~hsGImageFilterLayer()
	{
		if (fFilter) {
			fAttr->SetImageFilter(fFilter);
			fDevice->Restore();
			fFilter->UnRef();
		}
	}
};

void hsGRasterDevice::DrawFull(const hsGAttribute* attr)
{
	hsGImageFilterLayer	layer(this, attr);
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawFull();
}

void hsGRasterDevice::DrawLine(const hsPoint* start, const hsPoint* stop, const hsGAttribute* attr)
{
	hsGImageFilterLayer	layer(this, attr);
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawLine(*start, *stop);
}

void hsGRasterDevice::DrawRect(const hsRect* r, const hsGAttribute* attr)
{
	hsGImageFilterLayer	layer(this, attr);
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawRect(*r);
}

void hsGRasterDevice::DrawPath(const hsPath* p, const hsGAttribute* attr)
{
	hsGImageFilterLayer	layer(this, attr);
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawPath(*p);
}

void hsGRasterDevice::DrawBitmap(const hsGBitmap* b, hsScalar x, hsScalar y, const hsGAttribute* attr)
{
	hsGImageFilterLayer	layer(this, attr);
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawBitmap(*b, x, y);
}

void hsGRasterDevice::DrawParamText(UInt32 length, const void* text, hsScalar x, hsScalar y,
									const hsGAttribute* attr)
{
	hsGImageFilterLayer	layer(this, attr);
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawText(length, text, x, y);
}

void hsGRasterDevice::DrawPosText(UInt32 length, const void* text,
								  const hsPoint pos[], const hsVector tan[],
								  const hsGAttribute* attr)
{
	hsGImageFilterLayer	layer(this, attr);
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawPosText(length, text, pos, tan);
}

void hsGRasterDevice::DrawFastText(UInt32 length, const UInt8 text[], hsPoint* loc,
								   const hsScalar underline[2], const hsGAttribute* attr)
{
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	fRD.fAttr = attr;
	fRD.drawAsciiText(length, text, loc, underline);
}

void hsGRasterDevice::DrawSprite(const hsGBitmap* b, int x, int y, const hsGAttribute* a)
{
	hsGTmpCursorHandler	tmpCursor(fCursorHandler, &fRD);

	this->CheckDirtyMatrixClip();
	hsGSpriteBlitter::BlitSprite(fRD.fPixels, b, x - fOrigin.fX - fLayerOrigin.fX, y - fOrigin.fY - fLayerOrigin.fY,
								a->GetColor(), a->GetXferMode(), fRD.fClip, nil);
}

const hsScanRegion* hsGRasterDevice::GetTotalClip()
{
	this->CheckDirtyMatrixClip();
	return fRD.fClip;
}

void hsGRasterDevice::CheckDirtyMatrixClip()
{
	if (fTotalClipDirty) {
		hsIntRect	r;

		r.Set(fLayerOrigin.fX, fLayerOrigin.fY,
			  fLayerOrigin.fX + fRD.fPixels->fWidth, fLayerOrigin.fY + fRD.fPixels->fHeight);
		fTotalClip.SetRect(&r);
		if (fClipRgn)
			fTotalClip.Intersect(fClipRgn);

		for (hsGDevice_Data* data = fData; data; data = data->fPrev)
			for (hsGDevice_PathElem* elem = data->fClip; elem; elem = elem->fNext)
				fTotalClip.SetPath(&elem->fPath, hsScanRegion::kIntersect_Mode);

		if (fLayerOrigin.fX || fLayerOrigin.fY)
			fTotalClip.Offset(-fLayerOrigin.fX, -fLayerOrigin.fY);
		fTotalClipDirty = false;
	}
	if (fTotalMatrixDirty) {
		this->GetTotalMatrix(&fTotalMatrix);
		fTotalMatrixDirty = false;
	}
}

//////////////////////////////////////////////////////////////////////////////

hsGRasterLayer::hsGRasterLayer(const hsGBitmap* device, const hsIntRect* bounds, UInt32 flags, const hsGAttribute* attr)
{
	hsBool				transp = flags & hsGDevice::kTranspLayer;
	hsGBitmap::Config	config;

	fNext = nil;
	fOrigin.Set(bounds->fLeft, bounds->fTop);

	flags &= hsGDevice::kLayerConfigMask;
	if (flags == hsGDevice::kDeviceConfigLayer)
		config = device->GetConfig();
	else if (flags == hsGDevice::k32BitConfigLayer)
		config = hsGBitmap::kRGB32Config;
	else if (flags == hsGDevice::kAlphaConfigLayer)
		config = hsGBitmap::kAlpha8Config;
	else
		hsThrowError(hsError::kBadParam);
	if (transp && config != hsGBitmap::kAlpha8Config)
		config = hsGBitmap::kARGB32Config;

	fBitmap.SetConfig(config);
	if (config == hsGBitmap::kIndex8Config) {
		fBitmap.SetConfig(config);	// (the original sets it twice)
		fBitmap.SetColorTable(device->GetColorTable());
	}
	fBitmap.fWidth = bounds->fRight - bounds->fLeft;
	fBitmap.fHeight = bounds->fBottom - bounds->fTop;
	fBitmap.fRowBytes = ((fBitmap.fWidth + 3) & ~3) << (fBitmap.GetPixelSize() >> 4);
	fBitmap.fImage = HSMemory::New(fBitmap.ImageSize());
	if (transp) {
		hsGColor	clear = { 0, 0, 0, 0 };

		fBitmap.Erase(&clear);
	}
	fAttr = (hsGAttribute*)attr;
	hsRefCnt_SafeRef(fAttr);
}

hsGRasterLayer::~hsGRasterLayer()
{
	hsRefCnt_SafeUnRef(fAttr);
	HSMemory::Delete(fBitmap.fImage);
}
