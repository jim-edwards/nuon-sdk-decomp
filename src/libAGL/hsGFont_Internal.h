// hsGFont_Internal.h: the font class, which hsGFontT2K.h builds on. The
// SDK doesn't have this header; it is written from libAGL's objects (the
// class layout and the order of its virtual functions).

#ifndef hsGFont_Internal_DEFINED
#define hsGFont_Internal_DEFINED

#include "hsGFont.h"

class hsGFont {
	hsGFontID	fFontID;
	UInt32		fFormat;
	Int32		fAccessCount;
protected:
	virtual void	AcquireSelf();
	virtual void	ReleaseSelf();
public:
				hsGFont(UInt32 format);
				hsGFont(hsGFontID fontID, UInt32 format);
	virtual		~hsGFont();

	hsGFontID	GetID() const { return fFontID; }
	UInt32		GetFormat() const { return fFormat; }

	void		AcquireAccess();
	void		ReleaseAccess();
	void		AssertAccess() { hsAssert(fAccessCount > 0, "font not acquired"); }

	static hsGFont*	Find(hsGFontID fontID);		// the default font if there's none

	virtual UInt32	GetName(hsGFontList::NameID nameID, char name[]) = 0;
	virtual hsBool	MatchName(hsGFontList::NameID nameID, const char name[]) = 0;
	virtual UInt32	GetDataLength() = 0;
	virtual UInt32	getT2KDataLength();
	virtual const void*	GetChunk(UInt32 offset, UInt32 length, void* dstOrNil = nil) = 0;
	virtual const void*	getT2KChunk(UInt32 offset, UInt32 length, void* dst);
};

//	Holds a font's access for the life of a block.
//
class hsGFontAccess {
	hsGFont*	fFont;
public:
	hsGFontAccess(hsGFont* font) : fFont(font) { font->AcquireAccess(); }
	~hsGFontAccess() { fFont->ReleaseAccess(); }
};

#endif
