// NuonChannelManager: keeps track of who owns the OSD and main video
// channels, which pixmaps they show and whether they are visible. The
// platform's channel managers derive from it and do the drawing.

#include <stdio.h>
#include "NuonChannelManager.h"

NuonChannelManager::NuonChannelManager()
{
	mFlags = 0;
	mUsers = 0;
	mWhoOwnsMain = 0;
	mWhoOwnsOsd = 0;
	mMainPixmapP = NULL;
	mOsdPixmapP = NULL;
}

unsigned NuonChannelManager::TreatAsVisible(const unsigned channels)
{
	unsigned	status = 0;

	if (channels & kChMain)
		if (!(mFlags & kMainActive))
			mFlags |= kMainVisible;
	if (channels & kChOsd)
	{	unsigned	active = mFlags & kOsdActive;

		if (!active)
		{	mFlags |= kOsdVisible;
			status = active;
		}
	}
	return status;
}

unsigned NuonChannelManager::TreatAsNotVisible(const unsigned channels)
{
	if (channels & kChMain)
		if (!(mFlags & kMainActive))
			mFlags &= ~kMainVisible;
	if (channels & kChOsd)
		if (!(mFlags & kOsdActive))
			mFlags &= ~kOsdVisible;
	return 0;
}

unsigned NuonChannelManager::InitChannel(const unsigned channel)
{
	unsigned	user = 1;

	if (channel == kChOsd)
		mFlags |= kOsdActive;
	else if (channel == kChMain)
		mFlags |= kMainActive;

	while (mUsers & user)
		user <<= 1;
	mUsers |= user;
	return user;
}

int NuonChannelManager::ConfigChannel(const unsigned user, mmlDisplayPixmap* sP, const unsigned channel)
{
	if (!sP)
		return -1;
	unsigned	pix = (sP->properties & 0xF0) >> 4;

	if (channel == kChOsd && (mFlags & kOsdActive))
	{	if (!(pix >= e655 && pix <= e888Alpha))
			return -1;
		mWhoOwnsOsd = user;
		mOsdPixmapP = sP;
		mFlags |= kOsdConfigured;
	}
	else if (channel == kChMain && (mFlags & kMainActive))
	{	if (!(pix == e655 || pix == e888Alpha))
			return -1;
		mWhoOwnsMain = user;
		mMainPixmapP = sP;
		mFlags |= kMainConfigured;
	}
	else
		return -1;
	return 0;
}

int NuonChannelManager::Show(const unsigned user, mmlDisplayPixmap* sP, const unsigned channel, const int alpha)
{
	int	status = 0;

	if (channel == kChMain)
	{	if (!(mFlags & kMainConfigured) || (sP && (user != mWhoOwnsMain || sP != mMainPixmapP)))
			status = this->ConfigChannel(user, sP, channel);
	}
	else if (channel == kChOsd)
	{	if (!(mFlags & kOsdConfigured) || (sP && (user != mWhoOwnsOsd || sP != mOsdPixmapP)))
			status = this->ConfigChannel(user, sP, channel);
	}
	if (status == -1)
		return status;

	int	shown = this->Show(channel, alpha);

	return shown < status ? status : shown;
}

int NuonChannelManager::Show(const unsigned channels, const int alpha)
{
	int	ignored = 0;

	if (channels & kChMain)
	{	if (mFlags & kMainConfigured)
			mFlags |= kMainVisible;
		else
			ignored = 1;
	}
	if (channels & kChOsd)
	{	if (mFlags & kOsdConfigured)
			mFlags |= kOsdVisible;
		else
			ignored++;
	}
	return ignored > 1;
}

int NuonChannelManager::Hide(const unsigned channels)
{
	if (channels & kChMain)
		mFlags &= ~kMainVisible;
	if (channels & kChOsd)
		mFlags &= ~kOsdVisible;
	return 0;
}

int NuonChannelManager::ReleaseChannel(const unsigned user, const unsigned channel)
{
	if (channel & kChMain)
		mFlags &= ~kMainConfigured;
	else if (channel & kChOsd)
		mFlags &= ~kOsdConfigured;
	mUsers &= ~user;
	return 0;
}

void NuonChannelManager::PrintState(char* objectName)
{
	printf("NuonChannelManager ");
	printf("%s\n", objectName);
	printf("mFlags: ");
	if (mFlags & kSysInitComplete)
		printf(" kSysInitComplete");
	printf("\n");
	if (mFlags & kOsdActive)
		printf(" kOsdActive");
	if (mFlags & kOsdConfigured)
		printf(" kOsdConfigured");
	if (mFlags & kOsdVisible)
		printf(" kOsdVisible");
	printf("\n");
	if (mFlags & kMainActive)
		printf(" kMainActive");
	if (mFlags & kMainConfigured)
		printf(" kMainConfigured");
	if (mFlags & kMainVisible)
		printf(" kMainVisible");
	printf("\n");
	fflush(stdout);
}
