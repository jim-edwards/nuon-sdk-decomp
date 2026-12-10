// hsGStdSizeable: the base of AGL's streamable objects (shaders, path
// effects...): the size they were made at, to scale their parameters by
// when drawn at another, and writing themselves to a stream or to memory.

#include "hsGStdSizeable.h"
#include "hsStream.h"
#include "hsRAMStream.h"
#include "hsMemory.h"

hsGStdSizeable::hsGStdSizeable(hsScalar stdSize)
	: fStdSize(stdSize), fParamScale(hsScalar1)
{
}

hsGStdSizeable::hsGStdSizeable(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
{
	fStdSize = stream->ReadSwapScalar();
	if (fStdSize == 0)
		fParamScale = 0;
	else if (textSize > 0)
		fParamScale = hsScalarDiv(textSize, fStdSize);
	else
		fParamScale = hsScalar1;
}

void hsGStdSizeable::Write(hsOutputStream* stream, UInt32 flags)
{
	stream->WriteSwapScalar(fStdSize);
}

UInt32 hsGStdSizeable::GetStreamSize(UInt32 flags)
{
	hsNullStream	stream;

	this->Write(&stream, flags);
	return stream.GetBytesWritten();
}

void hsGStdSizeable::WriteStreamSize(hsOutputStream* stream, UInt32 flags)
{
	stream->WriteSwap32(this->GetStreamSize(flags));
}

// (frees what it allocated if writing throws)
struct hsTempMem {
	void*	fMem;

	hsTempMem() : fMem(nil) {}
	~hsTempMem() { HSMemory::Delete(fMem); }
};

void* hsGStdSizeable::WriteToMem(void* mem, UInt32* sizePtr, hsBool doAllocate)
{
	hsRAMIOStream	stream;
	hsTempMem	temp;

	this->Write(&stream, kNonPersistent);

	UInt32	size = stream.GetEOF();

	if (mem == nil && doAllocate)
		temp.fMem = mem = HSMemory::New(size);
	if (mem) {
		stream.CopyToMem(mem);
		temp.fMem = nil;
	}
	if (sizePtr)
		*sizePtr = size;
	return mem;
}
