; font: the terminal's character set, an asset: the build takes it from
; the SDK's font.o (Font.bin).

	.export	_Font

	.segment	text

_Font:
	.binclude	"Font.bin"
