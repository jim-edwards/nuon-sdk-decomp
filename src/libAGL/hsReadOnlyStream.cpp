// hsReadOnlyStream: streams over a fixed block of memory, to read, or to
// read and write.

#include "hsRAMStream.h"
#include "hsExceptions.h"

hsFixedRAMInputStream::hsFixedRAMInputStream()
{
	this->Set(0, nil);
}

hsFixedRAMInputStream::hsFixedRAMInputStream(UInt32 size, const void* data)
{
	this->Set(size, data);
}

void hsFixedRAMInputStream::Set(UInt32 size, const void* data)
{
	fData = (char*)data;
	fStart = (char*)data;
	fStop = (char*)data + size;
}

hsBool hsFixedRAMInputStream::AtEnd()
{
	return fData >= fStop;
}

void hsFixedRAMInputStream::Read(UInt32 byteCount, void* buffer)
{
	hsThrowIfTrue(fData + byteCount > fStop, hsError::kStreamRead);
	HSMemory::Copy(buffer, fData, byteCount);
	fData += byteCount;
	fBytesRead += byteCount;
}

void hsFixedRAMInputStream::Skip(UInt32 deltaByteCount)
{
	fBytesRead += deltaByteCount;
	fData += deltaByteCount;
	hsThrowIfTrue(fData > fStop, hsError::kStreamSkip);
}

void hsFixedRAMInputStream::Rewind()
{
	fBytesRead = 0;
	fData = fStart;
}

hsFixedRAMIOStream::hsFixedRAMIOStream(UInt32 size, void* data)
	: hsFixedRAMInputStream(size, data)
{
}

void hsFixedRAMIOStream::Write(UInt32 byteCount, const void* buffer)
{
	hsThrowIfTrue(fData + byteCount > fStop, hsError::kStreamWrite);
	HSMemory::Copy(fData, buffer, byteCount);
	fData += byteCount;
	fBytesRead += byteCount;	// (as AGL has it)
}
