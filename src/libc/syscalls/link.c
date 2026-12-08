/* link: the BIOS's _FileLink. */

#include <errno.h>
#include <nuon/bios.h>

int
link(const char *oldpath, const char *newpath)
{
	return _FileLink(oldpath, newpath, &errno);
}
