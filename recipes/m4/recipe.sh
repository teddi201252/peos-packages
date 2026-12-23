# GNU M4 1.4.19 (ftp.gnu.org; the archive's SHA-256): the macro processor
# Bison and flex write their parsers with (docs/webkit-port-plan.md,
# question 10: WebKit's libraries built inside PeOS).
name=m4
version=1.4.19
summary="GNU M4: the macro processor Bison and flex use"
license=GPL-3.0-or-later
license_file=COPYING
url=https://ftp.gnu.org/gnu/m4/m4-1.4.19.tar.xz
sha256=63aede5c6d33b6d9b13511cd0be2cac046f2e70fd0a07aa9573a04a82783af96
view=bin

build() {
    # programs start with posix_spawn, the one of libpeos-compat (gnulib's
    # own needs fork)
    # (its sources are older than C23, GCC 16's own language)
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-nls \
        gl_cv_func_posix_spawn_works=yes gl_cv_func_posix_spawnp_secure_exec=yes \
        gl_cv_func_posix_spawn_secure_exec=yes gl_cv_func_mkdir_trailing_slash_works=yes \
        gl_cv_func_mkdir_trailing_dot_works=yes CFLAGS="$CFLAGS -std=gnu17"
    env -u MAKEFLAGS make -j"$JOBS" -C lib
    env -u MAKEFLAGS make -j"$JOBS" -C src
    mkdir -p "$DESTDIR$PREFIX/bin"
    "$STRIP" -o "$DESTDIR$PREFIX/bin/m4" src/m4
}
