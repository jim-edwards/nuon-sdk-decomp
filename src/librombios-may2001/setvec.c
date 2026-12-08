/* _IntSetVector as the May 2001 SDK has it: BIOS versions before 1.3
   (and 1.3 before revision 16) have no _IntSetVectorX for the ordinary
   interrupts; for them the vector table is changed here. */

#include <nuon/bios.h>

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
	static struct BiosInfo *binfo;
	static int badrom;		/* a BIOS without _IntSetVectorX */
	void **table;
	void *was;

	if (binfo == 0) {
		binfo = _BiosGetInfo();
		badrom = binfo->major_version <= 1
			&& (binfo->minor_version <= 2
			    || (binfo->minor_version == 3
				&& binfo->vm_revision <= 15));
	}
	if (!badrom || fn || which == 31 || which == 29 || which == 4)
		return _IntSetVectorX(which, fn);
	if (binfo->minor_version == 0)
		table = (void **) 0x80000894;
	else
		table = (void **) 0x80000850;
	clear_inten1(1 << which);
	was = table[which];
	table[which] = fn;
	return was;
}
