; pcmlib_synth.s: the PCM voice calls (PCMVoiceOn, PCMSetVolume...) for programs using the synth
; Written from SDK release 2's object with tools/nuon-asmsrc.py.

	.import	_OutputPeriod
	.import	_PCMField
	.import	_PCMScratchMem
	.import	_PCMVoiceMod
	.export	_PCMConfig
	.export	_PCMPlaySample
	.export	_PCMVoiceOn
	.export	_PCMVoiceOff
	.export	_PCMSetVolume
	.export	_PCMSetPitch
	.export	_PCMSetPanLR
	.export	_PCMSetPanFB
	.export	_PCMSetPanUD
	.export	_PCMGetUsedVoices

internal_memory_base = $20000000
internal_memory_size = $800000
local_rom_base = $20000000
local_ram_base = $20100000
instruction_rom_base = $20200000
instruction_ram_base = $20300000
local_reg_base = $20500000
rpu_reg_base = $31000000
external_ram_base = $40000000
external_memory_size = $800000
system_bus_ram_base = $80000000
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
SCRATCH_MEM = 1

	.segment	text

_PCMConfig:
	rts	nop
_PCMPlaySample:
	push	v4
	push	v5
	push	v6
	push	v7,rz
{	ld_s	(r1),r16
	add	#4,r1
}
{	ld_s	(r1),r17
	add	#4,r1
}
{	ld_s	(r1),r18
	add	#4,r1
}
{	ld_s	(r1),r19
	add	#4,r1
}
{	ld_s	(r1),r20
	add	#4,r1
}
{	ld_s	(r1),r21
	add	#4,r1
}
{	ld_s	(r1),r22
	add	#4,r1
}
{	ld_s	(r1),r23
	copy	r0,r1
}
{	ld_s	(r2),r24
	add	#4,r2
}
{	ld_s	(r2),r25
	add	#4,r2
}
	ld_s	(r2),r26
WriteToVoice:
	sub	r18,r18
	mv_s	r17,r19
	mv_s	#_PCMScratchMem,r28
	ld_s	(r28),r28
	nop
{	st_v	v4,(r28)
	add	#16,r28
}
	sub_sv	v2,v2
	sub_sv	v4,v4
	mv_s	#_OutputPeriod,r27
	ld_s	(r27),r27
	lsr	#18,r3
	mul	r20,r27,>>#28,r27
	asl	#16,r3,r18
	lsr	#24,r4
	asl	#16,r27,r0
	or	r4,r18
	asl	#8,r21
	or	r21,r18
{	st_v	v4,(r28)
	add	#16,r28
}
	or	r0,r27
	mv_s	#$40000000,r0
	sat	#31,r24,r24
	sat	#31,r25,r25
	sat	#31,r26,r26
	add	r0,r24
	add	r0,r25
	add	r0,r26
	lsr	#17,r24
	lsr	#17,r25
	lsr	#17,r26
	asl	#16,r24,r8
	or	r25,r8
	asl	#16,r26,r9
{	st_v	v2,(r28)
	add	#16,r28
}
	mv_s	#0,r24
	mv_s	#0,r25
	mv_s	#0,r26
{	st_v	v6,(r28)
	sub	#48,r28
}
	jsr	_PCMVoiceMod
	mv_s	#0,r0
	mv_s	r28,r2
VoiceModReturn:
	pop	v7,rz
	pop	v6
	pop	v5
	pop	v4
	rts	nop
_PCMVoiceOn:
	push	v4
	push	v5
	push	v6
	push	v7,rz
	sub_sv	v5,v5
	sub_sv	v6,v6
	mv_s	r0,r16
	mv_s	r2,r17
	mv_s	r1,r20
	mv_s	r4,r24
	mv_s	r5,r25
	mv_s	#-1,r1
	sub_sv	v1,v1
	bra	WriteToVoice,nop
_PCMVoiceOff:
	push	v4
	push	v5
	push	v6
	push	v7,rz
	jsr	_PCMVoiceMod
	mv_s	r0,r1
	mv_s	#1,r0
	pop	v7,rz
	pop	v6
	pop	v5
	pop	v4
	rts	nop
_PCMSetVolume:
	push	v4
	push	v5
	push	v6
	push	v7,rz
{	jsr	_PCMVoiceMod
	lsr	#18,r1,r2
}
{	mv_s	r0,r1
	asl	#16,r2
}
	mv_s	#2,r0
	pop	v7,rz
	pop	v6
	pop	v5
	pop	v4
	rts	nop
_PCMSetPitch:
	push	v4
	push	v5
	push	v6
	push	v7,rz
{	jsr	_PCMVoiceMod
	mv_s	r1,r2
}
	mv_s	r0,r1
	mv_s	#3,r0
	pop	v7,rz
	pop	v6
	pop	v5
	pop	v4
	rts	nop
_PCMSetPanLR:
	push	v4
	push	v5
	push	v6
	push	v7,rz
	sat	#31,r1,r1
	add	#$40000000,r1,r1
{	jsr	_PCMVoiceMod
	lsr	#17,r1,r2
}
{	mv_s	r0,r1
	asl	#16,r2
}
	mv_s	#4,r0
	pop	v7,rz
	pop	v6
	pop	v5
	pop	v4
	rts	nop
_PCMSetPanFB:
	push	v4
	push	v5
	push	v6
	push	v7,rz
	sat	#31,r1,r1
	add	#$40000000,r1,r1
{	jsr	_PCMVoiceMod
	lsr	#17,r1,r2
}
	mv_s	r0,r1
	mv_s	#5,r0
	pop	v7,rz
	pop	v6
	pop	v5
	pop	v4
	rts	nop
_PCMSetPanUD:
	push	v4
	push	v5
	push	v6
	push	v7,rz
	sat	#31,r1,r1
	add	#$40000000,r1,r1
{	jsr	_PCMVoiceMod
	lsr	#17,r1,r2
}
{	mv_s	r0,r1
	asl	#16,r2
}
	mv_s	#6,r0
	pop	v7,rz
	pop	v6
	pop	v5
	pop	v4
	rts	nop
_PCMGetUsedVoices:
	mv_s	#_PCMField,r0
	rts
	ld_s	(r0),r0
	nop
