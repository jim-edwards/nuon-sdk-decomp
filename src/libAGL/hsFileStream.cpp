// hsFileStream: the stream on the host's files. NUON has none of the
// file systems it was written for (Mac file references, Windows handles),
// so only its counting is left; hsUNIXStream works through stdio.

#include <stdio.h>
#include "hsFileStream.h"
#include "hsExceptions.h"

UInt32 hsFileStream::GetFileRef()
{
	return fRef;
}

void hsFileStream::SetFileRef(UInt32 ref)
{
	fRef = ref;
}

hsFileStream::hsFileStream() : fRef(UInt32(-1))
{
}

hsFileStream::~hsFileStream()
{
}

void hsFileStream::Read(UInt32 byteCount, void* buffer)
{
	fBytesRead += byteCount;
}

void hsFileStream::Write(UInt32 byteCount, const void* buffer)
{
}

hsBool hsFileStream::AtEnd()
{
	return true;
}

void hsFileStream::Skip(UInt32 delta)
{
	fBytesRead += delta;
}

void hsFileStream::Rewind()
{
	fBytesRead = 0;
}

void hsUNIXStream::Read(UInt32 byteCount, void* buffer)
{
	hsThrowIfFalse(::fread(buffer, 1, byteCount, fRef) == byteCount);
	fBytesRead += byteCount;
}

void hsUNIXStream::Write(UInt32 byteCount, const void* buffer)
{
	hsThrowIfFalse(::fwrite(buffer, 1, byteCount, fRef) == byteCount);
}

void hsUNIXStream::Skip(UInt32 delta)
{
	fBytesRead += delta;
	::fseek(fRef, delta, SEEK_CUR);
}

hsBool hsUNIXStream::AtEnd()
{
	long	pos = ::ftell(fRef);

	::fseek(fRef, 0, SEEK_END);
	hsBool	atEnd = ::ftell(fRef) == pos;
	::fseek(fRef, pos, SEEK_SET);
	return atEnd;
}

void hsUNIXStream::Rewind()
{
	fBytesRead = 0;
	::fseek(fRef, 0, SEEK_SET);
}
