// hsGBitmapCoreShader: the private worker shaders behind hsGBitmapShader
// (defined in hsGBitmapShaderWorkers.cpp, with the workers). The SDK
// doesn't ship this header; it is written from the objects.

#ifndef hsGBitmapCoreShader_DEFINED
#define hsGBitmapCoreShader_DEFINED

#include "hsGShader.h"

class hsGBitmapCoreShader : public hsGInternalShader {
protected:
	hsMatrix		fInverse;		// device to bitmap
	hsMatrixType	fInverseType;	// kUnknownMatrixType if the matrix can't be inverted
	hsGBitmap		fBitmap;
	UInt8			fAlpha;			// the attribute's
	UInt8			fFilter;		// hsGAttribute::kFilterBitmap
	UInt8			fHasAlpha;		// the bitmap is kARGB32Config
	UInt8			fOpaque;
public:
	virtual hsBool	IsOpaque();
	virtual void	SetContext(const hsGBitmap* device, const hsGAttribute* attr, const hsMatrix* matrix);
	virtual void	SetBitmap(const hsGBitmap* bitmap);

	static hsGBitmapCoreShader*	ChooseShader(const hsGBitmap* bitmap, const hsGAttribute* attr,
											 const hsMatrix* matrix, hsGShader::TileMode tileMode);
};

#endif
