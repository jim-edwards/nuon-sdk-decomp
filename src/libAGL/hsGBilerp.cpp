// hsGBilerp: the weights for bilinear interpolation at each quarter-pixel
// position, indexed by HS_BILERP_INDEX: the four corners' shares, out of
// 16, of the point x/4 across and y/4 down.

#include "hsGBilerp.h"

#define F(x, y)	{ (4 - (x)) * (4 - (y)), (x) * (4 - (y)), \
		  (4 - (x)) * (y), (x) * (y) }
#define ROW(y)	F(0, y), F(1, y), F(2, y), F(3, y)

const hsGBilerpFactors gBilerpFactors[] = {
	ROW(0), ROW(1), ROW(2), ROW(3)
};
