// hsGNuonBlitters8: the mask blitters for 8-bit (indexed) bitmaps on NUON.
// A bitmap may live in video memory, behind a NuonRaster; the blitters
// read each row into a buffer through FBAccess (by DMA, or straight from
// the bitmap's memory), change it there and write it back.

#include "hsGShaderBlitter.h"
#include "hsGBlitter_Internal.h"
#include "hsGAttribute.h"
#include "hsGColorTable.h"
#include "hsTemplates.h"
#include "NuonRasterBase.h"
#include "directDraw.h"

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

//	Reads and writes rows of a bitmap's pixels, by DMA when the bitmap is a
//	NuonRaster's.
//
class FBAccess {
	const hsGBitmap*	fBitmap;
	NuonRasterBase*		fRaster;
	void*				fTile;
	void*				fVidMem;
	int					fDmaFlags;
public:
			FBAccess(const hsGBitmap& bitmap);

	char*	read(int y, int x, int count, UInt8 buffer[]);
	void	write(int y, int x, int count, const UInt8 buffer[]);
	void	write(int y, int x, int count, UInt8 value);
};

FBAccess::FBAccess(const hsGBitmap& bitmap)
{
	fBitmap = &bitmap;
	fRaster = (NuonRasterBase*)bitmap.fNuonRasterP;
	if (fRaster) {
		fTile = fRaster->GetLocalRamAdr();
		fDmaFlags = fRaster->GetDisplayPixmapP()->dmaFlags;
		fVidMem = fRaster->GetDisplayPixmapP()->memP;
	}
}

char* FBAccess::read(int y, int x, int count, UInt8 buffer[])
{
	if (fRaster)
		return NUON_ReadVideoRowBytes(fTile, fDmaFlags, fVidMem, (long*)buffer, count, x, y);

	const UInt8*	src = (const UInt8*)fBitmap->fImage + y * fBitmap->fRowBytes + x;
	UInt8*			dst = buffer;
	int				n = count >> 3;

	while (--n >= 0) {
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
	}
	for (int i = 0; i < (count & 7); i++)
		*dst++ = *src++;
	return (char*)buffer;
}

void FBAccess::write(int y, int x, int count, const UInt8 buffer[])
{
	if (fRaster) {
		NUON_WriteVideoRowBytes(fTile, fDmaFlags, fVidMem, (unsigned char*)buffer, count, x, y);
		return;
	}

	UInt8*			dst = (UInt8*)fBitmap->fImage + y * fBitmap->fRowBytes + x;
	const UInt8*	src = buffer;
	int				n = count >> 3;

	while (--n >= 0) {
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
		*dst++ = *src++;
	}
	for (int i = 0; i < (count & 7); i++)
		*dst++ = *src++;
}

void FBAccess::write(int y, int x, int count, UInt8 value)
{
	if (fRaster) {
		NUON_WriteDirectRowBytes(fTile, fDmaFlags, fVidMem, value, count, x, y);
		return;
	}

	UInt8*	dst = (UInt8*)fBitmap->fImage + y * fBitmap->fRowBytes + x;
	UInt8*	stop = dst + count;
	UInt32	value16 = (value << 8) | value;
	UInt32	value32 = (value16 << 16) | value16;
	if (count > 8) {
		UInt32*	dst32 = (UInt32*)(((UInt32)dst + 3) & ~3);
		UInt32*	stop32 = (UInt32*)((UInt32)stop & ~3);

		while (dst < (UInt8*)dst32)
			*dst++ = value;
		while (dst32 < stop32)
			*dst32++ = value32;
		dst = (UInt8*)dst32;
	}
	while (dst < stop)
		*dst++ = value;
}

/////////////////////////////////////////////////////////////////////////////

//	A row buffer that grows as needed
class FBBuffer {
	UInt8*		fBuffer;
	UInt8		fStorage[32];
	UInt32		fSize;
public:
				FBBuffer()
				{
					fSize = sizeof(fStorage);
					fBuffer = fStorage;
				}
				~FBBuffer()
				{
					if (fBuffer != fStorage && fBuffer)
						delete[] fBuffer;
				}

	UInt8*		Get(UInt32 size)
				{
					if (size > fSize) {
						if (fBuffer != fStorage && fBuffer)
							delete[] fBuffer;
						fBuffer = new UInt8[size];
						fSize = size;
					}
					return fBuffer;
				}
};

class NUON8_Blitter : public hsGRasterBlitter {
protected:
	FBAccess	fFB;
	FBBuffer	fBuffer;
public:
				NUON8_Blitter(const hsGBitmap* device) : hsGRasterBlitter(device), fFB(*device) {}
};

class NUON8_Opaque_Blitter : public NUON8_Blitter {
	UInt8		fIndex;
public:
					NUON8_Opaque_Blitter(const hsGBitmap* device, const hsGColor* color, int colorIndex);

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitTile(int y, int x, int width, int height);
	virtual void	BlitMask(const hsGMask* mask, const hsScanRegion* clip);
	virtual hsBool	SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType);
};

class NUON8_Blend_Blitter : public NUON8_Blitter {
	hsColor32			fColor;
	UInt32				fPMColor;	// premultiplied
	hsGColorTableCache*	fCache;

	void			DoBWMask(const hsGMask* mask, const hsScanRegion* clip);
public:
					NUON8_Blend_Blitter(const hsGBitmap* device, const hsGColor* color);

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitTile(int y, int x, int width, int height);
	virtual void	BlitMask(const hsGMask* mask, const hsScanRegion* clip);
};

class NUON8_Shader_Blitter : public Shader_Blitter {
	FBAccess	fFB;
	FBBuffer	fBuffer;

	void		BlitShader8(const hsIntRect& rect, const hsScanRegion* clip, hsGShader& shader);
public:
				NUON8_Shader_Blitter(const hsGBitmap* device, hsGShader* shader, hsGXferMode* xferMode,
									 const hsGColor* color, hsGMask::Type maskType)
					: Shader_Blitter(device, shader, xferMode, color, maskType), fFB(*device) {}

	virtual void	Blit(int y, int x, int count);
	virtual void	BlitMask(const hsGMask* mask, const hsScanRegion* clip);
};

/////////////////////////////////////////////////////////////////////////////

NUON8_Opaque_Blitter::NUON8_Opaque_Blitter(const hsGBitmap* device, const hsGColor* color, int colorIndex)
	: NUON8_Blitter(device)
{
	if (colorIndex >= 0)
		fIndex = colorIndex;
	else
		fIndex = fDevice.GetColorTable()->ColorToIndex(color);
}

hsBool NUON8_Opaque_Blitter::SetContext(const hsGBitmap* device, const hsGAttribute* attr, hsGMask::Type maskType)
{
	const hsGColor*	color = attr->GetColor();

	if (device->GetPixelSize() == 8 &&
		(attr->GetColorIndex() >= 0 || hsGColor::ColorValueToByte(color->fA) == 0xFF) &&
		attr->GetXferMode() == nil && attr->GetShader() == nil && maskType == hsGMask::kBW_MaskType) {
		fDevice = *device;
		if (attr->GetColorIndex() >= 0)
			fIndex = attr->GetColorIndex();
		else
			fIndex = fDevice.GetColorTable()->ColorToIndex(color);
		return true;
	}
	return false;
}

void NUON8_Opaque_Blitter::Blit(int y, int x, int count)
{
	fFB.write(y, x, count, fIndex);
}

void NUON8_Opaque_Blitter::BlitTile(int y, int x, int width, int height)
{
	for (int stop = y + height; y < stop; y++)
		fFB.write(y, x, width, fIndex);
}

void NUON8_Opaque_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
{
	const UInt8*	src = mask->fImage;
	char			index = fIndex;
	int				width = mask->fBounds.fRight - mask->fBounds.fLeft;
	UInt8*			buffer = fBuffer.Get(width + 8);

	if (clip == nil) {
		int	left = mask->fBounds.fLeft;

		for (int y = mask->fBounds.fTop; y < mask->fBounds.fBottom; y++) {
			UInt8*			row = (UInt8*)fFB.read(y, left, width, buffer);
			UInt8*			d = row;
			const UInt8*	s = src;
			unsigned		bits = *s++;
			UInt8			color = index;

			for (unsigned i = 0; i < (width >> 3); i++) {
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
			while (bits) {
				if (bits & 0x80)
					*d = color;
				bits = UInt8(bits << 1);
				d++;
			}
			fFB.write(y, left, width, row);
		}
	} else {
		AlphaMask::Rgn::Recterator	iter(clip->rgn(), mask->fBounds);

		while (!iter.done()) {
			const hsIntRect&	r = iter.rect();
			int					maskLeft = mask->fBounds.fLeft;
			int					top = mask->fBounds.fTop;
			int					maskRight = mask->fBounds.fRight;
			const UInt8*		s0 = mask->fImage;
			int					bottom = mask->fBounds.fBottom;
			int					width = maskRight - maskLeft;

			if (top < r.fTop) {
				s0 += (r.fTop - top) * mask->fRowBytes;
				top = r.fTop;
			}
			if (bottom > r.fBottom)
				bottom = r.fBottom;

			unsigned	stop = width;

			if (maskLeft + width > r.fRight)
				stop = r.fRight - maskLeft;

			unsigned	start = r.fLeft - maskLeft;
			unsigned	startByte = start >> 3;
			unsigned	startMask = UInt8(0xFF >> (start & 7));
			UInt8		stopMask = 0xFF << (8 - (stop & 7));
			unsigned	count = stop >> 3;

			for (; top < bottom; top++) {
				UInt8*			row = (UInt8*)fFB.read(top, maskLeft, width, buffer);
				const UInt8*	s = s0 + startByte;
				UInt8*			d = row + (startByte << 3);
				unsigned		bits = *s++ & startMask;
				UInt8			color = index;

				for (unsigned i = 0; i < count - startByte; i++) {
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
				fFB.write(top, maskLeft, width, row);
				s0 += mask->fRowBytes;
			}
			iter.next();
		}
	}
}

/////////////////////////////////////////////////////////////////////////////

NUON8_Blend_Blitter::NUON8_Blend_Blitter(const hsGBitmap* device, const hsGColor* color) : NUON8_Blitter(device)
{
	fColor.SetARGB(color->fA >> 8, color->fR >> 8, color->fG >> 8, color->fB >> 8);

	unsigned	scale = Alpha255To256(fColor.a);

	fPMColor = SET_ARGB_32(fColor.a, Alpha256_Multiply(fColor.r, scale),
						   Alpha256_Multiply(fColor.g, scale), Alpha256_Multiply(fColor.b, scale));
	fCache = device->GetColorTable()->GetCache();
}

//	Blend the color toward table entry dst by scale/256
#define BlendIndex(result, dst, color, scale, cache)								\
	{	unsigned	r = (dst).r;													\
		unsigned	g = (dst).g;													\
		unsigned	b = (dst).b;													\
																				\
		result = (cache)->ColorToIndex((UInt8)(r + (((color).r - r) * (scale) >> 8)),	\
									   (UInt8)(g + (((color).g - g) * (scale) >> 8)),	\
									   (UInt8)(b + (((color).b - b) * (scale) >> 8)));	\
	}

static void AntiBlendSpan8(UInt8 dst[], hsGColorTable* ctable, hsGColorTableCache* cache, int count,
						   hsColor32 color, const UInt8 alpha[])
{
	const hsColor32*	colors = ctable->PeekColors();
	unsigned			scale = Alpha255To256(color.a);
	unsigned			prevDst = 0;
	unsigned			prevAlpha = (unsigned)-1;
	unsigned			index = 0;
	int					i;

	if (scale == 256) {
		unsigned	opaqueIndex = cache->ColorToIndex(color.r, color.g, color.b);

		for (i = 0; i < count; i++) {
			unsigned	a = alpha[i];

			if (a == 255)
				dst[i] = opaqueIndex;
			else if (a) {
				if (a != prevAlpha || dst[i] != prevDst) {
					prevDst = dst[i];
					prevAlpha = a;
					BlendIndex(index, colors[prevDst], color, a + 1, cache);
				}
				dst[i] = index;
			}
		}
	} else {
		for (i = 0; i < count; i++) {
			unsigned	a = alpha[i];

			if (a) {
				if (a != prevAlpha || dst[i] != prevDst) {
					prevDst = dst[i];
					prevAlpha = a;
					BlendIndex(index, colors[prevDst], color, Alpha256_Multiply(a + 1, scale), cache);
				}
				dst[i] = index;
			}
		}
	}
}

void NUON8_Blend_Blitter::Blit(int y, int x, int count)
{
	hsGColorTable*	ctable = fDevice.GetColorTable();
	UInt8*			buffer = fBuffer.Get(count + 8);
	hsGAlphaByte*	aa = this->GetAlpha();
	char*			row = fFB.read(y, x, count, buffer);

	if (aa)
		AntiBlendSpan8((UInt8*)row, ctable, fCache, count, fColor, aa);
	else {
		UInt32				color = fPMColor;
		int					invA = 256 - Get_Alpha_32(color);
		const hsColor32*	colors = ctable->PeekColors();
		hsGColorTableCache*	cache = fCache;
		UInt32				FF00FF = gFF00FF;
		UInt32				FF00FF00 = ~FF00FF;
		unsigned			prevDst = (unsigned)-1;
		unsigned			index = 0;

		for (int i = 0; i < count; i++) {
			char	d = row[i];

			if ((UInt8)d != prevDst) {
				prevDst = (UInt8)d;
				index = cache->ColorToIndex(Blend32(color, *(UInt32*)&colors[prevDst], invA, FF00FF, FF00FF00));
			}
			row[i] = index;
		}
	}
	fFB.write(y, x, count, (UInt8*)row);
}

void NUON8_Blend_Blitter::BlitTile(int y, int x, int width, int height)
{
	hsGColorTable*	ctable = fDevice.GetColorTable();
	UInt8*			buffer = fBuffer.Get(width + 8);

	for (int stop = y + height; y < stop; y++) {
		char*				row = fFB.read(y, x, width, buffer);
		UInt32				color = fPMColor;
		int					invA = 256 - Get_Alpha_32(color);
		const hsColor32*	colors = ctable->PeekColors();
		hsGColorTableCache*	cache = fCache;
		UInt32				FF00FF = gFF00FF;
		UInt32				FF00FF00 = ~FF00FF;
		unsigned			prevDst = (unsigned)-1;
		unsigned			index = 0;

		for (int i = 0; i < width; i++) {
			unsigned	d = (UInt8)row[i];

			if (d != prevDst) {
				prevDst = d;
				index = cache->ColorToIndex(Blend32(color, *(UInt32*)&colors[d], invA, FF00FF, FF00FF00));
			}
			row[i] = index;
		}
		fFB.write(y, x, width, (UInt8*)row);
	}
}

//	The same blend as a function: DoBWMask comes out closer to the original
//	this way, AntiBlendSpan8 with the macro
static inline UInt8 BlendToIndex(const hsColor32& dst, hsColor32 color, unsigned scale, const hsGColorTableCache* cache)
{
	unsigned	r = dst.r;
	unsigned	g = dst.g;
	unsigned	b = dst.b;

	return cache->ColorToIndex((UInt8)(r + ((color.r - r) * scale >> 8)),
							   (UInt8)(g + ((color.g - g) * scale >> 8)),
							   (UInt8)(b + ((color.b - b) * scale >> 8)));
}

#define BlendColor(p)	*(p) = BlendToIndex(ctable->IndexToColor(*(p)), color, scale, cache)

void NUON8_Blend_Blitter::DoBWMask(const hsGMask* mask, const hsScanRegion* clip)
{
	const hsColor32*	colorPtr = &fColor;
	hsGColorTable*		ctable = fDevice.GetColorTable();
	hsGColorTableCache*	cache = ctable->GetCache();
	int					left = mask->fBounds.fLeft;
	const UInt8*		src = mask->fImage;
	int					width = mask->fBounds.fRight - left;
	int					top = mask->fBounds.fTop;
	int					bottom = mask->fBounds.fBottom;
	unsigned			scale = Alpha255To256(colorPtr->a);
	UInt8*				buffer = fBuffer.Get(width + 8);
	UInt8*				row = nil;

	if (clip == nil) {
		for (; top < bottom; top++) {
			row = (UInt8*)fFB.read(top, left, width, buffer);

			UInt8*			d = row;
			const UInt8*	s = src;
			unsigned		bits = *s++;
			hsColor32		color = *colorPtr;

			for (unsigned i = 0; i < (width >> 3); i++) {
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
			fFB.write(top, left, width, row);
			src += mask->fRowBytes;
		}
	} else {
		hsIntRect	clipBounds;

		clip->GetRect(&clipBounds);

		int		maskLeft = left;
		int		maskRight = mask->fBounds.fRight;

		if (top < clipBounds.fTop) {
			src += (clipBounds.fTop - top) * mask->fRowBytes;
			top = clipBounds.fTop;
		}
		if (bottom > clipBounds.fBottom)
			bottom = clipBounds.fBottom;

		for (; top < bottom; top++) {
			hsBool	first = true;
			Int32	spanLeft = maskLeft;
			Int32	spanRight = maskRight;

			while (clip->ClipSpan(top, &spanLeft, &spanRight)) {
				unsigned	stop = width;

				if (maskLeft + width > spanRight)
					stop = spanRight - maskLeft;

				unsigned		start = spanLeft - maskLeft;
				unsigned		startByte = start >> 3;
				unsigned		startMask = UInt8(0xFF >> (start & 7));
				unsigned		stopMask = UInt8(0xFF << (8 - (stop & 7)));
				unsigned		count = stop >> 3;

				if (first) {
					row = (UInt8*)fFB.read(top, maskLeft, width, buffer);
					first = false;
				}

				const UInt8*	s = src + startByte;
				UInt8*			d = row + (startByte << 3);
				unsigned		bits = *s++ & startMask;
				hsColor32		color = *colorPtr;

				for (unsigned i = 0; i < count - startByte; i++) {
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

				if (spanRight + 1 >= maskRight)
					break;
				spanLeft = spanRight + 1;
				spanRight = maskRight;
			}
			if (first == false)
				fFB.write(top, maskLeft, width, row);
			src += mask->fRowBytes;
		}
	}
}

void NUON8_Blend_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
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

	hsGColorTable*		ctable = fDevice.GetColorTable();
	hsGColorTableCache*	cache = ctable->GetCache();
	int					left = bounds.fLeft;
	int					width = bounds.fRight - left;
	UInt8*				buffer = fBuffer.Get(width + 8);
	const UInt8*		src = mask->fImage + (bounds.fTop - mask->fBounds.fTop) * mask->fRowBytes
							+ (bounds.fLeft - mask->fBounds.fLeft);
	UInt8*				row = nil;

	if (clip == nil) {
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			row = (UInt8*)fFB.read(y, left, width, buffer);
			AntiBlendSpan8(row, ctable, cache, width, fColor, src);
			fFB.write(y, left, width, row);
			src += mask->fRowBytes;
		}
	} else {
		src -= left;
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			hsBool	first = true;
			Int32	spanLeft = left;
			Int32	spanRight = bounds.fRight;

			while (clip->ClipSpan(y, &spanLeft, &spanRight)) {
				if (first) {
					row = (UInt8*)fFB.read(y, left, width, buffer);
					first = false;
				}
				AntiBlendSpan8(row + spanLeft - left, ctable, cache, spanRight - spanLeft, fColor, src + spanLeft);
				if (spanRight + 1 >= bounds.fRight)
					break;
				spanLeft = spanRight + 1;
				spanRight = bounds.fRight;
			}
			if (first == false)
				fFB.write(y, left, width, row);
			src += mask->fRowBytes;
		}
	}
}

/////////////////////////////////////////////////////////////////////////////

void NUON8_Shader_Blitter::Blit(int y, int x, int count)
{
	hsGColorTable*	ctable = fDevice.GetColorTable();
	hsGAlphaByte*	aa = this->GetAlpha();
	UInt8*			buffer = fBuffer.Get(40);

	do {
		int	n = count;

		if (n > 32)
			n = 32;
		count -= n;
		if (fShader)
			fShader->ShadeSpan(y, x, n, fColors);

		UInt8*	row = (UInt8*)fFB.read(y, x, n, buffer);

		fXferMode->ResolveColors8(n, fColors, row, ctable, aa);
		fFB.write(y, x, n, row);
		x += n;
		if (aa)
			aa += n;
	} while (count > 0);
}

void NUON8_Shader_Blitter::BlitShader8(const hsIntRect& rect, const hsScanRegion* clip, hsGShader& shader)
{
	hsIntRect	bounds = rect;

	if (clip) {
		hsIntRect	clipBounds;

		clip->GetRect(&clipBounds);
		if (!bounds.Intersect(&clipBounds))
			return;
	}

	hsGColorTable*			ctable = fDevice.GetColorTable();
	int						width = bounds.fRight - bounds.fLeft;
	hsTempArray<hsColor32>	storage(width);
	hsColor32*				colors = storage;
	UInt8*					buffer = fBuffer.Get(width + 8);

	if (clip == nil) {
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			shader.ShadeSpan(y, bounds.fLeft, width, colors);

			UInt8*	row = (UInt8*)fFB.read(y, bounds.fLeft, width, buffer);

			fXferMode->ResolveColors8(width, colors, row, ctable, nil);
			fFB.write(y, bounds.fLeft, width, row);
		}
	} else {
		for (int y = bounds.fTop; y < bounds.fBottom; y++) {
			Int32	left = bounds.fLeft;
			Int32	right = bounds.fRight;

			while (clip->ClipSpan(y, &left, &right)) {
				int	count = right - left;

				shader.ShadeSpan(y, left, count, colors);

				UInt8*	row = (UInt8*)fFB.read(y, left, count, buffer);

				fXferMode->ResolveColors8(count, colors, row, ctable, nil);
				fFB.write(y, left, count, row);
				if (right + 1 >= bounds.fRight)
					break;
				left = right + 1;
				right = bounds.fRight;
			}
		}
	}
}

void NUON8_Shader_Blitter::BlitMask(const hsGMask* mask, const hsScanRegion* clip)
{
	if (mask->GetMaskType() == hsGMask::kA3D_MaskType) {
		hsGEmbossShader	shader(mask, fShader, fColor);

		this->BlitShader8(mask->fBounds, clip, shader);
	} else
		this->hsGRasterBlitter::BlitMask(mask, clip);
}

hsGRasterBlitter* hsGRasterBlitter_ChooseMaskBlitter8(const hsGBitmap* device, hsGShader* shader,
						hsGXferMode* xferMode, const hsGColor* color, int colorIndex, hsGMask::Type maskType)
{
	hsGColor	indexColor;

	if (colorIndex >= 0 && maskType != hsGMask::kBW_MaskType) {
		hsColor32	c = device->GetColorTable()->IndexToColor(colorIndex);

		c.a = 0xFF;
		indexColor.Set(&c);
		color = &indexColor;
		colorIndex = -1;
	}
	if (shader || xferMode || maskType == hsGMask::kA3D_MaskType)
		return new NUON8_Shader_Blitter(device, shader, xferMode, color, maskType);
	if ((colorIndex >= 0 || hsGColor::ColorValueToByte(color->fA) == 0xFF) && maskType == hsGMask::kBW_MaskType)
		return new NUON8_Opaque_Blitter(device, color, colorIndex);
	return new NUON8_Blend_Blitter(device, color);
}
