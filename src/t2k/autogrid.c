/* autogrid: T2K's auto-hinter. It analyses an outline (tangents, extrema,
   inflections, the points worth hinting, stem pairs), sets up the cvt from
   the font's global heights and stem weights, and hints a glyph by
   running hstrat97's program of TrueType-like instructions (links,
   anchors, interpolations, smoothing). (Written from libAGL's autogrid.o,
   which was built with -g: the names are its debugging information's,
   and its asserts are on the original's lines.) */

#include <assert.h>
#include "autogrid.h"

#define ONE14	16384

#define false	0

/* util.c */
extern long util_FixMul(long a, long b);
extern long util_FixDiv(long a, long b);

extern void bcopy(const void *src, void *dst, size_t n);

short ag_Abs16( short z )
{
	if ( z < 0 ) z = -z;
	return z;
}

static short ag_FDist( short dx, short dy )
{
	if ( dx < 0 ) dx = -dx;
	if ( dy < 0 ) dy = -dy;
	return dx > dy ? dx + (dy >> 1) : dy + (dx >> 1);
}

static int ag_XDist( ag_DataType *hData, int pt1, int pt2 )
{
	int dx = hData->oox[pt2] - hData->oox[pt1];

	if ( dx < 0 ) dx = -dx;
	return dx;
}

static int ag_YDist( ag_DataType *hData, int pt1, int pt2 )
{
	int dy = hData->ooy[pt2] - hData->ooy[pt1];

	if ( dy < 0 ) dy = -dy;
	return dy;
}

/* The global height (as its cvt entry) that point pt is on, or -1 */
short ag_Height( ag_DataType *hData, int pt )
{
	int i, y, tmp, min, isFigure;
	short cvtEntry, lowY;
	ag_HeightType *heights;
	int doesNotPointRight, doesNotPointtLeft, doBothHeights;

	doesNotPointRight = hData->cos_f[pt] <= 16135 && hData->cos_b[pt] <= 16135;
	doesNotPointtLeft = hData->cos_f[pt] >= -16135 && hData->cos_b[pt] >= -16135;

	if ( doesNotPointRight && doesNotPointtLeft ) return -1;

	heights = hData->gData.heights;
	lowY = hData->unitsPerEm / 4;
	min = hData->unitsPerEm / 66;
	cvtEntry = -1;
	y = hData->ooy[pt];
	isFigure = hData->isFigure;

	doBothHeights = 1;

	if ( hData->onCurve[pt] ) {
		short prev, thresHold;
		int next;

		thresHold = hData->unitsPerEm / 16;
		prev = hData->prevPt[pt];
		next = hData->nextPt[pt];

		if ( hData->onCurve[next] && ag_Abs16( hData->oox[pt] - hData->oox[next] ) > thresHold &&
			(hData->cos_f[pt] > 16322 || hData->cos_f[pt] < -16322) ) {
			doBothHeights = 0;
		} else if ( hData->onCurve[prev] && ag_Abs16( hData->oox[pt] - hData->oox[prev] ) > thresHold &&
			(hData->cos_b[pt] > 16322 || hData->cos_b[pt] < -16322) ) {
			doBothHeights = 0;
		}
	}

	for ( i = 0; i < 10; i++ ) {
		tmp = heights[i].flat;
		if ( tmp > lowY ) {
			if ( doesNotPointRight ) continue;
		} else {
			if ( doesNotPointtLeft ) continue;
		}
		if ( i == 2 || i == 6 ) {
			if ( !isFigure ) continue;
		} else {
			if ( isFigure ) continue;
		}
		tmp -= y;
		if ( tmp < 0 ) tmp = -tmp;
		if ( tmp < min ) {
			min = tmp;
			cvtEntry = (short)(i + i);
			if ( min == 0 ) break;
		}
		if ( doBothHeights ) {
			tmp = y - heights[i].round;
			if ( tmp < 0 ) tmp = -tmp;
			if ( tmp < min ) {
				min = tmp;
				cvtEntry = (short)(i + i + 1);
				if ( min == 0 ) break;
			}
		}
	}
	return cvtEntry;
}

/* Scales the vector (*A, *B) to length ONE14 */
static void ag_DoubleNorm( long *A, long *B )
{
	long tmpA, tmpB;

	if ( (tmpA = *A) == 0 ) {
		*B = *B >= 0 ? ONE14 : -ONE14;
	} else if ( (tmpB = *B) == 0 ) {
		if ( tmpA >= 0 ) *A = ONE14;
		else *A = -ONE14;
	} else {
		long root, old_root, square;

		root = tmpA < 0 ? -tmpA : tmpA;
		old_root = tmpB < 0 ? -tmpB : tmpB;

		root = root > old_root ? root + (old_root >> 1) : old_root + (root >> 1);

		tmpA = (tmpA << 14) / root;
		tmpB = (tmpB << 14) / root;
		root = ONE14;
		square = tmpA * tmpA + tmpB * tmpB;
		do {
			old_root = root;
			root = (square / old_root + old_root + 1) >> 1;
		} while ( old_root != root );
#line 254
		assert( root != 0 );
		*A = (tmpA << 14) / root;
		*B = (tmpB << 14) / root;
	}
}

/* The unit tangents forward and backward at each point (between the
   midpoints of off curve points) */
static void ag_ComputeTangents( ag_DataType *hData )
{
	int A, B, C, lastPoint, ctr;
	short xC, yC, xB, yB, xA, yA;
	long dxF, dyF, dxB, dyB;
	unsigned char *onCurve = hData->onCurve;
	short *oox = hData->oox;
	short *ooy = hData->ooy;

#line 278
	assert( hData != NULL );

	for ( ctr = 0; ctr < hData->numberOfContours; ctr++ ) {
		lastPoint = hData->endPoint[ctr];
		if ( lastPoint <= hData->startPoint[ctr] ) continue;

		B = hData->startPoint[ctr];
		A = lastPoint;
		xA = oox[A];
		yA = ooy[A];
		for ( ; B <= lastPoint; ) {
			short realX, realY;

			C = hData->nextPt[B];
			xB = oox[B];
			yB = ooy[B];
			xC = oox[C];
			yC = ooy[C];
			if ( onCurve[B] ) {
				dxF = xC - xB;
				dyF = yC - yB;
				dxB = xB - xA;
				dyB = yB - yA;
				realX = xB;
				realY = yB;
			} else {
				short x1, y1, x2, y2;

				if ( !onCurve[C] ) {
					xC = (short)(xC + xB + 1) >> 1;
					yC = (short)(yC + yB + 1) >> 1;
				}
				if ( !onCurve[A] ) {
					xA = (short)(xA + xB + 1) >> 1;
					yA = (short)(yA + yB + 1) >> 1;
				}
				x1 = (xA + xB + 1) >> 1;
				y1 = (yA + yB + 1) >> 1;
				x2 = (xB + xC + 1) >> 1;
				y2 = (yB + yC + 1) >> 1;
				dxB = dxF = x2 - x1;
				dyB = dyF = y2 - y1;
				realX = (x1 + x2 + 1) >> 1;
				realY = (y2 + y1 + 1) >> 1;
			}
			ag_DoubleNorm( &dxF, &dyF );
			hData->cos_f[B] = dxF;
			hData->sin_f[B] = dyF;
			if ( !onCurve[B] || (dxB == 0 && dxF == 0) || (dyB == 0 && dyF == 0) ) {
				hData->cos_b[B] = hData->cos_f[B];
				hData->sin_b[B] = hData->sin_f[B];
			} else {
				ag_DoubleNorm( &dxB, &dyB );
				hData->cos_b[B] = dxB;
				hData->sin_b[B] = dyB;
			}
			hData->realX[B] = realX;
			hData->realY[B] = realY;
			A = B;
			B++;
			xA = xB;
			yA = yB;
		}
	}
}

/* ag_DataType.flags */
#define X_IMPORTANT	0x0001
#define Y_IMPORTANT	0x0002
#define X_EXTREMA	0x0004
#define Y_EXTREMA	0x0008
#define X_SMOOTH_EXTREMA	0x0200	/* an on curve extremum between off curve points */
#define Y_SMOOTH_EXTREMA	0x0400
#define X_DIR_F		0x0800	/* the tangent forward is about horizontal */
#define Y_DIR_F		0x1000	/* ... or vertical */
#define X_DIR_B		0x2000	/* the tangent backward */
#define Y_DIR_B		0x4000
#define INFLECTION	0x0080
#define CORNER		0x0100

/* The y of the nearest point before pt with another y */
static short ag_PrevDifferentYValue( ag_DataType *hData, int pt )
{
	short thisY;
	short *coord = hData->ooy;
	int prevPoint, i = 128;

	thisY = coord[pt];
	prevPoint = pt;
	do {
		prevPoint = hData->prevPt[prevPoint];
	} while ( coord[prevPoint] == thisY && prevPoint != pt && i-- > 0 );
	return coord[prevPoint];
}

/* The x of the nearest point before pt with another x */
static short ag_PrevDifferentXValue( ag_DataType *hData, int pt )
{
	short thisX;
	short *coord = hData->oox;
	int prevPoint, i = 128;

	thisX = coord[pt];
	prevPoint = pt;
	do {
		prevPoint = hData->prevPt[prevPoint];
	} while ( coord[prevPoint] == thisX && prevPoint != pt && i-- > 0 );
	return coord[prevPoint];
}

static void ag_FindXandYExtrema( ag_DataType *hData )
{
	short *coord;
	unsigned short *flags = hData->flags;
	short *nextPt = hData->nextPt;
	int B, C, ctr;
	short Az, Bz, Cz;

	for ( ctr = 0; ctr < hData->numberOfContours; ctr++ ) {
		C = hData->startPoint[ctr];
		if ( hData->endPoint[ctr] > C ) {
			coord = hData->oox;
			Bz = ag_PrevDifferentXValue( hData, C );
			Cz = coord[C];

			do {
				Az = Bz;
				Bz = Cz;
				B = C;

				do {
					C = nextPt[C];
					Cz = coord[C];
				} while ( Cz == Bz && C != B );
				if ( (Bz > Cz && Bz > Az) || (Bz < Cz && Bz < Az) ) {
					flags[B] |= X_EXTREMA;
				}
			} while ( C > B );

			C = hData->startPoint[ctr];
			coord = hData->ooy;
			Bz = ag_PrevDifferentYValue( hData, C );
			Cz = coord[C];

			do {
				Az = Bz;
				Bz = Cz;
				B = C;

				do {
					C = nextPt[C];
					Cz = coord[C];
				} while ( Cz == Bz && C != B );
				if ( (Bz > Cz && Bz > Az) || (Bz < Cz && Bz < Az) ) {
					flags[B] |= Y_EXTREMA;
				}
			} while ( C > B );
		}
	}
}

/* Marks the inflection points: where the outline's curvature changes
   sign, between two stretches that each turn more than a little */
static void ag_FindInflections( ag_DataType *hData )
{
	int A, B, C, ctr, lastPoint, beginPt;
	int oldA, oldB, oldC, point;
	long crossProduct, oldCrossProduct;
	long dx1, dy1, dx2, dy2;
	int sign1, sign2;
	long limit;
	unsigned short *flags = hData->flags;
	short *nextPt = hData->nextPt;
	int pointCount, limitCount;

	limit = hData->unitsPerEm / 256;
	if ( limit == 0 ) limit = 1;

	C = B = 0;
	for ( ctr = 0; ctr < hData->numberOfContours; ctr++ ) {
		lastPoint = hData->endPoint[ctr];
		if ( lastPoint <= hData->startPoint[ctr] + 1 ) continue;

		/* a point with a clear turn to start from */
		B = hData->startPoint[ctr];
		A = hData->prevPt[B];
		for ( crossProduct = 0; B <= lastPoint; ) {
			C = nextPt[B];
			dx1 = hData->oox[B] - hData->oox[A];
			dy1 = hData->ooy[B] - hData->ooy[A];
			dx2 = hData->oox[C] - hData->oox[B];
			dy2 = hData->ooy[C] - hData->ooy[B];

			if ( !(flags[B] & CORNER) ) {
				crossProduct = dx1*dy2 - dx2*dy1;
				crossProduct = crossProduct / (ag_FDist( dx1+dx2, dy1+dy2 ) + 1);
				if ( crossProduct < -limit || crossProduct > limit ) break;
			}
			A = B; B++;
		}
		if ( crossProduct == 0 ) {
			/* or any turn */
			B = hData->startPoint[ctr];
			A = hData->prevPt[B];
			for ( ; B <= lastPoint; ) {
				C = nextPt[B];
				dx1 = hData->oox[B] - hData->oox[A];
				dy1 = hData->ooy[B] - hData->ooy[A];
				dx2 = hData->oox[C] - hData->oox[B];
				dy2 = hData->ooy[C] - hData->ooy[B];

				crossProduct = dx1*dy2 - dx2*dy1;
				crossProduct = crossProduct / (ag_FDist( dx1+dx2, dy1+dy2 ) + 1);
				if ( crossProduct != 0 ) break;
				A = B; B++;
			}
		}
		if ( B > lastPoint ) continue;

		oldA = A;
		oldB = B;
		oldC = C;
		oldCrossProduct = crossProduct;
		sign2 = oldCrossProduct >= 0 ? 1 : -1;
		beginPt = B;
		do {
			A = hData->prevPt[B];
			C = nextPt[B];
			dx1 = hData->oox[B] - hData->oox[A];
			dy1 = hData->ooy[B] - hData->ooy[A];
			dx2 = hData->oox[C] - hData->oox[B];
			dy2 = hData->ooy[C] - hData->ooy[B];

			crossProduct = dx1*dy2 - dx2*dy1;
			crossProduct = crossProduct / (ag_FDist( dx1+dx2, dy1+dy2 ) + 1);
			sign1 = crossProduct >= 0 ? 1 : -1;

			if ( crossProduct != 0 && (crossProduct < -limit || crossProduct > limit) ) {
				if ( sign1 != sign2 && (oldCrossProduct < -limit || oldCrossProduct > limit) ) {
					if ( !((flags[oldA] | flags[oldB] | flags[oldC]) & CORNER) &&
						 !((flags[A] | flags[B] | flags[C]) & CORNER) ) {
						/* the middle point from oldA to C */
						for ( pointCount = 0, point = oldA; point != C; pointCount++ ) {
							point = nextPt[point];
						}
						limitCount = (pointCount + 1) / 2;
						for ( point = oldA, pointCount = 0; pointCount < limitCount; pointCount++ ) {
							point = nextPt[point];
						}
						if ( !(flags[point] & CORNER) ) {
							flags[point] |= INFLECTION;
						}
					}
				}
				oldA = A;
				oldB = B;
				oldC = C;
				oldCrossProduct = crossProduct;
				sign2 = sign1;
			}
			if ( flags[B] & CORNER ) {
				oldCrossProduct = 0;
			}
			B = nextPt[B];
		} while ( B != beginPt );
	}
}

/* Flags the points that matter: extrema, corners, the tangents' directions,
   inflections, and the ends of long straight stretches */
static void ag_MarkPoints( ag_DataType *hData )
{
	int point, nextPt, prevPt, lastPoint, limit, bigDistance;
	unsigned short *flags = hData->flags;
	unsigned char *onCurve = hData->onCurve;
	int limit1000 = hData->unitsPerEm / 1000 + 1;
	long dist;

	lastPoint = hData->endPoint[hData->numberOfContours-1];

	/* and the two phantom points */
	for ( point = lastPoint + 2; point >= 0; point-- ) {
		flags[point] = 0;
	}

	ag_FindXandYExtrema( hData );

	/* move an extremum off curve to an on curve point next to it */
	for ( point = lastPoint; point >= 0; point-- ) {
		if ( !onCurve[point] ) {
			nextPt = hData->nextPt[point];
			prevPt = hData->prevPt[point];
			if ( flags[point] & X_EXTREMA ) {
				dist = hData->oox[point] - hData->oox[nextPt]; if ( dist < 0 ) dist = -dist;
				if ( onCurve[nextPt] && dist <= limit1000 ) {
					flags[point] &= ~X_EXTREMA;
					flags[nextPt] |= X_EXTREMA;
				}
				dist = hData->oox[point] - hData->oox[prevPt]; if ( dist < 0 ) dist = -dist;
				if ( onCurve[prevPt] && dist <= limit1000 ) {
					flags[point] &= ~X_EXTREMA;
					flags[prevPt] |= X_EXTREMA;
				}
			}
			if ( flags[point] & Y_EXTREMA ) {
				dist = hData->ooy[point] - hData->ooy[nextPt]; if ( dist < 0 ) dist = -dist;
				if ( onCurve[nextPt] && dist <= limit1000 ) {
					flags[point] &= ~Y_EXTREMA;
					flags[nextPt] |= Y_EXTREMA;
				}
				dist = hData->ooy[point] - hData->ooy[prevPt]; if ( dist < 0 ) dist = -dist;
				if ( onCurve[prevPt] && dist <= limit1000 ) {
					flags[point] &= ~Y_EXTREMA;
					flags[prevPt] |= Y_EXTREMA;
				}
			}
		}
	}

	for ( point = lastPoint; point >= 0; point-- ) {
		if ( (hData->cos_f[point]*hData->cos_b[point] + hData->sin_f[point]*hData->sin_b[point]) >> 14 <= 16322 ) {
			flags[point] |= CORNER;
		}

		if ( hData->cos_f[point] > 16322 || hData->cos_f[point] < -16322 ) {
			flags[point] |= X_DIR_F;
		} else if ( hData->sin_f[point] > 16322 || hData->sin_f[point] < -16322 ) {
			flags[point] |= Y_DIR_F;
		}
		if ( hData->cos_b[point] > 16322 || hData->cos_b[point] < -16322 ) {
			flags[point] |= X_DIR_B;
		} else if ( hData->sin_b[point] > 16322 || hData->sin_b[point] < -16322 ) {
			flags[point] |= Y_DIR_B;
		}
	}

	limit = (hData->unitsPerEm >> 7) + 1;
	for ( point = lastPoint; point >= 0; point-- ) {
		if ( flags[point] & CORNER ) continue;

		nextPt = hData->nextPt[point];
		prevPt = hData->prevPt[point];
		if ( onCurve[point] ) {
			if ( flags[point] & X_EXTREMA ) {
				if ( !onCurve[nextPt] && ag_XDist( hData, point, nextPt ) < limit && !onCurve[prevPt] && ag_XDist( hData, point, prevPt ) < limit ) {
					flags[point] |= X_SMOOTH_EXTREMA;
				}
			}
			if ( flags[point] & Y_EXTREMA ) {
				if ( !onCurve[nextPt] && ag_YDist( hData, point, nextPt ) < limit && !onCurve[prevPt] && ag_YDist( hData, point, prevPt ) < limit ) {
					flags[point] |= Y_SMOOTH_EXTREMA;
				}
			}
		} else {
			if ( flags[point] & X_EXTREMA ) {
				if ( (!onCurve[nextPt] && ag_XDist( hData, point, nextPt ) < limit) || (!onCurve[prevPt] && ag_XDist( hData, point, prevPt ) < limit) ) {
					flags[point] |= X_SMOOTH_EXTREMA;
				}
			}
			if ( flags[point] & Y_EXTREMA ) {
				if ( (!onCurve[nextPt] && ag_YDist( hData, point, nextPt ) < limit) || (!onCurve[prevPt] && ag_YDist( hData, point, prevPt ) < limit) ) {
					flags[point] |= Y_SMOOTH_EXTREMA;
				}
			}
		}
	}

	ag_FindInflections( hData );

	for ( point = lastPoint + 2; point >= 0; point-- ) {
		if ( flags[point] & (X_EXTREMA | CORNER) ) {
			flags[point] |= X_IMPORTANT;
		}
		if ( flags[point] & (Y_EXTREMA | CORNER) ) {
			flags[point] |= Y_IMPORTANT;
		}
	}
	/* the phantom points */
	flags[lastPoint+1] |= X_IMPORTANT;
	flags[lastPoint+2] |= X_IMPORTANT;

	/* the ends of long straight lines */
	bigDistance = hData->unitsPerEm / 10;
	for ( point = lastPoint; point >= 0; point-- ) {
		nextPt = hData->nextPt[point];
		if ( onCurve[point] && onCurve[nextPt] ) {
			short dx, dy, length;

			dx = hData->oox[point] - hData->oox[nextPt];
			dy = hData->ooy[point] - hData->ooy[nextPt];
			length = ag_FDist( dx, dy );
			if ( length >= bigDistance ) {
				if ( hData->cos_f[point] >= -715 && hData->cos_f[point] <= 715 ) {
					flags[point] |= X_IMPORTANT;
					flags[nextPt] |= X_IMPORTANT;
				} else if ( hData->sin_f[point] >= -715 && hData->sin_f[point] <= 715 ) {
					flags[point] |= Y_IMPORTANT;
					flags[nextPt] |= Y_IMPORTANT;
				} else {
					flags[point] |= X_IMPORTANT | Y_IMPORTANT;
					flags[nextPt] |= X_IMPORTANT | Y_IMPORTANT;
				}
			}
		}
	}
}

/* Whether pt2, across the outline's black from pt1 (whose tangent is
   (xProj1, yProj1)), has a tangent about opposite */
static int ag_BlackAndParallell( ag_DataType *hData, int pt1, int pt2, long xProj1, long yProj1 )
{
	long dx, dy, xProj2, yProj2;

	dx = hData->oox[pt2] - hData->oox[pt1];
	dy = hData->ooy[pt2] - hData->ooy[pt1];

	if ( yProj1*dx - xProj1*dy > 0 ) {
		xProj2 = hData->cos_f[pt2];
		yProj2 = hData->sin_f[pt2];

		if ( yProj2*dx - xProj2*dy < 0 && (xProj1*xProj2 + yProj1*yProj2) >> 14 <= -15892 ) return 1;

		xProj2 = hData->cos_b[pt2];
		yProj2 = hData->sin_b[pt2];

		if ( yProj2*dx - xProj2*dy < 0 && (xProj1*xProj2 + yProj1*yProj2) >> 14 <= -15892 ) return 1;
	}
	return 0;
}

/* For each important point, the nearest point across the black with a
   tangent about opposite, forward and backward */
static void ag_FindPointPairs( ag_DataType *hData )
{
	int pt1, pt2, searchPointCount;
	unsigned short flags1;
	long dist, forwardPenalty, backwardPenalty, fDist, xDist, yDist;
	short i, j;
	long xProj1F, yProj1F, xProj1B, yProj1B;
	int straight, p2InX, p2InY;
	unsigned short *flags = hData->flags;

	pt2 = hData->endPoint[hData->numberOfContours-1];

	for ( searchPointCount = 0, pt1 = 0; pt1 <= pt2; pt1++ ) {
		hData->forwardAngleOrthogonalPair[pt1] = -1;
		hData->backwardAngleOrthogonalPair[pt1] = -1;

		if ( (flags[pt1] & (X_IMPORTANT | Y_IMPORTANT | INFLECTION)) && (flags[pt1] & (X_DIR_F | Y_DIR_F | X_DIR_B | Y_DIR_B)) &&
			 hData->nextPt[pt1] != pt1 ) {
			hData->searchPoints[searchPointCount++] = pt1;
		}
	}

	for ( i = 0; i < searchPointCount; i++ ) {
		pt1 = hData->searchPoints[i];
		flags1 = flags[pt1];

		xProj1F = hData->cos_f[pt1];
		yProj1F = hData->sin_f[pt1];
		xProj1B = hData->cos_b[pt1];
		yProj1B = hData->sin_b[pt1];

		straight = xProj1B == xProj1F && yProj1B == yProj1F;
		forwardPenalty = backwardPenalty = 0x7fff;

		for ( j = 0; j < searchPointCount; j++ ) {
			pt2 = hData->searchPoints[j];

			if ( pt2 != pt1 ) {
				int flags2 = flags[pt2];

				p2InX = flags2 & (X_DIR_F | X_DIR_B);
				p2InY = flags2 & (Y_DIR_F | Y_DIR_B);

				if ( (p2InX && (flags1 & (X_DIR_F | X_DIR_B))) || (p2InY && (flags1 & (Y_DIR_F | Y_DIR_B))) ) {
					xDist = hData->realX[pt2] - hData->realX[pt1];
					yDist = hData->realY[pt2] - hData->realY[pt1];

					fDist = xDist; if ( fDist < 0 ) fDist = -fDist;
					dist = yDist; if ( dist < 0 ) dist = -dist;
					fDist = fDist > dist ? (fDist >> 1) + (dist >> 2) : (fDist >> 2) + (dist >> 1);

					if ( fDist < forwardPenalty ) {
						if ( (p2InX && (flags1 & X_DIR_F)) || (p2InY && (flags1 & Y_DIR_F)) ) {
							dist = (xDist * -yProj1F + xProj1F * yDist) >> 14;
							if ( dist < 0 ) dist = -dist;
							dist += fDist;

							if ( dist < forwardPenalty && ag_BlackAndParallell( hData, pt1, pt2, xProj1F, yProj1F ) ) {
								forwardPenalty = dist;
								hData->forwardAngleOrthogonalPair[pt1] = pt2;
							}
						}
					}

					if ( !straight && fDist < backwardPenalty ) {
						if ( (p2InX && (flags1 & X_DIR_B)) || (p2InY && (flags1 & Y_DIR_B)) ) {
							dist = (xDist * -yProj1B + xProj1B * yDist) >> 14;
							if ( dist < 0 ) dist = -dist;
							dist += fDist;

							if ( dist < backwardPenalty && ag_BlackAndParallell( hData, pt1, pt2, xProj1B, yProj1B ) ) {
								backwardPenalty = dist;
								hData->backwardAngleOrthogonalPair[pt1] = pt2;
							}
						}
					}
				}
			}
		}
		if ( straight ) {
			hData->backwardAngleOrthogonalPair[pt1] = hData->forwardAngleOrthogonalPair[pt1];
		}
	}
}

#define Y_HEIGHT	0x0040	/* on one of the global heights */

/* The outline's analysis: contours closed, tangents, the points that
   matter, stem pairs, and the points on the global heights */
static void ag_AnalyzeChar( ag_DataType *hData )
{
	int A, B, C, ctr, lastPoint, firstPoint;
	short *prevPt = hData->prevPt;
	short *nextPt = hData->nextPt;
	unsigned short *flags;

	for ( ctr = 0; ctr < hData->numberOfContours; ctr++ ) {
		lastPoint = hData->endPoint[ctr];
		firstPoint = hData->startPoint[ctr];

		if ( lastPoint != firstPoint ) {
			B = firstPoint; A = lastPoint;

			while ( C = B + 1, B <= lastPoint ) {
				prevPt[B] = A;
				nextPt[B] = C;
				A = B;
				B = C;
			}
			nextPt[lastPoint] = firstPoint;
		} else {
			prevPt[lastPoint] = lastPoint;
			nextPt[lastPoint] = lastPoint;
		}
	}

	ag_ComputeTangents( hData );

	ag_MarkPoints( hData );

	ag_FindPointPairs( hData );

	flags = hData->flags;
	for ( ctr = 0; ctr < hData->numberOfContours; ctr++ ) {
		lastPoint = hData->endPoint[ctr];
		if ( lastPoint > hData->startPoint[ctr] ) {
			for ( B = hData->startPoint[ctr]; B <= lastPoint; B++ ) {
				if ( (flags[B] & Y_IMPORTANT) && ag_Height( hData, B ) >= 0 ) {
					flags[B] |= Y_HEIGHT;
				}
			}
		}
	}
}

void ag_MoveDirectRelativePointInPositiveDirection( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, int from, int to, short doX );
void ag_MoveDirectRelativePointInNegativeDirection( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, int from, int to, short doX );
short ag_GetCvtNumber( ag_DataType *hData, short doX, short doY, short doD, long dist );

/* Links point to to point from, by a cvt distance if one fits, or else
   by its own distance */
void ag_LINK( ag_DataType *hData, ag_ElementType *elem, short *ooz, short doX, short doY, short minDist, short round, char c1, char c2, int from, int to )
{
	int pos;
	long dist;
	short cvtNumber;

	dist = ooz[to] - ooz[from];
	if ( dist >= 0 ) {
		pos = 1;
	} else {
		dist = -dist;
		pos = 0;
	}

	cvtNumber = ag_GetCvtNumber( hData, doX, doY, 0, dist );
	if ( cvtNumber >= 0 ) {
		(pos ? ag_MoveDirectRelativePointInPositiveDirection : ag_MoveDirectRelativePointInNegativeDirection)( hData, elem, cvtNumber, from, to, doX );
	} else {
		(doX ? ag_MDRPX : ag_MDRPY)( hData, elem, -1, 1, minDist, round, c1, c2, from, to );
	}
}

/* Places point to between points anchor and from in proportion to
   their original distances (in 26.6 at the current size) */
void ag_ADJUST( ag_DataType *hData, ag_ElementType *elem, short doX, short doY, short anchor, short from, short to )
{
	long dist1, value1, dist2, value2;
	long *z1;
	short *ooz1;
	long multiplier;
	short UPEM;

	UPEM = hData->unitsPerEm;

	if ( doX ) {
		multiplier = hData->xPixelsPerEm << 6;
		ooz1 = hData->oox;

		z1 = elem->x;
	} else {
		multiplier = hData->yPixelsPerEm << 6;
		ooz1 = hData->ooy;
		z1 = elem->y;
	}

	dist1 = ooz1[to] - ooz1[from];
	dist2 = ooz1[to] - ooz1[anchor];
	dist1 *= multiplier;
	dist2 *= multiplier;

	dist1 += UPEM >> 1; dist2 += UPEM >> 1;
	dist1 /= UPEM;
	dist2 /= UPEM;

	dist1 = (dist1 * hData->storage[10] + 32) >> 6;
	dist2 = (dist2 * hData->storage[10] + 32) >> 6;
	dist1 /= 64;
	dist2 /= 64;

	value1 = z1[from] + dist1;
	value2 = z1[anchor] + dist2;

	if ( hData->storage[11] == 0 ) {
		if ( value2 >= value1 ) {
			value2 -= 64;
			if ( value2 < value1 ) value2 = value1;
		} else {
			value2 += 64;
			if ( value2 > value1 ) value2 = value1;
		}
	}
	if ( hData->fontType == 2 ) {
		z1[to] = (value1 + value2 + 1) / 2;
	} else {
		z1[to] = (value2 + value1 + value1 + 1) / 3;
	}

	z1[to] += 32;
	z1[to] &= ~63;
}

/* Rounds the advance width, and moves the left sidebearing point or the
   right one by a pixel when that balances the sidebearings better */
void ag_ADJUSTSPACING( ag_DataType *hData, ag_ElementType *elem, long lsbPoint, long minPoint, long maxPoint, long rsbPoint )
{
	long lsb1, rsb1, ws1, aw1, lsb2, rsb2, ws2;
	long *x, *ox;
	long xLSB, xRSB;

	x = elem->x;
	ox = hData->ox;

	xLSB = x[lsbPoint];
	xRSB = x[rsbPoint];
	xRSB += 32;
	xRSB &= ~63;

	aw1 = xRSB - xLSB;
	lsb1 = ox[minPoint] - ox[lsbPoint];
	rsb1 = ox[rsbPoint] - ox[maxPoint];
	if ( aw1 > 191 && lsb1 > -8 && rsb1 > -8 ) {
		ws1 = lsb1 + rsb1;

		lsb2 = x[minPoint] - xLSB;
		rsb2 = xRSB - x[maxPoint];
		ws2 = lsb2 + rsb2;

		if ( (rsb2 < 32 && ws2 < ws1 - 7) || (rsb2 >= 32 && ws2 < ws1 - 32) ) {
			xRSB += 64;
		} else if ( ws2 > ws1 + 57 ) {
			x[lsbPoint] += 64;
		} else if ( (rsb2 >= 32 ? rsb2 <= rsb1 - 25 : rsb2 <= rsb1) && lsb2 > lsb1 + 25 ) {
			x[lsbPoint] += 64;
			xRSB += 64;
		}
	}

	x[rsbPoint] = xRSB;
}

void ag_INIT_STORE( ag_DataType *hData )
{
	hData->storage[10] = 4096;
	hData->storage[9] = 2048;
	hData->storage[8] = 8192;
	hData->storage[11] = 0;
}

long ag_ModifyHeightGoal( ag_DataType *hData, short cvtNumber, long currentValue );

/* Moves point ptA to its global height, rounded; if that moves it, nudges
   the stroke weight scale (storage 10) halfway towards keeping it, up to
   14 times, and reports it in storage 13 */
void AG_CHECK_AND_TWEAK( ag_DataType *hData, ag_ElementType *elem, short doX, short cvtNumber, short ptA )
{
	long coord, goal;
	long *oz1, *z1;

	if ( doX ) {
		z1 = elem->x; oz1 = hData->ox;
	} else {
		z1 = elem->y;
		oz1 = hData->oy;
	}

	coord = z1[ptA];
	goal = ag_ModifyHeightGoal( hData, cvtNumber, oz1[ptA] );
	goal += 32;
	goal &= ~63;

	coord -= goal;
	hData->storage[12] = coord; if ( coord != 0 && hData->storage[11] <= 13 ) {
		if ( hData->storage[11] != 0 ) {
			if ( coord > 0 ) {
				hData->storage[8] = hData->storage[10];
				hData->storage[10] = (hData->storage[10] + hData->storage[9]) / 2;
			} else {
				hData->storage[9] = hData->storage[10];
				hData->storage[10] = (hData->storage[10] + hData->storage[8]) / 2;
			}
		}

		hData->storage[11]++;
		hData->storage[13] = 1;
		return;
	}
	z1[ptA] = goal;
	ag_INIT_STORE( hData );
	hData->storage[13] = 0;
}

void ag_ASSURE_AT_LEAST_EQUAL( ag_DataType *hData, ag_ElementType *elem, short doX, short prev, short point )
{
	long *z1 = doX ? elem->x : elem->y;

	if ( z1[point] < z1[prev] ) {
		z1[point] = z1[prev];
	}
}

void ag_ASSURE_AT_MOST_EQUAL( ag_DataType *hData, ag_ElementType *elem, short doX, short prev, short point )
{
	long *z1 = doX ? elem->x : elem->y;

	if ( z1[point] > z1[prev] ) {
		z1[point] = z1[prev];
	}
}

void ag_ASSURE_AT_MOST_EQUAL2( ag_DataType *hData, ag_ElementType *elem, short doX, short prev, short point1, short point2 )
{
	long *z1 = doX ? elem->x : elem->y;

	if ( z1[point1] > z1[prev] ) {
		short delta = z1[point1] - z1[prev];

		z1[point1] -= delta;
		z1[point2] -= delta;
	}
}

/* A height's goal: the cvt's value, if the point is within 1.5 pixels
   of it */
long ag_ModifyHeightGoal( ag_DataType *hData, short cvtNumber, long currentValue )
{
	long newGoal, goal;

	newGoal = currentValue;
	if ( cvtNumber != 9999 ) {
		goal = hData->cvt[cvtNumber];
		if ( newGoal > goal ) {
			newGoal -= 96;
			if ( goal > newGoal ) newGoal = goal;
		} else {
			newGoal += 96;
			if ( goal < newGoal ) newGoal = goal;
		}
	}
	return newGoal;
}

/* A stem weight's goal: within 42/64 of a pixel of the current value */
long ag_ModifyWeightGoal( long goal, long currentValue )
{
	long newGoal;

	if ( currentValue > goal ) {
		newGoal = currentValue - 42;
		if ( goal > newGoal ) newGoal = goal;
	} else {
		newGoal = currentValue + 42;
		if ( goal < newGoal ) newGoal = goal;
	}
	return newGoal;
}

static long ag_ModifyCvtGoal( long goal, long currentValue )
{
	long diff, newGoal;

	newGoal = currentValue;
	diff = goal - currentValue;
	if ( diff < 0 ) diff = -diff;
	if ( diff <= 32 ) {
		newGoal = goal;
	}
	return newGoal;
}

void ag_SVTCA_X( ag_DataType *hData )
{
}

void ag_SVTCA_Y( ag_DataType *hData )
{
}

/* Move direct relative point: ptB at its scaled original distance from
   ptA (a stem weight from the cvt if cvtNumber >= 0), rounded */
void ag_MDRPX( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, short move, short minDist, short round, char c1, char c2, int ptA, int ptB )
{
	long dist;
	short sign;
	long *x;

	dist = hData->oox[ptB] - hData->oox[ptA];
	dist = (dist << 6) * hData->xPixelsPerEm;
	dist += hData->unitsPerEm >> 1;
	dist /= hData->unitsPerEm;

	sign = 1;
	if ( dist < 0 ) {
		dist = -dist;
		sign = -1;
	}

	if ( hData->strat98 ) {
		if ( dist < 32 && minDist ) {
			dist <<= 1;
			if ( dist > 32 ) {
				dist = 32;
			}
		}
	} else {
		if ( cvtNumber >= 0 ) {
			dist = ag_ModifyWeightGoal( hData->cvt[cvtNumber], dist );
		}
		dist += 32;
		dist &= ~63;
		if ( dist == 0 && minDist ) {
			dist = 64;
		}
	}

	x = elem->x;
	x[ptB] = x[ptA] + dist * sign;
}

void ag_MDRPY( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, short move, short minDist, short round, char c1, char c2, int ptA, int ptB )
{
	long dist, dist2;
	short sign;
	long *y;

	dist = hData->ooy[ptB] - hData->ooy[ptA];
	dist = (dist << 6) * hData->yPixelsPerEm;
	dist += hData->unitsPerEm >> 1;
	dist /= hData->unitsPerEm;

	sign = 1;
	if ( dist < 0 ) {
		dist = -dist;
		sign = -1;
	}

	y = elem->y;

	dist2 = dist;
	if ( cvtNumber >= 0 ) {
		dist2 = ag_ModifyWeightGoal( hData->cvt[cvtNumber], dist );
	}

	if ( hData->strat98 ) {
		if ( dist2 > 35 ) {
			if ( hData->fontType != 2 ) {
				dist = dist2 + 32; dist &= ~63;
			}
		}
	} else {
		dist = dist2 + 32;
		dist &= ~63;
		if ( dist == 0 && minDist ) {
			dist = 64;
		}
	}

	y[ptB] = y[ptA] + dist * sign;
}

/* Move direct absolute point: rounds point */
void ag_MDAPX( ag_DataType *hData, ag_ElementType *elem, short round, int point )
{
	if ( round ) {
		long tmp;
		tmp = elem->x[point] + 32;
		elem->x[point] = tmp & ~63;
	}
}

void ag_MDAPY( ag_DataType *hData, ag_ElementType *elem, short round, int point )
{
	if ( round ) {
		long tmp;
		tmp = elem->y[point] + 32;
		elem->y[point] = tmp & ~63;
	}
}

/* Move indirect absolute point: point to its height from the cvt, rounded */
void ag_MIAPX( ag_DataType *hData, ag_ElementType *elem, short round, int point, short cvtNumber )
{
	if ( round ) {
		long *x = elem->x, tmp;

		tmp = ag_ModifyHeightGoal( hData, cvtNumber, x[point] );
		tmp += 32;
		x[point] = tmp & ~63;
	}
}

void ag_MIAPY( ag_DataType *hData, ag_ElementType *elem, short round, int point, short cvtNumber )
{
	if ( round ) {
		long *y = elem->y, tmp;

		tmp = ag_ModifyHeightGoal( hData, cvtNumber, y[point] );
		tmp += 32;
		y[point] = tmp & ~63;
	}
}

/* Interpolates point B between points A and C */
void ag_IPPointX( ag_DataType *hData, ag_ElementType *elem, int A, int B, int C )
{
	long oDist;
	short *oox = elem->oox;
	long *x = elem->x;

	oDist = oox[C] - oox[A];

	x[B] = x[A] + ((oox[B] - oox[A]) * (x[C] - x[A]) + (oDist >> 1)) / oDist;
}

void ag_IPPointY( ag_DataType *hData, ag_ElementType *elem, int A, int B, int C )
{
	long oDist;
	short *ooy = elem->ooy;
	long *y = elem->y;

	oDist = ooy[C] - ooy[A];

	y[B] = y[A] + ((ooy[B] - ooy[A]) * (y[C] - y[A]) + (oDist >> 1)) / oDist;
}

#define X_TOUCHED	0x0010
#define Y_TOUCHED	0x0020

/* Interpolates the untouched points of each contour between the touched
   ones around them (or shifts them, between touched points at one x) */
void ag_XSmooth( ag_DataType *hData, ag_ElementType *elem )
{
	int A, B, ctr, lastPoint, startPt, beginPt;
	short *nextPt = hData->nextPt;
	unsigned short *flags = hData->flags;
	long oldStartX, newstartX, multiplier, divider;

	for ( ctr = 0; ctr < elem->contourCount; ctr++ ) {
		lastPoint = elem->ep[ctr];
		if ( lastPoint > elem->sp[ctr] ) {
			B = elem->sp[ctr];
			while ( !(flags[B] & X_TOUCHED) && B <= lastPoint ) {
				B++;
			}
			if ( B > lastPoint ) continue;
			beginPt = B;
			do {
				startPt = B;
				B = nextPt[startPt];
				while ( !(flags[B] & X_TOUCHED) ) B = nextPt[B];

				oldStartX = hData->ox[startPt];
				newstartX = elem->x[startPt];
				divider = oldStartX - hData->ox[B];
				if ( divider == 0 ) {
					divider = newstartX - oldStartX;
					for ( A = nextPt[startPt]; A != B; A = nextPt[A] ) {
						elem->x[A] += divider;
					}

				} else {
					multiplier = newstartX - elem->x[B];
					if ( multiplier < -0x2000 || multiplier > 0x2000 ) {
						multiplier = util_FixDiv( multiplier, divider );
						for ( A = nextPt[startPt]; A != B; A = nextPt[A] ) {
							elem->x[A] = util_FixMul( hData->ox[A] - oldStartX, multiplier ) + newstartX;
						}
					} else {
						for ( A = nextPt[startPt]; A != B; A = nextPt[A] ) {
							elem->x[A] = (hData->ox[A] - oldStartX) * multiplier / divider + newstartX;
						}
					}
				}

			} while ( B != beginPt );
		}
	}
}

void ag_YSmooth( ag_DataType *hData, ag_ElementType *elem )
{
	int A, B, ctr, lastPoint, startPt, beginPt;
	short *nextPt = hData->nextPt;
	unsigned short *flags = hData->flags;
	long oldStartY, newstartY, multiplier, divider;

	for ( ctr = 0; ctr < elem->contourCount; ctr++ ) {
		lastPoint = elem->ep[ctr];
		if ( lastPoint > elem->sp[ctr] ) {
			B = elem->sp[ctr];
			while ( !(flags[B] & Y_TOUCHED) && B <= lastPoint ) {
				B++;
			}
			if ( B > lastPoint ) continue;
			beginPt = B;
			do {
				startPt = B;
				B = nextPt[startPt];
				while ( !(flags[B] & Y_TOUCHED) ) B = nextPt[B];

				oldStartY = hData->oy[startPt];
				newstartY = elem->y[startPt];
				divider = oldStartY - hData->oy[B];
				if ( divider == 0 ) {
					divider = newstartY - oldStartY;
					for ( A = nextPt[startPt]; A != B; A = nextPt[A] ) {
						elem->y[A] += divider;
					}

				} else {
					multiplier = newstartY - elem->y[B];
					if ( multiplier < -0x2000 || multiplier > 0x2000 ) {
						multiplier = util_FixDiv( multiplier, divider );
						for ( A = nextPt[startPt]; A != B; A = nextPt[A] ) {
							elem->y[A] = util_FixMul( hData->oy[A] - oldStartY, multiplier ) + newstartY;
						}
					} else {
						for ( A = nextPt[startPt]; A != B; A = nextPt[A] ) {
							elem->y[A] = (hData->oy[A] - oldStartY) * multiplier / divider + newstartY;
						}
					}
				}

			} while ( B != beginPt );
		}
	}
}

void ag_MoveDirectRelativePointInPositiveDirection( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, int from, int to, short doX )
{
	(doX ? ag_MDRPX : ag_MDRPY)( hData, elem, cvtNumber, 0, 1, 1, 'G', 'r', from, to );
}

void ag_MoveDirectRelativePointInNegativeDirection( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, int from, int to, short doX )
{
	(doX ? ag_MDRPX : ag_MDRPY)( hData, elem, cvtNumber, 0, 1, 1, 'G', 'r', from, to );
}

/* Places from and to symmetrically about their middle at a stem weight
   (from the cvt if cvtNumber >= 0), at least minDist */
void ag_BiDirectionalLink( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, short minDist, int from, int to, short doX )
{
	long distAB, goal, delta;
	long *coord;

	if ( doX ) {
		distAB = (short)(hData->ox[to] - hData->ox[from]);

		coord = elem->x;
	} else {
		distAB = (short)(hData->oy[to] - hData->oy[from]);
		coord = elem->y;
	}

#line 2893
	assert( distAB >= 0 );
	goal = distAB;
	if ( cvtNumber >= 0 ) {
		goal = ag_ModifyWeightGoal( hData->cvt[cvtNumber], distAB );
	}
	goal += 32;
	goal &= ~63;
	if ( goal < minDist ) goal = minDist;

	delta = (short)((goal - distAB) / 2);

	delta = coord[from] - delta;
	delta += 32;
	coord[from] = delta & ~63;
	coord[to] = coord[from] + goal;
}

void ag_BiDirectionalLinkWithCvt( ag_DataType *hData, ag_ElementType *elem, short cvtNumber, int from, int to, short doX )
{
	ag_BiDirectionalLink( hData, elem, cvtNumber, 64, from, to, doX );
}

/* The stem weight cvt entry closest to dist, within half the weight of
   it, or -1 */
short ag_GetCvtNumber( ag_DataType *hData, short doX, short doY, short doD, long dist )
{
	long delta, minDelta;
	int i, best_i;
	short cvtNumber, maxW, minW;

	best_i = -1;

	minDelta = 0x7fff; cvtNumber = best_i;
	if ( doX ) {
		for ( i = 0; i < 12; i++ ) {
			if ( hData->gData.xWeight[i] != 0 ) {
				maxW = hData->gData.xWeight[i] + (hData->gData.xWeight[i] >> 1);
				minW = hData->gData.xWeight[i] - (hData->gData.xWeight[i] >> 1);
				delta = (short)(hData->gData.xWeight[i] - dist);
				if ( delta < 0 ) delta = (short)-delta;
				if ( delta < minDelta && dist >= minW && dist <= maxW ) {
					minDelta = delta;
					best_i = i;
				}
			}
		}

		if ( best_i >= 0 ) {
			cvtNumber = (short)(best_i + 72);
		}
	} else if ( doY ) {
		for ( i = 0; i < 12; i++ ) {
			if ( hData->gData.yWeight[i] != 0 ) {
				maxW = hData->gData.yWeight[i] + (hData->gData.yWeight[i] >> 1);
				minW = hData->gData.yWeight[i] - (hData->gData.yWeight[i] >> 1);
				delta = (short)(hData->gData.yWeight[i] - dist);
				if ( delta < 0 ) delta = (short)-delta;
				if ( delta < minDelta && dist >= minW && dist <= maxW ) {
					minDelta = delta;
					best_i = i;
				}
			}
		}

		if ( best_i >= 0 ) {
			cvtNumber = (short)(best_i + 84);
		}
	}
	return cvtNumber;
}

short ag_GetXMaxCvtVal( ag_DataType *hData )
{
	int i;
	short maxVal;

	maxVal = 0;

	for ( i = 0; i < 12; i++ ) {
		if ( hData->gData.xWeight[i] > maxVal ) maxVal = hData->gData.xWeight[i];
	}
	return maxVal;
}

short ag_GetYMaxCvtVal( ag_DataType *hData )
{
	int i;
	short maxVal;

	maxVal = 0;

	for ( i = 0; i < 12; i++ ) {
		if ( hData->gData.yWeight[i] > maxVal ) maxVal = hData->gData.yWeight[i];
	}
	return maxVal;
}

/* The links: a point on a height alone, or a stem's two sides (from the
   point pairs), forward and backward; with their directions, sorted by
   priority */
static void ag_FindLinks( ag_DataType *hData, tp_LinkType *links, int *linkCount )
{
	int tLinkCount, i, ctr, B, lastPoint, Bf, Bb, doF, doB, change;
	long dx, dy;
	int to;
	tp_LinkType tmp;

	tLinkCount = 0;

	for ( ctr = 0; ctr < hData->numberOfContours && tLinkCount < hData->maxLinks; ctr++ ) {
		lastPoint = hData->endPoint[ctr];
		if ( lastPoint > hData->startPoint[ctr] ) {
			for ( B = hData->startPoint[ctr]; B <= lastPoint; B++ ) {
				Bf = hData->forwardAngleOrthogonalPair[B];
				doF = Bf >= 0;

				Bb = hData->backwardAngleOrthogonalPair[B];
				doB = Bb >= 0;

				if ( doB || doF ) {
					if ( hData->flags[B] & Y_HEIGHT ) {
						links[tLinkCount].type = 1;
						links[tLinkCount].priority = 1;
						links[tLinkCount].from = links[tLinkCount].to = B;
						tLinkCount++;
					}

					if ( doF && (hData->forwardAngleOrthogonalPair[Bf] == B || hData->backwardAngleOrthogonalPair[Bf] == B) ) {
						links[tLinkCount].type = 3; links[tLinkCount].forwardTo = 1; links[tLinkCount].priority = 5;

						links[tLinkCount].from = Bf; links[tLinkCount].to = B;
						tLinkCount++;
					}

					if ( doB && (Bb != Bf || (hData->cos_f[B]*hData->cos_b[B] + hData->sin_f[B]*hData->sin_b[B]) >> 14 <= 14189) ) {
						if ( hData->forwardAngleOrthogonalPair[Bb] == B || hData->backwardAngleOrthogonalPair[Bb] == B ) {
							links[tLinkCount].type = 3; links[tLinkCount].priority = 5;
							links[tLinkCount].forwardTo = 0;

							links[tLinkCount].from = Bb; links[tLinkCount].to = B;
							tLinkCount++;
							if ( tLinkCount >= hData->maxLinks ) break;
						}
					}
				}
			}
		}
	}

	for ( i = 0; i < tLinkCount; i++ ) {
		to = links[i].to;

		if ( links[i].forwardTo ) {
			dx = hData->cos_f[to];

			dy = hData->sin_f[to];
		} else {
			dx = hData->cos_b[to];
			dy = hData->sin_b[to];
		}

		if ( dx > 15826 || dx < -15826 ) {
			links[i].direction = 2;
		} else if ( dy > 15826 || dy < -15826 ) {
			links[i].direction = 1;
		} else {
			links[i].direction = 255;
		}
	}

	do {
		change = 0;
		for ( i = 0; i < tLinkCount - 1; i++ ) {
			if ( links[i].priority > links[i+1].priority ) {
				tmp = links[i];
				change = 1;

				links[i] = links[i+1];
				links[i+1] = tmp;
			}
		}
	} while ( change );

	*linkCount = (short)tLinkCount;
}

/* The stems' widths (the links across the black, at most a third of the
   em), in x and in y */
static int ag_GetStems( ag_DataType *hData, ag_ElementType *e, short **xDistPtr, long *xCountPtr, short **yDistPtr, long *yCountPtr )
{
	int i;
	short *xDist, *yDist, tmp, limit;
	long xDistCount, yDistCount;
	int returnCode;

	limit = hData->unitsPerEm / 3 + 1;
	xDistCount = yDistCount = 0;
	returnCode = 0;

	for ( i = 0; i < hData->linkCount; i++ ) {
		if ( hData->links[i].type == 3 ) {
			if ( hData->links[i].direction == 1 ) {
				tmp = e->oox[hData->links[i].to] - e->oox[hData->links[i].from];
				if ( tmp < 0 ) tmp = -tmp;
				if ( tmp <= limit ) {
					xDistCount++;
				}
			} else if ( hData->links[i].direction == 2 ) {
				tmp = e->ooy[hData->links[i].to] - e->ooy[hData->links[i].from];
				if ( tmp < 0 ) tmp = -tmp;
				if ( tmp <= limit ) {
					yDistCount++;
				}
			}
		}
	}

	xDist = (short *)tsi_AllocMem( hData->mem, (xDistCount + 1) * sizeof( short ) );
	yDist = (short *)tsi_AllocMem( hData->mem, (yDistCount + 1) * sizeof( short ) );
	xDistCount = yDistCount = 0;
	if ( xDist != NULL && yDist != NULL ) {
		for ( i = 0; i < hData->linkCount; i++ ) {
			if ( hData->links[i].type == 3 ) {
				if ( hData->links[i].direction == 1 ) {
					tmp = e->oox[hData->links[i].to] - e->oox[hData->links[i].from];
					if ( tmp < 0 ) tmp = -tmp;
					if ( tmp <= limit ) {
						xDist[xDistCount++] = tmp;
					}
				} else if ( hData->links[i].direction == 2 ) {
					tmp = e->ooy[hData->links[i].to] - e->ooy[hData->links[i].from];
					if ( tmp < 0 ) tmp = -tmp;
					if ( tmp <= limit ) {
						yDist[yDistCount++] = tmp;
					}
				}
			}
		}
	} else {
		returnCode = -1;
		tsi_DeAllocMem( hData->mem, xDist ); xDist = NULL;
		tsi_DeAllocMem( hData->mem, yDist ); yDist = NULL;
	}

	*xDistPtr = xDist; *xCountPtr = xDistCount;
	*yDistPtr = yDist; *yCountPtr = yDistCount;
	return returnCode;
}

/* Analyses an outline and either hints it (cmd 0) or returns its stem
   widths (cmd 2) */
static int ag_ProcessOutline( ag_DataType *hData, ag_ElementType *elem, short isFigure, short curveType, short cmd, short **xDist, long *xDistCount, short **yDist, long *yDistCount )
{
	int returnCode = 0;

	hData->isFigure = isFigure;
#line 3416
	assert( curveType == 2 );

#line 3418
	assert( (elem->ep[elem->contourCount-1] + 1 + 2) <= hData->maxPointCount );

	hData->numberOfContours = elem->contourCount;
	hData->startPoint = elem->sp;
	hData->endPoint = elem->ep;
	hData->onCurve = elem->onCurve;
	hData->oox = elem->oox;
	hData->ooy = elem->ooy;

	hData->linkCount = 0;
	ag_AnalyzeChar( hData );
	ag_FindLinks( hData, hData->links, &hData->linkCount );

	if ( cmd == 0 ) {
		returnCode = ag_DoGlyphProgram97( elem, hData );
#line 3438
		assert( !returnCode );
	} else if ( cmd == 2 ) {
		returnCode = ag_GetStems( hData, elem, xDist, xDistCount, yDist, yDistCount );
	} else if ( cmd == 1 ) {
		;
	} else {
#line 3485
		assert( false );
		returnCode = -1;
	}

	return returnCode;
}

/* Scales the outline to 26.6 at the current size, into hData->ox and oy
   and the element's x and y */
static void ag_ScaleGlyph( ag_DataType *hData, ag_ElementType *e )
{
	int i, limit;
	long xMultiplier, yMultiplier;
	short UPEM;
	long tmpX, tmpY;

	limit = e->pointCount + 2;
	xMultiplier = hData->xPixelsPerEm << 6;
	yMultiplier = hData->yPixelsPerEm << 6;
	UPEM = hData->unitsPerEm;

#line 3506
	assert( limit <= hData->maxPointCount );
	for ( i = 0; i < limit; i++ ) {
		tmpX = e->oox[i];
		tmpY = e->ooy[i];
		tmpX *= xMultiplier;
		tmpY *= yMultiplier;
		tmpX += UPEM >> 1;
		tmpY += UPEM >> 1;
		tmpX /= UPEM;
		tmpY /= UPEM;

		hData->ox[i] = tmpX;
		e->x[i] = tmpX;

		hData->oy[i] = tmpY;
		e->y[i] = tmpY;
	}
	if ( e->pointCount > 0 ) {
#line 3527
		assert( hData->oy[0] == e->y[0] );
	}
	i = e->pointCount;
	e->advanceWidth26Dot6 = e->x[i+1] - e->x[i];
}

#define MAX_CVT_ENTRIES	96

/* The cvt at the current size: the heights (each round overshoot after
   its flat height), and the x and y stem weights at least half a pixel,
   each moved to the first weight when that is within half a pixel */
static int ag_SetUpCvt( ag_DataType *hData, int scale, char *xWeightIsOne )
{
	short i, j, sign;
	long tmp, xDelta, xMultiplier, yMultiplier;
	short UPEM;
	long *cvt;
	long tmp2;

	xMultiplier = hData->xPixelsPerEm << 6;
	yMultiplier = hData->yPixelsPerEm << 6;
	UPEM = hData->unitsPerEm;

	cvt = hData->cvt;

	hData->cvtHasBeenSetUp = 1;
	for ( i = 0; i < MAX_CVT_ENTRIES; i++ ) {
		cvt[i] = 0;
		hData->ocvt[i] = 0;
	}

	/* the x height, rounded, and how far rounding moves it */
	tmp = hData->gData.heights[3].flat;
	hData->ocvt[6] = tmp;
	tmp *= yMultiplier;

	tmp += UPEM >> 1;
	tmp2 = tmp / UPEM;
	tmp = tmp2;
	if ( hData->fontType == 1 ) {
		tmp += 9;
	}
	tmp += 32;
	tmp &= ~63;
	cvt[6] = tmp;
	xDelta = tmp - tmp2;

	for ( i = 9; i >= 0; i-- ) {
		tmp = hData->gData.heights[i].flat;

		if ( i == 2 && hData->fontType == 1 ) {
			tmp2 = hData->gData.heights[1].flat - hData->gData.heights[2].flat;
			if ( tmp2 < 0 ) tmp2 = -tmp2;
			tmp2 *= yMultiplier;

			tmp2 += UPEM >> 1;
			tmp2 /= UPEM;

			if ( tmp2 <= 32 ) {
				tmp = hData->gData.heights[1].flat;
			}
		}

		hData->ocvt[2*i] = tmp;
		if ( scale ) {
			tmp *= yMultiplier;

			tmp += UPEM >> 1;
			tmp /= UPEM;
			if ( i == 3 && hData->fontType == 1 ) {
				tmp += 9;
			} else if ( i <= 2 || i == 8 ) {
				tmp += xDelta;
			}
			tmp += 32;
			tmp &= ~63;
			cvt[2*i] = tmp;
		}

		tmp = hData->gData.heights[i].round;
		hData->ocvt[2*i+1] = tmp;
		if ( scale ) {
			sign = 1;
			if ( tmp < 0 ) {
				tmp = -tmp;
				sign = -1;
			}
			tmp *= yMultiplier;

			tmp += UPEM >> 1;
			tmp /= UPEM;
			tmp += 16;
			tmp &= ~63;
			tmp *= sign;
			cvt[2*i+1] = cvt[2*i] + tmp;
		}
	}

	for ( j = 0; j < 12; j++ ) {
		i = 72 + j;
		hData->ocvt[i] = tmp = hData->gData.xWeight[j];
		if ( scale && tmp != 0 ) {
			tmp *= xMultiplier;

			tmp += UPEM >> 1;
			tmp /= UPEM;
			if ( tmp < 33 ) tmp = 33;
			cvt[i] = tmp;
		}
	}

	tmp = cvt[72];
	for ( j = 1; j < 12; j++ ) {
		i = 72 + j;
		if ( cvt[i] != 0 ) {
			cvt[i] = ag_ModifyCvtGoal( tmp, cvt[i] );
		}
	}

	for ( j = 0; j < 12; j++ ) {
		i = 84 + j;
		hData->ocvt[i] = tmp = hData->gData.yWeight[j];
		if ( scale && tmp != 0 ) {
			tmp *= yMultiplier;

			tmp += UPEM >> 1;
			tmp /= UPEM;
			if ( tmp < 33 ) tmp = 33;
			cvt[i] = tmp;
		}
	}

	tmp = cvt[84];
	for ( j = 1; j < 12; j++ ) {
		i = 84 + j;
		if ( cvt[i] != 0 ) {
			cvt[i] = ag_ModifyCvtGoal( tmp, cvt[i] );
		}
	}

	*xWeightIsOne = (char)(cvt[72] <= 95);

	if ( hData->strat98 ) {
		*xWeightIsOne = 0;
	}
#line 3694
	assert( i <= MAX_CVT_ENTRIES );
	return 0;
}

#define ag_ROMAN	1
#define ag_KANJI	2

static int ag_IsHinthandle( ag_HintHandleType hintHandle )
{
	return hintHandle != NULL && ((ag_DataType *)hintHandle)->magic0xA5A0F5A5 == 0xA5A0F5A5 && ((ag_DataType *)hintHandle)->magic0x0FA55AF0 == 0x0FA55AF0;
}

int ag_HintEnd( ag_HintHandleType hintHandle );

/* A hint handle for outlines of up to maxPointCount points */
int ag_HintInit( tsiMemObject *mem, int maxPointCount, short unitsPerEm, ag_HintHandleType *hintHandle )
{
	ag_DataType *hData;
	int returnCode = 0;

	hData = (ag_DataType *)tsi_AllocMem( mem, sizeof( ag_DataType ) );
	if ( hData == NULL ) return -1;
	hData->mem = mem;
	hData->magic0xA5A0F5A5 = 0xA5A0F5A5;
	hData->magic0x0FA55AF0 = 0x0FA55AF0;

	hData->maxInfo.maxZones = 2;
	hData->maxInfo.maxTwilightPoints = 16;
	hData->maxInfo.maxStorage = 16;
	hData->maxInfo.maxFunctionDefs = 32;
	hData->maxInfo.maxInstructionDefs = 0;
	hData->maxInfo.maxStackElements = 256;
	hData->maxInfo.maxSizeOfInstructions = 0;

	hData->fontType = ag_ROMAN;
	hData->cvtHasBeenSetUp = 0;
	hData->hintInfoHasBeenSetUp = 0;

	maxPointCount += 2;
	hData->maxPointCount = maxPointCount;
	hData->unitsPerEm = unitsPerEm;

	hData->f = (unsigned char *)tsi_AllocMem( mem, maxPointCount );
	hData->ox = (long *)tsi_AllocMem( mem, maxPointCount * 2 * sizeof( long ) );
	hData->oy = &hData->ox[maxPointCount];

	hData->nextPt = (short *)tsi_AllocMem( mem, maxPointCount * 3 * sizeof( short ) );
	hData->prevPt = &hData->nextPt[maxPointCount];
	hData->searchPoints = &hData->nextPt[2*maxPointCount];

	hData->flags = (unsigned short *)tsi_AllocMem( mem, maxPointCount * sizeof( unsigned short ) );

	hData->realX = (short *)tsi_AllocMem( mem, maxPointCount * 2 * sizeof( short ) );
	hData->realY = &hData->realX[maxPointCount];

	hData->forwardAngleOrthogonalPair = (short *)tsi_AllocMem( mem, maxPointCount * 3 * sizeof( short ) );
	hData->backwardAngleOrthogonalPair = &hData->forwardAngleOrthogonalPair[maxPointCount];
	hData->pointToLineMap = &hData->forwardAngleOrthogonalPair[2*maxPointCount];

	hData->cos_f = (long *)tsi_AllocMem( mem, maxPointCount * 4 * sizeof( long ) );
	hData->sin_f = &hData->cos_f[maxPointCount];
	hData->cos_b = &hData->cos_f[2*maxPointCount];
	hData->sin_b = &hData->cos_f[3*maxPointCount];

	hData->maxLinks = 2 * maxPointCount; hData->links = (tp_LinkType *)tsi_AllocMem( mem, hData->maxLinks * sizeof( tp_LinkType ) );

	if ( hData->f == NULL || hData->ox == NULL || hData->oy == NULL || hData->nextPt == NULL || hData->flags == NULL ||
		 hData->realX == NULL || hData->forwardAngleOrthogonalPair == NULL || hData->cos_f == NULL || hData->links == NULL ) {
		if ( hData != NULL ) {
			ag_HintEnd( (ag_HintHandleType)hData ); hData = NULL;
		}

		returnCode = -1;
	}

	*hintHandle = (ag_HintHandleType)hData;
	return returnCode;
}

int ag_GetHintMaxInfo( ag_HintHandleType hintHandle, ag_HintMaxInfoType *p )
{
	if ( p == NULL || !ag_IsHinthandle( hintHandle ) ) return -1;

	bcopy( &((ag_DataType *)hintHandle)->maxInfo, p, sizeof( ag_HintMaxInfoType ) );
	return 0;
}

int ag_HintEnd( ag_HintHandleType hintHandle )
{
	ag_DataType *hData = (ag_DataType *)hintHandle;
	tsiMemObject *mem;

	if ( hData != NULL ) {
		if ( !ag_IsHinthandle( hintHandle ) ) return -1;
		mem = hData->mem;

		tsi_DeAllocMem( mem, hData->f );
		tsi_DeAllocMem( mem, hData->ox );

		tsi_DeAllocMem( mem, hData->nextPt );
		tsi_DeAllocMem( mem, hData->flags );
		tsi_DeAllocMem( mem, hData->realX );
		tsi_DeAllocMem( mem, hData->forwardAngleOrthogonalPair );
		tsi_DeAllocMem( mem, hData->cos_f );
		tsi_DeAllocMem( mem, hData->links );

		tsi_DeAllocMem( mem, hData );
	}
	return 0;
}

/* The font's global heights and stem weights */
int ag_SetHintInfo( ag_HintHandleType hintHandle, ag_GlobalDataType *gDataIn, int fontType )
{
	int i;
	ag_DataType *hData = (ag_DataType *)hintHandle;

	if ( !ag_IsHinthandle( hintHandle ) ) return -1;

	hData->fontType = fontType; if ( gDataIn != NULL ) {
		hData->gData = *gDataIn;
		for ( i = 0; i < 10; i++ ) {
#line 3946
			assert( hData->gData.heights[i].round == hData->gData.heights[i].flat + hData->gData.heights[i].overLap );
		}
	}
	hData->hintInfoHasBeenSetUp = 1;
	return 0;
}

int ag_SetScale( ag_HintHandleType hintHandle, long xPixelsPerEm, long yPixelsPerEm, char *xWeightIsOne )
{
	ag_DataType *hData = (ag_DataType *)hintHandle;

	if ( !ag_IsHinthandle( hintHandle ) ) return -1;

	hData->xPixelsPerEm = xPixelsPerEm;
	hData->yPixelsPerEm = yPixelsPerEm;

	return ag_SetUpCvt( hData, 1, xWeightIsOne );
}

/* The outline's stem widths in x and y */
int ag_AutoFindStems( ag_HintHandleType hintHandle, ag_ElementType *elem, short isFigure, short curveType, short **xDist, long *xDistCount, short **yDist, long *yDistCount )
{
	if ( !ag_IsHinthandle( hintHandle ) ) return -1;
	return ag_ProcessOutline( (ag_DataType *)hintHandle, elem, isFigure, curveType, 2, xDist, xDistCount, yDist, yDistCount );
}

/* Hints the outline (scaled to the current size) */
int ag_AutoGridOutline( ag_HintHandleType hintHandle, ag_ElementType *elem, short isFigure, short curveType, short grayScale )
{
	ag_DataType *hData = (ag_DataType *)hintHandle;

	if ( !ag_IsHinthandle( hintHandle ) ) return -1;
	hData->strat98 = grayScale != 0;
	ag_ScaleGlyph( hData, elem );
#line 4053
	assert( hData->fontType == ag_ROMAN || hData->fontType == ag_KANJI );
#line 4054
	assert( hData->hintInfoHasBeenSetUp );
	ag_ProcessOutline( hData, elem, isFigure, curveType, 0, NULL, NULL, NULL, NULL );
	elem->advanceWidthInt = (elem->x[elem->pointCount+1] - elem->x[elem->pointCount] + 32) >> 6;
}
