; mprtile.s: libm3dl's mprtile, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	MPR_GRB32Ycc
	.import	MPR_MDMA1
	.import	MPR_MDMAeor
	.import	MPR_NextCommand
	.import	MPR_PIXtemp
	.import	MPR_Recip
	.import	MPR_sbDMAF
	.import	MPR_sbFlags
	.import	MPR_sbSDRAM
	.import	MPR_sbWINxw
	.export	MPR_TILE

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
MPR_TILE = $20300400
TILEDirect = $20300536
TILEDirectZ = $203005fe
TILEDirend = $203005fe
TILEDirectRender = $20300606

	.segment	mprtile
	.origin	$20300400

	ld_v	(r28),v0
	st_s	#MPR_NextCommand,rz
{	ld_v	(r29),v1
	and	#$ffff0000,r2,r13
	mul	#1,r0,>>#23,r0
}
{	mul	#1,r13,>>#4,r13
	and	#$ffff0000,r3,r12
}
{	ld_sv	MPR_sbWINxw,v4
	mul	#1,r12,>>#4,r12
	asl	#16,r2,r15
}
{	mul	#1,r15,>>#4,r15
	asl	#16,r3,r14
}
{	mv_s	r0,r28
	mul	#1,r14,>>#4,r14
	cmp	r17,r13
}
{	rts	ge,nop
	add	r13,r12
}
{	addm	r15,r14,r14
	cmp	r19,r15
}
{	rts	ge,nop
	cmp	r12,r16
}
{	rts	ge,nop
	cmp	r14,r18
}
	rts	ge,nop
	cmp	r13,r16
{	bra	gt,`L1_96,nop
	cmp	r15,r18
}
`L1_64:
{	mv_s	#$ffff,r8
	bra	gt,`L1_9c,nop
	cmp	r17,r12
}
`L1_70:
{	bra	gt,`L1_a2,nop
	cmp	r19,r14
}
`L1_78:
{	bra	le,`L1_a8
	mv_s	r5,r31
	asl	#16,r8,r9
	addm	r8,r12,r12
}
{	addm	r8,r13,r13
	and	r9,r12
}
{	addm	r8,r15,r15
	and	r9,r13
}
{	bra	`L1_a8,nop
	mv_s	r19,r14
}
`L1_96:
{	bra	`L1_64,nop
	mv_s	r16,r13
}
`L1_9c:
{	bra	`L1_70,nop
	mv_s	r18,r15
}
`L1_a2:
{	bra	`L1_78,nop
	mv_s	r17,r12
}
`L1_a8:
{	addm	r8,r14,r14
	and	r9,r15
}
{	subm	r13,r12,r12
	and	r9,r14
}
{	subm	r15,r14,r14
	ld_s	MPR_sbFlags,r29
	btst	#3,r28
}
{	bra	eq,`L1_136
	ld_s	MPR_sbDMAF,r30
	copy	r1,r0
}
	jsr	ne,MPR_Recip
	or	#14,r30,r30
	mv_s	#19,r1
	btst	#15,r29
{	bra	eq,`L1_e2
	and	#-15,r30,r30
}
	sub	#31,r1
	ls	>>r1,r0,r0
	eor	#-1,r0
`L1_e2:
	ftst	#503,r28
	bra	ne,`L1_136,nop
{	mv_s	r30,r2
	and	#-241,r30,r30
}
	bits	#3,>>#4,r2
	cmp	#5,r2
{	bra	eq,`L1_130,nop
	mv_s	#0,r3
	cmp	#6,r2
}
{	bra	eq,`L1_130,nop
	mv_s	#7,r3
	cmp	#9,r2
}
{	bra	eq,`L1_130,nop
	mv_s	#12,r3
	cmp	#10,r2
}
{	bra	eq,`L1_130,nop
	cmp	#11,r2
}
{	bra	eq,`L1_130,nop
	cmp	#13,r2
}
{	bra	eq,`L1_130,nop
	mv_s	#15,r3
	cmp	#14,r2
}
	bra	eq,`L1_130,nop
	mv_s	r2,r3
`L1_130:
	bra	`L1_1fe
	or	r3,>>#-4,r30
`L1_136:
{	mv_s	r0,r3
	lsr	#2,r31,r0
}
	asl	#6,r31,r1
{	asl	#14,r31,r2
	mv_s	r29,r31
}
{	mv_s	#$3fc00000,r8
	btst	#8,r29
}
{	bra	ne,`L1_17a
	and	r8,r1
}
	and	r8,r2
	and	r8,r0
{	mv_s	#$40000000,r27
	copy	r0,r24
}
{	ld_sv	MPR_GRB32Ycc,v1
	copy	r1,r25
}
{	ld_sv	MPR_GRB32Ycc+8,v2
	copy	r2,r26
}
{	dotp	v1,v6,>>#30,r0
	ld_sv	MPR_GRB32Ycc+$10,v1
}
	dotp	v2,v6,>>#30,r1
	dotp	v1,v6,>>#30,r2
`L1_17a:
{	st_s	#MPR_PIXtemp,xybase
	copy	r30,r4
}
{	ld_s	xyctl,r5
	mvr	#0,rx
	bits	#3,>>#4,r4
}
{	st_pz	v0,(xy)
	cmp	#8,r4
}
{	bra	ne,`L1_1d6
	ld_s	MPR_PIXtemp,r3
	and	#$10000000,r5,r6
}
	or	#$500000,r6,r6
	btst	#3,r28
	st_s	r6,xyctl
	st_pz	v0,(xy)
	ld_s	MPR_PIXtemp,r3
	.dc.w	$8800,$0005,$181e
	; eor	#160,r30
	lsr	#16,r3
	or	r3,>>#-16,r3
	btst	#3,r28
	st_s	r5,xyctl
`L1_1d6:
{	bra	eq,`L1_1fe
	bits	#3,>>#0,r31
}
	cmp	#6,r31
	bra	ne,`L1_1fe,nop
{	jsr	`L1_206,nop
	or	#14,r30,r30
}
{	ld_s	MPR_PIXtemp+4,r3
	and	#-255,r30,r30
}
	or	#112,r30,r30
`L1_1fe:
	st_s	#MPR_NextCommand,rz
`L1_206:
	lsr	#16,r14,r4
{	rts	eq,nop
	mv_v	v3,v2
}
`L1_20e:
{	ld_s	mdmactl,r0
	or	#1,<>#5,r30
}
{	ld_s	MPR_sbSDRAM,r2
	copy	r11,r1
}
	bits	#4,>>#0,r0
{	mv_s	#$10000,r10
	bra	ne,`L1_20e,nop
	btst	#10,r29
}
{	bra	eq,`L1_250
	mv_s	r29,r0
	bits	#0,>>#16,r1
}
{	mv_s	#1,r5
	bits	#0,>>#14,r0
}
{	mv_s	#MPR_MDMA1,r1
	eor	r1,r0
}
{	bra	eq,`L1_250,nop
	mv_s	#2,r5
}
	sub	#1,r4
{	rts	eq
	add	#1,>>#-16,r11
}
`L1_250:
{	mv_s	r13,r9
	copy	r12,r7
}
`L1_254:
	ld_s	mdmactl,r0
	nop
{	mv_s	#$400000,r6
	btst	#4,r0
}
	bra	ne,`L1_254
{	mv_s	#4,r0
	cmp	r6,r7
}
	bra	ge,`L1_278
{	st_s	r30,(r1)
	add	r0,r1
}
{	st_s	r2,(r1)
	addm	r0,r1,r1
	copy	r6,r8
}
	mv_s	r7,r8
`L1_278:
{	st_sv	v2,(r1)
	add	#8,r1
}
{	st_s	r3,(r1)
	sub	#16,r1
}
{	st_s	r1,mdmacptr
	sub	r8,r7
}
	bra	gt,`L1_254
	add	r8,r9
	eor	#MPR_MDMAeor,r1
	sub	r5,r4
	bra	gt,`L1_250
	rts	nop
	add	r5,>>#-16,r11
