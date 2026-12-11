// hsGSpriteBlittersClut8: the sprite blitters for indexed (8-bit) sources,
// onto 16- and 8-bit devices: through a transfer mode, blended, opaque, and
// (onto 8-bit devices that share the source's color table) copying the
// indices. A source with a transparent index leaves those pixels alone.

#include "hsGSpriteBlitters.h"
#include "hsGBlitter_Internal.h"
#include "hsGColorTable.h"
#include "hsGXferMode.h"

//	The source's transparent index, or -1
static inline int TranspIndex(const hsGBitmap& bitmap)
{
	if (bitmap.GetFlags() & hsGBitmap::kTranspIndexFlag)
		return bitmap.GetTranspIndex();
	return -1;
}

SpriteBlit_Xfer_S8_Base::SpriteBlit_Xfer_S8_Base(const hsGBitmap* device, const hsGBitmap* source, int x, int y,
												 unsigned blend256, hsGXferMode* mode)
	: hsGSpriteBlitter(device, source, x, y, blend256)
{
	fMode = mode;
	mode->Ref();
}

SpriteBlit_Xfer_S8_Base::~SpriteBlit_Xfer_S8_Base()
{
	fMode->UnRef();
}

/////////////////////////////////////////////////////////////////////////////

void SpriteBlit_Xfer_S8_D16::Blit(int y, int x, int count)
{
	const UInt8*		src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	hsGColorTable*		ctable = fSource.GetColorTable();
	int					transp = TranspIndex(fSource);
	hsColor32*			dst = fSrc32;

	for (int i = 0; i < count; i++) {
		if (src[i] != transp)
			*dst++ = ctable->IndexToColor(src[i]);
		else
			*(UInt32*)dst++ = 0;
	}
	fMode->ResolveColors8888(count, fSrc32, fDevice.GetCddr32(x, y), nil);
}

void SpriteBlit_Xfer_S8_D16::BlitTile(int y, int x, int width, int height)
{
	hsColor32*		dst = fDevice.GetCddr32(x, y);
	const UInt8*	src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	int				transp = TranspIndex(fSource);

	do {
		hsGColorTable*	ctable = fSource.GetColorTable();
		hsColor32*		buffer = fSrc32;

		for (int i = 0; i < width; i++) {
			if (src[i] != transp)
				buffer[i] = ctable->IndexToColor(src[i]);
			else
				*(UInt32*)&buffer[i] = 0;
		}
		fMode->ResolveColors8888(width, buffer, dst, nil);
		src += fSource.fRowBytes;
		dst = (hsColor32*)((char*)dst + fDevice.fRowBytes);
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

void SpriteBlit_Blend_S8_D16::Blit(int y, int x, int count)
{
	hsGColorTable*	ctable = fSource.GetColorTable();
	const UInt8*	src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	UInt16*			dst = fDevice.GetAddr16(x, y);
	int				transp = TranspIndex(fSource);

	unsigned	blend = fBlend256;
	unsigned	prevIndex = *src ^ 0xFF;	// not the first index
	unsigned	prevDst = 0;
	UInt16		result = 0;

	for (int i = 0; i < count; i++) {
		if (src[i] == transp)
			continue;
		if (prevIndex != src[i] || prevDst != dst[i]) {
			UInt32		c = *(const UInt32*)&ctable->IndexToColor(src[i]);
			unsigned	d = dst[i];
			unsigned	scale = Alpha256_Multiply(Get_Alpha_32(c) + 1, blend);

			prevDst = d;
			result = SET_RGB_16(Alpha256_Blend(Get_Red_32_5(c), Get_Red_16(d), scale),
								Alpha256_Blend(Get_Green_32_5(c), Get_Green_16(d), scale),
								Alpha256_Blend(Get_Blue_32_5(c), Get_Blue_16(d), scale));
			prevIndex = src[i];
		}
		dst[i] = result;
	}
}

void SpriteBlit_Blend_S8_D16::BlitTile(int y, int x, int width, int height)
{
	UInt16*			dstRow = fDevice.GetAddr16(x, y);
	const UInt8*	srcRow = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	int				transp = TranspIndex(fSource);

	do {
		UInt16*			dst = dstRow;
		const UInt8*	src = srcRow;
		hsGColorTable*	ctable = fSource.GetColorTable();
		unsigned		blend = fBlend256;
		unsigned		prevIndex = *src ^ 0xFF;
		unsigned		prevDst = 0;
		UInt16			result = 0;

		for (int i = 0; i < width; i++) {
			if (src[i] == transp)
				continue;
			if (prevIndex != src[i] || prevDst != dst[i]) {
				UInt32		c = *(const UInt32*)&ctable->IndexToColor(src[i]);
				unsigned	d = dst[i];
				unsigned	scale = Alpha256_Multiply(Get_Alpha_32(c) + 1, blend);

				prevDst = d;
				result = SET_RGB_16(Alpha256_Blend(Get_Red_32_5(c), Get_Red_16(d), scale),
									Alpha256_Blend(Get_Green_32_5(c), Get_Green_16(d), scale),
									Alpha256_Blend(Get_Blue_32_5(c), Get_Blue_16(d), scale));
				prevIndex = src[i];
			}
			dst[i] = result;
		}
		srcRow += fSource.fRowBytes;
		dstRow = (UInt16*)((char*)dstRow + fDevice.fRowBytes);
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

void SpriteBlit_S8_D16::Blit(int y, int x, int count)
{
	hsGColorTable*	ctable = fSource.GetColorTable();
	const UInt8*	src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	UInt16*			dst = fDevice.GetAddr16(x, y);
	int				transp = TranspIndex(fSource);

	unsigned	prevIndex = *src ^ 0xFF;
	UInt16		color = 0;

	for (int i = 0; i < count; i++) {
		if (src[i] == transp)
			continue;
		if (prevIndex != src[i]) {
			UInt32	c = *(const UInt32*)&ctable->IndexToColor(src[i]);

			prevIndex = src[i];
			color = SET_RGB_16(Get_Red_32_5(c), Get_Green_32_5(c), Get_Blue_32_5(c));
		}
		dst[i] = color;
	}
}

void SpriteBlit_S8_D16::BlitTile(int y, int x, int width, int height)
{
	UInt16*			dstRow = fDevice.GetAddr16(x, y);
	const UInt8*	srcRow = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	int				transp = TranspIndex(fSource);

	do {
		UInt16*			dst = dstRow;
		const UInt8*	src = srcRow;
		hsGColorTable*	ctable = fSource.GetColorTable();
		unsigned		prevIndex = *src ^ 0xFF;
		UInt16			color = 0;

		for (int i = 0; i < width; i++) {
			if (src[i] == transp)
				continue;
			if (prevIndex != src[i]) {
				UInt32	c = *(const UInt32*)&ctable->IndexToColor(src[i]);

				prevIndex = src[i];
				color = SET_RGB_16(Get_Red_32_5(c), Get_Green_32_5(c), Get_Blue_32_5(c));
			}
			dst[i] = color;
		}
		srcRow += fSource.fRowBytes;
		dstRow = (UInt16*)((char*)dstRow + fDevice.fRowBytes);
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

void SpriteBlit_Xfer_S8_D8::Blit(int y, int x, int count)
{
	const UInt8*		src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	hsGColorTable*		ctable = fSource.GetColorTable();
	int					transp = TranspIndex(fSource);
	hsColor32*			dst = fSrc32;

	for (int i = 0; i < count; i++) {
		if (src[i] != transp)
			*dst++ = ctable->IndexToColor(src[i]);
		else
			*(UInt32*)dst++ = 0;
	}
	fMode->ResolveColors8(count, fSrc32, fDevice.GetAddr8(x, y), fDevice.GetColorTable(), nil);
}

void SpriteBlit_Xfer_S8_D8::BlitTile(int y, int x, int width, int height)
{
	UInt8*			dst = fDevice.GetAddr8(x, y);
	const UInt8*	src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	int				transp = TranspIndex(fSource);

	do {
		hsGColorTable*	ctable = fSource.GetColorTable();
		hsColor32*		buffer = fSrc32;

		for (int i = 0; i < width; i++) {
			if (src[i] != transp)
				buffer[i] = ctable->IndexToColor(src[i]);
			else
				*(UInt32*)&buffer[i] = 0;
		}
		fMode->ResolveColors8(width, buffer, dst, fDevice.GetColorTable(), nil);
		src += fSource.fRowBytes;
		dst += fDevice.fRowBytes;
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

void SpriteBlit_Blend_S8_D8::Blit(int y, int x, int count)
{
	UInt8*				dst = fDevice.GetAddr8(x, y);
	const UInt8*		src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	hsGColorTable*		dstTable = fDevice.GetColorTable();
	hsGColorTable*		srcTable = fSource.GetColorTable();
	hsGColorTableCache*	cache = dstTable->GetCache();
	int					transp = TranspIndex(fSource);

	unsigned	blend = fBlend256;
	unsigned	prevIndex = *src ^ 0xFF;
	unsigned	prevDst = 0;
	unsigned	result = 0;

	for (int i = 0; i < count; i++) {
		if (src[i] == transp)
			continue;
		if (prevIndex != src[i] || prevDst != dst[i]) {
			UInt32		s = *(const UInt32*)&srcTable->IndexToColor(src[i]);
			UInt32		d = *(const UInt32*)&dstTable->IndexToColor(dst[i]);
			unsigned	scale = Alpha256_Multiply(Get_Alpha_32(s) + 1, blend);

			prevIndex = src[i];
			prevDst = dst[i];
			result = cache->ColorToIndex((UInt8)Alpha256_Blend(Get_Red_32(s), Get_Red_32(d), scale),
										 (UInt8)Alpha256_Blend(Get_Green_32(s), Get_Green_32(d), scale),
										 (UInt8)Alpha256_Blend(Get_Blue_32(s), Get_Blue_32(d), scale));
		}
		dst[i] = result;
	}
}

void SpriteBlit_Blend_S8_D8::BlitTile(int y, int x, int width, int height)
{
	UInt8*			dstRow = fDevice.GetAddr8(x, y);
	const UInt8*	srcRow = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	int				transp = TranspIndex(fSource);

	do {
		UInt8*				dst = dstRow;
		const UInt8*		src = srcRow;
		hsGColorTable*		dstTable = fDevice.GetColorTable();
		hsGColorTable*		srcTable = fSource.GetColorTable();
		hsGColorTableCache*	cache = dstTable->GetCache();
		unsigned			blend = fBlend256;
		unsigned			prevIndex = *src ^ 0xFF;
		unsigned			prevDst = 0;
		unsigned			result = 0;

		for (int i = 0; i < width; i++) {
			if (src[i] == transp)
				continue;
			if (prevIndex != src[i] || prevDst != dst[i]) {
				UInt32		s = *(const UInt32*)&srcTable->IndexToColor(src[i]);
				UInt32		d = *(const UInt32*)&dstTable->IndexToColor(dst[i]);
				unsigned	scale = Alpha256_Multiply(Get_Alpha_32(s) + 1, blend);

				prevIndex = src[i];
				prevDst = dst[i];
				result = cache->ColorToIndex((UInt8)Alpha256_Blend(Get_Red_32(s), Get_Red_32(d), scale),
											 (UInt8)Alpha256_Blend(Get_Green_32(s), Get_Green_32(d), scale),
											 (UInt8)Alpha256_Blend(Get_Blue_32(s), Get_Blue_32(d), scale));
			}
			dst[i] = result;
		}
		srcRow += fSource.fRowBytes;
		dstRow += fDevice.fRowBytes;
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

void SpriteBlit_S8_D8::Blit(int y, int x, int count)
{
	hsGColorTable*		ctable = fSource.GetColorTable();
	const UInt8*		src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	UInt8*				dst = fDevice.GetAddr8(x, y);
	hsGColorTableCache*	cache = fDevice.GetColorTable()->GetCache();
	int					transp = TranspIndex(fSource);
	unsigned			prevIndex = *src ^ 0xFF;
	unsigned			index = 0;

	for (int i = 0; i < count; i++) {
		if (src[i] == transp)
			continue;
		if (prevIndex != src[i]) {
			UInt32	c = *(const UInt32*)&ctable->IndexToColor(src[i]);

			prevIndex = src[i];
			index = cache->ColorToIndex(Get_Red_32(c), Get_Green_32(c), Get_Blue_32(c));
		}
		dst[i] = index;
	}
}

void SpriteBlit_S8_D8::BlitTile(int y, int x, int width, int height)
{
	UInt8*			dstRow = fDevice.GetAddr8(x, y);
	const UInt8*		srcRow = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	hsGColorTableCache*	cache = fDevice.GetColorTable()->GetCache();
	int					transp = TranspIndex(fSource);

	do {
		UInt8*				dst = dstRow;
		const UInt8*		src = srcRow;
		hsGColorTable*		ctable = fSource.GetColorTable();
		unsigned			prevIndex = *src ^ 0xFF;
		unsigned			index = 0;

		for (int i = 0; i < width; i++) {
			if (src[i] == transp)
				continue;
			if (prevIndex != src[i]) {
				UInt32	c = *(const UInt32*)&ctable->IndexToColor(src[i]);

				prevIndex = src[i];
				index = cache->ColorToIndex(Get_Red_32(c), Get_Green_32(c), Get_Blue_32(c));
			}
			dst[i] = index;
		}
		srcRow += fSource.fRowBytes;
		dstRow += fDevice.fRowBytes;
	} while (--height);
}

/////////////////////////////////////////////////////////////////////////////

//	A memcpy that copies by words when the two line up, else by halfwords
//	or bytes
static inline void CopyIndices(int count, const UInt8* src, UInt8* dst)
{
	if (count > 15) {
		if (((UInt32)src & 3) == ((UInt32)dst & 3)) {
			if ((UInt32)src & 3) {
				do {
					*dst++ = *src++;
					count--;
				} while ((UInt32)dst & 3);
			}

			int	words = count >> 2;

			for (int i = 0; i < words; i++)
				((UInt32*)dst)[i] = ((const UInt32*)src)[i];
			dst += words << 2;
			src += words << 2;
			if (count & 2) {
				*dst++ = *src++;
				*dst++ = *src++;
			}
		} else if (((UInt32)src & 1) == ((UInt32)dst & 1)) {
			if ((UInt32)src & 1) {
				*dst++ = *src++;
				count--;
			}

			int	halves = count >> 1;

			for (int i = 0; i < halves; i++)
				((UInt16*)dst)[i] = ((const UInt16*)src)[i];
			dst += halves << 1;
			src += halves << 1;
		} else
			goto bytes;
		if (count & 1)
			*dst = *src;
		return;
	}
bytes:
	for (int i = 0; i < count; i++)
		dst[i] = src[i];
}

void SpriteBlit_S8_D8_EqCTable::Blit(int y, int x, int count)
{
	this->BlitTile(y, x, count, 1);
}

void SpriteBlit_S8_D8_EqCTable::BlitTile(int y, int x, int width, int height)
{
	UInt8*			dst = fDevice.GetAddr8(x, y);
	const UInt8*	src = fSource.GetAddr8(x - fOffsetX, y - fOffsetY);
	int				transp = TranspIndex(fSource);

	if (transp == -1) {
		do {
			CopyIndices(width, src, dst);
			src += fSource.fRowBytes;
			dst += fDevice.fRowBytes;
		} while (--height);
	} else {
		do {
			for (int i = 0; i < width; i++)
				if (src[i] != transp)
					dst[i] = src[i];
			src += fSource.fRowBytes;
			dst += fDevice.fRowBytes;
		} while (--height);
	}
}
