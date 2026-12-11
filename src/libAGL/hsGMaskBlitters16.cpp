// hsGMaskBlitters16: the blitters that draw through a mask onto 16-bit
// (555) bitmaps. An opaque color stores its pixel, a translucent one blends
// toward it by the coverage, an LCD mask blends each component by its own
// coverage through a table, and a shader or a transfer mode (or a 3D mask,
// through an emboss shader) goes through the transfer mode's
// ResolveColors555.

#include "HSScan_Region.h"
#include "hsGShaderBlitter.h"
#include "hsGBlitter_Internal.h"
#include "hsGAttribute.h"
#include "hsTemplates.h"

class hsGEmbossShader : public hsGInternalShader {
	hsGMask		fMask;
	hsGShader*	fShader;
	hsColor32	fColor;
	UInt32		fPlaneSize;
public:
			hsGEmbossShader(const hsGMask* mask, hsGShader* shader, hsColor32 color);
	virtual		~hsGEmbossShader();

	virtual void	ShadeSpan(int y, int x, int count, hsColor32 src[]);
};

class D16_Opaque_Blitter : public hsGRasterBlitter {
	UInt16	fColor16;
public:
					D16_Opaque_Blitter(const hsGBitmap* device, const hsGColor* color) : hsGRasterBlitter(device)
					{
						fColor16 = SET_RGB_16(color->fR >> 11, color->fG >> 11, color->fB >> 11);
					}

	virtual void		Blit(int y, int x, int count);
	virtual void		BlitTile(int y, int x, int width, int height);
	virtual hsGBitmap*	JustAnOpaqueColor(UInt32* colorPtr);
	virtual void		BlitMask(const hsGMask* mask, const hsScanRegion* clip);
	virtual hsBool		SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType);
};

class D16_Blend_Blitter : public hsGRasterBlitter {
	hsGColor		fColor;

	void			DoBWMask(const hsGMask* mask, const hsScanRegion* clip);
public:
					D16_Blend_Blitter(const hsGBitmap* device, const hsGColor* color);

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitTile(int y, int x, int width, int height);
	virtual void	BlitMask(const hsGMask* mask, const hsScanRegion* clip);
	virtual void	BlitLCDMask(const hsGMask* mask, const hsScanRegion* clip, int lcd);
	virtual hsBool	SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType);
};

class D16_Shader_Blitter : public Shader_Blitter {
public:
					D16_Shader_Blitter(const hsGBitmap* device, hsGShader* shader, hsGXferMode* xferMode,
										const hsGColor* color, hsGMask::Type maskType)
						: Shader_Blitter(device, shader, xferMode, color, maskType) {}

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitMask(const hsGMask* mask, const hsScanRegion* clip);
};

//	Blend a 555 pixel toward (r, g, b) by scale/256
#define Blend16(p, r, g, b, scale)											\
	{	unsigned	pixel = *(p);											\
		*(p) = SET_RGB_16(Alpha256_Blend(r, Get_Red_16(pixel), scale),		\
						  Alpha256_Blend(g, Get_Green_16(pixel), scale),	\
						  Alpha256_Blend(b, Get_Blue_16(pixel), scale));	\
	}

/////////////////////////////////////////////////////////////////////////////

hsGBitmap* D16_Opaque_Blitter::JustAnOpaqueColor(UInt32* colorPtr)
{
	*colorPtr = fColor16;
	return &fDevice;
}

hsBool D16_Opaque_Blitter::SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType)
{
	const hsGColor*	color = attr->GetColor();

	if (device->GetPixelSize() == 16 && hsGColor::ColorValueToByte(color->fA) == 0xFF &&
		attr->GetXferMode() == nil && attr->GetShader() == nil && maskType == hsGMask::kBW_MaskType) {
		fColor16 = SET_RGB_16(color->fR >> 11, color->fG >> 11, color->fB >> 11);
		fDevice = *device;
		return true;
	}
	return false;
}

void D16_Opaque_Blitter::Blit(int y, int x, int count)
{
	UInt16*		dst = fDevice.GetAddr16(x, y);
	unsigned	color = fColor16;

	if ((UInt32)dst & 2) {
		*dst++ = color;
		count -= 1;
	}

	int	n = count >> 1;

	if (n) {
		UInt32	color2 = (color << 16) | color;

		for (int i = 0; i < n; i++)
			((UInt32*)dst)[i] = color2;
		dst += n << 1;
		count &= 1;
	}
	if (count)
		*dst = color;
}

void D16_Opaque_Blitter::BlitTile(int y, int x, int width, int height)
{
	UInt32		rowBytes = fDevice.fRowBytes;
	UInt16*		row = fDevice.GetAddr16(x, y);
	unsigned	color = fColor16;

	do {
		UInt16*	dst = row;
		int		count = width;

		if ((UInt32)dst & 2) {
			*dst++ = color;
			count -= 1;
		}

		int	n = count >> 1;

		if (n) {
			UInt32	color2 = (color << 16) | color;

			for (int i = 0; i < n; i++)
				((UInt32*)dst)[i] = color2;
			dst += n << 1;
			count &= 1;
		}
		if (count)
			*dst = color;
		row = (UInt16*)((char*)row + rowBytes);
	} while (--height);
}

void D16_Opaque_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
{
	unsigned		color = fColor16;
	const UInt8*	src = mask->fImage;

	if (clip == nil) {
		UInt16*	dst = fDevice.GetAddr16(mask->fBounds.fLeft, mask->fBounds.fTop);
		int		height = mask->fBounds.fBottom - mask->fBounds.fTop;
		int		rowBytes = mask->fRowBytes;

		while (height--) {
			UInt16*	d = dst;

			for (int i = 0; i < rowBytes; i++) {
				unsigned	bits = *src++;

				if (bits) {
					if (bits & 0x80) d[0] = color;
					if (bits & 0x40) d[1] = color;
					if (bits & 0x20) d[2] = color;
					if (bits & 0x10) d[3] = color;
					if (bits & 0x08) d[4] = color;
					if (bits & 0x04) d[5] = color;
					if (bits & 0x02) d[6] = color;
					if (bits & 0x01) d[7] = color;
				}
				d += 8;
			}
			dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
		}
	} else {
		hsIntRect	clipBounds;

		clip->GetRect(&clipBounds);

		int		maskLeft = mask->fBounds.fLeft;
		int		maskRight = mask->fBounds.fRight;
		int		width = maskRight - maskLeft;
		int		top = mask->fBounds.fTop;
		int		bottom = mask->fBounds.fBottom;

		if (top < clipBounds.fTop) {
			src += (clipBounds.fTop - top) * mask->fRowBytes;
			top = clipBounds.fTop;
		}
		if (bottom > clipBounds.fBottom)
			bottom = clipBounds.fBottom;

		UInt16*	dst = fDevice.GetAddr16(maskLeft, top);

		for (; top < bottom; top++) {
			Int32	left = maskLeft;
			Int32	right = maskRight;

			while (clip->ClipSpan(top, &left, &right)) {
				unsigned	stop = width;

				if (maskLeft + width > right)
					stop = right - maskLeft;

				unsigned		start = left - maskLeft;
				unsigned		startByte = start >> 3;
				const UInt8*	s = src + startByte;
				UInt16*			d = dst + (startByte << 3);
				unsigned		startMask = UInt8(0xFF >> (start & 7));
				unsigned		stopMask = UInt8(0xFF << (8 - (stop & 7)));
				unsigned		count = (stop >> 3) - startByte;
				unsigned		bits = *s++ & startMask;

				for (unsigned i = 0; i < count; i++) {
					if (bits) {
						if (bits & 0x80) d[0] = color;
						if (bits & 0x40) d[1] = color;
						if (bits & 0x20) d[2] = color;
						if (bits & 0x10) d[3] = color;
						if (bits & 0x08) d[4] = color;
						if (bits & 0x04) d[5] = color;
						if (bits & 0x02) d[6] = color;
						if (bits & 0x01) d[7] = color;
					}
					bits = *s++;
					d += 8;
				}
				bits &= stopMask;
				while (bits) {
					if (bits & 0x80)
						*d = color;
					bits = UInt8(bits << 1);
					d++;
				}

				if (right + 1 >= maskRight)
					break;
				left = right + 1;
				right = maskRight;
			}
			src += mask->fRowBytes;
			dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
		}
	}
}

/////////////////////////////////////////////////////////////////////////////

D16_Blend_Blitter::D16_Blend_Blitter(const hsGBitmap* device, const hsGColor* color) : hsGRasterBlitter(device)
{
	fColor = *color;
}

hsBool D16_Blend_Blitter::SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType)
{
	const hsGColor*	color = attr->GetColor();

	if (device->GetPixelSize() == 16 && attr->GetXferMode() == nil && attr->GetShader() == nil &&
		maskType != hsGMask::kA3D_MaskType &&
		(hsGColor::ColorValueToByte(color->fA) != 0xFF || maskType != hsGMask::kBW_MaskType)) {
		fColor = *color;
		fDevice = *device;
		return true;
	}
	return false;
}

void D16_Blend_Blitter::Blit(int y, int x, int count)
{
	UInt16*			dst = fDevice.GetAddr16(x, y);
	unsigned		scale = Alpha255To256(hsGColor::ColorValueToByte(fColor.fA));
	unsigned		r = fColor.fR >> 11;
	unsigned		g = fColor.fG >> 11;
	unsigned		b = fColor.fB >> 11;
	hsGAlphaByte*	aa = this->GetAlpha();

	if (aa) {
		do {
			unsigned	a = *aa++;

			if (a) {
				a = Alpha256_Multiply(a, scale);
				if (a) {
					a += 1;
					Blend16(dst, r, g, b, a);
				}
			}
			dst++;
		} while (--count);
	} else {
		unsigned	prevDst = *dst ^ 0xFFFF;	// not the first pixel
		UInt16		result = 0;

		do {
			unsigned	d = *dst;

			if (d != prevDst) {
				prevDst = d;
				result = SET_RGB_16(Alpha256_Blend(r, Get_Red_16(d), scale),
									Alpha256_Blend(g, Get_Green_16(d), scale),
									Alpha256_Blend(b, Get_Blue_16(d), scale));
			}
			*dst++ = result;
		} while (--count);
	}
}

void D16_Blend_Blitter::BlitTile(int y, int x, int width, int height)
{
	UInt16*		row = fDevice.GetAddr16(x, y);
	unsigned	scale = Alpha255To256(hsGColor::ColorValueToByte(fColor.fA));
	unsigned	r = fColor.fR >> 11;
	unsigned	g = fColor.fG >> 11;
	unsigned	b = fColor.fB >> 11;

	do {
		UInt16*		dst = row;
		unsigned	prevDst = *dst ^ 0xFFFF;
		UInt16		result = 0;
		int			count = width;

		do {
			unsigned	d = *dst;

			if (d != prevDst) {
				prevDst = d;
				result = SET_RGB_16(Alpha256_Blend(r, Get_Red_16(d), scale),
									Alpha256_Blend(g, Get_Green_16(d), scale),
									Alpha256_Blend(b, Get_Blue_16(d), scale));
			}
			*dst++ = result;
		} while (--count);
		row = (UInt16*)((char*)row + fDevice.fRowBytes);
	} while (--height);
}

#define BlendColor(p)	Blend16(p, fColor.fR >> 11, fColor.fG >> 11, fColor.fB >> 11, scale)

void D16_Blend_Blitter::DoBWMask(const hsGMask* mask, const hsScanRegion* clip)
{
	const UInt8*	src = mask->fImage;
	unsigned		scale = Alpha255To256(hsGColor::ColorValueToByte(fColor.fA));

	if (clip == nil) {
		UInt16*	dst = fDevice.GetAddr16(mask->fBounds.fLeft, mask->fBounds.fTop);
		int		height = mask->fBounds.fBottom - mask->fBounds.fTop;
		int		rowBytes = mask->fRowBytes;

		while (height--) {
			UInt16*			d = dst;
			const UInt8*	s = src;
			unsigned		bits = *s++;

			for (unsigned i = 0; i < rowBytes; i++) {
				if (bits) {
					if (bits & 0x80) BlendColor(&d[0]);
					if (bits & 0x40) BlendColor(&d[1]);
					if (bits & 0x20) BlendColor(&d[2]);
					if (bits & 0x10) BlendColor(&d[3]);
					if (bits & 0x08) BlendColor(&d[4]);
					if (bits & 0x04) BlendColor(&d[5]);
					if (bits & 0x02) BlendColor(&d[6]);
					if (bits & 0x01) BlendColor(&d[7]);
				}
				bits = *s++;
				d += 8;
			}
			src += rowBytes;
			dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
		}
	} else {
		hsIntRect	clipBounds;

		clip->GetRect(&clipBounds);

		int		maskLeft = mask->fBounds.fLeft;
		int		maskRight = mask->fBounds.fRight;
		int		width = maskRight - maskLeft;
		int		top = mask->fBounds.fTop;
		int		bottom = mask->fBounds.fBottom;

		if (top < clipBounds.fTop) {
			src += (clipBounds.fTop - top) * mask->fRowBytes;
			top = clipBounds.fTop;
		}
		if (bottom > clipBounds.fBottom)
			bottom = clipBounds.fBottom;

		UInt16*	dst = fDevice.GetAddr16(maskLeft, top);

		for (; top < bottom; top++) {
			Int32	left = maskLeft;
			Int32	right = maskRight;

			while (clip->ClipSpan(top, &left, &right)) {
				unsigned	stop = width;

				if (maskLeft + width > right)
					stop = right - maskLeft;

				unsigned		start = left - maskLeft;
				unsigned		startByte = start >> 3;
				const UInt8*	s = src + startByte;
				UInt16*			d = dst + (startByte << 3);
				unsigned		startMask = UInt8(0xFF >> (start & 7));
				unsigned		stopMask = UInt8(0xFF << (8 - (stop & 7)));
				unsigned		count = (stop >> 3) - startByte;
				unsigned		bits = *s++ & startMask;

				for (unsigned i = 0; i < count; i++) {
					if (bits) {
						if (bits & 0x80) BlendColor(&d[0]);
						if (bits & 0x40) BlendColor(&d[1]);
						if (bits & 0x20) BlendColor(&d[2]);
						if (bits & 0x10) BlendColor(&d[3]);
						if (bits & 0x08) BlendColor(&d[4]);
						if (bits & 0x04) BlendColor(&d[5]);
						if (bits & 0x02) BlendColor(&d[6]);
						if (bits & 0x01) BlendColor(&d[7]);
					}
					bits = *s++;
					d += 8;
				}
				bits &= stopMask;
				while (bits) {
					if (bits & 0x80)
						BlendColor(d);
					bits = UInt8(bits << 1);
					d++;
				}

				if (right + 1 >= maskRight)
					break;
				left = right + 1;
				right = maskRight;
			}
			src += mask->fRowBytes;
			dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
		}
	}
}

//	[component][coverage]: the component (5 bits) scaled by 1 - coverage/32
static UInt8	gScale5xInv5Table[32 * 32];
static UInt32	gGreenMask16 = 0x1F << 5;
static hsBool32	gScale5xInv5TableInited = false;

static void Build5xInv5Table(UInt8 table[])
{
	for (int i = 0; i < 32; i++)
		for (int j = 31; j >= 0; j--)
			table[(i << 5) | j] = (i * (32 - j)) >> 5;
}

void D16_Blend_Blitter::BlitLCDMask(const hsGMask* mask, const hsScanRegion* clip, int lcd)
{
	if (gScale5xInv5TableInited == false) {
		Build5xInv5Table(gScale5xInv5Table);
		gScale5xInv5TableInited = true;
	}

	const UInt8*	src = mask->fImage - (lcd - 2);

	if (clip == nil) {
		UInt16*	dst = fDevice.GetAddr16(mask->fBounds.fLeft, mask->fBounds.fTop);
		int		height = mask->fBounds.fBottom - mask->fBounds.fTop;
		int		width = mask->fBounds.fRight - mask->fBounds.fLeft;
		UInt32	rowBytes = mask->fRowBytes;

		while (height--) {
			UInt16*			d = dst;
			UInt16*			stop = dst + width;
			const UInt8*	s = src;
			UInt32			greenMask = gGreenMask16;

			while (d < stop) {
				unsigned	c = *d;
				unsigned	r = gScale5xInv5Table[((c >> 5) & greenMask) | *s++];
				unsigned	g = gScale5xInv5Table[(c & greenMask) | *s++];
				unsigned	b = gScale5xInv5Table[((c << 5) & greenMask) | *s++];

				*d++ = (r << 10) | (g << 5) | b;
			}
			src += rowBytes;
			dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
		}
	}
}

void D16_Blend_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
{
	if (mask->GetMaskType() == hsGMask::kBW_MaskType) {
		this->DoBWMask(mask, clip);
		return;
	}

	hsIntRect	bounds = mask->fBounds;

	if (clip) {
		hsIntRect	clipBounds;

		if (clip->GetRect(&clipBounds))
			clip = nil;
		if (!bounds.Intersect(&clipBounds))
			return;
	}

	unsigned		scale = Alpha255To256(hsGColor::ColorValueToByte(fColor.fA));
	unsigned		r = fColor.fR >> 11;
	unsigned		g = fColor.fG >> 11;
	unsigned		b = fColor.fB >> 11;
	UInt16*			dst = fDevice.GetAddr16(0, bounds.fTop);
	const UInt8*	src = mask->fImage + (bounds.fTop - mask->fBounds.fTop) * mask->fRowBytes
							+ (bounds.fLeft - mask->fBounds.fLeft);

	if (clip == nil) {
		int	width = bounds.fRight - bounds.fLeft;

		dst += bounds.fLeft;
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			UInt16*	d = dst;

			for (int i = 0; i < width; i++) {
				unsigned	a = src[i];

				if (a) {
					a = Alpha256_Multiply(a, scale);
					if (a) {
						a += 1;
						Blend16(d, r, g, b, a);
					}
				}
				d++;
			}
			src += mask->fRowBytes;
			dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
		}
	} else {
		src -= bounds.fLeft;
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			Int32	left = bounds.fLeft;
			Int32	right = bounds.fRight;

			while (clip->ClipSpan(y, &left, &right)) {
				const UInt8*	s = src + left;
				UInt16*			d = dst + left;
				int				count = right - left;

				for (int i = 0; i < count; i++) {
					unsigned	a = *s++;

					if (a) {
						a = Alpha256_Multiply(a, scale);
						if (a) {
							a += 1;
							Blend16(d, r, g, b, a);
						}
					}
					d++;
				}
				if (right + 1 >= bounds.fRight)
					break;
				left = right + 1;
				right = bounds.fRight;
			}
			src += mask->fRowBytes;
			dst = (UInt16*)((char*)dst + fDevice.fRowBytes);
		}
	}
}

/////////////////////////////////////////////////////////////////////////////

void D16_Shader_Blitter::Blit(int y, int x, int count)
{
	UInt16*			dst = fDevice.GetAddr16(0, y);
	hsGAlphaByte*	aa = this->GetAlpha();

	do {
		int	n = count;

		if (n > 32)
			n = 32;
		count -= n;
		if (fShader)
			fShader->ShadeSpan(y, x, n, fColors);
		fXferMode->ResolveColors555(n, fColors, dst + x, aa);
		x += n;
		if (aa)
			aa += n;
	} while (count > 0);
}

static void BlitShader16(const hsGBitmap* device, const hsIntRect* rect, const hsScanRegion* clip,
						 hsGShader* shader, hsGXferMode* xferMode)
{
	hsIntRect	bounds = *rect;

	if (clip) {
		hsIntRect	clipBounds;

		clip->GetRect(&clipBounds);
		if (!bounds.Intersect(&clipBounds))
			return;
	}

	int						width = bounds.fRight - bounds.fLeft;
	hsTempArray<hsColor32>	storage(width);
	hsColor32*				colors = storage;
	UInt16*					dst = device->GetAddr16(bounds.fLeft, bounds.fTop);

	if (clip == nil) {
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			shader->ShadeSpan(y, bounds.fLeft, width, colors);
			xferMode->ResolveColors555(width, colors, dst, nil);
			dst = (UInt16*)((char*)dst + device->fRowBytes);
		}
	} else {
		dst -= bounds.fLeft;
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			Int32	left = bounds.fLeft;
			Int32	right = bounds.fRight;

			while (clip->ClipSpan(y, &left, &right)) {
				int	count = right - left;

				shader->ShadeSpan(y, left, count, colors);
				xferMode->ResolveColors555(count, colors, dst + left, nil);
				if (right + 1 >= bounds.fRight)
					break;
				left = right + 1;
				right = bounds.fRight;
			}
			dst = (UInt16*)((char*)dst + device->fRowBytes);
		}
	}
}

void D16_Shader_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
{
	if (mask->GetMaskType() == hsGMask::kA3D_MaskType) {
		hsGEmbossShader	shader(mask, fShader, fColor);

		BlitShader16(&fDevice, &mask->fBounds, clip, &shader, fXferMode);
	} else
		this->hsGRasterBlitter::BlitMask(mask, clip);
}

hsGRasterBlitter* hsGRasterBlitter_ChooseMaskBlitter16(const hsGBitmap* device, hsGShader* shader,
						hsGXferMode* xferMode, const hsGColor* color, hsGMask::Type maskType)
{
	if (shader || xferMode || maskType == hsGMask::kA3D_MaskType)
		return new D16_Shader_Blitter(device, shader, xferMode, color, maskType);
	if (hsGColor::ColorValueToByte(color->fA) == 0xFF && maskType == hsGMask::kBW_MaskType)
		return new D16_Opaque_Blitter(device, color);
	return new D16_Blend_Blitter(device, color);
}
