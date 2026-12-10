// hsMemory: memory utilities: copies and allocation that can fail
// softly, the chunk allocator (small blocks carved out of big ones), a
// store of strings, and the appender (a list of elements kept in blocks,
// added and removed at either end) with its iterator.

#include "hsMemory.h"
#include "hsTemplates.h"
#include "hsExceptions.h"
#include <string.h>

void* HSMemory::Dup(UInt32 length, const void* source)
{
	void*	p = HSMemory::New(length);

	HSMemory::Copy(p, source, length);
	return p;
}

void* HSMemory::SoftNew(UInt32 size)
{
	void*	p;

	try {
		p = HSMemory::New(size);
	} catch (...) {
		p = nil;
	}
	return p;
}

//////////////////////////////////////////////////////////////////////////////

struct hsPrivateChunk {
	hsPrivateChunk*	fNext;
	char*			fAvailableAddr;
	UInt32			fAvailableSize;

	static hsPrivateChunk*	NewPrivateChunk(hsPrivateChunk* next, UInt32 chunkSize);
};

hsPrivateChunk* hsPrivateChunk::NewPrivateChunk(hsPrivateChunk* next, UInt32 chunkSize)
{
	hsPrivateChunk*	chunk = (hsPrivateChunk*)HSMemory::New(sizeof(hsPrivateChunk) + chunkSize);

	chunk->fNext = next;
	chunk->fAvailableAddr = (char*)chunk + sizeof(hsPrivateChunk);
	chunk->fAvailableSize = chunkSize;
	return chunk;
}

hsChunkAllocator::hsChunkAllocator(UInt32 chunkSize) : fChunkSize(chunkSize), fChunk(nil)
{
}

hsChunkAllocator::~hsChunkAllocator()
{
	this->Reset();
}

void hsChunkAllocator::Reset()
{
	hsPrivateChunk*	chunk = fChunk;

	while (chunk) {
		hsPrivateChunk*	next = chunk->fNext;

		HSMemory::Delete(chunk);
		chunk = next;
	}
	fChunk = nil;
}

void hsChunkAllocator::SetChunkSize(UInt32 chunkSize)
{
	fChunkSize = chunkSize;
}

void* hsChunkAllocator::Allocate(UInt32 size, const void* data, bool align32)
{
	UInt32	needed = size;

	if (align32)
		needed += 3;
	if (fChunk == nil || fChunk->fAvailableSize < needed) {
		if (needed < fChunkSize)
			needed = fChunkSize;
		fChunk = hsPrivateChunk::NewPrivateChunk(fChunk, needed);
	}

	char*	addr = fChunk->fAvailableAddr;
	UInt32	pad = align32 ? (0 - (UInt32)addr) & 3 : 0;

	addr += pad;
	fChunk->fAvailableAddr += size + pad;
	fChunk->fAvailableSize -= size + pad;
	if (data)
		HSMemory::Copy(addr, data, size);
	return addr;
}

void* hsChunkAllocator::SoftAllocate(UInt32 size, const void* data, bool align32)
{
	void*	addr;

	try {
		addr = this->Allocate(size, data, align32);
	} catch (...) {
		addr = nil;
	}
	return addr;
}

//////////////////////////////////////////////////////////////////////////////

hsStringStorage::hsStringStorage() : fStorage(256)
{
}

hsStringStorage::~hsStringStorage()
{
}

void hsStringStorage::Reset()
{
	fStrings.Reset();
	fStorage.Reset();
}

Int32 hsStringStorage::Count() const
{
	return fStrings.Count();
}

const char* hsStringStorage::Get(Int32 index) const
{
	return fStrings[index];
}

hsBool hsStringStorage::Find(const char name[], Int32* index) const
{
	char* const*	strings = fStrings.FirstIter();
	int				count = fStrings.Count();

	for (int i = 0; i < count; i++)
		if (::strcmp(name, strings[i]) == 0) {
			if (index)
				*index = i;
			return true;
		}
	return false;
}

void hsStringStorage::Add(const char name[])
{
	char*	str = (char*)fStorage.Allocate(::strlen(name) + 1, nil, true);

	::strcpy(str, name);
	fStrings.Append(str);
}

//////////////////////////////////////////////////////////////////////////////

struct hsAppenderHead {
	hsAppenderHead*	fNext;
	hsAppenderHead*	fPrev;
	void*			fFirst;		// the first element
	void*			fStop;		// after the last element
	void*			fBottom;	// the end of the block

	void*	GetTop() const { return (char*)this + sizeof(hsAppenderHead); }
	hsBool	IsEmpty() const { return fFirst == fStop; }
	hsBool	CanPrepend() const { return fFirst != this->GetTop(); }
	hsBool	CanAppend() const { return fBottom != fStop; }
	void*	Prepend(UInt32 elemSize) { return fFirst = (char*)fFirst - elemSize; }
	void*	Append(UInt32 elemSize)
			{
				void*	addr = fStop;
				fStop = (char*)addr + elemSize;
				return addr;
			}
};

hsAppender::hsAppender(UInt32 elemSize, UInt32 minCount)
	: fFirstBlock(nil), fElemSize(elemSize), fElemCount(minCount), fCount(0)
{
}

hsAppender::~hsAppender()
{
	this->Reset();
}

void hsAppender::operator=(const hsAppender& src)
{
	this->Reset();
	fElemSize = src.fElemSize;
	fElemCount = src.fElemCount;
	for (hsAppenderHead* head = src.fFirstBlock; head; head = head->fNext)
		this->PushTail(((char*)head->fStop - (char*)head->fFirst) / src.fElemSize, head->GetTop());
}

UInt32 hsAppender::CopyInto(void* data) const
{
	if (data)
		for (hsAppenderHead* head = fFirstBlock; head; head = head->fNext) {
			UInt32	size = (char*)head->fStop - (char*)head->fFirst;

			HSMemory::Copy(data, head->fFirst, size);
			data = (char*)data + size;
		}
	return fCount * fElemSize;
}

void hsAppender::Reset()
{
	hsAppenderHead*	head = fFirstBlock;

	while (head) {
		hsAppenderHead*	next = head->fNext;

		HSMemory::Delete(head);
		head = next;
	}
	fCount = 0;
	fFirstBlock = nil;
	fLastBlock = nil;
}

void* hsAppender::PushHead()
{
	if (fFirstBlock == nil) {
		UInt32			size = fElemSize * fElemCount;
		hsAppenderHead*	head = (hsAppenderHead*)HSMemory::New(sizeof(hsAppenderHead) + size);

		head->fNext = nil;
		head->fPrev = nil;
		fFirstBlock = head;
		fLastBlock = head;
		head->fBottom = (char*)head->GetTop() + size;
		head->fFirst = head->fBottom;
		head->fStop = head->fBottom;
	} else {
		hsAppenderHead*	first = fFirstBlock;

		if (first->CanPrepend() == false) {
			UInt32			size = fElemSize * fElemCount;
			hsAppenderHead*	head = (hsAppenderHead*)HSMemory::New(sizeof(hsAppenderHead) + size);

			head->fNext = first;
			head->fPrev = nil;
			head->fBottom = (char*)head->GetTop() + size;
			head->fFirst = head->fBottom;
			head->fStop = head->fBottom;
			fFirstBlock->fPrev = head;
			fFirstBlock = fFirstBlock->fPrev;
		}
	}
	fCount += 1;
	return fFirstBlock->Prepend(fElemSize);
}

void hsAppender::PushHead(const void* data)
{
	void*	addr = this->PushHead();

	if (data)
		HSMemory::Copy(addr, data, fElemSize);
}

void* hsAppender::PeekHead() const
{
	return fFirstBlock ? fFirstBlock->fFirst : nil;
}

hsBool hsAppender::PopHead(void* data)
{
	if (fCount == 0)
		return false;

	fCount -= 1;

	hsAppenderHead*	head = fFirstBlock;
	UInt32			size = fElemSize;

	if (data)
		HSMemory::Copy(data, head->fFirst, size);
	head->fFirst = (char*)head->fFirst + size;
	if (head->IsEmpty()) {
		hsAppenderHead*	next = fFirstBlock->fNext;

		if (next)
			next->fPrev = nil;
		HSMemory::Delete(fFirstBlock);
		fFirstBlock = next;
		if (next == nil)
			fLastBlock = nil;
	}
	return true;
}

int hsAppender::PopHead(int count, void* data)
{
	hsThrowIfBadParam(count >= 0);	// sic: as the original has it

	int		sizeNeeded = count * fElemSize;
	int		origCount = fCount;

	if (fCount)
		do {
			hsAppenderHead*	head = fFirstBlock;
			int				size = (char*)head->fStop - (char*)head->fFirst;

			if (size > sizeNeeded)
				size = sizeNeeded;
			if (data)
				HSMemory::Copy(data, head->fFirst, size);
			head->fFirst = (char*)head->fFirst + size;
			if (head->IsEmpty()) {
				hsAppenderHead*	next = fFirstBlock->fNext;

				if (next)
					next->fPrev = nil;
				HSMemory::Delete(fFirstBlock);
				fFirstBlock = next;
				if (next == nil)
					fLastBlock = nil;
			}
			if (data)
				data = (char*)data + size;
			sizeNeeded -= size;
			fCount -= size / fElemSize;
		} while (fCount != 0);
	return origCount - fCount;
}

void* hsAppender::PushTail()
{
	if (fFirstBlock == nil) {
		UInt32			size = fElemSize * fElemCount;
		hsAppenderHead*	head = (hsAppenderHead*)HSMemory::New(sizeof(hsAppenderHead) + size);

		head->fNext = nil;
		head->fPrev = nil;
		fFirstBlock = head;
		head->fFirst = head->GetTop();
		head->fStop = head->GetTop();
		head->fBottom = (char*)head->fFirst + size;
		fLastBlock = head;
	} else {
		hsAppenderHead*	last = fLastBlock;

		if (last->CanAppend() == false) {
			UInt32			size = fElemSize * fElemCount;
			hsAppenderHead*	head = (hsAppenderHead*)HSMemory::New(sizeof(hsAppenderHead) + size);

			head->fNext = nil;
			head->fPrev = last;
			head->fFirst = head->GetTop();
			head->fStop = head->GetTop();
			head->fBottom = (char*)head->fFirst + size;
			fLastBlock->fNext = head;
			fLastBlock = fLastBlock->fNext;
		}
	}
	fCount += 1;
	return fLastBlock->Append(fElemSize);
}

void hsAppender::PushTail(const void* data)
{
	void*	addr = this->PushTail();

	if (data)
		HSMemory::Copy(addr, data, fElemSize);
}

void hsAppender::PushTail(int count, const void* data)
{
	hsThrowIfBadParam(count < 0);

	int		size = count * fElemSize;

	while (size > 0) {
		if (fFirstBlock == nil) {
			UInt32			blockSize = fElemSize * fElemCount;
			hsAppenderHead*	head = (hsAppenderHead*)HSMemory::New(sizeof(hsAppenderHead) + blockSize);

			head->fNext = nil;
			head->fPrev = nil;
			fFirstBlock = head;
			head->fFirst = head->GetTop();
			head->fStop = head->GetTop();
			head->fBottom = (char*)head->fFirst + blockSize;
			fLastBlock = head;
		} else {
			hsAppenderHead*	last = fLastBlock;

			if (last->CanAppend() == false) {
				UInt32			blockSize = fElemSize * fElemCount;
				hsAppenderHead*	head = (hsAppenderHead*)HSMemory::New(sizeof(hsAppenderHead) + blockSize);

				head->fNext = nil;
				head->fPrev = last;
				head->fFirst = head->GetTop();
				head->fStop = head->GetTop();
				head->fBottom = (char*)head->fFirst + blockSize;
				fLastBlock->fNext = head;
				fLastBlock = fLastBlock->fNext;
			}
		}

		int		room = (char*)fLastBlock->fBottom - (char*)fLastBlock->fStop;

		if (room > size)
			room = size;

		void*	addr = fLastBlock->fStop;

		fLastBlock->fStop = (char*)addr + room;
		if (data) {
			HSMemory::Copy(addr, data, room);
			data = (const char*)data + room;
		}
		size -= room;
	}
	fCount += count;
}

void* hsAppender::PeekTail() const
{
	return fLastBlock ? (char*)fLastBlock->fStop - fElemSize : nil;
}

hsBool hsAppender::PopTail(void* data)
{
	if (fCount == 0)
		return false;

	fCount -= 1;

	hsAppenderHead*	tail = fLastBlock;
	UInt32			size = fElemSize;

	tail->fStop = (char*)tail->fStop - size;
	if (data)
		HSMemory::Copy(data, tail->fStop, size);
	if (tail->IsEmpty()) {
		hsAppenderHead*	prev = fLastBlock->fPrev;

		if (prev)
			prev->fNext = nil;
		HSMemory::Delete(fLastBlock);
		fLastBlock = prev;
		if (prev == nil)
			fFirstBlock = nil;
	}
	return true;
}

//////////////////////////////////////////////////////////////////////////////

hsAppenderIterator::hsAppenderIterator(const hsAppender* list)
{
	this->ResetToHead(list);
}

void hsAppenderIterator::ResetToHead(const hsAppender* list)
{
	fAppender = list;
	fCurrBlock = nil;
	if (fAppender && (fCurrBlock = fAppender->fFirstBlock) != nil)
		fCurrItem = fCurrBlock->fFirst;
}

void hsAppenderIterator::ResetToTail(const hsAppender* list)
{
	fAppender = list;
	fCurrBlock = nil;
	if (fAppender && (fCurrBlock = fAppender->fLastBlock) != nil)
		fCurrItem = (char*)fCurrBlock->fStop - fAppender->fElemSize;
}

void* hsAppenderIterator::Next()
{
	void*	item = nil;

	if (fCurrBlock) {
		item = fCurrItem;
		fCurrItem = (char*)item + fAppender->fElemSize;
		if (fCurrItem == fCurrBlock->fBottom) {
			if (fCurrBlock->fNext) {
				fCurrBlock = fCurrBlock->fNext;
				fCurrItem = fCurrBlock->fFirst;
			}
		} else if (fCurrItem == fCurrBlock->fStop)
			fCurrBlock = nil;
	}
	return item;
}

hsBool hsAppenderIterator::Next(void* data)
{
	void*	item = this->Next();

	if (item) {
		if (data)
			HSMemory::Copy(data, item, fAppender->fElemSize);
		return true;
	}
	return false;
}

int hsAppenderIterator::Next(int count, void* data)
{
	int		origCount = count;

	for (; count > 0; count--) {
		if (this->Next(data) == false)
			break;
		if (data)
			data = (char*)data + fAppender->fElemSize;
	}
	return origCount - count;
}

void* hsAppenderIterator::NextCount(int* countPtr)
{
	void*	item = nil;
	int		count = 0;

	if (fCurrBlock) {
		item = fCurrItem;
		count = ((char*)fCurrBlock->fStop - (char*)item) / fAppender->fElemSize;
		if (fCurrBlock->fNext) {
			fCurrBlock = fCurrBlock->fNext;
			fCurrItem = fCurrBlock->GetTop();
		}
	}
	if (countPtr)
		*countPtr = count;
	return item;
}

void* hsAppenderIterator::Prev()
{
	void*	item = nil;

	if (fCurrBlock) {
		item = fCurrItem;
		fCurrItem = (char*)item - fAppender->fElemSize;
		if (item == fCurrBlock->GetTop()) {
			if (fCurrBlock->fPrev) {
				fCurrBlock = fCurrBlock->fPrev;
				fCurrItem = (char*)fCurrBlock->fStop - fAppender->fElemSize;
			}
		} else if (item == fCurrBlock->fFirst)
			fCurrBlock = nil;
	}
	return item;
}

hsBool hsAppenderIterator::Prev(void* data)
{
	void*	item = this->Prev();

	if (item) {
		if (data)
			HSMemory::Copy(data, item, fAppender->fElemSize);
		return true;
	}
	return false;
}
