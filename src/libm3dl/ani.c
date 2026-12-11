/* Animated objects: an M3DL object whose vertices are keyframes, drawn
   at a point between two of them: libm3dl 3.05, as SDK release 2 has it.

   Not byte for byte: like setup.c, written from 3.05's code, which an
   older compiler than any we have built (without optimization, calling
   through registers). This does what it does, statement for statement.

   An animated object ("ANI", version 0x10) is:
	+0	the tag, 0x414E4910
	+4	the number of polygons
	+8	the number of vertices in a frame
	+12	the number of frames
	+16	the playback rate (the increment per tick, 2.30)
	+20	its bounding box (mdAABB)
	+44	the frames, each a vertex (mdV3) for each vertex, then the
		polygons, as an M3DL object has them */

#include <m3dl/m3dl.h>
#include <nuon/mutil.h>

#define ANI_TAG		0x414E4910

/* aniasm.s */
void _mdInterpolateAniVertices(mdV3 *frame0, mdV3 *frame1, mdV3 *vout,
	mdUINT32 nverts, mdUINT32 frac);
void _mdRenderAniData(mdBYTE *polys, mdTEXTURE *texbase, mdUINT32 numpolys,
	void *ScratchArea, mdScrV3 *verts);

/* The size of the buffer mdRenderAniObject needs for the object's
   vertices, or 0 if it isn't an animated object. */
mdUINT32 mdGetAniBufferSize(mdBYTE *object)
{
	if (*((mdUINT32 *)object) == ANI_TAG)
		return *((mdUINT32 *)(object + 8)) * sizeof(mdV3);
	return 0;
}

/* How far the playback position moves in ticks ticks (2.30, wrapping). */
mdUINT32 mdGetAniIncrement(mdBYTE *object, mdUINT32 ticks)
{
	return (ticks * *((mdUINT32 *)(object + 16))) & 0x3FFFFFFF;
}

/* Draw the object at playback position pos (2.30: 0 is the first frame,
   1.0 the last), its vertices interpolated into vbuf. */
mdINT32 mdRenderAniObject(mdBYTE *object, mdTEXTURE *texbase, mdV3 *vbuf, mdUINT32 pos)
{
	mdUINT32	nframes;
	mdUINT32	nverts;
	mdUINT32	framesize;
	mdUINT32	numpolys;
	mdBYTE		*frames;
	mdBYTE		*polys;
	mdUINT32	frame;
	mdUINT32	next;
	mdUINT32	frac;
	mdBYTE		*frame0;
	mdBYTE		*frame1;

	if (*((mdUINT32 *)object) == ANI_TAG) {
		if (mdCheckVisNearZAABB((mdAABB *)(object + 20)) > 0) {
			pos &= 0x3FFFFFFF;
			numpolys = *((mdUINT32 *)(object + 4));
			nverts = *((mdUINT32 *)(object + 8));
			framesize = nverts * sizeof(mdV3);
			nframes = *((mdUINT32 *)(object + 12));
			frames = object + 44;
			polys = frames + nframes * framesize;
			//	Between which frames, and how far
			frac = FixMul(pos, nframes - 1, 0) & 0x3FFFFFFF;
			frame = FixMul(pos, nframes - 1, 30);
			next = frame + 1;
			if (next > nframes)
				next = next - nframes;
			frame0 = frames + frame * framesize;
			frame1 = frames + next * framesize;
			_mdInterpolateAniVertices((mdV3 *)frame0, (mdV3 *)frame1, vbuf, nverts, frac);
			mdRotTransPersN(vbuf, (mdScrV3 *)vbuf, nverts);
			_mdRenderAniData(polys, texbase, numpolys, _MemLocalScratch(mdNULL), (mdScrV3 *)vbuf);
		}
	}
	return -1;
}
