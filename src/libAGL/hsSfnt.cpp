// hsSfnt: lookups in TrueType (sfnt) font data: the table directory, the
// name table and the cmap's character-to-glyph subtables (formats 0, 2,
// 4 and 6).

#include "hsSfnt.h"
#include "hsMemory.h"
#include "hsExceptions.h"
#include <string.h>

UInt32 hsSfnt::ComputeSize(const hsSfntDirectory* dir)
{
	UInt32	maxOffset = 0;
	int		maxIndex = 0;

	for (int i = 0; i < dir->numOffsets; i++)
		if (dir->table[i].offset > maxOffset) {
			maxOffset = dir->table[i].offset;
			maxIndex = i;
		}
	return maxOffset + dir->table[maxIndex].length;
}

UInt32 hsSfnt::FindTableOffset(const hsSfntDirectory* sfnt, hsSfntTableTag tableTag, UInt32* tableSize)
{
	int	count = sfnt->numOffsets;

	for (int i = 0; i < count; i++)
		if (sfnt->table[i].tableTag == tableTag) {
			if (tableSize)
				*tableSize = sfnt->table[i].length;
			return sfnt->table[i].offset;
		}
	if (tableSize)
		*tableSize = 0;
	return 0;
}

UInt32 hsSfnt::FindName(const hsSfntNameHeader* table, UInt16 nameID, UInt16 plat, UInt16 script, UInt16 lang, UInt32* index)
{
tryAgain:
	if (table) {
		int	count = table->count;
		const hsSfntNameRecord*	rec = table->rec;

		for (int i = 0; i < count; i++, rec++)
			if ((plat == kSfnt_WildCard || plat == rec->platformID) &&
				(script == kSfnt_WildCard || script == rec->scriptID) &&
				(lang == kSfnt_WildCard || lang == rec->languageID) &&
				(nameID == kSfnt_WildCard || nameID == rec->nameID)) {
				if (index)
					*index = i;
				return rec->length;
			}
	}
	if (plat == kMacintoshPlatform) {
		plat = kISOPlatform_DEAD;
		goto tryAgain;
	}
	return 0;
}

UInt32 hsSfnt::GetName(const hsSfntNameHeader* table, UInt32 index, Byte name[])
{
	UInt32	length = 0;

	if (table) {
		const hsSfntNameRecord*	rec = &table->rec[index];

		length = rec->length;
		if (name)
			HSMemory::Copy(name, (const char*)table + table->stringOffset + rec->offset, length);
	}
	return length;
}

hsBool hsSfnt::MatchName(const hsSfntNameHeader* table, UInt16 nameID, UInt16 plat,
						UInt16 script, UInt16 lang, int length, const Byte name[])
{
tryAgain:
	if (table) {
		int	count = table->count;
		const hsSfntNameRecord*	rec = table->rec;

		for (int i = 0; i < count; i++, rec++)
			if ((plat == kSfnt_WildCard || plat == rec->platformID) &&
				(script == kSfnt_WildCard || script == rec->scriptID) &&
				(lang == kSfnt_WildCard || lang == rec->languageID) &&
				(nameID == kSfnt_WildCard || nameID == rec->nameID)) {
				if (length == rec->length &&
					HSMemory::Equal(name, (const char*)table + table->stringOffset + rec->offset, length))
					return true;
				return false;
			}
	}
	if (plat == kMacintoshPlatform) {
		plat = kISOPlatform_DEAD;
		goto tryAgain;
	}
	return false;
}

const hsSfntCMapSubHeader* hsSfnt::FindCmapSubTable(const hsSfntCMapHeader* cmap, int platformID, int encodingID)
{
	int	count = cmap->numTables;

	for (int i = 0; i < count; i++)
		if (cmap->encoding[i].platformID == platformID && cmap->encoding[i].scriptID == encodingID)
			return (const hsSfntCMapSubHeader*)((const char*)cmap + cmap->encoding[i].offset);
	return nil;
}

// The subtable formats, after the common header (sizeof_hsSfntCMapSubHeader,
// unpadded, into the subtable)

struct hsSfntCMapFormat4 {
	UInt16	segCountX2;
	UInt16	searchRange;
	UInt16	entrySelector;
	UInt16	rangeShift;
	UInt16	endCount[1];
};

struct hsSfntCMapFormat6 {
	UInt16	firstCode;
	UInt16	entryCount;
	UInt16	glyphIdArray[1];
};

static int ApplyCmap_Src8_Format0(const hsSfntCMapSubHeader* subHead, int length, const UInt8 text[], UInt16 glyphs[])
{
	const UInt8*	glyphIdArray = (const UInt8*)subHead + sizeof_hsSfntCMapSubHeader;

	for (int i = 0; i < length; i++)
		glyphs[i] = glyphIdArray[text[i]];
	return length;
}

static int ApplyCmap_Src16_Format0(const hsSfntCMapSubHeader* subHead, int length, const UInt16 text[], UInt16 glyphs[])
{
	const UInt8*	glyphIdArray = (const UInt8*)subHead + sizeof_hsSfntCMapSubHeader;

	for (int i = 0; i < length; i++)
		if (text[i] > 255)
			glyphs[i] = 0;
		else
			glyphs[i] = glyphIdArray[text[i]];
	return length;
}

static int ApplyCmap_Src16_Format2(const hsSfntCMapSubHeader* subHead, int length, const UInt16 text[], UInt16 glyphs[])
{
	const UInt16*	subHeaderKeys = (const UInt16*)((const char*)subHead + sizeof_hsSfntCMapSubHeader);

	length >>= 1;
	for (int i = 0; i < length; i++) {
		UInt16		c = *text++;
		int			key = subHeaderKeys[c >> 8];

		if (c < 256)
			key = 0;
		// the subHeader: firstCode, entryCount, idDelta, idRangeOffset
		const UInt16*	sh = (const UInt16*)((const char*)subHeaderKeys + key) + 256;
		int			index = (UInt8)c - sh[0];
		UInt16		glyph = 0;

		if (index >= 0 && index < sh[1]) {
			const Int16*	glyphArray = (const Int16*)((const char*)(sh + 3) + sh[3]);
			int	g = glyphArray[index];

			if ((UInt16)g)
				glyph = g + (Int16)sh[2];
		}
		*glyphs++ = glyph;
	}
	return length;
}

static int ApplyCmap_Format4(const hsSfntCMapSubHeader* subHead, int length, const void* text, int unicodeText, UInt16 glyphs[])
{
	const hsSfntCMapFormat4*	f4 = (const hsSfntCMapFormat4*)((const char*)subHead + sizeof_hsSfntCMapSubHeader);
	const UInt16*	endCount = f4->endCount;
	const UInt16*	startCount = (const UInt16*)((const char*)endCount + f4->segCountX2 + 2);
	const Int16*	idDelta = (const Int16*)((const char*)startCount + f4->segCountX2);
	const UInt16*	idRangeOffset = (const UInt16*)((const char*)idDelta + f4->segCountX2);
	int				segCount = f4->segCountX2 >> 1;

	if (unicodeText)
		length >>= 1;
	for (int i = 0; i < length; i++) {
		UInt16		glyph = 0;
		unsigned	c;

		if (unicodeText)
			c = ((const UInt16*)text)[i];
		else
			c = ((const UInt8*)text)[i];
		for (int j = 0; j < segCount; j++)
			if (c <= endCount[j]) {
				if (c >= startCount[j])
					if (idRangeOffset[j] == 0)
						glyph = idDelta[j] + c;
					else {
						glyph = *(&idRangeOffset[j] + idRangeOffset[j] / 2 + c - startCount[j]);
						if (glyph)
							glyph += idDelta[j];
					}
				break;
			}
		glyphs[i] = glyph;
	}
	return length;
}

static int ApplyCmap_Src8_Format6(const hsSfntCMapSubHeader* subHead, int length, const UInt8 text[], UInt16 glyphs[])
{
	const hsSfntCMapFormat6*	f6 = (const hsSfntCMapFormat6*)((const char*)subHead + sizeof_hsSfntCMapSubHeader);
	const UInt16*	glyphIdArray = f6->glyphIdArray;
	unsigned	firstCode = f6->firstCode;
	UInt16		lastCode = firstCode + f6->entryCount - 1;

	for (int i = 0; i < length; i++) {
		unsigned	c = text[i];

		if (c < firstCode || c > lastCode)
			glyphs[i] = 0;
		else
			glyphs[i] = glyphIdArray[c - firstCode];
	}
	return length;
}

static int ApplyCmap_Src16_Format6(const hsSfntCMapSubHeader* subHead, int length, const UInt16 text[], UInt16 glyphs[])
{
	const hsSfntCMapFormat6*	f6 = (const hsSfntCMapFormat6*)((const char*)subHead + sizeof_hsSfntCMapSubHeader);
	const UInt16*	glyphIdArray = f6->glyphIdArray;
	unsigned	firstCode = f6->firstCode;
	UInt16		lastCode = firstCode + f6->entryCount - 1;

	length >>= 1;
	for (int i = 0; i < length; i++) {
		unsigned	c = text[i];

		if (c < firstCode || c > lastCode)
			glyphs[i] = 0;
		else
			glyphs[i] = glyphIdArray[c - firstCode];
	}
	return length;
}

int hsSfnt::ApplyCmapSubTable(const hsSfntCMapSubHeader* subHead, int length, const void* text,
								hsBool unicodeText, UInt16 glyphArray[])
{
	int	count = 0;

	switch (subHead->format) {
	case 0:
		if (unicodeText)
			count = ApplyCmap_Src16_Format0(subHead, length, (const UInt16*)text, glyphArray);
		else
			count = ApplyCmap_Src8_Format0(subHead, length, (const UInt8*)text, glyphArray);
		break;
	case 2:
		if (unicodeText)
			count = ApplyCmap_Src16_Format2(subHead, length, (const UInt16*)text, glyphArray);
		break;
	case 4:
		count = ApplyCmap_Format4(subHead, length, text, unicodeText, glyphArray);
		break;
	case 6:
		if (unicodeText)
			count = ApplyCmap_Src16_Format6(subHead, length, (const UInt16*)text, glyphArray);
		else
			count = ApplyCmap_Src8_Format6(subHead, length, (const UInt8*)text, glyphArray);
		break;
	}
	return count;
}
