/* bget: the C library's allocator. VM Labs used John Walker's BGET
   (public domain, https://www.fourmilab.ch/bget/) configured without
   statistics, pool expansion, debugging or wiping, with a 32-byte quantum
   that includes the buffer header, and with malloc, free and realloc on
   top: the first malloc makes the heap (_heap_size bytes from _heap_start,
   or all the memory up to the top sbrk allows) one pool. */

#include <stdlib.h>
#include <string.h>

typedef long bufsize;

void *sbrk(int);
void *set_heaptop(void *);
extern char heap_start[], heap_size[];

#define SizeQuant 32

struct qlinks {
	struct bfhead *flink;		/* forward link */
	struct bfhead *blink;		/* backward link */
};

/* Header in allocated and free buffers */
struct bhead {
	bufsize prevfree;		/* relative link back to the previous
					   free buffer in memory, or 0 */
	bufsize bsize;			/* buffer size: positive if free,
					   negative if allocated */
};
#define BH(p)	((struct bhead *) (p))

/* Header in directly allocated buffers */
struct bdhead {
	bufsize tsize;			/* total size, including overhead */
	bufsize pad;
	struct bhead bh;		/* common header */
};
#define BDH(p)	((struct bdhead *) (p))

/* Header in free buffers */
struct bfhead {
	struct bhead bh;		/* common allocated/free header */
	struct qlinks ql;		/* links on free list */
	bufsize spare;			/* VM Labs': unused, but freelist has
					   room for it */
};
#define BFH(p)	((struct bfhead *) (p))

static struct bfhead freelist = {	/* list of free buffers */
	{0, 0},
	{&freelist, &freelist}
};

#define QLSize	(sizeof(struct qlinks))
#define SizeQ	((SizeQuant > QLSize) ? SizeQuant : QLSize)

/* End sentinel: value placed in bsize field of dummy block delimiting end
   of pool block. */
#define ESent	((bufsize) (-(((1L << (sizeof(bufsize) * 8 - 2)) - 1) * 2) - 2))

/* Allocate a buffer. */
void *
bget(bufsize requested_size)
{
	bufsize size = requested_size;
	struct bfhead *b;
	void *buf;

	if (size < SizeQ)		/* need at least room for the */
		size = SizeQ;		/* queue links */
	size = (size + sizeof(struct bhead) + (SizeQuant - 1))
		& (~(SizeQuant - 1));

	b = freelist.ql.flink;

	/* Scan the free list searching for the first buffer big enough to
	   hold the requested size buffer. */
	while (b != &freelist) {
		if ((bufsize) b->bh.bsize >= size) {
			/* Split the buffer if enough room remains for a header
			   plus the minimum quantum of allocation. */
			if ((b->bh.bsize - size)
			    > (SizeQ + (sizeof(struct bhead)))) {
				struct bhead *ba, *bn;

				ba = BH(((char *) b) + (b->bh.bsize - size));
				bn = BH(((char *) ba) + size);
				/* Subtract size from length of free block. */
				b->bh.bsize -= size;
				/* Link allocated buffer to the previous free
				   buffer. */
				ba->prevfree = b->bh.bsize;
				/* Plug negative size into user buffer. */
				ba->bsize = -(bufsize) size;
				/* Mark buffer after this one not preceded by
				   free block. */
				bn->prevfree = 0;
				buf = (void *) ((((char *) ba)
						 + sizeof(struct bhead)));
				return buf;
			} else {
				struct bhead *ba;

				ba = BH(((char *) b) + b->bh.bsize);
				/* Give the whole buffer to the caller and
				   remove it from the free list. */
				b->ql.blink->ql.flink = b->ql.flink;
				b->ql.flink->ql.blink = b->ql.blink;
				/* Negate size to mark buffer allocated. */
				b->bh.bsize = -(b->bh.bsize);
				/* Zero the back pointer in the next buffer in
				   memory to indicate that this buffer is
				   allocated. */
				ba->prevfree = 0;
				/* Give user buffer starting at queue links. */
				buf = (void *) &(b->ql);
				return buf;
			}
		}
		b = b->ql.flink;	/* link to next buffer */
	}
	/* No buffer available with requested size free. */
	return NULL;
}

/* Allocate a buffer and clear its contents to binary zeroes. */
void *
bgetz(bufsize size)
{
	char *buf = (char *) bget(size);

	if (buf != NULL) {
		struct bhead *b;
		bufsize rsize;

		b = BH(buf - sizeof(struct bhead));
		rsize = -(b->bsize);
		if (rsize == 0) {
			struct bdhead *bd;

			bd = BDH(buf - sizeof(struct bdhead));
			rsize = bd->tsize - sizeof(struct bdhead);
		} else
			rsize -= sizeof(struct bhead);
		(void) memset(buf, 0, (int) rsize);
	}
	return ((void *) buf);
}

void brel(void *buf);

/* Reallocate a buffer. */
void *
bgetr(void *buf, bufsize size)
{
	void *nbuf;
	bufsize osize;			/* old size of buffer */
	struct bhead *b;

	if ((nbuf = bget(size)) == NULL)	/* acquire new buffer */
		return NULL;
	if (buf == NULL)
		return nbuf;
	b = BH(((char *) buf) - sizeof(struct bhead));
	osize = -b->bsize;
	osize -= sizeof(struct bhead);
	(void) memcpy((char *) nbuf, (char *) buf,	/* copy the data */
		      (int) ((size < osize) ? size : osize));
	brel(buf);
	return nbuf;
}

/* Release a buffer. */
void
brel(void *buf)
{
	struct bfhead *b, *bn;
	bufsize size;

	b = BFH(((char *) buf) - sizeof(struct bhead));
	size = b->bh.bsize;

	/* If the back link is nonzero, the previous buffer is free. */
	if (b->bh.prevfree != 0) {
		/* Consolidate this buffer with the previous free buffer by
		   adding its length (negative: allocated) to it. */
		b = BFH(((char *) b) - b->bh.prevfree);
		b->bh.bsize -= size;
	} else {
		/* Insert this buffer on the free list as an isolated free
		   block. */
		b->ql.flink = &freelist;
		b->ql.blink = freelist.ql.blink;
		freelist.ql.blink = b;
		b->ql.blink->ql.flink = b;
		b->bh.bsize = -b->bh.bsize;
	}

	/* If the next buffer in memory is free, combine it with this one,
	   taking it off the free list. */
	bn = BFH(((char *) b) + b->bh.bsize);
	if (bn->bh.bsize > 0) {
		bn->ql.blink->ql.flink = bn->ql.flink;
		bn->ql.flink->ql.blink = bn->ql.blink;
		b->bh.bsize += bn->bh.bsize;
		bn = BFH(((char *) b) + b->bh.bsize);
	}

	/* The next buffer is allocated. Set the backpointer in it to point to
	   this buffer, the previous free buffer in memory. */
	bn->bh.prevfree = b->bh.bsize;
}

/* Add a region of memory to the buffer pool. */
void
bpool(void *buf, bufsize len)
{
	struct bfhead *b = BFH(buf);
	struct bhead *bn;

	len &= ~(SizeQuant - 1);

	/* Clear the backpointer at the start of the block to indicate that
	   there is no free block prior to this one. */
	b->bh.prevfree = 0;

	/* Chain the new block to the free list. */
	b->ql.flink = &freelist;
	b->ql.blink = freelist.ql.blink;
	freelist.ql.blink = b;
	b->ql.blink->ql.flink = b;

	/* Create a dummy allocated buffer at the end of the pool, which stops
	   the last buffer being combined with what follows. */
	len -= sizeof(struct bhead);
	b->bh.bsize = (bufsize) len;
	bn = BH(((char *) b) + len);
	bn->prevfree = (bufsize) len;
	bn->bsize = ESent;
}

void *
malloc(size_t size)
{
	static int init = 0;
	size_t len = (size_t) heap_size;
	void *pool;

	if (!init) {
		if (len <= 16) {
			/* All the memory up to the top sbrk allows. */
			len = (size_t) set_heaptop(0);
			set_heaptop((void *) len);
			len -= (size_t) heap_start;
		}
		if ((pool = sbrk(len)) == 0)
			return 0;
		bpool(pool, len);
		init = 1;
	}
	return bget(size);
}

void
free(void *p)
{
	brel(p);
}

void *
realloc(void *p, size_t size)
{
	return bgetr(p, size);
}
