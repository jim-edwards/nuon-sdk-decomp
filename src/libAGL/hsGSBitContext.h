// hsGSBitContext: the scaler context for sfnt fonts' embedded bitmaps (the
// 'bloc'/'bdat' or 'EBLC'/'EBDT' tables). The SDK doesn't ship this header;
// it is written from the object (gcc emits the class's vtable where its
// first virtual function is defined only for a class declared outside the
// main file).

#ifndef hsGSBitContext_DEFINED
#define hsGSBitContext_DEFINED

#include "hsGScalerContext.h"
#include "hsGFontT2K.h"
#include "hsSfnt.h"

class hsGSBitContext : public hsGScalerContext {
	hsGSfntFont*	fFont;
	UInt32			fBLOCOffset;
	UInt32			fBDATOffset;
	hsSfntBLOCEntry	fEntry;			// the strike nearest the requested size
	hsFixedMatrix	fMatrix;		// from the strike's pixels to the requested ones
	UInt32			fUnitsPerEm;
	UInt32			fNumLongMetrics;
protected:
	virtual void	GenerateMetrics(hsGGlyph* glyph);
	virtual void	GenerateImage(const hsGGlyph* glyph, void* buffer);
	virtual void	GeneratePath(const hsGGlyph* glyph, hsPath* path);
	virtual void	GenerateLineHeight(hsFixedPoint* ascent, hsFixedPoint* descent, hsFixedPoint* baseline);
public:
					hsGSBitContext(hsConstDescriptor desc, hsBool unused);
	virtual			~hsGSBitContext();
};

#endif
