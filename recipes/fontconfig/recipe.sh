# Fontconfig 2.18 (freedesktop's release; its SHA-256 file): finds the
# fonts WebKit's Skia draws with (1.0.0, phase 13). Over FreeType and
# Expat; static, without the tools, tests, documents or translations. The
# fonts it looks at by default: /system/fonts and Starlight's (which fonts
# WebKit gets is phase 5's).
name=fontconfig
version=2.18.4
summary="Fontconfig: finds and matches the fonts of the system"
license=HPND
license_file=COPYING
url=https://gitlab.freedesktop.org/api/v4/projects/890/packages/generic/fontconfig/2.18.4/fontconfig-2.18.4.tar.xz
sha256=95013637eff5f81d4871dd16cd098c273264c16d0f9f0b27cc43b81b2794bee3
depends="freetype expat"
build_depends="freetype expat"
view="include lib etc share"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Ddoc=disabled -Dtests=disabled -Dtools=disabled -Dcache-build=disabled -Dnls=disabled \
        -Dxml-backend=expat -Ddefault-fonts-dirs=/system/fonts,/starlight/fonts -Dcache-dir=/tmp/fontconfig
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
