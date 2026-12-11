// NuonPlatformChannelManager: the NUON channel manager's pixmaps and
// copies, through the mml2d library's graphics context.

#include <stdio.h>
#include <stdlib.h>
#include "NuonPlatformChannelManager.h"

mmlSysResources NuonPlatformChannelManager::mSysRes;

NuonPlatformChannelManager::NuonPlatformChannelManager()
{
	mpGC = NULL;
	mmlPowerUpGraphics(&mSysRes);
	mpGC = new mmlGC;
	mmlInitGC(mpGC, &mSysRes);
}

NuonPlatformChannelManager::~NuonPlatformChannelManager()
{
	if (mpGC)
		delete mpGC;
}

void NuonPlatformChannelManager::SetDisplayFrame(mmlDisplayPixmap* sP, const unsigned channel, const unsigned whichBuf)
{
	if (whichBuf)
	{	printf("Double-buffering not supported yet!\n");
		fflush(stdout);
	}
}

void NuonPlatformChannelManager::CopyDisplay(mmlDisplayPixmap* sp, hsIntRect* rect, int x, int y, const unsigned channel)
{
	m2dRect	r;

	m2dSetRect(&r, rect->fLeft, rect->fTop, rect->fRight - 1, rect->fBottom - 1);
	m2dCopyRectDis(mpGC, sp, sp, &r, m2dSetPoint(x, y));
}

void NuonPlatformChannelManager::CopyRect8(mmlAppPixmap* appP, mmlDisplayPixmap* sP, const hsIntRect* rect,
											const unsigned channel)
{
	if (rect == NULL)
		m2dCopyClutRect(mpGC, (mmlPixmap*)appP, sP, NULL, m2dSetPoint(0, 0));
	else
	{	m2dRect	r;

		r.leftTop.x = rect->fLeft & ~3;
		r.leftTop.y = rect->fTop;
		r.rightBot.x = ((rect->fRight + 3) & ~3) - 1;
		r.rightBot.y = rect->fBottom - 1;
		m2dCopyRectFast(mpGC, appP, sP, &r, m2dSetPoint(r.leftTop.x, r.leftTop.y));
	}
}

void NuonPlatformChannelManager::CopyRect16(mmlAppPixmap* appP, mmlDisplayPixmap* sP, const hsIntRect* rect,
											const unsigned channel)
{
	m2dRect		r;
	m2dPoint	pt;

	if (rect == NULL)
	{	m2dSetRect(&r, 0, 0, sP->wide - 1, sP->high - 1);
		pt = m2dSetPoint(0, 0);
	}
	else
	{	r.leftTop.x = rect->fLeft & ~1;
		r.leftTop.y = rect->fTop;
		r.rightBot.x = ((rect->fRight + 1) & ~1) - 1;
		r.rightBot.y = rect->fBottom - 1;
		pt = m2dSetPoint(r.leftTop.x, r.leftTop.y);
	}
	if ((appP->properties & 0xF0) == (sP->properties & 0xF0))
		m2dCopyRect16(mpGC, appP, sP, &r, pt);
	else
		m2dCopyRect(mpGC, appP, sP, &r, pt);
}

void NuonPlatformChannelManager::CopyRect32(mmlAppPixmap* appP, mmlDisplayPixmap* sP, const hsIntRect* rect,
											const unsigned channel)
{
}

void NuonPlatformChannelManager::CopyTile(mmlDisplayPixmap* sP, hsGBitmap* bpImage,
											NuonYccColor* colorbufAligned1024, const unsigned channel)
{
	m2dCopyTileAll(mpGC, sP, (uint8*)bpImage->fImage, 0, 0, bpImage->fWidth, bpImage->fHeight,
					bpImage->fRowBytes, 0, 0, colorbufAligned1024);
}

void NuonPlatformChannelManager::DisplayPixmapDirectColorFill(mmlDisplayPixmap* sP, hsIntRect* r,
											NuonYccColor color, const unsigned channel)
{
	m2dRect	rect;

	m2dSetRect(&rect, r->fLeft, r->fTop, r->fRight, r->fBottom);
	m2dFillColr(mpGC, sP, &rect, color);
}

int NuonPlatformChannelManager::InitPixmaps(mmlAppPixmap* sP, void* appMem, int wide, int high,
											int depth, int numBuffers)
{
	mmlPixFormat	pix;

	switch (depth) {
	case 8:
		pix = eClut8;
		break;
	case 16:
		pix = eRGBAlpha1555;
		break;
	case 32:
		pix = eGRB888Alpha;
		break;
	default:
		return -1;
	}
	return this->InitPixmaps(sP, appMem, wide, high, depth, pix, numBuffers);
}

int NuonPlatformChannelManager::InitPixmaps(mmlAppPixmap* sP, void* appMem, int wide, int high,
											mmlPixFormat pix, int numBuffers)
{
	int	depth;

	switch (pix) {
	case e655:
	case eClut8:
	case eRGBAlpha1555:
		depth = 16;
		break;
	case e888Alpha:
	case eGRB888Alpha:
		depth = 32;
		break;
	default:
		return -1;
	}
	return this->InitPixmaps(sP, appMem, wide, high, depth, pix, numBuffers);
}

int NuonPlatformChannelManager::InitPixmaps(mmlAppPixmap* sP, void* appMem, int wide, int high,
											int depth, mmlPixFormat pix, int numBuffers)
{
	int	status = 0;

	if (appMem == NULL)
	{	appMem = malloc(wide * high * (depth >> 3));
		if (appMem == NULL)
			return status;
	}
	if (mmlInitAppPixmaps(sP, &mSysRes, wide, high, pix, numBuffers, appMem) != eOK)
		status = -1;
	return status;
}

int NuonPlatformChannelManager::InitPixmaps(mmlDisplayPixmap* sP, void* dispMem, int wide, int high,
											mmlPixFormat pix, int numBuffers)
{
	int	status = 0;

	if (mmlInitDisplayPixmaps(sP, &mSysRes, wide, high, pix, numBuffers, dispMem) != eOK)
		status = -1;
	return status;
}

int NuonPlatformChannelManager::InitPixmaps(mmlDisplayPixmap* sP, void* dispMem, int wide, int high,
											int depth, int numBuffers)
{
	mmlPixFormat	pix;

	switch (depth) {
	case 8:
		pix = eClut8;
		break;
	case 16:
		pix = e655;
		break;
	case 32:
		pix = e888Alpha;
		break;
	default:
		return -1;
	}
	if (mmlInitDisplayPixmaps(sP, &mSysRes, wide, high, pix, numBuffers, dispMem) != eOK)
		return -1;
	if (depth == 16)
		sP->dmaFlags ^= eCluster;
	return 0;
}

void NuonPlatformChannelManager::ReleasePixmaps(mmlAppPixmap* sp, int numBuffers)
{
	mmlReleasePixmaps((mmlPixmap*)sp, &mSysRes, numBuffers);
}

void NuonPlatformChannelManager::ReleasePixmaps(mmlDisplayPixmap* sp, int numBuffers)
{
	mmlReleasePixmaps((mmlPixmap*)sp, &mSysRes, numBuffers);
}

void NuonPlatformChannelManager::PrintState(char* objectName)
{
	this->NuonChannelManager::PrintState(objectName);
	printf("NuonPlatformChannelManager ");
	printf("%s\n", objectName);
	fflush(stdout);
}
