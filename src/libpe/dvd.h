// The presentation engine's DVD classes, as its objects use them (there
// is no header for them in the SDK): a bit stream over a buffer, and a
// locator for a structure on the disc (a pointer to its bytes).

#ifndef DVD_H
#define DVD_H

class BitStream {
public:
	unsigned long fPos;		// bit offset
	const unsigned char *fData;

	BitStream(const unsigned char *data) : fPos(0), fData(data) {}
	void Skip(unsigned long bits) { fPos += bits; }
	unsigned long PreviewBitField(unsigned long bits) const;
	unsigned long GetBitField(unsigned long bits);
	void PutBitField(unsigned long value, unsigned long bits);
	BitStream &operator=(const BitStream &);
	const unsigned char *Sync();
};

class DVD_Locator {
public:
	const unsigned char *fPtr;

	DVD_Locator(const unsigned char *p = 0) : fPtr(p) {}
	int IsValid() const { return fPtr != 0; }
	unsigned long BitField(unsigned long offset, unsigned long bits) const;
};

// Highlight general information (in a PCI packet).
class HL_GI : public DVD_Locator {
public:
	int IsValid();
};

char *Indentation();
void IndentReset();
void IndentMore();
void IndentLess();

#endif
