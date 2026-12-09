/* synthapi: the synthesiser's calls. Each sends the synth's MPE a packet
   of four words over the comm bus; the synth answers some, and sends its
   own packets (end of track, flow control, MIDI events and lyrics), which
   SYNTHCommHandler takes. */

#include <string.h>
#include <nuon/comm.h>
#include <nuon/mutil.h>
#include <nuon/synth.h>

#define SYNTH_LOW_NOTE_ON	64
#define SYNTH_LOW_NOTE_OFF	65
#define SYNTH_LOW_PITCH_BEND	66
#define SYNTH_LOW_MOD_WHEEL	67
#define SYNTH_LOW_VOLUME	68
#define SYNTH_LOW_PAN		69
#define SYNTH_LOW_CHORUS	70
#define SYNTH_LOW_REVERB	71
#define SYNTH_INFO		128
#define SYNTH_START_PARSER	129
#define SYNTH_STOP_PARSER	130
#define SYNTH_MIDI_EVENTS	131
#define SYNTH_SET		133
#define SYNTH_INSTALL_BANK	135

#define MIDI_NOTE_OFF		0
#define MIDI_NOTE_ON		1
#define MIDI_CONTROL		3
#define MIDI_PROGRAM		4
#define MIDI_PITCH_BEND		6

extern volatile long responseID;
extern long responsePacket[4];

void (*SYNTHCallback)(long, long, long, long) = 0;
long audiompe = -1;
volatile long stopTransfer = 0;
volatile long responseFlag = 0;
volatile unsigned long Xon = 0;
volatile unsigned long Xoff = 0;

void
SYNTHCommHandler(long a0, long a1, long a2, long a3,
		 long p0, long p1, long p2, long p3)
{
	long id = (unsigned long) p3 >> 24;

	if (responseFlag && id == responseID) {
		responsePacket[0] = p0;
		responsePacket[1] = p1;
		responsePacket[2] = p2;
		responsePacket[3] = p3;
		responseFlag = 0;
	} else
		switch (id) {
		case STOP_TRANSMIT_ID:
			stopTransfer = 1;
			Xoff++;
			break;
		case START_TRANSMIT_ID:
			stopTransfer = 0;
			Xon++;
			break;
		case END_OF_TRACK_ID:
		case MIDI_EVENT_ID:
		case LYRICS_ID:
			if (SYNTHCallback)
				SYNTHCallback(p0, p1, p2, p3);
			break;
		}
}

/* Sends packet to target once the synth has asked for as many as it
   stopped. */
long
MyCommSend(long target, long *packet)
{
	while (Xoff > Xon)
		;
	_CommSend(target, packet);
	return target;
}

/* Sends packet and waits for the answer with id, which replaces it. */
long
MyCommSendRecv(long target, long *packet, long id)
{
	responseID = id;
	responseFlag = 1;
	CommSend(target, packet);
	while (responseFlag)
		;
	bcopy(responsePacket, packet, 16);
	return target;
}

unsigned long
SYNTHSwap32(unsigned long x)
{
	return (x << 24) + ((x << 8) & 0xff0000) + ((x >> 8) & 0xff00)
		+ (x >> 24);
}

void
SYNTHInstallCB(void (*cb)(long, long, long, long))
{
	SYNTHCallback = cb;
}

void
SYNTHSetAudioMPE(long mpe)
{
	audiompe = mpe;
}

void
SYNTHInstallBank(long bankNumber, long *databaseStart)
{
	long packet[4];

	databaseStart[6] = (long) databaseStart;
	_DCacheSync();
	packet[0] = SYNTH_INSTALL_BANK;
	packet[1] = bankNumber;
	packet[2] = (long) databaseStart;
	packet[3] = 0;
	MyCommSend(audiompe, packet);
}

void
SYNTHMixer(long synthVolume, long fxVolume)
{
	long packet[4];

	packet[0] = SYNTH_SET;
	packet[1] = SYNTH_VOLUME;
	packet[2] = 0;
	packet[3] = synthVolume;
	MyCommSend(audiompe, packet);
	packet[0] = SYNTH_SET;
	packet[1] = PCM_VOLUME;
	packet[2] = 0;
	packet[3] = fxVolume;
	MyCommSend(audiompe, packet);
}

void
SYNTHConfig(long maxVoices, long mpeUsage, long reverbOn, long chorusOn)
{
	long packet[4];

	packet[0] = SYNTH_SET;
	packet[1] = SYNTH_CONFIG;
	packet[2] = 0;
	packet[3] = (chorusOn << 25) + (reverbOn << 24) + (maxVoices << 16)
		+ ((mpeUsage * 31 / 100) << 8);
	MyCommSend(audiompe, packet);
}

void
SYNTHInfo(long extended, long answer[])
{
	answer[0] = SYNTH_INFO;
	answer[1] = 0;
	answer[2] = extended;
	answer[3] = 0;
	MyCommSendRecv(audiompe, answer, INFO_RESP_ID);
}

void
SYNTHNextMidiFile(long addr)
{
	long packet[4];

	packet[0] = SYNTH_SET;
	packet[1] = NEXT_MIDI;
	packet[2] = 0;
	packet[3] = addr;
	MyCommSend(audiompe, packet);
}

void
SYNTHStartMidiParserFeedback(long addr, long mpe, long channels,
			     long commands)
{
	long packet[4];
	long feedback;

	if (mpe >= 0)
		feedback = (channels << 12) | 0x80000000 | (commands << 4) | mpe;
	else
		feedback = 0;
	packet[0] = SYNTH_START_PARSER;
	packet[1] = 0;
	packet[2] = addr;
	packet[3] = feedback;
	MyCommSend(audiompe, packet);
}

void
SYNTHStartMidiParser(long addr)
{
	SYNTHStartMidiParserFeedback(addr, -1, 0, 0);
}

void
SYNTHStopMidiParser(void)
{
	long packet[4];

	packet[0] = SYNTH_STOP_PARSER;
	packet[1] = 0;
	packet[2] = 0;
	packet[3] = 0;
	MyCommSend(audiompe, packet);
}

/* len bytes of MIDI events: up to 8 in one packet, more in as many
   packets after the first as their next 16-byte groups need. */
void
SYNTHSendMidiEvents(unsigned char *events, long len)
{
	long *ev = (long *) events;
	long packet[4];
	long n, i;

	if (len <= 8) {
		packet[0] = SYNTH_MIDI_EVENTS;
		packet[1] = len;
		packet[2] = ev[0];
		packet[3] = ev[1];
		MyCommSend(audiompe, packet);
		return;
	}
	n = (len - 9) / 16 + 1;
	packet[0] = (n << 8) + SYNTH_MIDI_EVENTS;
	packet[1] = len;
	packet[2] = ev[0];
	packet[3] = ev[1];
	MyCommSend(audiompe, packet);
	for (i = 0; i < n; i++) {
		packet[0] = ev[i * 4 + 2];
		packet[1] = ev[i * 4 + 3];
		packet[2] = ev[i * 4 + 4];
		packet[3] = ev[i * 4 + 5];
		MyCommSend(audiompe, packet);
	}
}

void
SYNTHMidiNoteOn(long channel, long note, long velocity)
{
	long packet[4];

	packet[0] = MIDI_NOTE_ON;
	packet[1] = velocity;
	packet[2] = channel;
	packet[3] = note;
	MyCommSend(audiompe, packet);
}

void
SYNTHMidiNoteOff(long channel, long note, long velocity)
{
	long packet[4];

	packet[0] = MIDI_NOTE_OFF;
	packet[1] = velocity;
	packet[2] = channel;
	packet[3] = note;
	MyCommSend(audiompe, packet);
}

void
SYNTHMidiPitchBend(long channel, long value)
{
	long packet[4];

	packet[0] = MIDI_PITCH_BEND;
	packet[1] = (value >> 7) & 0x7f;
	packet[2] = channel;
	packet[3] = value & 0x7f;
	MyCommSend(audiompe, packet);
}

void
SYNTHMidiControlChange(long channel, long no, long value)
{
	long packet[4];

	packet[0] = MIDI_CONTROL;
	packet[1] = value;
	packet[2] = channel;
	packet[3] = no;
	MyCommSend(audiompe, packet);
}

void
SYNTHMidiProgramChange(long channel, long patch)
{
	long packet[4];

	packet[0] = MIDI_PROGRAM;
	packet[1] = 0;
	packet[2] = channel;
	packet[3] = patch;
	MyCommSend(audiompe, packet);
}

long
SYNTHNoteOn(long patch, long note, long velocity)
{
	long packet[4];

	packet[0] = SYNTH_LOW_NOTE_ON;
	packet[1] = 0;
	packet[2] = note;
	packet[3] = (patch << 16) + velocity;
	MyCommSendRecv(audiompe, packet, NOTE_ON_RESP_ID);
	return packet[0];
}

/* A voice list is voice numbers, one per byte from the lowest, up to one
   of 255. */
void
SYNTHChangePara(long voicelist, long no, long value)
{
	long packet[4];

	while ((voicelist & 255) != 255) {
		packet[0] = no;
		packet[1] = voicelist | 0xffffff00;
		packet[2] = value;
		packet[3] = 0;
		MyCommSend(audiompe, packet);
		voicelist >>= 8;
	}
}

void
SYNTHNoteOff(long voicelist)
{
	SYNTHChangePara(voicelist, SYNTH_LOW_NOTE_OFF, 0);
}

void
SYNTHPitchBend(long voicelist, long value)
{
	SYNTHChangePara(voicelist, SYNTH_LOW_PITCH_BEND, value);
}

void
SYNTHModWheel(long voicelist, long value)
{
	SYNTHChangePara(voicelist, SYNTH_LOW_MOD_WHEEL, value);
}

void
SYNTHVolume(long voicelist, long value)
{
	SYNTHChangePara(voicelist, SYNTH_LOW_VOLUME, value);
}

void
SYNTHPan(long voicelist, long value)
{
	SYNTHChangePara(voicelist, SYNTH_LOW_PAN, value);
}

void
SYNTHChorus(long voicelist, long value)
{
	SYNTHChangePara(voicelist, SYNTH_LOW_CHORUS, value);
}

void
SYNTHReverb(long voicelist, long value)
{
	SYNTHChangePara(voicelist, SYNTH_LOW_REVERB, value);
}
