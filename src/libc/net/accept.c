/* accept: the BIOS's _NetAccept, but for BIOS 1.0.31 (the N2000's first),
   whose accept is broken: there the BIOS's jump table entry is pointed at
   a replacement, the first time accept is called, unless something has
   already replaced it.

   The replacement works on that BIOS's own data: its socket table and the
   TCP stack's control block, at fixed addresses. The names here are ours. */

#include <errno.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <nuon/bios.h>
#include "net.h"

/* A socket in BIOS 1.0.31's table. */
struct n2000_socket {
	int state;		/* in use */
	int owner;		/* the socket it was accepted on, or 0 */
	int handle;		/* the TCP stack's */
	int id;			/* the socket number: a sequence number and the
				   index in the table */
};

struct n2000_tcp {
	int reserved[3];
	int (*accept)(struct n2000_tcp *, struct n2000_socket *, void *addr,
		      int *addrlen, int *err);
};

#define N2000_SOCKETS	40
#define N2000_TABLE	((struct n2000_socket *) 0x80000c80)
#define N2000_TCP	(*(struct n2000_tcp **) 0x80000818)
#define N2000_NETACCEPT	((void *) 0x8076805a)

static int __n2000_v1_accept(int s, void *addr, int *addrlen, int *errnum);

int
accept(int s, void *addr, int *addrlen)
{
	static int firsttime = 1;
	void *old;
	int *info;

	if (firsttime) {
		info = (int *) _BiosGetInfo();
		if (info[0] == 0x10000 && info[1] == 0x1f0000) {
			old = _PatchJumptable(_NetAccept, __n2000_v1_accept);
			if (old != N2000_NETACCEPT)
				_PatchJumptable(_NetAccept, old);
		}
		firsttime = 0;
	}
	return _NetAccept(s, addr, addrlen, &errno);
}

static int
__n2000_v1_accept(int s, void *addr, int *addrlen, int *errnum)
{
	static int sequence = 0x800000;
	struct n2000_tcp *tcp;
	int index, i, handle;
	int err = 0;

	tcp = N2000_TCP;
	if (tcp == 0) {
		*errnum = EIO;
		return -1;
	}
	index = s & 255;
	if (N2000_TABLE[index].id != s) {
		*errnum = EBADF;
		return -1;
	}
	for (i = 0; i < N2000_SOCKETS; i++) {
		if (N2000_TABLE[i].state != 0 || N2000_TABLE[i].owner != 0)
			continue;
		handle = tcp->accept(tcp, &N2000_TABLE[index], addr, addrlen,
				     &err);
		N2000_TABLE[i].handle = handle;
		if (handle == -1) {
			N2000_TABLE[i].handle = 0;
			N2000_TABLE[i].owner = 0;
			N2000_TABLE[i].state = 0;
			N2000_TABLE[i].id = 0;
			*errnum = err;
			return -1;
		}
		if (++sequence == 0x1000000)
			sequence = 1;
		N2000_TABLE[i].id = (sequence << 8) + i;
		N2000_TABLE[i].owner = N2000_TABLE[index].owner;
		return N2000_TABLE[i].id;
	}
	*errnum = EMFILE;
	return -1;
}
