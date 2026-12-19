# libxml2 2.15 (GNOME's SHA-256 file): XML and HTML for WebKit and
# libxslt (1.0.0, phase 13). Static, with zlib, without Python, ICU's
# encodings (WebKit converts text itself), LZMA or the programs.
name=libxml2
version=2.15.4
summary="libxml2: the XML and HTML library of GNOME"
license=MIT
license_file=Copyright
url=https://download.gnome.org/sources/libxml2/2.15/libxml2-2.15.4.tar.xz
sha256=98087fd181d9070724f3fbc65c7377db03038eb92bd882374daff44940138821
depends=zlib
build_depends=zlib
view="include lib"

build() {
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DBUILD_SHARED_LIBS=OFF -DLIBXML2_WITH_PYTHON=OFF -DLIBXML2_WITH_ICU=OFF \
        -DLIBXML2_WITH_LZMA=OFF -DLIBXML2_WITH_ZLIB=ON -DLIBXML2_WITH_PROGRAMS=OFF -DLIBXML2_WITH_TESTS=OFF \
        -DLIBXML2_WITH_DOCS=OFF -DLIBXML2_WITH_MODULES=OFF
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
    rm -rf "$DESTDIR$PREFIX/share/doc" "$DESTDIR$PREFIX/share/man"
}
