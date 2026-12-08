/* sendmsg: the BIOS's _NetSendmsg. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
sendmsg(int s, const void *msg, int flags)
{
	return _NetSendmsg(s, msg, flags, &errno);
}
