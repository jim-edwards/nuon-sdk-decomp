/* read: the BIOS's _FileRead. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

int
read(int fd, void *buf, size_t len)
{
	return _FileRead(fd, buf, len, &errno);
}
