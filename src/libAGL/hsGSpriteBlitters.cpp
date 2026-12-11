// hsGSpriteBlitters: hsGSpriteBlitter, which draws a bitmap (a sprite) at a
// device position, the sprite blitters for 16-bit devices from 32-bit (and
// 16-bit) sprites, the one that draws a 32-bit sprite through a transfer
// mode, and the functions that choose a sprite blitter and blit a sprite
// through a clip.

#include "hsGSpriteBlitters.h"
#include "hsGBlitter_Internal.h"
#include "hsGXferMode.h"
#include "hsExceptions.h"
#include "hsTemplates.h"
#include "HSScan_Region.h"

hsGSpriteBlitter* hsGChooseIndex8SpriteBlitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y,
												const hsGColor* color, hsGXferMode* xferMode);

hsGSpriteBlitter::hsGSpriteBlitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y, unsigned blend256)
	: hsGRasterBlitter(device), fSource(*source), fOffsetX(x), fOffsetY(y), fBlend256(blend256)
{
}

hsBool hsGSpriteBlitter::SetBitmap(const hsGBitmap* source, int x, int y)
{
	if (fSource.GetPixelSize() == source->GetPixelSize()) {
		fSource = *source;
		fOffsetX = x;
		fOffsetY = y;
		return true;
	}
	return false;
}

/////////////////////////////////////////////////////////////////////////////

static void SPAN_SpriteBlit_Blend_Alpha_D16(UInt16 dst[], const hsColor32 src[], int count, unsigned blend256)
{
	for (int i = 0; i < count; i++) {
		UInt32		c = *(const UInt32*)&src[i];
		unsigned	a = Get_Alpha_32(c);

		if (a) {
			unsigned	scale = 256 - a;
			UInt16		d = dst[i];
			unsigned	r = Promote_ColorComponent_5To8(Get_Red_16(d));
			unsigned	g = Promote_ColorComponent_5To8(Get_Green_16(d));
			unsigned	b = Promote_ColorComponent_5To8(Get_Blue_16(d));

			r = Alpha256_Blend(Get_Red_32(c) + Alpha256_Multiply(r, scale), r, blend256);
			g = Alpha256_Blend(Get_Green_32(c) + Alpha256_Multiply(g, scale), g, blend256);
			b = Alpha256_Blend(Get_Blue_32(c) + Alpha256_Multiply(b, scale), b, blend256);
			dst[i] = SET_RGB_16(r >> 3, g >> 3, b >> 3);
		}
	}
}

void SpriteBlit_Blend_Alpha_D16::Blit(int y, int x, int count)
{
	SPAN_SpriteBlit_Blend_Alpha_D16(fDevice.GetAddr16(x, y), fSource.GetCddr32(x - fOffsetX, y - fOffsetY),
									count, fBlend256);
}

void SpriteBlit_Blend_Alpha_D16::BlitTile(int y, int x, int width, int height)
{
	UInt16*				dst = fDevice.GetAddr16(x, y);
	const hsColor32*	src = fSource.GetCddr32(x - fOffsetX, y - fOffsetY);
	unsigned			blend256 = fBlend256;

	do {
		SPAN_SpriteBlit_Blend_Alpha_D16(dst, src, width, blend256);
		src = (const hsColor32*)((const char*)src + fSource.fRowBytes);
		dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
	} while (--height);
}

void SpriteBlit_Blend_D16::Blit(int y, int x, int count)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	const UInt32*	src = fSource.GetAddr32(x - fOffsetX, y - fOffsetY);
	unsigned		blend256 = fBlend256;

	for (int i = 0; i < count; i++) {
		UInt16	d = dst[i];
		UInt32	s = src[i];

		dst[i] = SET_RGB_16(Alpha256_Blend(Get_Red_32_5(s), Get_Red_16(d), blend256),
							Alpha256_Blend(Get_Green_32_5(s), Get_Green_16(d), blend256),
							Alpha256_Blend(Get_Blue_32_5(s), Get_Blue_16(d), blend256));
	}
}

void SpriteBlit_Blend_D16::BlitTile(int y, int x, int width, int height)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	const UInt32*	src = fSource.GetAddr32(x - fOffsetX, y - fOffsetY);
	unsigned		blend256 = fBlend256;

	do {
		for (int i = 0; i < width; i++) {
			UInt16	d = dst[i];
			UInt32	s = src[i];

			dst[i] = SET_RGB_16(Alpha256_Blend(Get_Red_32_5(s), Get_Red_16(d), blend256),
								Alpha256_Blend(Get_Green_32_5(s), Get_Green_16(d), blend256),
								Alpha256_Blend(Get_Blue_32_5(s), Get_Blue_16(d), blend256));
		}
		src = (const UInt32*)((const char*)src + fSource.fRowBytes);
		dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
	} while (--height);
}

static void SPAN_SpriteBlit_Alpha_D16(UInt16 dst[], const hsColor32 src[], int count)
{
	for (int i = 0; i < count; i++) {
		UInt32		c = *(const UInt32*)&src[i];
		unsigned	a = Get_Alpha_32(c);

		if (a) {
			if (a == 0xFF)
				dst[i] = Pixel32_To_Pixel16(c);
			else {
				unsigned	scale = 256 - a;
				UInt16		d = dst[i];
				int			r = Promote_ColorComponent_5To8(Get_Red_16(d));
				int			g = Promote_ColorComponent_5To8(Get_Green_16(d));
				int			b = Promote_ColorComponent_5To8(Get_Blue_16(d));

				r = Get_Red_32(c) + Alpha256_Multiply(r, scale);
				g = Get_Green_32(c) + Alpha256_Multiply(g, scale);
				b = Get_Blue_32(c) + Alpha256_Multiply(b, scale);
				dst[i] = SET_RGB_16(r >> 3, g >> 3, b >> 3);
			}
		}
	}
}

void SpriteBlit_Alpha_D16::Blit(int y, int x, int count)
{
	SPAN_SpriteBlit_Alpha_D16(fDevice.GetAddr16(x, y), fSource.GetCddr32(x - fOffsetX, y - fOffsetY), count);
}

void SpriteBlit_Alpha_D16::BlitTile(int y, int x, int width, int height)
{
	UInt16*				dst = fDevice.GetAddr16(x, y);
	const hsColor32*	src = fSource.GetCddr32(x - fOffsetX, y - fOffsetY);

	do {
		SPAN_SpriteBlit_Alpha_D16(dst, src, width);
		src = (const hsColor32*)((const char*)src + fSource.fRowBytes);
		dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
	} while (--height);
}

void SpriteBlit_D16::Blit(int y, int x, int count)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	const UInt32*	src = fSource.GetAddr32(x - fOffsetX, y - fOffsetY);

	for (int i = 0; i < count; i++)
		dst[i] = Pixel32_To_Pixel16(src[i]);
}

void SpriteBlit_D16::BlitTile(int y, int x, int width, int height)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	const UInt32*	src = fSource.GetAddr32(x - fOffsetX, y - fOffsetY);
	UInt32			srcRowBytes = fSource.fRowBytes;
	UInt32			dstRowBytes = fDevice.fRowBytes;

	do {
		for (int i = 0; i < width; i++)
			dst[i] = Pixel32_To_Pixel16(src[i]);
		src = (const UInt32*)((const char*)src + srcRowBytes);
		dst = (UInt16*)((char*)dst + dstRowBytes);
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

class SpriteBlit_Opaque_S16_D16 : public hsGSpriteBlitter {
public:
				SpriteBlit_Opaque_S16_D16(const hsGBitmap* device, const hsGBitmap* source, int x, int y)
					: hsGSpriteBlitter(device, source, x, y, 256) {}

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitTile(int y, int x, int width, int height);
};

void SpriteBlit_Opaque_S16_D16::Blit(int y, int x, int count)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	const UInt16*	src = fSource.GetAddr16(x - fOffsetX, y - fOffsetY);

	for (int i = 0; i < count; i++)
		dst[i] = src[i];
}

void SpriteBlit_Opaque_S16_D16::BlitTile(int y, int x, int width, int height)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	const UInt16*	src = fSource.GetAddr16(x - fOffsetX, y - fOffsetY);

	do {
		for (int i = 0; i < width; i++)
			dst[i] = src[i];
		src = (const UInt16*)((const char*)src + fSource.fRowBytes);
		dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

//	The colors a 32-bit sprite gives its transfer mode

static const hsColor32* Solid_Color32Shader(int count, const hsColor32 src[], hsColor32 dst[], unsigned blend256)
{
	for (int i = 0; i < count; i++)
		((UInt32*)dst)[i] = ((const UInt32*)src)[i] | ALPHA_MASK_32;
	return dst;
}

static const hsColor32* Alpha_Color32Shader(int count, const hsColor32 src[], hsColor32 dst[], unsigned blend256)
{
	return src;
}

static const hsColor32* SolidBlend_Color32Shader(int count, const hsColor32 src[], hsColor32 dst[], unsigned blend256)
{
	UInt8	alpha = (255 * blend256) >> 8;

	for (int i = 0; i < count; i++) {
		hsColor32	s = src[i];
		hsColor32	d = dst[i];

		d.a = alpha;
		d.r = (s.r * blend256) >> 8;
		d.g = (s.g * blend256) >> 8;
		d.b = (s.b * blend256) >> 8;
		dst[i] = d;
	}
	return dst;
}

static const hsColor32* AlphaBlend_Color32Shader(int count, const hsColor32 src[], hsColor32 dst[], unsigned blend256)
{
	for (int i = 0; i < count; i++) {
		hsColor32	s = src[i];
		hsColor32	d = dst[i];

		d.a = (s.a * blend256) >> 8;
		d.r = (s.r * blend256) >> 8;
		d.g = (s.g * blend256) >> 8;
		d.b = (s.b * blend256) >> 8;
		dst[i] = d;
	}
	return dst;
}

Sprite_S32_XferMode_Blitter::Sprite_S32_XferMode_Blitter(const hsGBitmap* device, const hsGBitmap* source,
								int x, int y, unsigned blend256, hsGXferMode* xferMode)
	: hsGSpriteBlitter(device, source, x, y, blend256)
{
	fXferMode = xferMode;
	xferMode->Ref();
	fXferMode->SetFlags(0);

	if (source->GetConfig() == hsGBitmap::kARGB32Config) {
		if (blend256 == 256)
			fShadeProc = Alpha_Color32Shader;
		else
			fShadeProc = AlphaBlend_Color32Shader;
	} else {
		if (blend256 == 256)
			fShadeProc = Solid_Color32Shader;
		else
			fShadeProc = SolidBlend_Color32Shader;
	}
}

Sprite_S32_XferMode_Blitter::~Sprite_S32_XferMode_Blitter()
{
	fXferMode->UnRef();
}

void Sprite_S32_XferMode_Blitter::Blit(int y, int x, int count)
{
	const hsColor32*		src = fSource.GetCddr32(x - fOffsetX, y - fOffsetY);
	hsTempArray<hsColor32>	storage(count);
	const hsColor32*		colors = fShadeProc(count, src, storage, fBlend256);

	if (fDevice.GetPixelSize() == 32)
		fXferMode->ResolveColors8888(count, colors, fDevice.GetCddr32(x, y), nil);
	else
		fXferMode->ResolveColors555(count, colors, fDevice.GetAddr16(x, y), nil);
}

void Sprite_S32_XferMode_Blitter::BlitTile(int y, int x, int width, int height)
{
	const hsColor32*	src = fSource.GetCddr32(x - fOffsetX, y - fOffsetY);
	int					pixelSize = fDevice.GetPixelSize();
	void*				dst;

	if (pixelSize == 32)
		dst = fDevice.GetCddr32(x, y);
	else
		dst = fDevice.GetAddr16(x, y);

	hsTempArray<hsColor32>	storage(width);

	do {
		const hsColor32*	colors = fShadeProc(width, src, storage, fBlend256);

		if (pixelSize == 32)
			fXferMode->ResolveColors8888(width, colors, (hsColor32*)dst, nil);
		else
			fXferMode->ResolveColors555(width, colors, (UInt16*)dst, nil);
		dst = (char*)dst + fDevice.fRowBytes;
		src = (const hsColor32*)((const char*)src + fSource.fRowBytes);
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

hsGSpriteBlitter* hsGSpriteBlitter::ChooseBlitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y,
												  const hsGColor* color, hsGXferMode* xferMode)
{
	if (device->GetPixelSize() == 8)
		return hsGChooseIndex8SpriteBlitter(device, source, x, y, color, xferMode);

	unsigned	blend256 = Alpha255To256(hsGColor::ColorValueToByte(color->fA));
	hsBool		hasAlpha = source->GetConfig() == hsGBitmap::kARGB32Config;

	if (source->GetConfig() == hsGBitmap::kIndex8Config && device->GetPixelSize() == 16) {
		if (xferMode)
			return new SpriteBlit_Xfer_S8_D16(device, source, x, y, blend256, xferMode);
		if (blend256 == 256)
			return new SpriteBlit_S8_D16(device, source, x, y);
		return new SpriteBlit_Blend_S8_D16(device, source, x, y, blend256);
	}
	if (source->GetPixelSize() == 16 && device->GetPixelSize() == 16 && xferMode == nil && blend256 == 256)
		return new SpriteBlit_Opaque_S16_D16(device, source, x, y);

	hsThrowIfFalse(source->GetPixelSize() == 32);

	if (xferMode)
		return new Sprite_S32_XferMode_Blitter(device, source, x, y, blend256, xferMode);

	if (blend256 == 256) {
		if (device->GetPixelSize() == 16) {
			if (hasAlpha)
				return new SpriteBlit_Alpha_D16(device, source, x, y);
			return new SpriteBlit_D16(device, source, x, y);
		}
	} else if (device->GetPixelSize() == 16) {
		if (hasAlpha)
			return new SpriteBlit_Blend_Alpha_D16(device, source, x, y, blend256);
		return new SpriteBlit_Blend_D16(device, source, x, y, blend256);
	}
	return nil;
}

void hsGSpriteBlitter::BlitSprite(const hsGBitmap* device, const hsGBitmap* source, int x, int y,
								  const hsGColor* color, hsGXferMode* xferMode,
								  const hsScanRegion* clip, hsGSpriteBlitter* blitter)
{
	hsGColor	opaque;

	if (color == nil) {
		opaque.SetARGB(0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF);
		color = &opaque;
	}

	hsGBitmap	subBitmap(hsGBitmap::kNoConfig);
	hsIntRect	bounds;
	hsBool		isRect = true;

	bounds.Set(0, 0, device->fWidth, device->fHeight);
	if (!bounds.Intersect(x, y, x + source->fWidth, y + source->fHeight))
		return;

	if (clip) {
		hsIntRect	clipBounds;

		isRect = clip->GetRect(&clipBounds);
		if (!bounds.Intersect(&clipBounds))
			return;
	}

	if (bounds.fLeft != x || bounds.fTop != y) {
		subBitmap = *source;
		switch (subBitmap.GetPixelSize()) {
		case 32:
			subBitmap.fImage = (char*)source->fImage + (bounds.fTop - y) * source->fRowBytes + ((bounds.fLeft - x) << 2);
			break;
		case 24:
			subBitmap.fImage = (char*)source->fImage + (bounds.fTop - y) * source->fRowBytes + ((bounds.fLeft - x) << 1) + (bounds.fLeft - x);
			break;
		case 16:
			subBitmap.fImage = (char*)source->fImage + (bounds.fTop - y) * source->fRowBytes + ((bounds.fLeft - x) << 1);
			break;
		case 8:
			subBitmap.fImage = (char*)source->fImage + (bounds.fTop - y) * source->fRowBytes + (bounds.fLeft - x);
			break;
		default:
			hsThrowString("unsupported pixel size");
		}
		source = &subBitmap;
	}

	hsTempRef<hsGSpriteBlitter>	newBlitter;

	if (blitter)
		blitter->SetBitmap(source, bounds.fLeft, bounds.fTop);
	else {
		blitter = ChooseBlitter(device, source, bounds.fLeft, bounds.fTop, color, xferMode);
		newBlitter = blitter;
	}

	if (isRect)
		blitter->BlitTile(bounds.fTop, bounds.fLeft, bounds.fRight - bounds.fLeft, bounds.fBottom - bounds.fTop);
	else
		clip->rgn().rectBlit(bounds, *blitter);
}
