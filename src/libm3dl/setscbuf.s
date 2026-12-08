; setscbuf.s: libm3dl's setscbuf, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPR_mpeinfo
	.import	__comm_send
	.export	_mdActiveDrawContext

	.module	SETSCBUF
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

_mdActiveDrawContext:
{	push	v3
	add	#32,r0,r1
}
	ld_s	rz,r15
{	ld_w	(r0),r2
	add	#8,r0
}
{	ld_s	(r0),r10
	add	#4,r0
}
{	ld_s	(r0),r11
	add	#4,r0
}
{	add	r2,>>#13,r1
	ld_s	(r0),r12
}
{	ld_s	(r1),r13
	add	#4,r1
}
{	ld_s	(r1),r14
	and	#3,r12,r2
}
	lsr	#1,r2,r3
{	bits	#13,>>#16,r12
	mul	#4,r3,>>#0,r3
}
	or	r2,>>#-14,r12
	add	#$a0000,r12,r12
{	ld_s	_MPR_mpeinfo,r4
	add	#4,r0
}
	add	r3,r0
{	ld_s	(r0),r3
	and	#$ffff,r4,r9
}
	lsr	#16,r4
	or	r3,r14
`L1_56:
	mv_s	#__comm_send,r8
	jsr	(r8)
	mv_s	#1,r5
	mv_v	v3,v0
{	mv_s	#__comm_send,r8
	asl	#16,r11,r3
}
{	jsr	(r8)
	asl	#16,r10,r2
}
	and	#$ffff0000,r11,r1
	and	#$ffff0000,r10,r0
	add	#1,r4
	cmp	r4,r9
	bra	ne,`L1_56
	st_s	r15,rz
	rts
	pop	v3
	sub	r0,r0
