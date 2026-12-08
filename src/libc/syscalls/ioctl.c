/* ioctl: the BIOS's _FileIoctl, with the one argument it takes. */

#include <errno.h>
#include <stdarg.h>
#include <nuon/bios.h>

int
ioctl(int fd, int request, ...)
{
	va_list ap;
	void *argp;

	va_start(ap, request);
	argp = va_arg(ap, void *);
	va_end(ap);
	return _FileIoctl(fd, request, argp, &errno);
}
