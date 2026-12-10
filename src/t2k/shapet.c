/* shapet: T2K's algorithmic bold. The glyph's contours are pushed out
   sideways by a twelfth of the em (scaled by the style's parameter), each
   point moving to where its two offset edges meet; then edges that the
   move turned round are collapsed, and runs of points that were on one
   vertical line are put back on one. The advance widths grow by twice
   the offset. (Written from libAGL's shapet.o.) */

typedef long F16Dot16;
typedef struct tsiMemObject tsiMemObject;

extern void *tsi_AllocMem(tsiMemObject *t, unsigned long size);
extern void tsi_DeAllocMem(tsiMemObject *t, void *p);
extern F16Dot16 util_FixMul(F16Dot16 a, F16Dot16 b);
extern F16Dot16 util_FixDiv(F16Dot16 a, F16Dot16 b);

/* The parts of T2K's glyph and horizontal metrics this uses */
typedef struct {
	long reserved[3];
	short contourCount;
	short *sp;			/* each contour's first point */
	short *ep;			/* and last */
	short *oox;
	short *ooy;
} GlyphClass;

typedef struct {
	long reserved;
	long numGlyphs;
	long reserved2[2];
	short *aw;			/* advance widths */
} hmtxClass;

/* Where the line through (x1, y1) and (x2, y2) meets the one through
   (x3, y3) and (x4, y4); if they are parallel, halfway between (x2, y2)
   and (x3, y3) */
static void ComputeIntersection(short x1, short y1, short x2, short y2,
								short x3, short y3, short x4, short y4, short *x, short *y)
{
	long dx1 = x2 - x1;
	long dy1 = y2 - y1;
	long dx2 = x4 - x3;
	long dy2 = y4 - y3;
	long numer = dx1 * (y3 - y1) - dy1 * (x3 - x1);
	long denom = dx2 * dy1 - dy2 * dx1;
	F16Dot16 t;

	if (denom != 0) {
		t = util_FixDiv(numer, denom);
		*x = (short)(x3 + util_FixMul(dx2, t));
		*y = (short)(y3 + util_FixMul(dy2, t));
	} else {
		*x = (short)((x2 + x3) / 2);
		*y = (short)((y2 + y3) / 2);
	}
}

void tsi_SHAPET_BOLD_METRICS(hmtxClass *hmtx, tsiMemObject *mem, short UPEM, F16Dot16 params[])
{
	F16Dot16 multiplier = params[0];
	short dx = (short)(UPEM / 12);
	short delta;
	long i, n;

	dx = (short)(util_FixMul(multiplier, dx) - dx);
	delta = (short)(dx * 2);
	n = hmtx->numGlyphs;
	for (i = 0; i < n; i++)
		hmtx->aw[i] = (short)(hmtx->aw[i] + delta);
}

void tsi_SHAPET_BOLD_GLYPH(GlyphClass *glyph, tsiMemObject *mem, short UPEM, F16Dot16 params[])
{
	F16Dot16 multiplier = params[0];
	short dx = (short)(UPEM / 12);
	short maxDist;
	int pointCount, ctr, i, start, end, prev, next, n;
	short *xOrig, *yOrig;
	short x0, y0, prevX, prevY, curX, curY, nextX, nextY;
	short x1, x2, x3, x4;
	long ddx, ddy, dist, sum;

	dx = (short)(util_FixMul(multiplier, dx) - dx);
	maxDist = (short)(dx * 2);
	if (maxDist < 0)
		maxDist = (short)-maxDist;
	if (glyph->contourCount <= 0 || dx == 0)
		return;

	pointCount = glyph->ep[glyph->contourCount - 1] + 1;
	xOrig = (short *)tsi_AllocMem(mem, pointCount * 2 * sizeof(short));
	yOrig = &xOrig[pointCount];
	for (i = 0; i < pointCount; i++) {
		xOrig[i] = glyph->oox[i];
		yOrig[i] = glyph->ooy[i];
	}

	/* Move each point to where its offset edges meet, no further than
	   maxDist */
	for (ctr = 0; ctr < glyph->contourCount; ctr++) {
		start = glyph->sp[ctr];
		end = glyph->ep[ctr];
		x0 = glyph->oox[start];
		y0 = glyph->ooy[start];
		prevX = glyph->oox[end];
		prevY = glyph->ooy[end];
		nextX = x0;
		nextY = y0;
		for (i = start; i <= end; i = next) {
			curX = nextX;
			curY = nextY;
			next = i + 1;
			if (next > end) {
				nextX = x0;
				nextY = y0;
			} else {
				nextX = glyph->oox[next];
				nextY = glyph->ooy[next];
			}

			x1 = prevX;
			x2 = curX;
			x3 = curX;
			x4 = nextX;
			if ((short)(prevY - curY) > 0) {
				x1 = (short)(x1 + dx);
				x2 = (short)(curX + dx);
			} else if ((short)(prevY - curY) < 0) {
				x1 = (short)(x1 - dx);
				x2 = (short)(curX - dx);
			}
			if ((short)(curY - nextY) > 0) {
				x3 = (short)(curX + dx);
				x4 = (short)(nextX + dx);
			} else if ((short)(curY - nextY) < 0) {
				x3 = (short)(curX - dx);
				x4 = (short)(nextX - dx);
			}

			if (x2 == x3)
				glyph->oox[i] = x3;
			else {
				ComputeIntersection(x1, prevY, x2, curY, x3, curY, x4, nextY, &glyph->oox[i], &glyph->ooy[i]);
				ddx = glyph->oox[i] - curX;
				ddy = glyph->ooy[i] - curY;
				dist = ddx < 0 ? -ddx : ddx;
				sum = ddy < 0 ? -ddy : ddy;
				dist = dist > sum ? dist + (sum >> 1) : sum + (dist >> 1);
				if (dist > maxDist) {
					glyph->oox[i] = (short)(curX + ddx * maxDist / dist);
					glyph->ooy[i] = (short)(curY + ddy * maxDist / dist);
				}
			}
			prevX = curX;
			prevY = curY;
		}
	}

	/* Collapse the edges that now run the other way */
	for (ctr = 0; ctr < glyph->contourCount; ctr++) {
		start = glyph->sp[ctr];
		end = glyph->ep[ctr];
		for (prev = end, i = start; i <= end; prev = i, i++) {
			if ((xOrig[i] - xOrig[prev]) * (glyph->oox[i] - glyph->oox[prev]) < 0)
				glyph->oox[i] = glyph->oox[prev];
			if ((yOrig[i] - yOrig[prev]) * (glyph->ooy[i] - glyph->ooy[prev]) < 0)
				glyph->ooy[i] = glyph->ooy[prev];
		}
	}

	/* Give the points of each run that had one x their average x */
	for (ctr = 0; ctr < glyph->contourCount; ctr++) {
		n = 1;
		end = glyph->ep[ctr];
		sum = glyph->oox[end];
		start = glyph->sp[ctr];
		for (prev = end, i = start; i <= end; i++) {
			if (xOrig[i] == xOrig[prev]) {
				n++;
				sum += glyph->oox[i];
			} else {
				if (n > 1) {
					short avg = (short)(sum / n);

					glyph->oox[prev] = avg;
					do
						glyph->oox[--i] = avg;
					while (--n > 1);
				}
				prev = i;
				n = 1;
				sum = glyph->oox[i];
			}
		}
	}
	tsi_DeAllocMem(mem, xOrig);
}
