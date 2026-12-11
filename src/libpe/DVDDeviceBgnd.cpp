// DVDDeviceBgnd: the disc device, whose reads go through the presentation
// engine's API, and write() to the host.

#include "dvd.h"

extern "C" {
unsigned char *API_DVD_IFO_Read(int vtsn, int rlbn);
unsigned char *API_DVD_TempRead(int rlbn);
int API_DVD_ReadBlock(unsigned char *buffer, int rlbn);
int API_DVD_IFO_ReadBlocks(int vtsn, unsigned char *buffer, int rlbn, int blks);
int API_DVD_ReadBlocks(unsigned char *buffer, int rlbn, int blks);
void API_VTSN(int n);
int API_HostWrite(char *buf, int len);
}

DVDDevice gDVDDevice;

DirectoryCache::DirectoryCache()
{
}

DVDDevice::DVDDevice()
{
}

unsigned char *DVDDevice::IFO_Read(int vtsn, int rlbn)
{
	return API_DVD_IFO_Read(vtsn, rlbn);
}

unsigned char *DVDDevice::TempRead(int rlbn)
{
	return API_DVD_TempRead(rlbn);
}

int DVDDevice::ReadBlock(unsigned char *buffer, int rlbn)
{
	return API_DVD_ReadBlock(buffer, rlbn);
}

int DVDDevice::IFO_ReadBlocks(int vtsn, unsigned char *buffer, int rlbn, int blks)
{
	return API_DVD_IFO_ReadBlocks(vtsn, buffer, rlbn, blks);
}

int DVDDevice::ReadBlocks(unsigned char *buffer, int rlbn, int blks)
{
	return API_DVD_ReadBlocks(buffer, rlbn, blks);
}

void DVDDevice::VTSN(int n)
{
	API_VTSN(n);
}

extern "C" int write(int fd, char *buffer, int num_bytes)
{
	return API_HostWrite(buffer, num_bytes);
}
