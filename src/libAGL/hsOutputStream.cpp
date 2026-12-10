// hsOutputStream: what all output streams share: writing booleans, bytes,
// network-order integers, addresses, atoms and Pascal strings through the
// subclass's Write. And hsNullStream, which only counts.

#include "hsStream.h"
#include "hsTemplates.h"
#include "hsString.h"

hsOutputStream::~hsOutputStream()
{
}

void hsOutputStream::WriteBool(hsBool value)
{
	UInt8 byte = value != 0;

	this->Write(sizeof(byte), &byte);
}

void hsOutputStream::WriteBool(int count, const hsBool values[])
{
	hsTempArray<UInt8> storage(count);

	// (as AGL has it, the bytes go over values themselves, and storage
	// goes unused)
	for (int i = 0; i < count; i++)
		((UInt8*)values)[i] = values[i] != 0;
	this->Write(count, values);
}

void hsOutputStream::WriteByte(UInt8 value)
{
	this->Write(sizeof(value), &value);
}

void hsOutputStream::WriteSwap16(UInt16 value)
{
	value = hsSWAP16(value);
	this->Write(sizeof(value), &value);
}

void hsOutputStream::WriteSwap16(int count, const UInt16 values[])
{
	for (int i = 0; i < count; i++)
		this->WriteSwap16(values[i]);
}

void hsOutputStream::WriteSwap32(UInt32 value)
{
	value = hsSWAP32(value);
	this->Write(sizeof(value), &value);
}

void hsOutputStream::WriteSwap32(int count, const UInt32 values[])
{
	for (int i = 0; i < count; i++)
		this->WriteSwap32(values[i]);
}

void hsOutputStream::WriteAddr(void* addr)
{
	this->Write(sizeof(addr), &addr);
}

void hsOutputStream::WriteSwapAtom(UInt32 tag, UInt32 size)
{
	this->WriteSwap32(tag);
	this->WriteSwap32(size);
}

void hsOutputStream::WriteString(const char string[])
{
	int length = hsStrlen(string);

	this->WriteByte(length);
	this->Write(length, string);
}

void hsNullStream::Write(UInt32 byteCount, const void* buffer)
{
	fBytesWritten += byteCount;
}
