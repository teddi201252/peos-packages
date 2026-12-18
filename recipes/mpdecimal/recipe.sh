# mpdecimal (bytereef.org's SHA-256): decimal arithmetic, Python's decimal
name=mpdecimal
version=4.0.1
summary="mpdecimal: correctly rounded decimal floating point"
license=BSD-2-Clause
license_file=COPYRIGHT.txt
url=https://www.bytereef.org/software/mpdecimal/releases/mpdecimal-4.0.1.tar.gz
sha256=96d33abb4bb0070c7be0fed4246cd38416188325f820468214471938545b1ac8
view="include lib"

build() {
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static --disable-cxx --disable-doc
    env -u MAKEFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share"
}
