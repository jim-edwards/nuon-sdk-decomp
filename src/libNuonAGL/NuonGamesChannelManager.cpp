// NuonGamesChannelManager: the channel manager for games, which drive the
// video hardware directly through the BIOS's _VidConfig.

#include <stdio.h>
#include "NuonGamesChannelManager.h"

NuonGamesChannelManager::NuonGamesChannelManager()
{
	mpChannelMain = NULL;
	mpChannelOsd = NULL;
	memset(&mDisplay, 0, sizeof(mDisplay));
	mDisplay.dispwidth = -1;
	mDisplay.dispheight = -1;
	mDisplay.bordcolor = 0x10808000;
	mDisplay.progressive = 0;
	mFlags |= kSysInitComplete;
}

NuonGamesChannelManager::~NuonGamesChannelManager()
{
	if (mpChannelMain)
		delete mpChannelMain;
	if (mpChannelOsd)
		delete mpChannelOsd;
}

int NuonGamesChannelManager::ConfigChannel(const unsigned user, mmlDisplayPixmap* sP, const unsigned channel)
{
	int	status = this->NuonChannelManager::ConfigChannel(user, sP, channel);

	if (status)
		return -1;
	if (channel == kChOsd && (mFlags & kOsdActive))
	{	if (mpChannelOsd)
			delete mpChannelOsd;
		mpChannelOsd = new VidChannel;
		mmlConfigOSD(mpChannelOsd, sP, 0, 0, 1);
		return 0;
	}
	if (channel == kChMain && (mFlags & kMainActive))
	{	if (mpChannelMain)
			delete mpChannelMain;
		mpChannelMain = new VidChannel;
		mmlConfigMain(mpChannelMain, sP, 0, 0);
		return 0;
	}
	return -1;
}

int NuonGamesChannelManager::Show(const unsigned channels, const int alpha)
{
	if (this->NuonChannelManager::Show(channels, alpha))
		return 1;
	_VidConfig(&mDisplay, (mFlags & kMainVisible) ? mpChannelMain : NULL,
				(mFlags & kOsdVisible) ? mpChannelOsd : NULL, NULL);
	return 0;
}

int NuonGamesChannelManager::Hide(const unsigned channels)
{
	int	status = this->NuonChannelManager::Hide(channels);

	if (status)
		return status;
	_VidConfig(&mDisplay, (mFlags & kMainVisible) ? mpChannelMain : NULL,
				(mFlags & kOsdVisible) ? mpChannelOsd : NULL, NULL);
	return 0;
}

void NuonGamesChannelManager::SetClut(const NuonYccColorTable* clut)
{
	_VidSetCLUTRange(0, clut->GetCount(), (unsigned long*)clut->PeekColors());
}

void NuonGamesChannelManager::PrintState(char* objectName)
{
	this->NuonChannelManager::PrintState(objectName);
	printf("NuonGamesChannelManager ");
	printf("%s\n", objectName);
	printf("osd channel ptr %p   main channel ptr %p\n", mpChannelOsd, mpChannelMain);
	printf("\n");
	fflush(stdout);
}
