# nghttp2 1.71 (the GitHub release; its checksums.txt): HTTP/2 for libsoup
# (1.0.0, phase 13). Only the library, static.
name=nghttp2
version=1.71.0
summary="nghttp2: the HTTP/2 protocol in C"
license=MIT
license_file=COPYING
url=https://github.com/nghttp2/nghttp2/releases/download/v1.71.0/nghttp2-1.71.0.tar.xz
sha256=c0f55121d88650e4b9227aec28cebaf664d2417ca60fe70be0f8d38829f52116
view="include lib"

build() {
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DENABLE_LIB_ONLY=ON -DBUILD_SHARED_LIBS=OFF -DBUILD_STATIC_LIBS=ON \
        -DENABLE_DOC=OFF -DBUILD_TESTING=OFF
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
    rm -rf "$DESTDIR$PREFIX/share/doc" "$DESTDIR$PREFIX/share/man"
}
