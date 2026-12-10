// hsGFontList: finding fonts in the global list by ID or by name, and
// their names, with a cache of the names already asked for (and one of
// the names that weren't found).

#include "hsGFontList_Internal.h"
#include "hsGGlyphCache.h"
#include "hsMemory.h"
#include "hsExceptions.h"
#include <string.h>

static inline char hsToLower(char c)
{
	if (c >= 'A' && c <= 'Z')
		c += 'a' - 'A';
	return c;
}

static hsBool hsStrEQNoCase(const char s1[], const char s2[])
{
	while (*s1 && *s2) {
		if (hsToLower(*s1) != hsToLower(*s2))
			return false;
		s1++;
		s2++;
	}
	return *s1 == *s2;
}

//////////////////////////////////////////////////////////////////////////////

class hsGFontNameCache {
	struct FontNameRec {
		hsGFontID	fID;
		char*		fName;
	};
	hsTAppender<FontNameRec>	fLists[hsGFontList::kNameCount];
	hsChunkAllocator			fStrings;
public:
	hsGFontID	Find(hsGFontList::NameID nameID, const char name[]);
	const char*	Find(hsGFontID fontID, hsGFontList::NameID nameID);
	void		Add(hsGFontID fontID, hsGFontList::NameID nameID, const char name[]);
};

hsGFontID hsGFontNameCache::Find(hsGFontList::NameID nameID, const char name[])
{
	hsTAppenderIterator<FontNameRec>	iter(&fLists[nameID]);
	FontNameRec*	rec;

	while ((rec = iter.Next()) != nil)
		if (hsStrEQNoCase(name, rec->fName))
			return rec->fID;
	return 0;
}

const char* hsGFontNameCache::Find(hsGFontID fontID, hsGFontList::NameID nameID)
{
	hsTAppender<FontNameRec>*	list = &fLists[nameID];
	hsTAppenderIterator<FontNameRec>	iter(list);
	FontNameRec*	rec;

	while ((rec = iter.Next()) != nil)
		if (rec->fID == fontID)
			return rec->fName;
	return nil;
}

void hsGFontNameCache::Add(hsGFontID fontID, hsGFontList::NameID nameID, const char name[])
{
	FontNameRec	rec;

	rec.fID = fontID;
	rec.fName = (char*)fStrings.SoftAllocate(::strlen(name) + 1, name, true);
	if (rec.fName)
		fLists[nameID].PushTail(rec);
}

static hsGFontNameCache*	gFontNameCache = nil;
static hsGFontNameCache*	gBadNameCache = nil;

static void ASSURE_FONT_NAME_CACHE()
{
	if (gFontNameCache == nil) {
		gFontNameCache = new hsGFontNameCache;
		gBadNameCache = new hsGFontNameCache;
	}
}

static void DELETE_FONT_NAME_CACHE()
{
	delete gFontNameCache;
	gFontNameCache = nil;
	delete gBadNameCache;
	gBadNameCache = nil;
}

//////////////////////////////////////////////////////////////////////////////

static hsBool findFontByName(hsGFont*& font, void* nameID, void* name)
{
	return font->MatchName(*(hsGFontList::NameID*)nameID, (const char*)name);
}

static hsBool deleteFont(hsGFont*& font)
{
	delete font;
	return false;
}

hsGGlobalFontList* hsGGlobalFontList::gFontList = nil;

hsGGlobalFontList::~hsGGlobalFontList()
{
	fFonts.ForEach(deleteFont);
}

hsGFont* hsGGlobalFontList::GetDefaultFont()
{
	if (fDefaultFont == nil) {
		const char**	name = gDefaultFontNames;

		hsThrowIfBadParam(fFonts.Count() == 0);
		for (; *name; name++)
			if ((fDefaultFont = this->FindByName(hsGFontList::kFullName, *name)) != nil)
				break;
		if (fDefaultFont == nil)
			fDefaultFont = fFonts[0];
	}
	return fDefaultFont;
}

hsGFont* hsGGlobalFontList::FindByID(hsGFontID fontID)
{
	hsGFont**	iter = fFonts.FirstIter();
	hsGFont**	stop = fFonts.StopIter();

	for (; iter != stop; iter++)
		if ((*iter)->GetID() == fontID)
			return *iter;
	return nil;
}

hsGFont* hsGGlobalFontList::FindByName(hsGFontList::NameID nameID, const char name[])
{
	hsGFont**	font = fFonts.ForEach(findFontByName, &nameID, (void*)name);

	return font ? *font : nil;
}

hsGGlobalFontList* hsGGlobalFontList::GetGlobalList()
{
	if (gFontList == nil) {
		gFontList = new hsGGlobalFontList;
		gFontList->LoadFonts();
	}
	return gFontList;
}

void hsGGlobalFontList::KillGlobalList()
{
	delete gFontList;
	gFontList = nil;
}

//////////////////////////////////////////////////////////////////////////////

UInt32 hsGFontList::Count()
{
	return hsGGlobalFontList::GetGlobalList()->fFonts.Count();
}

hsGFontID hsGFontList::Get(UInt32 index)
{
	return hsGGlobalFontList::GetGlobalList()->fFonts[index]->GetID();
}

hsGFontID hsGFontList::Find(NameID nameID, const char name[])
{
	ASSURE_FONT_NAME_CACHE();

	if (nameID == kAnyName) {
		NameID	order[] = { kFullName, kPostScriptName, kFamilyName, kStyleName };

		for (int i = 0; i < kNameCount; i++) {
			hsGFontID	fontID = hsGFontList::Find(order[i], name);

			if (fontID)
				return fontID;
		}
		return 0;
	}

	hsGFontID	fontID = gFontNameCache->Find(nameID, name);

	if (fontID == 0 && gBadNameCache->Find(nameID, name) == 0) {
		hsGFont*	font = hsGGlobalFontList::GetGlobalList()->FindByName(nameID, name);

		if (font) {
			fontID = font->GetID();
			gFontNameCache->Add(fontID, nameID, name);
		} else
			gBadNameCache->Add((hsGFontID)-1, nameID, name);
	}
	return fontID;
}

UInt32 hsGFontList::GetName(hsGFontID fontID, NameID nameID, char name[])
{
	ASSURE_FONT_NAME_CACHE();

	if (nameID == kAnyName) {
		NameID	order[] = { kFullName, kPostScriptName, kFamilyName, kStyleName };

		for (int i = 0; i < kNameCount; i++) {
			UInt32	length = hsGFontList::GetName(fontID, order[i], name);

			if (length)
				return length;
		}
		return 0;
	}

	const char*	cached = gFontNameCache->Find(fontID, nameID);

	if (cached) {
		::strcpy(name, cached);
		return ::strlen(name);
	}

	hsGFont*	font = hsGFont::Find(fontID);

	if (font == nil)
		return 0;

	UInt32	length = font->GetName(nameID, name);

	gFontNameCache->Add(fontID, nameID, name);
	return length;
}

hsBool hsGFontList::MatchName(hsGFontID fontID, NameID nameID, const char name[])
{
	ASSURE_FONT_NAME_CACHE();

	if (nameID == kAnyName) {
		NameID	order[] = { kFullName, kPostScriptName, kFamilyName, kStyleName };

		for (int i = 0; i < kNameCount; i++)
			if (hsGFontList::MatchName(fontID, order[i], name))
				return true;
		return false;
	}

	const char*	cached = gFontNameCache->Find(fontID, nameID);

	if (cached)
		return ::strcmp(name, cached) == 0;

	hsGFont*	font = hsGFont::Find(fontID);

	if (font == nil)
		return false;
	return font->MatchName(nameID, name);
}

hsBool hsGFontList::FontExists(hsGFontID fontID)
{
	if (fontID == 0)
		return true;	// the default font

	hsGFont*	font = hsGGlobalFontList::GetGlobalList()->FindByID(fontID);

	return font && font->GetID() == fontID;
}

hsGFontID hsGFontList::GetRealFontID(hsGFontID fontID)
{
	return hsGFont::Find(fontID)->GetID();
}

void hsGFontList::KillFontList()
{
	hsGGlyphStrike::KillGlyphCache();
	DELETE_FONT_NAME_CACHE();
	hsGGlobalFontList::KillGlobalList();
}

hsBool hsGFontList::RemoveFont(hsGFontID fontID)
{
	if (fontID == 0)
		return false;

	hsGFont*	font = hsGFont::Find(fontID);

	if (font == nil || font->GetID() != fontID)
		return false;

	hsGGlyphStrike::KillGlyphCache();
	DELETE_FONT_NAME_CACHE();
	delete font;
	hsGGlobalFontList::GetGlobalList()->fFonts.RemoveItem(font);
	return true;
}

hsGFont* hsGFont::Find(hsGFontID fontID)
{
	hsGGlobalFontList*	list = hsGGlobalFontList::GetGlobalList();
	hsGFont*			font = list->FindByID(fontID);

	if (font == nil)
		font = list->GetDefaultFont();
	return font;
}
