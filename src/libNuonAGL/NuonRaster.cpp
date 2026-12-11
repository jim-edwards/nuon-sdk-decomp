// NuonRaster: an AGL raster device that draws into an app pixmap and shows
// it on a NUON video channel through the channel manager, with a bounder
// that collects the area drawn since the last update. Built without
// optimization, like the rest of the original's debugging build of this
// file.

#include <stdio.h>
#include <stdlib.h>
#include "NuonRaster.h"

NuonChannelManager*	NuonRaster::mChannelMgr = NULL;
int					NuonRaster::mChannelManagerUsers = 0;
NuonYccColorTable*	NuonRaster::mDitherColorTable = NULL;

hsBool NuonBounder::HandleIntRect(const hsIntRect* r, const hsScanRegion* clip)
{
	if (!r->IsEmpty())
	{	if (fIsEmpty)
		{	fBounds = *r;
			fIsEmpty = false;
		}
		else
			fBounds.Union(r);
	}
	return false;
}

NuonRaster::NuonRaster(NuonChannelManager* mgr, unsigned ctrlFlags, unsigned whichChannel,
						int width, int height, int depth, int sourceDepth, void* frameBuf, void* appBuf)
{
	mWidth = width;
	mHeight = height;
	mFlags = 0;
	mCtrlFlags = ctrlFlags;
	mWhichChannel = whichChannel;
	mUserID = 0;
	mDepth = 0;
	mSourceDepth = -1;
	mClut = NULL;
	mBounder = NULL;

	mChannelMgr = mgr;
	mChannelManagerUsers++;
	mUserID = mChannelMgr->InitChannel(mWhichChannel);

	mBounder = new NuonBounder;
	SetHandler(mBounder);
	mBounder->Reset();

	mAppPixmap.memP = mDisplayPixmap.memP = NULL;

	SetDepth(depth, frameBuf);
	if ((mCtrlFlags & kInitDefaultBitmap) || sourceDepth <= 7 || appBuf != NULL)
		SetSourcePixmap(sourceDepth, width, height, appBuf, NULL);
	else
	{	mFlags &= ~kBitmapInitialized;
		mSourceDepth = sourceDepth;
	}

	int	status = mChannelMgr->ConfigChannel(mUserID, &mDisplayPixmap, mWhichChannel);

	if (depth == 8)
	{	mClut = new NuonYccColorTable(0);
		if (mCtrlFlags & kInitDefaultColor)
			SetDefaultClut();
	}
}

NuonRaster::~NuonRaster()
{
	mChannelMgr->ReleaseChannel(mUserID, mWhichChannel);
	if (mFlags & kOwnAppPixmap)
		mAppPixmap.properties |= eNeedsFreeing;
	if (mSourceDepth)
		mChannelMgr->ReleasePixmaps(&mAppPixmap, 1);
	if (mFlags & kOwnDisplayPixmap)
		mDisplayPixmap.properties |= eNeedsFreeing;
	mChannelMgr->ReleasePixmaps(&mDisplayPixmap, (mFlags & kIsDoubleBuffered) ? 2 : 1);
	hsRefCnt_SafeUnRef(mClut);
	hsRefCnt_SafeUnRef(mBounder);
	mChannelManagerUsers--;
}

int NuonRaster::SetSourcePixmap(int depth, int width, int height, void* bitmapP, NuonAglColorTable* colorsP)
{
	hsGBitmap	bm;

	if (mAppPixmap.memP && (mFlags & kOwnAppPixmap))
		free(mAppPixmap.memP);
	mSourceDepth = depth;
	bm.fWidth = width;
	bm.fHeight = height;
	if (colorsP)
		bm.SetColorTable(colorsP);
	switch (depth) {
	case 0:
	case 8:
		bm.SetConfig(hsGBitmap::kIndex8Config);
		SynchBitmapToColorTable(&bm);
		bm.fRowBytes = bm.fWidth;
		break;
	case 16:
		bm.SetConfig(hsGBitmap::k555Config);
		bm.fRowBytes = bm.fWidth * 2;
		break;
	case 32:
		bm.SetConfig(hsGBitmap::kARGB32Config);
		bm.fRowBytes = bm.fWidth * 4;
		break;
	}
	mFlags |= kBitmapInitialized;
	if (depth < 8)
	{	bm.fImage = NULL;
		if (fPixels.fWidth != bm.fWidth || fPixels.fHeight != bm.fHeight)
			fTotalClipDirty = true;
		bm.fNuonRasterP = this;
		fPixels = bm;
		mFlags |= kOwnAppPixmap;
	}
	else
	{	int	status = mChannelMgr->InitPixmaps(&mAppPixmap, bitmapP, bm.fWidth, bm.fHeight, depth, 1);

		if (status)
			return -1;
		if (bitmapP == NULL)
			mFlags |= kOwnAppPixmap;
		else
			mFlags &= ~kOwnAppPixmap;
		bm.fImage = mAppPixmap.memP;
		bm.fNuonRasterP = NULL;
		this->hsGRasterDevice::SetPixels(&bm);
	}
	return 0;
}

int NuonRaster::SetDepth(int depth, void* memP)
{
	if (mDisplayPixmap.memP && (mFlags & kOwnDisplayPixmap))
		free(mDisplayPixmap.memP);

	int	status = mChannelMgr->InitPixmaps(&mDisplayPixmap, memP, mWidth, mHeight, depth,
											(mFlags & kIsDoubleBuffered) ? 2 : 1);

	if (status)
		return -1;
	if (memP == NULL)
		mFlags |= kOwnDisplayPixmap;
	else
		mFlags &= ~kOwnDisplayPixmap;
	mpDispFrame[0] = mDisplayPixmap.memP;

	char*	frame;

	if (mFlags & kIsDoubleBuffered)
	{	frame = (char*)mDisplayPixmap.memP;
		frame += mWidth * mHeight * depth;
	}
	else
		frame = NULL;
	mpDispFrame[1] = frame;
	mDepth = depth;
	return 0;
}

void NuonRaster::SetPixels(const hsGBitmap* pixels)
{
	SetSourcePixmap(mSourceDepth, pixels->fWidth, pixels->fHeight, pixels->fImage, pixels->GetColorTable());
}

void NuonRaster::SynchBitmapToColorTable(hsGBitmap* pixels)
{
	if (mDepth == 8)
	{	NuonAglColorTable*	colors = pixels->GetColorTable();

		if (colors)
		{	if (mClut == NULL)
				mClut = new NuonYccColorTable(0);
			if (mCtrlFlags & kUseBmpColorTable)
			{	mClut->SetColors(colors->PeekColors(), 0, colors->GetCount(), 0, NULL);
				mChannelMgr->SetClut(mClut);
			}
			else
			{	if (mClut->GetCount() == 0)
					SetDefaultClut();
				pixels->SetColorTable(mClut->GetAglColorTable());
			}
		}
		else if (mClut)
		{	if (mClut->GetCount() == 0)
				SetDefaultClut();
			pixels->SetColorTable(mClut->GetAglColorTable());
		}
	}
}

int NuonRaster::SetClut(NuonYccColorTable* colorTable)
{
	if (mDepth == 8)
	{	if (colorTable == NULL)
			return -1;
		if (mClut == colorTable)
			return 0;
		hsRefCnt_SafeAssign(mClut, colorTable);
		if (mFlags & kBitmapInitialized)
			fPixels.SetColorTable(mClut->GetAglColorTable());
		mChannelMgr->SetClut(mClut);
		mFlags &= ~kIsDefaultColor;
	}
	return 0;
}

void NuonRaster::SetDefaultClut()
{
	if (mDepth == 8)
	{	mClut->SetDefaultColorTable();
		if (mFlags & kBitmapInitialized)
			fPixels.SetColorTable(mClut->GetAglColorTable());
		mChannelMgr->SetClut(mClut);
		mFlags |= kIsDefaultColor;
	}
}

void NuonRaster::SetCaptureColorTable(NuonYccColorTable* colorTable)
{
	if (mDitherColorTable)
		hsRefCnt_SafeUnRef(mDitherColorTable);
	mDitherColorTable = colorTable;
}

void NuonRaster::UseCaptureColorTable(void)
{
	if (mClut)
		hsRefCnt_SafeUnRef(mClut);
	SetClut(mDitherColorTable);
}

void NuonRaster::Erase(const hsGColor* color)
{
	if (mSourceDepth == 0)
	{	Erase(mClut->ColorToIndex(color));
		return;
	}
	else if (mSourceDepth == 8 && !(mClut->GetStatus() & kAglTableExistence))
	{	if (mFlags & kBitmapInitialized)
			fPixels.SetColorTable(mClut->GetAglColorTable());
		else
		{	Erase(mClut->ColorToIndex(color));
			return;
		}
	}
	this->hsGRasterDevice::Erase(color);
}

void NuonRaster::Erase(UInt8 colorIndex)
{
	hsGAttribute	attr(0);

	attr.SetColorIndex(colorIndex);

	hsPath	path;

	path.MoveTo(0, 0);

	hsRect	r;

	r.Set(0, 0, hsIntToFixed(mWidth), hsIntToFixed(mHeight));
	path.AddRect(&r, false);
	this->DrawPath(&path, &attr);
}

void NuonRaster::Erase()
{
	hsGColor	color;

	color.SetARGB(0, 0, 0, 0);
	this->Erase(&color);
}

void NuonRaster::Erase(hsGColorValue red, hsGColorValue green, hsGColorValue blue)
{
	hsGColor	color;

	color.SetARGB(0xFFFF, red, green, blue);
	this->Erase(&color);
}

void NuonRaster::Erase(hsGColorValue alpha, hsGColorValue red, hsGColorValue green, hsGColorValue blue)
{
	hsGColor	color;

	color.SetARGB(alpha, red, green, blue);
	this->Erase(&color);
}

void NuonRaster::DrawTransparentRect(hsIntRect* rect)
{
	if (rect == NULL)
		return;
	if (mDepth == 16)
	{	hsGColor	color;

		color.SetARGB(0xFFFF, 0, 0, 0);

		hsGAttribute	attr(0);

		attr.SetColor(&color);

		hsPath	path;
		hsRect	r;

		r.Set(hsIntToFixed(rect->fLeft), hsIntToFixed(rect->fTop), hsIntToFixed(rect->fRight), hsIntToFixed(rect->fBottom));
		path.MoveTo(r.fLeft, r.fTop);
		path.AddRect(&r, false);
		this->DrawPath(&path, &attr);
		mChannelMgr->DisplayPixmapDirectColorFill(&mDisplayPixmap, rect, 0, mWhichChannel);
		mBounder->Reset();
	}
}

void NuonRaster::Flip(void)
{
	if (!(mFlags & kIsDoubleBuffered))
		return;

	int	whichBuf;

	if (mFlags & kIsDisplayBuffer1)
	{	whichBuf = 0;
		mFlags &= ~kIsDisplayBuffer1;
	}
	else
	{	whichBuf = 1;
		mFlags |= kIsDisplayBuffer1;
	}
	mChannelMgr->SetDisplayFrame(&mDisplayPixmap, mWhichChannel, whichBuf);
}

void NuonRaster::CopyDisplay(hsIntRect* rect, int x, int y)
{
	mChannelMgr->CopyDisplay(&mDisplayPixmap, rect, x, y, mWhichChannel);
}

void NuonRaster::Update(void)
{
	hsIntRect	bounds;

	if (mBounder->GetBounds(&bounds))
	{	if (bounds.fLeft < 0)
			bounds.fLeft = 0;
		if (bounds.fRight > mWidth)
			bounds.fRight = mWidth;
		if (bounds.fTop < 0)
			bounds.fTop = 0;
		if (bounds.fBottom > mHeight)
			bounds.fBottom = mHeight;
		rasterize(&bounds);
		mBounder->Reset();
	}
	else
		rasterize(NULL);
}

void NuonRaster::rasterize(hsIntRect* rect)
{
	if (mSourceDepth == 0)
		return;
	if (mDepth == 8 && mSourceDepth == 8)
		mChannelMgr->CopyRect8(&mAppPixmap, &mDisplayPixmap, rect, mWhichChannel);
	else if (mDepth == 16 && mSourceDepth == 16)
		mChannelMgr->CopyRect16(&mAppPixmap, &mDisplayPixmap, rect, mWhichChannel);
	return;
}

void NuonRaster::Show(const int alpha)
{
	mChannelMgr->Show(mUserID, &mDisplayPixmap, mWhichChannel, alpha);
}

void NuonRaster::PrintState(char* objectName, unsigned nuonColors, unsigned aglColors)
{
	char	name[256];

	printf("NuonRaster ");
	printf("%s\n", objectName);
	printf("mWidth %d   mHeight %d   mDepth %d   mSourceDepth %d\n", mWidth, mHeight, mDepth, mSourceDepth);
	printf("mCtrlFlags:");
	if (mCtrlFlags & kInitDefaultColor)
		printf("kInitDefaultColor ");
	if (mCtrlFlags & kInitDefaultBitmap)
		printf("kInitDefaultBitmap ");
	if (mCtrlFlags & kUseDoubleBuffer)
		printf("kUseDoubleBuffer ");
	if (mCtrlFlags & kUseBmpColorTable)
		printf("kUseBmpColorTable ");
	if (mCtrlFlags & kUseBmpSizeInfo)
		printf("kUseBmpSizeInfo ");
	printf("\n");
	printf("mFlags:");
	if (mFlags & kIsDefaultColor)
		printf(" kIsDefaultColor ");
	if (mFlags & kIsDoubleBuffered)
		printf(" kIsDoubleBuffered ");
	if (mFlags & kIsDisplayBuffer1)
		printf(" kIsDisplayBuffer1 ");
	if (mFlags & kBitmapInitialized)
		printf("kBitmapInitialized ");
	if (mFlags & kOwnDisplayPixmap)
		printf("kOwnDisplayPixmap ");
	if (mFlags & kOwnAppPixmap)
		printf("kOwnAppPixmap ");
	printf("\n");
	printf("which Channel: ");
	if (mWhichChannel == kChOsd)
		printf("kChOsd");
	else if (mWhichChannel == kChMain)
		printf("kChMain");
	else
		printf("unknown");
	printf("\n");
	printf("channel mgr ptr %08x   ", mChannelMgr);
	printf("clut ptr %08x   ", mClut);
	printf("\n");
	printf("bounder ptr %08x   ", mBounder);
	printf("\n");
	printf("app frame ptr %08x   ", mAppPixmap.memP);
	printf("\n");
	printf("disp frame ptrs 0: %08x   1: %08x\n", mpDispFrame[0], mpDispFrame[1]);
	printf("mAppPixmap: dmaFlags %08x   wide %d   high %d\n", mAppPixmap.dmaFlags, mAppPixmap.wide, mAppPixmap.high);
	printf("            memP %08x   properties %08x   yccClutp %08x\n", mAppPixmap.memP,
			mAppPixmap.properties, mAppPixmap.yccClutP);
	printf("mDisplayPixmap: dmaFlags %08x   wide %d   high %d\n", mDisplayPixmap.dmaFlags,
			mDisplayPixmap.wide, mDisplayPixmap.high);
	printf("                memP %08x   properties %08x   yccClutp %08x\n", mDisplayPixmap.memP,
			mDisplayPixmap.properties, mDisplayPixmap.yccClutP);
	printf("color table ptr %08x    ", fPixels.GetColorTable());
	printf("fPixels: nr ptr %08x ", fPixels.fNuonRasterP);
	printf("\n\n");
	sprintf(name, "%s: mClut", objectName);
	if (mClut)
		mClut->PrintState(name, nuonColors, aglColors);
	fflush(stdout);
}
