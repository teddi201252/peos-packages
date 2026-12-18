# zlib: deflate, gzip and zlib streams (zlib.net's SHA-256)
name=zlib
version=1.4
summary="Compression library: deflate, gzip and zlib streams"
license=Zlib
license_file=LICENSE
url=https://zlib.net/zlib-1.4.tar.xz
sha256=4f11c512053d7bab8d9e9b89bde3575add3e4c50a383b42ef6cb837035fc5a7c
view="include lib"

build() {
    CHOST=$HOST ./configure --static --prefix="$PREFIX"
    env -u MAKEFLAGS make -j"$JOBS" libz.a
    env -u MAKEFLAGS make install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share/man"
}
