/* recvmsg: the BIOS's _NetRecvmsg. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
recvmsg(int s, void *msg, int flags)
{
	return _NetRecvmsg(s, msg, flags, &errno);
}
