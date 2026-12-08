; mprtmode.s: libm3dl's mprtmode, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	MPR_BackGroundAlpha
	.import	MPR_NextCommand
	.import	MPR_StartTab
	.import	_mprsprc_size
	.import	_mprsprc_start
	.import	_mprsprca_size
	.import	_mprsprca_start
	.import	_mprsprcs_size
	.import	_mprsprcs_start
	.import	_mprtri_size
	.import	_mprtri_start
	.import	_mprtria_size
	.import	_mprtria_start
	.import	_mprtris_size
	.import	_mprtris_start
	.export	MPR_TMODE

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
MPR_TMODE = $20300400
SetInStartTable = $2030045a

	.segment	mprtmode
	.origin	$20300400

	ld_v	(r28),v0
	nop
	st_s	r2,MPR_BackGroundAlpha
{	mv_s	#_mprsprca_start,r4
	cmp	#1,r1
}
{	mv_s	#_mprsprca_size,r5
	bra	eq,`L1_5a
}
	mv_s	#_mprtria_start,r6
	mv_s	#_mprtria_size,r7
{	mv_s	#_mprsprcs_start,r4
	cmp	#2,r1
}
{	mv_s	#_mprsprcs_size,r5
	bra	eq,`L1_5a
}
	mv_s	#_mprtris_start,r6
	mv_s	#_mprtris_size,r7
	mv_s	#_mprsprc_start,r4
	mv_s	#_mprsprc_size,r5
	mv_s	#_mprtri_start,r6
	mv_s	#_mprtri_size,r7
`L1_5a:
	st_s	#MPR_NextCommand,rz
	mv_s	#MPR_StartTab+$30,r0
{	st_s	r4,(r0)
	add	#4,r0
}
{	rts
	st_s	r5,(r0)
	add	#4,r0
}
{	st_s	r6,(r0)
	add	#4,r0
}
{	st_s	r7,(r0)
	add	#4,r0
}
