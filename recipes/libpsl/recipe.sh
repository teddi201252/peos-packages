# libpsl 0.23 (the GitHub release; the archive's SHA-256): the Public
# Suffix List, which cookies libsoup lets a site set (1.0.0, phase 13).
# The list built in (from the release's copy); no IDNA library at run
# time. Static.
name=libpsl
version=0.23.3
summary="libpsl: the Public Suffix List, for cookies and domains"
license=MIT
license_file=COPYING
url=https://github.com/rockdaboot/libpsl/releases/download/0.23.3/libpsl-0.23.3.tar.gz
sha256=93941f85a1e7bd593fa94f299233cb5dfc91cd144fd9a78a6ceb75001c5b03be
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Druntime=no -Dbuiltin=true -Dtests=false -Ddocs=false
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
    rm -rf "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/share/man"
}
