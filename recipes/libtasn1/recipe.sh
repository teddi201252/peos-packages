# libtasn1 4.21 (ftp.gnu.org; the archive's SHA-256): ASN.1, which WebKit
# reads certificates' and keys' structures with for the Web Crypto API
# (1.0.0, phase 13). Static, the library only.
name=libtasn1
version=4.21.0
summary="libtasn1: ASN.1 structures in DER"
license=LGPL-2.1-or-later
license_file=COPYING
url=https://ftp.gnu.org/gnu/libtasn1/libtasn1-4.21.0.tar.gz
sha256=1d8a444a223cc5464240777346e125de51d8e6abf0b8bac742ac84609167dc87
view="include lib"

build() {
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static \
        --disable-doc --disable-valgrind-tests
    env -u MAKEFLAGS make -j"$JOBS" -C lib
    env -u MAKEFLAGS make -C lib install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/lib/"*.la
}
