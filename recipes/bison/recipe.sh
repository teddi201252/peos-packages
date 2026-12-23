# GNU Bison 3.8.2 (ftp.gnu.org; the archive's SHA-256): parsers for
# xkbcommon, GStreamer and Mesa (docs/webkit-port-plan.md, question 10:
# WebKit's libraries built inside PeOS). It runs Atlas's m4.
name=bison
version=3.8.2
summary="GNU Bison: writes parsers from a grammar"
license=GPL-3.0-or-later
license_file=COPYING
url=https://ftp.gnu.org/gnu/bison/bison-3.8.2.tar.xz
sha256=9bba0214ccf7f1079c5d59210045227bcf619519840ebfa80cd3849cff5a5bf2
depends=m4
view=bin

build() {
    # (its sources are older than C23, GCC 16's own language)
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-nls --disable-yacc \
        gl_cv_func_posix_spawn_works=yes gl_cv_func_posix_spawnp_secure_exec=yes \
        gl_cv_func_posix_spawn_secure_exec=yes gl_cv_func_mkdir_trailing_slash_works=yes \
        gl_cv_func_mkdir_trailing_dot_works=yes CFLAGS="$CFLAGS -std=gnu17"
    # the m4 it runs is PeOS's, not the one of the machine that builds it
    sed_i 's|^#define M4 .*|#define M4 "/packages/bin/m4"|' lib/config.h
    grep -q '^#define M4 "/packages/bin/m4"' lib/config.h
    # bison alone, not its manual and examples; first the headers make writes
    printf 'peos-built: $(BUILT_SOURCES)\n' >> Makefile
    env -u MAKEFLAGS make -j"$JOBS" peos-built
    env -u MAKEFLAGS make -j"$JOBS" src/bison
    mkdir -p "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/share"
    "$STRIP" -o "$DESTDIR$PREFIX/bin/bison" src/bison
    cp -R data "$DESTDIR$PREFIX/share/bison"
    rm -f "$DESTDIR$PREFIX/share/bison/local.mk"
}
