// hsGScalerContextT2K: the scaler context that draws outline fonts through
// T2K, and the cache of T2K instances it shares between contexts. The SDK
// doesn't ship this header; it is written from the object (gcc emits the
// classes' vtables, type information and inline functions there, which
// #pragma interface does).

#ifndef hsGScalerContextT2K_DEFINED
#define hsGScalerContextT2K_DEFINED

#pragma interface

#include "hsGScalerContext.h"
#include "hsRefCnt.h"
#include "hsTemplates.h"

extern "C" {
#include "../t2k/t2k.h"
}

class hsGFont;

class T2KEntry;

class hsGScalerContextT2K : public hsGScalerContext {
	T2KEntry*	fEntry;
	UInt32		fGreyScaleLevel;
	UInt32		fRenderFlags;	// T2K_GRID_FIT unless the contours are linear
	UInt32		fFracPenDelta;
	hsBool32	fAntiAlias;

	T2K*			SetupTrans();
protected:
	virtual void	GenerateMetrics(hsGGlyph* glyph);
	virtual void	GenerateImage(const hsGGlyph* glyph, void* buffer);
	virtual void	GeneratePath(const hsGGlyph* glyph, hsPath* path);
	virtual void	GenerateLineHeight(hsFixedPoint* ascent, hsFixedPoint* descent, hsFixedPoint* baseline);
	virtual void	GenerateKerning(UInt32 count, const UInt16 charCodes[], hsGGlyph glyphs[], hsFixedPoint positions[]);
public:
					hsGScalerContextT2K(hsConstDescriptor desc, hsBool isUnicode);
	virtual			~hsGScalerContextT2K();
};

//	One font (at one boldness) opened for T2K
class T2KEntry : public hsRefCnt {
	T2K*		fT2K;
	UInt8*		fData;			// a font read into memory
	hsGFont*	fFont;
	hsFixed		fBoldness;
	hsBool32	fIsUnicode;
public:
				T2KEntry(hsGFont* font, hsFixed boldness, hsBool isUnicode);
	virtual		~T2KEntry();

	hsGFont*	GetFont() const { return fFont; }
	hsFixed		GetBoldness() const { return fBoldness; }
	hsBool		IsUnicode() const { return hsIntToBool(fIsUnicode); }

	T2K*		GetT2K();
	void		ZapT2K();
};

class hsGT2KCache {
	static hsTArray<T2KEntry*>	gT2KCache;
public:
	static T2KEntry*	RefEntry(hsGFontID fontID, hsFixed boldness, hsBool isUnicode);
	static void			Remove(T2KEntry* entry);
};

#endif
