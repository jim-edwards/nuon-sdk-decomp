/* getsockopt: the BIOS's _NetGetsockopt. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
getsockopt(int s, int level, int opt, void *oval, int *olen)
{
	return _NetGetsockopt(s, level, opt, oval, olen, &errno);
}
