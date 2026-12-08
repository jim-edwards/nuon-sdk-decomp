; _writebyte.s: VM Labs' libgcc byte store helper (_writebyte).

	.export	___writebyte

	.segment	text

___writebyte:
	asl	#24,r1
{	ld_b	(r0),r2
	and	#3,r0,r3
}
{	ld_s	(r0),r4
	asl	#3,r3
}
{	rts
	eor	r2,r1
}
	eor	r1,>>r3,r4
	st_s	r4,(r0)
