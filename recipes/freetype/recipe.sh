# FreeType 2.15, the source of userland/ports/freetype: the library, its
# headers and its CMake and pkg-config files. With libpng: the letters of a
# colour font (the emoji, Noto Color Emoji) are PNG pictures, and without it
# they are not drawn. No bzip2, Brotli or HarfBuzz.
name=freetype
version=2.15.0
summary="FreeType: draws the letters of TrueType and OpenType fonts"
license=FTL
license_file=build/freetype/freetype-2.15.0/docs/FTL.TXT
source_dir=.
depends="libpng zlib"
build_depends="libpng zlib"
view="include lib"

build() {
    [ -d "$PEOS/build/freetype/freetype-2.15.0" ] || sh "$PEOS/userland/ports/freetype/build.sh" fetch
    local w="$PEOS/build/packages/work/freetype"
    rm -rf "$w/_png" "$w/usr-stage"
    cmake -S "$PEOS/build/freetype/freetype-2.15.0" -B "$w/_png" -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" \
        -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DCMAKE_INSTALL_PREFIX=/usr -DFT_REQUIRE_PNG=ON \
        -DFT_DISABLE_ZLIB=ON -DFT_DISABLE_BZIP2=ON -DFT_DISABLE_HARFBUZZ=ON -DFT_DISABLE_BROTLI=ON
    cmake --build "$w/_png" -j "$JOBS"
    DESTDIR="$w/usr-stage" cmake --install "$w/_png"
    from_usr "$w/usr-stage"
}
