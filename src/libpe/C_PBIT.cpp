// C_PBIT: the cell playback information table.

#include "dvd.h"

// The cell numbered cn (from 1), in c; false if there's no such cell.
int C_PBIT::Find(C_PBI &c, unsigned short cn)
{
	if (!IsValid() || cn == 0 || cn > Cells()) {
		c.Invalidate();
		return 0;
	}
	c.SetVOBS_SA(VOBS_SA());
	c.SetCN(cn);
	Locate(c, (cn - 1) * 24);
	return IsValid();
}
