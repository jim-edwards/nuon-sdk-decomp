// hsGFontList_Internal.h: the global list of fonts behind hsGFontList
// (hsGFontList.cpp, with LoadFonts in NuonFontlist.cpp). The SDK doesn't
// have this header; it is written from libAGL's objects.

#ifndef hsGFontList_Internal_DEFINED
#define hsGFontList_Internal_DEFINED

#include "hsGFont_Internal.h"
#include "hsTemplates.h"

class hsGGlobalFontList {
public:
	hsTArray<hsGFont*>	fFonts;
	hsGFont*			fDefaultFont;

				hsGGlobalFontList() : fDefaultFont(nil) {}
				~hsGGlobalFontList();

	void		LoadFonts();
	hsGFont*	GetDefaultFont();
	hsGFont*	FindByID(hsGFontID fontID);
	hsGFont*	FindByName(hsGFontList::NameID nameID, const char name[]);

	static hsGGlobalFontList*	gFontList;

	static hsGGlobalFontList*	GetGlobalList();
	static void					KillGlobalList();
};

//	The names to try, in order, for the default font (nil-terminated)
extern const char* gDefaultFontNames[];

#endif
