/* bind: the BIOS's _NetBind. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
bind(int s, const void *addr, int addrlen)
{
	return _NetBind(s, addr, addrlen, &errno);
}
