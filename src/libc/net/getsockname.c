/* getsockname: the BIOS's _NetGetsockname. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
getsockname(int s, void *addr, int *addrlen)
{
	return _NetGetsockname(s, addr, addrlen, &errno);
}
