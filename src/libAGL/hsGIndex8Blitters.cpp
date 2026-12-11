// hsGIndex8Blitters: the blitters that draw bitmaps onto 8-bit indexed
// bitmaps. S8_D8_Opaque_Blitter copies an indexed bitmap through a
// matrix when both share a color table; the Sprite_S32_D8 blitters map a
// 32-bit sprite's colors to the device's indices through its color table's
// cache; and the two Choose functions pick one.

#include "hsExceptions.h"
#include "hsTemplates.h"
#include "hsGSpriteBlitters.h"
#include "hsGBlitter_Internal.h"
#include "hsGShaderBlitter.h"
#include "hsGBitmapCoreShader.h"
#include "hsGAttribute.h"
#include "hsGColorTable.h"
#include "hsGXferMode.h"

class S8_D8_Opaque_Blitter : public hsGRasterBlitter {
	hsGBitmap		fSource;
	hsFixedMatrix	fMatrix;	// device to source
public:
					S8_D8_Opaque_Blitter(const hsGBitmap* device, const hsGBitmap* source, const hsFixedMatrix* matrix);

	virtual void	Blit(int y, int x, int count) { this->BlitTile(y, x, count, 1); }
	virtual void	BlitTile(int y, int x, int width, int height);
};

S8_D8_Opaque_Blitter::S8_D8_Opaque_Blitter(const hsGBitmap* device, const hsGBitmap* source, const hsFixedMatrix* matrix)
	: hsGRasterBlitter(device), fSource(*source)
{
	fMatrix = *matrix;
}

// The pixel comes back through a UInt8 (an inline function's result), which
// the compiler zero-extends and masks again for the comparison.
static inline UInt8 GetIndex(const UInt8* image, UInt32 rowBytes, int x, int y)
{
	return image[y * rowBytes + x];
}

void S8_D8_Opaque_Blitter::BlitTile(int y, int x, int width, int height)
{
	UInt32			srcRowBytes = fSource.fRowBytes;
	const UInt8*	srcImage = (const UInt8*)fSource.fImage;
	UInt8*			dst = fDevice.GetAddr8(x, y);
	unsigned		maxX = fSource.fWidth - 1;
	unsigned		maxY = fSource.fHeight - 1;
	hsFixedPoint	pt = { 0, 0 };

	pt.Set(hsIntToFixed(x), hsIntToFixed(y));
	fMatrix.MapPoints(1, &pt);

	hsFixed	dx = fMatrix.fMap[0][0];
	hsFixed	dy = fMatrix.fMap[1][0];
	hsFixed	rowDX = fMatrix.fMap[0][1];
	hsFixed	rowDY = fMatrix.fMap[1][1];
	hsFixed	fx = pt.fX + 0x8000;
	hsFixed	fy = pt.fY + 0x8000;
	int		transp = -1;

	if (fSource.GetFlags() & hsGBitmap::kTranspIndexFlag)
		transp = fSource.GetTranspIndex();

	do {
		hsFixed	sx = fx;
		hsFixed	sy = fy;

		for (int i = 0; i < width; i++) {
			int	ix = sx >> 16;
			int	iy = sy >> 16;

			if ((unsigned)ix > maxX) {
				if (ix < 0)
					ix = 0;
				else
					ix = maxX;
			}
			if ((unsigned)iy > maxY) {
				if (iy < 0)
					iy = 0;
				else
					iy = maxY;
			}

			UInt8	index = GetIndex(srcImage, srcRowBytes, ix, iy);

			if (index != transp)
				dst[i] = index;
			sx += dx;
			sy += dy;
		}
		fx += rowDX;
		fy += rowDY;
		dst += fDevice.fRowBytes;
	} while (--height);
}

hsGRasterBlitter* hsGChooseIndex8Blitter(const hsGBitmap* device, const hsGAttribute* attr,
										const hsFixedMatrix* matrix, const hsGBitmap* source)
{
	if (source->GetConfig() == hsGBitmap::kIndex8Config && attr->GetColor()->fA >> 8 == 0xFF &&
		*device->GetColorTable() == *source->GetColorTable())
	{
		hsFixedMatrix	inverse;

		if (matrix->Invert(&inverse) == false)
			return new hsGNullBlitter(device);
		if ((inverse.GetType() & kPerspectiveMatrixType) == 0)
			return new S8_D8_Opaque_Blitter(device, source, &inverse);
	}

	hsTempRef<hsGBitmapCoreShader>	shader = hsGBitmapCoreShader::ChooseShader(source, attr, matrix, hsGShader::kClampTile);

	shader->SetContext(device, attr, matrix);
	return hsGRasterBlitter_ChooseMaskBlitter8(device, shader, attr->GetXferMode(), attr->GetColor(),
												attr->GetColorIndex(), hsGMask::kBW_MaskType);
}

/////////////////////////////////////////////////////////////////////////////

class Sprite_S32_D8_Opaque_Blitter : public hsGSpriteBlitter {
public:
				Sprite_S32_D8_Opaque_Blitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y)
					: hsGSpriteBlitter(device, source, x, y, 256) {}

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitTile(int y, int x, int width, int height);
};

void Sprite_S32_D8_Opaque_Blitter::Blit(int y, int x, int count)
{
	UInt8*				dst = fDevice.GetAddr8(x, y);
	const UInt32*		src = (const UInt32*)fSource.GetAddr32(x - fOffsetX, y - fOffsetY);
	hsGColorTableCache*	cache = fDevice.GetColorTable()->GetCache();
	UInt32				prev = 0xFF000000;	// not a masked color
	unsigned			index = 0;

	for (int i = 0; i < count; i++) {
		UInt32	c = src[i] << 8;	// drop the alpha

		c >>= 8;
		if (prev != c) {
			prev = c;
			index = cache->ColorToIndex(Get_Red_32(c), Get_Green_32(c), Get_Blue_32(c));
		}
		dst[i] = index;
	}
}

void Sprite_S32_D8_Opaque_Blitter::BlitTile(int y, int x, int width, int height)
{
	UInt32				dstRowBytes = fDevice.fRowBytes;
	UInt32				srcRowBytes = fSource.fRowBytes;
	UInt8*				dst = fDevice.GetAddr8(x, y);
	const UInt32*		src = (const UInt32*)fSource.GetAddr32(x - fOffsetX, y - fOffsetY);
	hsGColorTableCache*	cache = fDevice.GetColorTable()->GetCache();

	do {
		UInt32		prev = 0xFF000000;
		unsigned	index = 0;

		for (int i = 0; i < width; i++) {
			UInt32	c = src[i] & 0x00FFFFFF;

			if (prev != c) {
				prev = c;
				index = cache->ColorToIndex(Get_Red_32(c), Get_Green_32(c), Get_Blue_32(c));
			}
			dst[i] = index;
		}
		src = (const UInt32*)((const char*)src + srcRowBytes);
		dst += dstRowBytes;
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

class Sprite_S32_D8_Blend_Blitter : public hsGSpriteBlitter {
public:
				Sprite_S32_D8_Blend_Blitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y, unsigned blend256)
					: hsGSpriteBlitter(device, source, x, y, blend256) {}

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitTile(int y, int x, int width, int height);
};

void Sprite_S32_D8_Blend_Blitter::Blit(int y, int x, int count)
{
	UInt8*				dst = fDevice.GetAddr8(x, y);
	const UInt32*		src = (const UInt32*)fSource.GetAddr32(x - fOffsetX, y - fOffsetY);
	hsGColorTable*		ctable = fDevice.GetColorTable();
	hsGColorTableCache*	cache = ctable->GetCache();
	unsigned			blend = fBlend256;
	UInt32				prevSrc = (UInt32)-1;
	unsigned			prevDst = 0;
	unsigned			index = 0;

	for (int i = 0; i < count; i++) {
		UInt32	s = src[i] & 0x00FFFFFF;

		if (prevSrc != s || prevDst != dst[i]) {
			prevDst = dst[i];
			prevSrc = s;

			const hsColor32&	d = ctable->IndexToColor(prevDst);

			index = cache->ColorToIndex((UInt8)Alpha256_Blend(Get_Red_32(s), d.r, blend),
										(UInt8)Alpha256_Blend(Get_Green_32(s), d.g, blend),
										(UInt8)Alpha256_Blend(Get_Blue_32(s), d.b, blend));
		}
		dst[i] = index;
	}
}

void Sprite_S32_D8_Blend_Blitter::BlitTile(int y, int x, int width, int height)
{
	UInt32				dstRowBytes = fDevice.fRowBytes;
	UInt32				srcRowBytes = fSource.fRowBytes;
	UInt8*				dst = fDevice.GetAddr8(x, y);
	const UInt32*		src = (const UInt32*)fSource.GetAddr32(x - fOffsetX, y - fOffsetY);
	hsGColorTableCache*	cache = fDevice.GetColorTable()->GetCache();

	do {
		hsGColorTable*	ctable = fDevice.GetColorTable();
		unsigned		blend = fBlend256;
		UInt32			prevSrc = (UInt32)-1;
		unsigned		prevDst = 0;
		unsigned		index = 0;

		for (int i = 0; i < width; i++) {
			UInt32	s = src[i] & 0x00FFFFFF;

			if (prevSrc != s || prevDst != dst[i]) {
				prevDst = dst[i];
				prevSrc = s;

				const hsColor32&	d = ctable->IndexToColor(prevDst);

				index = cache->ColorToIndex((UInt8)Alpha256_Blend(Get_Red_32(s), d.r, blend),
											(UInt8)Alpha256_Blend(Get_Green_32(s), d.g, blend),
											(UInt8)Alpha256_Blend(Get_Blue_32(s), d.b, blend));
			}
			dst[i] = index;
		}
		src = (const UInt32*)((const char*)src + srcRowBytes);
		dst += dstRowBytes;
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

class Sprite_S32_D8_Blitter : public hsGSpriteBlitter {
	enum {
		kBufferSize = 64
	};
	hsGXferMode*	fXferMode;
	void*			fUnused;	// never touched here
	hsColor32		fBuffer[kBufferSize];
public:
				Sprite_S32_D8_Blitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y,
									unsigned blend256, hsGXferMode* xferMode);
	virtual		~Sprite_S32_D8_Blitter();

	virtual void	Blit(int y, int x, int count);
};

Sprite_S32_D8_Blitter::Sprite_S32_D8_Blitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y,
											unsigned blend256, hsGXferMode* xferMode)
	: hsGSpriteBlitter(device, source, x, y, blend256)
{
	if (xferMode == nil)
		fXferMode = new hsGAlphaMode;
	else {
		fXferMode = xferMode;
		xferMode->Ref();
	}
}

Sprite_S32_D8_Blitter::~Sprite_S32_D8_Blitter()
{
	fXferMode->UnRef();
}

void Sprite_S32_D8_Blitter::Blit(int y, int x, int count)
{
	UInt8*				dst = fDevice.GetAddr8(x, y);
	const hsColor32*	src = fSource.GetCddr32(x - fOffsetX, y - fOffsetY);
	hsGColorTable*		ctable = fDevice.GetColorTable();

	// These test the device's configuration (8-bit, so neither), where the
	// source's must have been meant: every span goes through the buffer, and
	// alphaMask, or'd into the shifted-down alpha, changes nothing.
	if (fBlend256 == 256 && fDevice.GetConfig() == hsGBitmap::kARGB32Config)
		fXferMode->ResolveColors8(count, src, dst, ctable, nil);
	else {
		unsigned	blend = fBlend256;
		UInt32		alphaMask = fDevice.GetConfig() == hsGBitmap::kRGB32Config ? ALPHA_MASK_32 : 0;

		while (count > 0) {
			int	n = count;

			if (n > kBufferSize)
				n = kBufferSize;
			for (int i = 0; i < n; i++) {
				UInt32	c = *(const UInt32*)&src[i];

				fBuffer[i].SetARGB(Alpha256_Multiply(Get_Alpha_32(c) | alphaMask, blend),
									Alpha256_Multiply(Get_Red_32(c), blend),
									Alpha256_Multiply(Get_Green_32(c), blend),
									Alpha256_Multiply(Get_Blue_32(c), blend));
			}
			fXferMode->ResolveColors8(n, fBuffer, dst, ctable, nil);	// src stays put
			dst += n;
			count -= n;
		}
	}
}

/////////////////////////////////////////////////////////////////////////////

hsGSpriteBlitter* hsGChooseIndex8SpriteBlitter(const hsGBitmap* device, const hsGBitmap* source, int x, int y,
												const hsGColor* color, hsGXferMode* xferMode)
{
	unsigned	blend256 = Alpha255To256(color->fA >> 8);

	switch (source->GetConfig()) {
	case hsGBitmap::kRGB32Config:
	case hsGBitmap::kARGB32Config:
		if (source->GetConfig() == hsGBitmap::kRGB32Config && xferMode == nil) {
			if (blend256 == 256)
				return new Sprite_S32_D8_Opaque_Blitter(device, source, x, y);
			return new Sprite_S32_D8_Blend_Blitter(device, source, x, y, blend256);
		}
		return new Sprite_S32_D8_Blitter(device, source, x, y, blend256, xferMode);
	case hsGBitmap::kIndex8Config:
		if (xferMode)
			return new SpriteBlit_Xfer_S8_D8(device, source, x, y, blend256, xferMode);
		if (blend256 == 256) {
			if (*device->GetColorTable() == *source->GetColorTable())
				return new SpriteBlit_S8_D8_EqCTable(device, source, x, y);
			return new SpriteBlit_S8_D8(device, source, x, y);
		}
		return new SpriteBlit_Blend_S8_D8(device, source, x, y, blend256);
	}
	hsThrowString("unsupported source pixelsize");
	return nil;
}
