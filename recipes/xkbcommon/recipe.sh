# libxkbcommon 1.13 (the project's tag on GitHub; the archive's SHA-256):
# keyboard keymaps and key symbols, WPE WebKit's keyboard (1.0.0, phase
# 13). Static; no X11, Wayland, registry, tools or documents.
name=xkbcommon
version=1.13.3
summary="xkbcommon: keyboard keymaps and key symbols"
license=MIT
license_file=LICENSE
url=https://github.com/xkbcommon/libxkbcommon/archive/refs/tags/xkbcommon-1.13.3.tar.gz
sha256=b50339154ec5351fe985cfa874cd3367e1e656b2688a1f23f3ed856fbb94d6f2
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Denable-x11=false -Denable-wayland=false -Denable-docs=false -Denable-tools=false \
        -Denable-xkbregistry=false -Denable-bash-completion=false
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
