// printfBgnd: printf for the presentation engine, which formats into a
// buffer and hands it to the host (API_HostWrite), and a hex dump.

extern "C" int sprintf(char *buf, const char *fmt, ...);
extern "C" int API_HostWrite(char *buf, int len);

// The arguments after msg are on the stack after it: up to 15 of them are
// passed on, as words.
#define ARG(n)	(((long *) &msg)[n])

extern "C" int printf(char *msg, ...)
{
	char tmp1[256];
	int result;

	result = sprintf(tmp1, msg, ARG(1), ARG(2), ARG(3), ARG(4), ARG(5), ARG(6),
			 ARG(7), ARG(8), ARG(9), ARG(10), ARG(11), ARG(12), ARG(13),
			 ARG(14), ARG(15));
	API_HostWrite(tmp1, result);
	return result;
}

// Prints up to 16 of the count bytes at adr in hex, on a line; returns how
// many are left.
int print16bytes(unsigned char *adr, int count)
{
	int n;

	for (n = 0; n < 16; n++) {
		if (count) {
			printf("%02X%c", *adr, n < 15 && count > 1 ? ' ' : '\n');
			count--;
			adr++;
		}
	}
	return count;
}
