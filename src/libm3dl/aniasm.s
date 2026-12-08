; aniasm.s: libm3dl's aniasm, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPR_mpeinfo
	.import	__comm_send
	.export	__mdInterpolateAniVertices
	.export	__mdRenderAniData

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

	.module	ANI
SIZEOFmdTEXTURE = 8
aniheaderoffset = 0
numpolyoffset = 4
numvertoffset = 8
numkeyframesoffset = $c
playbackoffset = $10
aabboffset = $14
vbufoffset = $2c
	.module

	.segment	text

__mdInterpolateAniVertices:
	ld_s	rc0,r5
	add	#4,r2,r8
{	st_s	r3,rc0
	copy	r5,r3
}
`L1_a:
{	ld_s	(r0),r5
	add	#4,r0
}
{	ld_s	(r0),r6
	add	#4,r0
}
{	ld_s	(r0),r7
	add	#4,r0
}
{	ld_s	(r1),r9
	add	#4,r1
}
{	ld_s	(r1),r10
	add	#4,r1
}
{	ld_s	(r1),r11
	subm	r5,r9,r9
	add	#4,r1
}
{	mul	r4,r9,>>#30,r9
	sub	r6,r10
}
{	mul	r4,r10,>>#30,r10
	sub	r7,r11
}
{	mul	r4,r11,>>#30,r11
	mv_s	#12,r9
	addr	#0,rx
	dec	rc0
	add	r9,r5
}
{	bra	c0ne,`L1_a
	st_s	r5,(r2)
	add	r10,r6
}
{	rts
	st_s	r6,(r8)
	addm	r11,r7,r7
	add	#4,r8
}
{	st_s	r7,(r8)
	addm	r9,r2,r2
	add	#8,r8
}
{	st_s	r3,rc0
	sub	r0,r0
}
__mdRenderAniData:
{	ld_s	rc1,r5
	cmp	#0,r2
}
{	rts	le,nop
	and	#-16,r31,r11
}
{	ld_s	rz,r7
	copy	r4,r8
}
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
	sub	#16,r11
}
{	st_v	v1,(r11)
	sub	#16,r11,r23
}
	st_s	r8,(r23)
	mv_v	v0,v7

	.module	ANI
EachPolygon:
{	ld_s	(r28),r24
	add	#4,r28
}
	copy	r28,r0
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
{	mul	#4,r27,>>#0,r27
	copy	r27,r26
}
{	st_s	r26,rc0
	add	r29,r25
}
`L1_ca:
	ld_s	(r0),r2
	add	#4,r0
{	mul	#12,r2,>>#0,r2
	ld_s	(r23),r4
}
	nop
	add	r4,r2
{	ld_s	(r2),r4
	add	#4,r2
}
{	ld_s	(r2),r5
	add	#4,r2
}
	ld_s	(r2),r6
{	addr	#0,rx
	dec	rc0
}
{	bra	c0ne,`L1_ca
	st_s	r4,(r1)
	add	#4,r1
}
{	st_s	r5,(r1)
	add	#4,r1
}
{	st_s	r6,(r1)
	add	#4,r1
}
	mv_s	r31,r0
	mv_s	#4,r1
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
	cmp	#0,r0
{	bra	eq,PolyDone,nop
	mv_s	r24,r12
	ftst	#3,<>#-11,r24
}
{	bra	eq,`L1_1aa
	addm	r27,r28,r11
	mv_s	#4,r8
	copy	r25,r15
}
{	asl	#2,r26,r14
	st_s	r26,rc0
}
{	mv_s	r31,r13
	and	#-2,<>#-13,r24
}
	addm	r14,r11,r11
`L1_1aa:
	add	r27,r28,r14
{	ld_s	(r13),r2
	addm	r8,r13,r13
	btst	#9,r12
}
{	bra	eq,`L1_1d4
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
`L1_1d4:
{	bra	eq,`L1_1e8
	sat	#16,r1,r1
}
	bits	#15,>>#0,r1
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_1e8:
	msb	r0,r9
{	mv_s	#-1,r7
	sub	#15,r9
}
{	bra	le,`L1_20c
	ls	>>r9,r0,r8
	mul	r7,r9,>>#-11,r9
	ld_sv	_MPR_mpeinfo,v1
}
	bits	#10,>>#3,r8
	bits	#15,>>#0,r9
	or	r9,r8,r0
`L1_20c:
	add	#$10000,r6,r6
	cmp	r5,r6
	bra	lt,`L1_222
	or	r12,>>#-16,r0
	mv_s	#__comm_send,r9
	mv_s	r4,r6
`L1_222:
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
{	bra	eq,`L1_25a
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
`L1_25a:
{	bra	eq,`L1_26c
	sat	#16,r1,r1
}
	bits	#15,>>#0,r1
	or	r2,>>#-16,r1
{	ld_s	(r14),r2
	add	r8,r14
}
`L1_26c:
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
{	bra	eq,`L1_2c0,nop
	btst	#9,r24
}
	addm	r26,r28,r28
`L1_2c0:
{	bra	eq,`L1_2ca,nop
	sub	#1,r30
}
	addm	r26,r28,r28
`L1_2ca:
	bra	ne,EachPolygon
	nop
	nop
	add	#16,r23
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
