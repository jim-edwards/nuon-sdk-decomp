; mprtria.s: libm3dl's mprtria, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	MPEAD1
	.import	MPEAD2
	.import	MPR_BackGroundAlpha
	.import	MPR_DGRBA
	.import	MPR_DL1_LX
	.import	MPR_DL1_P
	.import	MPR_DL1_RX
	.import	MPR_DL2_LX
	.import	MPR_DL2_P
	.import	MPR_DL2_RX
	.import	MPR_DLGRBA
	.import	MPR_DLUVZ
	.import	MPR_DUVZ
	.import	MPR_DX_P
	.import	MPR_Dump
	.import	MPR_FetchBitmapandClut
	.import	MPR_FetchBmInfo
	.import	MPR_FetchInnerCode
	.import	MPR_FetchTexInfo
	.import	MPR_G0
	.import	MPR_G1
	.import	MPR_G2
	.import	MPR_GRB32Ycc
	.import	MPR_HGH1
	.import	MPR_HGH2
	.import	MPR_INTable
	.import	MPR_L1_LX
	.import	MPR_L1_P
	.import	MPR_L1_RX
	.import	MPR_L2_LX
	.import	MPR_L2_P
	.import	MPR_L2_RX
	.import	MPR_LGRBA
	.import	MPR_LUVZ
	.import	MPR_LongSide
	.import	MPR_MDMA1
	.import	MPR_MDMA2
	.import	MPR_NextCommand
	.import	MPR_P0
	.import	MPR_P1
	.import	MPR_P3
	.import	MPR_PIXtemp
	.import	MPR_PMXWXTPBF
	.import	MPR_PixBuf1
	.import	MPR_PixBufeor
	.import	MPR_PolyType
	.import	MPR_QuadFlag
	.import	MPR_Recip
	.import	MPR_Return
	.import	MPR_TexInfoC
	.import	MPR_U0
	.import	MPR_U1
	.import	MPR_V0
	.import	MPR_V1
	.import	MPR_WXCLXHYCTY
	.import	MPR_Waitallbuses
	.import	MPR_X0
	.import	MPR_X1
	.import	MPR_Y0
	.import	MPR_Y1
	.import	MPR_YStart
	.import	MPR_Z0
	.import	MPR_sbDMAF
	.import	MPR_sbFlags
	.import	MPR_sbSDRAM
	.import	MPR_sbWINxw
	.import	MPR_sbWINyh
	.import	SDRAM1
	.import	SDRAM2
	.import	XPLEN1
	.import	XPLEN2
	.export	MPR_TRIA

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
MPR_TRIA = $20300400
TR_NoQuad = $20300484
TR_NoTexture = $20300528
TR_invZandUVmipmap = $20300546
TRnopc = $203005aa
TR_ColorYCC = $203005c8
TR_DecDone = $203005fc
TR_Setup = $203005fc
TR_Longsideisright = $20300674
TR_Longsideisleft = $203006c6
TR_sidesdone = $20300710
TR_NoTexMode = $20300760
TR_OutLongsideisleft = $203007d6
TR_OutLongsideisright = $203007e0
TR_OuterStart = $203007f8
TR_OuterLp = $2030080a
TR_LeftClipDone = $20300840
TR_RightClipDone = $2030084e
TRIScanLoop = $20300896
TRICacheWidok = $203008b2
TRIDMAa2 = $203008b2
TRIWriteDMA = $203008d6
TR_NextScan = $2030091c
TR_Outerdone = $20300960
TR_LeftClip = $2030096a
TR_RightClip = $2030097c
SPRTranslucent = $20300986
SPRTranslucencyDone = $20300a7a
TR_AllDone = $20300a9a
TR_DecodePacket = $20300ac8
TR_TriArea = $20300b56
TR_TrTriCalc = $20300b82
TR_SortVertices = $20300b94
TRsortnoswap1 = $20300bc4
TRsortnoswap2 = $20300bda
TR_SwapV1andV2 = $20300bf2
TR_SwapIt = $20300bf8
TR_CalcGradient = $20300c2c
TR_GrCalcLp = $20300c38
TR_GrCalcLp2 = $20300c7e
TR_CalcEdgeStepper = $20300c9e
TR_EStopok = $20300cf4

	.segment	mprtria
	.origin	$20300400

{	ld_v	(r28),v2
	jsr	`L1_6c8
	sub	r12,r12
}
{	ld_sv	MPR_sbWINxw,v5
	add	#MPR_P0,r12,r12
}
	lsr	#16,r8,r24
{	jsr	`L1_6c8
	ld_v	(r29),v2
	copy	r24,r25
}
{	st_s	#0,acshift
	sub	r0,r0
}
{	st_s	r0,MPR_QuadFlag
	lsr	#16,r8,r26
}
{	jsr	`L1_6c8
	ld_v	(r30),v2
}
	bits	#2,>>#0,r25
	lsr	#16,r8,r27
{	mv_s	#1,r0
	cmp	#4,r25
}
{	bra	ne,`L1_84
	sub	r23,r23
}
{	jsr	`L1_6c8
	ld_v	(r31),v2
}
{	or	r27,>>#-16,r26
	subm	r27,r27,r27
}
	st_s	r0,MPR_QuadFlag
{	jsr	`L1_756
	mv_s	#32,r1
}
	mv_s	#MPR_X1,r16
	mv_s	#MPR_Y1,r20
{	jsr	`L1_756
	mv_s	#MPR_U1,r16
}
	copy	r0,r23
	mv_s	#MPR_V1,r20
	copy	r0,r27
`L1_84:
{	ld_s	MPR_sbFlags,r29
	btst	#9,r24
}
	bra	eq,`L1_128
	jsr	MPR_FetchTexInfo
	mv_s	r24,r28
	mv_s	r26,r0
{	mv_s	#32,r1
	jsr	`L1_756
}
	mv_s	#MPR_X0,r16
	mv_s	#MPR_Y0,r20
	ld_s	MPR_TexInfoC,r11
{	ld_s	MPR_TexInfoC+4,r24
	sub	r0,r23
}
{	jmp	eq,MPR_NextCommand,nop
	abs	r23
}
	jsr	`L1_756
	mv_s	#MPR_U0,r16
	mv_s	#MPR_V0,r20
{	mv_s	r11,r8
	copy	r11,r9
}
{	mv_s	r11,r10
	bits	#7,>>#8,r8
}
{	bits	#7,>>#0,r9
	subm	r0,r27,r27
}
{	jsr	MPR_Recip
	mul	r8,r9,>>acshift,r13
	abs	r27
}
{	mv_s	#3,r1
	bits	#7,>>#24,r10
}
{	mul	r13,r27,>>acshift,r27
	mv_s	r23,r0
	bits	#7,>>#16,r11
}
	or	r10,>>#-16,r28
	mul	r0,r27,>>r1,r27
	nop
	add	#1,r27
	msb	r27,r22
	lsr	#1,r22
	cmp	r22,r11
	bra	gt,`L1_112
	asl	#18,r8
	asl	#18,r9
	sub	#1,r11,r22
`L1_112:
{	as	>>r22,r8,r8
	jsr	MPR_FetchBmInfo
}
{	as	>>r22,r9,r9
	mv_s	r24,r0
}
	add	r22,>>#-3,r0
	jsr	MPR_FetchBitmapandClut
`L1_128:
{	st_s	r25,rc0
	lsr	#16,r8,r0
}
{	lsr	#16,r9,r1
	mv_s	#MPR_Z0,r12
}
{	st_s	r28,MPR_PolyType
	btst	#15,r29
}
{	bra	ne,`L1_146,nop
	mv_s	#-1,r31
}
	mv_s	#0,r31
`L1_146:
{	ld_s	(r12),r0
	jsr	MPR_Recip
	sub	#4,r12
}
{	sub	#8,r12,r6
	addr	#0,rx
	dec	rc0
}
{	mv_s	#19,r1
	add	#4,r6,r7
}
	ld_s	(r6),r4
{	ld_s	(r7),r5
	sub	#31,r1
}
{	mul	r8,r4,>>#16,r4
	ls	>>r1,r0,r0
}
{	mul	r9,r5,>>#16,r5
	st_s	r0,(r12)
	add	#4,r12
}
{	mv_s	#$8000,r1
	cmp	#0,r4
}
{	bra	ne,`L1_182,nop
	cmp	#0,r5
}
	mv_s	r1,r4
`L1_182:
{	bra	ne,`L1_18a,nop
	cmp	r8,r4
}
	mv_s	r1,r5
`L1_18a:
{	bra	ne,`L1_194,nop
	cmp	r9,r5
}
	subm	r1,r4,r4
`L1_194:
{	bra	ne,`L1_19e,nop
	btst	#7,r28
}
	subm	r1,r5,r5
`L1_19e:
	bra	eq,`L1_1aa,nop
	mul	r0,r4,>>#28,r4
	mul	r0,r5,>>#28,r5
`L1_1aa:
{	st_s	r4,(r6)
	bra	c0ne,`L1_146
	btst	#9,r28
}
{	bra	ne,`L1_1fc
	st_s	r5,(r7)
	eor	r31,r0
}
{	st_s	r0,(r12)
	add	#32,r12
}
	btst	#8,r29
	bra	ne,`L1_1fc
	st_s	r25,rc0
	mv_s	#MPR_G0,r12
`L1_1c8:
	ld_sv	(r12),v4
	ld_sv	MPR_GRB32Ycc,v1
{	subm	r19,r19,r19
	copy	r19,r3
}
{	ld_sv	MPR_GRB32Ycc+8,v2
	or	#1,<>#2,r19
}
{	dotp	v1,v4,>>#30,r0
	ld_sv	MPR_GRB32Ycc+$10,v1
}
{	dotp	v2,v4,>>#30,r1
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_1c8
	dotp	v1,v4,>>#30,r2
}
{	mv_s	r12,r13
	add	#32,r12
}
	st_sv	v0,(r13)
`L1_1fc:
{	jsr	`L1_756
	mv_s	#32,r1
}
	mv_s	#MPR_X0,r16
	mv_s	#MPR_Y0,r20
{	ld_s	MPR_sbDMAF,r30
	jsr	lt,`L1_7f2
}
{	ld_s	MPR_sbFlags,r29
	bra	eq,`L1_69a,nop
}
	abs	r0
{	mv_s	#MPR_Y0,r24
	jsr	`L1_794
}
	ld_sv	MPR_sbWINxw,v4
	nop
{	mv_s	r11,r19
	cmp	r8,r19
}
{	bra	le,`L1_69a
	cmp	r10,r18
}
{	bra	ge,`L1_69a,nop
	mv_v	v6,v5
}
{	mv_s	#MPR_X0,r24
	jsr	`L1_794,nop
}
	cmp	r8,r17
{	bra	le,`L1_69a
	cmp	r10,r16
}
{	bra	ge,`L1_69a
	ld_s	MPR_sbWINyh,r5
}
	ld_s	MPR_sbWINxw,r4
{	st_s	r5,xyrange
	copy	r0,r31
}
{	st_s	r4,uvrange
	btst	#0,r19
}
{	bra	eq,`L1_2c6,nop
	st_s	r19,MPR_LongSide
}
{	jsr	`L1_89e
	sub	r15,r15
}
{	mv_s	#MPR_L1_LX,r19
	copy	r20,r16
}
{	mv_s	#MPR_DL1_LX,r18
	copy	r21,r17
}
{	st_s	r0,MPR_HGH1
	jsr	`L1_89e
	sub	r15,r15
}
{	mv_s	#MPR_DL2_LX,r18
	copy	r21,r16
}
{	mv_s	#MPR_L2_LX,r19
	copy	r22,r17
}
	st_s	r0,MPR_HGH2
	mv_s	#1,r15
{	bra	`L1_89e
	st_s	#$20300710,rz
}
{	mv_s	#MPR_DL1_RX,r18
	copy	r20,r16
}
{	mv_s	#MPR_L1_RX,r19
	copy	r22,r17
}
`L1_2c6:
{	jsr	`L1_89e
	mv_s	#1,r15
}
{	mv_s	#MPR_DL1_RX,r18
	copy	r20,r16
}
{	mv_s	#MPR_L1_RX,r19
	copy	r21,r17
}
	st_s	r0,MPR_HGH1
{	jsr	`L1_89e
	mv_s	#1,r15
}
{	mv_s	#MPR_DL2_RX,r18
	copy	r21,r16
}
{	mv_s	#MPR_L2_RX,r19
	copy	r22,r17
}
{	st_s	r0,MPR_HGH2
	jsr	`L1_89e
	sub	r15,r15
}
{	mv_s	#MPR_L1_LX,r19
	copy	r20,r16
}
{	mv_s	#MPR_DL1_LX,r18
	copy	r22,r17
}
`L1_310:
	range	ry
	jsr	modlt,MPR_Recip
{	bra	`L1_69a
	st_s	r0,MPR_YStart
	copy	r31,r0
}
	mv_s	#16,r1
	jsr	`L1_82c
{	mv_s	#MPR_DX_P,r19
	copy	r1,r5
}
{	mv_s	#MPR_Y0,r20
	copy	r0,r4
}
{	ld_s	MPR_TexInfoC,r4
	lsr	#4,r28,r3
}
	and	#952,r3,r3
	btst	#9,r28
{	bra	eq,`L1_360
	mv_s	r4,r5
	bits	#0,>>#29,r4
}
	bits	#1,>>#23,r5
{	or	#1,<>#0,r5
	mv_s	r29,r2
}
	or	r5,r3
	or	r4,>>#-6,r3
`L1_360:
{	mv_s	#$800000,r8
	jsr	MPR_FetchInnerCode
	bits	#3,>>#4,r2
}
{	mv_s	#MPR_INTable,r0
	ls	>>r2,r8,r8
}
{	mv_s	#MPR_PixBuf1,r10
	add	r3,>>#-3,r0
}
	jsr	MPR_Waitallbuses
	ld_s	MPR_sbSDRAM,r7
	nop
	ld_s	MPR_HGH1,r0
{	st_s	r30,MPR_MDMA1
	or	#$200e,r30,r30
}
	st_s	r0,rc1
{	jsr	c1ne,`L1_3f8
	st_s	r7,SDRAM1
}
	st_s	r7,SDRAM2
	st_s	r30,MPR_MDMA2
	ld_s	MPR_HGH2,r0
	ld_s	MPR_LongSide,r1
	st_s	r0,rc1
	st_s	#$20300a9a,rz
{	rts	c1eq,nop
	ld_v	MPR_L2_P,v4
	btst	#0,r1
}
{	bra	ne,`L1_3e0
	ld_v	MPR_L2_P+$10,v5
}
	ld_v	MPR_DL2_P,v6
	ld_v	MPR_DL2_P+$10,v7
	bra	`L1_3f8
	st_s	r23,MPR_L1_RX
	st_s	r31,MPR_DL1_RX
`L1_3e0:
	ld_s	MPR_L1_RX,r23
	ld_s	MPR_DL1_RX,r31
	st_v	v4,MPR_L1_P
	st_v	v5,MPR_L1_P+$10
	st_v	v6,MPR_DL1_P
	st_v	v7,MPR_DL1_P+$10
`L1_3f8:
	ld_v	MPR_L1_P+$10,v0
	ld_v	MPR_LUVZ,v7
	ld_s	rz,r4
	ld_sv	MPR_LGRBA,v6
	st_s	r4,MPR_Return
`L1_40a:
{	st_s	#16,acshift
	add	#$ffff,r2,r13
}
	and	#$ffff0000,r13,r13
{	mvr	r13,ru
	add	#$ffff,r3,r9
}
{	ld_v	MPR_DUVZ,v5
	and	#$ffff0000,r9,r9
	range	ru
}
{	bra	modlt,`L1_56a,nop
	mvr	r9,rv
	sub	r2,r13,r0
}
`L1_440:
{	mul	r0,r20,>>acshift,r4
	range	rv
}
{	bra	modge,`L1_57c,nop
	mul	r0,r21,>>acshift,r5
}
`L1_44e:
{	mul	r0,r22,>>acshift,r6
	ld_sv	MPR_DGRBA,v4
	sub	r13,r9
}
{	bra	le,`L1_51c,nop
	mul	r0,r23,>>acshift,r7
	add	r4,r28
}
{	mv_s	#$10000,r14
	mul	r0,r16,>>acshift,r4
	add	r5,r29
}
{	ld_s	ry,r15
	mul	r0,r17,>>acshift,r5
	add	r6,r30
}
{	mvr	r28,ru
	mul	r0,r18,>>acshift,r6
	add	r7,r31
}
{	mvr	r29,rv
	mul	r0,r19,>>acshift,r7
	add	r4,r24
}
	add	r5,r25
{	addm	r7,r27,r27
	add	r6,r26
}
{	st_s	#0,acshift
	cmp	#0,r9
}
`L1_496:
{	bra	le,`L1_51c
	ld_sv	MPR_DGRBA,v4
	cmp	r9,r8
}
{	bra	ge,`L1_4b2
	ld_s	mdmactl,r0
}
	st_s	r10,xybase
{	mv_s	r9,r12
	ftst	#14,r0
}
	mv_s	r8,r12
`L1_4b2:
{	bra	ne,`L1_4b2
	ld_s	mdmactl,r0
	mvr	#0,rx
}
{	jsr	$20300da8
	st_v	v3,MPR_WXCLXHYCTY
	lsr	#16,r12,r1
}
{	st_s	r1,rc0
	ftst	#14,r0
}
	st_v	v2,MPR_PMXWXTPBF
`L1_4d6:
	ld_s	mdmactl,r2
{	ld_v	MPR_WXCLXHYCTY,v3
	cmp	#0,r1
}
{	jsr	ne,`L1_586
	ld_v	MPR_PMXWXTPBF,v2
	btst	#4,r2
}
{	bra	ne,`L1_4d6,nop
	addm	r12,r0,r3
	cmp	#0,r12
}
{	bra	eq,`L1_496,nop
	addm	r0,r13,r13
	sub	r3,r9
}
{	bra	gt,`L1_496
	st_sv	v3,XPLEN1
	addm	r12,r13,r13
}
{	st_s	r10,MPEAD1
	eor	#MPR_PixBufeor,r10
}
{	st_s	#MPR_MDMA1,mdmacptr
	cmp	#0,r9
}
`L1_51c:
{	ld_v	MPR_LUVZ,v7
	addr	#$10000,ry
	dec	rc1
}
{	ld_v	MPR_DLUVZ,v5
	range	ry
}
{	bra	modge,`L1_69a,nop
	ld_sv	MPR_LGRBA,v6
}
{	ld_v	MPR_L1_P+$10,v0
	addm	r21,r29,r29
	add	r20,r28
}
{	ld_v	MPR_DL1_P+$10,v1
	addm	r23,r31,r31
	add	r22,r30
}
	ld_sv	MPR_DLGRBA,v4
{	bra	c1ne,`L1_40a
	st_v	v7,MPR_LUVZ
	addm	r7,r3,r3
	add	r6,r2
}
{	st_v	v0,MPR_L1_P+$10
	add_sv	v4,v6
}
	st_sv	v6,MPR_LGRBA
	ld_s	MPR_Return,r0
	nop
	jmp	(r0),nop
`L1_56a:
	ld_s	uvrange,r13
	bra	`L1_440
	and	#$ffff0000,r13,r13
	sub	r2,r13,r0
`L1_57c:
{	bra	`L1_44e
	ld_s	uvrange,r9
}
	nop
	asl	#16,r9
`L1_586:
	st_v	v3,MPR_WXCLXHYCTY
{	st_v	v2,MPR_PMXWXTPBF
	eor	#MPR_PixBufeor,r10
}
	st_s	r10,MPEAD2
	st_sv	v3,XPLEN2
`L1_59c:
	ld_s	mdmactl,r2
	ld_s	xyctl,r0
	btst	#4,r2
{	bra	ne,`L1_59c,nop
	lsr	#20,r0
}
{	st_s	#MPR_MDMA2,mdmacptr
	and	#15,r0,r1
}
{	ld_s	uvbase,r18
	cmp	#5,r1
}
{	ld_s	uvctl,r16
	bra	ne,`L1_5cc
}
	ld_s	ru,r17
	cmp	#6,r1
	eor	#7,r0
`L1_5cc:
{	bra	ne,`L1_5e0
	st_s	r10,uvbase
	subm	r2,r2,r2
}
{	mvr	r2,rx
	lsr	#16,r12
}
{	st_s	r12,rc0
	mvr	r2,ru
}
	eor	#2,r0
`L1_5e0:
{	mv_s	#$40000000,r3
	asl	#20,r0
}
{	ld_s	MPR_BackGroundAlpha,r11
	sub	r27,r3,r27
}
`L1_5f0:
	ld_s	mdmactl,r2
	ld_w	MPR_DGRBA+6,r19
{	st_s	r0,uvctl
	bits	#4,>>#0,r2
}
	bra	ne,`L1_5f0,nop
	ld_p	(uv),v0
	addr	#$10000,ru
{	ld_pz	(xy),v1
	addr	#$10000,rx
	mul_p	r11,v0,>>#30,v0
}
{	ld_p	(uv),v2
	addr	#$10000,ru
}
{	mul_p	r27,v1,>>#30,v1
	addr	#0,rx
	dec	rc0
	sub	r19,r27
}
{	ld_pz	(xy),v3
	addr	#$ffff0000,rx
	mul_p	r11,v2,>>#30,v2
}
`L1_630:
{	bra	c0eq,`L1_67a
	add_p	v0,v1,v1
	ld_p	(uv),v0
	addr	#$10000,ru
	dec	rc0
}
{	st_pz	v1,(xy)
	addr	#$20000,rx
	mul_p	r27,v3,>>#30,v3
	sub	r19,r27
}
{	ld_pz	(xy),v1
	addr	#$ffff0000,rx
	mul_p	r11,v0,>>#30,v0
}
{	bra	c0ne,`L1_630
	add_p	v2,v3,v3
	ld_p	(uv),v2
	addr	#$10000,ru
	dec	rc0
}
{	st_pz	v3,(xy)
	addr	#$20000,rx
	mul_p	r27,v1,>>#30,v1
	sub	r19,r27
}
{	ld_pz	(xy),v3
	addr	#$ffff0000,rx
	mul_p	r11,v2,>>#30,v2
}
`L1_67a:
{	sub	r27,r3,r27
	st_s	r18,uvbase
}
	st_s	r16,uvctl
	st_s	r17,ru
{	ld_v	MPR_PMXWXTPBF,v2
	rts
}
	ld_v	MPR_WXCLXHYCTY,v3
{	ld_sv	MPR_DGRBA,v4
	cmp	#0,r9
}
`L1_69a:
	ld_s	MPR_QuadFlag,r0
	st_s	#MPR_NextCommand,rz
{	ld_s	MPR_PolyType,r28
	sub	#1,r0
}
{	rts	mi,nop
	st_s	r0,MPR_QuadFlag
}
	ld_v	MPR_P3,v0
{	bra	`L1_1fc
	ld_v	MPR_P3+$10,v1
}
	st_v	v0,MPR_P0
	st_v	v1,MPR_P0+$10
`L1_6c8:
{	mv_s	#$fffff000,r14
	asr	#16,r11,r3
	mul	#1,r11,>>#-16,r11
}
{	st_s	r10,MPR_PIXtemp
	asr	#4,r9,r1
	mul	#1,r9,>>#-16,r9
}
{	lsr	#16,r14,r15
	mul	#1,r11,>>#16,r11
}
{	ld_s	linpixctl,r2
	mul	#1,r9,>>#4,r9
	asl	#6,r3
}
{	st_s	r3,(r12)
	add	#4,r12
}
{	mv_s	r8,r5
	btst	#15,r8
}
{	bra	eq,`L1_728
	and	#$7ff,r8,r4
	mul	#1,r5,>>#-16,r5
}
{	st_s	#$400000,linpixctl
	or	#1,<>#-11,r4
}
{	mul	#1,r11,>>#-6,r11
	asr	#27,r5
}
	sub	#3,r5
	ls	>>r5,r4,r8
`L1_728:
{	ld_pz	MPR_PIXtemp,v1
	and	r14,r1
}
{	st_s	r11,(r12)
	add	#8,r12
}
{	st_s	r8,(r12)
	add	#12,r12
}
{	addm	r20,r1,r1
	lsr	#2,r7
}
{	st_s	r1,(r12)
	sub	#8,r12
}
{	rts
	st_sv	v1,(r12)
	and	r14,r9
}
{	st_s	r2,linpixctl
	addm	r22,r9,r9
	add	#12,r12
}
{	st_s	r9,(r12)
	add	#4,r12
}
`L1_756:
{	ld_s	(r16),r8
	add	r1,r16,r17
}
{	ld_s	(r17),r9
	addm	r1,r17,r18
	add	#32,r20,r21
}
{	ld_s	(r18),r10
	add	#32,r21,r22
}
{	ld_s	(r20),r12
	sub	r8,r9
}
{	ld_s	(r22),r14
	sub	r8,r10
}
	ld_s	(r21),r13
	sub	r12,r14
{	mul	r14,r9,>>#28,r9
	sub	r12,r13
}
{	mul	r13,r10,>>#28,r10
	rts
}
	copy	r9,r0
	sub	r10,r0
`L1_794:
{	ld_s	(r24),r8
	add	#32,r24,r25
}
{	ld_s	(r25),r9
	add	#32,r25,r26
}
	ld_s	(r26),r10
	cmp	r8,r9
{	bra	ge,`L1_7c4
	sub	r11,r11
}
	sub	r27,r27
	cmp	r8,r10
{	mv_s	r8,r9
	addm	r9,r27,r8
	eor	#1,r11
}
{	mv_s	r24,r25
	addm	r25,r27,r24
	cmp	r8,r10
}
`L1_7c4:
	bra	ge,`L1_7da
	nop
	cmp	r9,r10
{	mv_s	r8,r10
	addm	r10,r27,r8
	eor	#1,r11
}
{	mv_s	r24,r26
	addm	r26,r27,r24
	cmp	r9,r10
}
`L1_7da:
	rts	ge
	subm	r8,r10,r27
	rts
{	mv_s	r9,r10
	addm	r10,r27,r9
	eor	#1,r11
}
{	mv_s	r25,r26
	subm	r8,r10,r27
	copy	r26,r25
}
`L1_7f2:
	mv_s	#MPR_P1,r2
{	ld_v	(r2),v1
	add	#32,r2
}
	ld_v	(r2),v2
{	st_v	v1,(r2)
	sub	#32,r2
}
{	st_v	v2,(r2)
	add	#16,r2
}
{	ld_v	(r2),v1
	add	#32,r2
}
{	rts
	ld_v	(r2),v2
}
{	st_v	v1,(r2)
	sub	#32,r2
}
	st_v	v2,(r2)
`L1_82c:
	ld_s	rz,r7
	st_s	#4,rc0
	mv_s	#MPR_U0,r16
`L1_838:
{	mv_s	#32,r1
	jsr	`L1_756,nop
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_838
	mul	r4,r0,>>r5,r0
}
	add	#4,r16
{	st_s	r0,(r19)
	add	#4,r19
}
{	mv_s	#MPR_Dump,r19
	copy	r19,r6
}
	mv_s	#16,r1
	ld_sv	MPR_G0,v2
{	ld_sv	MPR_G1,v3
	copy	r19,r16
}
{	st_v	v2,(r19)
	add	r1,r19
}
	ld_sv	MPR_G2,v2
{	st_v	v3,(r19)
	add	r1,r19
}
{	st_v	v2,(r19)
	add	r1,r19
}
	st_s	#4,rc0
`L1_87e:
{	jsr	`L1_756,nop
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_87e
	mul	r4,r0,>>r5,r0
}
{	st_s	r7,rz
	add	#4,r16
}
{	st_s	r0,(r19)
	add	#4,r19
}
{	ld_v	MPR_Dump+$30,v2
	rts
}
	nop
	st_sv	v2,(r6)
`L1_89e:
{	mv_s	#$ffff,r4
	sub	r0,r0
}
{	ld_s	(r17),r7
	asl	#16,r4,r5
}
{	ld_s	xyrange,r12
	eor	#4,r17
}
{	ld_s	(r16),r13
	eor	#4,r16
}
{	ld_s	rz,r14
	and	r5,r12
}
{	ld_s	(r16),r10
	cmp	r7,r12
}
	rts	ge,nop
{	ld_s	(r17),r11
	addm	r4,r13,r6
	sub	r13,r7,r0
}
{	rts	eq,nop
	add	r4,r7
}
{	jsr	MPR_Recip
	and	r5,r6
}
	and	r5,r7
{	mv_s	#16,r1
	sub	r10,r11
}
{	mv_s	#-1,r9
	cmp	r12,r6
}
{	bra	ge,`L1_8f4
	mul	r0,r11,>>r1,r11
	st_s	r14,rz
	asl	#5,r9
}
{	mv_s	r0,r2
	and	r9,r16
}
{	st_s	r11,(r18)
	and	r9,r17
}
	copy	r12,r6
`L1_8f4:
{	subm	r13,r6,r3
	sub	r6,r7,r0
	mvr	r6,ry
}
{	rts	eq
	mul	r3,r11,>>#16,r11
	ld_v	(r16),v1
	lsr	#16,r0
}
{	ld_v	(r17),v3
	cmp	#0,r15
}
{	rts	ne
	cmp	#30,r1
}
{	bra	ge,`L1_930
	addm	r11,r10,r10
	and	r9,r18
}
{	st_s	r10,(r19)
	and	r9,r19
}
{	subm	r4,r12,r12
	st_s	#16,acshift
}
{	st_s	#12,acshift
	add	#4,r1
}
`L1_930:
{	mul	r2,r12,>>r1,r12
	sub	r5,r13
}
{	mul	r2,r13,>>r1,r13
	sub	r6,r14
}
{	mul	r2,r14,>>r1,r14
	sub	r7,r15
}
{	mul	r2,r15,>>r1,r15
	add	#16,r16
}
	add	#16,r17
{	st_v	v3,(r18)
	mul	r3,r12,>>acshift,r12
	add	#16,r18
}
	mul	r3,r13,>>acshift,r13
{	mul	r3,r14,>>acshift,r14
	add	r12,r4
}
{	mul	r3,r15,>>acshift,r15
	add	r13,r5
}
{	ld_sv	(r16),v2
	add	r14,r6
}
{	ld_sv	(r17),v3
	add	r15,r7
}
	st_v	v1,(r19)
	sub	r8,r12
{	mul	r2,r12,>>r1,r12
	sub	r9,r13
}
{	mul	r2,r13,>>r1,r13
	sub	r10,r14
}
{	mul	r2,r14,>>r1,r14
	sub	r11,r15
}
	mul	r2,r15,>>r1,r15
	add	#16,r19
{	st_sv	v3,(r18)
	mul	r3,r12,>>acshift,r12
}
	mul	r3,r13,>>acshift,r13
{	mul	r3,r14,>>acshift,r14
	add	r12,r8
}
{	mul	r3,r15,>>acshift,r15
	add	r13,r9
}
{	rts
	add	r14,r10
}
	add	r15,r11
	st_sv	v2,(r19)
