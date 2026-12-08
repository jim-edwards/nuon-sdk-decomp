/* The BIOS's network calls, which no SDK header declares: each takes the
   socket call's arguments and where to put the error number. */

int _NetAccept(int s, void *addr, int *addrlen, int *errnum);
int _NetBind(int s, const void *addr, int addrlen, int *errnum);
int _NetConnect(int s, const void *addr, int addrlen, int *errnum);
int _NetGetpeername(int s, void *addr, int *addrlen, int *errnum);
int _NetGetsockname(int s, void *addr, int *addrlen, int *errnum);
int _NetGetsockopt(int s, int level, int opt, void *oval, int *olen, int *errnum);
int _NetSetsockopt(int s, int level, int opt, const void *oval, int olen, int *errnum);
int _NetListen(int s, int backlog, int *errnum);
int _NetShutdown(int s, int how, int *errnum);
int _NetSocket(int family, int type, int protocol, int *errnum);
int _NetRecv(int s, void *buf, int len, int flags, int *errnum);
int _NetSend(int s, const void *buf, int len, int flags, int *errnum);
int _NetRecvfrom(int s, void *buf, int len, int flags, void *from, int *fromlen, int *errnum);
int _NetSendto(int s, const void *buf, int len, int flags, const void *to, int tolen, int *errnum);
int _NetRecvmsg(int s, void *msg, int flags, int *errnum);
int _NetSendmsg(int s, const void *msg, int flags, int *errnum);
int _NetGethostname(char *name, int len, int *errnum);
int _NetSethostname(const char *name, int len, int *errnum);
