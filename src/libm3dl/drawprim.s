; drawprim.s: libm3dl's drawprim, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPR_mpeinfo
	.import	__comm_send
	.export	_mdDrawPrim
	.export	_mdDrawImage
	.export	_mdDrawTile
	.export	_mdDrawSprite
	.export	_mdDrawPoly

	.module	DRAWPRIM
sbGRBb = 8
sb32Mb = 9
sbILCb = $a
scDPQb = $d
sbODDb = $e
sbZFb = $f
WaitMPR = $19
PCBIT = 0
PCDEF = 1
BLBIT = 1
BLDEF = 2
UVBIT = 2
UVDEF = 4
ZBIT = 3
ZDEF = 8
BTRABIT = 3
BTRADEF = $18
RGBBIT = 4
RGBDEF = $10
ABIT = 5
ADEF = $20
DBIT = 6
DDEF = $40
EXTRASHF = 3
BMYCCBIT = 3
BMBTRBIT = 5
BDLEN = 1
BDTP = 0
BDTYPE = 1
BDFLAG = 0
BDDEF = $10000
SBLEN = 2
SBTP = 1
SBTYPE = $a
SBFLAG = 0
SBDEF = $a0000
SDLEN = 1
SDTP = 2
SDTYPE = $11
SDFLAG = 0
SDDEF = $110000
SCLEN = 2
SCTP = 3
SCTYPE = $1a
SCFLAG = 0
SCDEF = $1a0000
ECLEN = 1
ECTP = 4
ECTYPE = $21
ECFLAG = 0
ECDEF = $210000
TLLEN = 2
TLTP = 5
TLTYPE = $2a
TLDEF = $2a
SPLEN = 2
SPTP = 6
SPTYPE = $32
SPDEF = $32
TRLEN = 3
TRTP = 7
TRTYPE = $3b
TRDEF = $3b
QDLEN = 4
QDTP = 7
QDTYPE = $3c
QDDEF = $3c
TMLEN = 1
TMTP = 8
TMTYPE = $41
TMFLAG = 0
TMDEF = $410000
DILEN = 2
DITP = 9
DITYPE = $4a
DIFLAG = 0
DIDEF = $4a0000
	.module

	.segment	text

_mdDrawPrim:
{	ld_s	(r0),r0
	add	#4,r0,r1
}
	add	#48,r1,r2
	and	#7,r0,r10
	cmp	#2,r10
{	bra	eq,`L1_2e,nop
	btst	#9,r0
}
	bra	eq,_mdDrawPoly
	add	#16,r2,r3
{	bra	_mdDrawPoly
	add	#4,r3,r4
}
	ld_s	(r3),r3
	nop
`L1_2e:
	bra	eq,_mdDrawTile
	add	#16,r1,r2
	add	#4,r2,r3
	bra	_mdDrawSprite
	ld_s	(r3),r3
	add	#8,r2,r4
_mdDrawImage:
	push	v4
{	push	v3
	copy	r4,r11
}
{	mv_v	v0,v3
	sub	r8,r8
}
{	ld_sv	_MPR_mpeinfo,v1
	add	#4,r8
}
{	ld_s	(r13),r0
	add	r8,r13
}
{	ld_s	(r13),r2
	addm	r8,r13,r13
}
{	ld_s	(r13),r1
	addm	r8,r13,r13
	sat	#16,r0,r0
}
{	ld_s	(r13),r3
	subm	r4,r5,r13
	sat	#16,r2,r2
}
{	mul	#1,r13,>>#16,r13
	bits	#15,>>#0,r2
}
	or	r0,>>#-16,r2

	.module	DRAWPRIM
SendImage:
	add	#$10000,r6,r6
	cmp	r5,r6
{	bra	lt,`L1_a0
	mv_s	#__comm_send,r9
}
{	ld_s	rz,r10
	and	#$ffff,r13,r0
}
	or	r12,>>#-16,r0
	mv_s	r4,r6
`L1_a0:
{	jsr	(r9)
	mv_v	v0,v4
}
	st_sv	v1,_MPR_mpeinfo
{	mv_s	#6,r5
	lsr	#16,r6,r4
}
	btst	#9,r12
{	bra	eq,`L1_d2,nop
	ftst	#7,<>#-11,r12
}
{	ld_s	(r11),r2
	addm	r8,r11,r11
	copy	r15,r0
}
{	ld_s	(r11),r3
	subm	r8,r11,r11
	ftst	#7,<>#-11,r12
}
`L1_d2:
	bra	eq,`L1_d8,nop
	ld_s	(r14),r1
`L1_d8:
	jsr	(r9)
	add	#256,r13
	nop
	and	#255,r13,r0
	cmp	r13,>>#8,r0
{	bra	ne,SendImage
	mv_v	v4,v0
}
	ld_sv	_MPR_mpeinfo,v1
	st_s	r10,rz
{	rts
	pop	v3
}
	pop	v4
	sub	r0,r0
_mdDrawTile:
	and	#-2,<>#-2,r0
_mdDrawSprite:
{	push	v3
	copy	r4,r11
}
{	mv_v	v0,v3
	sub	r8,r8
}
{	ld_sv	_MPR_mpeinfo,v1
	add	#4,r8
}
{	ld_s	(r13),r0
	add	r8,r13
}
{	ld_s	(r13),r2
	addm	r8,r13,r13
	add	#$10000,r6,r6
}
{	ld_s	(r13),r1
	addm	r8,r13,r13
	sat	#16,r0,r0
}
{	ld_s	(r13),r3
	addm	r8,r13,r13
	sat	#16,r2,r2
}
	cmp	r5,r6
{	mv_s	#__comm_send,r9
	bra	lt,`L1_15a
	bits	#15,>>#0,r2
}
{	ld_s	rz,r10
	or	r0,>>#-16,r2
}
	asl	#16,r12,r0
	mv_s	r4,r6
`L1_15a:
	jsr	(r9)
	st_sv	v1,_MPR_mpeinfo
{	mv_s	#6,r5
	lsr	#16,r6,r4
}
	btst	#9,r12
{	bra	eq,`L1_186,nop
	ftst	#7,<>#-11,r12
}
{	ld_s	(r11),r2
	addm	r8,r11,r11
	copy	r15,r0
}
{	ld_s	(r11),r3
	ftst	#7,<>#-11,r12
}
`L1_186:
	bra	eq,`L1_18c,nop
	ld_s	(r14),r1
`L1_18c:
	jsr	(r9),nop
{	jmp	(r10)
	st_s	r10,rz
}
	pop	v3
	sub	r0,r0
_mdDrawPoly:
{	push	v3
	copy	r4,r11
}
{	mv_v	v0,v3
	sub	r8,r8
}
{	ld_s	rz,r10
	add	#4,r8
}
{	ld_s	(r13),r2
	addm	r8,r13,r13
	btst	#9,r12
}
{	bra	eq,`L1_1ca
	ld_s	(r13),r1
	add	r8,r13
}
{	ld_s	(r13),r0
	addm	r8,r13,r13
	sat	#16,r2,r2
}
	ftst	#7,<>#-11,r12
{	ld_s	(r11),r3
	addm	r8,r11,r11
}
`L1_1ca:
{	bra	eq,`L1_1dc
	sat	#16,r1,r1
}
	bits	#15,>>#0,r1
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_1dc:
	msb	r0,r9
{	mv_s	#-1,r7
	sub	#15,r9
}
{	bra	le,`L1_204
	ls	>>r9,r0,r8
	mul	r7,r9,>>#-11,r9
	ld_sv	_MPR_mpeinfo,v1
}
	bits	#10,>>#3,r8
	bits	#15,>>#0,r9
	or	r9,r8,r0
`L1_204:
	add	#$10000,r6,r6
	cmp	r5,r6
	bra	lt,`L1_21a
	or	r12,>>#-16,r0
	mv_s	#__comm_send,r9
	mv_s	r4,r6
`L1_21a:
{	mv_s	#4,r8
	jsr	(r9)
}
	st_sv	v1,_MPR_mpeinfo
{	mv_s	#7,r5
	lsr	#16,r6,r4
}
NextPacket:
{	ld_s	(r13),r2
	addm	r8,r13,r13
	btst	#9,r12
}
{	bra	eq,`L1_254
	ld_s	(r13),r1
	add	r8,r13
}
{	ld_s	(r13),r0
	addm	r8,r13,r13
	sat	#16,r2,r2
}
	ftst	#7,<>#-11,r12
{	ld_s	(r11),r3
	addm	r8,r11,r11
}
`L1_254:
{	bra	eq,`L1_268
	sat	#16,r1,r1
}
	bits	#15,>>#0,r1
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_268:
	msb	r0,r9
{	mv_s	#-1,r7
	sub	#15,r9
}
{	bra	le,`L1_296
	ls	>>r9,r0,r8
	mul	r7,r9,>>#-11,r9
}
{	mv_s	#__comm_send,r6
	bits	#10,>>#3,r8
}
{	bits	#15,>>#0,r9
	addm	r7,r12,r12
}
	or	r9,r8,r0
`L1_296:
	jsr	(r6)
	or	r15,>>#-16,r0
	mv_s	#4,r8
{	st_s	r10,rz
	ftst	#6,r12
}
	bra	ne,NextPacket
	lsr	#16,r15
	rts
	pop	v3
	sub	r0,r0
