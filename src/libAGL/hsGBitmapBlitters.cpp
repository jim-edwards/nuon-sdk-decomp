// hsGBitmapBlitters: ChooseBitmapBlitter, which picks a blitter to draw a
// bitmap through a matrix (a sprite blitter when the matrix only
// translates), and the blitters that draw 32-bit bitmaps onto 16-bit
// devices: through a perspective matrix, through an affine one with or
// without filtering, and through a transfer mode.

#include "hsExceptions.h"
#include "hsTemplates.h"
#include "hsGBitmapBlitters.h"
#include "hsGBlitter_Internal.h"
#include "hsGBilerp.h"
#include "hsGShaderBlitter.h"
#include "hsGBitmapCoreShader.h"
#include "hsGAttribute.h"
#include "hsGXferMode.h"

extern hsGRasterBlitter* hsGChooseIndex8Blitter(const hsGBitmap* device, const hsGAttribute* attr,
												const hsFixedMatrix* matrix, const hsGBitmap* source);

hsGBitmapBlitter::hsGBitmapBlitter(const hsGBitmap* device, const hsGBitmap* source)
	: hsGRasterBlitter(device), fSource(*source)
{
}

void Perspective_Dst16_Blitter::Blit(int y, int x, int count)
{
	if (count <= 0)
		return;

	UInt32			srcRowBytes = fSource.fRowBytes;
	const UInt8*	srcImage = (const UInt8*)fSource.fImage;
	UInt16*			dst = fDevice.GetAddr16(x, y);
	unsigned		maxX = fSource.fWidth - 1;
	unsigned		maxY = fSource.fHeight - 1;
	hsFixedPoint	pt, src;

	pt.Set(hsIntToFixed(x), hsIntToFixed(y));
	do {
		fMatrix.MapPoints(1, &pt, &src, fMatType);

		int	ix = src.fX >> 16;
		int	iy = src.fY >> 16;

		if ((unsigned)ix > maxX)
			ix = ix >= 0 ? maxX : 0;
		if ((unsigned)iy > maxY)
			iy = iy >= 0 ? maxY : 0;

		int	a, r, g, b;

		if (fFilter) {
			int	dx = 0;

			if (ix < maxX)
				dx = 1;

			const UInt32*	p10 = (const UInt32*)(srcImage + iy * srcRowBytes) + ix;
			const UInt32*	p11 = p10 + dx;
			const UInt32*	p00 = p10;
			const UInt32*	p01 = p11;

			if (iy < maxY) {
				p10 = (const UInt32*)((const UInt8*)p10 + srcRowBytes);
				p11 = p10 + dx;
			}

			const hsGBilerpFactors*	f = hsGetFixedBilerpFactors(src.fX, src.fY);
			UInt32	c00 = *p00;
			UInt32	c01 = *p01;
			UInt32	c10 = *p10;
			UInt32	c11 = *p11;

			a = hsBILERP(Get_Alpha_32(c00), Get_Alpha_32(c01), Get_Alpha_32(c10), Get_Alpha_32(c11), f);
			r = hsBILERP(Get_Red_32(c00), Get_Red_32(c01), Get_Red_32(c10), Get_Red_32(c11), f);
			g = hsBILERP(Get_Green_32(c00), Get_Green_32(c01), Get_Green_32(c10), Get_Green_32(c11), f);
			b = hsBILERP(Get_Blue_32(c00), Get_Blue_32(c01), Get_Blue_32(c10), Get_Blue_32(c11), f);
		} else {
			UInt32	c = *((const UInt32*)(srcImage + iy * srcRowBytes) + ix);

			a = Get_Alpha_32(c);
			r = Get_Red_32(c);
			g = Get_Green_32(c);
			b = Get_Blue_32(c);
		}
		r >>= 3;
		g >>= 3;
		b >>= 3;
		if (fHasAlpha == false)
			a = 255;

		if (fBlend256 != 256) {
			a = Alpha256_Multiply(a, fBlend256);
			r = Alpha256_Multiply(r, fBlend256);
			g = Alpha256_Multiply(g, fBlend256);
			b = Alpha256_Multiply(b, fBlend256);
		}
		if (a != 0) {
			if (a != 255) {
				unsigned	scale = 256 - a;
				UInt16		d = *dst;

				r += Alpha256_Multiply(Get_Red_16(d), scale);
				g += Alpha256_Multiply(Get_Green_16(d), scale);
				b += Alpha256_Multiply(Get_Blue_16(d), scale);
			}
			*dst = SET_RGB_16(r, g, b);
		}
		dst++;
		pt.fX += hsFixed1;
	} while (--count);
}

void Linear_Nofilter_Dst16_Blitter::Blit(int y, int x, int count)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	UInt32			srcRowBytes = fSource.fRowBytes;
	const UInt8*	srcImage = (const UInt8*)fSource.fImage;
	unsigned		maxX = fSource.fWidth - 1;
	unsigned		maxY = fSource.fHeight - 1;
	hsFixedPoint	pt, src;

	pt.Set(hsIntToFixed(x), hsIntToFixed(y));
	fMatrix.MapPoints(1, &pt, &src, fMatType);

	hsFixed	dx = fMatrix.fMap[0][0];
	hsFixed	dy = fMatrix.fMap[1][0];
	hsFixed	fx = src.fX + 0x8000;
	hsFixed	fy = src.fY + 0x8000;

	do {
		int	ix = fx >> 16;
		int	iy = fy >> 16;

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

		UInt32	c = *((const UInt32*)(srcImage + iy * srcRowBytes) + ix);
		int		a = Get_Alpha_32(c);
		int		r = (c >> 18) & 0x3F;
		int		g = Get_Green_32_5(c);
		int		b = Get_Blue_32_5(c);

		if (fHasAlpha == false)
			a = 255;

		if (fBlend256 != 256) {
			a = Alpha256_Multiply(a, fBlend256);
			r = Alpha256_Multiply(r, fBlend256);
			g = Alpha256_Multiply(g, fBlend256);
			b = Alpha256_Multiply(b, fBlend256);
		}
		if (a != 0) {
			if (a != 255) {
				unsigned	scale = 256 - a;
				UInt16		d = *dst;

				r += Alpha256_Multiply(Get_Red_16(d), scale);
				g += Alpha256_Multiply(Get_Green_16(d), scale);
				b += Alpha256_Multiply(Get_Blue_16(d), scale);
			}
			*dst = SET_RGB_16(r, g, b);
		}
		fx += dx;
		fy += dy;
		dst++;
	} while (--count);
}

void Linear_Filter_Dst16_Blitter::Blit(int y, int x, int count)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	UInt32			srcRowBytes = fSource.fRowBytes;
	const UInt8*	srcImage = (const UInt8*)fSource.fImage;
	unsigned		maxX = fSource.fWidth - 1;
	unsigned		maxY = fSource.fHeight - 1;
	hsFixedPoint	pt, src;

	pt.Set(hsIntToFixed(x), hsIntToFixed(y));
	fMatrix.MapPoints(1, &pt, &src, fMatType);

	hsFixed	dx = fMatrix.fMap[0][0];
	hsFixed	dy = fMatrix.fMap[1][0];
	hsFixed	fx = src.fX;
	hsFixed	fy = src.fY;

	do {
		int	ix = fx >> 16;
		int	iy = fy >> 16;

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

		int	nextX = 0;

		if (ix < maxX)
			nextX = 1;

		const UInt32*	p00 = (const UInt32*)(srcImage + iy * srcRowBytes) + ix;
		const UInt32*	p01 = p00 + nextX;
		const UInt32*	p10 = p00;
		const UInt32*	p11 = p01;

		if (iy < maxY) {
			p10 = (const UInt32*)((const UInt8*)p00 + srcRowBytes);
			p11 = p10 + nextX;
		}

		const hsGBilerpFactors*	f = hsGetFixedBilerpFactors(fx, fy);
		UInt32	c00 = *p00;
		UInt32	c01 = *p01;
		UInt32	c10 = *p10;
		UInt32	c11 = *p11;
		int		a = 255;
		int		r = hsBILERP(Get_Red_32(c00), Get_Red_32(c01), Get_Red_32(c10), Get_Red_32(c11), f) >> 2;
		int		g = hsBILERP(Get_Green_32(c00), Get_Green_32(c01), Get_Green_32(c10), Get_Green_32(c11), f) >> 3;
		int		b = hsBILERP(Get_Blue_32(c00), Get_Blue_32(c01), Get_Blue_32(c10), Get_Blue_32(c11), f) >> 3;

		if (fHasAlpha)
			a = hsBILERP(Get_Alpha_32(c00), Get_Alpha_32(c01), Get_Alpha_32(c10), Get_Alpha_32(c11), f);

		if (fBlend256 != 256) {
			a = Alpha256_Multiply(a, fBlend256);
			r = Alpha256_Multiply(r, fBlend256);
			g = Alpha256_Multiply(g, fBlend256);
			b = Alpha256_Multiply(b, fBlend256);
		}
		if (a != 0) {
			if (a != 255) {
				unsigned	scale = 256 - a;
				UInt16		d = *dst;

				r += Alpha256_Multiply(Get_Red_16(d), scale);
				g += Alpha256_Multiply(Get_Green_16(d), scale);
				b += Alpha256_Multiply(Get_Blue_16(d), scale);
			}
			*dst = SET_RGB_16(r, g, b);
		}
		fx += dx;
		fy += dy;
		dst++;
	} while (--count);
}

/////////////////////////////////////////////////////////////////////////////

class BitmapXfer_16_Blitter : public hsGBitmapBlitter {
	hsFixedMatrix	fMatrix;
	UInt32			fMatType;
	hsGXferMode*	fXferMode;
	UInt32			fFlags;
public:
					BitmapXfer_16_Blitter(const hsGBitmap* device, const hsGBitmap* source, const hsFixedMatrix* matrix,
										  UInt32 matType, hsGXferMode* xferMode, UInt32 flags)
						: hsGBitmapBlitter(device, source)
					{
						fMatrix = *matrix;
						fMatType = matType;
						fFlags = flags;
						xferMode->Ref();
						fXferMode = xferMode;
						fXferMode->SetFlags(source->GetConfig() != hsGBitmap::kARGB32Config);
					}
	virtual			~BitmapXfer_16_Blitter() { fXferMode->UnRef(); }

	virtual void	Blit(int y, int x, int count)
					{
						UInt16*			dst = fDevice.GetAddr16(x, y);
						hsFixedPoint	pt, src;
						UInt32			alphaMask = 0;

						pt.Set(hsIntToFixed(x), hsIntToFixed(y));
						if (fSource.GetConfig() != hsGBitmap::kARGB32Config)
							alphaMask = 0xFF000000;
						do {
							fMatrix.MapPoints(1, &pt, &src, fMatType);

							int	ix = src.fX >> 16;
							int	iy = src.fY >> 16;

							if ((unsigned)ix < fSource.fWidth && (unsigned)iy < fSource.fHeight) {
								UInt32	c = *fSource.GetAddr32(ix, iy) | alphaMask;

								fXferMode->ResolveColors555(1, (hsColor32*)&c, dst, nil);
							}
							dst++;
							pt.fX += hsFixed1;
						} while (--count);
					}
};

hsGRasterBlitter* hsGRasterBlitter::ChooseBitmapBlitter(const hsGBitmap* device, hsBool doAntiAlias,
														const hsGBitmap* source, const hsGAttribute* attr,
														const hsMatrix* matrix)
{
	if ((matrix->GetType() & ~kTranslateMatrixType) == 0)
		return hsGSpriteBlitter::ChooseBlitter(device, source, hsFixedRound(matrix->fMap[0][2]),
											   hsFixedRound(matrix->fMap[1][2]), attr->GetColor(), attr->GetXferMode());

	int	pixelSize = device->GetPixelSize();

	if (pixelSize == 8)
		return hsGChooseIndex8Blitter(device, attr, matrix, source);

	unsigned			blend256 = Alpha255To256(attr->GetColor()->fA >> 8);
	UInt32				flags = attr->GetFlags();
	int					filter = flags & hsGAttribute::kFilterBitmap;
	hsFixedMatrix		inverse;
	hsGRasterBlitter*	blitter = nil;

	if (matrix->Invert(&inverse) == false)
		return new hsGNullBlitter(device);

	UInt32	matType = inverse.GetType();
	hsBool	perspective = (matType & kPerspectiveMatrixType) != 0;

	if (source->GetConfig() == hsGBitmap::kIndex8Config) {
		hsTempRef<hsGBitmapCoreShader>	shader = hsGBitmapCoreShader::ChooseShader(source, attr, matrix, hsGShader::kClampTile);

		shader->SetContext(device, attr, matrix);
		if (pixelSize == 16)
			return hsGRasterBlitter_ChooseMaskBlitter16(device, shader, attr->GetXferMode(), attr->GetColor(),
														hsGMask::kBW_MaskType);
	}

	if (attr->GetXferMode())
		return new BitmapXfer_16_Blitter(device, source, &inverse, matType, attr->GetXferMode(), flags);
	if (pixelSize == 16) {
		if (perspective)
			blitter = new Perspective_Dst16_Blitter(device, source, &inverse, matType, filter, blend256);
		else if (filter)
			blitter = new Linear_Filter_Dst16_Blitter(device, source, &inverse, matType, blend256);
		else
			blitter = new Linear_Nofilter_Dst16_Blitter(device, source, &inverse, matType, blend256);
	}
	return blitter;
}
