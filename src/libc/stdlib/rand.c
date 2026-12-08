/* rand, srand: VM Labs replaced newlib's linear congruential generator with
   Park and Miller's "minimal standard" generator (Schrage's method, so the
   products fit in 32 bits). */

#include <stdlib.h>
#include <reent.h>

int
_DEFUN (_rand_r, (ptr),
	struct _reent *ptr)
{
  long x = ptr->_next;

  ptr->_next = 16807 * (x % 127773) - 2836 * (x / 127773);
  if (ptr->_next < 0)
    ptr->_next += 0x7fffffff;
  return ptr->_next;
}

void
_DEFUN (_srand_r, (ptr, seed),
	struct _reent *ptr _AND
	unsigned int seed)
{
  ptr->_next = seed;
}

#ifndef _REENT_ONLY

int
_DEFUN_VOID (rand)
{
  return _rand_r (_REENT);
}

void
_DEFUN (srand, (seed),
	unsigned int seed)
{
  _srand_r (_REENT, seed);
}

#endif
