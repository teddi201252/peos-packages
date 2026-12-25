# mpg123 1.34.1 (its site; the same SHA-256 as Homebrew's formula): the MP3
# decoder, for GStreamer's mpg123audiodec (WebKit's media, 1.0.0, phase 13:
# Discord's sounds, the MP3s of the web). Static, only libmpg123: no
# player, no output.
name=mpg123
version=1.34.1
summary="libmpg123: the MP3 decoder"
license=LGPL-2.1-only
license_file=COPYING
url=https://www.mpg123.de/download/mpg123-1.34.1.tar.bz2
sha256=e96ff1978a60511fa2e23c06bcd056d81f57e2a11de7d3dcbbaca71975fcb0ad
view="include lib"

build() {
    cp "$CONFIG_SUB" build/config.sub
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static \
        --disable-components --enable-libmpg123 --with-cpu=x86-64
    env -u MAKEFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/share/doc" "$DESTDIR$PREFIX/lib/"*.la
}
