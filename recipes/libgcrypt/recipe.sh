# libgcrypt 1.12.5 (gnupg.org; the SHA-256 its integrity page lists): the
# hashes and ciphers WebKit uses for the Web Crypto API and its caches
# (1.0.0, phase 13). Static, with its x86-64 assembly; random numbers from
# getentropy (libpeos-compat: peos_random); no Jitter entropy collector.
name=libgcrypt
version=1.12.5
summary="libgcrypt: the cryptography library of GnuPG"
license=LGPL-2.1-or-later
license_file=COPYING.LIB
url=https://gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.12.5.tar.bz2
sha256=e44f3071bd66b6b06b7982af42bef28001984f7ea240f9fa74b575202686cbdd
build_depends="libgpg-error"
view="include lib"

build() {
    local gpe
    gpe="$(echo $DEPS | tr ' ' '\n' | grep libgpg-error)"
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static \
        --with-libgpg-error-prefix="$gpe" GPGRT_CONFIG="$gpe/bin/gpgrt-config" \
        CPPFLAGS="$DEPS_CFLAGS" LDFLAGS="$DEPS_LDFLAGS" \
        --enable-random=getentropy --disable-jent-support --disable-doc
    env -u MAKEFLAGS make -j"$JOBS" -C compat
    env -u MAKEFLAGS make -j"$JOBS" -C mpi
    env -u MAKEFLAGS make -j"$JOBS" -C cipher
    env -u MAKEFLAGS make -j"$JOBS" -C random
    env -u MAKEFLAGS make -j"$JOBS" -C src
    env -u MAKEFLAGS make -C src install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share" "$DESTDIR$PREFIX/lib/"*.la "$DESTDIR$PREFIX/bin"
}
