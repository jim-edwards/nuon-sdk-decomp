// hsGTransparentShader: shades with the device's own pixels, made
// translucent by the attribute's alpha.

#include "hsGTransparentShader.h"
#include "hsGAttribute.h"
#include "hsGBitmap.h"
#include "hsGColorTable.h"
#include "hsGBlitter_Internal.h"

static void* Create_hsGTransparentShader(hsInputStream* stream, hsScalar textSize)
{
	return new hsGTransparentShader(nil, stream, textSize);
}

const char* hsGTransparentShader::ClassName()
{
	return "hsGTransparentShader";
}

hsGTransparentShader::hsGTransparentShader() : hsGShader(0)
{
	fDevice = nil;
}

hsGTransparentShader::hsGTransparentShader(hsRegistry* reg, hsInputStream* stream, hsScalar textSize)
	: hsGShader(reg, stream, textSize)
{
}

void hsGTransparentShader::SetContext(const hsGBitmap* device, const hsGAttribute* attr, const hsMatrix33* matrix)
{
	fDevice = device;
	fAlpha = attr->GetColor()->fA >> 8;
}

hsBool hsGTransparentShader::IsOpaque()
{
	return fAlpha == 255 && fDevice->GetConfig() == hsGBitmap::kRGB32Config;
}

void hsGTransparentShader::ShadeSpan(int y, int x, int count, hsColor32 src[])
{
	if (fAlpha == 0)
	{	for (int i = 0; i < count; i++)
			*(UInt32*)&src[i] = 0;
		return;
	}

	const hsGBitmap*	device = fDevice;

	switch (device->GetConfig()) {
	case hsGBitmap::kRGB32Config:
	case hsGBitmap::kARGB32Config:
		{	const UInt32*	pixels = device->GetAddr32(x, y);

			for (int i = 0; i < count; i++)
				*(UInt32*)&src[i] = pixels[i] | 0xFF000000;
		}
		break;
	case hsGBitmap::k555Config:
		{	const UInt16*	pixels = device->GetAddr16(x, y);

			for (int i = 0; i < count; i++)
				*(UInt32*)&src[i] = Pixel16_To_Pixel32(pixels[i]);
		}
		break;
	case hsGBitmap::kIndex8Config:
		{	const hsGColorTable*	ctable = device->GetColorTable();
			const UInt8*			pixels = device->GetAddr8(x, y);

			for (int i = 0; i < count; i++)
				src[i] = ctable->IndexToColor(pixels[i]);
		}
		break;
	default:
		break;
	}

	if (fAlpha != 255)
	{	int	scale = fAlpha + 1;

		for (int i = 0; i < count; i++)
		{	src[i].a = (src[i].a * scale) >> 8;
			src[i].r = (src[i].r * scale) >> 8;
			src[i].g = (src[i].g * scale) >> 8;
			src[i].b = (src[i].b * scale) >> 8;
		}
	}
}

const char* hsGTransparentShader::GetName()
{
	return hsGTransparentShader::ClassName();
}

hsGStdSizeable::CreateProc hsGTransparentShader::GetCreateProc()
{
	return Create_hsGTransparentShader;
}
