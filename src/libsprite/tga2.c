/* tga2: draws a colour-mapped, run-length encoded Targa image into a
   bitmap with _DMABiLinear, converting its palette to the bitmap's
   pixels (YCrCb and alpha at 32 bits, packed YCrCb at 16 bits, or the
   palette indexes themselves at 8 bits). Palette entries of the
   transparent colour (tColor, RGB in its top three bytes) become
   transparent black. */

#include <nuon/dma.h>

typedef unsigned char uchar;
typedef unsigned short ushort;

#define MAX(a, b)	((a) > (b) ? (a) : (b))
#define MIN(a, b)	((a) < (b) ? (a) : (b))
#define CLAMP(lo, hi, x)	MAX((lo), MIN((hi), (x)))

static unsigned long tColor = 0xff00ff00;

static unsigned long
My_YCCAFromRGBA(uchar r, uchar g, uchar b, uchar a)
{
	double rf, gf, bf, y, cr, cb;
	int yi, cri, cbi;

	if (r == (tColor >> 24) && g == ((tColor >> 16) & 0xff)
	    && b == ((tColor >> 8) & 0xff))
		return 0x10808000;
	rf = (double) r / 255.0;
	gf = (double) g / 255.0;
	bf = (double) b / 255.0;
	y = CLAMP(0.0, 1.0, 0.299 * rf + 0.587 * gf + 0.114 * bf);
	cr = CLAMP(-0.5, 0.5, 0.500 * rf - 0.419 * gf - 0.081 * bf);
	cb = CLAMP(-0.5, 0.5, -0.169 * rf - 0.331 * gf + 0.500 * bf);
	yi = 16 + (int) (y * 219.0 + 0.5);
	cri = 128 + (int) (cr * 224.0 + 0.5);
	cbi = 128 + (int) (cb * 224.0 + 0.5);
	return (yi << 24) | (cri << 16) | (cbi << 8) | a;
}

static unsigned long
YCC16FromRGB(uchar r, uchar g, uchar b)
{
	double rf, gf, bf, y, cr, cb;
	int yi, cri, cbi;

	rf = (double) r / 255.0;
	gf = (double) g / 255.0;
	bf = (double) b / 255.0;
	y = CLAMP(0.0, 1.0, 0.299 * rf + 0.587 * gf + 0.114 * bf);
	cr = CLAMP(-0.5, 0.5, 0.500 * rf - 0.419 * gf - 0.081 * bf);
	cb = CLAMP(-0.5, 0.5, -0.169 * rf - 0.331 * gf + 0.500 * bf);
	yi = (16 + (int) (y * 219.0 + 0.5)) >> 2;
	cri = (128 + (int) (cr * 224.0 + 0.5)) >> 3;
	cbi = (128 + (int) (cb * 224.0 + 0.5)) >> 3;
	return (yi << 26) | (cri << 21) | (cbi << 16);
}

/* The Targa header, as its bytes unpack. */
typedef struct {
	uchar idlen;
	uchar maptype;
	uchar imgtype;
	ushort mapstart;
	ushort maplen;
	uchar mapdepth;
	ushort x, y;
	ushort width;
	ushort height;
	uchar depth;
	uchar descriptor;
} TgaHeader;

#define READ_HEADER(h, p) do { \
	(h).idlen = *(p)++; \
	(h).maptype = *(p)++; \
	(h).imgtype = *(p)++; \
	(h).mapstart = (p)[0] | ((p)[1] << 8); (p) += 2; \
	(h).maplen = (p)[0] | ((p)[1] << 8); (p) += 2; \
	(h).mapdepth = (p)[0]; (p) += 1; \
	(h).x = (h).y = 0; (p) += 4; \
	(h).width = (p)[0] | ((p)[1] << 8); (p) += 2; \
	(h).height = (p)[0] | ((p)[1] << 8); (p) += 2; \
	(h).depth = *(p)++; \
	(h).descriptor = *(p)++; \
} while (0)

/* The palette's depth, and its width and height in *width and *height;
   0 for no image. */
int
GetTGASize(uchar *tga, int *width, int *height)
{
	TgaHeader h;

	if (!tga)
		return 0;
	READ_HEADER(h, tga);
	*width = h.width;
	*height = h.height;
	return h.mapdepth;
}

#define PIXEL(n, x)	(((n) << 16) | (x))

/* Draws tga at (xoff, yoff) in the bitmap at base (its DMA flags in
   dmaflags); clut, if not 0, gets the converted palette. 1 if drawn. */
int
ReadTGA(uchar *tga, long dmaflags, void *base, int xoff, int yoff,
	unsigned long *clut, unsigned long transparent)
{
	TgaHeader h;
	unsigned long local[256];
	int rgb24 = 0, sixteen, truecolour;
	int starty, endy, ystep, y, x, i, n;
	unsigned c;

	tColor = transparent;
	if (!tga)
		return 0;
	if (!clut)
		clut = local;
	READ_HEADER(h, tga);
	tga += h.idlen;
	if (h.maptype != 1)
		return 0;
	if (h.imgtype != 9)
		return 0;
	if (h.mapdepth == 24)
		rgb24 = 1;
	else if (h.mapdepth == 32)
		rgb24 = 0;
	else
		return 0;
	{
		int type = (dmaflags >> 4) & 15;

		if (type == 3)
			truecolour = sixteen = 0;
		else {
			truecolour = 1;
			sixteen = type != 4;
		}
	}
	if (h.maplen > 256)
		return 0;
	if (sixteen) {
		for (i = 0; i < h.maplen; i++) {
			clut[i] = YCC16FromRGB(tga[2], tga[1], tga[0]);
			tga += rgb24 ? 3 : 4;
		}
	} else if (rgb24) {
		for (i = 0; i < h.maplen; i++) {
			clut[i] = My_YCCAFromRGBA(tga[2], tga[1], tga[0], 255);
			tga += 3;
		}
	} else {
		for (i = 0; i < h.maplen; i++) {
			clut[i] = My_YCCAFromRGBA(tga[2], tga[1], tga[0],
						  255 - tga[3]);
			tga += 4;
		}
	}
	if (h.descriptor & 32) {
		starty = yoff;
		endy = h.height + yoff;
		ystep = 1;
	} else {
		starty = h.height - 1 + yoff;
		endy = yoff - 1;
		ystep = -1;
	}
	if (h.width > 720)
		return 0;
	if ((h.width & 1) && !truecolour)
		return 0;
	y = starty;
	x = 0;
	if (truecolour) {
		do {
			c = *tga++;
			if (c & 0x80) {
				/* one pixel, repeated */
				i = c - 0x7f;
				c = clut[*tga++];
				while (i > 0) {
					n = i > 32 ? 32 : i;
					if (x + n > h.width)
						n = h.width - x;
					_DMABiLinear(dmaflags | DMA_DIRECT_BIT, base,
						     PIXEL(n, x + xoff),
						     PIXEL(1, y), (void *) c);
					x += n;
					i -= n;
					if (x >= h.width) {
						x = 0;
						y += ystep;
						if (y == endy)
							break;
					}
				}
			} else {
				/* c + 1 pixels */
				i = c + 1;
				while (i-- > 0) {
					_DMABiLinear(dmaflags | DMA_DIRECT_BIT, base,
						     PIXEL(1, x + xoff),
						     PIXEL(1, y), (void *) clut[*tga]);
					tga++;
					x++;
					if (x >= h.width) {
						x = 0;
						y += ystep;
						if (y == endy)
							break;
					}
				}
			}
		} while (y != endy);
	} else {
		/* 8 bits: two pixels at a time */
		int first = -1;

		do {
			c = *tga++;
			if (c & 0x80) {
				i = c - 0x7f;
				c = *tga++;
				while (i-- > 0) {
					if (first < 0)
						first = c;
					else {
						_DMABiLinear(dmaflags | DMA_DIRECT_BIT,
							     base,
							     PIXEL(2, x + xoff),
							     PIXEL(1, y),
							     (void *) ((first << 24)
								       | (c << 16)));
						x += 2;
						first = -1;
						if (x >= h.width) {
							x = 0;
							y += ystep;
							if (y == endy)
								break;
						}
					}
				}
			} else {
				i = c + 1;
				while (i-- > 0) {
					if (first < 0)
						first = *tga++;
					else {
						c = *tga++;
						_DMABiLinear(dmaflags | DMA_DIRECT_BIT,
							     base,
							     PIXEL(2, x + xoff),
							     PIXEL(1, y),
							     (void *) ((first << 24)
								       | (c << 16)));
						x += 2;
						first = -1;
						if (x >= h.width) {
							x = 0;
							y += ystep;
							if (y == endy)
								break;
						}
					}
				}
			}
		} while (y != endy);
	}
	return 1;
}
