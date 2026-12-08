/* isatty: the BIOS's _FileIsatty. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

int
isatty(int fd)
{
	return _FileIsatty(fd, &errno);
}
