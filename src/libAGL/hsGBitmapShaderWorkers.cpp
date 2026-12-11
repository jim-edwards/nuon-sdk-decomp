// hsGBitmapShaderWorkers: the worker shaders behind hsGBitmapShader. Each
// maps device pixels back through the inverse matrix into the bitmap,
// tiles the coordinates (clamp, wrap, mirror or decal) and takes the
// nearest pixel or a bilinear blend of four, for 32-bit bitmaps or 8-bit
// indexed ones through their color table. The linear workers step along
// the span; the general ones map every pixel, for perspective matrices.

#include "hsExceptions.h"
#include "hsGBitmapCoreShader.h"
#include "hsGAttribute.h"
#include "hsGColorTable.h"
#include "hsGBlitter_Internal.h"
#include "hsGBilerp.h"

class hsGBSWLinearNoFilter32Clamp : public hsGBitmapCoreShader {
public:
	virtual void	ShadeSpan(int y, int x, int count, hsColor32 colors[]);
};

class hsGBSWLinearNoFilter32Wrap : public hsGBitmapCoreShader {
public:
	virtual void	ShadeSpan(int y, int x, int count, hsColor32 colors[]);
};

class hsGBSWGeneral32 : public hsGBitmapCoreShader {
	hsGShader::TileMode	fTileMode;
public:
					hsGBSWGeneral32(hsGShader::TileMode tileMode) : fTileMode(tileMode) {}

	virtual void	ShadeSpan(int y, int x, int count, hsColor32 colors[]);
};

class hsGBSWLinearFilter32 : public hsGBitmapCoreShader {
	hsGShader::TileMode	fTileMode;
public:
					hsGBSWLinearFilter32(hsGShader::TileMode tileMode) : fTileMode(tileMode) {}

	virtual void	ShadeSpan(int y, int x, int count, hsColor32 colors[]);
};

class hsGBSWLinearNoFilterClamp_Clut8 : public hsGBitmapCoreShader {
public:
	virtual void	ShadeSpan(int y, int x, int count, hsColor32 colors[]);
};

class hsGBSWLinearNoFilterWrap_Clut8 : public hsGBitmapCoreShader {
public:
	virtual void	ShadeSpan(int y, int x, int count, hsColor32 colors[]);
};

class hsGBSWGeneral_Clut8 : public hsGBitmapCoreShader {
	hsGShader::TileMode	fTileMode;
public:
					hsGBSWGeneral_Clut8(hsGShader::TileMode tileMode) : fTileMode(tileMode) {}

	virtual void	ShadeSpan(int y, int x, int count, hsColor32 colors[]);
};

/////////////////////////////////////////////////////////////////////////////

hsBool hsGBitmapCoreShader::IsOpaque()
{
	return fOpaque != 0;
}

void hsGBitmapCoreShader::SetContext(const hsGBitmap* device, const hsGAttribute* attr, const hsMatrix* matrix)
{
	UInt32	flags = attr->GetFlags();

	fAlpha = hsGColor::ColorValueToByte(attr->GetColor()->fA);
	fFilter = (flags & hsGAttribute::kFilterBitmap) != 0;
	fOpaque = fAlpha == 0xFF && fHasAlpha == 0;
	if (fBitmap.GetConfig() == hsGBitmap::kIndex8Config && (fBitmap.GetFlags() & hsGBitmap::kTranspIndexFlag))
		fOpaque = false;

	if (matrix->Invert(&fInverse))
		fInverseType = fInverse.GetType();
	else
		fInverseType = kUnknownMatrixType;
}

void hsGBitmapCoreShader::SetBitmap(const hsGBitmap* bitmap)
{
	fBitmap = *bitmap;
	fHasAlpha = bitmap->GetConfig() == hsGBitmap::kARGB32Config;
}

/////////////////////////////////////////////////////////////////////////////

void hsGBSWLinearNoFilter32Clamp::ShadeSpan(int y, int x, int count, hsColor32 colors[])
{
	if (fInverseType == kUnknownMatrixType)
		return;

	unsigned		scale = fAlpha + 1;
	UInt32			width = fBitmap.fWidth;
	UInt32			height = fBitmap.fHeight;
	hsFixedPoint	pt;

	pt.fX = hsIntToFixed(x);
	pt.fY = hsIntToFixed(y);
	fInverse.MapPoints(1, &pt, &pt, fInverseType);

	hsFixed	dx = fInverse.fMap[0][0];
	hsFixed	dy = fInverse.fMap[1][0];
	hsFixed	fx = pt.fX + 0x8000;
	hsFixed	fy = pt.fY + 0x8000;

	for (int i = 0; i < count; i++) {
		int	ix = fx >> 16;
		int	iy = fy >> 16;

		if (ix >= width) {
			if (ix < 0)
				ix = 0;
			else
				ix = width - 1;
		}
		if (iy >= height) {
			if (iy < 0)
				iy = 0;
			else
				iy = height - 1;
		}

		const hsColor32*	src = (const hsColor32*)((char*)fBitmap.fImage + iy * fBitmap.fRowBytes + (ix << 2));

		if (fAlpha == 0xFF)
			*(UInt32*)colors = *(const UInt32*)src | ALPHA_MASK_32;
		else {
			hsColor32	c = *src;

			colors->a = fAlpha;
			colors->r = (c.r * scale) >> 8;
			colors->g = (c.g * scale) >> 8;
			colors->b = (c.b * scale) >> 8;
		}
		fx += dx;
		fy += dy;
		colors++;
	}
}

void hsGBSWLinearNoFilter32Wrap::ShadeSpan(int y, int x, int count, hsColor32 colors[])
{
	if (fInverseType == kUnknownMatrixType)
		return;

	unsigned		scale = fAlpha + 1;
	UInt32			width = fBitmap.fWidth;
	UInt32			height = fBitmap.fHeight;
	hsFixedPoint	pt;

	pt.fX = hsIntToFixed(x);
	pt.fY = hsIntToFixed(y);
	fInverse.MapPoints(1, &pt, &pt, fInverseType);

	hsFixed	dx = fInverse.fMap[0][0];
	hsFixed	dy = fInverse.fMap[1][0];
	hsFixed	fx = pt.fX + 0x8000;
	hsFixed	fy = pt.fY + 0x8000;

	for (int i = 0; i < count; i++) {
		int	ix = fx >> 16;
		int	iy = fy >> 16;

		if (ix >= width) {
			ix %= width;
			if (ix < 0)
				ix += width;
		}
		if (iy >= height) {
			iy %= height;
			if (iy < 0)
				iy += height;
		}

		const hsColor32*	src = (const hsColor32*)((char*)fBitmap.fImage + iy * fBitmap.fRowBytes + (ix << 2));

		if (fAlpha == 0xFF)
			*(UInt32*)colors = *(const UInt32*)src | ALPHA_MASK_32;
		else {
			hsColor32	c = *src;

			colors->a = fAlpha;
			colors->r = (c.r * scale) >> 8;
			colors->g = (c.g * scale) >> 8;
			colors->b = (c.b * scale) >> 8;
		}
		fx += dx;
		fy += dy;
		colors++;
	}
}

//	Tiles (ix, iy) into the bitmap; false for a decal's pixel outside it
#define TILE(tileMode, ix, iy, width, height)				\
	switch (tileMode) {										\
	case hsGShader::kClampTile:								\
		if ((unsigned)ix >= (unsigned)width) {				\
			if (ix < 0)										\
				ix = 0;										\
			else											\
				ix = width - 1;								\
		}													\
		if ((unsigned)iy >= (unsigned)height) {				\
			if (iy < 0)										\
				iy = 0;										\
			else											\
				iy = height - 1;							\
		}													\
		break;												\
	case hsGShader::kWrapTile:								\
		if ((unsigned)ix >= (unsigned)width) {				\
			ix %= width;									\
			if (ix < 0)										\
				ix += width;								\
		}													\
		if ((unsigned)iy >= (unsigned)height) {				\
			iy %= height;									\
			if (iy < 0)										\
				iy += height;								\
		}													\
		break;												\
	case hsGShader::kMirrorTile: {							\
			int	w2 = width << 1;							\
			if ((unsigned)ix >= (unsigned)w2) {				\
				ix %= w2;									\
				if (ix < 0)									\
					ix = ~ix;								\
			}												\
			if (ix >= width)								\
				ix = w2 - (ix + 1);							\
			int	h2 = height << 1;							\
			if ((unsigned)iy >= (unsigned)h2) {				\
				iy %= h2;									\
				if (iy < 0)									\
					iy = ~iy;								\
			}												\
			if (iy >= height)								\
				iy = h2 - (iy + 1);							\
		}													\
		break;												\
	case hsGShader::kDecalTile:								\
		if ((unsigned)ix >= (unsigned)width || (unsigned)iy >= (unsigned)height) {	\
			*(UInt32*)colors = 0;							\
			goto next;										\
		}													\
		break;												\
	}

void hsGBSWGeneral32::ShadeSpan(int y, int x, int count, hsColor32 colors[])
{
	UInt32			opaqueMask = 0;
	int				width = fBitmap.fWidth;
	int				height = fBitmap.fHeight;
	hsFixedPoint	pt, uv;

	if (fHasAlpha == 0)
		opaqueMask = ALPHA_MASK_32;

	unsigned	scale = fAlpha + 1;

	pt.fX = hsIntToFixed(x);
	pt.fY = hsIntToFixed(y);
	for (int i = 0; i < count; i++) {
		UInt32	color;
		int		ix, iy;

		fInverse.MapPoints(1, &pt, &uv, fInverseType);
		if (fFilter) {
			ix = uv.fX >> 16;
			iy = uv.fY >> 16;
		} else {
			ix = (uv.fX + 0x8000) >> 16;
			iy = (uv.fY + 0x8000) >> 16;
		}

		TILE(fTileMode, ix, iy, width, height)

		if (fFilter) {
			int				nextX = ix + 1 < width;
			const UInt32*	p00 = (const UInt32*)((char*)fBitmap.fImage + iy * fBitmap.fRowBytes) + ix;
			const UInt32*	p01 = p00 + nextX;
			const UInt32*	p10 = p00;
			const UInt32*	p11 = p01;

			if (iy + 1 < height) {
				p10 = (const UInt32*)((const char*)p00 + fBitmap.fRowBytes);
				p11 = p10 + nextX;
			}

			const hsGBilerpFactors*	f = hsGetFixedBilerpFactors(uv.fX, uv.fY);
			UInt32	c00 = *p00;
			UInt32	c01 = *p01;
			UInt32	c10 = *p10;
			UInt32	c11 = *p11;
			int		r = (Get_Red_32(c00) * f->m00 + Get_Red_32(c01) * f->m01 + Get_Red_32(c10) * f->m10 + Get_Red_32(c11) * f->m11) >> 4;
			int		g = (Get_Green_32(c00) * f->m00 + Get_Green_32(c01) * f->m01 + Get_Green_32(c10) * f->m10 + Get_Green_32(c11) * f->m11) >> 4;
			int		b = (Get_Blue_32(c00) * f->m00 + Get_Blue_32(c01) * f->m01 + Get_Blue_32(c10) * f->m10 + Get_Blue_32(c11) * f->m11) >> 4;
			int		a = 0xFF;

			if (fHasAlpha)
				a = (Get_Alpha_32(c00) * f->m00 + Get_Alpha_32(c01) * f->m01 + Get_Alpha_32(c10) * f->m10 + Get_Alpha_32(c11) * f->m11) >> 4;
			color = SET_ARGB_32(a, r, g, b);
		} else
			color = *(const UInt32*)((char*)fBitmap.fImage + iy * fBitmap.fRowBytes + (ix << 2)) | opaqueMask;

		if (fAlpha == 0xFF)
			*(UInt32*)colors = color;
		else {
			colors->a = (Get_Alpha_32(color) * scale) >> 8;
			colors->r = (Get_Red_32(color) * scale) >> 8;
			colors->g = (Get_Green_32(color) * scale) >> 8;
			colors->b = (Get_Blue_32(color) * scale) >> 8;
		}
	next:
		colors++;
		pt.fX += hsFixed1;
	}
}

void hsGBSWLinearFilter32::ShadeSpan(int y, int x, int count, hsColor32 colors[])
{
	if (fInverseType == kUnknownMatrixType)
		return;

	unsigned		scale = fAlpha + 1;
	int				width = fBitmap.fWidth;
	int				height = fBitmap.fHeight;
	hsFixedPoint	pt;

	pt.fX = hsIntToFixed(x);
	pt.fY = hsIntToFixed(y);
	fInverse.MapPoints(1, &pt, &pt, fInverseType);

	hsFixed	dx = fInverse.fMap[0][0];
	hsFixed	dy = fInverse.fMap[1][0];
	hsFixed	fx = pt.fX;
	hsFixed	fy = pt.fY;

	for (int i = 0; i < count; i++) {
		int	ix = fx >> 16;
		int	iy = fy >> 16;

		TILE(fTileMode, ix, iy, width, height)

		{
			int				nextX = ix + 1 < width;
			const UInt32*	p00 = (const UInt32*)((char*)fBitmap.fImage + iy * fBitmap.fRowBytes) + ix;
			const UInt32*	p01 = p00 + nextX;
			const UInt32*	p10 = p00;
			const UInt32*	p11 = p01;

			if (iy + 1 < height) {
				p10 = (const UInt32*)((const char*)p00 + fBitmap.fRowBytes);
				p11 = p10 + nextX;
			}

			const hsGBilerpFactors*	f = hsGetFixedBilerpFactors(fx, fy);

			colors->a = fAlpha;
			colors->r = (Get_Red_32(*p00) * f->m00 + Get_Red_32(*p01) * f->m01 + Get_Red_32(*p10) * f->m10 + Get_Red_32(*p11) * f->m11) >> 4;
			colors->g = (Get_Green_32(*p00) * f->m00 + Get_Green_32(*p01) * f->m01 + Get_Green_32(*p10) * f->m10 + Get_Green_32(*p11) * f->m11) >> 4;
			colors->b = (Get_Blue_32(*p00) * f->m00 + Get_Blue_32(*p01) * f->m01 + Get_Blue_32(*p10) * f->m10 + Get_Blue_32(*p11) * f->m11) >> 4;
			if (fAlpha != 0xFF) {
				colors->r = (colors->r * scale) >> 8;
				colors->g = (colors->g * scale) >> 8;
				colors->b = (colors->b * scale) >> 8;
			}
		}
	next:
		fx += dx;
		fy += dy;
		colors++;
	}
}

/////////////////////////////////////////////////////////////////////////////

void hsGBSWLinearNoFilterClamp_Clut8::ShadeSpan(int y, int x, int count, hsColor32 colors[])
{
	if (fInverseType == kUnknownMatrixType)
		return;

	int					transp = -1;
	UInt32				width = fBitmap.fWidth;
	UInt32				height = fBitmap.fHeight;
	hsGColorTable*		ctable = fBitmap.GetColorTable();

	if (fBitmap.GetFlags() & hsGBitmap::kTranspIndexFlag)
		transp = fBitmap.GetTranspIndex();

	unsigned		scale = fAlpha + 1;
	hsFixedPoint	pt;

	pt.fX = hsIntToFixed(x);
	pt.fY = hsIntToFixed(y);
	fInverse.MapPoints(1, &pt, &pt, fInverseType);

	hsFixed	dx = fInverse.fMap[0][0];
	hsFixed	dy = fInverse.fMap[1][0];
	hsFixed	fx = pt.fX + 0x8000;
	hsFixed	fy = pt.fY + 0x8000;

	for (int i = 0; i < count; i++) {
		int	ix = fx >> 16;
		int	iy = fy >> 16;

		if (ix >= width) {
			if (ix < 0)
				ix = 0;
			else
				ix = width - 1;
		}
		if (iy >= height) {
			if (iy < 0)
				iy = 0;
			else
				iy = height - 1;
		}

		unsigned	index = *((UInt8*)fBitmap.fImage + iy * fBitmap.fRowBytes + ix);

		if (index == transp)
			*(UInt32*)colors = 0;
		else {
			*colors = ctable->IndexToColor(index);
			if (scale < 256) {
				colors->a = (colors->a * scale) >> 8;
				colors->r = (colors->r * scale) >> 8;
				colors->g = (colors->g * scale) >> 8;
				colors->b = (colors->b * scale) >> 8;
			}
		}
		fx += dx;
		fy += dy;
		colors++;
	}
}

void hsGBSWLinearNoFilterWrap_Clut8::ShadeSpan(int y, int x, int count, hsColor32 colors[])
{
	if (fInverseType == kUnknownMatrixType)
		return;

	int					transp = -1;
	UInt32				width = fBitmap.fWidth;
	UInt32				height = fBitmap.fHeight;
	hsGColorTable*		ctable = fBitmap.GetColorTable();

	if (fBitmap.GetFlags() & hsGBitmap::kTranspIndexFlag)
		transp = fBitmap.GetTranspIndex();

	unsigned		scale = fAlpha + 1;
	hsFixedPoint	pt;

	pt.fX = hsIntToFixed(x);
	pt.fY = hsIntToFixed(y);
	fInverse.MapPoints(1, &pt, &pt, fInverseType);

	hsFixed	dx = fInverse.fMap[0][0];
	hsFixed	dy = fInverse.fMap[1][0];
	hsFixed	fx = pt.fX + 0x8000;
	hsFixed	fy = pt.fY + 0x8000;

	for (int i = 0; i < count; i++) {
		int	ix = fx >> 16;
		int	iy = fy >> 16;

		if (ix >= width) {
			ix %= width;
			if (ix < 0)
				ix += width;
		}
		if (iy >= height) {
			iy %= height;
			if (iy < 0)
				iy += height;
		}

		unsigned	index = *((UInt8*)fBitmap.fImage + iy * fBitmap.fRowBytes + ix);

		if (index == transp)
			*(UInt32*)colors = 0;
		else {
			*colors = ctable->IndexToColor(index);
			if (scale < 256) {
				colors->a = (colors->a * scale) >> 8;
				colors->r = (colors->r * scale) >> 8;
				colors->g = (colors->g * scale) >> 8;
				colors->b = (colors->b * scale) >> 8;
			}
		}
		fx += dx;
		fy += dy;
		colors++;
	}
}

void hsGBSWGeneral_Clut8::ShadeSpan(int y, int x, int count, hsColor32 colors[])
{
	int				transp = -1;
	UInt32			width = fBitmap.fWidth;
	UInt32			height = fBitmap.fHeight;
	hsGColorTable*	ctable = fBitmap.GetColorTable();
	hsFixedPoint	pt, uv;

	if (fBitmap.GetFlags() & hsGBitmap::kTranspIndexFlag)
		transp = fBitmap.GetTranspIndex();

	unsigned	scale = fAlpha + 1;

	pt.fX = hsIntToFixed(x);
	pt.fY = hsIntToFixed(y);
	for (int i = 0; i < count; i++) {
		hsColor32	color;
		int			ix, iy;

		fInverse.MapPoints(1, &pt, &uv, fInverseType);
		if (fFilter) {
			ix = uv.fX >> 16;
			iy = uv.fY >> 16;
		} else {
			ix = (uv.fX + 0x8000) >> 16;
			iy = (uv.fY + 0x8000) >> 16;
		}

		TILE(fTileMode, ix, iy, width, height)

		if (fFilter) {
			int				nextX = ix + 1 < width;
			const UInt8*	p00 = (const UInt8*)fBitmap.fImage + iy * fBitmap.fRowBytes + ix;
			const UInt8*	p01 = p00 + nextX;
			const UInt8*	p10 = p00;
			const UInt8*	p11 = p01;

			if (iy + 1 < height) {
				p10 = p00 + fBitmap.fRowBytes;
				p11 = p10 + nextX;
			}

			const hsGBilerpFactors*	f = hsGetFixedBilerpFactors(uv.fX, uv.fY);
			UInt32	c00 = *(const UInt32*)&ctable->IndexToColor(*p00);
			UInt32	c01 = *(const UInt32*)&ctable->IndexToColor(*p01);
			UInt32	c10 = *(const UInt32*)&ctable->IndexToColor(*p10);
			UInt32	c11 = *(const UInt32*)&ctable->IndexToColor(*p11);

			*(UInt32*)&color = SET_ARGB_32((Get_Alpha_32(c00) * f->m00 + Get_Alpha_32(c01) * f->m01 + Get_Alpha_32(c10) * f->m10 + Get_Alpha_32(c11) * f->m11) >> 4,
										   (Get_Red_32(c00) * f->m00 + Get_Red_32(c01) * f->m01 + Get_Red_32(c10) * f->m10 + Get_Red_32(c11) * f->m11) >> 4,
										   (Get_Green_32(c00) * f->m00 + Get_Green_32(c01) * f->m01 + Get_Green_32(c10) * f->m10 + Get_Green_32(c11) * f->m11) >> 4,
										   (Get_Blue_32(c00) * f->m00 + Get_Blue_32(c01) * f->m01 + Get_Blue_32(c10) * f->m10 + Get_Blue_32(c11) * f->m11) >> 4);
		} else {
			unsigned	index = *((const UInt8*)fBitmap.fImage + iy * fBitmap.fRowBytes + ix);

			if (index == transp) {
				*(UInt32*)colors = 0;
				goto next;
			}
			color = ctable->IndexToColor(index);
		}

		if (scale < 256) {
			colors->a = (color.a * scale) >> 8;
			colors->r = (color.r * scale) >> 8;
			colors->g = (color.g * scale) >> 8;
			colors->b = (color.b * scale) >> 8;
		} else
			*colors = color;
	next:
		colors++;
		pt.fX += hsFixed1;
	}
}

/////////////////////////////////////////////////////////////////////////////

hsGBitmapCoreShader* hsGBitmapCoreShader::ChooseShader(const hsGBitmap* bitmap, const hsGAttribute* attr,
													   const hsMatrix* matrix, hsGShader::TileMode tileMode)
{
	hsMatrixType			type = matrix->GetType();
	hsBool					filter = (attr->GetFlags() & hsGAttribute::kFilterBitmap) != 0;
	hsGBitmapCoreShader*	shader = nil;
	hsBool					hasAlpha = bitmap->GetConfig() == hsGBitmap::kARGB32Config;

	if (bitmap->GetPixelSize() == 32) {
		if ((type & kPerspectiveMatrixType) || hasAlpha)
			shader = new hsGBSWGeneral32(tileMode);
		else if (filter)
			shader = new hsGBSWLinearFilter32(tileMode);
		else if (tileMode == hsGShader::kClampTile)
			shader = new hsGBSWLinearNoFilter32Clamp;
		else if (tileMode == hsGShader::kWrapTile)
			shader = new hsGBSWLinearNoFilter32Wrap;
		else
			shader = new hsGBSWGeneral32(tileMode);
	} else if (bitmap->GetConfig() == hsGBitmap::kIndex8Config) {
		if (!(type & kPerspectiveMatrixType) && !filter) {
			if (tileMode == hsGShader::kClampTile)
				shader = new hsGBSWLinearNoFilterClamp_Clut8;
			else if (tileMode == hsGShader::kWrapTile)
				shader = new hsGBSWLinearNoFilterWrap_Clut8;
		}
		if (shader == nil)
			shader = new hsGBSWGeneral_Clut8(tileMode);
	}
	shader->SetBitmap(bitmap);
	return shader;
}
