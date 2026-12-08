; BitStreamBgnd.s: GetBitField, which reads a bit field of a given width at a bit offset in a buffer (for the DVD stream parsers)
; Written from SDK release 2's object with tools/nuon-asmsrc.py.

	.export	_GetBitField
	.export	_EndOfGetBitField

	.segment	text

_GetBitField:
{	push	v2
	copy	r0,r3
}
{	lsr	#3,r2,r0
	subm	r4,r4,r4
}
{	asl	#3,r1,r5
	addm	r1,r0,r9
	mv_s	#32,r8
}
{	addm	r2,r5,r5
	sub	#1,r4
}
{	bits	#4,>>#0,r5
	subm	r3,r8,r6
	ld_s	(r9),r0
}
{	subm	r5,r8,r7
	add	#4,r9
}
{	ld_s	(r9),r5
	sub	r3,r7
}
{	bra	ge,`L1_56
	addm	r3,r2,r2
	ls	>>r7,r0,r0
}
{	ls	>>r6,r4,r4
	addm	r8,r7,r7
}
	and	r4,r0
{	ls	>>r7,r5,r5
	pop	v2
	rts
}
	or	r5,r0
	and	r4,r0
`L1_56:
	rts
	pop	v2
	nop
_EndOfGetBitField:
