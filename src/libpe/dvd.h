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
	TM() {}
	int Hours() const { return BitField(0, 4) * 10 + BitField(4, 4); }
	int Minutes() const { return BitField(8, 4) * 10 + BitField(12, 4); }
	int Seconds() const { return BitField(16, 4) * 10 + BitField(20, 4); }
	int FrameRate() const { return BitField(24, 2); }
	int IsPAL() const { return FrameRate() == 1; }
	int IsNTSC() const { return FrameRate() == 3; }
	int Frames() const { return BitField(26, 2) * 10 + BitField(28, 4); }
	void Set(unsigned long t) { *(unsigned long *) adr_ = t; }
	void ToString(char *str);
	TM &operator+=(TM &rhs);
	TM &operator-=(TM &rhs);
	TM &operator=(TM &rhs);
};

class C_ELTM : public TM {
public:
	C_ELTM() {}
};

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
	C_PBI() {}
	unsigned short cn_;

	void SetCN(unsigned short n) { cn_ = n; }
	void Invalidate() { DVD_VOBS_Locator::Invalidate(); cn_ = 0; }
};

class C_PBIT : public DVD_VOBS_Locator {
public:
	C_PBIT() {}
	unsigned short cells_;

	unsigned short Cells() const { return cells_; }
	int Find(C_PBI &c, unsigned short cn);
};

// Data search information (a navigation pack's DSI packet) and its
// parts, each found from the one containing it.
class DSI_GI : public DVD_Locator {
public:
	DSI_GI() {}
};
class VOBU_SML_CAT : public DVD_Locator {
public:
	VOBU_SML_CAT() {}
};
class VOB_A_STP_PTM : public DVD_Locator {
public:
	VOB_A_STP_PTM() {}
};
class VOB_A_GAP_LEN : public DVD_Locator {
public:
	VOB_A_GAP_LEN() {}
};

class SML_PBI : public DVD_Locator {
public:
	SML_PBI() {}
	void Get(VOBU_SML_CAT &v) const { Locate(v, 0); }
	void Get(VOB_A_STP_PTM &v) const { Locate(v, 20); }
	void Get(VOB_A_GAP_LEN &v) const { Locate(v, 84); }
};

class SML_AGLI_Cn_DSTA : public DVD_Locator {
public:
	unsigned short angle_;

	SML_AGLI_Cn_DSTA() : angle_(1) {}
	unsigned long Destination() const { return BitField(1, 31); }
};

class SML_AGLI : public DVD_Locator {
public:
	SML_AGLI() {}
	void Get(SML_AGLI_Cn_DSTA &s, unsigned short n) const
		{ Locate(s, (n - 1) * 6); s.angle_ = n; }
};

// A VOBU some way forward (n_ VOBUs), or backward, in the VOBU search
// information.
class FWDI_n : public DVD_Locator {
public:
	FWDI_n() {}
	unsigned long n_;

	void SetN(unsigned long n) { n_ = n; }
};
class FWDI_Next : public DVD_Locator {
public:
	FWDI_Next() {}
};
class FWDI_Video : public DVD_Locator {
public:
	FWDI_Video() {}
};
class BWDI_n : public DVD_Locator {
public:
	BWDI_n() {}
	unsigned long n_;

	void SetN(unsigned long n) { n_ = n; }
};
class BWDI_Prev : public DVD_Locator {
public:
	BWDI_Prev() {}
};
class BWDI_Video : public DVD_Locator {
public:
	BWDI_Video() {}
};

class VOBU_SRI : public DVD_Locator {
public:
	VOBU_SRI() {}
	void Get(FWDI_Next &f) const { Locate(f, 80); }
	void Get(BWDI_Prev &b) const { Locate(b, 84); }
	void Get(FWDI_Video &f) const { Locate(f, 0); }
	void Get(BWDI_Video &b) const { Locate(b, 164); }
	int Find(FWDI_n &f, int n);
	int Find(BWDI_n &b, int n);
};

class A_SYNCA : public DVD_Locator {
public:
	A_SYNCA() {}
};
class SP_SYNCA : public DVD_Locator {
public:
	SP_SYNCA() {}
};
class SYNCI : public DVD_Locator {
public:
	SYNCI() {}
};

class DSI : public DVD_Locator {
public:
	DSI() {}
	void Get(DSI_GI &d) const { Locate(d, 0); }
	void Get(SML_PBI &s) const { Locate(s, 32); }
	void Get(SML_AGLI &s) const { Locate(s, 180); }
	void Get(VOBU_SRI &v) const { Locate(v, 234); }
	void Get(SYNCI &s) const { Locate(s, 402); }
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
	HL_GI() {}
	void GetHLI_SS(HLI_SS &hli_ss) const { Locate(hli_ss, 0); }
	int IsValid();
};

// Presentation control information (a navigation pack's PCI packet) and
// its parts.
class HLI : public DVD_Locator {
public:
	HLI() {}
};
class VOBU_CAT : public DVD_Locator {
public:
	VOBU_CAT() {}
};

class NSML_AGLI_Cn_DSTA : public DVD_Locator {
public:
	unsigned short angle_;

	NSML_AGLI_Cn_DSTA() : angle_(1) {}
	unsigned long Destination() const { return BitField(1, 31); }
	int Location() const { return BitField(0, 1); }
};

class NSML_AGLI : public DVD_Locator {
public:
	NSML_AGLI() {}
	void Get(NSML_AGLI_Cn_DSTA &a, unsigned short n) const
		{ Locate(a, (n - 1) * 4); a.angle_ = n; }
};

class PCI_GI : public DVD_Locator {
public:
	PCI_GI() {}
	void Get(VOBU_CAT &v) const { Locate(v, 4); }
	void Get(C_ELTM &c) const { Locate(c, 24); }
	unsigned long VOBU_S_PTM() const { return BitField(96, 32); }
	unsigned long VOBU_E_PTM() const { return BitField(128, 32); }
	unsigned long VOBU_SE_E_PTM() const { return BitField(160, 32); }
	unsigned long C_ELTM_Value() const { return BitField(192, 32); }
};

class PCI : public DVD_Locator {
public:
	PCI() {}
	void Get(PCI_GI &p) const { Locate(p, 0); }
	void Get(HLI &h) const { Locate(h, 96); }
	void Get(NSML_AGLI &n) const { Locate(n, 60); }
};

// A navigation pack: its PCI and DSI packets.
class NV_PKT : public DVD_Locator {
public:
	NV_PKT() {}
	void Set(unsigned char *adr) { adr_ = adr; }
	void Get(PCI &p) const { Locate(p, 7); }
	void Get(DSI &d) const { Locate(d, 993); }
};

class ScanSpeed {
public:
	int speed_;

	ScanSpeed() : speed_(3) {}
};

// The navigation pack being played (the elementary stream unit's), with
// its parts located and what the player works out from them.
class ESU_NV_PKT : public ScanSpeed, public NV_PKT {
public:
	PCI pci_;
	PCI_GI pci_gi_;
	HLI hli_;
	DSI dsi_;
	DSI_GI dsi_gi_;
	SML_PBI sml_pbi_;
	VOBU_CAT vobu_cat_;
	VOBU_SML_CAT vobu_sml_cat_;
	VOB_A_GAP_LEN vob_a_gap_len_;
	VOB_A_STP_PTM vob_a_stp_ptm_;
	SML_AGLI sml_agli_;
	NSML_AGLI nsml_agli_;
	VOBU_SRI vobu_sri_;
	SYNCI synci_;
	FWDI_Next fwdi_next_;
	FWDI_n fwdi_n_;
	FWDI_Video fwdi_video_;
	SML_AGLI_Cn_DSTA sml_agli_destination_;
	NSML_AGLI_Cn_DSTA nsml_agli_destination_;
	BWDI_Prev bwdi_prev_;
	BWDI_n bwdi_n_;
	BWDI_Video bwdi_video_;
	int ntscMode_;
	int vobuStill_;
	int tff_;
	int eltmFields_;
	int vobuFields_;
	int fieldsOfVideo_;
	int TFIncrement_;
	int BFIncrement_;
	int frameTicks_;
	int trickType_;
	unsigned long startPTM_;
	unsigned long v_atr_;
	int cellStillTime_;
	unsigned char SP_Palette_[64];
	int vobuType_;
	int vobs_sa_;
	int lastVOBU_;
	int angle_;
	int audioStreamID_;
	int spStreamID_;
	unsigned long videoPTS_;
	unsigned long audioPTS_;
	unsigned long SP_PTS_;
	int readingDone_;
	int progressive_;
	int pulldown_;
	int CGMS_;

	ESU_NV_PKT();
	void Locate(unsigned char *adr);
	FWDI_n &fwdi_n(int n);
	BWDI_n &bwdi_n(int n);
	unsigned long SML_AGL_C_Destination(int n);
	unsigned long NSML_AGL_C_Destination(int n);
	int NSML_AGL_C_Location(int n);
	void Evaluate(int still);
	void Next(unsigned long eltm);
	void VideoPTS(unsigned long pts);
	void AudioPTS(unsigned long pts);
	void SP_PTS(unsigned long pts);
	void StartPTM(unsigned long ptm);
	void Reset();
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
