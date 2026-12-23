# flex 2.6.4 (the GitHub release; its SHA-256): scanners for GStreamer and
# Mesa (docs/webkit-port-plan.md, question 10: WebKit's libraries built
# inside PeOS). It runs Atlas's m4; its line of processes is one after the
# other in patches/ (PeOS has no fork). Without libfl: a scanner says
# %option noyywrap.
name=flex
version=2.6.4
summary="flex: writes scanners, which split a text into its words"
license=BSD-3-Clause-flex
license_file=COPYING
url=https://github.com/westes/flex/releases/download/v2.6.4/flex-2.6.4.tar.gz
sha256=e87aae032bf07c26f85ac0ed3250998c37621d95f8bd748b31f15b33c45ee995
depends=m4
view=bin

build() {
    local p
    for p in "$RECIPE"/patches/*.patch; do patch -p1 --quiet < "$p"; done
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-nls --disable-shared \
        --disable-bootstrap ac_cv_func_malloc_0_nonnull=yes ac_cv_func_realloc_0_nonnull=yes
    sed_i 's|^#define M4 .*|#define M4 "/packages/bin/m4"|' src/config.h
    grep -q '^#define M4 "/packages/bin/m4"' src/config.h
    env -u MAKEFLAGS make -j"$JOBS" -C src flex
    mkdir -p "$DESTDIR$PREFIX/bin"
    "$STRIP" -o "$DESTDIR$PREFIX/bin/flex" src/flex
}
