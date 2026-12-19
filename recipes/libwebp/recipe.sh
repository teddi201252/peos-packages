# libwebp 1.6 (WebM project's release; its SHA-256): WebP pictures for
# WebKit (1.0.0, phase 13): libwebp, libwebpdemux, libwebpmux, libsharpyuv,
# static, without the programs.
name=libwebp
version=1.6.0
summary="libwebp: reads and writes WebP pictures"
license=BSD-3-Clause
license_file=COPYING
url=https://storage.googleapis.com/downloads.webmproject.org/releases/webp/libwebp-1.6.0.tar.gz
sha256=e4ab7009bf0629fd11982d4c2aa83964cf244cffba7347ecd39019a9e38c4564
view="include lib"

build() {
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DBUILD_SHARED_LIBS=OFF -DWEBP_BUILD_ANIM_UTILS=OFF -DWEBP_BUILD_CWEBP=OFF \
        -DWEBP_BUILD_DWEBP=OFF -DWEBP_BUILD_GIF2WEBP=OFF -DWEBP_BUILD_IMG2WEBP=OFF -DWEBP_BUILD_VWEBP=OFF \
        -DWEBP_BUILD_WEBPINFO=OFF -DWEBP_BUILD_WEBPMUX=OFF -DWEBP_BUILD_EXTRAS=OFF -DWEBP_USE_THREAD=ON
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
    rm -rf "$DESTDIR$PREFIX/share/man"
}
