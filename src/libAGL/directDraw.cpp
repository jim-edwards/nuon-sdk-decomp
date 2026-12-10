// directDraw: reading and writing rows of 8-bit pixels in video memory by
// DMA, through a command block and a buffer in the MPE's local memory.

#include <assert.h>
#include <nuon/mutil.h>
#include "directDraw.h"

extern "C" {
	void _Dma_wait(int ctrl);
	void _Dma_do(int ctrl, void* cmdBlockPtr, int waitQ);
}

#define kmdmactl	(0x20500600)

static void NUON_WriteVideoRowBytesAux(void* tileP, int dmaFlags, void* vidmemP, unsigned char buf[], int numBytes, int x, int y);

// Copy longs from local memory to bytes in system memory
static void movLlocBsys(unsigned char* src, unsigned char* dst, int count)
{
	int		rem = count & 3;
	long*	lsrc = (long*)src;
	int		i;

	count >>= 2;
	for (i = 0; i < count; i++) {
		long	v = _GetLocalVar(*lsrc);

		lsrc++;
		*dst++ = v >> 24;
		*dst++ = v >> 16;
		*dst++ = v >> 8;
		*dst++ = v;
	}
	if (rem) {
		long			v = _GetLocalVar(*lsrc);
		unsigned long	mask = 0xFF000000;

		for (i = 0; i < rem; i++) {
			*dst++ = (v & mask) >> (24 - (i << 3));
			mask >>= 8;
		}
	}
}

// Copy bytes from system memory to local memory, keeping the local bytes
// around the run
static void movBsysBloc(unsigned char* src, unsigned char* dst, int count)
{
	int		shift = (long)src & 3;
	long	mask = 0xFF000000;
	int		dstOff = (long)dst & 3;
	int		srcBytes = 4 - shift;
	int		endOff = (count + dstOff) & 3;
	long*	ldst;
	long	cur, keep, word, lo, hi;
	int		done;

	shift = (shift - dstOff) << 3;
	src = (unsigned char*)((long)src & ~3);
	ldst = (long*)((long)dst & ~3);
	if (shift <= 0)
		shift += 32;

	int		rshift = 32 - shift;

	if (dstOff > 0) {
		keep = mask >> ((dstOff - 1) << 3);
		cur = _GetLocalVar(*ldst) & keep;
	} else
		cur = keep = 0;
	if (srcBytes + dstOff <= 3) {
		keep = ~keep;
		word = *(long*)src;
		src += 4;
		hi = ((unsigned long)word << shift) & keep;
	} else
		hi = 0;
	cur |= hi;
	done = 4 - dstOff;
	do {
		word = *(long*)src;
		src += 4;
		lo = (unsigned long)word >> rshift;
		hi = 0;
		if (shift != 32)
			hi = (unsigned long)word << shift;
		if (done > count)
			break;
		cur |= lo;
		_SetLocalVar(*ldst, cur);
		cur = hi;
		ldst++;
		done += 4;
	} while (1);
	if (endOff > 0) {
		long	endMask = mask >> ((endOff - 1) << 3);

		cur &= endMask;
		_SetLocalVar(*ldst, (_GetLocalVar(*ldst) & ~endMask) | cur);
	}
}

char* NUON_ReadVideoRowBytes(void* tileP, int dmaFlags, void* vidmemP, long buf[], int numBytes, int x, int y)
{
	long*	cmd = (long*)tileP;
	int		odd = x & 1;
	int		skip = odd;
	int		evenX = x - skip;
	int		offset = 0;

	while (numBytes > 0) {
		long*	local = cmd + 8;
		int		count = numBytes;
		int		oddCount;

		if (count > 126)
			count = 126;
		oddCount = count & 1;
		if (oddCount)
			count += 1;
		else if (skip)
			count += 2;

		int	ctl = kmdmactl;

		_Dma_wait(ctl);
		_SetLocalVar(cmd[0], dmaFlags | 0x2000);
		_SetLocalVar(cmd[1], vidmemP);
		_SetLocalVar(cmd[2], (count << 16) | evenX);
		_SetLocalVar(cmd[3], y | 0x10000);
		_SetLocalVar(cmd[4], local);
		_Dma_do(ctl, cmd, 1);
		movLlocBsys((unsigned char*)local, (unsigned char*)buf + offset, count - (skip ^ oddCount));
		if (oddCount)
			break;
		numBytes = numBytes - count + skip;
		evenX += count;
		offset += count;
		skip = oddCount;
	}
	return (char*)((long)buf | odd);
}

void NUON_WriteVideoRowBytes(void* tileP, int dmaFlags, void* vidmemP, unsigned char buf[], int numBytes, int x, int y)
{
	int	offset = 0;
	int	curX = x;

	while (numBytes > 0) {
		int	count = numBytes;

		if (numBytes > 126) {
			count = 126;
			if (curX & 1)
				count += 1;
		}
		NUON_WriteVideoRowBytesAux(tileP, dmaFlags, vidmemP, buf + offset, count, curX, y);
		numBytes -= count;
		curX += count;
		offset += count;
	}
}

static void NUON_WriteVideoRowBytesAux(void* tileP, int dmaFlags, void* vidmemP, unsigned char buf[], int numBytes, int x, int y)
{
	long*			cmd = (long*)tileP;
	int				vcount = numBytes;
	int				odd = x & 1;
	int				lastX = x + vcount - 1;
	int				evenX = x - odd;
	unsigned char*	local = (unsigned char*)tileP + 32;

	if (vcount & 1)
		vcount += 1;
	else if (odd)
		vcount += 2;
// The original has this assert on line 232; the line number is in the
// object, as __assert()'s argument.
#line 232
	assert(vcount <= 128);
	if (odd) {
		int	ctl = kmdmactl;

		_Dma_wait(ctl);
		_SetLocalVar(cmd[0], dmaFlags | 0x2000);
		_SetLocalVar(cmd[1], vidmemP);
		_SetLocalVar(cmd[2], (2 << 16) | (x - 1));
		_SetLocalVar(cmd[3], y | 0x10000);
		_SetLocalVar(cmd[4], local);
		_Dma_do(ctl, cmd, 1);
	}
	if ((lastX & 1) == 0) {
		long	last = (long)(local + odd + numBytes) & ~3;
		int	ctl = kmdmactl;

		_Dma_wait(ctl);
		_SetLocalVar(cmd[0], dmaFlags | 0x2000);
		_SetLocalVar(cmd[1], vidmemP);
		_SetLocalVar(cmd[2], (4 << 16) | (lastX & ~3));
		_SetLocalVar(cmd[3], y | 0x10000);
		_SetLocalVar(cmd[4], last);
		_Dma_do(ctl, cmd, 1);
	}
	movBsysBloc(buf, local + odd, numBytes);
	{
		int	ctl = kmdmactl;

		_Dma_wait(ctl);
		_SetLocalVar(cmd[0], dmaFlags);
		_SetLocalVar(cmd[1], vidmemP);
		_SetLocalVar(cmd[2], (vcount << 16) | evenX);
		_SetLocalVar(cmd[3], y | 0x10000);
		_SetLocalVar(cmd[4], local);
		_Dma_do(ctl, cmd, 1);
	}
}

void NUON_WriteDirectRowBytes(void* tileP, int dmaFlags, void* vidmemP, int count, int numBytes, int x, int y)
{
	long	buf[32];
	long	value = (count << 24) | (count << 16) | (count << 8) | count;
	int		n = (numBytes + 3) >> 2;
	int		curX = x;

	if (n > 32)
		n = 32;
	while (--n >= 0)
		buf[n] = value;
	while (numBytes > 0) {
		n = numBytes;
		if (numBytes > 126) {
			n = 126;
			if (curX & 1)
				n += 1;
		}
		NUON_WriteVideoRowBytesAux(tileP, dmaFlags, vidmemP, (unsigned char*)buf, n, curX, y);
		numBytes -= n;
		curX += n;
	}
}
