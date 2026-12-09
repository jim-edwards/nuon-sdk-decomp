/* audioapi1: starting and stopping the synthesiser. AUDIOInitX loads the
   synth onto an MPE with its buffers (taking what the caller doesn't give
   it), waits for it to say it's up, and points the audio DMA at its output;
   AUDIOExit undoes that. The streaming audio calls are stubs here. */

#include <stdlib.h>
#include <string.h>
#include <nuon/bios.h>
#include <nuon/mutil.h>
#include <nuon/synth.h>

/* The date VM Labs' build put in with __DATE__. */
const char libsynth_version[] =
	"libsynth version 1.43 Copyright (c)1998-2001 VM Labs, Inc. Build: Dec 10 2001";

#define WAVETABLE_SELF	6	/* the wavetable's word that points at itself */
#define SDRAM_SIZE	0x2000
#define SYSRAM_SIZE	0x37000
#define BIOS_INFO	((volatile long *) 0x20500ff0)

extern long GMIDIWaveTable[];
extern volatile long sdummy;
extern long synthc_start[], synthc_size[], synthd_start[], synthd_size[];
extern long audiompe;
extern void AUDIOCommRecvISR(void);
extern void PCMInit(void);

static int audioInitialized = 0;
static void *oldVector;
static int freeMPE, freeSDRAM, freeSYSRAM;
static AUDIO_RESOURCES ares;

long
AUDIOInit(void)
{
	return AUDIOInitX(0);
}

long
AUDIOInitX(AUDIO_RESOURCES *res)
{
	long *wavetable;
	long start, sender;
	long packet[4];

	if (audioInitialized)
		return PCM_API | SYNTH_HIGH_API | SYNTH_MIDI_API | SYNTH_LOW_API;
	if (res)
		bcopy(res, &ares, sizeof(ares));
	else {
		AUDIO_RESOURCES *r = &ares;

		bzero(r, sizeof(*r));
		r->audioMPE = -1;
	}
	freeMPE = freeSYSRAM = freeSDRAM = 0;
	if (ares.sdramBuffer == 0) {
		if ((ares.sdramBuffer = (long) _MemAlloc(SDRAM_SIZE, SDRAM_SIZE,
							 1)) == 0)
			return 0;
		freeSDRAM = 1;
	}
	wavetable = (long *) ares.ramWavetableStart;
	if (wavetable == 0)
		wavetable = GMIDIWaveTable;
	wavetable[WAVETABLE_SELF] = (long) wavetable;
	if (ares.audioMPE == -1) {
		if ((ares.audioMPE = _MPEAlloc(0)) == -1)
			return 0;
		freeMPE = 1;
	}
	if (ares.sysramBuffer == 0) {
		if ((ares.sysramBuffer = (long) malloc(SYSRAM_SIZE)) == 0)
			return 0;
		freeSYSRAM = 1;
	}
	bzero((void *) ares.sdramBuffer, SDRAM_SIZE);
	_DCacheSync();
	_AudioReset();
	sdummy;
	synthd_start[0] = ares.sysramBuffer;
	synthd_start[1] = ares.sdramBuffer;
	synthd_start[2] = (long) wavetable;
	synthd_start[3] = (*BIOS_INFO >> 8) & 0xff;
	StartMPE(ares.audioMPE, synthc_start, (long) synthc_size, synthd_start,
		 (long) synthd_size);
	start = GetTimer(0, 0);
	while (_CommRecvInfoQuery(&sender, packet) != ares.audioMPE)
		if (GetTimer(0, 0) - start > 1000)
			return 0;
	_AudioSetSampleRate(256);
	_AudioSetDMABuffer(ares.sdramBuffer);
	_AudioSetChannelMode(0x481);
	_AudioMute(0);
	oldVector = _IntSetVector(4, AUDIOCommRecvISR);
	SYNTHSetAudioMPE(ares.audioMPE);
	PCMInit();
	audioInitialized = 1;
	if (res)
		bcopy(&ares, res, sizeof(ares));
	return PCM_API | SYNTH_HIGH_API | SYNTH_MIDI_API | SYNTH_LOW_API;
}

void
AUDIOExit(void)
{
	if (!audioInitialized)
		return;
	SYNTHStopMidiParser();
	SYNTHMixer(0, 0);
	_AudioMute(1);
	_AudioReset();
	_MPEStop(audiompe);
	_IntSetVector(4, oldVector);
	if (freeMPE)
		_MPEFree(ares.audioMPE);
	if (freeSDRAM)
		_MemFree((void *) ares.sdramBuffer);
	if (freeSYSRAM)
		free((void *) ares.sysramBuffer);
	audioInitialized = 0;
}

void
AUDIOMixer(long musicVolume, long fxVolume)
{
	SYNTHMixer(musicVolume, fxVolume);
}

long
AUDIOInitStreamingAudio(int device, long StreamBuffer, long StreamBufferSize)
{
	return 0;
}

long
AUDIOSetupStreamingAudio(long startSector, long endSector)
{
	return 0;
}

int
AUDIOStreamingAudioStatus(void)
{
	return 0;
}

int
AUDIOStartStreamingAudio(void)
{
	return 0;
}

void
AUDIOStopStreamingAudio(void)
{
}

long
AUDIOGetStreamingAudioInfo(int selector)
{
	return 0;
}

void
AUDIOSetStreamingAudioLooping(int state)
{
}

void
AUDIOSetupExternalStreamFeeder(void (*feeder)(unsigned char *, long))
{
}
