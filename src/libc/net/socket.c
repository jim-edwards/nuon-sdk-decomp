/* socket: the BIOS's _NetSocket. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
socket(int family, int type, int protocol)
{
	return _NetSocket(family, type, protocol, &errno);
}
