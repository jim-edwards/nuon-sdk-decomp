// DSIToStream: printing a DSI packet's structures, indented by depth.

#include "dvd.h"

extern "C" int printf(const char *msg, ...);

void DSI::print()
{
	DSI_GI dsi_gi;
	SML_PBI sml_pbi;
	SML_AGLI sml_agli;
	VOBU_SRI vobu_sri;
	SYNCI synci;

	printf("%sDSI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		Get(dsi_gi);
		Get(sml_pbi);
		Get(sml_agli);
		Get(vobu_sri);
		Get(synci);
		dsi_gi.print();
		sml_pbi.print();
		sml_agli.print();
		vobu_sri.print();
		synci.print();
		IndentLess();
	}
}

void DSI_GI::print()
{
	C_ELTM c_eltm;

	printf("%sDSI_GI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		printf("%sNV_PCK_SCR     = 0x%08X\n", Indentation(), NV_PCK_SCR());
		printf("%sNV_PCK_LBN     = 0x%08X\n", Indentation(), NV_PCK_LBN());
		printf("%sVOBU_EA        = 0x%08X\n", Indentation(), VOBU_EA());
		printf("%sVOBU_1STREF_EA = 0x%08X\n", Indentation(), VOBU_1STREF_EA());
		printf("%sVOBU_2NDREF_EA = 0x%08X\n", Indentation(), VOBU_2NDREF_EA());
		printf("%sVOBU_3RDREF_EA = 0x%08X\n", Indentation(), VOBU_3RDREF_EA());
		printf("%sVOBU_VOB_IDN   = 0x%04X\n", Indentation(), VOBU_VOB_IDN());
		printf("%sVOBU_C_IDN     = 0x%04X\n", Indentation(), VOBU_C_IDN());
		Get(c_eltm);
		c_eltm.print();
		IndentLess();
	}
}

void SML_PBI::print()
{
	VOBU_SML_CAT vobu_sml_cat;
	VOB_A_STP_PTM vob_a_stp_ptm;
	VOB_A_GAP_LEN vob_a_gap_len;

	printf("%sSML_PBI -\n", Indentation());
	if (IsValid()) {
		Get(vobu_sml_cat);
		Get(vob_a_stp_ptm);
		Get(vob_a_gap_len);
		IndentMore();
		vobu_sml_cat.print();
		if (vobu_sml_cat.ILVU_Flag()) {
			printf("%sILVU_EA     = 0x%08X\n", Indentation(), ILVU_EA());
			printf("%sNXT_ILVU_SA = 0x%08X\n", Indentation(), NXT_ILVU_SA());
			printf("%sNXT_ILVU_SZ = 0x%04X\n", Indentation(), NXT_ILVU_SZ());
			printf("%sVOB_V_S_PTM = 0x%08X\n", Indentation(), VOB_V_S_PTM());
			printf("%sVOB_V_E_PTM = 0x%08X\n", Indentation(), VOB_V_E_PTM());
		}
		vob_a_stp_ptm.print();
		vob_a_gap_len.print();
		IndentLess();
	}
}

void SML_AGLI::print()
{
	SML_AGLI_Cn_DSTA sml_agli_cn_dsta;
	unsigned short n;

	printf("%sSML_AGLI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		for (n = 1; n <= 9; n++) {
			Get(sml_agli_cn_dsta, n);
			sml_agli_cn_dsta.print();
		}
		IndentLess();
	}
}

void VOBU_SRI::print()
{
	FWDI_n fwdi_n;
	FWDI_Next fwdi_next;
	FWDI_Video fwdi_video;
	BWDI_n bwdi_n;
	BWDI_Prev bwdi_prev;
	BWDI_Video bwdi_video;

	printf("%sVOBU_SRI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		Get(fwdi_video);
		fwdi_video.print();
		Find(fwdi_n, 240); fwdi_n.print();
		Find(fwdi_n, 120); fwdi_n.print();
		Find(fwdi_n, 60); fwdi_n.print();
		Find(fwdi_n, 20); fwdi_n.print();
		Find(fwdi_n, 15); fwdi_n.print();
		Find(fwdi_n, 14); fwdi_n.print();
		Find(fwdi_n, 13); fwdi_n.print();
		Find(fwdi_n, 12); fwdi_n.print();
		Find(fwdi_n, 11); fwdi_n.print();
		Find(fwdi_n, 10); fwdi_n.print();
		Find(fwdi_n, 9); fwdi_n.print();
		Find(fwdi_n, 8); fwdi_n.print();
		Find(fwdi_n, 7); fwdi_n.print();
		Find(fwdi_n, 6); fwdi_n.print();
		Find(fwdi_n, 5); fwdi_n.print();
		Find(fwdi_n, 4); fwdi_n.print();
		Find(fwdi_n, 3); fwdi_n.print();
		Find(fwdi_n, 2); fwdi_n.print();
		Find(fwdi_n, 1); fwdi_n.print();
		Get(fwdi_next);
		fwdi_next.print();
		Get(bwdi_prev);
		bwdi_prev.print();
		Find(bwdi_n, 1); bwdi_n.print();
		Find(bwdi_n, 2); bwdi_n.print();
		Find(bwdi_n, 3); bwdi_n.print();
		Find(bwdi_n, 4); bwdi_n.print();
		Find(bwdi_n, 5); bwdi_n.print();
		Find(bwdi_n, 6); bwdi_n.print();
		Find(bwdi_n, 7); bwdi_n.print();
		Find(bwdi_n, 8); bwdi_n.print();
		Find(bwdi_n, 9); bwdi_n.print();
		Find(bwdi_n, 10); bwdi_n.print();
		Find(bwdi_n, 11); bwdi_n.print();
		Find(bwdi_n, 12); bwdi_n.print();
		Find(bwdi_n, 13); bwdi_n.print();
		Find(bwdi_n, 14); bwdi_n.print();
		Find(bwdi_n, 15); bwdi_n.print();
		Find(bwdi_n, 20); bwdi_n.print();
		Find(bwdi_n, 60); bwdi_n.print();
		Find(bwdi_n, 120); bwdi_n.print();
		Find(bwdi_n, 240); bwdi_n.print();
		Get(bwdi_video);
		bwdi_video.print();
		IndentLess();
	}
}

// The audio packs' and subpicture packs' addresses relative to this one.
void SYNCI::print()
{
	BitStream theBitStream(adr_);
	A_SYNCA aA_SYNCA;
	SP_SYNCA aSP_SYNCA;
	int n;

	printf("%sSYNCI -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		for (n = 0; n < 8; n++) {
			aA_SYNCA.Set(theBitStream.Sync());
			theBitStream.Skip(16);
			aA_SYNCA.print();
		}
		for (n = 0; n < 32; n++) {
			aSP_SYNCA.Set(theBitStream.Sync());
			theBitStream.Skip(32);
			aSP_SYNCA.print();
		}
		IndentLess();
	}
}

void C_ELTM::print()
{
	if (IsValid())
		printf("%sC_ELTM         = %02d:%02d:%02d:%02d %s\n", Indentation(),
		       Hours(), Minutes(), Seconds(), Frames(), IsNTSC() ? "NTSC" : "PAL");
}

void A_SYNCA::print()
{
	if (IsValid()) {
		if ((unsigned short) BitField(0, 1))
			printf("%sA_SYNCA  - A_PCKA  = 0x%04X     Before this NV_PKT\n",
			       Indentation(), (unsigned short) BitField(1, 15));
		else
			printf("%sA_SYNCA  - A_PCKA  = 0x%04X      After this NV_PKT\n",
			       Indentation(), (unsigned short) BitField(1, 15));
	}
}

void SP_SYNCA::print()
{
	if (IsValid()) {
		if ((unsigned short) BitField(0, 1))
			printf("%sSP_SYNCA - SP_PCKA = 0x%08X Before this NV_PKT\n",
			       Indentation(), BitField(1, 31));
		else
			printf("%sSP_SYNCA - SP_PCKA = 0x%08X  After this NV_PKT\n",
			       Indentation(), BitField(1, 31));
	}
}

void FWDI_Next::print()
{
	if (IsValid())
		printf("%sFWDI_Next  - FWDAn = %08X V_FWD_Exists1 = %d\n", Indentation(),
		       BitField(2, 30), BitField(0, 1));
}

void FWDI_n::print()
{
	if (IsValid())
		printf("%sFWDI %3d   - FWDAn = %08X V_FWD_Exists1 = %d V_FWD_Exists2 = %d\n",
		       Indentation(), N(), BitField(2, 30), BitField(0, 1), BitField(1, 1));
}

void FWDI_Video::print()
{
	if (IsValid())
		printf("%sFWDI_Video - FWDAn = %08X\n", Indentation(), BitField(2, 30));
}

void BWDI_Prev::print()
{
	if (IsValid())
		printf("%sBWDI_Prev  - BWDAn = %08X V_BWD_Exists1 = %d\n", Indentation(),
		       BitField(2, 30), BitField(0, 1));
}

void BWDI_n::print()
{
	if (IsValid())
		printf("%sBWDI %3d   - BWDAn = %08X V_BWD_Exists1 = %d V_BWD_Exists2 = %d\n",
		       Indentation(), N(), BitField(2, 30), BitField(0, 1), BitField(1, 1));
}

void BWDI_Video::print()
{
	if (IsValid())
		printf("%sBWDI_Video - BWDAn = %08X\n", Indentation(), BitField(2, 30));
}

// For each of the 8 audio streams.
void VOB_A_GAP_LEN::print()
{
	int n;

	printf("%sVOB_A_GAP_LEN -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		for (n = 0; n < 8; n++) {
			printf("%sVOB_A_GAP_LEN1 = 0x%08X\n", Indentation(), Len1(n));
			printf("%sVOB_A_GAP_LEN2 = 0x%08X\n", Indentation(), Len2(n));
		}
		IndentLess();
	}
}

void VOB_A_STP_PTM::print()
{
	int n;

	printf("%sVOB_A_STP_PTM -\n", Indentation());
	if (IsValid()) {
		IndentMore();
		for (n = 0; n < 8; n++) {
			printf("%sVOB_A_STP_PTM1 = 0x%08X\n", Indentation(), PTM1(n));
			printf("%sVOB_A_STP_PTM2 = 0x%08X\n", Indentation(), PTM2(n));
		}
		IndentLess();
	}
}

void VOBU_SML_CAT::print()
{
	if (IsValid()) {
		printf("%sVOBU_SML_CAT -\n", Indentation());
		IndentMore();
		printf("%sPREU_Flag       = %d\n", Indentation(), PREU_Flag());
		printf("%sILVU_Flag       = %d\n", Indentation(), ILVU_Flag());
		printf("%sUnit_Start_Flag = %d\n", Indentation(), Unit_Start_Flag());
		printf("%sUnit_End_Flag   = %d\n", Indentation(), Unit_End_Flag());
		IndentLess();
	}
}

void SML_AGLI_Cn_DSTA::print()
{
	if (IsValid()) {
		printf("%sSML_AGLI_C%d_DSTA -\n", Indentation(), Angle());
		IndentMore();
		printf("%sAGL_C_Location    = %d\n", Indentation(), Location());
		printf("%sAGL_C_Destination = 0x%08X\n", Indentation(), Destination());
		printf("%sAGL_C_ILVU_Size   = 0x%04X\n", Indentation(), ILVU_Size());
		IndentLess();
	}
}
