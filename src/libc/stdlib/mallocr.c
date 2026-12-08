/* The reentrant allocator entry points: VM Labs' C library allocates with
   bget (bget.c's malloc, free and realloc), not newlib's mallocr.c. */

#include <stdlib.h>
#include <reent.h>

void *
_malloc_r(struct _reent *ptr, size_t size)
{
	return malloc(size);
}

void
_free_r(struct _reent *ptr, void *p)
{
	free(p);
}

void *
_realloc_r(struct _reent *ptr, void *p, size_t size)
{
	return realloc(p, size);
}
