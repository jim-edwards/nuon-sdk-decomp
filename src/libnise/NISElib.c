/* NISE, the NUON sound library: the side that runs on the main MPE. The
   sound engine itself runs on another MPE (NISEcore0/NISEcoreX, loaded by
   AUDIOInitX); this side keeps its parameter block in system RAM, moves
   words of it with DMA through a scratch buffer in internal memory, and
   streams audio from disc when the engine asks for more (the comm bus
   handler, NISEcommbus.s).

   This is libnise version 1.552, as SDK release 2 has it, built with -Os.
   Every function has SDK release 2's code but NISECommRecvISRCore, whose
   original shares its last store between paths (the compiler merged the
   tails; it doesn't for this source yet); its size moves the cache
   padding of the functions after it. */

#include <stdlib.h>
#include <string.h>
#include <nuon/bios.h>
#include <nuon/dma.h>
#include <nuon/mpe.h>
#include <nuon/mediaio.h>
#include <nuon/nise.h>

char libnise_version[] = "libnise version 1.552 Copyright (c) 2000-2001 VM Labs, Inc. All rights reserved.";

extern void NISECommRecvISR(void);

/* The engine's code and data, for each kind of MPE. */
extern char nisec_start[], nisec_size[], nised_start[], nised_size[];
extern char nisecx_start[], nisecx_size[], nisedx_start[], nisedx_size[];

/* Streaming audio. */
struct {
	long buffer;			/* the stream buffer */
	long bufferSectors;		/* its size, in sectors */
	long sector;			/* the next sector to read */
	long startSector;		/* where the stream starts and ends */
	long endSector;
	long looping;			/* start again at the end */
	void (*feeder)(unsigned char *, long);	/* or where data comes from */
} volatile StreamingAudio;

/* The read in progress, and one queued after it. */
long lastReadSector, nextReadSector;
long lastReadCount, nextReadCount;
long lastReadBuffer, nextReadBuffer;
long volatile readDone;
long errretries;

static long semaphore = 0;
static long volatile startUp = 0;	/* streaming: 0 set up, 1 ready,
					   2 playing, -1 failed, -2 starved,
					   3 ended */
static long paused = 0;			/* voices PCMPause stopped */
static long audioInitialized = 0;
static void *EchoBuffer = 0;
static void *PrologicBuffer = 0;
int NISEaudioMPE = 0;

static long *localBuffer;		/* internal memory for DMA */
static long localSize;
static long ParaBlock;			/* the NISEParaBlock in system RAM */
static long ADMABufferSize;
static long volatile gotSemaphore;
static long mediaHandle;
static long freeMPE;
static long freeSDRAM;
static long freeSYSRAM;
static void *oldVec;
static long readErr;
static long retryFailure;
static long consecutiveErrors;
static AUDIO_RESOURCES ares;

#define CONTROL(field)	(ParaBlock + (long) &((NISEControlStruct *) 0)->field)
#define VOICE(voice)	((long) &((NISEParaBlock *) ParaBlock)->NISEVoice[voice])

/* Where the engine's code puts its parameter block address, for each kind
   of MPE (defined with the engine). */
extern volatile long NISEBaseAddress, NISEBaseAddressX;

/* Makes the linker keep both. */
void FooLinkIt(void)
{
	NISEBaseAddress;
	NISEBaseAddressX;
}

/* One voice's parameters, to and from localBuffer. */
void ReadVoice(long voice)
{
	_DMALinear(0x182000, (void *) VOICE(voice), (void *) localBuffer);
}

void WriteVoice(long voice)
{
	_DMALinear(0x180000, (void *) VOICE(voice), (void *) localBuffer);
}

/* The global parameters, to and from localBuffer. */
void ReadControl(void)
{
	_DMALinear(0xc2000, (void *) ParaBlock, (void *) localBuffer);
}

void WriteControl(void)
{
	_DMALinear(0xc0000, (void *) ParaBlock, (void *) localBuffer);
}

/* One word of the parameter block. */
void WriteScalar(long value, long address)
{
	*localBuffer = value;
	_DMALinear(0x10000, (void *) address, (void *) localBuffer);
}

long ReadScalar(long address)
{
	_DMALinear(0x12000, (void *) address, (void *) localBuffer);
	return *localBuffer;
}

/* Stops the engine changing the parameter block until ClearSemaphore. */
void WaitSetSemaphore(void)
{
	long packet[4];

	if (semaphore == 0) {
		packet[0] = 1;
		packet[1] = 0xab120170;
		packet[2] = 0x12345678;
		packet[3] = 0xdeadbeef;
		gotSemaphore = 0;
		_CommSendInfo(NISEaudioMPE, 175, packet);
		while (gotSemaphore == 0)
			;
		semaphore = 1;
	}
}

void ClearSemaphore(void)
{
	long packet[4];

	if (semaphore != 0) {
		packet[0] = 0;
		packet[1] = 0xab120170;
		packet[2] = 0x12345678;
		packet[3] = 0xdeadbabe;
		_CommSendInfo(NISEaudioMPE, 175, packet);
		semaphore = 0;
	}
}

/* The first voice neither playing nor paused, and the voices in use. */
long GetFreeVoice(long *used)
{
	long voices, voice, bit;

	voices = ReadScalar(ParaBlock) | paused;
	*used = voices;
	for (voice = 0, bit = 1; voice <= 30; voice++, bit <<= 1)
		if (!(voices & bit))
			return voice;
	return 0;
}

long ReadCallback(long status, long lastBlock);

/* Reads count sectors from sector on into buffer; ReadCallback follows. */
long MyMediaRead(long sector, long count, long buffer)
{
	lastReadSector = sector;
	lastReadCount = count;
	lastReadBuffer = buffer;
	readDone = 0;
	return _MediaRead(mediaHandle, 0x40000000, sector, count,
			  (void *) buffer, ReadCallback);
}

long ReadCallback(long status, long lastBlock)
{
	long done;

	if (status < 0) {
		/* Read the rest again, up to four times without progress. */
		done = lastBlock + 1;
		readErr++;
		if (done == 0)
			errretries++;
		if (errretries <= 4) {
			MyMediaRead(lastReadSector + done, lastReadCount - done,
				    lastReadBuffer + done * 2048);
			return 0;
		}
		retryFailure++;
		consecutiveErrors++;
	} else
		consecutiveErrors = 0;
	readDone = 1;
	errretries = 0;
	if (startUp == 0) {
		startUp = 1;
		StreamingAudio.sector += StreamingAudio.bufferSectors;
		return 0;
	}
	if (nextReadSector >= 0) {
		MyMediaRead(nextReadSector, nextReadCount, nextReadBuffer);
		nextReadSector = -1;
	}
	return 0;
}

/* The engine's messages: a half of the stream buffer to fill (which: the
   second half), or the semaphore granted. */
void NISECommRecvISRCore(long sender, long info, long unused2, long unused3,
			 long which)
{
	long half, left, first;
	long buffer;

	switch (info) {
	case 175:
		gotSemaphore = 1;
		break;
	case 160:
		if (!readDone) {
			startUp = -2;
			break;
		}
		half = StreamingAudio.bufferSectors / 2;
		if (which)
			buffer = StreamingAudio.buffer + half * 2048;
		else
			buffer = StreamingAudio.buffer;
		if (StreamingAudio.feeder) {
			StreamingAudio.feeder((unsigned char *) buffer, half * 2048);
			break;
		}
		left = StreamingAudio.endSector - StreamingAudio.sector + 1;
		if (half <= left) {
			MyMediaRead(StreamingAudio.sector, half, buffer);
			nextReadSector = -1;
			StreamingAudio.sector += half;
			break;
		}
		first = 1;
		if (left) {
			MyMediaRead(StreamingAudio.sector, left, buffer);
			nextReadSector = -1;
			first = 0;
		}
		half -= left;
		buffer += left * 2048;
		if (StreamingAudio.looping) {
			StreamingAudio.sector = StreamingAudio.startSector;
			left = StreamingAudio.endSector - StreamingAudio.sector + 1;
			if (first) {
				MyMediaRead(StreamingAudio.sector, half, buffer);
				nextReadSector = -1;
			} else {
				nextReadSector = StreamingAudio.sector;
				nextReadBuffer = buffer;
				nextReadCount = half;
			}
			StreamingAudio.sector += half;
			break;
		}
		if (!left)
			startUp = 3;
		StreamingAudio.sector = StreamingAudio.endSector + 1;
		break;
	}
}

/* The MPE's status bits; when the BIOS can't say, MPE 0 is taken to have
   the bits AUDIOInitX looks for (12) and the others not. */
static long getMPEstatus(long mpe)
{
	long status = _MPEStatus(mpe);

	if (status == -1)
		status = mpe ? 0 : 12;
	return status;
}

long AUDIOInit(void)
{
	AUDIO_RESOURCES res;

	bzero(&res, sizeof(res));
	res.audioMPE = _MediaInitMPE();
	return AUDIOInitX(&res);
}

long AUDIOInitX(AUDIO_RESOURCES *res)
{
	long *buf;
	long voice;
	long packet[4];

	if (audioInitialized)
		return PCM_API | STREAM_AUDIO;
	buf = localBuffer = _MemLocalScratch(&localSize);
	if (res)
		bcopy(res, &ares, sizeof(ares));
	else
		bzero(&ares, sizeof(ares));
	freeSDRAM = 0;
	freeSYSRAM = 0;
	freeMPE = 0;
	NISEaudioMPE = ares.audioMPE;
	if (ares.sysramBuffer == 0) {
		ParaBlock = ares.sysramBuffer = (long) malloc(sizeof(NISEParaBlock));
		if (ares.sysramBuffer == 0)
			return 0;
		freeSYSRAM = 1;
	} else
		ParaBlock = ares.sysramBuffer;

	bzero(buf, sizeof(NISEControlStruct));
	buf[kNISEMasterVolume] |= 0xffff;
	EchoBuffer = (void *) (buf[kNISEEchoDelayAddr] = (long) malloc(0x3200));
	buf[kNISEEchoDelayLen] = 100;
	buf[kNISEEchoDelayFeedback] = 0x20000000;
	buf[kNISEFeatures] = 0x40000000;
	bzero((void *) buf[kNISEEchoDelayAddr], 0x3200);
	PrologicBuffer = (void *) (buf[kNISESurroundDelayAddr] = (long) malloc(0x800));
	bzero(PrologicBuffer, 0x800);
	_DCacheSync();
	WriteControl();

	bzero(buf, sizeof(NISEVoiceStruct));
	for (voice = 0; voice <= 30; voice++)
		WriteVoice(voice);

	ADMABufferSize = 0x2000;
	if (ares.sdramBuffer == 0) {
		ares.sdramBuffer = (long) _MemAlloc(ADMABufferSize,
						    ADMABufferSize, 1);
		if (ares.sdramBuffer == 0)
			return 0;
		freeSDRAM = 1;
	}
	memset((void *) ares.sdramBuffer, 0, ADMABufferSize);
	_DCacheSync();

	if ((getMPEstatus(NISEaudioMPE) & 12) == 12) {
		_MPELoad(NISEaudioMPE, 0x20301000, nisec_start, (long) nisec_size);
		_MPELoad(NISEaudioMPE, 0x20101000, nised_start, (long) nised_size);
	} else {
		_MPELoad(NISEaudioMPE, 0x20300000, nisecx_start, (long) nisecx_size);
		_MPELoad(NISEaudioMPE, 0x20100000, nisedx_start, (long) nisedx_size);
	}
	packet[0] = ParaBlock;
	packet[1] = ares.sdramBuffer;
	packet[2] = ADMABufferSize;
	packet[3] = 129;
	_CommSendInfo(NISEaudioMPE, 160, packet);

	_AudioReset();
	_AudioSetSampleRate(256);
	_AudioSetDMABuffer(ares.sdramBuffer);
	_AudioMute(0);
	_AudioSetChannelMode(641);
	oldVec = _IntSetVector(4, NISECommRecvISR);
	audioInitialized = 1;
	return PCM_API | STREAM_AUDIO;
}

void AUDIOExit(void)
{
	WaitSetSemaphore();
	WriteScalar(0, ParaBlock);
	ClearSemaphore();
	_AudioReset();
	_IntSetVector(4, oldVec);
	audioInitialized = 0;
	if (EchoBuffer) {
		free(EchoBuffer);
		EchoBuffer = 0;
	}
	if (PrologicBuffer) {
		free(PrologicBuffer);
		PrologicBuffer = 0;
	}
	if (freeSDRAM)
		_MemFree((void *) ares.sdramBuffer);
	if (freeSYSRAM)
		free((void *) ares.sysramBuffer);
}

void AUDIOMixer(long musicVolume, long fxVolume)
{
	WaitSetSemaphore();
	if (musicVolume == 0x40000000)
		musicVolume--;
	if (fxVolume == 0x40000000)
		fxVolume--;
	WriteScalar(((musicVolume >> 14) << 16) + (fxVolume >> 14),
		    ParaBlock + 18);
	ClearSemaphore();
}

void AUDIOScale(long scale)
{
	if (scale > 16)
		scale = 16;
	if (scale < 0)
		scale = 0;
	WriteScalar((ReadScalar(CONTROL(Features)) & 0xffffff)
		    | ((64 - scale) << kNISEScale), CONTROL(Features));
}

void StartupCB(long reason)
{
	if (reason == (long) 0xc0000000) {
		startUp = -1;
		return;
	}
	startUp = 1;
	StreamingAudio.sector += StreamingAudio.bufferSectors;
}

long AUDIOInitStreamingAudio(int device, long StreamBuffer, long StreamBufferSize)
{
	long *buf = localBuffer;

	readDone = 1;
	mediaHandle = device;
	errretries = 0;
	startUp = 0;
	readErr = 0;
	retryFailure = 0;
	consecutiveErrors = 0;
	WaitSetSemaphore();
	ReadControl();
	StreamingAudio.buffer = StreamBuffer;
	StreamingAudio.bufferSectors = StreamBufferSize;
	StreamingAudio.feeder = 0;
	buf[kNISEStreamBufferStart] = StreamBuffer;
	buf[kNISEStreamBufferLength] = (StreamBufferSize & ~1) << 11;
	buf[kNISEStreamBufferPointer] = StreamBuffer;
	WriteControl();
	ClearSemaphore();
	memset((void *) StreamBuffer, 0, buf[kNISEStreamBufferLength]);
	_DCacheSync();
	return 1;
}

void AUDIOSetupExternalStreamFeeder(void (*feeder)(unsigned char *, long))
{
	StreamingAudio.feeder = feeder;
	startUp = 1;
}

long AUDIOSetupStreamingAudio(long startSector, long endSector)
{
	if (mediaHandle == 0)
		return 0;
	if (startUp > 0)
		for (;;)
			if (readDone)
				break;
	StreamingAudio.startSector = startSector;
	StreamingAudio.sector = StreamingAudio.startSector;
	StreamingAudio.endSector = endSector;
	StreamingAudio.looping = 1;
	startUp = 0;
	MyMediaRead(StreamingAudio.sector, StreamingAudio.bufferSectors,
		    StreamingAudio.buffer);
	return 1;
}

void AUDIOSetStreamingAudioLooping(int state)
{
	StreamingAudio.looping = state;
}

int AUDIOStreamingAudioStatus(void)
{
	return startUp;
}

long AUDIOGetStreamingAudioInfo(int selector)
{
	switch (selector) {
	default:
	case kStreamingInfoCurrentSector:
		return StreamingAudio.sector;
	case kStreamingInfoLoopFlag:
		return StreamingAudio.looping;
	case kStreamingInfoReadErrors:
		return readErr;
	case kStreamingInfoRetryCount:
		return retryFailure;
	case 4:
		return consecutiveErrors;
	}
}

int AUDIOStartStreamingAudio(void)
{
	if (startUp == 2)
		return 1;
	while (startUp != 1)
		if (startUp < 0)
			return 0;
	WaitSetSemaphore();
	WriteScalar(ReadScalar(CONTROL(Features)) | (1 << kNISEStreamingAudio),
		    CONTROL(Features));
	ClearSemaphore();
	startUp = 2;
	return 1;
}

void AUDIOStopStreamingAudio(void)
{
	long features;

	WaitSetSemaphore();
	features = ReadScalar(CONTROL(Features)) & ~(1 << kNISEStreamingAudio);
	WriteScalar(StreamingAudio.buffer, CONTROL(StreamBufferPointer));
	WriteScalar(features, CONTROL(Features));
	ClearSemaphore();
	startUp = 1;
}

long PCMGetUsedVoices(void)
{
	return ReadScalar(ParaBlock);
}

void PCMEchoFeedback(long feedback)
{
	WaitSetSemaphore();
	WriteScalar(feedback, CONTROL(EchoDelayFeedback));
	ClearSemaphore();
}

void PCMEnableGlobalFeature(long control)
{
	WaitSetSemaphore();
	WriteScalar(ReadScalar(CONTROL(Features)) | (1 << control),
		    CONTROL(Features));
	ClearSemaphore();
}

void PCMDisableGlobalFeature(long control)
{
	WaitSetSemaphore();
	WriteScalar(ReadScalar(CONTROL(Features)) & ~(1 << control),
		    CONTROL(Features));
	ClearSemaphore();
}

long PCMPlaySample(long voice, PCMHEAD *sample, PCMPOS *pos, long vol,
		   long echoAmount)
{
	long *v = localBuffer;
	long used, format, size, free;

	if (voice > 30)
		return -1;
	free = GetFreeVoice(&used);
	if (voice < 0)
		voice = free;
	PCMVoiceOff(voice);
	if (!v)
		return -1;
	bzero(v, sizeof(NISEVoiceStruct));
	format = (sample->PCMControl >> 1) & 7;
	size = format ? 1 : 2;
	v[kNISESampleStart] = sample->PCMWaveBegin;
	v[kNISECurrentPoi] = sample->PCMWaveBegin;
	v[kNISESampleEnd] = sample->PCMWaveBegin + sample->PCMLength * size;
	if (sample->PCMControl & 1)
		v[kNISELoopStart] = sample->PCMWaveBegin + sample->PCMLoopBegin * size;
	else
		v[kNISELoopStart] = 0;
	v[kNISEPhaseIncrement] = ((sample->PCMBaseFreq * 3) >> 1) << 16;
	v[kNISEFilterInputTrim] = sample->PCMFilterInputTrim;
	v[kNISEFilterFrequency] = sample->PCMFilterFrequency;
	v[kNISEFilterResonance] = sample->PCMFilterResonance;
	v[kNISEFilterType] = sample->PCMFilterType;
	v[kNISEPanLR] = -pos->PCMPanLR / 2 + 0x20000000;
	v[kNISEPanFB] = pos->PCMPanFB / 2 + 0x20000000;
	v[kNISEFX] = echoAmount;
	v[kNISEGain] = vol;
	v[kNISEVoiceFeatures] = format == 0 ? 129 : 128;
	WaitSetSemaphore();
	WriteVoice(voice);
	WriteScalar(used |= 1 << voice, ParaBlock);
	ClearSemaphore();
	return voice;
}

long PCMVoiceOn(void *startAddr, long frequency, long len, long vol,
		long panLR, long panFR)
{
	PCMHEAD head;
	PCMPOS pos;

	bzero(&head, sizeof(head));
	bzero(&pos, sizeof(pos));
	head.PCMWaveBegin = (long) startAddr;
	head.PCMLength = len;
	head.PCMBaseFreq = frequency;
	head.PCMControl = 0;
	pos.PCMPanLR = panLR;
	pos.PCMPanFB = panFR;
	return PCMPlaySample(-1, &head, &pos, vol, 0);
}

void PCMVoiceOff(long voiceHandle)
{
	if ((unsigned long) voiceHandle > 30)
		return;
	WaitSetSemaphore();
	WriteScalar(ReadScalar(ParaBlock) & ~(1 << voiceHandle), ParaBlock);
	ClearSemaphore();
}

void PCMPause(long voice, long mode)
{
	long voices;

	if ((unsigned long) voice > 30)
		return;
	WaitSetSemaphore();
	voices = ReadScalar(ParaBlock);
	if (mode == 0) {
		paused |= 1 << voice;
		voices &= ~(1 << voice);
	} else {
		voices |= 1 << voice;
		paused &= ~(1 << voice);
	}
	WriteScalar(voices, ParaBlock);
	ClearSemaphore();
}

/* Sets bits of one word of a voice's parameters: (word & mask) | value. */
void PCMVoiceModify(long voice, long index, long mask, long value)
{
	long address;

	if ((unsigned long) voice > 30)
		return;
	WaitSetSemaphore();
	address = VOICE(voice) + (index << 2);
	WriteScalar((ReadScalar(address) & mask) | value, address);
	ClearSemaphore();
}

void PCMSetVolume(long voiceHandle, long vol)
{
	PCMVoiceModify(voiceHandle, kNISEGain, 0, vol);
}

void PCMSetEchoAmount(long voice, long v)
{
	PCMVoiceModify(voice, kNISEFX, 0, v);
}

void PCMSetDistortionAmount(long voice, long v)
{
	PCMVoiceModify(voice, kNISEDistortionAmount, 0, v);
}

void PCMSetFilter(long voice, long f, long q, long t)
{
	if ((unsigned long) voice > 30)
		return;
	WaitSetSemaphore();
	ReadVoice(voice);
	localBuffer[kNISEFilterFrequency] = f;
	localBuffer[kNISEFilterResonance] = q;
	localBuffer[kNISEFilterType] = t;
	WriteVoice(voice);
	ClearSemaphore();
}

void PCMEnableFeature(long voice, long v)
{
	PCMVoiceModify(voice, kNISEVoiceFeatures, -1, 1 << v);
}

void PCMDisableFeature(long voice, long v)
{
	PCMVoiceModify(voice, kNISEVoiceFeatures, ~(1 << v), 0);
}

void PCMSetLFO(long voice, long range, long freq)
{
	if ((unsigned long) voice > 30)
		return;
	WaitSetSemaphore();
	ReadVoice(voice);
	localBuffer[kNISELFOPhaseIncr] = freq * 0x418937;
	localBuffer[kNISELFORange] = range;
	WriteVoice(voice);
	ClearSemaphore();
}

void PCMSetPanLR(long voiceHandle, long panLR)
{
	PCMVoiceModify(voiceHandle, kNISEPanLR, 0, -panLR / 2 + 0x20000000);
}

void PCMSetPanFB(long voiceHandle, long panFR)
{
	PCMVoiceModify(voiceHandle, kNISEPanFB, 0, panFR / 2 + 0x20000000);
}

void PCMSetPitch(long voiceHandle, long resample)
{
	if ((unsigned long) voiceHandle > 30)
		return;
	WaitSetSemaphore();
	ReadVoice(voiceHandle);
	localBuffer[kNISEPhaseIncrement] = ((resample * 3) / 2) << 16;
	WriteVoice(voiceHandle);
	ClearSemaphore();
}
