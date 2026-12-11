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
	unsigned char *start_;

	BitStream(unsigned char *data) : bitPos_(0), start_(data) {}
	void Skip(long bits) { bitPos_ += bits; }
	unsigned long PreviewBitField(unsigned long width) const;
	unsigned long GetBitField(unsigned long width);
	void PutBitField(unsigned long value, unsigned long width);
	BitStream &operator=(const BitStream &rhs);
	unsigned char *Sync();
};

class DVD_Locator {
public:
	unsigned char *adr_;

	DVD_Locator(unsigned char *p = 0) : adr_(p) {}
	void Set(unsigned char *adr) { adr_ = adr; }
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
	void print();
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
	unsigned short cn_;

	C_PBI() {}
	void SetCN(unsigned short n) { cn_ = n; }
	void Invalidate() { DVD_VOBS_Locator::Invalidate(); cn_ = 0; }
};

class C_PBIT : public DVD_VOBS_Locator {
public:
	unsigned short cells_;

	C_PBIT() {}
	unsigned short Cells() const { return cells_; }
	int Find(C_PBI &c, unsigned short cn);
};

// Data search information (a navigation pack's DSI packet) and its
// parts, each found from the one containing it.
class DSI_GI : public DVD_Locator {
public:
	DSI_GI() {}
	void Get(C_ELTM &c) const { Locate(c, 28); }
	unsigned long NV_PCK_SCR() const { return BitField(0, 32); }
	unsigned long NV_PCK_LBN() const { return BitField(32, 32); }
	unsigned long VOBU_EA() const { return BitField(64, 32); }
	unsigned long VOBU_1STREF_EA() const { return BitField(96, 32); }
	unsigned long VOBU_2NDREF_EA() const { return BitField(128, 32); }
	unsigned long VOBU_3RDREF_EA() const { return BitField(160, 32); }
	unsigned short VOBU_VOB_IDN() const { return BitField(192, 16); }
	unsigned short VOBU_C_IDN() const { return BitField(216, 8); }
	void print();
};
class VOBU_SML_CAT : public DVD_Locator {
public:
	VOBU_SML_CAT() {}
	unsigned short ILVU_Flag() const { return BitField(1, 1); }
	unsigned short PREU_Flag() const { return BitField(0, 1); }
	unsigned short Unit_Start_Flag() const { return BitField(2, 1); }
	// (The original reads ILVU_Flag's bit for this.)
	unsigned short Unit_End_Flag() const { return BitField(1, 1); }
	void print();
};
class VOB_A_STP_PTM : public DVD_Locator {
public:
	VOB_A_STP_PTM() {}
	unsigned long PTM1(int n) const { unsigned long bitOffset = n * 64; return BitField(bitOffset, 32); }
	unsigned long PTM2(int n) const { unsigned long bitOffset = n * 64 | 32; return BitField(bitOffset, 32); }
	void print();
};
class VOB_A_GAP_LEN : public DVD_Locator {
public:
	VOB_A_GAP_LEN() {}
	unsigned long Len1(int n) const { unsigned long bitOffset = n * 64; return BitField(bitOffset, 32); }
	unsigned long Len2(int n) const { unsigned long bitOffset = n * 64 | 32; return BitField(bitOffset, 32); }
	void print();
};

class SML_PBI : public DVD_Locator {
public:
	SML_PBI() {}
	void Get(VOBU_SML_CAT &v) const { Locate(v, 0); }
	void Get(VOB_A_STP_PTM &v) const { Locate(v, 20); }
	void Get(VOB_A_GAP_LEN &v) const { Locate(v, 84); }
	unsigned long ILVU_EA() const { return BitField(16, 32); }
	unsigned long NXT_ILVU_SA() const { return BitField(48, 32); }
	unsigned short NXT_ILVU_SZ() const { return BitField(80, 16); }
	unsigned long VOB_V_S_PTM() const { return BitField(96, 32); }
	unsigned long VOB_V_E_PTM() const { return BitField(128, 32); }
	void print();
};

class SML_AGLI_Cn_DSTA : public DVD_Locator {
public:
	unsigned short angle_;

	SML_AGLI_Cn_DSTA() : angle_(1) {}
	unsigned long Destination() const { return BitField(1, 31); }
	unsigned short Angle() const { return angle_; }
	int Location() const { return BitField(0, 1); }
	unsigned short ILVU_Size() const { return BitField(32, 16); }
	void print();
};

class SML_AGLI : public DVD_Locator {
public:
	SML_AGLI() {}
	void Get(SML_AGLI_Cn_DSTA &s, unsigned short n) const
		{ Locate(s, (n - 1) * 6); s.angle_ = n; }
	void print();
};

// A VOBU some way forward (n_ VOBUs), or backward, in the VOBU search
// information.
class FWDI_n : public DVD_Locator {
public:
	unsigned long n_;

	FWDI_n() {}
	unsigned long N() const { return n_; }
	void SetN(unsigned long n) { n_ = n; }
	void print();
};
class FWDI_Next : public DVD_Locator {
public:
	FWDI_Next() {}
	void print();
};
class FWDI_Video : public DVD_Locator {
public:
	FWDI_Video() {}
	void print();
};
class BWDI_n : public DVD_Locator {
public:
	unsigned long n_;

	BWDI_n() {}
	unsigned long N() const { return n_; }
	void SetN(unsigned long n) { n_ = n; }
	void print();
};
class BWDI_Prev : public DVD_Locator {
public:
	BWDI_Prev() {}
	void print();
};
class BWDI_Video : public DVD_Locator {
public:
	BWDI_Video() {}
	void print();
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
	void print();
};

class A_SYNCA : public DVD_Locator {
public:
	A_SYNCA() {}
	void print();
};
class SP_SYNCA : public DVD_Locator {
public:
	SP_SYNCA() {}
	void print();
};
class SYNCI : public DVD_Locator {
public:
	SYNCI() {}
	void print();
};

class DSI : public DVD_Locator {
public:
	DSI() {}
	void Get(DSI_GI &d) const { Locate(d, 0); }
	void Get(SML_PBI &s) const { Locate(s, 32); }
	void Get(SML_AGLI &s) const { Locate(s, 180); }
	void Get(VOBU_SRI &v) const { Locate(v, 234); }
	void Get(SYNCI &s) const { Locate(s, 402); }
	void print();
};

// Highlight information's buttons and colours (in a PCI packet).
class NAV_CMD : public DVD_Locator {
public:
	NAV_CMD() {}
	void print();
};

class BTN_POSI : public DVD_Locator {
public:
	int button_;

	BTN_POSI() : button_(0) {}
	int Button() const { return button_; }
	unsigned short BTN_COLN() const { return BitField(0, 2); }
	unsigned short StartX() const { return BitField(2, 10); }
	unsigned short EndX() const { return BitField(14, 10); }
	unsigned short AUTO_ACTION_MODE() const { return BitField(24, 2); }
	unsigned short StartY() const { return BitField(26, 10); }
	unsigned short EndY() const { return BitField(38, 10); }
	void print();
};

class AJBTN_POSI : public DVD_Locator {
public:
	int button_;

	AJBTN_POSI() : button_(0) {}
	int Button() const { return button_; }
	unsigned short UpperButton() const { return BitField(2, 6); }
	unsigned short LowerButton() const { return BitField(10, 6); }
	unsigned short LeftButton() const { return BitField(18, 6); }
	unsigned short RightButton() const { return BitField(26, 6); }
	void print();
};

// The buttons, 18 bytes each: position, adjacent buttons, command.
class BTNIT : public DVD_Locator {
public:
	BTNIT() {}
	void Get(BTN_POSI &b, unsigned short button) const
		{ Locate(b, (button - 1) * 18); b.button_ = button; }
	void Get(AJBTN_POSI &a, unsigned short button) const
		{ Locate(a, (button - 1) * 18 + 6); a.button_ = button; }
	void Get(NAV_CMD &n, unsigned short button) const
		{ Locate(n, (button - 1) * 18 + 10); }
	void print();
};

class COLI : public DVD_Locator {
public:
	COLI() {}
	unsigned short Emphasis2Color() const { return BitField(0, 4); }
	unsigned short Emphasis1Color() const { return BitField(4, 4); }
	unsigned short PatternColor() const { return BitField(8, 4); }
	unsigned short BackgroundColor() const { return BitField(12, 4); }
	unsigned short Emphasis2Contrast() const { return BitField(16, 4); }
	unsigned short Emphasis1Contrast() const { return BitField(20, 4); }
	unsigned short PatternContrast() const { return BitField(24, 4); }
	unsigned short BackgroundContrast() const { return BitField(28, 4); }
};

class SL_COLI : public COLI {
public:
	SL_COLI() {}
	void print();
};

class AC_COLI : public COLI {
public:
	AC_COLI() {}
	void print();
};

// Three button colour sets, each a selection and an action colour.
class BTN_COLIT : public DVD_Locator {
public:
	BTN_COLIT() {}
	void Get(SL_COLI &s, int n) const { Locate(s, n * 8); }
	void Get(AC_COLI &a, int n) const { Locate(a, n * 8 + 4); }
	void print();
};

class BTN_MD : public DVD_Locator {
public:
	BTN_MD() {}
	unsigned short BTNGR_Ns() const { return BitField(2, 2); }
	unsigned short BTNGR1_DSP_TY() const { return BitField(5, 3); }
	unsigned short BTNGR2_DSP_TY() const { return BitField(9, 3); }
	unsigned short BTNGR3_DSP_TY() const { return BitField(13, 3); }
	void print();
};

// The highlight status, in the highlight general information.
class HLI_SS : public DVD_Locator {
public:
	HLI_SS() {}
	unsigned short Status() const { return BitField(14, 2); }
	void print();
};

// Highlight general information (in a PCI packet).
class HL_GI : public DVD_Locator {
public:
	HL_GI() {}
	void GetHLI_SS(HLI_SS &hli_ss) const { Locate(hli_ss, 0); }
	void Get(BTN_MD &b) const { Locate(b, 14); }
	unsigned long HLI_S_PTM() const { return BitField(16, 32); }
	unsigned long HLI_E_PTM() const { return BitField(48, 32); }
	unsigned long BTN_SL_E_PTM() const { return BitField(80, 32); }
	unsigned short BTN_OFN() const { return BitField(128, 8); }
	unsigned short BTN_Ns() const { return BitField(136, 8); }
	unsigned short NSL_BTN_Ns() const { return BitField(144, 8); }
	unsigned short FOSL_BTNN() const { return BitField(160, 8); }
	unsigned short FOAC_BTNN() const { return BitField(168, 8); }
	int IsValid();
	void print();
};

// Presentation control information (a navigation pack's PCI packet) and
// its parts.
class HLI : public DVD_Locator {
public:
	HLI() {}
	void Get(HL_GI &h) const { Locate(h, 0); }
	void Get(BTN_COLIT &b) const { Locate(b, 22); }
	void Get(BTNIT &b) const { Locate(b, 46); }
	void print();
};

class VOBU_CAT : public DVD_Locator {
public:
	VOBU_CAT() {}
	unsigned short APSTB() const { return BitField(0, 2); }
	void print();
};

// International standard recording codes: for the video, the 8 audio
// streams and the subpictures.
class ISRC : public DVD_Locator {
public:
	ISRC() {}
	void print();
};

class RECI : public DVD_Locator {
public:
	RECI() {}
	void GetVideo(ISRC &i) const { Locate(i, 0); }
	void GetAudio(ISRC &i, int n) const { Locate(i, n * 10 + 10); }
	void GetSP(ISRC &i, int n) const { Locate(i, n * 10 + 90); }
	unsigned short ISRC_SP_SEL() const { return BitField(1364, 4); }
	void print();
};

class NSML_AGLI_Cn_DSTA : public DVD_Locator {
public:
	unsigned short angle_;

	NSML_AGLI_Cn_DSTA() : angle_(1) {}
	unsigned short Angle() const { return angle_; }
	unsigned long Destination() const { return BitField(1, 31); }
	int Location() const { return BitField(0, 1); }
	void print();
};

class NSML_AGLI : public DVD_Locator {
public:
	NSML_AGLI() {}
	void Get(NSML_AGLI_Cn_DSTA &a, unsigned short n) const
		{ Locate(a, (n - 1) * 4); a.angle_ = n; }
	void print();
};

class PCI_GI : public DVD_Locator {
public:
	PCI_GI() {}
	void Get(VOBU_CAT &v) const { Locate(v, 4); }
	void Get(C_ELTM &c) const { Locate(c, 24); }
	unsigned long NV_PCK_LBN() const { return BitField(0, 32); }
	// (Only the user operations the player knows.)
	unsigned long VOBU_UOP_CTL() const { return BitField(64, 32) & 0x1FDFFF8; }
	unsigned long VOBU_S_PTM() const { return BitField(96, 32); }
	unsigned long VOBU_E_PTM() const { return BitField(128, 32); }
	unsigned long VOBU_SE_E_PTM() const { return BitField(160, 32); }
	unsigned long C_ELTM_Value() const { return BitField(192, 32); }
	void print();
};

class PCI : public DVD_Locator {
public:
	PCI() {}
	void Get(PCI_GI &p) const { Locate(p, 0); }
	void Get(HLI &h) const { Locate(h, 96); }
	void Get(NSML_AGLI &n) const { Locate(n, 60); }
	void Get(RECI &r) const { Locate(r, 790); }
	void print();
};

// A navigation pack: its PCI and DSI packets.
class NV_PKT : public DVD_Locator {
public:
	NV_PKT() {}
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
