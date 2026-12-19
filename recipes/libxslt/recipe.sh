# libxslt 1.1 (GNOME's SHA-256 file): XSLT for WebKit (1.0.0, phase 13).
# libxslt and libexslt, static, without Python, crypto or the programs.
name=libxslt
version=1.1.45
summary="libxslt: XSLT transformations over libxml2"
license=MIT
license_file=Copyright
url=https://download.gnome.org/sources/libxslt/1.1/libxslt-1.1.45.tar.xz
sha256=9acfe68419c4d06a45c550321b3212762d92f41465062ca4ea19e632ee5d216e
depends="libxml2 zlib"
build_depends="libxml2 zlib"
view="include lib"

build() {
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DBUILD_SHARED_LIBS=OFF -DLIBXSLT_WITH_PYTHON=OFF -DLIBXSLT_WITH_CRYPTO=OFF \
        -DLIBXSLT_WITH_PROGRAMS=OFF -DLIBXSLT_WITH_TESTS=OFF -DLIBXSLT_WITH_PROFILER=OFF
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
    rm -rf "$DESTDIR$PREFIX/share/doc" "$DESTDIR$PREFIX/share/man"
}
