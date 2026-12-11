// tmVar: a time in frames, printed and in seconds.

#include "dvd.h"

extern "C" int printf(char *msg, ...);

void TmVar::print()
{
	int var = val_ & TC_HIDE;
	int fps = (val_ >> TC_SHIFT) ? 30 : 25;

	printf("HMSF:%2d:%2d:%2d:%2d (0x%x)\n", var / fps / 60 / 60, var / fps / 60 % 60,
	       var / fps % 60, var % fps, val_);
}

// Seconds in 16.16 fixed point. At 25 frames a second the original shifts
// by 16 plus the fraction (+ binds tighter than <<), and so does this.
unsigned long TmVar::SecsInFixedPoint()
{
	int var = val_ & TC_HIDE;

	if ((val_ >> TC_SHIFT) == 0)
		return var / 25 << 16 + ((var % 25) << 16) / 25;
	return (var / 30 << 16) + ((var % 30) << 16) / 30;
}
