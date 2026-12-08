/* NISE, the NUON sound library, in the version Iron Soldier 3 (its
   ismerlin.run) and Space Invaders XL link: one whose streaming-audio
   functions differ from those of the SDK builds we have (developer SDK of
   June 2001, SDK release 2), so its source is reconstructed here.
   Prototypes from the SDK's <nuon/nise.h>.

   Built with the SDK's Linux mgcc (-O2) and tools/fixup-leafnop.py, and
   checked function by function against the games with nuon-cmatch.py
   (their repositories' make match). The addresses in comments are
   ismerlin.run's. */

#include <nuon/dma.h>

void PCMVoiceModify(long voice, long index, long mask, long value);
long WaitSetSemaphore(void);
void ClearSemaphore(void);

/* $800a4368: a word of internal memory used to move scalars to and from
   the sound engine's MPE. */
extern long *scalar_buffer;

/* The streaming state, at $800c2c40. */
static struct {
	long field0;
	long chunk;		/* added to position by StartupCB */
	long position;		/* AUDIOGetStreamingAudioInfo(0) */
	long field0c;
	long field10;
	long looping;		/* AUDIOGetStreamingAudioInfo(1) */
	void (*feeder)(unsigned char *, long);
} stream;

/* $801014ec: 1 while streaming, -1 when the stream ended. */
extern int stream_status;

/* $800a4370: the MPE address of the sound engine's state. */
extern long nise_state;

/* $80092dd4 */
void WriteScalar(long value, long address)
{
	*scalar_buffer = value;
	_DMALinear(0x10000, (void *) address, scalar_buffer);
}

/* $80092e0e */
long ReadScalar(long address)
{
	_DMALinear(0x12000, (void *) address, scalar_buffer);
	return *scalar_buffer;
}

#ifdef NONMATCHING
/* $800937aa: the original works out the value before the address for
   WriteScalar; mgcc does the address first, whatever the form. */
void AUDIOMixer(long musicVolume, long fxVolume)
{
	WaitSetSemaphore();
	if (musicVolume == 0x40000000)
		musicVolume--;
	if (fxVolume == 0x40000000)
		fxVolume--;
	WriteScalar(((musicVolume >> 14) << 16) + (fxVolume >> 14),
		    nise_state + 18);
	ClearSemaphore();
}
#endif

/* $80093820 */
void AUDIOScale(long scale)
{
	if (scale > 16)
		scale = 16;
	if (scale < 0)
		scale = 0;
	WriteScalar((ReadScalar(nise_state + 4) & 0xffffff) |
		    ((64 - scale) << 24), nise_state + 4);
}

#ifdef NONMATCHING
/* $80093898: does the same, but mgcc lays the branches out differently. */
static void StartupCB(long reason)
{
	if (reason == (long) 0xc0000000) {
		stream_status = -1;
		return;
	}
	stream_status = 1;
	stream.position += stream.chunk;
}

/* $800939b4: the original makes each store in turn; mgcc loads both
   addresses first (volatile doesn't change that). */
void AUDIOSetupExternalStreamFeeder(void (*feeder)(unsigned char *, long))
{
	stream.feeder = feeder;
	stream_status = 1;
}
#endif

/* $80093a6e */
void AUDIOSetStreamingAudioLooping(int state)
{
	stream.looping = state;
}

/* $80093a8c */
int AUDIOStreamingAudioStatus(void)
{
	return stream_status;
}

#ifdef NONMATCHING
/* $80093aa8: the original tests 0 then 1 and falls through to the
   position; no switch or if form tried gives its layout. */
long AUDIOGetStreamingAudioInfo(int selector)
{
	switch (selector) {
	case 0:
		return stream.position;
	case 1:
		return stream.looping;
	}
	return stream.position;
}
#endif

/* $80093bf4 */
long PCMGetUsedVoices(void)
{
	return ReadScalar(nise_state);
}

/* $80093c68 */
void PCMEnableGlobalFeature(long control)
{
	WaitSetSemaphore();
	WriteScalar(ReadScalar(nise_state + 4) | (1 << control),
		    nise_state + 4);
	ClearSemaphore();
}

/* $80093fde */
void PCMVoiceOff(long voiceHandle)
{
	if ((unsigned long) voiceHandle > 30)
		return;
	WaitSetSemaphore();
	WriteScalar(ReadScalar(nise_state) & ~(1 << voiceHandle), nise_state);
	ClearSemaphore();
}

/* $8009415e */
void PCMSetVolume(long voiceHandle, long vol)
{
	PCMVoiceModify(voiceHandle, 23, 0, vol);
}

/* $80094262 */
void PCMEnableFeature(long voice, long v)
{
	PCMVoiceModify(voice, 6, -1, 1 << v);
}

/* $8009428e */
void PCMDisableFeature(long voice, long v)
{
	PCMVoiceModify(voice, 6, ~(1 << v), 0);
}

/* $8009433c */
void PCMSetPanLR(long voiceHandle, long panLR)
{
	PCMVoiceModify(voiceHandle, 20, 0, -panLR / 2 + 0x20000000);
}

/* $80093cce */
void PCMDisableGlobalFeature(long control)
{
	WaitSetSemaphore();
	WriteScalar(ReadScalar(nise_state + 4) & ~(1 << control),
		    nise_state + 4);
	ClearSemaphore();
}

/* $80094186 */
void PCMSetEchoAmount(long voice, long v)
{
	PCMVoiceModify(voice, 22, 0, v);
}

/* $800941ae */
void PCMSetDistortionAmount(long voice, long v)
{
	PCMVoiceModify(voice, 7, 0, v);
}

/* $80094374 */
void PCMSetPanFB(long voiceHandle, long panFR)
{
	PCMVoiceModify(voiceHandle, 21, 0, panFR / 2 + 0x20000000);
}
