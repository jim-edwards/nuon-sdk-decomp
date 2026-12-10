// hsGShaderBlitter: the base of the mask blitters (hsGMaskBlittersA,
// hsGMaskBlitters16, hsGNuonBlitters8), which draw a color or a shader
// through a transfer mode, and the functions that choose one for a
// bitmap's configuration. The SDK doesn't ship this header; it is written
// from the objects.

#ifndef hsGShaderBlitter_DEFINED
#define hsGShaderBlitter_DEFINED

#include "hsGBlitter.h"
#include "hsGShader.h"
#include "hsGXferMode.h"

class Shader_Blitter : public hsGRasterBlitter {
protected:
	hsColor32		fColor;			// premultiplied, when there's no shader
	hsColor32		fColors[32];	// fColor, for spans of up to 32 pixels
	hsGShader*		fShader;
	hsGXferMode*	fXferMode;
	hsGMask::Type	fMaskType;
public:
					Shader_Blitter(const hsGBitmap* device, hsGShader* shader, hsGXferMode* xferMode,
									const hsGColor* color, hsGMask::Type maskType);
	virtual			~Shader_Blitter();
};

hsGRasterBlitter* hsGRasterBlitter_ChooseMaskBlitterA(const hsGBitmap* device, hsGShader* shader,
						hsGXferMode* xferMode, const hsGColor* color, hsGMask::Type maskType);
hsGRasterBlitter* hsGRasterBlitter_ChooseMaskBlitter16(const hsGBitmap* device, hsGShader* shader,
						hsGXferMode* xferMode, const hsGColor* color, hsGMask::Type maskType);
hsGRasterBlitter* hsGRasterBlitter_ChooseMaskBlitter8(const hsGBitmap* device, hsGShader* shader,
						hsGXferMode* xferMode, const hsGColor* color, int colorIndex, hsGMask::Type maskType);

#endif
