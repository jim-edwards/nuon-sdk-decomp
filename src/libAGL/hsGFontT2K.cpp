// hsGFontT2K: the sfnt (TrueType) fonts that T2K scales: the table
// directory, table lookup, names and character mapping, and fonts read
// from a file on demand or held in RAM.

#include "hsMemory.h"
#include "hsGFontT2K.h"
#include "hsSfnt.h"
#include "hsString.h"
#include "hsExceptions.h"
#include <string.h>

hsGSfntFont::~hsGSfntFont()
{
	HSMemory::Delete(fDirectory);
}

hsSfntDirectory* hsGSfntFont::LoadDirectory()
{
	hsSfntDirectory	header;

	this->GetChunk(0, sizeof_hsSfntDirectory, &header);

	UInt32				size = header.numOffsets * sizeof(hsSfntDirectoryEntry) + sizeof_hsSfntDirectory;
	hsSfntDirectory*	dir = (hsSfntDirectory*)HSMemory::New(size);

	this->GetChunk(0, size, dir);
	return dir;
}

void hsGSfntFont::ReleaseDirectory(hsSfntDirectory* dir)
{
	if (fDirectory) {
		HSMemory::Delete(fDirectory);
		fDirectory = nil;
	}
}

void hsGSfntFont::ReleaseSelf()
{
	this->ReleaseDirectory(fDirectory);
}

const hsSfntDirectory* hsGSfntFont::GetDirectory()
{
	if (fDirectory == nil)
		fDirectory = this->LoadDirectory();
	return fDirectory;
}

UInt32 hsGSfntFont::GetDataLength()
{
	return hsSfnt::ComputeSize(this->GetDirectory());
}

UInt32 hsGSfntFont::FindTableSize(UInt32 tableTag)
{
	UInt32	size;

	hsSfnt::FindTableOffset(this->GetDirectory(), tableTag, &size);
	return size;
}

UInt32 hsGSfntFont::FindTableOffset(UInt32 tableTag)
{
	UInt32	size;

	return hsSfnt::FindTableOffset(this->GetDirectory(), tableTag, &size);
}

const void* hsGSfntFont::FindTable(UInt32 tableTag, void* data)
{
	UInt32	size;
	UInt32	offset = hsSfnt::FindTableOffset(this->GetDirectory(), tableTag, &size);

	if (offset)
		return this->GetChunk(offset, size, data);
	return nil;
}

UInt16 hsGSfntFont::Char2Glyph(UInt16 charCode, hsBool isUnicode)
{
	UInt16	glyph;
	const hsSfntCMapHeader*		cmap = (const hsSfntCMapHeader*)this->FindTable(kCmapFontTableTag);
	const hsSfntCMapSubHeader*	sub = hsSfnt::FindCmapSubTable(cmap, kMacintoshPlatform, kRomanScript);
	char	c = (char)charCode;

	hsSfnt::ApplyCmapSubTable(sub, 1, &c, false, &glyph);
	return glyph;
}

static UInt32 hsGFont_Name_To_Sfnt_Name(hsGFontList::NameID nameID)
{
	static const UInt32 gNameTable[] = {
		kFamilyFontName, kStyleFontName, kFullFontName, kPostscriptFontName
	};

	return gNameTable[nameID];
}

UInt32 hsGSfntFont::GetName(hsGFontList::NameID nameID, char name[])
{
	UInt32			length = 0;
	hsGFontAccess	access(this);
	const hsSfntNameHeader*	table = (const hsSfntNameHeader*)this->FindTable(kNameFontTableTag);

	if (table) {
		UInt32	index;

		length = hsSfnt::FindName(table, hsGFont_Name_To_Sfnt_Name(nameID), kMacintoshPlatform,
								  kRomanScript, kEnglishLanguage, &index);
		if (length && name) {
			hsSfnt::GetName(table, index, (Byte*)name);
			name[length] = 0;
		}
	}
	return length;
}

hsBool hsGSfntFont::MatchName(hsGFontList::NameID nameID, const char name[])
{
	hsGFontAccess	access(this);
	const hsSfntNameHeader*	table = (const hsSfntNameHeader*)this->FindTable(kNameFontTableTag);

	if (table)
		return hsSfnt::MatchName(table, hsGFont_Name_To_Sfnt_Name(nameID), kMacintoshPlatform,
								 kRomanScript, kEnglishLanguage, ::strlen(name), (const Byte*)name);
	return false;
}

//////////////////////////////////////////////////////////////////////////////

void hsGChunkStorageSfntFont::ReleaseSelf()
{
	this->hsGSfntFont::ReleaseSelf();
	fStorage.Reset();
}

//////////////////////////////////////////////////////////////////////////////

hsGFileSfntFont::hsGFileSfntFont(const char name[], UInt32 format) : hsGChunkStorageSfntFont(format)
{
	fFILE = nil;
	fName = hsStrdup(name);
}

hsGFileSfntFont::~hsGFileSfntFont()
{
	delete[] fName;
	if (fFILE)
		::fclose(fFILE);
}

void hsGFileSfntFont::AcquireSelf()
{
	fFILE = ::fopen(fName, "rb");
	hsThrowIfTrue(fFILE == nil, hsError::kOSError);
	this->hsGFont::AcquireSelf();
}

void hsGFileSfntFont::ReleaseSelf()
{
	this->hsGChunkStorageSfntFont::ReleaseSelf();
	hsThrowIfTrue(fFILE == nil);
	::fclose(fFILE);
	fFILE = nil;
}

UInt32 hsGFileSfntFont::GetDataLength()
{
	hsThrowIfOSErr(::fseek(fFILE, 0, SEEK_END));

	long	length = ::ftell(fFILE);

	hsThrowIfTrue(length < 0, hsError::kOSError);
	return length;
}

const void* hsGFileSfntFont::GetChunk(UInt32 offset, UInt32 length, void* dstOrNil)
{
	hsThrowIfOSErr(::fseek(fFILE, offset, SEEK_SET));
	if (dstOrNil == nil)
		dstOrNil = fStorage.Allocate(length, nil, true);
	hsThrowIfTrue(::fread(dstOrNil, 1, length, fFILE) != length, hsError::kOSError);
	return dstOrNil;
}

//////////////////////////////////////////////////////////////////////////////

hsGRAMSfntFont::hsGRAMSfntFont(UInt32 length, void* sfnt, hsBool doDelete, UInt32 format)
	: hsGSfntFont(format)
{
	fLength = length;
	fData = sfnt;
	fDoDelete = doDelete;
}

hsGRAMSfntFont::~hsGRAMSfntFont()
{
	if (fDoDelete)
		HSMemory::Delete(fData);
}

UInt32 hsGRAMSfntFont::GetDataLength()
{
	return fLength;
}

const void* hsGRAMSfntFont::GetChunk(UInt32 offset, UInt32 length, void* dstOrNil)
{
	hsThrowIfBadParam(offset + length > fLength);

	if (dstOrNil == nil)
		return (char*)fData + offset;
	HSMemory::Copy(dstOrNil, (char*)fData + offset, length);
	return dstOrNil;
}

hsGRAMSfntFont* hsGRAMSfntFont::FileToRAM(FILE* f, UInt32 format)
{
	int		err = ::fseek(f, 0, SEEK_END);

	if (err)
		return nil;

	long	length = ::ftell(f);

	if (length < 0)
		return nil;
	err = ::fseek(f, 0, SEEK_SET);
	if (err)
		return nil;

	void*	data = HSMemory::SoftNew(length);

	if (data == nil)
		return nil;
	if (length != ::fread(data, 1, length, f)) {
		HSMemory::Delete(data);
		return nil;
	}
	return new hsGRAMSfntFont(length, data, true, format);
}
