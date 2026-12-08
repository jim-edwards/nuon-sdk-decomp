/* The C library's global state. VM Labs kept only these two definitions of
   newlib's reent.c (with its spelling), not _reclaim_reent. */

#include <reent.h>

static struct _reent inpure_data = _REENT_INIT (inpure_data);
struct _reent *_impure_ptr = &inpure_data;
