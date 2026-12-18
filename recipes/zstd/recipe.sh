# Zstandard (the authors' SHA-256): the library and the zstd program
name=zstd
version=1.6.0
summary="Zstandard: fast compression, the library and its program"
license=BSD-3-Clause
license_file=LICENSE
url=https://github.com/meta/zstd/releases/download/v1.6.0/zstd-1.6.0.tar.gz
sha256=2ba599ae2a257976278e7e71e998433a387bfd18aa7b78678229fd5d84f5e9b8

build() {
    env -u MAKEFLAGS make -j"$JOBS" -C lib libzstd.a libzstd.pc CC="$CC" AR="$AR" PREFIX="$PREFIX" \
        ZSTD_MULTITHREAD_SUPPORT=0 ZSTD_NO_ASM=1
    # its platform.h does not know PeOS: unistd.h said outright
    env -u MAKEFLAGS make -j"$JOBS" -C programs zstd CC="$CC" HAVE_THREAD=0 HAVE_ZLIB=0 HAVE_LZMA=0 HAVE_LZ4=0 ZSTD_NO_ASM=1 \
        MOREFLAGS="-include unistd.h"
    mkdir -p "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/include" "$DESTDIR$PREFIX/lib/pkgconfig"
    cp programs/zstd "$DESTDIR$PREFIX/bin/"
    cp lib/zstd.h lib/zstd_errors.h lib/zdict.h "$DESTDIR$PREFIX/include/"
    cp lib/libzstd.a "$DESTDIR$PREFIX/lib/"
    cp lib/libzstd.pc "$DESTDIR$PREFIX/lib/pkgconfig/"
}
