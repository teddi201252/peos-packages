# OpenSSL 3.5 (libcrypto, libssl), the port of userland/ports/openssl
# (its patches and its target peos-x86_64): the libraries and the headers.
# The certificates are PeOS's (/system/config/ssl)
name=openssl
version=3.5.10
summary="OpenSSL 3.5: TLS and cryptography (libssl, libcrypto)"
license=Apache-2.0
license_file=build/openssl/openssl-3.5.10/LICENSE.txt
source_dir=.
view="include lib"

build() {
    sh "$PEOS/userland/ports/openssl/build.sh" fetch
    sh "$PEOS/userland/ports/openssl/build.sh" build
    local t="$PEOS/build/packages/work/openssl/usr-stage"
    rm -rf "$t"
    (cd "$PEOS/build/openssl/openssl-$version" && env -u MAKEFLAGS make install_dev DESTDIR="$t")
    from_usr "$t"
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/share/doc"
}
