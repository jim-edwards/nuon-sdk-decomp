// TM: time codes on the disc, as text, added and subtracted.

#include "dvd.h"

// hh:mm:ss:ff, with a comma before the frames at 25 frames a second.
void TM::ToString(char *str)
{
	str[0] = BitField(0, 4) + '0';
	str[1] = BitField(4, 4) + '0';
	str[2] = ':';
	str[3] = BitField(8, 4) + '0';
	str[4] = BitField(12, 4) + '0';
	str[5] = ':';
	str[6] = BitField(16, 4) + '0';
	str[7] = BitField(20, 4) + '0';
	str[8] = FrameRate() == 3 ? ':' : ',';
	str[9] = BitField(26, 2) + '0';
	str[10] = BitField(28, 4) + '0';
	str[11] = 0;
}

// The sum, carrying at the frame rate and at 60, packed back into BCD after
// the frame rate's bits.
TM &TM::operator+=(TM &rhs)
{
	int hours, minutes, seconds, frames;
	int fps = 30;
	unsigned long result;

	hours = Hours() + rhs.Hours();
	minutes = Minutes() + rhs.Minutes();
	seconds = Seconds() + rhs.Seconds();
	frames = Frames() + rhs.Frames();
	if (IsPAL())
		fps = 25;
	result = IsPAL() ? 0x40 : 0xC0;
	if (frames >= fps) {
		frames -= fps;
		seconds++;
	}
	if (seconds > 59) {
		seconds -= 60;
		minutes++;
	}
	if (minutes > 59) {
		minutes -= 60;
		hours++;
	}
	result |= (hours / 10) << 28;
	result |= (hours % 10) << 24;
	result |= (minutes / 10) << 20;
	result |= (minutes % 10) << 16;
	result |= (seconds / 10) << 12;
	result |= (seconds % 10) << 8;
	result |= (frames / 10) << 4;
	result |= frames % 10;
	Set(result);
	return *this;
}

// A negative result keeps only the frame rate's bits.
TM &TM::operator-=(TM &rhs)
{
	int hours, minutes, seconds, frames;
	int fps = 30;
	unsigned long result;

	hours = Hours() - rhs.Hours();
	minutes = Minutes() - rhs.Minutes();
	seconds = Seconds() - rhs.Seconds();
	frames = Frames() - rhs.Frames();
	if (IsPAL())
		fps = 25;
	result = IsPAL() ? 0x40 : 0xC0;
	if (frames < 0) {
		frames += fps;
		seconds--;
	}
	if (seconds < 0) {
		seconds += 60;
		minutes--;
	}
	if (minutes < 0) {
		minutes += 60;
		hours--;
	}
	if (hours >= 0) {
		result |= (hours / 10) << 28;
		result |= (hours % 10) << 24;
		result |= (minutes / 10) << 20;
		result |= (minutes % 10) << 16;
		result |= (seconds / 10) << 12;
		result |= (seconds % 10) << 8;
		result |= (frames / 10) << 4;
		result |= frames % 10;
	}
	Set(result);
	return *this;
}

// Copies the four bytes of rhs itself (its pointer) into this time code,
// as the original does.
TM &TM::operator=(TM &rhs)
{
	unsigned char *from = (unsigned char *) &rhs;
	unsigned char *to = (unsigned char *) adr_;

	*to++ = *from++;
	*to++ = *from++;
	*to++ = *from++;
	*to = *from;
	return *this;
}
