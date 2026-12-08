/* lstat: the BIOS's _FileLstat. */

#include <errno.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <nuon/bios.h>

int
lstat(const char *path, struct stat *buf)
{
	return _FileLstat(path, buf, &errno);
}
