// PCIToStream: printing a PCI packet's structures, indented by depth.

#include "dvd.h"

extern "C" int printf(const char *msg, ...);

void PCI::print()
{
	PCI_GI pci_gi;
	NSML_AGLI nsml_agli;
	HLI hli;
	RECI reci;

	printf("%sPCI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		Get(pci_gi);
		Get(nsml_agli);
		Get(hli);
		Get(reci);
		pci_gi.print();
		nsml_agli.print();
		hli.print();
		reci.print();
		IndentLess();
	}
}

void PCI_GI::print()
{
	VOBU_CAT vobu_cat;
	C_ELTM c_eltm;

	printf("%sPCI_GI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		printf("%sNV_PCK_LBN     = 0x%08X\n", Indentation(), NV_PCK_LBN());
		printf("%sVOBU_UOP_CTL   = 0x%08X\n", Indentation(), VOBU_UOP_CTL());
		printf("%sVOBU_S_PTM     = 0x%08X\n", Indentation(), VOBU_S_PTM());
		printf("%sVOBU_E_PTM     = 0x%08X\n", Indentation(), VOBU_E_PTM());
		printf("%sVOBU_SE_E_PTM  = 0x%08X\n", Indentation(), VOBU_SE_E_PTM());
		Get(vobu_cat);
		Get(c_eltm);
		vobu_cat.print();
		c_eltm.print();
		IndentLess();
	}
}

void HLI::print()
{
	HL_GI hl_gi;
	BTN_COLIT btn_colit;
	BTNIT btnit;

	printf("%sHLI -\n", Indentation());
	if (IsValid()) {
		Get(hl_gi);
		Get(btn_colit);
		Get(btnit);
		IndentMore();
		hl_gi.print();
		if (hl_gi.IsValid()) {
			btn_colit.print();
			btnit.print();
		}
		IndentLess();
	}
}

void HL_GI::print()
{
	HLI_SS hli_ss;
	BTN_MD btn_md;

	printf("%sHL_GI -\n", Indentation());
	if (DVD_Locator::IsValid()) {
		GetHLI_SS(hli_ss);
		Get(btn_md);
		IndentMore();
		hli_ss.print();
		if (IsValid()) {
			printf("%sHLI_S_PTM      = 0x%08X\n", Indentation(), HLI_S_PTM());
			printf("%sHLI_E_PTM      = 0x%08X\n", Indentation(), HLI_E_PTM());
			printf("%sBTN_SL_E_PTM   = 0x%08X\n", Indentation(), BTN_SL_E_PTM());
			btn_md.print();
			printf("%sBTN_OFN        = %2d\n", Indentation(), BTN_OFN());
			printf("%sBTN_Ns         = %2d\n", Indentation(), BTN_Ns());
			printf("%sNSL_BTN_Ns     = %2d\n", Indentation(), NSL_BTN_Ns());
			printf("%sFOSL_BTNN      = %2d\n", Indentation(), FOSL_BTNN());
			printf("%sFOAC_BTNN      = %2d\n", Indentation(), FOAC_BTNN());
		}
		IndentLess();
	}
}

void HLI_SS::print()
{
	char *msg;

	if (IsValid()) {
		switch (Status()) {
		case 0:
			msg = "valid HLI non-existent";
			break;
		case 1:
			msg = "HLI exists - different from previous VOBU";
			break;
		case 2:
			msg = "HLI exists - same as previous VOBU";
			break;
		case 3:
			msg = "HLI exists - same as previous VOBU except for BTN_CMND";
			break;
		default:
			msg = "?";
			break;
		}
		printf("%sHLI_SS - %s\n", Indentation(), msg);
	}
}

void VOBU_CAT::print()
{
	if (IsValid()) {
		switch (APSTB()) {
		case 0:
			printf("%sVOBU_CAT - APS is Off\n", Indentation());
			break;
		case 1:
			printf("%sVOBU_CAT - Type 1 APS is On\n", Indentation());
			break;
		case 2:
			printf("%sVOBU_CAT - Type 2 APS is On\n", Indentation());
			break;
		case 3:
			printf("%sVOBU_CAT - Type 3 APS is On\n", Indentation());
			break;
		}
	}
}

void BTN_COLIT::print()
{
	SL_COLI sl_coli;
	AC_COLI ac_coli;

	printf("%sBTN_COLIT -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		Get(sl_coli, 0);
		Get(ac_coli, 0);
		sl_coli.print();
		ac_coli.print();
		Get(sl_coli, 1);
		Get(ac_coli, 1);
		sl_coli.print();
		ac_coli.print();
		Get(sl_coli, 2);
		Get(ac_coli, 2);
		sl_coli.print();
		ac_coli.print();
		IndentLess();
	}
}

void SL_COLI::print()
{
	printf("%sSL_COLI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		printf("%sEmphasis2Color     = %2d Emphasis1Color     = %2d\n", Indentation(),
		       Emphasis2Color(), Emphasis1Color());
		printf("%sPatternColor       = %2d BackgroundColor    = %2d\n", Indentation(),
		       PatternColor(), BackgroundColor());
		printf("%sEmphasis2Contrast  = %2d Emphasis1Contrast  = %2d\n", Indentation(),
		       Emphasis2Contrast(), Emphasis1Contrast());
		printf("%sPatternContrast    = %2d BackgroundContrast = %2d\n", Indentation(),
		       PatternContrast(), BackgroundContrast());
		IndentLess();
	}
}

void AC_COLI::print()
{
	printf("%sAC_COLI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		printf("%sEmphasis2Color     = %2d Emphasis1Color     = %2d\n", Indentation(),
		       Emphasis2Color(), Emphasis1Color());
		printf("%sPatternColor       = %2d BackgroundColor    = %2d\n", Indentation(),
		       PatternColor(), BackgroundColor());
		printf("%sEmphasis2Contrast  = %2d Emphasis1Contrast  = %2d\n", Indentation(),
		       Emphasis2Contrast(), Emphasis1Contrast());
		printf("%sPatternContrast    = %2d BackgroundContrast = %2d\n", Indentation(),
		       PatternContrast(), BackgroundContrast());
		IndentLess();
	}
}

// The 36 buttons: those with a position.
void BTNIT::print()
{
	BTN_POSI btn_posi;
	AJBTN_POSI ajbtn_posi;
	NAV_CMD nav_cmd;
	unsigned short n;

	printf("%sBTNIT -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		for (n = 1; n <= 36; n++) {
			Get(btn_posi, n);
			Get(ajbtn_posi, n);
			Get(nav_cmd, n);
			if (btn_posi.StartX() || btn_posi.EndX() || btn_posi.StartY() || btn_posi.EndY()) {
				btn_posi.print();
				ajbtn_posi.print();
				nav_cmd.print();
			}
		}
		IndentLess();
	}
}

void BTN_MD::print()
{
	char *msg;

	printf("%sBTN_MD -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		switch (BTNGR_Ns()) {
		case 0: msg = "reserved"; break;
		case 1: msg = "1 Button Group"; break;
		case 2: msg = "2 Button Groups"; break;
		case 3: msg = "3 Button Groups"; break;
		default: msg = "?"; break;
		}
		printf("%sBTNGR_Ns - %s\n", Indentation(), msg);
		switch (BTNGR1_DSP_TY()) {
		case 0: msg = "Only 4:3"; break;
		case 1: msg = "Only 16:9"; break;
		case 2: msg = "Only Letterbox"; break;
		case 3: msg = "Both Letterbox and Wide"; break;
		case 4: msg = "Only Pan-scan"; break;
		case 5: msg = "Both Pan-scan and Wide"; break;
		case 6: msg = "Both Pan-scan and Letterbox"; break;
		case 7: msg = "All - Pan-scan, Letterbox and Wide"; break;
		default: msg = "?"; break;
		}
		printf("%sBTNGR1_DSP_TY - %s\n", Indentation(), msg);
		switch (BTNGR2_DSP_TY()) {
		case 0: msg = "Only 4:3"; break;
		case 1: msg = "Only 16:9"; break;
		case 2: msg = "Only Letterbox"; break;
		case 3: msg = "Both Letterbox and Wide"; break;
		case 4: msg = "Only Pan-scan"; break;
		case 5: msg = "Both Pan-scan and Wide"; break;
		case 6: msg = "Both Pan-scan and Letterbox"; break;
		case 7: msg = "All - Pan-scan, Letterbox and Wide"; break;
		default: msg = "?"; break;
		}
		printf("%sBTNGR2_DSP_TY - %s\n", Indentation(), msg);
		switch (BTNGR3_DSP_TY()) {
		case 0: msg = "Only 4:3"; break;
		case 1: msg = "Only 16:9"; break;
		case 2: msg = "Only Letterbox"; break;
		case 3: msg = "Both Letterbox and Wide"; break;
		case 4: msg = "Only Pan-scan"; break;
		case 5: msg = "Both Pan-scan and Wide"; break;
		case 6: msg = "Both Pan-scan and Letterbox"; break;
		case 7: msg = "All - Pan-scan, Letterbox and Wide"; break;
		default: msg = "?"; break;
		}
		printf("%sBTNGR3_DSP_TY - %s\n", Indentation(), msg);
		IndentLess();
	}
}

// An ISRC character's 6-bit code as ASCII.
enum {
	kISRC_Char0 = 0, kISRC_Char1, kISRC_Char2, kISRC_Char3, kISRC_Char4,
	kISRC_Char5, kISRC_Char6, kISRC_Char7, kISRC_Char8, kISRC_Char9,
	kISRC_CharA = 17, kISRC_CharB, kISRC_CharC, kISRC_CharD, kISRC_CharE,
	kISRC_CharF, kISRC_CharG, kISRC_CharH, kISRC_CharI, kISRC_CharJ,
	kISRC_CharK, kISRC_CharL, kISRC_CharM, kISRC_CharN, kISRC_CharO,
	kISRC_CharP, kISRC_CharQ, kISRC_CharR, kISRC_CharS, kISRC_CharT,
	kISRC_CharU, kISRC_CharV, kISRC_CharW, kISRC_CharX, kISRC_CharY,
	kISRC_CharZ
};

static char ccISRC_ToAscii(unsigned long value)
{
	return value > kISRC_CharZ ? '?' : "0123456789???????ABCDEFGHIJKLMNOPQRSTUVWXYZ"[value];
}

// The code's ten bytes, read as words: a valid bit, then five characters
// in the low six bits of a byte each, then BCD digits. The original
// passes the digits through ccISRC_ToAscii as ASCII ('0' | digit), which
// makes each of them '?'; so does this.
#define W(i)	(((unsigned long *) isrc)[i])

void ISRC::print()
{
	BitStream theBitStream(adr_);
	unsigned char isrc[10];
	char buffer[32];
	unsigned long n;

	printf("%sISRC -\n", Indentation());
	if (IsValid()) {
		for (n = 0; n < 10; n++)
			isrc[n] = theBitStream.GetBitField(8);
		IndentMore();
		if (isrc[0] & 0x80) {
			buffer[0] = ccISRC_ToAscii(W(0) >> 16 & 0x3F);
			buffer[1] = ccISRC_ToAscii(W(0) >> 8 & 0x3F);
			buffer[2] = 0;
			printf("%sCountry Code          = %s\n", Indentation(), buffer);
			buffer[0] = ccISRC_ToAscii(W(0) & 0x3F);
			buffer[1] = ccISRC_ToAscii(W(1) >> 24 & 0x3F);
			buffer[2] = ccISRC_ToAscii(W(1) >> 16 & 0x3F);
			buffer[3] = 0;
			printf("%sCopyright Holder Code = %s\n", Indentation(), buffer);
			buffer[0] = ccISRC_ToAscii('0' | (W(1) >> 12 & 0xF));
			buffer[1] = ccISRC_ToAscii('0' | (W(1) >> 8 & 0xF));
			buffer[2] = 0;
			printf("%sRecording Year        = %s\n", Indentation(), buffer);
			buffer[0] = ccISRC_ToAscii('0' | (W(1) >> 4 & 0xF));
			buffer[1] = ccISRC_ToAscii('0' | (W(1) & 0xF));
			buffer[2] = ccISRC_ToAscii('0' | W(2) >> 28);
			buffer[3] = ccISRC_ToAscii('0' | (W(2) >> 24 & 0xF));
			buffer[4] = ccISRC_ToAscii('0' | (W(2) >> 20 & 0xF));
			buffer[5] = 0;
			printf("%sRecording Number      = %s\n", Indentation(), buffer);
		} else
			printf("%sNot Valid\n", Indentation());
		IndentLess();
	}
}

void RECI::print()
{
	ISRC isrc;
	int n;

	printf("%sRECI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		GetVideo(isrc);
		isrc.print();
		for (n = 0; n < 8; n++) {
			GetAudio(isrc, n);
			isrc.print();
		}
		for (n = 0; n < 8; n++) {
			GetSP(isrc, n);
			isrc.print();
		}
		printf("%sISRC_SP_SEL = %d\n", Indentation(), ISRC_SP_SEL());
		IndentLess();
	}
}

void NSML_AGLI_Cn_DSTA::print()
{
	printf("%sNSML_AGLI_C%d_DSTA -\n", Indentation(), Angle());
	if (IsValid()) {
		IndentMore();
		printf("%sAGL_C_Location    = %d\n", Indentation(), Location());
		printf("%sAGL_C_Destination = 0x%08X\n", Indentation(), Destination());
		IndentLess();
	}
}

void NSML_AGLI::print()
{
	NSML_AGLI_Cn_DSTA nsml_agli_cn_dsta;
	unsigned short n;

	printf("%sNSML_AGLI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		for (n = 1; n <= 9; n++) {
			Get(nsml_agli_cn_dsta, n);
			nsml_agli_cn_dsta.print();
		}
		IndentLess();
	}
}

void AJBTN_POSI::print()
{
	if (IsValid()) {
		printf("%s %d AJBTN_POSI -\n", Indentation(), Button());
		IndentMore();
		printf("%sUpperButton = %2d LowerButton = %2d\n", Indentation(),
		       UpperButton(), LowerButton());
		printf("%sLeftButton  = %2d RightButton = %2d\n", Indentation(),
		       LeftButton(), RightButton());
		IndentLess();
	}
}

void BTN_POSI::print()
{
	char *msg;

	if (IsValid()) {
		switch (AUTO_ACTION_MODE()) {
		case 0:
			msg = "This button may have Selection/Action state";
			break;
		case 1:
			msg = "This button may not have the Selection state";
			break;
		default:
			msg = "reserved";
			break;
		}
		printf("%s %2d BTN_POSI -\n", Indentation(), Button());
		IndentMore();
		printf("%sBTN_COLN    = %d\n", Indentation(), BTN_COLN());
		printf("%s %s\n", Indentation(), msg);
		printf("%sStartX      = %2d EndX        = %3d\n", Indentation(), StartX(), EndX());
		printf("%sStartY      = %2d EndY        = %3d\n", Indentation(), StartY(), EndY());
		IndentLess();
	}
}
