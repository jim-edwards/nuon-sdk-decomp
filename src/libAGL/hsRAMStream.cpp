// hsRAMStream: a stream in memory, kept in an hsAppender of bytes.

#include "hsRAMStream.h"
#include "hsExceptions.h"

hsRAMIOStream::hsRAMIOStream() : fAppender(1, 1024)
{
	fIter.ResetToHead(&fAppender);
}

hsRAMIOStream::hsRAMIOStream(UInt32 chunkSize) : fAppender(1, chunkSize)
{
	fIter.ResetToHead(&fAppender);
}

hsRAMIOStream::~hsRAMIOStream()
{
}

void hsRAMIOStream::Reset()
{
	fBytesRead = 0;
	fAppender.Reset();
	fIter.ResetToHead(&fAppender);
}

hsBool hsRAMIOStream::AtEnd()
{
	return fBytesRead >= fAppender.Count() * fAppender.ElemSize();
}

void hsRAMIOStream::Read(UInt32 byteCount, void* buffer)
{
	hsThrowIfBadParam(fBytesRead + byteCount > fAppender.Count() * fAppender.ElemSize());
	fBytesRead += byteCount;
	fIter.Next(byteCount, buffer);
}

void hsRAMIOStream::Write(UInt32 byteCount, const void* buffer)
{
	fAppender.PushTail(byteCount, buffer);
}

void hsRAMIOStream::Skip(UInt32 deltaByteCount)
{
	// (as AGL has it, without counting the bytes skipped)
	fIter.Next(deltaByteCount, nil);
}

void hsRAMIOStream::Rewind()
{
	fBytesRead = 0;
	fIter.ResetToHead(&fAppender);
}

UInt32 hsRAMIOStream::GetEOF()
{
	return fAppender.Count() * fAppender.ElemSize();
}

void hsRAMIOStream::CopyToMem(void* mem)
{
	fAppender.CopyInto(mem);
}
