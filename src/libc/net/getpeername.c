/* getpeername: the BIOS's _NetGetpeername. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
getpeername(int s, void *addr, int *addrlen)
{
	return _NetGetpeername(s, addr, addrlen, &errno);
}
