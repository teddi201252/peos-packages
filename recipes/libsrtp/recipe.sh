# libsrtp 2.8.3 (Cisco's tag; the archive's SHA-256): SRTP, the calls'
# encrypted sound and video, for GStreamer's srtp plugin (WebKit's WebRTC,
# 1.0.0, phase 13). Static; OpenSSL for AES-GCM.
name=libsrtp
version=2.8.3
summary="libsrtp: the Secure Real-time Transport Protocol"
license=BSD-3-Clause
license_file=LICENSE
url=https://github.com/cisco/libsrtp/archive/refs/tags/v2.8.3.tar.gz
sha256=dd658603493bfca0c66acee174c9655083a267f56f69d92a9d931300eb21b059
depends="openssl"
build_depends="openssl zlib"
view="include lib"

build() {
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Dcrypto-library=openssl -Dtests=disabled -Ddoc=disabled -Dfuzzer=disabled -Dpcap-tests=disabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
