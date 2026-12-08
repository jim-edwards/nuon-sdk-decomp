; commisr.s: the comm bus interrupt handler that passes messages from the synth's MPE to SYNTHCommHandler
; Written from SDK release 2's object with tools/nuon-asmsrc.py.

	.import	_SYNTHCommHandler
	.import	_audiompe
	.export	_AUDIOCommRecvISR

	.segment	text

_AUDIOCommRecvISR:
	push	v2,rz
	mv_s	#_audiompe,r8
	ld_s	(r8),r8
	nop
	cmp	r8,r0
	bra	ne,notFromSynth,nop
	jsr	_SYNTHCommHandler,nop
	mv_s	#-1,r0
notFromSynth:
	pop	v2,rz
	nop
	rts
	nop
	nop
