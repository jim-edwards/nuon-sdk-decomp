/* fstat: the BIOS's _FileFstat. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

int
fstat(int fd, struct stat *buf)
{
	return _FileFstat(fd, buf, &errno);
}
