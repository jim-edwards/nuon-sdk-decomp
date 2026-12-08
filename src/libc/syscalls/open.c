/* open: the BIOS's _FileOpen, which takes the mode only with O_CREAT. */

#include <errno.h>
#include <fcntl.h>
#include <stdarg.h>
#include <nuon/bios.h>

int
open(const char *path, int flags, ...)
{
	va_list ap;
	int mode;

	if (*path == 0) {
		errno = ENOENT;
		return -1;
	}
	if (!(flags & O_CREAT))
		mode = 0;
	else {
		va_start(ap, flags);
		mode = va_arg(ap, int);
		va_end(ap);
	}
	return _FileOpen(path, flags, mode, &errno);
}
