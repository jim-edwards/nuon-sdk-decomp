#!/bin/sh
# Download and unpack the upstream sources VM Labs built the C and C++
# runtime libraries from: newlib 1.7.0 (libc, libm) and gcc 2.95.3 (libgcc,
# libio, libiostream, libstdc++), and gcc 2.95.2's C and C++ parts (the May
# 2001 SDK's libgcc has its C++ exception support).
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
fetch https://ftp.gnu.org/gnu/gcc/gcc-2.95.2/gcc-core-2.95.2.tar.gz \
	65e68d39ba3f2a6b23431ee361b62fe0103b35c3ccaa818d174ace80dfc587b1
fetch https://ftp.gnu.org/gnu/gcc/gcc-2.95.2/gcc-g++-2.95.2.tar.gz \
	fa3372cf8a5aca73d4be651eda01cb87811e2f0e76e469b1b8fa124615fa671b
echo "upstream sources ready in $dir"
