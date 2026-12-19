# libsoup 3.8 (GNOME's SHA-256 file): HTTP for WebKit's network process
# (1.0.0, phase 13): HTTP/1.1 and HTTP/2 (nghttp2), cookies (libpsl, SQLite),
# WebSockets. TLS comes from GIO (glib-networking). Static; no Brotli,
# GSSAPI, NTLM, tests or introspection.
name=libsoup
version=3.8.2
summary="libsoup 3: an HTTP client and server library for GNOME"
license=LGPL-2.0-or-later
license_file=COPYING
url=https://download.gnome.org/sources/libsoup/3.8/libsoup-3.8.2.tar.xz
sha256=9e15633566bf262f052a7cd5b873538df83477b966ac5c7ca9705b2d0bad9570
depends="glib nghttp2 libpsl sqlite zlib"
build_depends="glib libffi pcre2 zlib nghttp2 libpsl sqlite"
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Dbrotli=disabled -Dgssapi=disabled -Dntlm=disabled -Dsysprof=disabled -Dtls_check=false \
        -Dtests=false -Dautobahn=disabled -Dpkcs11_tests=disabled -Dintrospection=disabled -Dvapi=disabled \
        -Ddocs=disabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
    rm -rf "$DESTDIR$PREFIX/share/locale"
}
