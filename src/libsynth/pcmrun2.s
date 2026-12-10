; pcmrun2: the PCM player's tables and its General MIDI wavetable (the
; code and data written from the SDK's pcmrun2.o by tools/nuon-asmsrc.py;
; the wavetable itself, an asset, is the SDK's: the build extracts it
; from the SDK's pcmrun2.o as GMIDIWaveTable.bin)

	.import	_SYNTHInfo
	.import	__DMALinear
	.import	__MemLocalScratch
	.export	_GMIDIWaveTable
	.export	_PCMField
	.export	_PCMScratchMem
	.export	_PCMInit
	.export	_OutputPeriod
	.export	_PCMVolume
	.export	_PCMVoiceMod

SYNTH_PCM = 1
PCM_API = 1
PCM_MPE3 = 1
DMAStatistics = 0
SYNTH_BASE = $80e00000
MEL_DYN_OFFSET = 0
VOICE_STATUS_OFFSET = $4800
MESSAGE_QUEUE_OFFSET = $4a00
EVENT_BUFFER_OFFSET = $4b00
MAIN_FRAME_SEND_OFFSET = $7000
FX_FRAME_SEND_OFFSET = $9000
CHORUS_TANK_OFFSET = $b000
REVERB_TANK_OFFSET = $f000
DATABASE_HEADER = $27000
AUDIO_OUTPUT_BUFFER = $401fc000
ISR_DMA = $80000000
WAIT_DMA = 1
REMOTE_BIT = $1c
DIRECT_BIT = $1b
READ_BIT = $d
DCM_PIXELTYPEBYTE = 8
DCM_PIXELTYPEWORD = 9
DCM_PIXELTYPESCALAR = $a
BLOCKS_IN_FRAME = 4
BLOCK_SIZE = $20
LOG2_BLOCK_SIZE = 5
FRAC_BITS = $e
ONE_FP = $40000000
TWO_THIRDS_FP = $2aaaaaab
ONE_THIRD_FP = $15555556
ONE_HP = $4000
END_OF_TRACK_ID = 0
STOP_TRANSMIT_ID = 1
START_TRANSMIT_ID = 2
MIDI_EVENT_ID = $10
LYRICS_ID = $80
INFO_RESP_ID = $ab
NOTE_ON_RESP_ID = $ac
PCM_SATURATE = 2
PCM_SIZE = $10
LOG2_PCM_SIZE = 6
PCMWaveBegin = 0
PCMLength = 4
PCMLoopBegin = 8
PCMLoopEnd = $c
PCMCurrPointer = $10
PCMPhaseCounter = $14
PCMGain = $18
PCMControl = $1a
PCMReverb = $1b
PCMPanLR = $20
PCMPanFB = $22
PCMPanUD = $24
PCMPhaseIncrement = $3c
PERF_PCM_PhaseInc = $3e
PCMNum = $40
PCMFetchOffset = $44
DELAY_OFFSET = $20
SURROUND_DELAY = $1e
PCM_LOOP_BIT = 0
PCM_DYN_OFFSET = 0
PROLOGIC_FRAME_SEND_OFFSET = $800
PCM_FRAME_SEND_OFFSET = $1800
SCRATCH_MEM = 1

	.segment	text

_PCMInit:
	push	v7,rz
	jsr	__MemLocalScratch
	sub	r0,r0
	nop
	mv_s	#_PCMScratchMem,r1
	st_s	r0,(r1)
	jsr	_SYNTHInfo
	mv_s	#1,r0
	mv_s	#ScratchPacket,r1
	mv_s	#ScratchPacket+4,r0
	ld_s	(r0),r0
	nop
	mv_s	#_PCMDynamicBase,r28
	st_s	r0,(r28)
	pop	v7,rz
	nop
	rts
	nop
	nop
DMAWriteDataWait:
	bra	DMACommon
	nop
DMAReadDataWait:
	asl	#16,r0
	or	#1,<>#-13,r0
DMACommon:
	jmp	__DMALinear
	nop
	nop
_PCMVoiceMod:
	push	v7
	push	v3
	push	v1
	push	v1,rz
	mv_v	v0,v7
	mv_s	#_PCMScratchMem,r2
	ld_s	(r2),r2
	nop
	add	#64,r2
PCMModSemaphoreRead:
	mv_s	#_PCMDynamicBase,r1
	ld_s	(r1),r1
	jsr	DMAReadDataWait
	add	#496,r1
	mv_s	#3,r0
	ld_v	(r2),v1
	nop
	or	r5,r5
	bra	eq,PCMModSemaphoreRead,nop
	jsr	DMAWriteDataWait
	st_s	r5,(r2)
	mv_s	#1,r0
	mv_s	#_PCMField,r24
	st_s	r6,(r24)
	asl	#2,r28,r24
{	bra	ne,FetchPCMData
	add	#_PCMCallDataReq0,r24,r24
}
	ld_s	(r24),r25
	nop
	copy	r29,r8
{	bra	ge,PCMSlotOK
	mv_s	#_PCMField,r12
}
	ld_s	(r12),r12
	nop
	or	#1,<>#1,r12
	msb	r12,r8
	sub	#1,r8
	bra	ge,PCMSlotOK,nop
	mv_s	#0,r8
PCMSlotOK:
	pop	v1,rz
	bra	PutDataInPCMStructs
	copy	r8,r29
	push	v2,rz
FetchPCMData:
	mv_s	#_PCMScratchMem,r2
	mv_s	#_PCMDynamicBase,r4
	ld_s	(r2),r2
	ld_s	(r4),r4
	asl	#6,r29,r1
	jsr	DMAReadDataWait
	mv_s	#16,r0
	add	r4,r1
CallPCMRoutine:
	mv_s	#_PCMScratchMem,r26
	ld_s	(r26),r26
	asl	#2,r28,r24
	add	#_PCMCallVector0,r24,r24
	ld_s	(r24),r24
	nop
	jsr	(r24)
	mv_s	#$ffff0000,r1
	mv_s	#0,r2
	st_s	r0,(r26)
PutDataInPCMStructs:
	asl	#6,r29,r1
	mv_s	#_PCMScratchMem,r2
	ld_s	(r2),r2
	nop
	mv_s	#_PCMDynamicBase,r4
{	ld_s	(r4),r4
	copy	r25,r0
}
	lsr	#8,r25
	add	r25,r1
	jsr	DMAWriteDataWait
	bits	#7,>>#0,r0
	add	r4,r1
	or	r28,r28
{	bra	ne,NoVoiceTurnOn
	mv_s	#_PCMField,r4
}
	ld_s	(r4),r4
	neg	r29
{	or	#1,>>r29,r4
	mv_s	#_PCMField,r29
}
	st_s	r4,(r29)
NoVoiceTurnOn:
	mv_s	#_PCMScratchMem,r2
	ld_s	(r2),r2
	nop
	mv_s	#0,r4
	mv_s	#1,r5
	mv_s	#_PCMField,r6
	mv_s	#_PCMDynamicBase,r1
	ld_s	(r6),r6
	ld_s	(r1),r1
	add	#64,r2
	st_v	v1,(r2)
	jsr	DMAWriteDataWait
	add	#496,r1
	mv_s	#3,r0
	pop	v0,rz
	pop	v1
	pop	v3
	pop	v7
	rts	nop
PCMPlay:
	rts	nop
PCMRelease:
	mv_s	#_PCMField,r4
	ld_s	(r4),r4
	neg	r29
	add	#24,r26,r0
	ld_s	(r0),r0
	nop
	mv_s	#-2,r5
	and	r5,<>r29,r4
	rts
	mv_s	#_PCMField,r5
	st_s	r4,(r5)
PCMVolumeControl:
	add	#24,r26,r0
	ld_s	(r0),r0
	bra	ReturnFromPan
	sub	#16,r2
	nop
PCMReverbControl:
	add	#24,r26,r0
	ld_s	(r0),r0
	asr	#8,r1
	rts
	and	r1,r0
	or	r30,r0
PCMPitchBend:
	add	#60,r26,r0
	ld_s	(r0),r0
	nop
	copy	r0,r2
	bits	#15,>>#0,r0
	mul	r30,r0,>>#13,r0
{	rts
	bits	#15,>>#0,r2
}
	asl	#16,r0
	or	r2,r0
PCMPanLRControl:
	sub	#16,r2
PCMPanFBControl:
	add	#32,r26,r0
	ld_s	(r0),r0
ReturnFromPan:
	rts
	and	r1,<>r2,r0
	or	r30,r0
PCMPanUDControl:
	add	#36,r26,r0
	bra	ReturnFromPan
	ld_s	(r0),r0
	sub	#16,r2
GetPCMDataWait:
	jmp	DMAReadDataWait,nop

	.segment	data
	.align.v

_PCMDynamicBase:
	.dc.s	0
_PCMField:
	.dc.s	0
_PCMScratchMem:
	.dc.s	0,0
ScratchPacket:
	.dc.s	0,0,0,0
_PCMCallVector0:
	.dc.s	PCMPlay
_PCMCallVector1:
	.dc.s	PCMRelease
_PCMCallVector2:
	.dc.s	PCMVolumeControl
_PCMCallVector3:
	.dc.s	PCMPitchBend
_PCMCallVector4:
	.dc.s	PCMPanLRControl
_PCMCallVector5:
	.dc.s	PCMPanFBControl
_PCMCallVector6:
	.dc.s	PCMPanUDControl
_PCMCallVector7:
	.dc.s	PCMReverbControl
_PCMCallDataReq0:
	.dc.s	$10
_PCMCallDataReq1:
	.dc.s	$1801
_PCMCallDataReq2:
	.dc.s	$1801
_PCMCallDataReq3:
	.dc.s	$3c01
_PCMCallDataReq4:
	.dc.s	$2001
_PCMCallDataReq5:
	.dc.s	$2001
_PCMCallDataReq6:
	.dc.s	$2401
_PCMCallDataReq7:
	.dc.s	$2001
_OutputPeriod:
	.dc.s	$18000000
_PCMVolume:
	.dc.s	$20000000

	.segment	wavetabl
	.align.v

_GMIDIWaveTable:
	.binclude	"GMIDIWaveTable.bin"	; from the SDK's pcmrun2.o
