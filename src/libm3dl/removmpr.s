; removmpr.s: libm3dl's removmpr, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPR_mpeinfo
	.import	__comm_recv
	.import	__comm_send
	.export	__mdRemoveMPRChain

	.module	REMOVMPR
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

__mdRemoveMPRChain:
	mv_s	#__comm_send,r9
{	ld_s	_MPR_mpeinfo,r1
	sub	r2,r2
}
	ld_s	configa,r3
{	ld_s	rz,r11
	lsr	#16,r1,r4
}
	bits	#15,>>#0,r1
{	jsr	(r9)
	mv_s	#$10000,r0
	sub	#1,r1
}
{	mv_s	#0,r5
	copy	r1,r10
}
{	bits	#7,>>#8,r3
	mv_s	#__comm_recv,r9
}
`L1_3a:
	jsr	(r9),nop
	cmp	r4,r10
{	bra	ne,`L1_3a,nop
	cmp	#$53594e43,r0
}
	bra	ne,`L1_3a
	jmp	(r11)
	nop
	nop
