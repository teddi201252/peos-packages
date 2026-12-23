# GLib with GObject and GIO: the base of WebKit's GLib ports and of libsoup
# (1.0.0, phase 13; GNOME's SHA-256 file). Static, without translations,
# introspection, SELinux, extended attributes or the tests.
name=glib
version=2.90.3
summary="GLib: GLib, GObject and GIO, the base library of GNOME and WebKit's ports"
license=LGPL-2.1-or-later
license_file=LICENSES/LGPL-2.1-or-later.txt
url=https://download.gnome.org/sources/glib/2.90/glib-2.90.3.tar.xz
sha256=03210c169b2e5f122fd7e12070c7423f4fbf9139cecdeb9c6a11ef4d46773574
# libintl's names when there is no libintl (Meson would fetch it by itself:
# the wrap's URL and SHA-256)
more_url=https://github.com/frida/proxy-libintl/archive/refs/tags/0.5.tar.gz
more_sha256=f7a1cbd7579baaf575c66f9d99fb6295e9b0684a28b095967cfda17857595303
depends="libffi pcre2 zlib"
build_depends="libffi pcre2 zlib"

build() {
    local cross p
    # PeOS has no mount table for programs nor a path for a descriptor
    # (patches/): the empty branches GLib has for QNX and Hurd
    for p in "$RECIPE"/patches/*.patch; do [ -f "$p" ] && patch -p1 --quiet < "$p"; done
    mkdir -p subprojects/packagecache
    cp "$MORE" subprojects/packagecache/proxy-libintl-0.5.tar.gz
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Dtests=false -Dinstalled_tests=false -Dintrospection=disabled -Dnls=disabled -Dselinux=disabled \
        -Dxattr=false -Dlibmount=disabled -Dman-pages=disabled -Ddocumentation=false -Dsysprof=disabled \
        -Ddtrace=disabled -Dsystemtap=disabled -Dlibelf=disabled -Dglib_debug=disabled -Dbsymbolic_functions=false
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
    rm -rf "$DESTDIR$PREFIX/share/gdb" "$DESTDIR$PREFIX/share/gettext" "$DESTDIR$PREFIX/libexec" \
        "$DESTDIR$PREFIX/share/bash-completion"   # (installed only where the building machine has it)
}
