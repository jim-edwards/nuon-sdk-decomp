/* connect: the BIOS's _NetConnect. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
connect(int s, const void *addr, int addrlen)
{
	return _NetConnect(s, addr, addrlen, &errno);
}
