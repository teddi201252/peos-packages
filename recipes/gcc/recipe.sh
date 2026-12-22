# GCC 16.2 with binutils 2.47, built for PeOS and inside PeOS's sysroot
# (tools/peos-toolchain/build-native.sh): gcc, g++, as, ld and the rest.
# Only its programs go in the view: its headers and libraries are its own.
name=gcc
version=16.2.0
summary="GCC 16.2 (C, C++) and binutils: the compiler of PeOS"
license=GPL-3.0-or-later
source_dir=.
view=bin

build() {
    [ -x "$PEOS/build/toolchain/native/root/system/sdk/gcc/bin/gcc" ] || "$PEOS/tools/peos-toolchain/build-native.sh" all
    mkdir -p "$DESTDIR$PREFIX"
    cp -R "$PEOS/build/toolchain/native/root/system/sdk/gcc/." "$DESTDIR$PREFIX/"
    ln -sf gcc "$DESTDIR$PREFIX/bin/cc"
    # the licences, from the sources where build.sh unpacked them: under
    # WSL the cache, elsewhere build/toolchain
    local src="${PEOS_TOOLCHAIN_WORK:-$HOME/.cache/peos-toolchain}/src"
    [ -d "$src/gcc-16.2.0" ] || src="$PEOS/build/toolchain/src"
    mkdir -p "$DESTDIR$PREFIX/share/licenses/gcc"
    cp "$src/gcc-16.2.0/COPYING3" "$src/gcc-16.2.0/COPYING.RUNTIME" "$src/gcc-16.2.0/COPYING3.LIB" "$DESTDIR$PREFIX/share/licenses/gcc/"
}
