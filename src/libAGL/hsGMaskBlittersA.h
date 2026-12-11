// hsGMaskBlittersA: the blitters that draw onto alpha-only bitmaps
// (kAlpha8Config). The SDK doesn't ship this header; it is written from the
// object (gcc emits the classes' vtables global, as for a class declared
// outside the main file).

#ifndef hsGMaskBlittersA_DEFINED
#define hsGMaskBlittersA_DEFINED

#include "hsGBlitter.h"
#include "hsGShader.h"
#include "hsGXferMode.h"

//	Opaque coverage: the alpha becomes 0xFF
class DA_SrcOver_Opaque_Blitter : public hsGRasterBlitter {
public:
					DA_SrcOver_Opaque_Blitter(const hsGBitmap* device, const hsGColor* color);

	virtual void		Blit(int y, int x, int count);
	virtual void		BlitTile(int y, int x, int width, int height);
	virtual hsGBitmap*	JustAnOpaqueColor(UInt32* colorPtr);
	virtual void		BlitMask(const hsGMask* mask, const hsScanRegion* clip);
	virtual hsBool		SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType);
};

//	A translucent color's alpha over the device's
class DA_SrcOver_Blitter : public hsGRasterBlitter {
	UInt8			fAlpha;

	void			DoBWMask(const hsGMask* mask, const hsScanRegion* clip);
public:
					DA_SrcOver_Blitter(const hsGBitmap* device, const hsGColor* color);

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitTile(int y, int x, int width, int height);
	virtual void	BlitMask(const hsGMask* mask, const hsScanRegion* clip);
	virtual hsBool	SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType);
};

//	A shader's alphas (or a color's) through a transfer mode
class DA_Shader_Blitter : public hsGRasterBlitter {
	UInt8			fAlphas[32];
	hsGShader*		fShader;
	hsGXferMode*	fXferMode;
	hsGMask::Type	fMaskType;
public:
					DA_Shader_Blitter(const hsGBitmap* device, hsGShader* shader, hsGXferMode* xferMode,
										const hsGColor* color, hsGMask::Type maskType);
	virtual			~DA_Shader_Blitter();

	virtual void	Blit(int y, int x, int count);
};

#endif
