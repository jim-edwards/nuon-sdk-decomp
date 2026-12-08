/* sendto: the BIOS's _NetSendto. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
sendto(int s, const void *buf, int len, int flags, const void *to, int tolen)
{
	return _NetSendto(s, buf, len, flags, to, tolen, &errno);
}
