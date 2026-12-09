// ozBitStream: reading and writing bit fields at a bit offset in a buffer
// (GetBitField, the reading itself, is in BitStreamBgnd.s).

#include "dvd.h"

extern "C" unsigned long GetBitField(unsigned long bits,
				     const unsigned char *data,
				     unsigned long pos);

unsigned long BitStream::PreviewBitField(unsigned long bits) const
{
	if (fData == 0)
		return 0;
	return ::GetBitField(bits, fData, fPos);
}

unsigned long BitStream::GetBitField(unsigned long bits)
{
	if (fData == 0)
		return 0;
	fPos += bits;
	return ::GetBitField(bits, fData, fPos - bits);
}

// Writes the low bits bits of value, a byte at a time.
void BitStream::PutBitField(unsigned long value, unsigned long bits)
{
	unsigned long mask = 0xffffffff << (32 - bits);

	value <<= 32 - bits;
	while (bits) {
		unsigned char *p = (unsigned char *) fData + (fPos >> 3);
		unsigned long n = 8 - (fPos & 7);

		if (n < bits) {
			*p &= ~(mask >> (32 - n));
			*p |= value >> (32 - n);
			mask <<= n;
			bits -= n;
			fPos += n;
			value <<= n;
		} else {
			mask >>= 32 - bits;
			mask <<= n - bits;
			*p &= ~mask;
			value >>= 32 - bits;
			value <<= n - bits;
			*p |= value;
			fPos += bits;
			break;
		}
	}
}

BitStream &BitStream::operator=(const BitStream &o)
{
	fData = o.fData;
	fPos = o.fPos;
	return *this;
}

// Moves the buffer to the byte the position is in.
const unsigned char *BitStream::Sync()
{
	fData += fPos >> 3;
	fPos &= 7;
	return fData;
}
