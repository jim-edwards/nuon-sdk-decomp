; _writehalf.s: VM Labs' libgcc 16-bit store helper (_writehalf).

	.export	___writehalf

	.segment	text

___writehalf:
	asl	#16,r1
{	ld_w	(r0),r2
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
