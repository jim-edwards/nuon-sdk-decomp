// ozBitStream: reading and writing bit fields at a bit offset in a buffer
// (GetBitField, the reading itself, is in BitStreamBgnd.s).

#include "dvd.h"

extern "C" unsigned long GetBitField(unsigned long bits,
				     const unsigned char *data,
				     unsigned long pos);

unsigned long BitStream::PreviewBitField(unsigned long width) const
{
	if (start_ == 0)
		return 0;
	return ::GetBitField(width, start_, bitPos_);
}

unsigned long BitStream::GetBitField(unsigned long width)
{
	if (start_ == 0)
		return 0;
	bitPos_ += width;
	return ::GetBitField(width, start_, bitPos_ - width);
}

// Writes the low width bits of value, a byte at a time.
void BitStream::PutBitField(unsigned long value, unsigned long width)
{
	unsigned long mask = 0xffffffff << (32 - width);

	value <<= 32 - width;
	while (width) {
		unsigned char *p = (unsigned char *) start_ + (bitPos_ >> 3);
		unsigned long avail = 8 - (bitPos_ & 7);

		if (avail < width) {
			*p &= ~(mask >> (32 - avail));
			*p |= value >> (32 - avail);
			width -= avail;
			bitPos_ += avail;
			value <<= avail;
			mask <<= avail;
		} else {
			mask >>= 32 - width;
			mask <<= avail - width;
			*p &= ~mask;
			value >>= 32 - width;
			value <<= avail - width;
			*p |= value;
			bitPos_ += width;
			break;
		}
	}
}

BitStream &BitStream::operator=(const BitStream &rhs)
{
	start_ = rhs.start_;
	bitPos_ = rhs.bitPos_;
	return *this;
}

// Moves the buffer to the byte the position is in.
const unsigned char *BitStream::Sync()
{
	start_ += bitPos_ >> 3;
	bitPos_ &= 7;
	return start_;
}
