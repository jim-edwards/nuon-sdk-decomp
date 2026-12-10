// hsRegistry: a dictionary of named procedures that recreate objects from
// a stream, and the reading of an object by name or by index (its stream
// data is preceded by its length, so an unknown object can be skipped).

#include "hsRegistry.h"
#include "hsMemory.h"
#include "hsStream.h"
#include "hsExceptions.h"
#include <string.h>

class hsRegistryDict {
	struct Elem {
		char*				fName;
		hsRegistry::Proc	fProc;
	};
	hsTAppender<Elem>	fList;
	hsChunkAllocator	fStrings;

	Elem*	FindElem(const char name[], Int32* index) const;
public:
			hsRegistryDict();

	void	Reset();
	hsRegistry::Proc	Get(Int32 index) const;
	hsBool	Find(const char name[], Int32* index) const;
	void	Add(const char name[], hsRegistry::Proc proc);
	hsBool	Set(const char name[], hsRegistry::Proc proc);
};

hsRegistryDict::hsRegistryDict() : fList(16), fStrings(256)
{
}

hsRegistryDict::Elem* hsRegistryDict::FindElem(const char name[], Int32* index) const
{
	hsTAppenderIterator<Elem>	iter;
	Elem*	elem;
	Int32	i = 0;

	iter.ResetToHead(&fList);
	while ((elem = iter.Next()) != nil) {
		if (::strcmp(name, elem->fName) == 0) {
			if (index)
				*index = i;
			return elem;
		}
		i++;
	}
	return nil;
}

void hsRegistryDict::Reset()
{
	fList.Reset();
	fStrings.Reset();
}

hsRegistry::Proc hsRegistryDict::Get(Int32 index) const
{
	hsTAppenderIterator<Elem>	iter;

	iter.ResetToHead(&fList);
	while (--index >= 0)
		hsThrowIfNilParam(iter.Next());

	Elem*	elem = iter.Next();

	hsThrowIfNilParam(elem);
	return elem->fProc;
}

hsBool hsRegistryDict::Find(const char name[], Int32* index) const
{
	return this->FindElem(name, index) != nil;
}

void hsRegistryDict::Add(const char name[], hsRegistry::Proc proc)
{
	Elem*	elem = fList.PushTail();

	elem->fProc = proc;
	elem->fName = (char*)fStrings.Allocate(::strlen(name) + 1, nil, true);
	::strcpy(elem->fName, name);
}

hsBool hsRegistryDict::Set(const char name[], hsRegistry::Proc proc)
{
	Elem*	elem = this->FindElem(name, nil);

	if (elem) {
		elem->fProc = proc;
		return true;
	}
	return false;
}

//////////////////////////////////////////////////////////////////////////////

hsRegistry::hsRegistry() : fDict(nil), fCount(0)
{
}

hsRegistry::~hsRegistry()
{
	delete fDict;
}

void hsRegistry::Reset()
{
	if (fDict) {
		delete fDict;
		fDict = nil;
	}
	fCount = 0;
}

hsRegistry::Proc hsRegistry::Get(Int32 index)
{
	hsThrowIfNilParam(fDict);
	return fDict->Get(index);
}

hsRegistry::Proc hsRegistry::Find(const char name[], Int32* index)
{
	Int32	i;

	if (name == nil || fDict == nil || fDict->Find(name, &i) == false)
		return nil;

	Proc	proc = fDict->Get(i);

	if (proc && index)
		*index = i;
	return proc;
}

void hsRegistry::Register(const char name[], Proc proc)
{
	if (name && proc) {
		if (fDict == nil)
			fDict = new hsRegistryDict;
		if (fDict->Find(name, nil) == false)
			fDict->Add(name, proc);
		else
			fDict->Set(name, proc);
		fCount += 1;
	}
}

void hsRegistry::Unregister(const char name[])
{
	if (this->Find(name, nil)) {
		fDict->Set(name, nil);
		if (--fCount == 0)
			fDict->Reset();
	}
}

void* hsRegistry::ReanimateName(const char name[], hsInputStream* stream)
{
	Int32	index;

	if (this->Find(name, &index))
		return this->ReanimateIndex(index, stream);

	Int32	length = stream->ReadSwap32();

	hsThrowIfFalse(length >= 0);
	if (length)
		stream->Skip(length);
	return nil;
}

void* hsRegistry::ReanimateIndex(int index, hsInputStream* stream)
{
	Proc	proc = this->Get(index);
	void*	obj = nil;
	Int32	length = stream->ReadSwap32();
	UInt32	start = stream->GetBytesRead();

	if (proc) {
		try {
			obj = proc(this, stream);
		} catch (...) {
		}
	}

	Int32	bytesRead = stream->GetBytesRead() - start;

	if (obj)
		hsThrowIfFalse(bytesRead == length);
	else {
		hsThrowIfFalse(bytesRead <= length);
		if (bytesRead < length)
			stream->Skip(length - bytesRead);
	}
	return obj;
}
