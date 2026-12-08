/* stat: the BIOS's _FileStat. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

int
stat(const char *path, struct stat *buf)
{
	return _FileStat(path, buf, &errno);
}
