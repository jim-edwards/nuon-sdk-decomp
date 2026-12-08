/* The BIOS's version, asked once and kept. */

#include <nuon/bios.h>

long _bios_version;
long _bios_revision;

long
_get_biosversion(void)
{
	long *info = (long *) _BiosGetInfo();

	_bios_revision = info[1];
	_bios_version = info[0];
	return _bios_version;
}
