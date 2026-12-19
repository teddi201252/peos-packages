# Expat 2.11 (the GitHub release; its SHA-256): the XML parser Fontconfig
# reads its configuration with (1.0.0, phase 13). Static, without the
# xmlwf program, the examples or the tests.
name=expat
version=2.11.0
summary="Expat: a fast XML parser"
license=MIT
license_file=COPYING
url=https://github.com/libexpat/libexpat/releases/download/R_2_11_0/expat-2.11.0.tar.bz2
sha256=e4fad0deffe151dbb4ba23226211a4c607765bebfbe02772db3644a928482777
view="include lib"

build() {
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DEXPAT_SHARED_LIBS=OFF -DEXPAT_BUILD_TOOLS=OFF -DEXPAT_BUILD_EXAMPLES=OFF \
        -DEXPAT_BUILD_TESTS=OFF -DEXPAT_BUILD_DOCS=OFF
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
    rm -rf "$DESTDIR$PREFIX/share/doc"
}
