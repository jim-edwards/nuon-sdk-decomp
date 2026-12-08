/* recv: the BIOS's _NetRecv. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
recv(int s, void *buf, int len, int flags)
{
	return _NetRecv(s, buf, len, flags, &errno);
}
