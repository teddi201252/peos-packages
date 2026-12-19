# libpng 1.6 (the SHA-256 of the file on SourceForge, libpng.org's mirror):
# PNG pictures for WebKit (1.0.0, phase 13). The static library, its
# headers, CMake's and pkg-config's files; no programs.
name=libpng
version=1.6.59
summary="libpng: reads and writes PNG pictures"
license=libpng-2.0
license_file=LICENSE
url=https://download.sourceforge.net/libpng/libpng-1.6.59.tar.xz
sha256=d80dd2a38a37f803cb9b6ac7b14bd6e74ddc3b654780a8380bdf93523fdb4389
depends=zlib
build_depends=zlib
view="include lib"

build() {
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DPNG_SHARED=OFF -DPNG_STATIC=ON -DPNG_TESTS=OFF -DPNG_TOOLS=OFF \
        -DPNG_FRAMEWORK=OFF
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
}
