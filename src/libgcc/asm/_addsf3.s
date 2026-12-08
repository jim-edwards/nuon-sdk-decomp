; _addsf3.s: VM Labs' libgcc float addition (__addsf3).

	.export	___addsf3

	.segment	text

___addsf3:
	cmp	#0,r0
	bra	eq,out1,nop
	cmp	#0,r1
	bra	eq,out2,nop
	mv_s	r0,r2
	mv_s	r1,r3
	bits	#7,>>#23,r2
	bits	#7,>>#23,r3
	add	#25,r2,r6
	cmp	r6,r3
	bra	gt,out1
	add	#25,r3,r6
	cmp	r6,r2
	bra	gt,out2
	mv_s	r0,r4
	mv_s	r1,r5
	bits	#22,>>#0,r4
	bits	#22,>>#0,r5
	or	#1,<>#9,r4
	or	#1,<>#9,r5
	asl	#6,r4
	asl	#6,r5
	btst	#31,r0
	bra	eq,`L1_50,nop
	neg	r4
`L1_50:
	btst	#31,r1
	bra	eq,`L1_58,nop
	neg	r5
`L1_58:
	cmp	r2,r3
	bra	ge,`L1_6c,nop
	sub	r3,r2,r6
	as	>>r6,r5,r5
	bra	`L1_76,nop
`L1_6c:
	sub	r2,r3,r6
	as	>>r6,r4,r4
	mv_s	r3,r2
`L1_76:
	mv_s	#0,r0
	add	r5,r4
	bra	pl,`L1_86,nop
	neg	r4
	or	#1,<>#1,r0
	bra	`L1_8a
`L1_86:
	bra	eq,outzero,nop
`L1_8a:
	msb	r4,r6
	sub	#30,r6
	as	>>r6,r4,r4
	add	r6,r2
	btst	#6,r4
	bra	eq,`L1_a0
	add	#31,r4
	nop
	add	#1,r4
`L1_a0:
	btst	#30,r4
	bra	eq,`L1_aa,nop
	asr	#1,r4
	add	#1,r2
`L1_aa:
	bits	#22,>>#6,r4
	asl	#23,r2
	or	r2,r4
	bra	eq,`L1_bc,nop
	rts
	or	r4,r0
	nop
`L1_bc:
	rts
	mv_s	r4,r0
	nop
out1:
	rts
	mv_s	r1,r0
	nop
out2:
	rts
	nop
	nop
outzero:
	rts
	mv_s	#0,r0
	nop
