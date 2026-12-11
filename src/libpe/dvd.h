// The presentation engine's DVD classes, as its objects use them (there
// is no header for them in the SDK): a bit stream over a buffer, and
// locators for the structures on the disc (a pointer to their bytes), with
// the names their debugging information gives.

#ifndef DVD_H
#define DVD_H

typedef int boolean;
typedef unsigned char uchar;
typedef unsigned short ushort;
typedef unsigned int uint;
typedef unsigned long ulong;

class BitStream {
public:
	unsigned long bitPos_;		// bit offset
	const unsigned char *start_;

	BitStream(const unsigned char *data) : bitPos_(0), start_(data) {}
	void Skip(long bits) { bitPos_ += bits; }
	unsigned long PreviewBitField(unsigned long width) const;
	unsigned long GetBitField(unsigned long width);
	void PutBitField(unsigned long value, unsigned long width);
	BitStream &operator=(const BitStream &rhs);
	const unsigned char *Sync();
};

class DVD_Locator {
public:
	const unsigned char *adr_;

	DVD_Locator(const unsigned char *p = 0) : adr_(p) {}
	int IsValid() const { return adr_ != 0; }
	void Invalidate() { adr_ = 0; }
	// Point d at the structure byteOffset bytes into this one.
	void Locate(DVD_Locator &d, unsigned long byteOffset) const
		{ d.adr_ = IsValid() ? adr_ + byteOffset : 0; }
	unsigned long BitField(unsigned long bitOffset, unsigned long fieldWidth) const;
};

// A structure in a VOB set: also the set's start sector.
class DVD_VOBS_Locator : public DVD_Locator {
public:
	int VOBS_SA_;

	DVD_VOBS_Locator() : VOBS_SA_(0) {}
	int VOBS_SA() const { return VOBS_SA_; }
	void SetVOBS_SA(int sa) { VOBS_SA_ = sa; }
	void Invalidate() { VOBS_SA_ = 0; DVD_Locator::Invalidate(); }
};

// Cell playback information, and its table (in a PGC).
class C_PBI : public DVD_VOBS_Locator {
public:
	unsigned short cn_;

	void SetCN(unsigned short n) { cn_ = n; }
	void Invalidate() { DVD_VOBS_Locator::Invalidate(); cn_ = 0; }
};

class C_PBIT : public DVD_VOBS_Locator {
public:
	unsigned short cells_;

	unsigned short Cells() const { return cells_; }
	int Find(C_PBI &c, unsigned short cn);
};

// The highlight status, in the highlight general information.
class HLI_SS : public DVD_Locator {
public:
	HLI_SS() {}
	unsigned short Status() const { return BitField(14, 2); }
};

// Highlight general information (in a PCI packet).
class HL_GI : public DVD_Locator {
public:
	void GetHLI_SS(HLI_SS &hli_ss) const { Locate(hli_ss, 0); }
	int IsValid();
};

char *Indentation();
void IndentReset();
void IndentMore();
void IndentLess();

#endif
