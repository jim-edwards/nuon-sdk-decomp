// hsGFontDict.h: the fonts a stream has named so far, which later
// references give by index (hsGStreamDevice.cpp, hsGStreamPlayback.cpp).
// The SDK doesn't have this header; it is written from libAGL's objects.

#ifndef hsGFontDict_DEFINED
#define hsGFontDict_DEFINED

#include "hsTemplates.h"

class hsGFontDict {
public:
	hsTArray<UInt32>	fFonts;

	int		Find(UInt32 fontID) const { return fFonts.Find(fontID); }
	void	Append(UInt32 fontID) { fFonts.Append(fontID); }
	UInt32	Get(int index) const { return fFonts[index]; }
};

#endif
