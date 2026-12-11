// ESU_NV_PCK: the navigation pack being played: its parts, located, and
// the fields and timing the player works out from them.

#include "dvd.h"

// A BCD time code (hh:mm:ss, frame rate, ff) in frames at fps frames a
// second.
static inline int Frames(unsigned long t, int fps)
{
	return ((t >> 28) * 36000 + ((t >> 24) & 15) * 3600
		+ ((t >> 20) & 15) * 600 + ((t >> 16) & 15) * 60
		+ ((t >> 12) & 15) * 10 + ((t >> 8) & 15)) * fps
		+ ((t >> 4) & 3) * 10 + (t & 15);
}

ESU_NV_PKT::ESU_NV_PKT() : ntscMode_(1), vobuStill_(0)
{
}

void ESU_NV_PKT::Locate(unsigned char *adr)
{
	NV_PKT::Set(adr);
	NV_PKT::Get(dsi_);
	NV_PKT::Get(pci_);
	dsi_.Get(dsi_gi_);
	dsi_.Get(sml_pbi_);
	dsi_.Get(sml_agli_);
	dsi_.Get(vobu_sri_);
	dsi_.Get(synci_);
	sml_pbi_.Get(vobu_sml_cat_);
	sml_pbi_.Get(vob_a_gap_len_);
	sml_pbi_.Get(vob_a_stp_ptm_);
	pci_.Get(pci_gi_);
	pci_.Get(hli_);
	pci_.Get(nsml_agli_);
	pci_gi_.Get(vobu_cat_);
	vobu_sri_.Get(fwdi_next_);
	vobu_sri_.Get(bwdi_prev_);
	vobu_sri_.Get(fwdi_video_);
	vobu_sri_.Get(bwdi_video_);
}

FWDI_n &ESU_NV_PKT::fwdi_n(int n)
{
	vobu_sri_.Find(fwdi_n_, n);
	return fwdi_n_;
}

BWDI_n &ESU_NV_PKT::bwdi_n(int n)
{
	vobu_sri_.Find(bwdi_n_, n);
	return bwdi_n_;
}

unsigned long ESU_NV_PKT::SML_AGL_C_Destination(int n)
{
	sml_agli_.Get(sml_agli_destination_, n);
	return sml_agli_destination_.Destination();
}

unsigned long ESU_NV_PKT::NSML_AGL_C_Destination(int n)
{
	nsml_agli_.Get(nsml_agli_destination_, n);
	return nsml_agli_destination_.Destination();
}

int ESU_NV_PKT::NSML_AGL_C_Location(int n)
{
	nsml_agli_.Get(nsml_agli_destination_, n);
	return nsml_agli_destination_.Location();
}

// The frame rate, and how many fields the VOBU's video lasts: in 90 kHz
// ticks, a frame is 3003 (NTSC) or 3600 (PAL).
void ESU_NV_PKT::Evaluate(int still)
{
	C_ELTM c_eltm;
	int ticks;

	vobuStill_ = still;
	progressive_ = 1;
	pulldown_ = 0;
	pci_gi_.Get(c_eltm);
	if (c_eltm.IsNTSC()) {
		TFIncrement_ = 1501;
		BFIncrement_ = 1502;
		frameTicks_ = 3003;
		ntscMode_ = 1;
	} else {
		TFIncrement_ = 1800;
		BFIncrement_ = 1800;
		frameTicks_ = 3600;
		ntscMode_ = 0;
	}
	tff_ = pci_gi_.VOBU_S_PTM() % frameTicks_ >= TFIncrement_;
	ticks = pci_gi_.VOBU_E_PTM() - pci_gi_.VOBU_S_PTM();
	vobuFields_ = ticks / frameTicks_ * 2;
	if (ticks % frameTicks_)
		vobuFields_++;
	fieldsOfVideo_ = vobuFields_;
	eltmFields_ = vobuFields_;
	if (pci_gi_.VOBU_SE_E_PTM()) {
		ticks = pci_gi_.VOBU_SE_E_PTM() - pci_gi_.VOBU_S_PTM();
		fieldsOfVideo_ = ticks / frameTicks_ * 2;
		if (ticks % frameTicks_)
			fieldsOfVideo_++;
	}
}

// The fields from this pack's cell elapsed time to eltm, when the VOBU's
// video lasts all of it.
void ESU_NV_PKT::Next(unsigned long eltm)
{
	C_ELTM c_eltm;
	int fps;
	int nxt;
	int cur;
	int delta;

	if (fieldsOfVideo_ == vobuFields_ && eltm > pci_gi_.C_ELTM_Value()) {
		pci_gi_.Get(c_eltm);
		fps = c_eltm.IsNTSC() ? 30 : 25;
		nxt = Frames(eltm, fps);
		cur = Frames(pci_gi_.C_ELTM_Value(), fps);
		delta = (nxt - cur) * 2;
		if (delta != eltmFields_)
			eltmFields_ = delta;
	}
}

void ESU_NV_PKT::VideoPTS(unsigned long pts)
{
	if (videoPTS_ == 0)
		videoPTS_ = pts;
}

void ESU_NV_PKT::AudioPTS(unsigned long pts)
{
	if (audioPTS_ == 0)
		audioPTS_ = pts;
}

void ESU_NV_PKT::SP_PTS(unsigned long pts)
{
	if (SP_PTS_ == 0)
		SP_PTS_ = pts;
}

// The presentation start time, if it's within the VOBU.
void ESU_NV_PKT::StartPTM(unsigned long ptm)
{
	if (ptm && ptm > pci_gi_.VOBU_S_PTM() && ptm < pci_gi_.VOBU_E_PTM())
		startPTM_ = ptm;
}

void ESU_NV_PKT::Reset()
{
	progressive_ = 1;
	pulldown_ = 0;
	videoPTS_ = 0;
	audioPTS_ = 0;
	SP_PTS_ = 0;
	cellStillTime_ = 0;
	lastVOBU_ = 0;
	readingDone_ = 0;
}
