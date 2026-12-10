// hsGFont: what every font shares: its ID, and the count of those using
// its data, which the subclass loads when the first comes and lets go of
// when the last leaves.

#include "hsExceptions.h"
#include "hsGFont_Internal.h"

static hsGFontID gNextFontID = 0;

hsGFont::hsGFont(UInt32 format) : fFormat(format), fAccessCount(0)
{
	fFontID = ++gNextFontID;
}

hsGFont::hsGFont(hsGFontID fontID, UInt32 format)
	: fFormat(format), fAccessCount(0)
{
	fFontID = fontID;
}

hsGFont::~hsGFont()
{
	hsThrowIfFalse(fAccessCount == 0);
}

void hsGFont::AcquireSelf()
{
}

void hsGFont::ReleaseSelf()
{
}

void hsGFont::AcquireAccess()
{
	if (fAccessCount == 0)
		this->AcquireSelf();
	fAccessCount += 1;
}

void hsGFont::ReleaseAccess()
{
	hsThrowIfFalse(fAccessCount != 0);
	if (--fAccessCount == 0)
		this->ReleaseSelf();
}

// (for T2K, which calls back for the font's data)
UInt32 hsGFont::getT2KDataLength()
{
	return this->GetDataLength();
}

const void* hsGFont::getT2KChunk(UInt32 offset, UInt32 length, void* dst)
{
	return this->GetChunk(offset, length, dst);
}
