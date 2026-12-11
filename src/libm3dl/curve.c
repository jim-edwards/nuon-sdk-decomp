/* Following 3D curves: a frame (a matrix) at a point of a curve, and the
   point of a curve nearest another: libm3dl 3.05, as SDK release 2 has it.

   Not byte for byte: like setup.c, written from 3.05's code, which an
   older compiler than any we have built (calling through registers).

   A curve's segments are found by the routines in math.s; at +12 it
   holds minus the base-2 logarithm of their number. A position on the
   curve is 2.30: the segment in its top bits, the position within the
   segment below. */

#include <m3dl/m3dl.h>

/* math.s */
void mdGetPosTangentCurve3D(mdBYTE *curve, md2DOT30 t, mdV3 *pos, mdV3 *tangent);
mdUINT32 mdNearestPointOnCurveSegment(mdBYTE *curve, mdINT32 seg, mdV3 *point,
	md2DOT30 *t, mdV3 *nearest);

/* How many segments mdUpdateNearestPointOnCurve searches either side of
   the last position's. */
#define UPDATE_RANGE	12

/* A frame at position t on the curve: its z axis along the curve, its x
   axis level, at the curve's point. */
void mdGetFrameCurve3D(mdBYTE *curve, md2DOT30 t, mdMATRIX *mat)
{
	mdV3	pos;
	mdV3	tangent;
	mdV3	up;
	mdV3	side;

	mdGetPosTangentCurve3D(curve, t, &pos, &tangent);
	mat->m[0][3] = pos.x;
	mat->m[1][3] = pos.y;
	mat->m[2][3] = pos.z;
	mdVectorNormalSFT(&tangent, &tangent, 28);
	side.x = tangent.z;
	side.y = 0;
	side.z = -tangent.x;
	mdVectorNormalSFT(&side, &side, 28);
	mdCrossProductSFT(&tangent, &side, 28, &up);
	mat->m[0][0] = side.x;
	mat->m[1][0] = side.y;
	mat->m[2][0] = side.z;
	mat->m[0][1] = up.x;
	mat->m[1][1] = up.y;
	mat->m[2][1] = up.z;
	mat->m[0][2] = tangent.x;
	mat->m[1][2] = tangent.y;
	mat->m[2][2] = tangent.z;
}

/* The point of the curve nearest point, and its position on the curve:
   returns its distance (as mdNearestPointOnCurveSegment measures it). */
mdUINT32 mdSearchNearestPointOnCurve(mdBYTE *curve, mdV3 *point, md2DOT30 *tout, mdV3 *nearest)
{
	mdINT32		shift = ((mdINT32 *)curve)[3];
	mdINT32		numsegs = 1 >> shift;
	mdUINT32	best = 0xFFFFFFFF;
	mdUINT32	dist;
	mdINT32		seg;
	md2DOT30	t;
	mdV3		p;

	for (seg = 0; seg < numsegs; seg++) {
		dist = mdNearestPointOnCurveSegment(curve, seg, point, &t, &p);
		if (dist < best) {
			best = dist;
			nearest->x = p.x;
			nearest->y = p.y;
			nearest->z = p.z;
			*tout = (seg << (30 + shift)) | (t >> -shift);
			if (best == 0)
				return best;
		}
	}
	return best;
}

/* As mdSearchNearestPointOnCurve, but searching only the segments near
   tlast's, the position found last time. */
mdUINT32 mdUpdateNearestPointOnCurve(mdBYTE *curve, mdV3 *point, md2DOT30 *tout, mdV3 *nearest,
	md2DOT30 tlast)
{
	mdINT32		shift = ((mdINT32 *)curve)[3];
	mdINT32		numsegs = 1 >> shift;
	mdINT32		last = tlast >> (30 + shift);
	mdUINT32	best = 0xFFFFFFFF;
	mdUINT32	dist;
	mdINT32		i, seg;
	md2DOT30	t;
	mdV3		p;

	for (i = last - UPDATE_RANGE; i < last + UPDATE_RANGE; i++) {
		seg = i & (numsegs - 1);
		dist = mdNearestPointOnCurveSegment(curve, seg, point, &t, &p);
		if (dist < best) {
			best = dist;
			nearest->x = p.x;
			nearest->y = p.y;
			nearest->z = p.z;
			*tout = (seg << (30 + shift)) | (t >> -shift);
			if (best == 0)
				return best;
		}
	}
	return best;
}
