/* recvfrom: the BIOS's _NetRecvfrom. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
recvfrom(int s, void *buf, int len, int flags, void *from, int *fromlen)
{
	return _NetRecvfrom(s, buf, len, flags, from, fromlen, &errno);
}
