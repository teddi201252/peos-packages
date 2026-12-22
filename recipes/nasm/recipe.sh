# NASM, the port of userland/ports/nasm
name=nasm
version=3.02
summary="NASM: the x86 assembler"
license=BSD-2-Clause
license_file=build/nasm/nasm-3.02/LICENSE
source_dir=.
view=bin

build() {
    sh "$PEOS/userland/ports/nasm/build.sh" all
    mkdir -p "$DESTDIR$PREFIX/bin"
    cp "$PEOS/build/nasm/out/nasm" "$DESTDIR$PREFIX/bin/nasm"
}
