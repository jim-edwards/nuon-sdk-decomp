/* termemu: a text terminal on a bitmap. Characters are 8 by 14 pixels from
   the font (Font: 14 rows of 96 characters, one byte per pixel, zero for
   the first colour), drawn through the MPE's local scratch memory with
   _DMABiLinear; the text area is the screen's title-safe 86.6% (from 6.6%
   in), and the last line is a status line. */

#include <stdio.h>
#include <string.h>
#include <nuon/bios.h>
#include <nuon/dma.h>
#include <nuon/termemu.h>
#include <nuon/video.h>

#define CW	8		/* character width */
#define CH	14		/* character height */
#define FONT_ROW	(96 * CW)
#define DMA_DUP		(1 << 26)	/* one pixel fills the rectangle */

extern char Font[];

static int sfl = 0;		/* the status line is showing */
static int bgCol = 0x10808000;
static int ty;			/* text line */
static int pr;			/* also printf what's printed */
static int dmaflags;
static int bpp;
static int screen;
static int scrn_width;
static int scrn_height;
static int vx, vy, vw, vh;	/* the text area, in pixels */
static int tw, th;		/* and in characters */

void
BlitChar(int c, int x, int y, int off, int on)
{
	long *buf = _MemLocalScratch(0);
	int row, col;
	char *f;

	if (bpp == 32 || bpp == 16) {
		for (row = 0; row < CH; row++) {
			long *p = buf;

			f = &Font[row * FONT_ROW + (c << 3)];
			for (col = CW - 1; col >= 0; col--)
				if (*f++ == 0)
					*p++ = off;
				else
					*p++ = on;
			_DMABiLinear(dmaflags, (void *) screen, (CW << 16) | x,
				     (1 << 16) | y++, buf);
		}
	} else if (bpp == 8) {
		x &= ~1;
		for (row = 0; row < CH; row++) {
			unsigned char *p = (unsigned char *) buf;

			f = &Font[row * FONT_ROW + (c << 3)];
			for (col = CW - 1; col >= 0; col--)
				if (*f++ == 0)
					*p++ = off;
				else
					*p++ = on;
			_DMABiLinear(dmaflags, (void *) screen, (CW << 16) | x,
				     (1 << 16) | y++, buf);
		}
	} else if (bpp == 4) {
		x &= ~3;
		for (row = 0; row < CH; row++) {
			unsigned char *p = (unsigned char *) buf;

			f = &Font[row * FONT_ROW + (c << 3)];
			for (col = CW - 2; col >= 0; col -= 2) {
				unsigned char b;

				if (*f++ == 0)
					b = off << 4;
				else
					b = on << 4;
				if (*f++ == 0)
					b |= off;
				else
					b |= on;
				*p++ = b;
			}
			_DMABiLinear(dmaflags, (void *) screen, (CW << 16) | x,
				     (1 << 16) | y++, buf);
		}
	}
}

void
FillRect(int initx, int inity, int wide, int high, int color)
{
	long *buf = _MemLocalScratch(0);
	int endx = initx + wide, endy = inity + high;
	int x, y, flags;

	if (bpp == 8)
		color |= color << 8;
	else if (bpp == 4)
		color |= (color << 12) | (color << 8) | (color << 4);
	*buf = color;
	flags = dmaflags | DMA_DUP;
	for (x = initx; x < endx; x += 4)
		for (y = inity; y < endy; y += 4)
			_DMABiLinear(flags, (void *) screen,
				     (4 << 16) | x, (4 << 16) | y, buf);
}

/* In characters. */
void
ClearRect(int x, int y, int w, int h, int color)
{
	FillRect(vx + (x << 3), vy + y * CH, w << 3, h * CH, color);
}

/* Moves the text area up a line (but the bottom line it goes by is
   vx + vh) and clears the status line. */
void
TermScrollUp(void)
{
	long *buf = _MemLocalScratch(0);
	int x, y, n;

	_VidSync(1);
	for (x = vx; x < vx + vw; x += 8)
		for (y = vy + CH; y < vx + vh; y += 8) {
			n = vx + vh - y;
			if (n > 8)
				n = 8;
			_DMABiLinear(dmaflags | DMA_READ_BIT, (void *) screen,
				     (8 << 16) | x, (n << 16) | y, buf);
			_DMABiLinear(dmaflags, (void *) screen, (8 << 16) | x,
				     (n << 16) | (y - CH), buf);
		}
	ClearRect(0, th - 1, tw, 1, bgCol);
}

void
DrawText(char *str, int XOrigin, int YOrigin, int fg, int bg)
{
	char c;

	while ((c = *str) != 0) {
		if (c > 31)
			c -= 32;
		else
			c = 31;
		BlitChar(c, XOrigin, YOrigin, fg, bg);
		str++;
		XOrigin += CW;
	}
}

void
PrintStatus(char *str, int fg, int bg)
{
	ClearRect(0, ty, tw, 1, bg);
	DrawText(str, vx, vy + ty * CH, fg, bg);
	sfl = 1;
}

/* Prints str a line at a time (as much as fits), scrolling at the bottom;
   with pr, printf gets the line buffer before anything is in it. */
void
Print(char *str, int fg, int bg)
{
	char line[132];
	int len, i;

	if (sfl)
		ClearRect(0, ty, tw, 1, bg);
	if (pr)
		printf("%s\n", line);
	while (*str) {
		len = strlen(str);
		if (len > 128 || (len << 3) > vw) {
			len = tw;
			if (len > 128)
				len = 128;
			for (i = 0; i < len; i++)
				line[i] = str[i];
			line[i] = 0;
		} else
			strcpy(line, str);
		str += len;
		DrawText(line, vx, vy + ty * CH, fg, bg);
		if (ty == th - 1)
			TermScrollUp();
		else
			ty++;
	}
	sfl = 1;
}

void
ClearScreen(void)
{
	ty = sfl = 0;
	FillRect(0, 0, scrn_width, scrn_height, bgCol);
}

void
SetScreenBase(int scr)
{
	screen = scr;
}

void
InitTerminalX(int p, int scr, int width, int height, int dmafl, int bg)
{
	int type;

	dmaflags = dmafl;
	type = (dmafl >> 4) & 15;
	ty = 0;
	pr = p;
	sfl = 0;
	scrn_width = width;
	scrn_height = height;
	if (type == 1)
		bpp = 4;
	else if (type == 3)
		bpp = 8;
	else if (type == 2) {
		bpp = 16;
		dmafl &= ~0xf0;
		dmafl |= 0x80;
		dmaflags = dmafl;
	} else
		bpp = 32;
	screen = scr;
	vx = scrn_width * 66 / 1000;
	vy = scrn_height * 66 / 1000;
	vw = scrn_width * 866 / 1000;
	vh = scrn_height * 866 / 1000;
	tw = vw / CW;
	th = vh / CH;
	bgCol = bg;
	FillRect(0, 0, scrn_width, scrn_height, bg);
}

void
InitTerminal(int p, int res)
{
	int w, h, dmafl;
	void *buf;

	switch (res) {
	case 0:
	default:
		w = 360;
		h = 240;
		break;
	case 1:
		w = 720;
		h = 480;
		break;
	}
	buf = _MemAlloc(w * h * 4, 512, 1);
	dmafl = ((w / 8) << 16) | 0xc840;
	InitTerminalX(p, (int) buf, w, h, dmafl, 0x10808000);
	_VidSetup(buf, dmafl, w, h, 2);
}
