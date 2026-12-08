/* access: there is no way to ask, so never allowed. */

#include <errno.h>

int
access(const char *path, int mode)
{
	errno = ENOSYS;
	return -1;
}
