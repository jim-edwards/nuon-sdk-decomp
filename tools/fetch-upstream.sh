#!/bin/sh
# Download and unpack the upstream sources VM Labs built the C and C++
# runtime libraries from: newlib 1.7.0 (libc, libm) and gcc 2.95.3 (libgcc,
# libio, libiostream, libstdc++).
#
# usage: tools/fetch-upstream.sh [DIR]      (default: upstream)
set -e
dir=${1:-upstream}
mkdir -p "$dir"
cd "$dir"

fetch() {
	url=$1 sum=$2 file=$(basename "$1")
	[ -f "$file" ] || curl -fsSLO "$url"
	echo "$sum  $file" | sha256sum -c --quiet
	tar xzf "$file"
}

fetch https://sourceware.org/pub/newlib/newlib-1.7.0.tar.gz \
	11fc3244d9db441e00ef008048ac71579a3ab11def5253b5f499563414491e64
fetch https://gcc.gnu.org/pub/gcc/releases/gcc-2.95.3/gcc-2.95.3.tar.gz \
	2a950e220c2f64c4abf781be3bb6d4c472ef8b3685873e77061788df85c6d5da
echo "upstream sources ready in $dir"
