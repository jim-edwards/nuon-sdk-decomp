// hsGEmboss: embosses an alpha bitmap. The alpha is copied into a larger
// layer, softened with repeated 3x3 kernels and a box blur, and each pixel's
// normal (from the blurred alpha's slopes) is lit by the record's light: the
// destination gets three planes, the alpha, the diffuse and the specular
// light, each scaled by the alpha.

#include "hsGEmboss.h"
#include "hsMemory.h"
#include "hsStream.h"

static inline void NormalizeVector(hsScalar& x, hsScalar& y, hsScalar& z)
{
	hsScalar	length2 = hsFixMul(x, x) + hsFixMul(y, y) + hsFixMul(z, z);

	if (length2 <= hsFixed1 / 1000)
	{	x = y = 0;
		z = hsFixed1;
	}
	else
	{	hsScalar	scale = hsFixDiv(hsFixed1, hsFixSqrt(length2));

		x = hsFixMul(x, scale);
		y = hsFixMul(y, scale);
		z = hsFixMul(z, scale);
	}
}

static inline hsScalar Pin(hsScalar value, hsScalar min, hsScalar max)
{
	return value < min ? min : value > max ? max : value;
}

void hsGEmbossRecord::Reset()
{
	fRadius = hsIntToFixed(4);
	fLight[0] = fLight[1] = -hsFixed1;
	fLight[2] = hsFixed1;
	fKd = 0x9999;
	fKs = hsFixed1;
	NormalizeVector(fLight[0], fLight[1], fLight[2]);
}

void hsGEmbossRecord::Normalize()
{
	if (fRadius < hsIntToFixed(4))
		fRadius = hsIntToFixed(4);
	NormalizeVector(fLight[0], fLight[1], fLight[2]);
	fKd = Pin(fKd, 0, hsFixed1);
	fKs = Pin(fKs, 0, hsFixed1);
}

void hsGEmbossRecord::Read(hsInputStream* stream)
{
	stream->ReadSwapScalar(6, &fRadius);
}

void hsGEmbossRecord::Write(hsOutputStream* stream)
{
	stream->WriteSwapScalar(6, &fRadius);
}

//	dst gets three planes: the alpha, then the diffuse and the specular
//	light, each scaled by the alpha. The normals come from the slopes of
//	blur, which is larger than dst by the same margin on each side.
//
static void PerformLighting(hsGBitmap* dst, const hsGBitmap* src, const hsGBitmap* blur,
							hsFixed kd, hsFixed ks, const hsFixed light[3])
{
	UInt32			planeSize = dst->fRowBytes * dst->fHeight;
	int				margin = (int)(blur->fWidth - dst->fWidth) >> 1;
	const UInt8*	blurRow = (const UInt8*)blur->fImage + margin * blur->fRowBytes + margin;
	hsFixed			ambient = hsFixed1 - kd;
	int				srcStep = src->GetPixelSize() == 32 ? 4 : 1;
	const UInt8*	srcRow = (const UInt8*)src->fImage;
	hsFixed			diffuse, specular;

	for (UInt32 y = 0; y < dst->fHeight; y++)
	{	UInt8*			alphaRow = (UInt8*)dst->fImage + y * dst->fRowBytes;
		UInt8*			diffuseRow = alphaRow + planeSize;
		UInt8*			specularRow = diffuseRow + planeSize;
		int				prevDx = 0x7FFF;
		int				prevDy = 0x7FFF;
		const UInt8*	s = srcRow;
		const UInt8*	b = blurRow;

		for (UInt32 x = 0; x < dst->fWidth; x++)
		{	unsigned	a = *s;

			s += srcStep;
			alphaRow[x] = a;
			if (a)
			{	int	c = b[0];
				int	dx = c - b[1];
				int	dy = c - b[blur->fRowBytes];

				if (dx != prevDx || dy != prevDy)
				{	prevDx = dx;
					prevDy = dy;

					hsFixed	nx = hsIntToFixed(dx);
					hsFixed	ny = hsIntToFixed(dy);
					hsFixed	nz = hsIntToFixed(32);

					NormalizeVector(nx, ny, nz);

					hsFixed	dot = hsFixMul(light[0], nx) + hsFixMul(light[1], ny) + hsFixMul(light[2], nz);

					if (dot < 0)
						diffuse = ambient;
					else
						diffuse = hsFixMul(kd, dot) + ambient;

					hsFixed	rz = 2 * hsFixMul(nz, dot) - light[2];

					if (rz <= 0)
						specular = 0;
					else if (rz >= hsFixed1)
						specular = ks;
					else
					{	specular = hsFixMul(rz, rz);
						specular = hsFixMul(specular, specular);
						specular = hsFixMul(specular, ks);
					}
				}
				diffuseRow[x] = diffuse * a >> 16;
				specularRow[x] = specular * a >> 16;
			}
			b++;
		}
		srcRow += src->fRowBytes;
		blurRow += blur->fRowBytes;
	}
}

//	Copies src's alpha into dst, which is margin pixels larger on each side.
//
static void InitAlphaLayer(const hsGBitmap* src, hsGBitmap* dst, int margin)
{
	UInt8*	d = (UInt8*)dst->fImage;

	HS_MEMCLR(d, dst->fRowBytes * dst->fHeight);
	d += dst->fRowBytes * margin + margin;

	for (UInt32 y = 0; y < src->fHeight; y++)
	{	if (src->GetPixelSize() == 32)
		{	const UInt32*	s = (const UInt32*)((const UInt8*)src->fImage + y * src->fRowBytes);

			for (UInt32 x = 0; x < src->fWidth; x++)
				d[x] = s[x] >> 24;
		}
		else
		{	const UInt8*	s = (const UInt8*)src->fImage + y * src->fRowBytes;

			for (UInt32 x = 0; x < src->fWidth; x++)
				d[x] = s[x];
		}
		d += dst->fRowBytes;
	}
}

//	A box blur, horizontally into a 16-bit layer and back vertically.
//
static void AdrianBlur(hsGBitmap* bm, int radius, int passes)
{
	hsGBitmap	tmp;
	int			w = bm->fWidth;
	int			h = bm->fHeight;

	if (radius >= hsMinimum(w, h))
	{	radius = hsMinimum(w, h) - 1;
		if (radius <= 1)
			return;
	}

	tmp.SetConfig(hsGBitmap::k555Config);
	tmp.fWidth = w;
	tmp.fHeight = h;
	tmp.fRowBytes = tmp.fWidth << 1;
	tmp.fImage = new UInt32[(tmp.ImageSize() + 3) >> 2];

	for (int pass = 0; pass < passes; pass++)
	{	int		diameter = (radius << 1) + 1;
		hsFixed	scale = hsFixed1 / (diameter * diameter);
		UInt8*	src = (UInt8*)bm->fImage;
		UInt16*	dst = (UInt16*)tmp.fImage;
		int		x, y;

		for (y = 0; y < h; y++)
		{	int		sum = 0;
			UInt16*	d = dst - radius;

			for (x = -radius; x < w; x++)
			{	if (x + radius < w)
					sum += src[x + radius];
				if (x >= 0)
					*d = sum;
				if (x - radius >= 0)
					sum -= src[x - radius];
				d++;
			}
			src += bm->fRowBytes;
			dst += w;
		}

		src = (UInt8*)bm->fImage;
		dst = (UInt16*)tmp.fImage;
		for (x = 0; x < w; x++)
		{	int				sum = 0;
			const UInt16*	lead = dst + x;
			const UInt16*	trail = lead;
			UInt8*			d = src + x;
			int				ahead = 0;
			int				behind = -(radius << 1);

			for (y = -radius; y < h; y++)
			{	if (ahead < h)
				{	sum += *lead;
					lead += w;
				}
				if (y >= 0)
				{	*d = (UInt32)(sum * scale) >> 16;
					d += bm->fRowBytes;
				}
				if (behind >= 0)
				{	sum -= *trail;
					trail += w;
				}
				ahead++;
				behind++;
			}
		}
	}
	delete[] (UInt32*)tmp.fImage;
}

//	Softens bm with the kernel 1 2 1 / 2 4 2 / 1 2 1 (over 16).
//
static void Apply3x3Kernel(hsGBitmap* bm)
{
	UInt32	rowPixels = bm->fRowBytes / (bm->GetPixelSize() >> 3);
	UInt8*	buffer = new UInt8[rowPixels * bm->fHeight];
	int		width = bm->fWidth;
	int		height = bm->fHeight;

	for (int y = 1; y < height - 1; y++)
	{	const UInt8*	top = (const UInt8*)bm->fImage + (y - 1) * rowPixels;
		const UInt8*	mid = top + rowPixels;
		const UInt8*	bot = mid + rowPixels;
		UInt8*			d = buffer + y * rowPixels + 1;
		unsigned		a = top[0], b = top[1];
		unsigned		dd = mid[0], e = mid[1];
		unsigned		g = bot[0], h = bot[1];

		top += 2;
		mid += 2;
		bot += 2;
		for (int x = 1; x < width - 1; x++)
		{	unsigned	c = *top++;
			unsigned	f = *mid++;
			unsigned	i = *bot++;

			*d++ = (a + c + g + i + ((b + dd + f + h) << 1) + (e << 2)) >> 4;
			a = b;
			b = c;
			dd = e;
			e = f;
			g = h;
			h = i;
		}
	}
	HS_MEMCPY(bm->fImage, buffer, bm->fRowBytes * bm->fHeight);
	delete[] buffer;
}

class AutoDeleteImage {
	UInt32*	fImage;
public:
	AutoDeleteImage(void* image) : fImage((UInt32*)image) {}
	~AutoDeleteImage() { delete[] fImage; }
};

void hsGEmbossRecord::EmbossAlpha(const hsGBitmap* src, hsGBitmap* dst)
{
	int	radius = hsFixedRound(fRadius);

	if (radius < 4)
		radius = 4;

	dst->SetConfig(hsGBitmap::kAlpha8Config);
	dst->fWidth = src->fWidth;
	dst->fHeight = src->fHeight;
	dst->fRowBytes = dst->fWidth;
	if (dst->fImage == nil)
		dst->fImage = new UInt32[(dst->ImageSize() * 3 + 3) >> 2];

	hsGBitmap	tmp;

	tmp.SetConfig(hsGBitmap::kAlpha8Config);
	tmp.fWidth = (UInt16)(src->fWidth + (radius << 1));
	tmp.fHeight = (UInt16)(src->fHeight + (radius << 1));
	tmp.fRowBytes = tmp.fWidth;
	UInt32*	image = new UInt32[(tmp.ImageSize() + 3) >> 2];

	tmp.fImage = image;

	AutoDeleteImage	storage(image);

	InitAlphaLayer(src, &tmp, radius);
	for (int i = 0; i < radius; i++)
		Apply3x3Kernel(&tmp);
	AdrianBlur(&tmp, 3, 1);

	hsScalar	light[3] = { fLight[0], fLight[1], fLight[2] };

	NormalizeVector(light[0], light[1], light[2]);
	PerformLighting(dst, src, &tmp, fKd, fKs, light);
}
