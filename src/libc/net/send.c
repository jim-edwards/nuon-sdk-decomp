/* send: the BIOS's _NetSend. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
send(int s, const void *buf, int len, int flags)
{
	return _NetSend(s, buf, len, flags, &errno);
}
