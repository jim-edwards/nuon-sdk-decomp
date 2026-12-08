; comm.s: the comm bus handler that notes which sprite MPEs have finished
; Written from SDK release 2's object with tools/nuon-asmsrc.py.

	.import	_MPEMask
	.export	_SPRCommHandler

	.segment	text

_SPRCommHandler:
	cmp	#3,r0
	rts	ge,nop
	cmp	#$baaababe,r4
	bra	ne,`L1_22,nop
	mv_s	#1,r4
	mv_s	#_MPEMask,r6
	ld_s	(r6),r5
	neg	r0
	ls	>>r0,r4,r4
	or	r4,r5
	st_s	r5,(r6)
`L1_22:
	rts
	nop
	mv_s	#-1,r0
