// hsGXferMode: how shaded colors are combined into the device: the base
// class (which does nothing), the opaque mode (copy, or blend by the
// antialiasing coverage) and the alpha mode (source over, premultiplied).

#include "hsGXferMode.h"
#include "hsGColorTable.h"
#include "hsGBlitter_Internal.h"
#include "hsExceptions.h"

static inline int PinByte(int value)
{
	if ((unsigned)value > 255) {
		if (value < 0)
			value = 0;
		else
			value = 255;
	}
	return value;
}

void hsGXferMode::SetFlags(UInt32 flags)
{
}

void hsGXferMode::ResolveColors8888(int count, const hsColor32 src[], hsColor32 dst[], const hsGAlphaByte antialias[])
{
}

void hsGXferMode::ResolveColors888(int count, const hsColor32 src[], hsRGBTriple dst[], const hsGAlphaByte antialias[])
{
}

void hsGXferMode::ResolveColors555(int count, const hsColor32 src[], UInt16 dst[], const hsGAlphaByte antialias[])
{
}

void hsGXferMode::ResolveColors8(int count, const hsColor32 src[], UInt8 dst[], hsGColorTable* ctable, const hsGAlphaByte antialias[])
{
}

void hsGXferMode::ResolveAlpha(int count, const UInt8 src[], UInt8 dst[], const hsGAlphaByte antialias[])
{
}

hsGRasterBlitter* hsGXferMode::ChooseBlitter(const hsGBitmap* device, hsGShader* shader,
											const hsGColor* color, hsGMask::Type maskType)
{
	return nil;
}

//////////////////////////////////////////////////////////////////////////////

void hsGOpaqueMode::ResolveColors8888(int count, const hsColor32 src[], hsColor32 dst[], const hsGAlphaByte antialias[])
{
}

void hsGOpaqueMode::ResolveColors888(int count, const hsColor32 src[], hsRGBTriple dst[], const hsGAlphaByte antialias[])
{
}

void hsGOpaqueMode::ResolveColors555(int count, const hsColor32 src[], UInt16 dst[], const hsGAlphaByte antialias[])
{
	const UInt32*	s = (const UInt32*)src;

	if (antialias == nil) {
		for (int i = 0; i < count; i++)
			dst[i] = Pixel32_To_Pixel16(s[i]);
	} else {
		for (int i = 0; i < count; i++) {
			unsigned	aa = antialias[i];

			if (aa) {
				if (aa == 255)
					dst[i] = Pixel32_To_Pixel16(s[i]);
				else {
					aa += 1;

					unsigned	d = dst[i];
					UInt32		c = s[i];
					unsigned	dr = Get_Red_16(d), dg = Get_Green_16(d), db = Get_Blue_16(d);
					unsigned	r = dr + ((Get_Red_32_5(c) - dr) * aa >> 8);
					unsigned	g = dg + ((Get_Green_32_5(c) - dg) * aa >> 8);
					unsigned	b = db + ((Get_Blue_32_5(c) - db) * aa >> 8);

					dst[i] = SET_RGB_16(r, g, b);
				}
			}
		}
	}
}

void hsGOpaqueMode::ResolveColors8(int count, const hsColor32 src[], UInt8 dst[], hsGColorTable* ctable, const hsGAlphaByte antialias[])
{
	hsGColorTableCache*	cache = ctable->GetCache();
	int		er = 0;
	int		eg = 0;
	int		eb = 0;

	if (antialias == nil) {
		for (int i = 0; i < count; i++) {
			int		r = er + src[i].r;
			int		g = eg + src[i].g;
			int		b = eb + src[i].b;

			UInt8	index = cache->ColorToIndex(PinByte(r), PinByte(g), PinByte(b));
			const hsColor32&	c = ctable->IndexToColor(index);

			er = r - c.r;
			eg = g - c.g;
			eb = b - c.b;
			dst[i] = index;
		}
	} else {
		for (int i = 0; i < count; i++) {
			unsigned	aa = antialias[i];

			if (aa) {
				unsigned	sr = src[i].r;
				unsigned	sg = src[i].g;
				unsigned	sb = src[i].b;

				if (aa != 255) {
					const hsColor32&	d = ctable->IndexToColor(dst[i]);

					aa += 1;
					sr = (UInt8)(d.r + ((sr - d.r) * aa >> 8));
					sg = (UInt8)(d.g + ((sg - d.g) * aa >> 8));
					sb = (UInt8)(d.b + ((sb - d.b) * aa >> 8));
				}
				int		r = er + sr;
				int		g = eg + sg;
				int		b = eb + sb;

				UInt8	index = cache->ColorToIndex(PinByte(r), PinByte(g), PinByte(b));
				const hsColor32&	c = ctable->IndexToColor(index);

				er = r - c.r;
				eg = g - c.g;
				eb = b - c.b;
				dst[i] = index;
			}
		}
	}
}

void hsGOpaqueMode::ResolveAlpha(int count, const UInt8 src[], UInt8 dst[], const hsGAlphaByte antialias[])
{
	if (antialias == nil)
		for (int i = 0; i < count; i++)
			dst[i] = src[i];
	else
		for (int i = 0; i < count; i++)
			dst[i] = Alpha256_Blend(src[i], dst[i], Alpha255To256(antialias[i]));
}

//////////////////////////////////////////////////////////////////////////////

void hsGAlphaMode::ResolveColors8888(int count, const hsColor32 src[], hsColor32 dst[], const hsGAlphaByte antialias[])
{
}

void hsGAlphaMode::ResolveColors888(int count, const hsColor32 src[], hsRGBTriple dst[], const hsGAlphaByte antialias[])
{
}

void hsGAlphaMode::ResolveColors555(int count, const hsColor32 src[], UInt16 dst[], const hsGAlphaByte antialias[])
{
	const UInt32*	s = (const UInt32*)src;

	if (antialias) {
		for (int i = 0; i < count; i++) {
			unsigned	aa = (UInt8)antialias[i];
			UInt32		c = s[i];

			if (aa && Get_Alpha_32(c)) {
				if (aa == 255 && Get_Alpha_32(c) == 255)
					dst[i] = SET_RGB_16(Get_Red_32_5(c), Get_Green_32_5(c), Get_Blue_32_5(c));
				else {
					aa += 1;

					unsigned	d = dst[i];
					int			inv = 256 - (Get_Alpha_32(c) * aa >> 8);

					dst[i] = SET_RGB_16(((Get_Red_32(c) * aa) >> 11) + ((Get_Red_16(d) * inv) >> 8),
										((Get_Green_32(c) * aa) >> 11) + ((Get_Green_16(d) * inv) >> 8),
										((Get_Blue_32(c) * aa) >> 11) + ((Get_Blue_16(d) * inv) >> 8));
				}
			}
		}
	} else {
		for (int i = 0; i < count; i++) {
			UInt32		c = s[i];
			unsigned	a = Get_Alpha_32(c);

			if (a) {
				if (a == 255)
					dst[i] = SET_RGB_16(Get_Red_32_5(c), Get_Green_32_5(c), Get_Blue_32_5(c));
				else {
					unsigned	d = dst[i];
					int			inv = 256 - a;

					dst[i] = SET_RGB_16(Get_Red_32_5(c) + ((Get_Red_16(d) * inv) >> 8),
										Get_Green_32_5(c) + ((Get_Green_16(d) * inv) >> 8),
										Get_Blue_32_5(c) + ((Get_Blue_16(d) * inv) >> 8));
				}
			}
		}
	}
}

void hsGAlphaMode::ResolveColors8(int count, const hsColor32 src[], UInt8 dst[], hsGColorTable* ctable, const hsGAlphaByte antialias[])
{
	hsGColorTableCache*	cache = ctable->GetCache();
	const UInt32*		s = (const UInt32*)src;

	if (antialias) {
		for (int i = 0; i < count; i++) {
			unsigned	aa = antialias[i];
			UInt32		c = s[i];

			if (aa && Get_Alpha_32(c)) {
				if (aa == 255 && Get_Alpha_32(c) == 255)
					dst[i] = cache->ColorToIndex(c);
				else {
					aa += 1;

					const hsColor32&	d = ctable->IndexToColor(dst[i]);
					int		inv = 256 - (Get_Alpha_32(c) * aa >> 8);

					dst[i] = cache->ColorToIndex(((Get_Red_32(c) * aa) >> 8) + ((d.r * inv) >> 8),
												 ((Get_Green_32(c) * aa) >> 8) + ((d.g * inv) >> 8),
												 ((Get_Blue_32(c) * aa) >> 8) + ((d.b * inv) >> 8));
				}
			}
		}
	} else {
		for (int i = 0; i < count; i++) {
			UInt32		c = s[i];
			unsigned	a = Get_Alpha_32(c);

			if (a) {
				if (a == 255)
					dst[i] = cache->ColorToIndex(c);
				else {
					const hsColor32&	d = ctable->IndexToColor(dst[i]);
					int		inv = 256 - a;

					dst[i] = cache->ColorToIndex(Get_Red_32(c) + ((d.r * inv) >> 8),
												 Get_Green_32(c) + ((d.g * inv) >> 8),
												 Get_Blue_32(c) + ((d.b * inv) >> 8));
				}
			}
		}
	}
}

void hsGAlphaMode::ResolveAlpha(int count, const UInt8 src[], UInt8 dst[], const hsGAlphaByte antialias[])
{
	int		i;

	if (antialias == nil)
		for (i = 0; i < count; i++)
			dst[i] = Alpha255Merge(src[i], dst[i]);
	else
		for (i = 0; i < count; i++)
			if (antialias[i])
				dst[i] = Alpha256_Blend(Alpha255Merge(src[i], dst[i]), dst[i], Alpha255To256(antialias[i]));
}
