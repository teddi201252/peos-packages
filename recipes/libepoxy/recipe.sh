# libepoxy 1.5 (GNOME's SHA-256 file): the OpenGL and EGL entry points
# WebKit calls (1.0.0, phase 13). Static; EGL on, GLX and X11 off, no
# tests or documents. On PeOS it loads no library: EGL and OpenGL ES are
# Mesa's (libGL-peos, in the program), and patches/ finds every function
# by name through peos_egl_get_proc_address (Mesa's PeOS frontend,
# docs/webkit-port-plan.md, phase 7): a program links -lGL-peos after it.
# The EGL headers come from the mesa package.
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
    for p in "$RECIPE"/patches/*.patch; do [ -f "$p" ] && patch -p1 --quiet < "$p"; done
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Degl=yes -Dglx=no -Dx11=false -Dtests=false -Ddocs=false
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
