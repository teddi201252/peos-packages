# FreeType 2.15, the port of userland/ports/freetype: the library, its
# headers and its CMake and pkg-config files (no zlib, PNG or HarfBuzz)
name=freetype
version=2.15.0
summary="FreeType: draws the letters of TrueType and OpenType fonts"
license=FTL
license_file=build/freetype/freetype-2.15.0/docs/FTL.TXT
source_dir=.
view="include lib"

build() {
    sh "$PEOS/userland/ports/freetype/build.sh" fetch
    sh "$PEOS/userland/ports/freetype/build.sh" build
    local t="$PEOS/build/packages/work/freetype/usr-stage"
    rm -rf "$t"
    DESTDIR="$t" cmake --install "$PEOS/build/freetype/peos"
    from_usr "$t"
}
