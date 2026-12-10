// hsDescriptor: a block of tagged records (a header, then each record's
// tag and length and its data, long-aligned), used to describe a font's
// scaling and the like, with a checksum to compare them quickly.

#include "hsDescriptor.h"
#include "hsMemory.h"

UInt32 hsDescriptor_ComputeSize(UInt32 count, const UInt32 sizes[])
{
	UInt32 size = sizeof(hsDescriptorHeader) + count * sizeof(DescRec);

	for (UInt32 i = 0; i < count; i++)
		size += hsLongAlign(sizes[i]);
	return size;
}

hsDescriptor hsDescriptor_New(UInt32 size)
{
	hsDescriptor desc = (hsDescriptor)HSMemory::New(size);

	hsDescriptor_Reset(desc);
	return desc;
}

hsDescriptor hsDescriptor_New(UInt32 count, const UInt32 sizes[])
{
	return hsDescriptor_New(hsDescriptor_ComputeSize(count, sizes));
}

hsDescriptor hsDescriptor_Copy(hsConstDescriptor src, hsDescriptor dst)
{
	if (src != dst) {
		UInt32 size = hsDescriptor_Size(src);

		if (dst == nil)
			dst = (hsDescriptor)HSMemory::New(size);
		HSMemory::Copy(dst, src, size);
	}
	return dst;
}

void hsDescriptor_Delete(hsDescriptor desc)
{
	if (desc)
		HSMemory::Delete(desc);
}

const void* hsDescriptor_Find(hsConstDescriptor desc, UInt32 tag, UInt32* length, void* data)
{
	const DescRec* rec = desc->GetConstRec();
	UInt32 count = desc->fCount;

	for (UInt32 i = 0; i < count; i++) {
		if (rec->fTag == tag) {
			const void* recData = rec->GetConstData();

			if (length)
				*length = rec->fLength;
			if (data)
				HSMemory::Copy(data, recData, rec->fLength);
			return recData;
		}
		rec = rec->Next();
	}
	return nil;
}

void* hsDescriptor_Find(hsDescriptor desc, UInt32 tag, UInt32* length, void* data)
{
	DescRec* rec = desc->GetRec();
	UInt32 count = desc->fCount;

	for (UInt32 i = 0; i < count; i++) {
		if (rec->fTag == tag) {
			void* recData = rec->GetData();

			if (length)
				*length = rec->fLength;
			if (data)
				HSMemory::Copy(data, recData, rec->fLength);
			return recData;
		}
		rec = rec->Next();
	}
	return nil;
}

void hsDescriptor_Remove(hsDescriptor desc, UInt32 tag)
{
	DescRec* rec = desc->GetRec();
	UInt32 count = desc->fCount;

	for (UInt32 i = 0; i < count; i++) {
		DescRec* next = rec->Next();

		if (rec->fTag == tag) {
			HSMemory::Move(rec, next, desc->fLength - ((char*)next - (char*)desc));
			desc->fLength -= (char*)next - (char*)rec;
			desc->fCount -= 1;
			break;
		}
		rec = next;
	}
}

void hsDescriptor_UpdateCheckSum(hsDescriptor desc)
{
	UInt32*	ptr = (UInt32*)desc;
	UInt32	sum = 0;

	desc->fCheckSum = 0;

	UInt32	longCount = desc->fLength >> 2;

	do {
		sum += *ptr++;
	} while (--longCount);
	desc->fCheckSum = sum;
}
