/* hstrat97: T2K's 1997 auto-hinting strategy. For each direction it
   gathers the points that matter (the ends of stems found as links, the
   extrema, the sidebearing points) into hint lines, sorts them by
   coordinate, merges points on one line, then anchors the lines in order,
   linking each to one already placed, and interpolates the important
   points between them. (Written from libAGL's hstrat97.o, which was built
   with -g: the names are its debugging information's, and its asserts are
   on the original's lines.) */

#include <assert.h>
#include "autogrid.h"

/* A hint line: points at one coordinate */
typedef struct {
	short ptA;
	short ptB;		/* its pair across a stem, or -1 */
	short cvtNumber;	/* the height to snap to, or -1 */
	short lineA;		/* the line's number */
	short lineB;		/* the line ptB is on */
	short lineC;		/* the line that links to this one */
	unsigned short flags;
} hintLine;

/* hintLine.flags */
#define DELETED_LINE	0x0001
#define ANCHORED_LINE	0x0002
#define HEIGHT_LINE	0x0004

long absPixelError = 0;
long relPixelError = 0;
long totEvals = 0;

/* Moves Array[first] down a heap ordered by the points' coordinates: all
   the way to a leaf, then back up as far as it belongs */
static void downHeap( hintLine **Array, int first, int last, short *ooz )
{
	int i, child, parent;
	hintLine *temp;

	for ( i = first; (child = 2 * i + 1) <= last; i = child ) {
		if ( child + 1 <= last && ooz[Array[child + 1]->ptA] > ooz[Array[child]->ptA] )
			child++;
		temp = Array[i];
		Array[i] = Array[child];
		Array[child] = temp;
	}
	for ( parent = (i - 1) >> 1; parent >= first && parent != i && ooz[Array[parent]->ptA] <= ooz[Array[i]->ptA]; parent = (i - 1) >> 1 ) {
		temp = Array[i];
		Array[i] = Array[parent];
		Array[parent] = temp;
		i = parent;
	}
}

/* Sorts the hint lines by their points' coordinates */
static void HeapSort( hintLine **Array, int N, short *ooz )
{
	int i;
	hintLine *temp;

	N--;
	for ( i = (N - 1) / 2; i >= 0; i-- )
		downHeap( Array, i, N, ooz );
	for ( i = N; i > 0; ) {
		temp = Array[i];
		Array[i] = Array[0];
		Array[0] = temp;
		downHeap( Array, 0, --i, ooz );
	}
}

/* A small network's guess, from the number of contours, points and
   extrema, of whether the glyph is too complex to snap its heights */
static int isComplexChar( int contourCount, int lastPoint, int numExtrema )
{
	long node1, node2, node3, result;
	long node1pow2, node2pow2, node3pow2, node12;

	if ( contourCount > 16 ) contourCount = 16;
	node1 = contourCount * 354 - 1257;
	if ( lastPoint > 303 ) lastPoint = 303;
	node2 = lastPoint * 18 - 1372;
	numExtrema &= 63;
	node3 = numExtrema * 81 - 1270;
	node1pow2 = (node1 * node1) >> 10;
	node2pow2 = (node2 * node2) >> 10;
	node3pow2 = (node3 * node3) >> 10;
	node12 = (node1 * node2) >> 10;
	result = 567 + ((364 * node1) >> 10) - (node2 >> 3) + ((940 * node3) >> 10)
		- ((307 * node1pow2) >> 10) - ((140 * node2pow2) >> 10) - ((685 * node3pow2) >> 10)
		+ ((node1 * node2) >> 14) + ((100 * ((node1 * node3) >> 10)) >> 10) + ((370 * ((node2 * node3) >> 10)) >> 10)
		- ((78 * ((node3 * node12) >> 10)) >> 10) + ((57 * ((node1 * node1pow2) >> 10)) >> 10)
		+ ((4 * ((node2 * node2pow2) >> 10)) >> 10) + ((87 * ((node3 * node3pow2) >> 10)) >> 10);
	return result >= 0;
}

int ag_DoGlyphProgram97( ag_ElementType *elem, ag_DataType *hData )
{
	long i, j, k;
	long tmp32;
	unsigned short doneBit, extrema, slope, importantBit;
	short cvtNumber, doX, doY;
	int lastPoint, lastPointPlus2;
	unsigned char direction;
	short *ooz1, *ooz2;
	long max_i, min_i;
	int isComplex = 0;
	unsigned short *flags = hData->flags;
	int limit1000, limit3;
	long maxHintLines;
	long zCount;
	hintLine *zData;
	hintLine **Array;
	short *pointToLineMap;
	short ptA, ptB;

	limit1000 = (short)(hData->unitsPerEm / 1000) + 1;
	limit3 = (short)(hData->unitsPerEm / 100) * 3 + 1;
	pointToLineMap = hData->pointToLineMap;
	lastPoint = hData->endPoint[hData->numberOfContours - 1];
	lastPointPlus2 = lastPoint + 2;
	hData->RP0 = hData->RP1 = hData->RP2 = 0;
	hData->inX = 1;
	hData->inY = 0;
	maxHintLines = 2 * lastPoint + 18;
	zData = (hintLine *)tsi_AllocMem( hData->mem, maxHintLines * sizeof( hintLine ) );
	Array = (hintLine **)tsi_AllocMem( hData->mem, maxHintLines * sizeof( hintLine * ) );

	for ( j = 0; j < 2; j++ ) {
		doX = doY = 0;
		if ( j == 0 ) {
			ag_SVTCA_X( hData );
			if ( hData->isFigure || hData->fontType != 1 ) {
				/* The sidebearing points */
				ptA = lastPoint + 1;
				ptB = lastPoint + 2;
				ag_MDAPX( hData, elem, 1, ptA );
				ag_MDRPX( hData, elem, -1, j, j, 1, 'G', 'r', ptA, ptB );
			}
			ag_GetXMaxCvtVal( hData );
			doX = 1;
			doneBit = 16;
			importantBit = 1;
			extrema = 4;
			slope = 0x5000;
			direction = 1;
			ooz1 = hData->oox;
			ooz2 = hData->ooy;
		} else {
			ag_SVTCA_Y( hData );
			doY = 1;
			ag_GetXMaxCvtVal( hData ); ag_GetYMaxCvtVal( hData );
			doneBit = 32;
			importantBit = 2;
			extrema = 8;
			slope = 0x2800;
			direction = 2;
			ooz1 = hData->ooy;
			ooz2 = hData->oox;
		}

		/* The stems' ends, from the links in this direction */
		zCount = 0;
		for ( i = 0; i < hData->linkCount; i++ ) {
			if ( hData->links[i].type == 3 && hData->links[i].direction == direction ) {
				long dx1, dy1;

				Array[zCount] = &zData[zCount];
				ptA = zData[zCount].ptA = hData->links[i].from;
				ptB = hData->links[i].to;
				dx1 = ooz1[ptA] - ooz1[ptB]; if ( dx1 < 0 ) dx1 = -dx1;
				dy1 = ooz2[ptA] - ooz2[ptB]; if ( dy1 < 0 ) dy1 = -dy1;
				zData[zCount].ptB = dx1 > (dy1 >> 3) ? ptB : -1;
				zData[zCount].flags = 0;
				zCount++;
			}
		}

		/* The extrema, and the outline's least and greatest */
		
		{
			long max, min;

			max = min = ooz1[0];
			min_i = max_i = 0;
			for ( k = i = max_i; i <= lastPoint; i++ ) {
				if ( doY && (flags[i] & 0x40) ) {
					Array[zCount] = &zData[zCount];
					zData[zCount].ptA = i;
					zData[zCount].ptB = -1;
					zData[zCount].flags = HEIGHT_LINE;
					zCount++;
				}
				if ( flags[i] & extrema ) {
					k++;
					if ( ooz1[i] > max ) {
						max = ooz1[i];
						max_i = i;
					} else if ( ooz1[i] < min ) {
						min = ooz1[i];
						min_i = i;
					}
					if ( flags[i] & slope ) {
						Array[zCount] = &zData[zCount];
						zData[zCount].ptA = i;
						zData[zCount].ptB = -1;
						zData[zCount].flags = 0;
						zCount++;
					}
				}
			}
		if ( doX && hData->fontType == 2 )
			isComplex = isComplexChar( elem->contourCount, lastPoint, k );

		Array[zCount] = &zData[zCount];
		zData[zCount].ptA = min_i;
		zData[zCount].ptB = -1;
		zData[zCount].flags = isComplex ? HEIGHT_LINE : 0;
		zCount++;
		Array[zCount] = &zData[zCount];
		zData[zCount].ptA = max_i;
		zData[zCount].ptB = -1;
		zData[zCount].flags = isComplex ? HEIGHT_LINE : 0;
		zCount++;
		if ( doX && !hData->isFigure && hData->fontType == 1 ) {
			Array[zCount] = &zData[zCount];
			zData[zCount].ptA = lastPoint + 1;
			zData[zCount].ptB = -1;
			zData[zCount].flags = 0;
			zCount++;
			Array[zCount] = &zData[zCount];
			zData[zCount].ptA = lastPoint + 2;
			zData[zCount].ptB = -1;
			zData[zCount].flags = 0;
			zCount++;
		}
		}
#line 444
		assert( zCount < maxHintLines );

		/* Sort, and number the lines: points within limit1000 share one */
		HeapSort( Array, zCount, ooz1 );
		for ( i = 0; i <= lastPointPlus2; i++ )
			pointToLineMap[i] = -1;
		k = 0;
		Array[0]->lineA = 0;
		pointToLineMap[Array[0]->ptA] = 0;
		for ( i = 1; i < zCount; i++ ) {
			long dist;

			dist = ooz1[Array[i]->ptA] - ooz1[Array[i - 1]->ptA];
			if ( dist < 0 ) dist = -dist;
			if ( dist > limit1000 )
				k++;
			Array[i]->lineA = k;
			pointToLineMap[Array[i]->ptA] = k;
		}
		for ( i = 0; i < zCount; i++ ) {
			ptB = Array[i]->ptB;
			Array[i]->lineB = ptB >= 0 ? pointToLineMap[ptB] : -1;
			if ( Array[i]->flags & HEIGHT_LINE ) {
				Array[i]->cvtNumber = isComplex ? 9999 : ag_Height( hData, Array[i]->ptA );
			} else {
				Array[i]->cvtNumber = -1;
			}
		}

		/* Keep one point a line */
		for ( k = 0, i = 1; i < zCount; i++ ) {
			if ( Array[k]->lineA == Array[i]->lineA ) {
				int delete_I = ooz2[Array[i]->ptA] > ooz2[Array[k]->ptB];

				if ( ooz1[Array[i]->ptA] != ooz1[Array[k]->ptB] ) {
					if ( delete_I ) {
						if ( i == 0 || i == zCount - 1 )
							delete_I = 0;
					} else {
						if ( k == 0 || k == zCount - 1 )
							delete_I = 1;
					}
				}
				if ( delete_I ) {
					Array[k]->flags |= Array[i]->flags;
					if ( Array[k]->cvtNumber < 0 )
						Array[k]->cvtNumber = Array[i]->cvtNumber;
					if ( Array[i]->lineB >= 0 && Array[k]->lineB < 0 )
						Array[k]->lineB = Array[i]->lineB;
					Array[i]->flags |= DELETED_LINE;
				} else {
					Array[i]->flags |= Array[k]->flags;
					if ( Array[i]->cvtNumber < 0 )
						Array[i]->cvtNumber = Array[k]->cvtNumber;
					if ( Array[k]->lineB >= 0 && Array[i]->lineB < 0 )
						Array[i]->lineB = Array[k]->lineB;
					Array[k]->flags |= DELETED_LINE;
					k = i;
				}
			} else {
				k = i;
			}
		}
		for ( k = i = 0; i < zCount; i++ ) {
			if ( (Array[i]->flags & DELETED_LINE) == 0 ) {
				Array[i]->lineC = -1;
				Array[k++] = Array[i];
			} else {
				flags[Array[i]->ptA] |= importantBit;
			}
		}
		zCount = k;
		for ( i = 0; i < zCount; i++ ) {
			long lineB;

#line 573
			assert( Array[i]->lineA == i );
			lineB = Array[i]->lineB;
			if ( lineB >= 0 && Array[lineB]->lineB != i )
				Array[lineB]->lineC = i;
		}
		for ( i = 1; i < zCount; i++ ) {
#line 581
			assert( (ooz1[Array[ i-1 ]->ptA] <= ooz1[Array[ i ]->ptA]) );
		}

		if ( zCount > 0 ) {
			long maxLine, lineTo, prevAnchorLine;
			short from, to;

			maxLine = prevAnchorLine = 0;
			ptA = Array[0]->ptA;
			cvtNumber = Array[0]->cvtNumber;
			if ( cvtNumber >= 0 ) {
				(doX ? ag_MIAPX : ag_MIAPY)( hData, elem, 1, ptA, cvtNumber );
			} else {
				(doX ? ag_MDAPX : ag_MDAPY)( hData, elem, 1, ptA );
			}
			flags[ptA] |= doneBit;
			Array[maxLine]->flags |= ANCHORED_LINE;
			ag_INIT_STORE( hData );

			for ( i = 0; i < zCount; i++ ) {
				long lineB, lineC, lineFrom;

				goto skipTryAgain;
tryAgain:
				/* Forget the lines placed since the last anchor */
				for ( i = zCount - 1; i > prevAnchorLine; i-- )
					Array[i]->flags &= ~ANCHORED_LINE;
skipTryAgain:
				ptA = Array[i]->ptA;
				lineTo = -1;
				lineB = Array[i]->lineB;
				lineC = Array[i]->lineC;
				lineFrom = lineTo;
				if ( lineB >= 0 ) {
					if ( Array[lineB]->flags & ANCHORED_LINE )
						lineFrom = lineB;
					else
						lineTo = lineB;
				}
				if ( lineC >= 0 ) {
					if ( Array[lineC]->flags & ANCHORED_LINE ) {
						if ( lineFrom < 0 ) lineFrom = lineC;
						lineFrom = lineFrom > lineC ? lineFrom : lineC;
					} else {
#line 696
						assert( lineC > i );
						if ( lineTo < 0 ) lineTo = lineC;
						lineTo = lineTo < lineC ? lineTo : lineC;
					}
				}

				to = Array[i]->ptA;
				if ( !(Array[i]->flags & ANCHORED_LINE) ) {
					if ( lineFrom >= 0 ) {
						from = Array[lineFrom]->ptA;
#line 708
						assert( from >= 0 );
						ag_LINK( hData, elem, ooz1, doX, doY, 64, 1, 'B', 'l', from, to );
					} else {
						from = Array[i - 1]->ptA;
#line 715
						assert( hData->flags[from] & doneBit );
						if ( i > 1 ) {
							long dx1, dx2, dy1, dy2;
							short from2 = Array[i - 2]->ptA;

							dx1 = ooz1[to] - ooz1[from]; if ( dx1 < 0 ) dx1 = -dx1;
							dy1 = ooz2[to] - ooz2[from]; if ( dy1 < 0 ) dy1 = -dy1;
							dy2 = ooz2[to] - ooz2[from2]; if ( dy2 < 0 ) dy2 = -dy2;
							dx2 = dx1 + dx1;
							if ( dx1 > limit3 && dy1 > dx2 && dy2 < dy1 / 8 )
								from = from2;
						}
						ag_ADJUST( hData, elem, doX, doY, Array[prevAnchorLine]->ptA, from, to );
					}
					ag_ASSURE_AT_LEAST_EQUAL( hData, elem, doX, Array[i - 1]->ptA, to );
					if ( maxLine > i )
						ag_ASSURE_AT_MOST_EQUAL( hData, elem, doX, Array[maxLine]->ptA, to );
					flags[to] |= doneBit;
					Array[i]->flags |= ANCHORED_LINE;
				}

				if ( Array[i]->cvtNumber >= 0 && i != prevAnchorLine ) {
					long A, B, C, k;

					AG_CHECK_AND_TWEAK( hData, elem, doX, Array[i]->cvtNumber, ptA );
					if ( hData->storage[13] ) {
						/* The tweak moved this line: place the lines since
						   the last anchor again */
						maxLine = prevAnchorLine;
						goto tryAgain;
					}
					if ( hData->storage[12] ) {
						A = Array[prevAnchorLine]->ptA;
						C = Array[i]->ptA;
						for ( k = prevAnchorLine + 1; k < i; k++ ) {
							B = Array[k]->ptA;
							(doX ? ag_IPPointX : ag_IPPointY)( hData, elem, A, B, C );
							if ( hData->strat98 == 0 )
								(doX ? ag_MDAPX : ag_MDAPY)( hData, elem, 1, B );
						}
					}
					prevAnchorLine = i;
				}

				if ( lineTo >= 0 && !(Array[lineTo]->flags & ANCHORED_LINE) ) {
					from = to;
#line 866
					assert( lineTo > i );
					to = Array[lineTo]->ptA;
					assert( from >= 0 );
					ag_LINK( hData, elem, ooz1, doX, doY, 64, 1, 'B', 'l', from, to );
					Array[lineTo]->flags |= ANCHORED_LINE;
					flags[to] |= doneBit;
					if ( lineTo > maxLine ) {
						long indx;

						maxLine = lineTo;
						for ( indx = lineTo; indx > prevAnchorLine; indx-- ) {
							if ( Array[indx]->cvtNumber >= 0 ) break;
						}
						for ( indx--; indx > prevAnchorLine; indx-- ) {
							Array[indx]->cvtNumber = -1;
						}
					} else {
						ag_ASSURE_AT_MOST_EQUAL2( hData, elem, doX, Array[maxLine]->ptA, to, from );
					}
					{
						long A, B, C, k;

						A = Array[i]->ptA;
						C = Array[lineTo]->ptA;
						for ( k = i + 1; k < lineTo; k++ ) {
							B = Array[k]->ptA;
							if ( !(Array[k]->flags & ANCHORED_LINE) && Array[k]->lineB < 0 && Array[k]->lineC < 0 ) {
								(doX ? ag_IPPointX : ag_IPPointY)( hData, elem, A, B, C );
								(doX ? ag_MDAPX : ag_MDAPY)( hData, elem, 1, B );
								Array[k]->flags |= ANCHORED_LINE;
								flags[B] |= doneBit;
							}
						}
					}
				}
			}
			if ( doX && !hData->isFigure && hData->fontType == 1 )
				ag_ADJUSTSPACING( hData, elem, lastPoint + 1, min_i, max_i, lastPoint + 2 );

			/* The important points between the lines */
			ptB = Array[0]->ptA;
			for ( i = 1; i < zCount; i++ ) {
				ptA = ptB;
				ptB = Array[i]->ptA;
#line 955
				assert( (flags[ptA] & doneBit) );
				assert( (flags[ptB] & doneBit) );
				for ( k = 0; k <= lastPoint; k++ ) {
					short coord_k = ooz1[k];

					if ( (flags[k] & importantBit) && !(flags[k] & doneBit) && coord_k >= ooz1[ptA] && coord_k <= ooz1[ptB] ) {
						short prev, next;

						prev = hData->prevPt[k];
						next = hData->nextPt[k];
#line 964
						assert( prev >= 0 && next >= 0 );
						if ( (flags[prev] & doneBit) && ooz1[prev] == coord_k ) continue;
						if ( (flags[next] & doneBit) && ooz1[next] == coord_k ) continue;
#line 971
						assert( k != ptA );
						assert( k != ptB );
						(doX ? ag_IPPointX : ag_IPPointY)( hData, elem, ptA, k, ptB );
						flags[k] |= doneBit;
					}
				}
			}
		}
	}
	ag_XSmooth( hData, elem );
	ag_YSmooth( hData, elem );
	tsi_DeAllocMem( hData->mem, zData );
	tsi_DeAllocMem( hData->mem, Array );
	return 0;
}
