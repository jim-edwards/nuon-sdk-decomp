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

// A time code on the disc: BCD hours, minutes and seconds, then the frame
// rate (1: 25 frames a second, 3: 30) and BCD frames.
class TM : public DVD_Locator {
public:
	int Hours() const { return BitField(0, 4) * 10 + BitField(4, 4); }
	int Minutes() const { return BitField(8, 4) * 10 + BitField(12, 4); }
	int Seconds() const { return BitField(16, 4) * 10 + BitField(20, 4); }
	int FrameRate() const { return BitField(24, 2); }
	int IsPAL() const { return FrameRate() == 1; }
	int Frames() const { return BitField(26, 2) * 10 + BitField(28, 4); }
	void Set(unsigned long t) { *(unsigned long *) adr_ = t; }
	void ToString(char *str);
	TM &operator+=(TM &rhs);
	TM &operator-=(TM &rhs);
	TM &operator=(TM &rhs);
};

class C_ELTM : public TM {};

// A time in frames, with the frame rate in its top bit (set: 30 frames a
// second, clear: 25).
enum {
	TC_SHIFT = 31,
	TC_MASK = 1UL << TC_SHIFT,
	TC_HIDE = ~TC_MASK
};

class TmVar {
public:
	int val_;

	void print();
	unsigned long SecsInFixedPoint();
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

// Data search information (a navigation pack's DSI packet) and its
// parts.
class DSI_GI : public DVD_Locator {};
class VOBU_SML_CAT : public DVD_Locator {};
class VOB_A_STP_PTM : public DVD_Locator {};
class VOB_A_GAP_LEN : public DVD_Locator {};
class SML_PBI : public DVD_Locator {};
class SML_AGLI_Cn_DSTA : public DVD_Locator {
public:
	unsigned short angle_;
};
class SML_AGLI : public DVD_Locator {};

// A VOBU some way forward (n_ VOBUs), or backward, in the VOBU search
// information.
class FWDI_n : public DVD_Locator {
public:
	unsigned long n_;

	void SetN(unsigned long n) { n_ = n; }
};
class FWDI_Next : public DVD_Locator {};
class FWDI_Video : public DVD_Locator {};
class BWDI_n : public DVD_Locator {
public:
	unsigned long n_;

	void SetN(unsigned long n) { n_ = n; }
};
class BWDI_Prev : public DVD_Locator {};
class BWDI_Video : public DVD_Locator {};

class VOBU_SRI : public DVD_Locator {
public:
	int Find(FWDI_n &f, int n);
	int Find(BWDI_n &b, int n);
};

class A_SYNCA : public DVD_Locator {};
class SP_SYNCA : public DVD_Locator {};
class SYNCI : public DVD_Locator {};
class DSI : public DVD_Locator {};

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

// The disc: reads through the presentation engine's API (dvdJumpTable.s),
// and a cache of directory sectors.
enum {
	kDVDSectorSize = 2048
};

struct CacheEntry {
	unsigned char data[kDVDSectorSize];
	int validP;
	int lsn;
	int lru;
};

class DirectoryCache {
public:
	CacheEntry cacheEntries_[4];

	DirectoryCache();
};

class DVDDevice {
public:
	DVDDevice();
	static unsigned char *IFO_Read(int vtsn, int rlbn);
	static unsigned char *TempRead(int rlbn);
	static int ReadBlock(unsigned char *buffer, int rlbn);
	static int IFO_ReadBlocks(int vtsn, unsigned char *buffer, int rlbn, int blks);
	static int ReadBlocks(unsigned char *buffer, int rlbn, int blks);
	static void VTSN(int n);
};

extern DVDDevice gDVDDevice;

char *Indentation();
void IndentReset();
void IndentMore();
void IndentLess();

#endif
