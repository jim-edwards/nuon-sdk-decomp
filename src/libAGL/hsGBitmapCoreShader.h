// hsGBitmapCoreShader: the private worker shaders behind hsGBitmapShader
// (defined in hsGBitmapShaderWorkers.cpp). The SDK doesn't ship this
// header; it is written from the objects.

#ifndef hsGBitmapCoreShader_DEFINED
#define hsGBitmapCoreShader_DEFINED

#include "hsGShader.h"

class hsGBitmapCoreShader : public hsGInternalShader {
public:
	virtual hsBool	IsOpaque();
	virtual void	SetContext(const hsGBitmap* device, const hsGAttribute* attr, const hsMatrix* matrix);
	virtual void	SetBitmap(const hsGBitmap* bitmap);

	static hsGBitmapCoreShader*	ChooseShader(const hsGBitmap* bitmap, const hsGAttribute* attr,
											 const hsMatrix* matrix, hsGShader::TileMode tileMode);
};

#endif
