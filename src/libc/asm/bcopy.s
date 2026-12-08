; bcopy.s: VM Labs' C library bcopy.

	.import	_memcpy
	.export	_bcopy

	.segment	text

_bcopy:
	jmp	_memcpy
{	mv_s	r1,r0
	copy	r0,r1
}
	nop
