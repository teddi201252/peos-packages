# curl 8 with OpenSSL and zlib: the program, libcurl.a and its headers. The
# certificates of the authorities are PeOS's (/system/certs/mozilla.pem)
name=curl
version=8.24.0
summary="curl: transfers with URLs (HTTP, HTTPS, FTP...), the program and libcurl"
license=curl
license_file=COPYING
url=https://curl.se/download/curl-8.24.0.tar.xz
sha256=fc2186817a3966cc99567da5d7284bcd5ed0538d654a634f666ebeeeebe4b174
depends="openssl zlib"
build_depends="openssl zlib"

build() {
    local ssl zl d
    for d in $DEPS; do case "$d" in */openssl/*) ssl="$d" ;; */zlib/*) zl="$d" ;; esac; done
    CPPFLAGS="$DEPS_CFLAGS" LDFLAGS="$DEPS_LDFLAGS" LIBS="-lpthread" ./configure --host="$HOST" --build="$BUILD" \
        --prefix="$PREFIX" --disable-shared --enable-static \
        --with-openssl="$ssl" --with-zlib="$zl" --with-ca-bundle=/system/certs/mozilla.pem --without-ca-path \
        --without-libpsl --without-nghttp2 --without-nghttp3 --without-ngtcp2 --without-brotli --without-zstd \
        --without-libidn2 --without-librtmp --without-libssh2 --without-gssapi \
        --disable-ldap --disable-ldaps --disable-rtsp --disable-dict --disable-telnet --disable-tftp \
        --disable-pop3 --disable-imap --disable-smb --disable-smtp --disable-gopher --disable-mqtt \
        --disable-threaded-resolver --disable-ipv6 --disable-unix-sockets --disable-docs --disable-manual
    env -u MAKEFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/share/aclocal" "$DESTDIR$PREFIX/lib/libcurl.la"
    rm -f "$DESTDIR$PREFIX/bin/wcurl"
    "$STRIP" "$DESTDIR$PREFIX/bin/curl"
    # curl-config and libcurl.pc name the dependencies' build folders: the view's
    local f
    for f in "$DESTDIR$PREFIX/bin/curl-config" "$DESTDIR$PREFIX/lib/pkgconfig/libcurl.pc"; do
        sed -e "s#-L$ssl/lib#-L/packages/lib#g" -e "s#-L$zl/lib#-L/packages/lib#g" -e "s#-I$ssl/include##g" \
            -e "s#-I$zl/include##g" "$f" > "$f.tmp" && cat "$f.tmp" > "$f" && rm -f "$f.tmp"
    done
}
