; mprscrbf.s: libm3dl's mprscrbf, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	MPR_CTags
	.import	MPR_NextCommand
	.import	MPR_sbDMAF
	.import	MPR_sbFlags
	.import	MPR_sbSDRAM
	.import	MPR_sbWINxw
	.export	MPR_SCRBF

LINEAR = 0
MOTION = $8000
PIXEL = $c000
READ = $2000
WRITE = 0
HORIZONTAL = 0
VERTICAL = $100
CONTIGUOUS = 0
BYTE_MODE = 1
ALTERNATE_LONG = 2
EVERY4TH_LONG = 4
EVERY8TH_LONG = 6
ALTERNATE_WORD = 3
EVERY4TH_WORD = 5
EVERY8TH_WORD = 7
TR_16B_ZONLY = 0
TR_4B = $10
TR_16B_NOZ = $20
TR_8B = $30
TR_32B_NOZ = $40
TR_16B_WITHZ = $50
TR_32B_WITHZ = $60
TR_32B_ZONLY = $70
CV_32B_16B = $80
TR_16B3C_WITHZ = $90
TR_16B3B_WITHZ = $a0
TR_16B3A_WITHZ = $b0
TR_16B3_ZONLY = $c0
TR_16B2B_WITHZ = $d0
TR_16B2A_WITHZ = $e0
TR_16B2_ZONLY = $f0
WR_Z = 0
NW_Z = $e
WR_ZEQ = $a
WR_ZNE = 4
WR_ZLO = $c
WR_ZLE = 8
WR_ZGR = 6
WR_ZGE = 2
CLUSTER = $800
DUP = $4000000
DIRECT = $8000000
REMOTE = $10000000
CHAIN = $20000000
BATCH = $40000000
LAST = $40000000
PLAST = $80000000
PIX_MPEG = 0
PIX_4B = 1
PIX_16B = 2
PIX_8B = 3
PIX_32B = 4
PIX_16B_WITHZ = 5
PIX_32B_WITHZ = 6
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
mprmainbase = $20300400
mprouterbase = $20300d00
mprinnerbase = $20300da8
obusmax = $20
mbusmax = $40
pbufstart = $20100200
pbuflen = $10
pbufwrap = $201002ff
subres = 4
subtype = $17
pixbuflen = $80
precdepthz = $13
preciz = $1f
precuviz = $fffffffd
indexbits = 7
sizeofscalar = 2
iprec = $1d
MPR_SCRBF = $20300400

	.segment	mprscrbf
	.origin	$20300400

	ld_v	(r28),v0
	nop
{	st_s	r1,MPR_sbSDRAM
	and	#$ff00,r0,r4
}
{	mv_s	r2,r1
	bits	#3,>>#4,r2
}
{	st_s	#MPR_NextCommand,rz
	cmp	#6,r2
}
{	bra	eq,`L1_50,nop
	mv_s	#54,r5
	cmp	#4,r2
}
{	bra	eq,`L1_50,nop
	mv_s	#36,r5
	cmp	#8,r2
}
{	bra	eq,`L1_50,nop
	cmp	#2,r2
}
{	bra	ne,`L1_50,nop
	mv_s	#37,r5
}
	.dc.w	$94a4,$a601,$8800,$0005,$1801
	; {	mv_s	#36,r5
	; eor	#160,r1
`L1_50:
	btst	#8,r4
{	bra	ne,`L1_60
	or	r5,r4
}
	and	#15,r5,r5
	asl	#20,r5
	or	#1,<>#4,r5
`L1_60:
	st_s	r5,xyctl
	st_s	r4,MPR_sbFlags
	ld_v	(r29),v1
	st_s	r1,MPR_sbDMAF
{	addm	r6,r7,r7
	rts
	add	r4,r5
}
{	st_sv	v1,MPR_sbWINxw
	sub_sv	v2,v2
}
	st_v	v2,MPR_CTags
