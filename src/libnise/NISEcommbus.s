; NISEcommbus.s: NISE's comm bus receive hook. A packet from the audio MPE
; whose comm info has $a in bits 4-7 goes to NISECommRecvISRCore; the hook
; returns -1 when it took the packet, and leaves anything else (r0 = sender,
; r1 = comm info) to the next handler.

	.import	_NISEaudioMPE
	.import	_NISECommRecvISRCore
	.export	_NISECommRecvISR

	.segment	text

_NISECommRecvISR:
	and	#$f0,r1,r2
	cmp	#$a0,r2
	rts	ne,nop
	mv_s	#_NISEaudioMPE,r2
	ld_s	(r2),r2
	nop
	cmp	r2,r0
	rts	ne,nop
	push	v7,rz
	jsr	_NISECommRecvISRCore,nop
	pop	v7,rz
	nop
	rts
	mv_s	#-1,r0
	nop
