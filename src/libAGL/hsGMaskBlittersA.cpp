// hsGMaskBlittersA: the blitters that draw onto alpha-only bitmaps
// (kAlpha8Config), each pixel the coverage of what has been drawn there.
// An opaque color sets the alpha to 0xFF, a translucent one blends its
// alpha over the device's, and a shader or a transfer mode goes through
// the transfer mode's ResolveAlpha.

#include "HSScan_Region.h"
#include "hsGMaskBlittersA.h"
#include "hsGAttribute.h"
#include "hsGAlphaComposit.h"

DA_SrcOver_Opaque_Blitter::DA_SrcOver_Opaque_Blitter(const hsGBitmap* device, const hsGColor* color)
	: hsGRasterBlitter(device)
{
}

hsGBitmap* DA_SrcOver_Opaque_Blitter::JustAnOpaqueColor(UInt32* colorPtr)
{
	*colorPtr = 0xFF;
	return &fDevice;
}

hsBool DA_SrcOver_Opaque_Blitter::SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType)
{
	if (device->GetConfig() == hsGBitmap::kAlpha8Config && maskType == hsGMask::kBW_MaskType &&
		hsGColor::ColorValueToByte(attr->GetColor()->fA) == 0xFF &&
		attr->GetXferMode() == nil && attr->GetShader() == nil) {
		fDevice = *device;
		return true;
	}
	return false;
}

void DA_SrcOver_Opaque_Blitter::Blit(int y, int x, int count)
{
	UInt8*	dst = fDevice.GetAddr8(x, y);
	UInt8	alpha = 0xFF;
	int		n;

	for (n = count >> 3; --n >= 0;) {
		*dst++ = alpha;
		*dst++ = alpha;
		*dst++ = alpha;
		*dst++ = alpha;
		*dst++ = alpha;
		*dst++ = alpha;
		*dst++ = alpha;
		*dst++ = alpha;
	}
	count &= 7;
	for (n = 0; n < count; n++)
		*dst++ = alpha;
}

void DA_SrcOver_Opaque_Blitter::BlitTile(int y, int x, int width, int height)
{
	UInt32	rowBytes = fDevice.fRowBytes;
	UInt8*	row = fDevice.GetAddr8(x, y);

	do {
		UInt8*	dst = row;
		UInt8	alpha = 0xFF;
		int		n;

		for (n = width >> 3; --n >= 0;) {
			*dst++ = alpha;
			*dst++ = alpha;
			*dst++ = alpha;
			*dst++ = alpha;
			*dst++ = alpha;
			*dst++ = alpha;
			*dst++ = alpha;
			*dst++ = alpha;
		}
		int	rem = width & 7;

		for (n = 0; n < rem; n++)
			*dst++ = alpha;
		row += rowBytes;
	} while (--height);
}

void DA_SrcOver_Opaque_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
{
	const UInt8*	src = mask->fImage;

	if (clip == nil) {
		UInt8*	dst = fDevice.GetAddr8(mask->fBounds.fLeft, mask->fBounds.fTop);
		int		height = mask->fBounds.fBottom - mask->fBounds.fTop;
		int		rowBytes = mask->fRowBytes;

		while (height--) {
			UInt8*	d = dst;

			for (int i = 0; i < rowBytes; i++) {
				unsigned	bits = *src++;

				if (bits) {
					if (bits & 0x80) d[0] = 0xFF;
					if (bits & 0x40) d[1] = 0xFF;
					if (bits & 0x20) d[2] = 0xFF;
					if (bits & 0x10) d[3] = 0xFF;
					if (bits & 0x08) d[4] = 0xFF;
					if (bits & 0x04) d[5] = 0xFF;
					if (bits & 0x02) d[6] = 0xFF;
					if (bits & 0x01) d[7] = 0xFF;
				}
				d += 8;
			}
			dst += fDevice.fRowBytes;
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

		UInt8*	dst = fDevice.GetAddr8(maskLeft, top);

		for (; top < bottom; top++) {
			Int32	left = maskLeft;
			Int32	right = maskRight;

			while (clip->ClipSpan(top, &left, &right)) {
				UInt8		alpha = 0xFF;
				unsigned	stop = width;

				if (maskLeft + width > right)
					stop = right - maskLeft;

				unsigned		start = left - maskLeft;
				unsigned		startByte = start >> 3;
				const UInt8*	s = src + startByte;
				UInt8*			d = dst + (startByte << 3);
				unsigned		startMask = UInt8(0xFF >> (start & 7));
				unsigned		stopMask = UInt8(0xFF << (8 - (stop & 7)));
				unsigned		count = (stop >> 3) - startByte;
				unsigned		bits = *s++ & startMask;

				for (unsigned i = 0; i < count; i++) {
					if (bits) {
						if (bits & 0x80) d[0] = alpha;
						if (bits & 0x40) d[1] = alpha;
						if (bits & 0x20) d[2] = alpha;
						if (bits & 0x10) d[3] = alpha;
						if (bits & 0x08) d[4] = alpha;
						if (bits & 0x04) d[5] = alpha;
						if (bits & 0x02) d[6] = alpha;
						if (bits & 0x01) d[7] = alpha;
					}
					bits = *s++;
					d += 8;
				}
				bits &= stopMask;
				while (bits) {
					if (bits & 0x80)
						*d = alpha;
					bits = UInt8(bits << 1);
					d++;
				}

				if (right + 1 >= maskRight)
					break;
				left = right + 1;
				right = maskRight;
			}
			src += mask->fRowBytes;
			dst += fDevice.fRowBytes;
		}
	}
}

/////////////////////////////////////////////////////////////////////////////

//	A row of the color's alpha over the device's
static inline void BlendRow(UInt8 dst[], int count, UInt8 alpha)
{
	int	scale = 256 - alpha;

	for (int i = 0; i < count; i++)
		dst[i] = alpha + ((dst[i] * scale) >> 8);
}

DA_SrcOver_Blitter::DA_SrcOver_Blitter(const hsGBitmap* device, const hsGColor* color)
	: hsGRasterBlitter(device)
{
	fAlpha = hsGColor::ColorValueToByte(color->fA);
}

hsBool DA_SrcOver_Blitter::SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType)
{
	const hsGColor*	color = attr->GetColor();

	if (device->GetConfig() == hsGBitmap::kAlpha8Config &&
		attr->GetXferMode() == nil && attr->GetShader() == nil &&
		(hsGColor::ColorValueToByte(color->fA) != 0xFF || maskType != hsGMask::kBW_MaskType)) {
		fAlpha = hsGColor::ColorValueToByte(color->fA);
		fDevice = *device;
		return true;
	}
	return false;
}

void DA_SrcOver_Blitter::Blit(int y, int x, int count)
{
	UInt8*			dst = fDevice.GetAddr8(x, y);
	hsGAlphaByte*	aa = this->GetAlpha();

	if (aa) {
		unsigned	alpha = fAlpha;

		for (int i = 0; i < count; i++) {
			unsigned	d = dst[i];

			dst[i] = d + (((alpha - d) * (aa[i] + 1)) >> 8);
		}
	} else
		BlendRow(dst, count, fAlpha);
}

void DA_SrcOver_Blitter::BlitTile(int y, int x, int width, int height)
{
	UInt32		rowBytes = fDevice.fRowBytes;
	UInt8*		dst = fDevice.GetAddr8(x, y);
	unsigned	alpha = fAlpha;

	do {
		BlendRow(dst, width, alpha);
		dst += rowBytes;
	} while (--height);
}

#define BlendAlpha(p)	{ unsigned v = *(p); *(p) = v + (((alpha - v) * scale) >> 8); }

void DA_SrcOver_Blitter::DoBWMask(const hsGMask* mask, const hsScanRegion* clip)
{
	const UInt8*	src = mask->fImage;
	unsigned		scale = fAlpha + 1;

	if (clip == nil) {
		UInt8*	dst = fDevice.GetAddr8(mask->fBounds.fLeft, mask->fBounds.fTop);
		int		height = mask->fBounds.fBottom - mask->fBounds.fTop;
		int		rowBytes = mask->fRowBytes;

		while (height--) {
			unsigned		alpha = fAlpha;
			UInt8*			d = dst;
			const UInt8*	s = src;
			unsigned		bits = *s++;

			for (unsigned i = 0; i < rowBytes; i++) {
				if (bits) {
					if (bits & 0x80) BlendAlpha(&d[0]);
					if (bits & 0x40) BlendAlpha(&d[1]);
					if (bits & 0x20) BlendAlpha(&d[2]);
					if (bits & 0x10) BlendAlpha(&d[3]);
					if (bits & 0x08) BlendAlpha(&d[4]);
					if (bits & 0x04) BlendAlpha(&d[5]);
					if (bits & 0x02) BlendAlpha(&d[6]);
					if (bits & 0x01) BlendAlpha(&d[7]);
				}
				bits = *s++;
				d += 8;
			}
			src += rowBytes;
			dst += fDevice.fRowBytes;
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

		UInt8*	dst = fDevice.GetAddr8(maskLeft, top);

		for (; top < bottom; top++) {
			Int32	left = maskLeft;
			Int32	right = maskRight;

			while (clip->ClipSpan(top, &left, &right)) {
				unsigned	alpha = fAlpha;
				unsigned	stop = width;

				if (maskLeft + width > right)
					stop = right - maskLeft;

				unsigned		start = left - maskLeft;
				unsigned		startByte = start >> 3;
				const UInt8*	s = src + startByte;
				UInt8*			d = dst + (startByte << 3);
				unsigned		startMask = UInt8(0xFF >> (start & 7));
				unsigned		stopMask = UInt8(0xFF << (8 - (stop & 7)));
				unsigned		count = (stop >> 3) - startByte;
				unsigned		bits = *s++ & startMask;

				for (unsigned i = 0; i < count; i++) {
					if (bits) {
						if (bits & 0x80) BlendAlpha(&d[0]);
						if (bits & 0x40) BlendAlpha(&d[1]);
						if (bits & 0x20) BlendAlpha(&d[2]);
						if (bits & 0x10) BlendAlpha(&d[3]);
						if (bits & 0x08) BlendAlpha(&d[4]);
						if (bits & 0x04) BlendAlpha(&d[5]);
						if (bits & 0x02) BlendAlpha(&d[6]);
						if (bits & 0x01) BlendAlpha(&d[7]);
					}
					bits = *s++;
					d += 8;
				}
				bits &= stopMask;
				while (bits) {
					if (bits & 0x80)
						BlendAlpha(d);
					bits = UInt8(bits << 1);
					d++;
				}

				if (right + 1 >= maskRight)
					break;
				left = right + 1;
				right = maskRight;
			}
			src += mask->fRowBytes;
			dst += fDevice.fRowBytes;
		}
	}
}

void DA_SrcOver_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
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

	unsigned		alpha = fAlpha;
	UInt8*			dst = fDevice.GetAddr8(0, bounds.fTop);
	const UInt8*	src = mask->fImage + (bounds.fTop - mask->fBounds.fTop) * mask->fRowBytes
							+ (bounds.fLeft - mask->fBounds.fLeft);

	if (clip == nil) {
		int	width = bounds.fRight - bounds.fLeft;

		dst += bounds.fLeft;
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			for (int i = 0; i < width; i++) {
				unsigned	d = dst[i];

				dst[i] = d + (((alpha - d) * (src[i] + 1)) >> 8);
			}
			src += mask->fRowBytes;
			dst += fDevice.fRowBytes;
		}
	} else {
		src -= bounds.fLeft;
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			Int32	left = bounds.fLeft;
			Int32	right = bounds.fRight;

			while (clip->ClipSpan(y, &left, &right)) {
				const UInt8*	s = src + left;
				UInt8*			d = dst + left;
				int				count = right - left;

				for (int i = 0; i < count; i++) {
					unsigned	da = d[i];

					d[i] = da + (((alpha - da) * (s[i] + 1)) >> 8);
				}
				if (right + 1 >= bounds.fRight)
					break;
				left = right + 1;
				right = bounds.fRight;
			}
			src += mask->fRowBytes;
			dst += fDevice.fRowBytes;
		}
	}
}

/////////////////////////////////////////////////////////////////////////////

DA_Shader_Blitter::DA_Shader_Blitter(const hsGBitmap* device, hsGShader* shader, hsGXferMode* xferMode,
									 const hsGColor* color, hsGMask::Type maskType)
	: hsGRasterBlitter(device)
{
	hsBool	opaque;

	fMaskType = maskType;
	fShader = shader;
	if (shader == nil) {
		UInt8	alpha = hsGColor::ColorValueToByte(color->fA);

		for (int i = 0; i < 32; i++)
			fAlphas[i] = alpha;
		opaque = alpha == 0xFF;
	} else {
		shader->Ref();
		opaque = shader->IsOpaque();
	}
	if (maskType == hsGMask::kA3D_MaskType)
		opaque = false;

	fXferMode = xferMode;
	if (xferMode == nil)
		fXferMode = hsGAlphaComposit::ChooseXferMode(device, !opaque ? hsGAlphaComposit::kSrcOver : hsGAlphaComposit::kSrc);
	else {
		xferMode->SetFlags(opaque ? hsGXferMode::kSrcIsOpaque : 0);
		fXferMode->Ref();
	}
}

DA_Shader_Blitter::~DA_Shader_Blitter()
{
	if (fShader)
		fShader->UnRef();
	fXferMode->UnRef();
}

void DA_Shader_Blitter::Blit(int y, int x, int count)
{
	UInt8*			dst = fDevice.GetAddr8(0, y);
	hsGAlphaByte*	aa = this->GetAlpha();

	do {
		int	n = count;

		if (n > 32)
			n = 32;
		count -= n;
		if (fShader)
			fShader->ShadeSpanAlpha(y, x, n, fAlphas);
		fXferMode->ResolveAlpha(n, fAlphas, dst + x, aa);
		x += n;
		if (aa)
			aa += n;
	} while (count > 0);
}

/////////////////////////////////////////////////////////////////////////////

hsGRasterBlitter* hsGRasterBlitter_ChooseMaskBlitterA(const hsGBitmap* device, hsGShader* shader,
						hsGXferMode* xferMode, const hsGColor* color, hsGMask::Type maskType)
{
	if (shader || xferMode)
		return new DA_Shader_Blitter(device, shader, xferMode, color, maskType);
	if (hsGColor::ColorValueToByte(color->fA) == 0xFF && maskType == hsGMask::kBW_MaskType)
		return new DA_SrcOver_Opaque_Blitter(device, color);
	return new DA_SrcOver_Blitter(device, color);
}
