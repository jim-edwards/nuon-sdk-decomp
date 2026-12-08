/* Setting up the MPEs that run M3DL's renderers (MPR), and copying bitmaps
   through internal memory: libm3dl 3.05, as SDK release 2 has it.

   Not byte for byte yet: libm3dl 3.05 was compiled in 2000, with a
   compiler older than any we have, which calls functions through
   registers (mv_s #_MPEStop,r8; jsr (r8)) where ours calls them directly.
   This is written from 3.05's code to do what it does; how close the rest
   of it is can't be checked until that compiler turns up. */

#include <m3dl/m3dl.h>
#include <m3dl/dma.h>
#include <m3dl/pixel.h>
#include <nuon/mpe.h>
#include <nuon/dma.h>

void _mdRemoveMPRChain(void);	/* removmpr.s */

/* The renderers' code and data, and their MPE range: (first << 16) | end,
   and the next MPE to use. */
extern mdUINT32 MPR_mpeinfo[];
extern void *MPR_Start[];
extern void *MPR_CodeBase[];
extern void *mprc_start[];
extern void *mprc_size[];
extern void *MPR_Data[];
extern void *MPRData[];
extern void *MPRDataSize[];

/* MPE registers set before starting one. */
#define INTCTL		0x205000f0
#define EXCEPCLR	0x20500020
#define SP		0x205002e0

/* Starts the renderers on nummpes MPEs from startmpe on: 0, or 1 if one of
   them can't be had. */
mdUINT32 mdSetupMPRChain(mdUINT32 startmpe, mdUINT32 nummpes)
{
	mdUINT32 mpe;

	for (mpe = startmpe; mpe < startmpe + nummpes; mpe++)
		if (_MPEAllocSpecific(mpe) < 0)
			return 1;

	MPR_mpeinfo[0] = (startmpe << 16) | (startmpe + nummpes);
	MPR_mpeinfo[1] = startmpe << 16;

	for (mpe = startmpe; mpe < startmpe + nummpes; mpe++)
		_MPEStop(mpe);
	for (mpe = startmpe; mpe < startmpe + nummpes; mpe++) {
		_MPELoad(mpe, MPR_CodeBase, mprc_start, (long) mprc_size);
		_MPELoad(mpe, MPR_Data, MPRData, (long) MPRDataSize);
	}
	for (mpe = startmpe; mpe < startmpe + nummpes; mpe++) {
		_MPEWriteRegister(mpe, (void *) INTCTL, (1 << 7) | (1 << 3));
		_MPEWriteRegister(mpe, (void *) EXCEPCLR, 1 << 0);
		_MPEWriteRegister(mpe, (void *) SP, (long) MPR_CodeBase + 4096);
		_MPERun(mpe, MPR_Start);
	}
	return 0;
}

#define MAX_XFERSIZE	(32 * 4)

/* Copies a bitmap to dstaddr through internal memory; returns the address
   after it, or 0 if it couldn't. */
mdUINT32 _mdCopyBitmap(mdBYTE *srcaddr, mdBYTE *dstaddr, mdUINT32 pixtype,
		       mdUINT32 width, mdUINT32 height)
{
	void *scratch;
	mdINT32 scratchsize;
	mdINT32 bytes;
	mdINT32 xfersize;

	scratchsize = 0;
	scratch = _MemLocalScratch(&scratchsize);
	if (scratchsize < MAX_XFERSIZE)
		return 0;

	bytes = 0;
	switch (pixtype) {
	case PIX_4B:
		bytes = (width * height) >> 1;
		break;
	case PIX_8B:
		bytes = width * height;
		break;
	case PIX_16B:
		bytes = (width * height) << 1;
		break;
	}
	if (bytes > 0) {
		while (bytes > 0) {
			xfersize = MAX_XFERSIZE;
			if (xfersize > bytes)
				xfersize = bytes;
			_DMALinear(CONTIGUOUS | LINEAR | READ
				   | ((xfersize >> 2) << 16), srcaddr, scratch);
			srcaddr += xfersize;
			_DMALinear(CONTIGUOUS | LINEAR | WRITE
				   | ((xfersize >> 2) << 16), dstaddr, scratch);
			dstaddr += xfersize;
			bytes -= xfersize;
		}
		return (long) dstaddr;
	}
	return 0;
}

/* Stops the renderers and frees their MPEs. */
void mdRemoveMPRChain(void)
{
	mdUINT32 mpe, startmpe, endmpe;

	mpe = MPR_mpeinfo[0];
	startmpe = mpe >> 16;
	endmpe = mpe & 0xffff;
	if (startmpe < endmpe) {
		_mdRemoveMPRChain();
		for (mpe = startmpe; mpe < endmpe; mpe++)
			_MPEFree(mpe);
	}
	MPR_mpeinfo[0] = 0;
	MPR_mpeinfo[1] = 0;
}
