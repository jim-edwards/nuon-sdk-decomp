/* t2ksc: T2K's scan converter. It walks a glyph's contours (quadratic or
   cubic curves, in 26.6 pixels) and records each crossing of a pixel
   center as an edge: crossings of a column's center (x edges, which run up
   or down) and of a row's (y edges, which run left or right). The edges
   are sorted into spans and filled into a bitmap, one bit a pixel, with
   dropout control, or into a byte a pixel at greyScaleLevel, from edges
   found at gMul times the resolution. (Written from libAGL's t2ksc.o, which
   was built with -g; the names are its debugging information's, and its
   asserts are on the original's lines.) */

#include <stddef.h>
#include <setjmp.h>
#include <assert.h>

typedef struct {
	unsigned long stamp1;
	long numPointers;
	long maxPointers;
	void **base;
	jmp_buf env;
	unsigned long state;
	unsigned long stamp2;
} tsiMemObject;

extern void *tsi_AllocMem(tsiMemObject *t, size_t size);
extern void tsi_DeAllocMem(tsiMemObject *t, void *p);

typedef struct {
	long left, right, top, bottom;	/* the bitmap, in pixels */
	long fTop26Dot6, fLeft26Dot6;
	long rowBytes;
	unsigned char *baseAddr;
	long *xEdge;			/* the edges, in one allocation */
	long *yEdge;
	char *edgeData;			/* an edge's direction, below */
	long numEdges;
	long maxEdges;
	short gMul;			/* the oversampling for grey levels */
	short *startPoint;		/* the outline */
	short *endPoint;
	short numberOfContours;
	long *x;
	long *y;
	char *onCurve;
	tsiMemObject *mem;
} tsiScanConv;

/* An edge's direction: the crossings of a column's center (x edges) go up
   or down, those of a row's center (y edges) right or left. The sort puts
   the y edges first. */
#define X_EDGE_UP	1
#define X_EDGE_DOWN	2
#define Y_EDGE_RIGHT	4
#define Y_EDGE_LEFT	8
#define X_EDGE		(X_EDGE_UP | X_EDGE_DOWN)
#define Y_EDGE		(Y_EDGE_RIGHT | Y_EDGE_LEFT)
#define EDGE_DELETED	16

/* Sorts the edges: the y edges by y and then x, then the x edges by x and
   then y, which pairs each span's ends */
static void ShellSort( tsiScanConv *t )
{
	long step, h, N, i;
	long *xEdge = t->xEdge;
	long *yEdge = t->yEdge;
	char *edgeData = t->edgeData;

	N = t->numEdges;
	for ( h = 1; h <= N / 9; h = 3 * h + 1 )
		;
	for ( ; h > 0; h = h / 3 ) {
		for ( step = h; step < N; step++ ) {
			long xTmp = xEdge[step];
			long yTmp = yEdge[step];
			char bTmp = edgeData[step];

			if ( bTmp & X_EDGE ) {
				for ( i = step - h; i >= 0; i -= h ) {
					if ( (edgeData[i] & Y_EDGE) || xTmp > xEdge[i] || (xTmp == xEdge[i] && yTmp > yEdge[i]) )
						break;
					xEdge[i + h] = xEdge[i];
					yEdge[i + h] = yEdge[i];
					edgeData[i + h] = edgeData[i];
				}
			} else {
				for ( i = step - h; i >= 0; i -= h ) {
					if ( (edgeData[i] & Y_EDGE) && (yTmp > yEdge[i] || (yTmp == yEdge[i] && xTmp > xEdge[i])) )
						break;
					xEdge[i + h] = xEdge[i];
					yEdge[i + h] = yEdge[i];
					edgeData[i + h] = edgeData[i];
				}
			}
			xEdge[i + h] = xTmp;
			yEdge[i + h] = yTmp;
			edgeData[i + h] = bTmp;
		}
	}
}

/* Removes the spans the outline covers more than once (a winding count
   beyond one), so that overlapping contours fill as one */
static void DoNonZeroWindingRule( tsiScanConv *t )
{
	long i, j, limit = t->numEdges - 1;
	int windingCount;
	char *edgeData = t->edgeData;
	long *xEdge, *yEdge;
	int deleteUsed = 0;

	windingCount = 0;
	for ( i = 0; i < limit; i++ ) {
		if ( edgeData[i] & X_EDGE ) {
#line 112
			assert( windingCount == 0 );
			break;
		}
		if ( edgeData[i] & Y_EDGE_RIGHT )
			windingCount++;
		else
			windingCount--;
		if ( windingCount > 1 || windingCount < -1 ) {
			edgeData[i] |= EDGE_DELETED;
			edgeData[i + 1] |= EDGE_DELETED;
			deleteUsed = 1;
		}
	}
	for ( windingCount = 0; i < limit; i++ ) {
		if ( edgeData[i] & X_EDGE_UP )
			windingCount++;
		else
			windingCount--;
		if ( windingCount > 1 || windingCount < -1 ) {
			edgeData[i] |= EDGE_DELETED;
			edgeData[i + 1] |= EDGE_DELETED;
			deleteUsed = 1;
		}
	}
	if ( deleteUsed ) {
		xEdge = t->xEdge;
		yEdge = t->yEdge;
		for ( j = i = 0; i <= limit; i++ ) {
			if ( !(edgeData[i] & EDGE_DELETED) ) {
				if ( i != j ) {
					xEdge[j] = xEdge[i];
					yEdge[j] = yEdge[i];
					edgeData[j] = edgeData[i];
				}
				j++;
			}
		}
		t->numEdges = j;
	}
}

/* Makes room for half as many edges again */
static void ReAllocEdges( tsiScanConv *t )
{
	long i, k = t->maxEdges + (t->maxEdges >> 1);
	long *xEdge, *yEdge;
	char *edgeData;

	xEdge = (long *)tsi_AllocMem( t->mem, k * (sizeof( long ) + sizeof( long ) + sizeof( char )) );
#line 175
	assert( xEdge != NULL );
	yEdge = xEdge + k;
	edgeData = (char *)(yEdge + k);
	for ( i = 0; i < t->numEdges; i++ ) {
		xEdge[i] = t->xEdge[i];
		yEdge[i] = t->yEdge[i];
		edgeData[i] = t->edgeData[i];
	}
	tsi_DeAllocMem( t->mem, t->xEdge );
	t->xEdge = xEdge;
	t->yEdge = yEdge;
	t->edgeData = edgeData;
	t->maxEdges = k;
}

/* Records the edges of a line from (x0, y0) to (x2, y2): where it crosses
   the centers of the columns, then those of the rows. The ends are made
   odd, so that they never fall on a center. */
static void drawLine( tsiScanConv *t, long x0, long y0, long x2, long y2 )
{
	long xA, xB, yA, yB;
	long center, dist;
	char edgeType;

	x0 |= 1;
	y0 |= 1;
	x2 |= 1;
	y2 |= 1;

	if ( x0 < x2 ) {
		xA = x0; yA = y0;
		xB = x2; yB = y2;
		edgeType = X_EDGE_UP;
	} else {
		xA = x2; yA = y2;
		xB = x0; yB = y0;
		edgeType = X_EDGE_DOWN;
	}
	center = xA & ~63; center += 32;
	if ( center < xA )
		center += 64;
	dist = xB - xA;
	if ( dist != 0 ) {
		long y, yStep, shift = 0;

		while ( dist > 0x8000 ) {
			dist >>= 1;
			shift++;
		}
		y = ((center - xA) >> shift) * yB + ((xB - center) >> shift) * yA;
		yStep = ((yB - yA) << 6) >> shift;
		while ( center <= xB ) {
			if ( t->numEdges >= t->maxEdges )
				ReAllocEdges( t );
			t->xEdge[t->numEdges] = center;
			t->yEdge[t->numEdges] = y / dist;
			y += yStep;
			center += 64;
			t->edgeData[t->numEdges] = edgeType;
			t->numEdges++;
		}
	} else if ( center <= xB ) {
		if ( t->numEdges >= t->maxEdges )
			ReAllocEdges( t );
		t->xEdge[t->numEdges] = center;
		t->yEdge[t->numEdges] = yA;
		t->edgeData[t->numEdges] = edgeType;
		t->numEdges++;
	}

	if ( y0 < y2 ) {
		yA = y0; xA = x0;
		yB = y2; xB = x2;
		edgeType = Y_EDGE_RIGHT;
	} else {
		yA = y2; xA = x2;
		yB = y0; xB = x0;
		edgeType = Y_EDGE_LEFT;
	}
	center = yA & ~63; center += 32;
	if ( center < yA )
		center += 64;
	dist = yB - yA;
	if ( dist != 0 ) {
		long x, xStep, shift = 0;

		while ( dist > 0x8000 ) {
			dist >>= 1;
			shift++;
		}
		x = ((center - yA) >> shift) * xB + ((yB - center) >> shift) * xA;
		xStep = ((xB - xA) << 6) >> shift;
		while ( center <= yB ) {
			if ( t->numEdges >= t->maxEdges )
				ReAllocEdges( t );
			t->xEdge[t->numEdges] = x / dist;
			x += xStep;
			t->yEdge[t->numEdges] = center;
			center += 64;
			t->edgeData[t->numEdges] = edgeType;
			t->numEdges++;
		}
	} else if ( center <= yB ) {
		if ( t->numEdges >= t->maxEdges )
			ReAllocEdges( t );
		t->xEdge[t->numEdges] = xA;
		t->yEdge[t->numEdges] = center;
		t->edgeData[t->numEdges] = edgeType;
		t->numEdges++;
	}
}

/* Records the edges of a quadratic curve, split in two until it crosses
   no pixel center or is flat enough to draw as a line; the halves still
   to draw wait on a stack */
static void drawParabola( tsiScanConv *t, long x0, long y0, long x1, long y1, long x2, long y2 )
{
	long dX, dY, error, count;
	long midX, midY;
	long min, max;
	int straddle = 0;
	long Arr[16 * 7], *wp = Arr;

#line 330
	assert( t->xEdge != NULL );

	dX = (x0 - x1 - x1 + x2 + 2) >> 2; if ( dX < 0 ) dX = -dX;
	dY = (y0 - y1 - y1 + y2 + 2) >> 2; if ( dY < 0 ) dY = -dY;
	error = dY < dX ? dX : dY;
	for ( count = 0; error > 1; count++ )
		error >>= 2;
	for ( ;; ) {
		if ( x0 < x1 ) {
			min = x0; max = x1;
		} else {
			min = x1; max = x0;
		}
		if ( x2 < min )
			min = x2;
		else if ( x2 > max )
			max = x2;
		if ( max - min > 63 ) {
			straddle = 1;
		} else {
			long i1, i2, v1, v2;

			i1 = min & ~63;
			i2 = max & ~63;
			v1 = min - i1;
			v2 = max - i2;
			if ( i1 == i2 )
				straddle = v2 >= 32 && v1 <= 32;
			else
				straddle = v2 >= 32 || v1 <= 32;
		}
		if ( !straddle ) {
			if ( y0 < y1 ) {
				min = y0; max = y1;
			} else {
				min = y1; max = y0;
			}
			if ( y2 < min )
				min = y2;
			else if ( y2 > max )
				max = y2;
			if ( max - min > 63 ) {
				straddle = 1;
			} else {
				long i1, i2, v1, v2;

				i1 = min & ~63;
				i2 = max & ~63;
				v1 = min - i1;
				v2 = max - i2;
				if ( i1 == i2 )
					straddle = v2 >= 32 && v1 <= 32;
				else
					straddle = v2 >= 32 || v1 <= 32;
			}
		}
		if ( straddle ) {
			if ( count > 0 ) {
				midX = (x0 + x1 + x1 + x2 + 2) >> 2;
				midY = (y0 + y1 + y1 + y2 + 2) >> 2;
				count--;
				*wp++ = midX;
				*wp++ = midY;
				*wp++ = (x1 + x2 + 1) >> 1;
				*wp++ = (y1 + y2 + 1) >> 1;
				*wp++ = x2;
				*wp++ = y2;
				*wp++ = count;
				x1 = (x0 + x1 + 1) >> 1;
				y1 = (y0 + y1 + 1) >> 1;
				x2 = midX;
				y2 = midY;
				continue;
			}
			drawLine( t, x0, y0, x2, y2 );
		}
		if ( wp > Arr ) {
			count = *(--wp);
			y2 = *(--wp);
			x2 = *(--wp);
			y1 = *(--wp);
			x1 = *(--wp);
			y0 = *(--wp);
			x0 = *(--wp);
		} else {
			break;
		}
	}
}

/* The same for a cubic curve */
static void draw3rdDegreeBezier( tsiScanConv *t, long x0, long y0, long x1, long y1, long x2, long y2, long x3, long y3 )
{
	long dX, dY, error, count;
	long midX, midY;
	long min, max;
	long straddle = 0;
	long Arr[16 * 9], *wp = Arr;

#line 445
	assert( t->xEdge != NULL );

	dX = (3 * (x1 + x2 - x0 - x3) + 4) >> 3; if ( dX < 0 ) dX = -dX;
	dY = (3 * (y1 + y2 - y0 - y3) + 4) >> 3; if ( dY < 0 ) dY = -dY;
	error = dY < dX ? dX : dY;
	for ( count = 0; error > 1; count++ )
		error >>= 2;
	for ( ;; ) {
		if ( x0 < x1 ) {
			min = x0; max = x1;
		} else {
			min = x1; max = x0;
		}
		if ( x2 < min )
			min = x2;
		else if ( x2 > max )
			max = x2;
		if ( x3 < min )
			min = x3;
		else if ( x3 > max )
			max = x3;
		if ( max - min > 63 ) {
			straddle = 1;
		} else {
			long i1, i2, v1, v2;

			i1 = min & ~63;
			i2 = max & ~63;
			v1 = min - i1;
			v2 = max - i2;
			if ( i1 == i2 )
				straddle = v2 >= 32 && v1 <= 32;
			else
				straddle = v2 >= 32 || v1 <= 32;
		}
		if ( !straddle ) {
			if ( y0 < y1 ) {
				min = y0; max = y1;
			} else {
				min = y1; max = y0;
			}
			if ( y2 < min )
				min = y2;
			else if ( y2 > max )
				max = y2;
			if ( y3 < min )
				min = y3;
			else if ( y3 > max )
				max = y3;
			if ( max - min > 63 ) {
				straddle = 1;
			} else {
				long i1, i2, v1, v2;

				i1 = min & ~63;
				i2 = max & ~63;
				v1 = min - i1;
				v2 = max - i2;
				if ( i1 == i2 )
					straddle = v2 >= 32 && v1 <= 32;
				else
					straddle = v2 >= 32 || v1 <= 32;
			}
		}
		if ( straddle ) {
			if ( count > 0 ) {
				long xB, yB, xC, yC;

				midX = (3 * (x1 + x2) + x0 + x3 + 4) >> 3;
				midY = (3 * (y1 + y2) + y0 + y3 + 4) >> 3;
				count--;
				xC = (x2 + x3 + 1) >> 1;
				yC = (y2 + y3 + 1) >> 1;
				xB = (xC + ((x1 + x2 + 1) >> 1) + 1) >> 1;
				yB = (yC + ((y1 + y2 + 1) >> 1) + 1) >> 1;
				*wp++ = midX;
				*wp++ = midY;
				*wp++ = xB;
				*wp++ = yB;
				*wp++ = xC;
				*wp++ = yC;
				*wp++ = x3;
				*wp++ = y3;
				*wp++ = count;
				xB = (x0 + x1 + 1) >> 1;
				yB = (y0 + y1 + 1) >> 1;
				xC = (xB + ((x1 + x2 + 1) >> 1) + 1) >> 1;
				yC = (yB + ((y1 + y2 + 1) >> 1) + 1) >> 1;
				x1 = xB;
				y1 = yB;
				x2 = xC;
				y2 = yC;
				x3 = midX;
				y3 = midY;
				continue;
			}
			drawLine( t, x0, y0, x3, y3 );
		}
		if ( wp > Arr ) {
			count = *(--wp);
			y3 = *(--wp);
			x3 = *(--wp);
			y2 = *(--wp);
			x2 = *(--wp);
			y1 = *(--wp);
			x1 = *(--wp);
			y0 = *(--wp);
			x0 = *(--wp);
		} else {
			break;
		}
	}
}

/* Records the edges of an outline of cubic curves: each contour starts at
   an on-curve point, and has two off-curve points between on-curve ones
   or none. Afterwards the edges are sorted, overlaps are removed, and the
   oversampling taken out. */
static void Make3rdDegreeBezierEdgeList( tsiScanConv *t, char greyScaleLevel )
{
	short startPoint, lastPoint, ctr, gMul;
	short ptA, ptB;
	long Ax, Bx, Ay, By;
	long *x = t->x;
	long *y = t->y;
	long pointCount;

#line 586
	assert( t->xEdge != NULL );
	gMul = greyScaleLevel;
	if ( gMul <= 0 ) gMul = 1;
	t->gMul = gMul;

	for ( ctr = 0; ctr < t->numberOfContours; ctr++ ) {
		ptA = startPoint = t->startPoint[ctr];
		lastPoint = t->endPoint[ctr];
		pointCount = lastPoint - startPoint + 1;
		while ( !t->onCurve[ptA] ) {
			ptA++;
#line 599
			assert( ptA <= lastPoint );
		}
#line 601
		assert( t->onCurve[ ptA ] );
		Ax = x[ptA] * gMul;
		Ay = y[ptA] * gMul;

		while ( pointCount > 0 ) {
			ptB = ptA + 1;
			if ( ptB > lastPoint ) ptB = startPoint;
			Bx = x[ptB] * gMul;
			By = y[ptB] * gMul;
			if ( t->onCurve[ptB] ) {
				drawLine( t, Ax, Ay, Bx, By );
				pointCount--;
				Ax = Bx;
				Ay = By;
				ptA = ptB;
			} else {
				long Cx, Dx, Cy, Dy;
				short ptC, ptD;

				ptC = ptB + 1;
				if ( ptC > lastPoint ) ptC = startPoint;
				ptD = ptC + 1;
				if ( ptD > lastPoint ) ptD = startPoint;
#line 624
				assert( !t->onCurve[ ptC ] );
				assert( t->onCurve[ ptD ] );
				Cx = x[ptC] * gMul;
				Cy = y[ptC] * gMul;
				Dx = x[ptD] * gMul;
				Dy = y[ptD] * gMul;
				draw3rdDegreeBezier( t, Ax, Ay, Bx, By, Cx, Cy, Dx, Dy );
				pointCount -= 3;
				Ax = Dx;
				Ay = Dy;
				ptA = ptD;
			}
		}
	}
	ShellSort( t );
	DoNonZeroWindingRule( t );
	if ( gMul > 1 ) {
		long i, N;
		long *xEdge, *yEdge;

		xEdge = t->xEdge;
		N = t->numEdges;
		yEdge = t->yEdge;
		for ( i = 0; i < N; i++ ) {
			xEdge[i] /= gMul;
			yEdge[i] /= gMul;
		}
	}
}

/* The same for quadratic curves (TrueType's): a contour may start off the
   curve, and between two off-curve points is an implied on-curve one,
   halfway */
static void MakeEdgeList( tsiScanConv *t, char greyScaleLevel )
{
	short startPoint, lastPoint, ctr, gMul;
	short ptA, ptB, ptC;
	long Ax, Bx, Cx, Ay, By, Cy;
	long *x = t->x;
	long *y = t->y;

#line 661
	assert( t->xEdge != NULL );
	gMul = greyScaleLevel;
	if ( gMul <= 0 ) gMul = 1;
	t->gMul = gMul;
	ctr = 0;

	/* (The original's label: a contour's end goes on to the next) */
SC_startContour:
	if ( ctr < t->numberOfContours ) {
		ptA = startPoint = t->startPoint[ctr];
		lastPoint = t->endPoint[ctr];
		if ( t->onCurve[ptA] ) {
			Ax = x[ptA] * gMul;
			Ay = y[ptA] * gMul;
			Bx = By = 0;
			ptB = -1;
		} else {
			/* Start at the last point, or halfway to it */
			Bx = x[ptA] * gMul;
			By = y[ptA] * gMul;
			ptB = lastPoint;
			if ( t->onCurve[ptB] ) {
				Ax = x[ptB] * gMul;
				Ay = y[ptB] * gMul;
			} else {
				Ax = (x[ptB] * gMul + Bx + 1) >> 1;
				Ay = (y[ptB] * gMul + By + 1) >> 1;
			}
			ptB = ptA;
			ptA = lastPoint;
		}

		for ( ;; ) {
			/* ptB, when not negative, is an off-curve point (Bx, By) */
			while ( ptB >= 0 ) {
				ptC = ptB + 1;
				if ( ptC > lastPoint ) ptC = startPoint;
				Cx = x[ptC] * gMul;
				Cy = y[ptC] * gMul;
				if ( !t->onCurve[ptC] ) {
					drawParabola( t, Ax, Ay, Bx, By, (Bx + Cx + 1) >> 1, (By + Cy + 1) >> 1 );
					if ( ptC == startPoint ) { ctr++; goto SC_startContour; }
					ptA = ptB;
					Ax = (Bx + Cx + 1) >> 1;
					Ay = (By + Cy + 1) >> 1;
					Bx = Cx;
					By = Cy;
					ptB = ptC;
				} else {
					drawParabola( t, Ax, Ay, Bx, By, Cx, Cy );
					if ( ptC == startPoint ) { ctr++; goto SC_startContour; }
					ptA = ptC;
					Ax = Cx;
					Ay = Cy;
					break;
				}
			}
			/* The lines up to the next off-curve point */
			for ( ;; ) {
				ptB = ptA + 1;
				if ( ptB > lastPoint ) ptB = startPoint;
				Bx = x[ptB] * gMul;
				By = y[ptB] * gMul;
				if ( t->onCurve[ptB] ) {
					drawLine( t, Ax, Ay, Bx, By );
					if ( ptB == startPoint ) { ctr++; goto SC_startContour; }
					ptA = ptB;
					Ax = Bx;
					Ay = By;
				} else
					break;
			}
			if ( ptB == startPoint ) { ctr++; goto SC_startContour; }
		}
	}
	ShellSort( t );
	DoNonZeroWindingRule( t );
	if ( gMul > 1 ) {
		long i, N;
		long *xEdge, *yEdge;

		xEdge = t->xEdge;
		N = t->numEdges;
		yEdge = t->yEdge;
		for ( i = 0; i < N; i++ ) {
			xEdge[i] /= gMul;
			yEdge[i] /= gMul;
		}
	}
}

/* A scan converter for an outline, with its edges found; curveType 3 for
   cubic curves */
tsiScanConv *tsi_NewScanConv( tsiMemObject *mem, short numberOfContours, short *startPtr, short *endPtr,
	long *xPtr, long *yPtr, char *onCurvePtr, char greyScaleLevel, char curveType )
{
	tsiScanConv *t = (tsiScanConv *)tsi_AllocMem( mem, sizeof( tsiScanConv ) );

	t->mem = mem;
	t->numberOfContours = numberOfContours;
	t->startPoint = startPtr;
	t->endPoint = endPtr;
	t->x = xPtr;
	t->y = yPtr;
	t->onCurve = onCurvePtr;
	t->maxEdges = 448;
	t->xEdge = (long *)tsi_AllocMem( mem, t->maxEdges * (sizeof( long ) + sizeof( long ) + sizeof( char )) );
#line 767
	assert( t->xEdge != NULL );
	t->yEdge = t->xEdge + t->maxEdges;
	t->edgeData = (char *)(t->yEdge + t->maxEdges);
	t->baseAddr = NULL;
	t->numEdges = 0;
	if ( curveType == 3 )
		Make3rdDegreeBezierEdgeList( t, greyScaleLevel );
	else
		MakeEdgeList( t, greyScaleLevel );
	return t;
}

/* Fills the bitmap from the edges: at greyScaleLevel a byte a pixel, from
   0 to 120, with xWeightIsOne lightening pairs of half-covered pixels;
   otherwise a bit a pixel, with dropout control (a span between two pixel
   centers sets the pixel nearer the glyph's middle) */
void MakeBits( tsiScanConv *t, char greyScaleLevel, char xWeightIsOne, char omitBitMap )
{
	long i, N;
	long xmin, xmax, ymin, ymax, w, h;
	long firstXEdge;
	long *xEdge = t->xEdge;
	long *yEdge = t->yEdge;
	unsigned char *baseAddr;
	long xmid, ymid;

	xmin = xmax = xEdge[0];
	ymin = ymax = yEdge[0];
	for ( i = 1; i < t->numEdges; i++ ) {
		long x = xEdge[i];
		long y = yEdge[i];

		if ( x < xmin )
			xmin = x;
		else if ( x > xmax )
			xmax = x;
		if ( y < ymin )
			ymin = y;
		else if ( y > ymax )
			ymax = y;
	}
	xmid = (xmin + xmax) >> 1;
	ymid = (ymin + ymax) >> 1;

	t->fLeft26Dot6 = xmin;
	t->left = xmin >>= 6;
	t->right = xmax = (xmax + 64) >> 6;
	t->fTop26Dot6 = ymax + 64;
	t->top = ymin >>= 6;
	t->bottom = ymax = (ymax + 64) >> 6;
	w = xmax - xmin;
	h = ymax - ymin;
	if ( greyScaleLevel == 0 )
		t->rowBytes = (w + 7) / 8;
	else
		t->rowBytes = w;
	t->baseAddr = NULL;
	if ( omitBitMap ) return;
	N = t->rowBytes * h;
	t->baseAddr = baseAddr = (unsigned char *)tsi_AllocMem( t->mem, N );
	for ( i = 0; i < N; i++ )
		baseAddr[i] = 0;

	firstXEdge = 0;
	if ( greyScaleLevel > 0 ) {
		long fac, h1;

		h1 = h - 1;
		fac = 120 / (t->gMul * 2);
		for ( i = 0; i < t->numEdges; i += 2 ) {
			long x1, x2, y, x, k;

			if ( t->edgeData[i] & X_EDGE ) {
				firstXEdge = i;
				break;
			}
			x1 = xEdge[i];
			x2 = xEdge[i + 1];
			y = yEdge[i] >> 6;
			x1 >>= 6;
			x2 >>= 6;
			x1 -= xmin;
			x2 -= xmin;
			k = (h1 - (y - ymin)) * t->rowBytes;
			baseAddr[k + x1] += ((64 - (xEdge[i] & 63)) * fac) / 64;
			baseAddr[k + x2] -= ((64 - (xEdge[i + 1] & 63)) * fac) / 64;
			for ( x = x1 + 1; x <= x2; x++ )
				baseAddr[k + x] += fac;
		}
		for ( i = firstXEdge; i < t->numEdges; i += 2 ) {
			long y1, y2, y, x, k;

			x = xEdge[i];
			y1 = yEdge[i];
			y2 = yEdge[i + 1];
			x >>= 6;
			x -= xmin;
			y1 >>= 6;
			y2 >>= 6;
			k = (h1 - (y1 - ymin)) * t->rowBytes;
			baseAddr[k + x] += ((64 - (yEdge[i] & 63)) * fac) / 64;
			k = (h1 - (y2 - ymin)) * t->rowBytes;
			baseAddr[k + x] -= ((64 - (yEdge[i + 1] & 63)) * fac) / 64;
			y = y1 + 1;
			k = (h1 - (y - ymin)) * t->rowBytes + x;
			for ( ; y <= y2; y++ ) {
				baseAddr[k] += fac;
				k -= t->rowBytes;
			}
		}
		if ( xWeightIsOne ) {
			int x, y, xLimit;
			unsigned char b0, b1;

			baseAddr = t->baseAddr;
			xLimit = t->rowBytes;
			for ( y = h; y > 0; y-- ) {
				b0 = baseAddr[0];
				for ( x = 1; x < xLimit; x++ ) {
					b1 = baseAddr[x];
					if ( (unsigned)((unsigned char)(b0 + b1) - 121) <= 89 ) {
						unsigned char d = ((unsigned char)(b0 + b1) - 120) >> 2;

						d += d >> 1;
						baseAddr[x - 1] = b0 - d;
						b1 -= d;
						baseAddr[x] = b1;
					}
					b0 = b1;
				}
				baseAddr += t->rowBytes;
			}
		}
	} else {
		for ( i = 0; i < t->numEdges; i += 2 ) {
			long x1, x2, y, k, b1, b2, bi;

			if ( t->edgeData[i] & X_EDGE ) {
				firstXEdge = i;
				break;
			}
			x1 = (xEdge[i] + 32) >> 6;
			x2 = (xEdge[i + 1] + 32) >> 6;
			if ( x1 < x2 ) {
				y = yEdge[i];
				y >>= 6;
				x1 -= xmin;
				x2 -= xmin;
				k = (h - 1 - (y - ymin)) * t->rowBytes;
				b1 = x1 >> 3;
				x2--;
				b2 = x2 >> 3;
				if ( b1 == b2 ) {
					baseAddr[k + b2] |= (0xff >> (x1 & 7)) & (0xff80 >> (x2 & 7));
				} else {
					baseAddr[k + b1] |= 0xff >> (x1 & 7);
					baseAddr[k + b2] |= 0xff80 >> (x2 & 7);
					for ( bi = b1 + 1; bi < b2; bi++ )
						baseAddr[k + bi] = 0xff;
				}
			}
		}
		/* Dropout control, for the spans shorter than a pixel */
		for ( i = 0; i < firstXEdge; i += 2 ) {
			long x1, x2, y, x, k;

			if ( xEdge[i + 1] - xEdge[i] <= 63 ) {
				y = yEdge[i] >> 6;
				x1 = xEdge[i] >> 6;
				x2 = xEdge[i + 1] >> 6;
				x1 -= xmin;
				x2 -= xmin;
				k = (h - 1 - (y - ymin)) * t->rowBytes;
				if ( !(baseAddr[k + (x1 >> 3)] & (unsigned char)(0x80 >> (x1 & 7))) &&
				     !(baseAddr[k + (x2 >> 3)] & (unsigned char)(0x80 >> (x2 & 7))) ) {
					x = xEdge[i];
					if ( x > xmid )
						x = (x + xEdge[i + 1] - 2) >> 1;
					else
						x = (x + xEdge[i + 1] + 1) >> 1;
					x >>= 6;
					x -= xmin;
					baseAddr[k + (x >> 3)] |= 0x80 >> (x & 7);
				}
			}
		}
		for ( i = firstXEdge; i < t->numEdges; i += 2 ) {
			long y1, y2, y, x, k1, k2;

			if ( yEdge[i + 1] - yEdge[i] <= 63 ) {
				x = xEdge[i];
				x >>= 6;
				x -= xmin;
				y1 = yEdge[i] >> 6;
				y2 = yEdge[i + 1] >> 6;
				k1 = (h - 1 - (y1 - ymin)) * t->rowBytes;
				k2 = (h - 1 - (y2 - ymin)) * t->rowBytes;
				if ( !(baseAddr[k1 + (x >> 3)] & (unsigned char)(0x80 >> (x & 7))) &&
				     !(baseAddr[k2 + (x >> 3)] & (unsigned char)(0x80 >> (x & 7))) ) {
					y = yEdge[i];
					if ( y > ymid )
						y = (y + yEdge[i + 1] - 2) >> 1;
					else
						y = (y + yEdge[i + 1] + 1) >> 1;
					y >>= 6;
					k1 = (h - 1 - (y - ymin)) * t->rowBytes;
					baseAddr[k1 + (x >> 3)] |= 0x80 >> (x & 7);
				}
			}
		}
	}
}

void tsi_DeleteScanConv( tsiScanConv *t )
{
	if ( t != NULL ) {
		tsi_DeAllocMem( t->mem, t->baseAddr );
		tsi_DeAllocMem( t->mem, t->xEdge );
		tsi_DeAllocMem( t->mem, t );
	}
}
