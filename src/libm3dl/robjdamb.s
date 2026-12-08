; robjdamb.s: libm3dl's robjdamb, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPR_mpeinfo
	.import	_MPT_Ambient
	.import	_MPT_FarZ
	.import	_MPT_FogMulZ
	.import	_MPT_FogNZ
	.import	_MPT_NearZ
	.import	_MPT_ScaleX
	.import	_MPT_TransformMatrix
	.import	_RecipLUTData
	.import	__comm_send
	.export	__mdRenderObjDataAmbient

	.module	ROBJ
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
IndexBits = 7
iPrec = $1d
sizeofScalar = 2
xyzsft = $10
tmsft = $1c
vecsft = $10
sclsft = $14
SIZEOFmdTEXTURE = 8
	.module

	.segment	text

__mdRenderObjDataAmbient:
{	ld_s	rc1,r5
	cmp	#0,r2
}
{	rts	le,nop
	and	#-16,r31,r11
}
	ld_s	rz,r7
	ld_s	linpixctl,r6
{	ld_s	rc0,r4
	sub	#16,r11
}
{	st_v	v7,(r11)
	sub	#16,r11
}
{	st_v	v6,(r11)
	sub	#16,r11
}
{	st_v	v5,(r11)
	sub	#16,r11
}
{	st_v	v4,(r11)
	sub	#16,r11
}
{	st_v	v3,(r11)
	sub	#16,r11,r23
}
	mv_v	v0,v7
	st_v	v1,(r23)

	.module	ROBJ
EachPolygon:
	ld_s	(r28),r24
	add	#4,r28
{	mv_s	r24,r25
	bits	#15,>>#16,r24
}
{	mv_s	r24,r27
	bits	#15,>>#0,r25
}
{	mv_s	r31,r1
	bits	#2,>>#0,r27
	mul	#8,r25,>>#0,r25
}
{	mul	#12,r27,>>#0,r27
	st_s	#$400000,linpixctl
	copy	r27,r26
}
{	st_s	r26,rc0
	add	r29,r25
}
{	ld_v	_MPT_TransformMatrix,v2
	copy	r28,r7
}
{	ld_s	(r7),r4
	subm	r16,r16,r16
	add	#4,r7
}
{	ld_s	(r7),r5
	subm	r17,r17,r17
	add	#4,r7
}
{	ld_s	(r7),r6
	mul	r4,r8,>>#28,r8
}
{	mul	r5,r9,>>#28,r9
	sub	#1,r17
}
`L1_94:
{	mul	r6,r10,>>#28,r10
	ld_v	_MPT_TransformMatrix+$10,v3
	add	r11,r8
}
	add	r9,r8
{	add	r10,r8,r2
	mul	r4,r12,>>#28,r12
}
{	mul	r5,r13,>>#28,r13
	ld_v	_MPT_TransformMatrix+$20,v2
	add	#4,r7
}
{	mul	r6,r14,>>#28,r14
	add	r15,r12
}
{	mul	r4,r8,>>#28,r8
	ld_s	(r7),r4
	add	#4,r7
}
{	mul	r5,r9,>>#28,r9
	ld_s	(r7),r5
	add	#4,r7
}
{	mul	r6,r10,>>#28,r10
	ld_s	(r7),r6
	add	r13,r12
}
{	addr	#0,rx
	dec	rc0
	add	r14,r12
}
{	add	r11,r8,r13
	addm	r9,r10,r14
	ld_v	_MPT_ScaleX,v2
}
{	st_s	r2,(r1)
	addm	r14,r13,r13
	add	#4,r1
}
{	st_s	r12,(r1)
	mul	r2,r8,>>#32,r8
	add	#4,r1
}
{	st_s	r13,(r1)
	mul	r9,r12,>>#32,r12
	add	#4,r1
}
{	mul	r13,r10,>>#16,r10
	ld_s	_MPT_FarZ,r14
	sub	r2,r2
}
{	mul	r13,r11,>>#16,r11
	ld_s	_MPT_NearZ,r15
	copy	r8,r9
}
	add	r10,r9
{	subm	r8,r10,r10
	abs	r9
}
{	subm	r13,r14,r14
	addwc	r2,r2,r2
}
{	subm	r15,r13,r13
	abs	r10
}
{	mv_s	r12,r15
	addm	r11,r12,r12
	addwc	r2,r2,r2
}
{	subm	r15,r11,r11
	abs	r12
}
	addwc	r2,r2,r2
	abs	r11
	addwc	r2,r2,r2
	abs	r14
	addwc	r2,r2,r2
{	ld_v	_MPT_TransformMatrix,v2
	abs	r13
}
{	bra	c0ne,`L1_94
	addwc	r2,r2,r2
}
{	mul	r4,r8,>>#28,r8
	or	r2,r16
}
{	mul	r5,r9,>>#28,r9
	and	r2,r17
}
{	bra	ne,PolyDone,nop
	btst	#0,r16
}
{	bra	ne,PolyNear,nop
	add	#8,r31,r0
}
{	ld_s	(r0),r4
	addm	r27,r28,r16
	btst	#11,r24
}
{	bra	ne,`L1_1a0
	addm	r27,r31,r17
	copy	r31,r1
}
{	st_s	r26,rc0
	msb	r4,r5
}
{	st_s	#0,rc1
	sub	#9,r5,r6
}
	mv_s	r17,r16
`L1_1a0:
{	mv_s	#8,r3
	as	>>r6,r4,r6
}
{	bra	le,`L1_1b8,nop
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_1b8:
	sub	r3,r0
{	ld_s	_MPT_FogMulZ,r21
	mul	r6,r7,>>r5,r7
	btst	#13,r24
}
{	ld_s	_MPT_FogNZ,r22
	bra	eq,NoDepthCue
}
{	ld_v	_MPT_ScaleX,v3
	sub	r7,#$40000000,r7
}
{	mul	r7,r6,>>#29,r6
	sub	r20,r20
}
DepthCue:
	mv_s	#13,r9
`L1_1e8:
{	ld_s	(r16),r18
	addm	r5,r9,r9
	add	#4,r16
}
	sub	r22,r4,r19
{	bra	pl,`L1_220
	ld_s	(r0),r10
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	add	#16,r0
}
{	sub	r4,#$40000000,r8
	ld_s	(r0),r4
	subm	r3,r0,r0
}
	sub	r19,r19
`L1_220:
{	mul	r6,r8,>>#29,r8
	and	#-256,r18,r18
}
	msb	r4,r5
{	mv_s	r8,r2
	mul	r12,r8,>>r9,r8
	sub	#9,r5,r6
}
{	mv_s	r2,r3
	mul	r13,r2,>>r9,r2
	as	>>r6,r4,r6
}
{	bra	le,`L1_264,nop
	mul	r8,r10,>>#32,r10
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_264:
{	mul	r3,r19,>>r9,r19
	add	r14,r10
}
{	mul	r2,r11,>>#32,r11
	st_s	r10,(r1)
	add	#4,r1
}
{	mv_s	r1,r3
	mul	r6,r7,>>r5,r7
	add	#8,r1
}
{	mul	r21,r19,>>#32,r19
	add	r15,r11
}
{	mv_s	#13,r9
	sub	r7,#$40000000,r7
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_1e8
	st_s	r11,(r3)
	sat	#9,r19,r19
	mul	r7,r6,>>#29,r6
}
{	mv_s	#8,r3
	or	r19,r18
}
{	st_s	r18,(r17)
	addm	r19,r20,r20
	add	#4,r17
}
	cmp	#0,r20
	bra	ne,CueDone,nop
{	bra	CueDone,nop
	and	#-2,<>#-13,r24
}
NoDepthCue:
	add	#13,r5,r9
{	ld_s	(r0),r10
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	add	#16,r0
}
{	sub	r4,#$40000000,r8
	ld_s	(r0),r4
}
{	mul	r6,r8,>>#29,r8
	sub	#8,r0
}
	msb	r4,r5
{	mv_s	r8,r2
	mul	r12,r8,>>r9,r8
	sub	#9,r5,r6
}
{	mul	r13,r2,>>r9,r2
	as	>>r6,r4,r6
}
{	bra	le,`L1_314,nop
	mul	r8,r10,>>#32,r10
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_314:
{	mul	r2,r11,>>#32,r11
	addr	#0,rx
	dec	rc0
	add	r14,r10
}
	mul	r6,r7,>>r5,r7
{	bra	c0ne,NoDepthCue
	st_s	r10,(r1)
	add	#4,r1
}
{	addm	r15,r11,r11
	sub	r7,#$40000000,r7
}
{	st_s	r11,(r1)
	mul	r7,r6,>>#29,r6
	add	#8,r1
}
CueDone:
{	mv_s	#4,r1
	copy	r31,r0
}
{	ld_s	(r0),r4
	addm	r1,r0,r0
	cmp	#4,r26
}
{	bra	eq,Cull4
	ld_s	(r0),r8
	add	#8,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#8,r0
}
{	ld_s	(r0),r6
	subm	r4,r5,r5
	add	#4,r0
}
{	ld_s	(r0),r10
	sub	r8,r9
}
	sub	r4,r6
{	mul	r9,r6,>>#4,r6
	sub	r8,r10
}
	mul	r10,r5,>>#4,r5
	sub	r0,r0
{	bra	CullDone
	sub	r5,r6
}
	abs	r6
	addwc	r0,r0,r0
Cull4:
{	ld_s	(r0),r6
	subm	r4,r5,r2
	add	#4,r0
}
{	ld_s	(r0),r10
	subm	r8,r9,r3
	add	#8,r0
}
{	ld_s	(r0),r7
	subm	r6,r4,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	mul	r3,r4,>>#4,r4
	sub	r10,r8
}
{	mul	r2,r8,>>#4,r8
	sub	r5,r6
}
{	mv_s	#0,r0
	sub	r5,r7
}
{	subm	r4,r8,r8
	sub	r9,r11
}
{	mul	r6,r11,>>#4,r11
	sub	r9,r10
}
{	mul	r7,r10,>>#4,r10
	abs	r8
}
	addwc	r0,r0,r0
	sub	r10,r11
	abs	r11
	addwc	r0,r0,r0
CullDone:
{	mv_s	#_MPT_Ambient,r10
	cmp	#0,r0
}
{	bra	eq,PolyDone,nop
	mv_s	r24,r12
	ftst	#3,<>#-11,r24
}
{	bra	eq,`L1_400
	addm	r27,r28,r11
	mv_s	#4,r8
	copy	r25,r15
}
{	mv_s	r31,r13
	asl	#2,r26,r14
}
{	st_s	r26,rc0
	btst	#13,r24
}
	addm	r14,r11,r11
`L1_400:
{	bra	ne,`L1_410,nop
	ld_p	(r10),v5
	addm	r27,r31,r7
}
	add	r27,r28,r7
`L1_410:
{	mv_s	#$40000000,r10
	or	#1,<>#-11,r12
	addm	r27,r31,r14
}
{	subm	r8,r14,r9
	btst	#11,r24
}
`L1_428:
{	bra	ne,`L1_440
	ld_pz	(r7),v4
	mul_p	r10,v5,>>#30,v0
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_428
	add	r8,r7
}
{	bra	`L1_452
	addm	r8,r9,r9
	copy	r19,r3
}
`L1_440:
{	bra	c0ne,`L1_428
	st_pz	v0,(r9)
	mul_p	v4,v0,>>#30,v0
	btst	#11,r24
}
	nop
	st_pz	v0,(r9)
`L1_452:
{	ld_s	(r13),r2
	addm	r8,r13,r13
	btst	#9,r12
}
{	bra	eq,`L1_480
	ld_s	(r13),r1
	addm	r8,r13,r13
}
{	ld_s	(r13),r0
	addm	r8,r13,r13
	sat	#16,r2,r2
}
	ftst	#7,<>#-11,r12
{	ld_s	(r11),r3
	addm	r8,r11,r11
}
`L1_480:
{	bra	eq,`L1_494
	sat	#16,r1,r1
}
{	st_s	r26,rc0
	bits	#15,>>#0,r1
}
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_494:
	msb	r0,r9
{	mv_s	#-1,r7
	sub	#15,r9
}
{	bra	le,`L1_4ba
	ls	>>r9,r0,r8
	mul	r7,r9,>>#-11,r9
	ld_sv	_MPR_mpeinfo,v1
}
	bits	#10,>>#3,r8
	bits	#15,>>#0,r9
	or	r9,r8,r0
`L1_4ba:
	add	#$10000,r6,r6
	cmp	r5,r6
	bra	lt,`L1_4d0
	or	r12,>>#-16,r0
	mv_s	#__comm_send,r9
	mv_s	r4,r6
`L1_4d0:
{	mv_s	#4,r8
	jsr	(r9)
	addr	#0,rx
	dec	rc0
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
{	bra	eq,`L1_50a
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
`L1_50a:
{	bra	eq,`L1_51c
	sat	#16,r1,r1
}
	bits	#15,>>#0,r1
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_51c:
	msb	r0,r9
{	mv_s	#-1,r7
	sub	#15,r9
}
{	bra	le,`L1_544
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
`L1_544:
{	jsr	(r6)
	addr	#0,rx
	dec	rc0
}
	or	r15,>>#-16,r0
	mv_s	#4,r8
	bra	c0ne,NextPacket
	lsr	#16,r15
	nop
PolyDone:
	asl	#2,r26
{	addm	r27,r28,r28
	ftst	#3,<>#-11,r24
}
{	bra	eq,`L1_56a,nop
	btst	#9,r24
}
	addm	r26,r28,r28
`L1_56a:
{	bra	eq,`L1_574,nop
	sub	#1,r30
}
	addm	r26,r28,r28
`L1_574:
	bra	ne,EachPolygon
	nop
	nop
{	ld_v	(r23),v1
	add	#16,r23,r11
}
{	ld_v	(r11),v3
	add	#16,r11
}
{	ld_v	(r11),v4
	add	#16,r11
}
{	ld_v	(r11),v5
	add	#16,r11
}
{	ld_v	(r11),v6
	add	#16,r11
}
	ld_v	(r11),v7
	sub	r0,r0
{	jmp	(r7)
	st_s	r6,linpixctl
}
	st_s	r4,rc0
	st_s	r5,rc1
PolyNear:
{	sub	#3,r26,r22
	subm	r21,r21,r21
}
TriLoop:
	sub	#16,r23,r7
{	st_v	v6,(r7)
	sub	#16,r7
}
{	st_v	v7,(r7)
	sub	#16,r7
}
{	st_v	v5,(r7)
	ftst	#3,<>#-11,r24
}
{	bra	eq,`L1_600
	mv_s	r24,r0
	add	r27,r28,r2
}
{	mv_s	r31,r1
	addm	r21,r2,r2
	add	#48,r31,r4
}
{	mv_s	r2,r3
	add	#48,r4,r5
}
	add	r26,>>#-2,r3
`L1_600:
{	mv_s	#4,r10
	add	#16,r5,r6
	addm	r21,r1,r1
}
{	mv_s	#3,r11
	add	r21,>>#-1,r1
}
{	st_s	r11,rc0
	sub	#1,r11
}
{	mv_s	#12,r29
	asl	#2,r11,r30
}
{	mul	r11,r29,>>#0,r29
	asl	#2,r11,r31
}
{	ld_s	_MPT_NearZ,r11
	add	r2,r30
}
{	addm	r1,r29,r29
	add	r3,r31
}
{	ld_s	(r29),r16
	addm	r10,r29,r29
	ftst	#3,<>#-11,r0
}
{	bra	eq,`L1_654
	ld_s	(r29),r17
	addm	r10,r29,r29
}
	ld_s	(r29),r8
{	subm	r12,r12,r12
	btst	#9,r0
}
	ld_pz	(r30),v5
`L1_654:
{	bra	eq,VLoop
	sub	r11,r8,r13
}
{	mv_s	#0,r15
	abs	r13
}
	addwc	r12,r12,r12
{	ld_w	(r31),r18
	add	#2,r31
}
	ld_w	(r31),r19
	add	#2,r31
VLoop:
{	ld_s	(r1),r24
	addm	r10,r1,r1
	ftst	#3,<>#-11,r0
}
{	bra	eq,`L1_698
	ld_s	(r1),r25
	addm	r10,r1,r1
}
{	ld_s	(r1),r9
	addm	r10,r1,r1
}
	btst	#9,r0
{	ld_pz	(r2),v7
	addm	r10,r2,r2
}
`L1_698:
{	bra	eq,`L1_6b6
	sub	#16,r7
}
{	st_v	v7,(r7)
	sub	#16,r7
}
	sub	r11,r9,r13
{	ld_w	(r3),r26
	add	#2,r3
}
{	ld_w	(r3),r27
	add	#2,r3
}
`L1_6b6:
	abs	r13
{	bra	eq,NCskip
	addwc	r12,r12,r12
}
{	and	#3,r12,r13
	st_v	v6,(r7)
	subm	r10,r7,r7
}
{	st_s	r9,(r7)
	cmp	#1,r13
}
{	bra	eq,NCplusmin,nop
	cmp	#2,r13
}
	bra	ne,NCskip,nop
NCminplus:
{	mv_v	v4,v6
	add	#4,r7,r13
}
	mv_v	v5,v7
{	ld_s	(r7),r8
	copy	r8,r9
}
{	ld_v	(r13),v4
	add	#16,r13
}
	ld_v	(r13),v5
NCplusmin:
{	sub	r9,r8,r9
	subm	r11,r8,r11
}
{	msb	r9,r10
	subm	r16,r24,r24
}
{	sub	#9,r10,r13
	subm	r17,r25,r25
}
{	as	>>r13,r9,r13
	subm	r18,r26,r26
}
{	subm	r19,r27,r27
	add	#_RecipLUTData-$100,r13,r13
}
{	ld_w	(r13),r13
	subm	r20,r28,r28
}
	copy	r9,r14
{	mul	r13,r14,>>r10,r14
	add	#1,r15
}
	sub	r21,r29
	sub	r14,#$40000000,r14
	mul	r14,r13,>>#29,r13
	copy	r9,r14
	mul	r13,r14,>>r10,r14
	.dc.w	$8fff,$ffff,$07ea
	; add	#-1,r10
	sub	r14,#$40000000,r14
	mul	r13,r14,>>#29,r14
	sub	r22,r30
{	ld_s	_MPT_NearZ,r11
	mul	r11,r14,>>r10,r14
}
	sub	r23,r31
{	mv_s	#4,r10
	mul	r14,r24,>>#30,r24
}
	mul	r14,r25,>>#30,r25
{	mul	r14,r9,>>#30,r9
	add	r24,r16
}
{	mul	r14,r26,>>#30,r26
	add	r25,r17
}
{	mul	r14,r27,>>#30,r27
	sub	r9,r8
}
{	mul	r14,r28,>>#30,r28
	add	r26,r18
}
{	mul	r14,r29,>>#30,r29
	add	r27,r19
}
{	mul	r14,r30,>>#30,r30
	add	r28,r20
}
{	mul	r14,r31,>>#30,r31
	add	r29,r21
}
	ftst	#3,<>#-11,r0
{	bra	eq,`L1_7c0
	st_s	r16,(r4)
	addm	r10,r4,r4
}
{	st_s	r17,(r4)
	addm	r10,r4,r4
	add	r30,r22
}
{	st_s	r8,(r4)
	addm	r31,r23,r23
	btst	#9,r0
}
{	st_pz	v5,(r5)
	addm	r10,r5,r5
}
`L1_7c0:
{	bra	eq,NCskip
	addm	r10,r4,r4
	and	#$ffff0000,r18,r18
}
	lsr	#16,r19,r13
	or	r18,r13
{	st_s	r13,(r6)
	addm	r10,r6,r6
}
NCskip:
{	ld_s	(r7),r8
	addm	r10,r7,r7
	btst	#0,r12
}
{	bra	ne,NCnextvertex
	ld_v	(r7),v4
	add	#16,r7
}
{	ld_v	(r7),v5
	add	#16,r7
}
{	ftst	#3,<>#-11,r0
	addr	#0,rx
	dec	rc0
}
{	bra	eq,`L1_81e
	st_s	r16,(r4)
	add	r10,r4
}
{	st_s	r17,(r4)
	addm	r10,r4,r4
	add	#1,r15
}
{	st_s	r8,(r4)
	addm	r10,r4,r4
	btst	#9,r0
}
{	st_pz	v5,(r5)
	addm	r10,r5,r5
}
`L1_81e:
	bra	eq,NCnextvertex
	lsr	#16,r19,r13
	or	r18,r13
{	st_s	r13,(r6)
	addm	r10,r6,r6
}
NCnextvertex:
	bra	c0ne,VLoop,nop
	cmp	#4,r15
{	bra	ne,`L1_8a0
	subm	r10,r5,r5
	sub	#12,r4
}
{	mv_s	r0,r11
	sub	#12,r4,r1
	subm	r10,r6,r6
}
{	mv_s	r15,r0
	sub	r10,r5,r2
	subm	r10,r6,r3
}
{	ld_s	(r4),r8
	add	#4,r4
}
{	ld_s	(r4),r9
	add	#4,r4
}
{	ld_s	(r4),r10
	sub	#8,r4
}
{	ld_s	(r1),r12
	add	#4,r1
}
{	ld_s	(r1),r13
	add	#4,r1
}
{	ld_s	(r1),r14
	sub	#8,r1
}
{	st_s	r8,(r1)
	add	#4,r1
}
{	st_s	r9,(r1)
	add	#4,r1
}
{	st_s	r10,(r1)
	ftst	#3,<>#-11,r11
}
{	bra	eq,`L1_890
	st_s	r12,(r4)
	add	#4,r4
}
{	st_s	r13,(r4)
	add	#4,r4
}
{	st_s	r14,(r4)
	btst	#9,r11
}
	ld_s	(r5),r8
	ld_s	(r2),r12
	st_s	r8,(r2)
	st_s	r12,(r5)
`L1_890:
	bra	eq,`L1_8a0,nop
	ld_s	(r6),r8
	ld_s	(r3),r12
	st_s	r8,(r3)
	st_s	r12,(r6)
`L1_8a0:
{	ld_v	(r7),v5
	add	#16,r7
}
{	ld_v	(r7),v7
	add	#16,r7
}
{	ld_v	(r7),v6
	sub	#16,r23
}
	cmp	#3,r0
{	bra	eq,`L1_8dc
	mv_s	r26,r20
	cmp	#4,r0
}
{	bra	ne,TriDone
	st_v	v5,(r23)
	add	#96,r31,r16
}
{	mv_s	r0,r26
	add	#56,r31,r0
}
	nop
`L1_8dc:
{	ld_s	(r0),r4
	copy	r16,r17
}
	sub	#8,r0,r1
{	st_s	r26,rc0
	msb	r4,r5
}
{	st_s	#0,rc1
	sub	#9,r5,r6
}
{	mv_s	#8,r3
	as	>>r6,r4,r6
}
{	bra	le,`L1_910,nop
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_910:
	sub	r3,r0
{	ld_s	_MPT_FogMulZ,r21
	mul	r6,r7,>>r5,r7
	btst	#13,r24
}
{	ld_s	_MPT_FogNZ,r22
	bra	eq,NoDepthCue2
}
{	ld_v	_MPT_ScaleX,v3
	sub	r7,#$40000000,r7
}
{	mul	r7,r6,>>#29,r6
	sub	r20,r20
}
DepthCue2:
	mv_s	#13,r9
`L1_940:
{	ld_s	(r16),r18
	addm	r5,r9,r9
	add	#4,r16
}
	sub	r22,r4,r19
{	bra	pl,`L1_970
	ld_s	(r0),r10
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	add	#16,r0
}
{	sub	r4,#$40000000,r8
	ld_s	(r0),r4
	subm	r3,r0,r0
}
	sub	r19,r19
`L1_970:
{	mul	r6,r8,>>#29,r8
	and	#-256,r18,r18
}
	msb	r4,r5
{	mv_s	r8,r2
	mul	r12,r8,>>r9,r8
	sub	#9,r5,r6
}
{	mv_s	r2,r3
	mul	r13,r2,>>r9,r2
	as	>>r6,r4,r6
}
{	bra	le,`L1_9b4,nop
	mul	r8,r10,>>#32,r10
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_9b4:
{	mul	r3,r19,>>r9,r19
	add	r14,r10
}
{	mul	r2,r11,>>#32,r11
	st_s	r10,(r1)
	add	#4,r1
}
{	mv_s	r1,r3
	mul	r6,r7,>>r5,r7
	add	#8,r1
}
{	mul	r21,r19,>>#32,r19
	add	r15,r11
}
{	mv_s	#13,r9
	sub	r7,#$40000000,r7
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_940
	st_s	r11,(r3)
	sat	#9,r19,r19
	mul	r7,r6,>>#29,r6
}
{	mv_s	#8,r3
	or	r19,r18
}
{	st_s	r18,(r17)
	addm	r19,r20,r20
	add	#4,r17
}
	cmp	#0,r20
	bra	ne,CueDone2,nop
{	bra	CueDone2,nop
	and	#-2,<>#-13,r24
}
NoDepthCue2:
	add	#13,r5,r9
{	ld_s	(r0),r10
	mul	r6,r4,>>r5,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	add	#16,r0
}
{	sub	r4,#$40000000,r8
	ld_s	(r0),r4
}
{	mul	r6,r8,>>#29,r8
	sub	#8,r0
}
	msb	r4,r5
{	mv_s	r8,r2
	mul	r12,r8,>>r9,r8
	sub	#9,r5,r6
}
{	mul	r13,r2,>>r9,r2
	as	>>r6,r4,r6
}
{	bra	le,`L1_a74,nop
	mul	r8,r10,>>#32,r10
	mv_s	r4,r7
	add	#_RecipLUTData-$100,r6,r6
}
	ld_w	(r6),r6
`L1_a74:
{	mul	r2,r11,>>#32,r11
	addr	#0,rx
	dec	rc0
	add	r14,r10
}
	mul	r6,r7,>>r5,r7
{	bra	c0ne,NoDepthCue2
	st_s	r10,(r1)
	add	#4,r1
}
{	addm	r15,r11,r11
	sub	r7,#$40000000,r7
}
{	st_s	r11,(r1)
	mul	r7,r6,>>#29,r6
	add	#8,r1
}
CueDone2:
{	ld_v	(r23),v5
	add	#48,r31,r1
}
	add	#4,r1,r0
{	ld_s	(r1),r4
	cmp	#4,r26
}
{	bra	eq,Cull42
	ld_s	(r0),r8
	add	#8,r0
}
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r9
	add	#8,r0
}
{	ld_s	(r0),r6
	subm	r4,r5,r5
	add	#4,r0
}
{	ld_s	(r0),r10
	sub	r8,r9
}
	sub	r4,r6
{	mul	r9,r6,>>#4,r6
	sub	r8,r10
}
	mul	r10,r5,>>#4,r5
	cmp	#0,r22
{	bra	pl,CullDone2
	subm	r0,r0,r0
	sub	r5,r6
}
{	bra	CullDone2
	abs	r6
}
	addwc	r0,r0,r0
	eor	#1,r0
Cull42:
{	ld_s	(r0),r6
	subm	r4,r5,r2
	add	#4,r0
}
{	ld_s	(r0),r10
	subm	r8,r9,r3
	add	#8,r0
}
{	ld_s	(r0),r7
	subm	r6,r4,r4
	add	#4,r0
}
{	ld_s	(r0),r11
	mul	r3,r4,>>#4,r4
	sub	r10,r8
}
{	mul	r2,r8,>>#4,r8
	sub	r5,r6
}
{	mv_s	#0,r0
	sub	r5,r7
}
{	subm	r4,r8,r8
	sub	r9,r11
}
{	mul	r6,r11,>>#4,r11
	sub	r9,r10
}
{	mul	r7,r10,>>#4,r10
	abs	r8
}
	addwc	r0,r0,r0
	cmp	#0,r22
{	bra	pl,CullDone2
	sub	r10,r11
}
	abs	r11
	addwc	r0,r0,r0
	eor	#3,r0
CullDone2:
{	mv_s	#_MPT_Ambient,r10
	cmp	#0,r0
}
{	bra	eq,TriDone,nop
	and	#$fff8,r24,r12
	mv_s	#4,r8
}
{	add	#48,r31,r13
	addm	r26,r12,r12
	ld_p	(r10),v5
}
	add	#48,r13,r14
{	mv_s	r25,r15
	add	#16,r14,r11
}
	st_s	r26,rc0
{	mv_s	#$40000000,r10
	or	#1,<>#-11,r12
}
{	mv_s	r14,r7
	subm	r8,r14,r9
	btst	#11,r24
}
`L1_ba8:
{	bra	ne,`L1_bc0
	ld_pz	(r7),v4
	mul_p	r10,v5,>>#30,v0
	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_ba8
	add	r8,r7
}
{	bra	`L1_bd2
	addm	r8,r9,r9
	copy	r19,r3
}
`L1_bc0:
{	bra	c0ne,`L1_ba8
	st_pz	v0,(r9)
	mul_p	v4,v0,>>#30,v0
	btst	#11,r24
}
	nop
	st_pz	v0,(r9)
`L1_bd2:
{	ld_s	(r13),r2
	addm	r8,r13,r13
	btst	#9,r12
}
{	bra	eq,`L1_c00
	ld_s	(r13),r1
	addm	r8,r13,r13
}
{	ld_s	(r13),r0
	addm	r8,r13,r13
	sat	#16,r2,r2
}
	ftst	#7,<>#-11,r12
{	ld_s	(r11),r3
	addm	r8,r11,r11
}
`L1_c00:
{	bra	eq,`L1_c14
	sat	#16,r1,r1
}
{	st_s	r26,rc0
	bits	#15,>>#0,r1
}
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_c14:
	msb	r0,r9
{	mv_s	#-1,r7
	sub	#15,r9
}
{	bra	le,`L1_c3a
	ls	>>r9,r0,r8
	mul	r7,r9,>>#-11,r9
	ld_sv	_MPR_mpeinfo,v1
}
	bits	#10,>>#3,r8
	bits	#15,>>#0,r9
	or	r9,r8,r0
`L1_c3a:
	add	#$10000,r6,r6
	cmp	r5,r6
	bra	lt,`L1_c50
	or	r12,>>#-16,r0
	mv_s	#__comm_send,r9
	mv_s	r4,r6
`L1_c50:
{	mv_s	#4,r8
	jsr	(r9)
	addr	#0,rx
	dec	rc0
}
	st_sv	v1,_MPR_mpeinfo
{	mv_s	#7,r5
	lsr	#16,r6,r4
}
NextPacket2:
{	ld_s	(r13),r2
	addm	r8,r13,r13
	btst	#9,r12
}
{	bra	eq,`L1_c8a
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
`L1_c8a:
{	bra	eq,`L1_c9c
	sat	#16,r1,r1
}
	bits	#15,>>#0,r1
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_c9c:
	msb	r0,r9
{	mv_s	#-1,r7
	sub	#15,r9
}
{	bra	le,`L1_cc4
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
`L1_cc4:
{	jsr	(r6)
	addr	#0,rx
	dec	rc0
}
	or	r15,>>#-16,r0
	mv_s	#4,r8
	bra	c0ne,NextPacket2
	lsr	#16,r15
	nop
TriDone:
	ld_v	(r23),v5
	nop
{	mv_s	r20,r26
	cmp	#1,r22
}
{	bra	eq,TriLoop
	add	#16,r23
}
{	bra	PolyDone
	neg	r22
}
	add	#4,r21
	nop
EndofRenderObjDataAmbient:
