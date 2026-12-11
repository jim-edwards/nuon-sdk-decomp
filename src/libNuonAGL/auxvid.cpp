// auxvid: fills in a video channel to show a display pixmap at an offset,
// cropped to the 720 x 480 screen.

#include <string.h>
#include "auxvid.h"

void mmlConfigChan(VidChannel* vP, mmlDisplayPixmap* sP, int horOffset, int vertOffset, int horFilter, int hScale)
{
	memset(vP, 0, sizeof(vP));
	vP->src_xoff = 0;
	vP->src_yoff = 0;
	vP->src_width = MIN(sP->wide, 720 - horOffset);
	vP->src_height = MIN(sP->high, 480 - vertOffset);
	vP->vfilter = 0;
	vP->hfilter = horFilter;
	vP->dmaflags = sP->dmaFlags;
	vP->base = sP->memP;
	vP->dest_xoff = horOffset;
	vP->dest_yoff = vertOffset;
	vP->dest_width = vP->src_width * hScale;
	vP->dest_height = sP->high;
	vP->alpha = 0;
}

void mmlConfigOSD(VidChannel* vP, mmlDisplayPixmap* sP, int horOffset, int vertOffset, int hScale)
{
	mmlConfigChan(vP, sP, horOffset, vertOffset, 0, hScale);
}

void mmlConfigMain(VidChannel* vP, mmlDisplayPixmap* sP, int horOffset, int vertOffset)
{
	mmlConfigChan(vP, sP, horOffset, vertOffset, 4, 1);
}
