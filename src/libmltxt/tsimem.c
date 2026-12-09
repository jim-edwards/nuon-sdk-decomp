/* tsimem: T2K's memory handler. Every block it hands out has a stamp and
   its size before it and two guard bytes after, and is listed in the
   handler's table, so that a bad pointer or an overrun is caught, and so
   that tsi_EmergencyShutDown can free everything. Errors longjmp back to
   the handler's environment. (Written from libmltxt's tsimem.o; its
   asserts are on the original's lines.) */

#include <stdlib.h>
#include <setjmp.h>
#include <assert.h>

#define MAGIC1		0xab1500ff	/* the handler's stamps */
#define MAGIC2		0xa5a55a5a
#define STATE_OK	0xaa005501
#define STATE_ERROR	0x5500aaff
#define PRE_STAMP	0xaa53c5aa	/* before each block */
#define POST_STAMP1	0x5a		/* and the two bytes after it */
#define POST_STAMP2	0xf0
#define MAX_POINTERS	256
#define ERR_MALLOC_FAILED	10008
typedef struct {
	long stamp1;
	long numPointers;
	long maxPointers;
	void **base;
	jmp_buf env;
	long state;
	long stamp2;
} tsiMemObject;

void tsi_Error(tsiMemObject *t, int errcode)
{
	t->state = STATE_ERROR;
	longjmp(t->env, errcode);
}

tsiMemObject *tsi_NewMemhandler(int *errCode)
{
	tsiMemObject *t = NULL;
	long i;

	assert(errCode != NULL);
	*errCode = 0;
	t = (tsiMemObject *) malloc(sizeof(tsiMemObject));
	if (t != NULL) {
		t->stamp1 = MAGIC1;
		t->state = STATE_OK;
		t->stamp2 = MAGIC2;
		t->numPointers = 0;
		t->maxPointers = MAX_POINTERS;
		t->base = (void **) malloc(sizeof(void *) * t->maxPointers);
		if (t->base != NULL) {
			for (i = 0; i < t->maxPointers; i++)
				t->base[i] = NULL;
			return t;
		}
		free(t);
		t = NULL;
	}
	*errCode = ERR_MALLOC_FAILED;
	return t;
}

#define ERR_BAD_POINTER		10009
#define ERR_NULL_HANDLER	10011
#define ERR_TOO_MANY_POINTERS	10012
#define ERR_BAD_POINTER_COUNT	10013
#define ERR_REALLOC_FAILED	10014
#define ERR_POINTER_NOT_FOUND	10015
#define ERR_TABLE_FULL		10017

/* Frees the handler, which must have nothing left in its table: whoever
   allocated through it frees what they allocated first (or, after an
   error, the handler's owner calls tsi_EmergencyShutDown instead, which
   frees it all, blocks and handler). */

void tsi_DeleteMemhandler(tsiMemObject *t)
{
	assert(t->stamp1 == MAGIC1 && t->stamp2 == MAGIC2);
	assert(t->numPointers == 0);
	free(t->base);
	free(t);
}

/* Frees the handler and everything still in its table, after an error. */
void tsi_EmergencyShutDown(tsiMemObject *t)
{
	long i, max;
	void **base;

	if (t != NULL) {
		max = t->maxPointers;
		base = t->base;
		for (i = 0; i < max; i++)
			if (base[i] != NULL)
				free(base[i]);
		free(base);
		free(t);
	}
}

/* Checks the stamps around the block at p. */
#define CHECK_BLOCK(t, p) do { \
	long n_; \
	if (((long *) (p))[0] != PRE_STAMP) \
		tsi_Error(t, ERR_BAD_POINTER); \
	n_ = ((long *) (p))[1]; \
	if ((p)[8 + n_] != POST_STAMP1) \
		tsi_Error(t, ERR_BAD_POINTER); \
	if ((p)[9 + n_] != POST_STAMP2) \
		tsi_Error(t, ERR_BAD_POINTER); \
} while (0)

void *tsi_AllocMem(tsiMemObject *t, size_t size)
{
	unsigned char *p;
	long i, max;
	void **base;

	if (t == NULL)
		tsi_Error(t, ERR_NULL_HANDLER);
	p = (unsigned char *) malloc(size + 10);
	if (p == NULL)
		tsi_Error(t, ERR_MALLOC_FAILED);
	((long *) p)[0] = PRE_STAMP;
	((long *) p)[1] = size;
	p[8 + size] = POST_STAMP1;
	p[9 + size] = POST_STAMP2;
	if (t->numPointers >= t->maxPointers)
		tsi_Error(t, ERR_TOO_MANY_POINTERS);
	max = t->maxPointers;
	base = t->base;
	for (i = 0; i < max; i++)
		if (base[i] == NULL) {
			base[i] = p;
			t->numPointers++;
			break;
		}
	if (i >= max)
		tsi_Error(t, ERR_TABLE_FULL);
	return p + 8;
}

void *tsi_ReAllocMem(tsiMemObject *t, void *mem, size_t size)
{
	unsigned char *p;
	long i, max;
	void **base;

	if (mem == NULL)
		return NULL;
	p = (unsigned char *) mem - 8;
	CHECK_BLOCK(t, p);
	base = t->base;
	max = t->maxPointers;
	if (t->numPointers <= 0 || t->numPointers > max)
		tsi_Error(t, ERR_BAD_POINTER_COUNT);
	for (i = 0; i < max; i++)
		if (base[i] == p) {
			base[i] = p = (unsigned char *) realloc(p, size + 10);
			if (p == NULL)
				tsi_Error(t, ERR_REALLOC_FAILED);
			if (((long *) p)[0] != PRE_STAMP)
				tsi_Error(t, ERR_BAD_POINTER);
			((long *) p)[1] = size;
			p[8 + size] = POST_STAMP1;
			p[9 + size] = POST_STAMP2;
			break;
		}
	if (i >= t->maxPointers)
		tsi_Error(t, ERR_POINTER_NOT_FOUND);
	return p + 8;
}

void tsi_DeAllocMem(tsiMemObject *t, void *mem)
{
	unsigned char *p;
	long i, max;
	void **base;

	if (t == NULL)
		tsi_Error(t, ERR_NULL_HANDLER);
	if (mem != NULL) {
		p = (unsigned char *) mem - 8;
		CHECK_BLOCK(t, p);
		base = t->base;
		max = t->maxPointers;
		if (t->numPointers > max)
			tsi_Error(t, ERR_TOO_MANY_POINTERS);
		for (i = 0; i < max; i++)
			if (base[i] == p) {
				base[i] = NULL;
				t->numPointers--;
				break;
			}
		if (i >= t->maxPointers)
			tsi_Error(t, ERR_POINTER_NOT_FOUND);
		free(p);
	}
}
