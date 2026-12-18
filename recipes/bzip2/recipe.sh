# bzip2 (sourceware.org's SHA-256)
name=bzip2
version=1.0.8
summary="bzip2: block-sorting compression, the library and its program"
license=bzip2-1.0.6
license_file=LICENSE
url=https://sourceware.org/pub/bzip2/bzip2-1.0.8.tar.gz
sha256=ab5a03176ee106d3f0fa90e381da478ddae405918153cca248e682cd0c4a2269

build() {
    env -u MAKEFLAGS make -j"$JOBS" libbz2.a bzip2 CC="$CC" AR="$AR" RANLIB="$RANLIB" CFLAGS="$CFLAGS -D_FILE_OFFSET_BITS=64"
    mkdir -p "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/include" "$DESTDIR$PREFIX/lib"
    cp bzip2 "$DESTDIR$PREFIX/bin/"
    cp bzlib.h "$DESTDIR$PREFIX/include/"
    cp libbz2.a "$DESTDIR$PREFIX/lib/"
}
