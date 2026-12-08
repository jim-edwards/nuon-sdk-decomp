/* _IntSetVector: BIOS versions up to 1.0.2 have no _IntSetVectorX for the
   ordinary interrupts; for them the vector table is changed here. */

#include <nuon/bios.h>

extern long _bios_version;
long _get_biosversion(void);
void *_IntSetVectorX(int which, void *fn);

/* Disables the interrupts in mask. */
static void clear_inten1(long mask);
__asm__ ("_clear_inten1:\n"
	 "\trts\n"
	 "\tst_s r0,inten1clr\n"
	 "\tnop");

void *
_IntSetVector(int which, void *fn)
{
	long version = _bios_version;
	int old;
	void **table;
	void *was;

	if (version == 0)
		version = _get_biosversion();
	old = (unsigned long) version <= 0x10002;
	if (!old || fn || which == 31 || which == 29 || which == 4)
		return _IntSetVectorX(which, fn);
	if (version == 0x10000)
		table = (void **) 0x80000894;
	else
		table = (void **) 0x80000850;
	clear_inten1(1 << which);
	was = table[which];
	table[which] = fn;
	return was;
}
