; light.s: libm3dl's light, as SDK release 2 has it (newer than the Linux
; SDK's source): written from its object with tools/nuon-asmsrc.py --verify.

	.import	_MPT_FogMulZ
	.import	_MPT_FogNZ
	.import	_RecipLUTData
	.export	_mdSetFogNearFar
	.export	_mdDepthCue
	.export	_mdDepthCueN
	.export	_mdDepthCue4
	.export	_mdDepthCue3

xyzsft = $10
tmsft = $1c
vecsft = $10
sclsft = $14
IndexBits = 7
iPrec = $1d
sizeofScalar = 2

	.module	LIGHT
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
	.module

	.segment	text

_mdSetFogNearFar:
	sub	r0,r1,r2
	msb	r2,r4
	sub	#9,r4,r5
	as	>>r5,r2,r6
	add	#_RecipLUTData-$100,r6,r6
	ld_w	(r6),r6
	nop
	mul	r6,r2,>>r4,r2
	add	#13,r4
	sub	r2,#$40000000,r2
	mul	r6,r2,>>#29,r2
	sub	#8,r4
{	mul	r2,r1,>>r4,r1
	rts
}
	st_s	r0,_MPT_FogNZ
	st_s	r1,_MPT_FogMulZ
_mdDepthCue:
{	ld_s	_MPT_FogNZ,r8
	add	#8,r0,r2
}
	ld_s	(r2),r3
	sub	r0,r0
{	mv_s	#9,r5
	msb	r3,r4
}
{	ld_s	(r1),r11
	subm	r5,r4,r5
	sub	r8,r3,r10
}
{	bra	le,`L1_a0
	as	>>r5,r3,r6
}
	add	#_RecipLUTData-$100,r6,r6
	and	#-256,r11,r11
	ld_w	(r6),r6
	nop
	mul	r6,r3,>>r4,r3
	add	#13,r4
	sub	r3,#$40000000,r3
	mul	r6,r3,>>#29,r3
	ld_s	_MPT_FogMulZ,r0
	mul	r3,r10,>>r4,r10
	nop
	mul	r10,r0,>>#32,r0
	nop
`L1_a0:
{	rts
	sat	#9,r0,r0
}
	or	r0,r11
	st_s	r11,(r1)
_mdDepthCueN:
{	bra	DepthCueCore
	ld_s	rc0,r7
}
	ld_s	_MPT_FogNZ,r8
	st_s	r2,rc0
_mdDepthCue4:
{	bra	DepthCueCore
	ld_s	rc0,r7
}
	ld_s	_MPT_FogNZ,r8
	st_s	#4,rc0
_mdDepthCue3:
	ld_s	rc0,r7
	ld_s	_MPT_FogNZ,r8
	st_s	#3,rc0

	.module	LIGHT
DepthCueCore:
{	push	v3
	add	#8,r0,r2
}
{	ld_s	(r2),r12
	sub	r0,r0
}
	add	#12,r2
{	mv_s	#9,r14
	msb	r12,r13
}
{	subm	r14,r13,r14
	sub	r8,r12,r10
	ld_s	_MPT_FogMulZ,r9
}
{	bra	le,`L1_100
	as	>>r14,r12,r14
}
	add	#_RecipLUTData-$100,r14,r14
	mv_s	#0,r6
	ld_w	(r14),r6
	copy	r12,r3
`L1_100:
{	mul	r6,r3,>>r13,r3
	add	#13,r13,r4
}
	sub	r5,r5
DPQLp:
{	ld_s	(r2),r12
	sub	r3,#$40000000,r3
	addm	r5,r0,r0
}
{	mul	r6,r3,>>#29,r3
	add	#12,r2
}
{	mv_s	#9,r14
	msb	r12,r13
}
{	ld_s	(r1),r11
	subm	r14,r13,r14
	sub	r8,r12,r15
}
{	bra	le,`L1_160
	as	>>r14,r12,r14
	mul	r3,r10,>>r4,r10
}
{	mv_s	r9,r5
	add	#_RecipLUTData-$100,r14,r14
}
{	and	#-256,r11,r11
	mul	r10,r5,>>#32,r5
	mv_s	#0,r6
}
{	ld_w	(r14),r6
	copy	r12,r3
}
`L1_160:
{	add	#13,r13,r4
	addr	#0,rx
	dec	rc0
}
{	mv_s	r15,r10
	bra	c0ne,DPQLp
	sat	#9,r5,r5
}
{	mul	r6,r3,>>r13,r3
	or	r5,r11
}
{	st_s	r11,(r1)
	add	#4,r1
}
{	rts
	st_s	r7,rc0
}
	pop	v3
	add	r5,r0
