/* t2kstrm: T2K's input streams, which read big-endian numbers and bytes
   from font data in memory or, through a function the caller gives, from
   anywhere else. (Written from libAGL's t2kstrm.o; its asserts are on the
   original's lines.) */

#include <string.h>
#include <setjmp.h>
#include <assert.h>

typedef struct { long stamp1, numPointers, maxPointers; void **base; jmp_buf env; } tsiMemObject; /* (its start) */

extern void *tsi_AllocMem(tsiMemObject *t, size_t size);
extern void tsi_DeAllocMem(tsiMemObject *t, void *p);
extern void tsi_EmergencyShutDown(tsiMemObject *t);
/* Reads numBytes from offset in the data that id names into dataOut */
typedef void (*PF_READ_TO_RAM)(void *id, unsigned char *dataOut, unsigned long offset, long numBytes);

typedef struct {
	unsigned char *privateBase;	/* the data, when it's in memory */
	PF_READ_TO_RAM ReadToRamFunc;	/* otherwise, how to read it */
	void *nonRamID;
	unsigned char tmp_ch;
	unsigned long pos, maxPos;
	unsigned long posZero;		/* where the stream starts in the data */
	char constructorType;		/* which New_ made it */
	tsiMemObject *mem;
	unsigned long bitBuffer;
	long bitCount;
} InputStream;

long ReadInt32(InputStream *t)
{
	unsigned long pos = t->pos;
	unsigned char *ptr, buf[4];
	long lData;

	if (t->privateBase == NULL) {
		ptr = buf;
		t->ReadToRamFunc(t->nonRamID, ptr, pos, 4);
	} else
		ptr = &t->privateBase[pos];
	pos += 4;
	assert(pos <= t->maxPos);
	t->pos = pos;
	lData = *ptr++;
	lData <<= 8;
	lData |= *ptr++;
	lData <<= 8;
	lData |= *ptr++;
	lData <<= 8;
	lData |= *ptr;
	return lData;
}

/* The 16-bit and 8-bit reads are the same, with fewer bytes. Each byte is
   read where it is when the data is in memory, or into a buffer on the
   stack otherwise, and the stream's position is checked against its end
   before it moves.

   The numbers are big-endian, as in the font files, and signed. */

short ReadInt16(InputStream *t)
{
	unsigned long pos = t->pos;
	unsigned char *ptr;
	unsigned char buf[2];
	short sData;

	if (t->privateBase == NULL) {
		ptr = buf;
		t->ReadToRamFunc(t->nonRamID, ptr, pos, 2);
	} else
		ptr = &t->privateBase[pos];
	pos += 2;
	assert(pos <= t->maxPos);
	t->pos = pos;
	sData = *ptr++;
	sData <<= 8;
	sData |= *ptr;
	return sData;
}

/* An unsigned byte; a byte that's past the end of the stream is an
   assert, as in the reads above, but the check is made before the
   position moves. ReadUnsignedNumber has a faster version that doesn't
   check at all (READ_UNSIGNED_BYTE).

   (The value is unsigned.) */

unsigned char ReadUnsignedByte(InputStream *t)
{
	unsigned long pos = t->pos;
	unsigned char *ptr;
	unsigned char buf[1];
	unsigned char c;

	if (t->privateBase == NULL) {
		ptr = buf;
		t->ReadToRamFunc(t->nonRamID, ptr, pos, 1);
	} else
		ptr = &t->privateBase[pos];
	assert(pos < t->maxPos);
	c = *ptr;
	pos++;
	t->pos = pos;
	return c;
}

/* numBytes bytes into dataOut, copied from memory with bcopy, or read
   with the stream's function. Nothing is read when numBytes is zero or
   less, and reading past the stream's end is an assert, as above. All
   the reads use the stream's position, pos, which starts at posZero, and
   end it at maxPos.

   (The stream's function reads from the start of its data, so it is given
   the position, not the position less posZero.) */

void Read(InputStream *t, unsigned char *dataOut, long numBytes)
{
	unsigned long pos;

	if (numBytes > 0) {
		pos = t->pos;
		if (t->privateBase == NULL)
			t->ReadToRamFunc(t->nonRamID, dataOut, pos, numBytes);
		else
			bcopy((char *)&t->privateBase[pos], (char *)dataOut, numBytes);
		pos += numBytes;
		assert(pos <= t->maxPos);
		t->pos = pos;
	}
}

unsigned long SizeInStream(InputStream *stream)
{
	return stream->maxPos - stream->posZero;
}

/* Where the stream's data starts, when it is in memory (only a stream in
   memory can say) */
unsigned char *GetEntireStreamIntoMemory(InputStream *stream)
{
	assert(stream->privateBase != NULL);
	return stream->privateBase + stream->posZero;
}

InputStream *New_InputStream(tsiMemObject *mem, unsigned char *data, unsigned long length, int *errCode)
{
	InputStream *t;

	if (errCode == NULL || (*errCode = setjmp(mem->env)) == 0) {
		t = (InputStream *)tsi_AllocMem(mem, sizeof(InputStream));
		t->mem = mem;
		t->privateBase = data;
		t->ReadToRamFunc = NULL;
		t->nonRamID = NULL;
		t->pos = 0;
		t->posZero = 0;
		t->maxPos = length;
		t->bitBuffer = 0;
		t->bitCount = 0;
		t->constructorType = 1;
	} else {
		t = NULL;
		tsi_EmergencyShutDown(mem);
	}
	return t;
}

InputStream *New_InputStream2(tsiMemObject *mem, InputStream *in, unsigned long offset, unsigned long length, int *errCode)
{
	InputStream *t;

	if (errCode == NULL || (*errCode = setjmp(mem->env)) == 0) {
		t = (InputStream *)tsi_AllocMem(mem, sizeof(InputStream));
		t->mem = mem;
		t->privateBase = in->privateBase;
		t->ReadToRamFunc = in->ReadToRamFunc;
		t->nonRamID = in->nonRamID;
		t->pos = offset;
		t->posZero = offset;
		t->maxPos = offset + length;
		t->bitBuffer = 0;
		t->bitCount = 0;
		t->constructorType = 2;
	} else {
		t = NULL;
		tsi_EmergencyShutDown(mem);
	}
	return t;
}

InputStream *New_InputStream3(tsiMemObject *mem, unsigned char *data, unsigned long length, int *errCode)
{
	InputStream *t;

	if (errCode == NULL || (*errCode = setjmp(mem->env)) == 0) {
		t = (InputStream *)tsi_AllocMem(mem, sizeof(InputStream));
		t->mem = mem;
		t->privateBase = data;
		t->ReadToRamFunc = NULL;
		t->nonRamID = NULL;
		t->pos = 0;
		t->posZero = 0;
		t->maxPos = length;
		t->bitBuffer = 0;
		t->bitCount = 0;
		t->constructorType = 3;
	} else {
		t = NULL;
		tsi_EmergencyShutDown(mem);
	}
	return t;
}

InputStream *New_NonRamInputStream(tsiMemObject *mem, void *nonRamID, PF_READ_TO_RAM readFunc, unsigned long length, int *errCode)
{
	InputStream *t;

	if (errCode == NULL || (*errCode = setjmp(mem->env)) == 0) {
		t = (InputStream *)tsi_AllocMem(mem, sizeof(InputStream));
		t->mem = mem;
		t->privateBase = NULL;
		t->ReadToRamFunc = readFunc;
		t->nonRamID = nonRamID;
		t->pos = 0;
		t->posZero = 0;
		t->maxPos = length;
		t->bitBuffer = 0;
		t->bitCount = 0;
		t->constructorType = 4;
	} else {
		t = NULL;
		tsi_EmergencyShutDown(mem);
	}
	return t;
}

void Rewind_InputStream(InputStream *t)
{
	t->pos = t->posZero;
}

void Seek_InputStream(InputStream *t, unsigned long offset)
{
	t->pos = t->posZero + offset;
}

unsigned long Tell_InputStream(InputStream *t)
{
	return t->pos - t->posZero;
}

void Delete_InputStream(InputStream *t, int *errCode)
{
	if (t != NULL) {
		if (errCode == NULL || (*errCode = setjmp(t->mem->env)) == 0) {
			if (t->constructorType == 1)
				tsi_DeAllocMem(t->mem, t->privateBase);
			tsi_DeAllocMem(t->mem, t);
		} else {
			tsi_EmergencyShutDown(t->mem);
		}
	}
}

/* An unsigned byte, without the check of the stream's end */
#define READ_UNSIGNED_BYTE(t) ((t)->privateBase != NULL ? (t)->privateBase[(t)->pos++] : \
	((t)->ReadToRamFunc((t)->nonRamID, &(t)->tmp_ch, (t)->pos++, 1), (t)->tmp_ch))

/* A number of up to 32 bits, 7 to a byte, low bits first; each byte but
   the last has its top bit set */
unsigned long ReadUnsignedNumber(InputStream *t)
{
	unsigned long n = 0;
	int shift = 0;
	unsigned char c;

	do {
		c = READ_UNSIGNED_BYTE(t);
		n |= (unsigned long)(c & 0x7f) << shift;
		shift += 7;
	} while (c & 0x80);
	return n;
}
