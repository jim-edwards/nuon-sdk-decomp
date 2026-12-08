/* unlink: the BIOS's _FileUnlink. */

#include <errno.h>
#include <nuon/bios.h>

int
unlink(const char *path)
{
	return _FileUnlink(path, &errno);
}
