#!/bin/sh
# Make the reference SDK trees the matching tools compare against, from a
# clone of https://github.com/cubanismo/nuon-sdk with its full history.
#
#   ref/vmlabs     the VM Labs SDK release 2 install (headers, libraries,
#                  library sources), as first checked in, plus lib/specs
#                  (which mgcc needs) from the tools commit
#   ref/linux-sdk  libjpeg.a and libmgl.a from VM Labs' Linux SDK
#   ref/extra      libraries the repackaged SDK added later
#   ref/official   (optional) the libraries of VM Labs' developer SDK of
#                  June 2001, from NUON_Tech_Data.zip (nuon-dome.com's "NUON
#                  Tech Data" download), if OFFICIAL_ZIP is given
#
# usage: tools/setup-ref.sh NUON_SDK_CLONE [REF_DIR [OFFICIAL_ZIP]]
set -e
sdk=$1
ref=${2:-ref}
official=$3
if [ -z "$sdk" ]; then
	echo "usage: $0 NUON_SDK_CLONE [REF_DIR]" >&2
	exit 2
fi

SDK2=2170aa442e     # Check in a fresh install of the VMLabs SDK2
LINUX=9d8efde       # Revert libjpeg.a and libmgl.a to earlier version
TOOLS=89b6307       # Linux tools, specs, added libraries

for c in $SDK2 $LINUX $TOOLS; do
	if ! git -C "$sdk" cat-file -e "$c^{commit}" 2>/dev/null; then
		echo "$sdk lacks commit $c; run: git -C $sdk fetch --unshallow" >&2
		exit 1
	fi
done

rm -rf "$ref"
mkdir -p "$ref/linux-sdk" "$ref/extra"
git -C "$sdk" archive $SDK2 vmlabs/lib vmlabs/include vmlabs/util |
	tar -x -C "$ref"
git -C "$sdk" show $TOOLS:vmlabs/lib/specs > "$ref/vmlabs/lib/specs"
for l in libjpeg.a libmgl.a; do
	git -C "$sdk" show $LINUX:vmlabs/lib/$l > "$ref/linux-sdk/$l"
done
# libcdn50x.a is left out: it is one prelinked object holding its own copies
# of libc and libgcc functions.
for l in libImpulse.a libImpulseEffects.a libNuonImpulse.a libsprite2.a \
	libsynth.a; do
	git -C "$sdk" show $TOOLS:vmlabs/lib/$l > "$ref/extra/$l"
done

if [ -n "$official" ]; then
	echo "0910d7e97edcf4aa25c1a8b687cb6e630e822a848d85ab8720a1678798faab4c  $official" |
		sha256sum -c --quiet
	mkdir -p "$ref/official"
	# Its libio.a and libiostream.a were damaged by a text-mode transfer;
	# they are left out.
	unzip -q -j -o "$official" "NUON_Tech_Data/Offical SDK/lib/*.a" \
		-x "*/libio.a" "*/libiostream.a" -d "$ref/official"
fi

here=$(cd "$(dirname "$0")" && pwd)
(cd "$ref" && sha1sum -c --quiet "$here/ref.sha1")
if [ -n "$official" ]; then
	(cd "$ref" && sha1sum -c --quiet "$here/official.sha1")
fi
echo "reference trees ready in $ref"
