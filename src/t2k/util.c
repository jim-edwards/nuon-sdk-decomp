/* util: T2K's utilities: reading a file into memory, a sort, and 16.16
   fixed-point multiplication, division, sine and distance. (Written from
   libAGL's util.o; ReadFileIntoMemory's asserts are on the original's
   lines.) */

#include <stdio.h>
#include <assert.h>

typedef long F16Dot16;
typedef struct tsiMemObject tsiMemObject;

extern void *tsi_AllocMem(tsiMemObject *t, size_t size);

void util_SortShortArray(short *a, long n);
F16Dot16 util_FixMul(F16Dot16 a, F16Dot16 b);
F16Dot16 util_FixDiv(F16Dot16 a, F16Dot16 b);
F16Dot16 util_FixSin(F16Dot16 angle);
F16Dot16 util_EuclidianDistance(F16Dot16 dx, F16Dot16 dy);

/* Reads the file fname into memory from mem; *size is its size. Any
   failure is an assert. */
void *ReadFileIntoMemory(tsiMemObject *mem, char *fname, unsigned long *size)
{
	FILE *fp;
	int error;
	void *data;
	size_t count;

	/* (each step and the assert of how it went are on one line) */




	assert(fname != NULL);
	fp = fopen(fname, "rb"); assert(fp != NULL);
	error = fseek(fp, 0L, SEEK_END); assert(error == 0);
	*size = ftell(fp); assert(ferror(fp) == 0);
	error = fseek(fp, 0L, SEEK_SET); assert(error == 0);
	data = tsi_AllocMem(mem, *size); assert(data != NULL);
	count = fread(data, 1, *size, fp); assert(ferror(fp) == 0 && count == *size);
	error = fclose(fp); assert(error == 0);
	return data;
}

/* Sorts a[0..n-1] into ascending order (a bubble sort). */
void util_SortShortArray(short *a, long n)
{
	long i;
	short tmp;
	int swapped;

	n--;
	do {
		swapped = 0;
		for (i = 0; i < n; i++)
			if (a[i + 1] < a[i]) {
				tmp = a[i];
				a[i] = a[i + 1];
				a[i + 1] = tmp;
				swapped = 1;
			}
	} while (swapped);
}

/* a * b, from four 16 by 16 bit products. */
F16Dot16 util_FixMul(F16Dot16 a, F16Dot16 b)
{
	F16Dot16 sign;
	unsigned long a1, b1, a0, b0;

	if (a < 0) {
		a = -a;
		sign = -1;
		if (b < 0) {
			sign = 1;
			b = -b;
		}
	} else {
		sign = 1;
		if (b < 0) {
			sign = -1;
			b = -b;
		}
	}
	a1 = (unsigned long) a >> 16;
	a0 = (unsigned short) a;
	b1 = (unsigned long) b >> 16;
	b0 = (unsigned short) b;
	return sign * ((a1 * b1 << 16) + (b1 * a0 + a1 * b0) + (a0 * b0 >> 16));
}

/* a / b: the whole part, then the fraction, from the remainder (scaled
   down with b until it can be shifted up 16 bits). */
F16Dot16 util_FixDiv(F16Dot16 a, F16Dot16 b)
{
	F16Dot16 sign;
	unsigned long q, r;

	if (a < 0) {
		a = -a;
		sign = -1;
		if (b < 0) {
			sign = 1;
			b = -b;
		}
	} else {
		sign = 1;
		if (b < 0) {
			sign = -1;
			b = -b;
		}
	}
	q = (unsigned long) a / b;
	r = (unsigned long) a % b;
	q <<= 16;
	while (r > 0xffff) {
		r >>= 1;
		b >>= 1;
	}
	return sign * ((r << 16) / b + q);
}

/* The sine of angle (16.16 degrees, 0 to 90), from a polynomial in its
   distance from 45 degrees. */
F16Dot16 util_FixSin(F16Dot16 angle)
{
	F16Dot16 x, x2, x3, x4, x5, s;

	if (angle > 90L << 16)
		angle = 90L << 16;
	else if (angle < 0)
		angle = 0;
	x = angle / 90 - 0x8000;
	x2 = (x * x) >> 15;
	x3 = (x2 * x) >> 15;
	x4 = (x2 * x2) >> 15;
	x5 = (x3 * x2) >> 15;
	s = 46343 + ((x * 18198) >> 14) + ((x2 * -14284) >> 15)
	    + ((x3 * -3742) >> 15) + ((x4 * 711) >> 15) + ((x5 * 114) >> 15);
	if (s > 0x10000)
		s = 0x10000;
	return s;
}

/* sqrt(dx * dx + dy * dy): three steps of Newton's method from a first
   guess. */
F16Dot16 util_EuclidianDistance(F16Dot16 dx, F16Dot16 dy)
{
	F16Dot16 root;

	if (dx < 0)
		dx = -dx;
	if (dy < 0)
		dy = -dy;
	if (dx == 0)
		return dy;
	if (dy == 0)
		return dx;
	if (dx > dy)
		root = dx + (dy >> 1);
	else
		root = dy + (dx >> 1);
	root = (util_FixMul(dx, util_FixDiv(dx, root)) + root
		+ util_FixMul(dy, util_FixDiv(dy, root)) + 1) >> 1;
	root = (util_FixMul(dx, util_FixDiv(dx, root)) + root
		+ util_FixMul(dy, util_FixDiv(dy, root)) + 1) >> 1;
	root = (util_FixMul(dx, util_FixDiv(dx, root)) + root
		+ util_FixMul(dy, util_FixDiv(dy, root)) + 1) >> 1;
	return root;
}
