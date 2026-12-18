# xz and liblzma (the tukaani project's SHA-256); one thread: PeOS's
# programs are linked whole, and xz's threads want more of pthreads
name=xz
version=5.8.5
summary="xz and liblzma: LZMA2 compression"
license=0BSD
license_file=COPYING.0BSD
url=https://github.com/tukaani-project/xz/releases/download/v5.8.5/xz-5.8.5.tar.xz
sha256=753b33d20371fc0765e202763ef7771000b255fcb0b73951cf8c2baa86be47d2

build() {
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static \
        --disable-xzdec --disable-lzmadec --disable-lzmainfo --disable-lzma-links --disable-scripts \
        --disable-doc --disable-nls --disable-threads
    env -u MAKEFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/lib/"*.la
}
