# glib-networking 2.90 (GNOME's SHA-256 file): TLS for GIO with OpenSSL,
# libsoup's HTTPS (1.0.0, phase 13). Built as a static GIO module
# (libgioopenssl.a): a program links it and calls g_io_openssl_load(),
# since PeOS loads no modules at run time. No proxies, GnuTLS or tests.
name=glib-networking
version=2.90.1
summary="glib-networking: TLS for GIO (OpenSSL)"
license=LGPL-2.1-or-later
license_file=COPYING
url=https://download.gnome.org/sources/glib-networking/2.90/glib-networking-2.90.1.tar.xz
sha256=ea95636590098355a05e3027579dba1a9a950b05e456b2488ea03d82e4b6c18a
depends="glib openssl"
build_depends="glib libffi pcre2 zlib openssl"
view="include lib"

build() {
    local cross p
    # PeOS's root certificates are every *.pem in /system/certs (patches/)
    for p in "$RECIPE"/patches/*.patch; do [ -f "$p" ] && patch -p1 --quiet < "$p"; done
    # no translations (PeOS's texts are its own; their install fails here)
    sed_i "/subdir('po')/d" meson.build
    # the modules' folder is this package's: GLib's .pc gives it with the
    # build's sysroot in front with a newer pkgconf (3.0), without it with
    # an older one
    sed_i "s|^assert(gio_module_dir != .*|gio_module_dir = '$PREFIX/lib/gio/modules'|" meson.build
    grep -q "^gio_module_dir = '$PREFIX/lib/gio/modules'" meson.build
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Dgnutls=disabled -Dopenssl=enabled -Dlibproxy=disabled -Dgnome_proxy=disabled -Denvironment_proxy=disabled \
        -Dinstalled_tests=false -Dtests=false
    # only the static module: Meson links a shared one too, from the same
    # objects, and PeOS has no shared libraries
    meson compile -C _b -j "$JOBS" gioopenssl:static_library
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
    rm -rf "$DESTDIR$PREFIX/libexec" "$DESTDIR$PREFIX/lib/systemd" "$DESTDIR$PREFIX/share/dbus-1" \
        "$DESTDIR$PREFIX/share/locale"
}
