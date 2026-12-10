// hsInputStream: what all input streams share: reading booleans, bytes,
// network-order integers, addresses, atoms and Pascal strings through the
// subclass's Read.

#include "hsStream.h"
#include "hsExceptions.h"

hsInputStream::~hsInputStream()
{
}

UInt32 hsInputStream::GetEOF()
{
	hsThrowString("GetEOF() unimplemented by subclass of stream");
}

void hsInputStream::CopyToMem(void* mem)
{
	hsThrowString("CopyToMem unimplemented by subclass of stream");
}

hsBool hsInputStream::ReadBool()
{
	UInt8 value;

	this->Read(sizeof(UInt8), &value);
	return value != 0;
}

void hsInputStream::ReadBool(int count, hsBool values[])
{
	// (read as bytes, then spread out from the end)
	this->Read(count, values);
	for (int i = count - 1; i >= 0; --i)
		values[i] = ((UInt8*)values)[i] != 0;
}

UInt8 hsInputStream::ReadByte()
{
	UInt8 value;

	this->Read(sizeof(UInt8), &value);
	return value;
}

hsBool hsInputStream::AtEnd()
{
	return false;
}

UInt16 hsInputStream::ReadSwap16()
{
	UInt16 value;

	this->Read(sizeof(UInt16), &value);
	return hsSWAP16(value);
}

void hsInputStream::ReadSwap16(int count, UInt16 values[])
{
	this->Read(count * sizeof(UInt16), values);
#if HS_CPU_LENDIAN
	for (int i = 0; i < count; i++)
		values[i] = hsSWAP16(values[i]);
#endif
}

UInt32 hsInputStream::ReadSwap32()
{
	UInt32 value;

	this->Read(sizeof(UInt32), &value);
	return hsSWAP32(value);
}

void hsInputStream::ReadSwap32(int count, UInt32 values[])
{
	this->Read(count * sizeof(UInt32), values);
#if HS_CPU_LENDIAN
	for (int i = 0; i < count; i++)
		values[i] = hsSWAP32(values[i]);
#endif
}

void* hsInputStream::ReadAddr()
{
	void* addr;

	this->Read(sizeof(addr), &addr);
	return addr;
}

UInt8 hsInputStream::ReadString(char string[])
{
	UInt8 length = this->ReadByte();

	this->Read(length, string);
	string[length] = 0;
	return length;
}

UInt32 hsInputStream::ReadSwapAtom(UInt32* size)
{
	UInt32 tag = this->ReadSwap32();
	UInt32 atomSize = this->ReadSwap32();

	if (size)
		*size = atomSize;
	return tag;
}
