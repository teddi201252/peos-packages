# libepoxy 1.5 (GNOME's SHA-256 file): the OpenGL and EGL entry points
# WebKit calls (1.0.0, phase 13). Static; EGL on, GLX and X11 off, no
# tests or documents. It finds the GL library at run time: on PeOS the GPU
# is phase 7's (until then WebKit draws with the CPU). The EGL headers
# come from the mesa package.
name=libepoxy
version=1.5.10
summary="libepoxy: OpenGL and EGL function pointers, found for you"
license=MIT
license_file=COPYING
url=https://download.gnome.org/sources/libepoxy/1.5/libepoxy-1.5.10.tar.xz
sha256=072cda4b59dd098bba8c2363a6247299db1fa89411dc221c8b81b8ee8192e623
build_depends=mesa
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Degl=yes -Dglx=no -Dx11=false -Dtests=false -Ddocs=false
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
