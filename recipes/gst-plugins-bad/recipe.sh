# GStreamer's bad plugins 1.28.10 (the release's SHA-256 file): its
# libraries the web's media use (codecparsers, mpegts) and the video
# parsers (vp9parse, av1parse, h264parse), subenc (WebVTT, the subtitles);
# for the calls (WebRTC),
# webrtcbin, DTLS (OpenSSL), SRTP (libsrtp) and SCTP (its own usrsctp, the
# data channels). Static; no Orc, no tools.
name=gst-plugins-bad
version=1.28.10
summary="GStreamer: the bad plugins (codec parsers, video parsers)"
license=LGPL-2.1-or-later
license_file=COPYING
url=https://gstreamer.freedesktop.org/src/gst-plugins-bad/gst-plugins-bad-1.28.10.tar.xz
sha256=d1f977b31a955f2e4056bf76e4140aedb6514dd4ac6cf827677053b6778b37ae
depends="gst-plugins-base libnice libsrtp openssl"
build_depends="gst-plugins-base gstreamer glib libffi pcre2 zlib opus openssl libsrtp libnice"
view="include lib"

build() {
    for p in "$RECIPE"/patches/*.patch; do [ -f "$p" ] && patch -p1 --quiet < "$p"; done
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release -Dauto_features=disabled \
        -Dexamples=disabled -Dtests=disabled -Dnls=disabled -Ddoc=disabled -Dintrospection=disabled \
        -Dorc=disabled -Dtools=disabled -Dgpl=disabled -Dvideoparsers=enabled -Dsubenc=enabled -Dopus=enabled -Dinter=enabled \
        -Dwebrtc=enabled -Ddtls=enabled -Dsrtp=enabled -Dsctp=enabled -Dsctp-internal-usrsctp=enabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
