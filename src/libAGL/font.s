; font: the system fonts built into AGL (a regular one, as TrueType data,
; and a bold one that its bitmap glyphs share), assets: the build takes
; them from the SDK's font.o (SysFont.bin, SysFontBold.bin).

	.export	_SysFont, _SysFontEnd
	.export	_SysSbitsFont, _SysSbitsFontEnd
	.export	_SysFontBold, _SysFontBoldEnd

	.segment	data
	.align.v

_SysFont:
	.binclude	"SysFont.bin"
_SysFontEnd:
_SysSbitsFont:
_SysFontBold:
	.binclude	"SysFontBold.bin"
_SysSbitsFontEnd:
_SysFontBoldEnd:
