; scrconv.s: libm3dl's scrconv, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPR_mpeinfo
	.import	_RecipLUTData
	.import	__comm_send
	.export	_mdDrawConv

	.module	SCRCONV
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
iPrec = $1d
indexBits = 7
sizeofScalar = 2
	.module

	.segment	text

_mdDrawConv:
	push	v3
	ld_s	_MPR_mpeinfo,r7
	copy	r1,r11
{	ld_w	(r0),r2
	add	#32,r0,r3
}
	add	#16,r0
{	ld_s	(r0),r8
	sub	#8,r0
}
{	ld_s	(r0),r13
	add	#4,r0
}
{	ld_s	(r0),r14
	add	r2,>>#13,r3
	subm	r12,r12,r12
}
	lsr	#16,r8
{	ld_s	(r3),r9
	add	#4,r3
}
{	ld_s	(r3),r10
	lsr	#16,r7,r6
}
	bits	#15,>>#0,r7
{	subm	r1,r1,r1
	sub	r6,r7
}
{	mv_s	r7,r0
	or	#$1a0000,r8,r8
}
{	mv_s	#_RecipLUTData-$100,r4
	msb	r0,r2
}
{	sub	#9,r2,r3
	subm	r1,r2,r1
}
	as	>>r3,r0,r3
	add	r3,r4
	ld_w	(r4),r3
	add	#29,r1
	mul	r3,r0,>>r2,r0
{	mv_s	r6,r4
	and	#$ffff,r14,r5
}
{	bra	eq,`L1_100,nop
	sub	r0,#$40000000,r0
}
	mul	r3,r0,>>#29,r0
	and	#$ffff0000,r14,r2
{	mv_s	r5,r14
	mul	r0,r5,>>r1,r5
}
	sub	#1,r7,r3
{	mul	r5,r3,>>#0,r3
	cmp	#0,r5
}
{	bra	ne,`L1_b4
	ld_s	rz,r15
}
	sub	r3,r14
	or	r2,r14
	mv_s	#1,r7
`L1_b4:
	mv_s	#__comm_send,r0
	jsr	(r0)
	mv_v	v2,v0
	nop
	mv_s	#__comm_send,r0
	jsr	(r0)
	mv_v	v3,v0
	sub	r3,r3
{	mv_s	#1,r1
	sub	#1,r7
}
{	bra	ne,`L1_b4
	st_s	r15,rz
	and	#$ffff,r14,r0
	addm	r1,r4,r4
}
{	and	#$ffff0000,r14,r14
	addm	r0,r13,r13
}
`L1_100:
{	addm	r0,r12,r12
	rts
	or	r5,r14
}
	pop	v3
	sub	r0,r0
