# libnice 0.1.24 (freedesktop.org's release; the archive's SHA-256): ICE,
# how the two ends of a call find a way to each other (STUN, TURN), with
# its GStreamer elements nicesrc and nicesink, which webrtcbin uses
# (WebKit's WebRTC, 1.0.0, phase 13). Static; OpenSSL for its crypto.
name=libnice
version=0.1.24
summary="libnice: ICE (RFC 8445), STUN and TURN, with GStreamer elements"
license=LGPL-2.1-or-later
license_file=COPYING
url=https://libnice.freedesktop.org/releases/libnice-0.1.24.tar.gz
sha256=cfb5e8e778534f2f5b3c6f4958a1eb057c6b95c537c0f100817a537cf5d64fcc
depends="glib openssl gstreamer"
build_depends="glib libffi pcre2 zlib openssl gstreamer gst-plugins-base"
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Dcrypto-library=openssl -Dgstreamer=enabled -Dgupnp=disabled -Dexamples=disabled -Dtests=disabled \
        -Dgtk_doc=disabled -Dintrospection=disabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
