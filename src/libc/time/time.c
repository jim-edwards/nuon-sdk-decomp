/* time: newlib has it under #if 0; VM Labs built it. */

#include <_ansi.h>
#include <reent.h>
#include <sys/types.h>
#include <sys/time.h>

time_t
time(time_t *t)
{
	struct timeval now;

	if (_gettimeofday_r(_REENT, &now, (struct timezone *) 0) >= 0) {
		if (t)
			*t = now.tv_sec;
		return now.tv_sec;
	}
	return -1;
}
