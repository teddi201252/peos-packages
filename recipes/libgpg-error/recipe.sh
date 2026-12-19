# libgpg-error 1.62 (gnupg.org; the SHA-256 its integrity page lists): the
# error codes and the small runtime libgcrypt is built on (1.0.0, phase 13:
# WebKit wants libgcrypt). Static, the library only. Its lock type is
# generated from libpeos-compat's pthread_mutex_t, as configure does for
# Linux when cross-compiling (gen-lock-obj.sh reads it with nm).
name=libgpg-error
version=1.62
summary="libgpg-error: the error codes of the GnuPG libraries"
license=LGPL-2.1-or-later
license_file=COPYING.LIB
url=https://gnupg.org/ftp/gcrypt/libgpg-error/libgpg-error-1.62.tar.bz2
sha256=d83366a8b18ed79fcd8225bf5711bf7091edde40728b6a490b8ad0a7c012efd7
view="include lib"

build() {
    sed -i 's/\*-\*-gnu\* | \*-\*-linux-gnu\* |/*-*-gnu* | *-*-peos* | *-*-linux-gnu* |/' configure
    NM="$TC/x86_64-peos-nm" ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" \
        --disable-shared --enable-static --disable-nls --disable-doc --disable-tests --disable-languages
    env -u MAKEFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/share/info" "$DESTDIR$PREFIX/share/doc" \
        "$DESTDIR$PREFIX/share/common-lisp" "$DESTDIR$PREFIX/lib/"*.la
}
