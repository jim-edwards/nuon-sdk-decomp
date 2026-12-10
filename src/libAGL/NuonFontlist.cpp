// NuonFontlist: NuonFontList, which lets a program name the fonts the
// global font list loads (files, or sfnt data already in memory) and add
// fonts later, and hsGGlobalFontList::LoadFonts, which loads them.

#include "NuonFontlist.h"
#include "hsGFontList_Internal.h"
#include "hsMemory.h"
#include "hsGFontT2K.h"
#include "hsExceptions.h"
#include <stdio.h>

const char* gDefaultFontNames[] = { nil };

const UInt32 NuonFontList::kNuon_TrueType_hsGFontFormat = 'true';
const UInt32 NuonFontList::kNuon_kSbits_hsGFontFormat = 'DUMY';

FontFileBlock** NuonFontList::mInitFontFiles = nil;
FontRamBlock** NuonFontList::mInitFontRamBlks = nil;

void NuonFontList::KillFontList()
{
	hsGFontList::KillFontList();
	if (mInitFontFiles)
		delete mInitFontFiles;
	if (mInitFontRamBlks)
		delete mInitFontRamBlks;
}

void NuonFontList::SetInitFileList(FontFileBlock** initFontFiles, int numFonts)
{
	if (initFontFiles && numFonts) {
		int	count;

		if (numFonts == LOAD_ALL) {
			count = 0;
			while (initFontFiles[count])
				count++;
		} else
			count = numFonts;
		mInitFontFiles = new FontFileBlock*[count + 1];
		for (int i = 0; i < count; i++)
			mInitFontFiles[i] = initFontFiles[i];
		mInitFontFiles[count] = nil;
	}
}

void NuonFontList::SetInitRamBlks(FontRamBlock** initFontRamBlks, int numFonts)
{
	if (initFontRamBlks && numFonts) {
		int	count;

		if (numFonts == LOAD_ALL) {
			count = 0;
			while (initFontRamBlks[count])
				count++;
		} else
			count = numFonts;
		mInitFontRamBlks = new FontRamBlock*[count + 1];
		for (int i = 0; i < count; i++)
			mInitFontRamBlks[i] = initFontRamBlks[i];
		mInitFontRamBlks[count] = nil;
	}
}

void hsGGlobalFontList::LoadFonts()
{
	if (NuonFontList::mInitFontFiles) {
		FontFileBlock**	blk = NuonFontList::mInitFontFiles;
		FILE*			f = nil;

		while (*blk) {
			if (f == nil)
				f = ::fopen((*blk)->fontFileName, "rb");
			else
				f = ::freopen((*blk)->fontFileName, "rb", f);
			if (f) {
				hsGFont*	font = hsGRAMSfntFont::FileToRAM(f, (*blk)->fontFormat);

				fFonts.Append(font);
			}
			blk++;
		}
		::fclose(f);
	} else if (NuonFontList::mInitFontRamBlks) {
		FontRamBlock**	blk = NuonFontList::mInitFontRamBlks;

		while (*blk) {
			fFonts.Append(new hsGRAMSfntFont((*blk)->length, (*blk)->fontMemStart, false, (*blk)->fontFormat));
			blk++;
		}
	}
}

hsGFontID hsGFontList::AddFontFile(const char name[], UInt32 format)
{
	hsGFont*	font;

	if (format == 0)
		format = NuonFontList::kNuon_TrueType_hsGFontFormat;

	FILE*	f = ::fopen(name, "rb");

	if (f) {
		font = hsGRAMSfntFont::FileToRAM(f, format);
		if (font)
			hsGGlobalFontList::GetGlobalList()->fFonts.Append(font);
		::fclose(f);
	}
	return font ? font->GetID() : 0;
}

hsGFontID NuonFontList::AddAllocatedFont(FontRamBlock* blk, hsBool doDelete)
{
	return AddAllocatedFont(blk->length, blk->fontMemStart, doDelete, blk->fontFormat);
}

hsGFontID NuonFontList::AddAllocatedFont(UInt32 length, void* sfnt, hsBool doDelete, UInt32 format)
{
	if (format == 0)
		format = kNuon_TrueType_hsGFontFormat;

	hsGFont*	font = new hsGRAMSfntFont(length, sfnt, doDelete, format);

	if (font)
		hsGGlobalFontList::GetGlobalList()->fFonts.Append(font);
	if (font == nil)
		return 0;
	return font->GetID();
}
