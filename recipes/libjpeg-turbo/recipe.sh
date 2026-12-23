# libjpeg-turbo 3.2 (the GitHub release; its SHA-256): JPEG pictures for
# WebKit (1.0.0, phase 13), with its SIMD code (NASM on the host). The
# static libjpeg and TurboJPEG, their headers and pkg-config files.
name=libjpeg-turbo
version=3.2.2
summary="libjpeg-turbo: reads and writes JPEG pictures, fast"
license="IJG AND BSD-3-Clause AND Zlib"
license_file=LICENSE.md
url=https://github.com/libjpeg-turbo/libjpeg-turbo/releases/download/3.2.2/libjpeg-turbo-3.2.2.tar.gz
sha256=6d47c2b56790451c118a7a5d6a905c7a0f0ca51ba7adeaf5321f576d95ed385a
view="include lib"

build() {
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DENABLE_SHARED=OFF -DENABLE_STATIC=ON -DWITH_TOOLS=OFF -DWITH_TESTS=OFF \
        -DCMAKE_ASM_NASM_COMPILER=nasm
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
    # NASM leaves the path of each source in its object
    "$STRIP" --strip-unneeded "$DESTDIR$PREFIX"/lib/*.a
    rm -rf "$DESTDIR$PREFIX/share/doc" "$DESTDIR$PREFIX/share/man"
}
