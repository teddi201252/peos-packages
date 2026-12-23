# GStreamer's base plugins 1.28.10 (the release's SHA-256 file): its
# libraries (app, audio, fft, pbutils, tag, video, rtp, sdp...) and the
# plugins the web's media use: playback (playbin, decodebin3), typefind,
# app, the audio and video conversion, volume, audiomixer, Opus, the test
# sources (WebKit's pretend capture devices). Static;
# no OpenGL (the video is drawn on the CPU for now), no X11, ALSA, Orc.
name=gst-plugins-base
version=1.28.10
summary="GStreamer: the base plugins and libraries (app, audio, video, pbutils)"
license=LGPL-2.1-or-later
license_file=COPYING
url=https://gstreamer.freedesktop.org/src/gst-plugins-base/gst-plugins-base-1.28.10.tar.xz
sha256=b8794b37bf24ab961444a32e4584d80718ef46f6172b5894a1cff472703520ab
depends="gstreamer opus"
build_depends="gstreamer glib libffi pcre2 zlib opus"
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release -Dauto_features=disabled \
        -Dexamples=disabled -Dtests=disabled -Dnls=disabled -Ddoc=disabled -Dintrospection=disabled \
        -Dorc=disabled -Dgl=disabled -Dtools=disabled -Dapp=enabled -Daudioconvert=enabled -Daudiomixer=enabled \
        -Daudiorate=enabled -Daudioresample=enabled -Dplayback=enabled -Dtypefind=enabled -Dvideoconvertscale=enabled \
        -Dvideorate=enabled -Dvolume=enabled -Dgio=enabled -Dopus=enabled \
        -Daudiotestsrc=enabled -Dvideotestsrc=enabled
    # GLib's folders as they are on PeOS, not where they are while building
    sed_i "s|$PKW/depsroot||g" _b/config.h
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
