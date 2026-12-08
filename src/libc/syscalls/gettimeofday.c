/* gettimeofday: the time since the program started, from the BIOS. */

#include <sys/time.h>
#include <nuon/time.h>

int
gettimeofday(struct timeval *tv, struct timezone *tz)
{
	long secs, usecs;

	_TimeElapsed(&secs, &usecs);
	tv->tv_sec = secs;
	tv->tv_usec = usecs;
	return 0;
}
