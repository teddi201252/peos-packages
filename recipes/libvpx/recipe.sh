# libvpx 1.17.0 (the WebM project's tag; the archive's SHA-256): VP8 and VP9,
# for GStreamer's vp8dec, vp9dec and vp8enc (WebKit's media, 1.0.0, phase
# 13: YouTube's VP9, the calls' VP8). The same version as Pegasus's port
# (userland/ports/libvpx), with its x86 SIMD (NASM on the host); VP9 also
# at 10 and 12 bits (profile 2: YouTube sends it, and WebKit says it plays
# it); the VP8 encoder realtime only, no VP9 encoder. Static, without the
# programs.
name=libvpx
version=1.17.0
summary="libvpx: the VP8 and VP9 video codecs"
license=BSD-3-Clause
license_file=LICENSE
url=https://github.com/webmproject/libvpx/archive/refs/tags/v1.17.0.tar.gz
sha256=1020f184046187baa2985dbde38e0691f49c44088bca7a1842b0236c6081dc0a
view="include lib"

build() {
    # PeOS's toolchain is x86_64 with the System V ABI: libvpx's Linux target
    # (its assembly is the same), static, threads through libpeos-compat
    LD="$CC" ./configure --target=x86_64-linux-gcc --prefix="$PREFIX" --as=nasm \
        --enable-static --disable-shared --enable-vp8 --enable-vp9 --enable-vp8-encoder --disable-vp9-encoder --enable-vp9-highbitdepth \
        --enable-realtime-only --enable-multithread --disable-examples --disable-tools --disable-docs \
        --disable-unit-tests --disable-install-docs --disable-install-bins --disable-install-srcs
    make -j"$JOBS"
    make install DESTDIR="$DESTDIR"
}
