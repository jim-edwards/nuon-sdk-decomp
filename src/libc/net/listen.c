/* listen: the BIOS's _NetListen. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include "net.h"

int
listen(int s, int backlog)
{
	return _NetListen(s, backlog, &errno);
}
