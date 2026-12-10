// hsGRasterBlitter: Shader_Blitter, the base of the mask blitters, and
// ChooseMaskBlitter, which picks one for the bitmap and the attribute.

#include "hsExceptions.h"
#include "hsGShaderBlitter.h"
#include "hsGAttribute.h"
#include "hsGBlitter_Internal.h"

const UInt32 gFF00FF = 0xFF00FF;

Shader_Blitter::Shader_Blitter(const hsGBitmap* device, hsGShader* shader, hsGXferMode* xferMode,
								const hsGColor* color, hsGMask::Type maskType)
	: hsGRasterBlitter(device), fMaskType(maskType)
{
	hsBool	opaque;

	fShader = shader;

	if (shader == nil) {
		unsigned	scale = Alpha255To256(color->fA >> 8);

		fColor.SetARGB(color->fA >> 8, Alpha256_Multiply(color->fR >> 8, scale),
						Alpha256_Multiply(color->fG >> 8, scale), Alpha256_Multiply(color->fB >> 8, scale));
		for (int i = 0; i < 32; i++)
			fColors[i] = fColor;
		opaque = fColor.a == 0xFF;
	} else {
		shader->Ref();
		opaque = shader->IsOpaque();
	}
	if (maskType == hsGMask::kA3D_MaskType)
		opaque = false;

	fXferMode = xferMode;
	if (xferMode == nil) {
		if (opaque)
			fXferMode = new hsGOpaqueMode;
		else
			fXferMode = new hsGAlphaMode;
	} else {
		xferMode->SetFlags(opaque ? hsGXferMode::kSrcIsOpaque : 0);
		fXferMode->Ref();
	}
}

Shader_Blitter::~Shader_Blitter()
{
	if (fShader)
		fShader->UnRef();
	fXferMode->UnRef();
}

hsGRasterBlitter* hsGRasterBlitter::ChooseMaskBlitter(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType)
{
	hsGShader*			shader = attr->GetShader();
	const hsGColor*		color = attr->GetColor();
	hsGXferMode*		xferMode = attr->GetXferMode();
	hsGRasterBlitter*	blitter = nil;

	if (xferMode == nil || (blitter = xferMode->ChooseBlitter(device, shader, color, maskType)) == nil) {
		if (device->GetConfig() == hsGBitmap::kAlpha8Config)
			blitter = hsGRasterBlitter_ChooseMaskBlitterA(device, shader, xferMode, color, maskType);
		else if (device->GetPixelSize() == 16)
			blitter = hsGRasterBlitter_ChooseMaskBlitter16(device, shader, xferMode, color, maskType);
		else if (device->GetPixelSize() == 8)
			blitter = hsGRasterBlitter_ChooseMaskBlitter8(device, shader, xferMode, color, attr->GetColorIndex(), maskType);
		hsThrowIfNilParam(blitter);
	}
	return blitter;
}
