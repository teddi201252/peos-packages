# GStreamer's good plugins 1.28.10 (the release's SHA-256 file): what the
# web's media use: WebM (matroska), MP4 (isomp4), VP8 and VP9 (libvpx),
# the audio parsers, MP3 (mpg123), WAV, interleave (Web Audio), level (how loud a call's voice is), RTP and its manager (the
# calls, with DTMF and G.711: dtmf, law), autodetect, audiofx (scaletempo:
# the playback rate). Static; no Orc.
name=gst-plugins-good
version=1.28.10
summary="GStreamer: the good plugins (WebM, MP4, VP8 and VP9, RTP)"
license=LGPL-2.1-or-later
license_file=COPYING
url=https://gstreamer.freedesktop.org/src/gst-plugins-good/gst-plugins-good-1.28.10.tar.xz
sha256=1d5b4eadb355abebc73007431040802697331f50800b301369dcdbe1435ecd80
depends="gst-plugins-base libvpx mpg123"
build_depends="gst-plugins-base gstreamer glib libffi pcre2 zlib opus libvpx mpg123"
view="include lib"

build() {
    for p in "$RECIPE"/patches/*.patch; do [ -f "$p" ] && patch -p1 --quiet < "$p"; done
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release -Dauto_features=disabled \
        -Dexamples=disabled -Dtests=disabled -Dnls=disabled -Ddoc=disabled \
        -Dorc=disabled -Dasm=disabled -Dmatroska=enabled -Disomp4=enabled -Dvpx=enabled -Daudioparsers=enabled \
        -Dwavparse=enabled -Dinterleave=enabled -Drtp=enabled -Drtpmanager=enabled -Dautodetect=enabled \
        -Did3demux=enabled -Daudiofx=enabled -Ddtmf=enabled -Dlaw=enabled -Dmpg123=enabled -Dlevel=enabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
