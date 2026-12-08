/* close: the BIOS's _FileClose. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

int
close(int fd)
{
	return _FileClose(fd, &errno);
}
