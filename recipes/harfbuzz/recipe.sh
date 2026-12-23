# HarfBuzz 15 (the GitHub release; its SHA-256): text shaping for WebKit
# (1.0.0, phase 13), with FreeType and ICU (harfbuzz and harfbuzz-icu).
# Static; no GLib, Cairo, tests, utilities or documents.
name=harfbuzz
version=15.2.0
summary="HarfBuzz: shapes text, the letters of any script in their places"
license=MIT
license_file=COPYING
url=https://github.com/harfbuzz/harfbuzz/releases/download/15.2.0/harfbuzz-15.2.0.tar.xz
sha256=e2ec49090744383cdbe7df808c1cedaafba06a97be8dc4211fe546ba585f12cb
depends="freetype icu"
build_depends="freetype icu"
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Dfreetype=enabled -Dicu=enabled -Dglib=disabled -Dgobject=disabled -Dcairo=disabled -Dchafa=disabled \
        -Dgraphite2=disabled -Dintrospection=disabled -Dtests=disabled -Ddocs=disabled -Dutilities=disabled \
        -Dbenchmark=disabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
    # zlib by its name, not by where this machine's sysroot has it
    sed_i 's| /[^ ]*/libz\.a| -lz|g' "$DESTDIR$PREFIX"/lib/pkgconfig/harfbuzz-vector.pc
}
