/* write: the BIOS's _FileWrite. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

int
write(int fd, const void *buf, size_t len)
{
	return _FileWrite(fd, (char *) buf, len, &errno);
}
