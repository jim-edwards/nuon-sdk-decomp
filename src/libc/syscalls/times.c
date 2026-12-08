/* times: the time since the program started, from the BIOS, counted as
   the system's. */

#include <sys/times.h>
#include <nuon/time.h>

clock_t
times(struct tms *buf)
{
	clock_t t = _TimeElapsed(0, 0);

	if (buf) {
		buf->tms_utime = 0;
		buf->tms_stime = t;
		buf->tms_cutime = 0;
		buf->tms_cstime = 0;
	}
	return t;
}
