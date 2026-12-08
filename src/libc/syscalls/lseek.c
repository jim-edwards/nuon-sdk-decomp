/* lseek: the BIOS's _FileLseek. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

off_t
lseek(int fd, off_t offset, int whence)
{
	return _FileLseek(fd, offset, whence, &errno);
}
