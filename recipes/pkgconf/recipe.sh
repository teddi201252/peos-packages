# pkgconf 3.0 (the pkg-config of most systems): pkgconf and pkg-config,
# looking in Atlas's view (/packages/lib/pkgconfig) by itself
name=pkgconf
version=3.0.11
summary="pkgconf: pkg-config, the flags to build with a library"
license=ISC
license_file=COPYING
url=https://distfiles.ariadne.space/pkgconf/pkgconf-3.0.11.tar.xz
sha256=d0cd841bc8e55b9da888106c00dc256d05b7d1d8e5a46f4be4eb4c5125bd2dc4
view=bin

build() {
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static \
        --with-pkg-config-dir=/packages/lib/pkgconfig:/packages/share/pkgconfig \
        --with-system-libdir=/packages/lib --with-system-includedir=/packages/include
    env -u MAKEFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install-exec DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/lib" "$DESTDIR$PREFIX/include"
    rm -f "$DESTDIR$PREFIX/bin/bomtool" "$DESTDIR$PREFIX/bin/pccritic" "$DESTDIR$PREFIX/bin/spdxtool"
    "$STRIP" "$DESTDIR$PREFIX/bin/pkgconf"
    ln -sf pkgconf "$DESTDIR$PREFIX/bin/pkg-config"
}
