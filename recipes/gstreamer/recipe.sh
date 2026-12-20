# GStreamer 1.28.10 (the release's SHA-256 file): the core of the media
# framework, for WebKit's <video>, <audio>, MediaSource, Web Audio and
# WebRTC (1.0.0, phase 13; docs/webkit-port-plan.md, phase 6). Static and
# without the plugin registry: PeOS has no dlopen, a program registers the
# plugins it links (GST_PLUGIN_STATIC_REGISTER). No tools, no PTP helper.
name=gstreamer
version=1.28.10
summary="GStreamer: the multimedia framework (its core)"
license=LGPL-2.1-or-later
license_file=COPYING
url=https://gstreamer.freedesktop.org/src/gstreamer/gstreamer-1.28.10.tar.xz
sha256=041320e1889a998af84084546dbc4028d977727c4b9e247e67b6716dc0e597f8
depends="glib"
build_depends="glib libffi pcre2 zlib"
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release -Dauto_features=disabled \
        -Dexamples=disabled -Dtests=disabled -Dnls=disabled -Ddoc=disabled -Dintrospection=disabled \
        -Dregistry=false -Dptp-helper=disabled -Dcheck=disabled -Dlibunwind=disabled -Dlibdw=disabled \
        -Dbash-completion=disabled -Dtools=disabled -Dbenchmarks=disabled -Dcoretracers=disabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
