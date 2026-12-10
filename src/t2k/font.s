; font: the system fonts built into T2K (a regular and a bold, as
; TrueType data), assets: the build takes them from the SDK's font.o
; (SysFont.bin, SysFontBold.bin).

	.export	_SysFont, _SysFontEnd
	.export	_SysFontBold, _SysFontBoldEnd

	.segment	data
	.align.v

_SysFont:
	.binclude	"SysFont.bin"
_SysFontEnd:
_SysFontBold:
	.binclude	"SysFontBold.bin"
_SysFontBoldEnd:
