/* A test cube: a cube of a colour, drawn at a place and rotation:
   libm3dl 3.05, as SDK release 2 has it.

   Not byte for byte: like setup.c, written from 3.05's code, which an
   older compiler than any we have built (without optimization, calling
   through registers). This does what it does, statement for statement. */

#include <m3dl/m3dl.h>

/* Draw a cube with sides 2 * size, centred on pos, rotated by angles
   ax, ay and az, its vertices color with increments of 0x40 in its
   other components. */
void RenderCube(mdV3 *pos, md16DOT16 size, mdINT32 ax, mdINT32 ay, mdINT32 az, mdUINT32 color)
{
	mdV3		angles;
	mdMATRIX	mat;
	mdV3		v[8];
	mdUINT32	clip;
	struct {
		mdScrV3		v[4];
		mdUINT32	c[4];
		mdUINT32	uv[4];
	} quad;
	mdScrV3		sv[8];

	angles.x = ax;
	angles.y = ay;
	angles.z = az;
	mdPushMatrix();
	mdIdentityMatrix(&mat);
	mdRotMatrixZYX(&angles, &mat);
	mat.m[0][3] = pos->x;
	mat.m[1][3] = pos->y;
	mat.m[2][3] = pos->z;
	mdMulTransformMatrix(&mat);

	v[0].x = -size;
	v[0].y = -size;
	v[0].z = -size;
	v[1].x = size;
	v[1].z = -size;
	v[1].y = -size;
	v[2].x = -size;
	v[2].y = size;
	v[2].z = -size;
	v[3].x = size;
	v[3].y = size;
	v[3].z = -size;
	v[4].x = -size;
	v[4].y = -size;
	v[4].z = size;
	v[5].x = size;
	v[5].y = -size;
	v[5].z = size;
	v[6].x = -size;
	v[6].y = size;
	v[6].z = size;
	v[7].x = size;
	v[7].y = size;
	v[7].z = size;

	clip = mdRotTransClipN(v, v, 8);
	if ((clip & 127) == 0) {
		quad.c[0] = color;
		quad.c[1] = color + 0x4000;
		quad.c[2] = color + 0x400000;
		quad.c[3] = color + 0x40000000;
		mdPersN(v, sv, 8);

		quad.v[0] = sv[0];
		quad.v[1] = sv[1];
		quad.v[2] = sv[2];
		quad.v[3] = sv[3];
		if (mdCull4(quad.v))
			mdDrawPoly(0xC3C, quad.v, (mdCOLOR *)quad.c, mdNULL, mdNULL);

		quad.v[0] = sv[1];
		quad.v[1] = sv[5];
		quad.v[2] = sv[3];
		quad.v[3] = sv[7];
		if (mdCull4(quad.v))
			mdDrawPoly(0xC3C, quad.v, (mdCOLOR *)quad.c, mdNULL, mdNULL);

		quad.v[0] = sv[4];
		quad.v[1] = sv[0];
		quad.v[2] = sv[6];
		quad.v[3] = sv[2];
		if (mdCull4(quad.v))
			mdDrawPoly(0xC3C, quad.v, (mdCOLOR *)quad.c, mdNULL, mdNULL);

		quad.v[0] = sv[5];
		quad.v[1] = sv[4];
		quad.v[2] = sv[7];
		quad.v[3] = sv[6];
		if (mdCull4(quad.v))
			mdDrawPoly(0xC3C, quad.v, (mdCOLOR *)quad.c, mdNULL, mdNULL);

		quad.v[0] = sv[4];
		quad.v[1] = sv[5];
		quad.v[2] = sv[0];
		quad.v[3] = sv[1];
		if (mdCull4(quad.v))
			mdDrawPoly(0xC3C, quad.v, (mdCOLOR *)quad.c, mdNULL, mdNULL);

		quad.v[0] = sv[2];
		quad.v[1] = sv[3];
		quad.v[2] = sv[6];
		quad.v[3] = sv[7];
		if (mdCull4(quad.v))
			mdDrawPoly(0xC3C, quad.v, (mdCOLOR *)quad.c, mdNULL, mdNULL);
	}
	mdPopMatrix();
}
