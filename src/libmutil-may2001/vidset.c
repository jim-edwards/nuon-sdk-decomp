/* VidSetup as it was built against the headers of before SDK 0.86.2, whose
   VidDisplay had no fps field (36 bytes, not 40). Space Invaders XL links
   this build. */

#include <string.h>
#include <nuon/video.h>

/* VidDisplay before SDK 0.86.2. */
struct viddisplay36 {
	int dispwidth;
	int dispheight;
	int bordcolor;
	int progressive;
	short pixel_aspect_x;
	short pixel_aspect_y;
	short screen_aspect_x;
	short screen_aspect_y;
	int reserved[3];
};

#define DEFAULT_BORDER_COLOR 0x10808000

void
VidSetup(void *baseaddr, long dmaflags, int dmawidth, int dmaheight,
	 int filtertype)
{
	struct viddisplay36 display;
	VidChannel mainch;

	memset(&display, 0, sizeof(display));
	memset(&mainch, 0, sizeof(mainch));

	display.dispwidth = -1;
	display.dispheight = -1;
	display.bordcolor = DEFAULT_BORDER_COLOR;
	display.progressive = 0;

	mainch.dmaflags = dmaflags;
	mainch.base = baseaddr;
	mainch.dest_xoff = -1;
	mainch.dest_yoff = -1;
	mainch.dest_width = 720;
	mainch.dest_height = 479;	/* not 480: early BIOSes need it */
	mainch.src_xoff = 0;
	mainch.src_yoff = 0;
	mainch.src_width = dmawidth;
	mainch.src_height = dmaheight;
	mainch.vfilter = filtertype;
	mainch.hfilter = VID_HFILTER_4TAP;

	_VidConfig((VidDisplay *) &display, &mainch, (VidChannel *) 0,
		   (void *) 0);
}
