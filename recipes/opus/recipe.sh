# libopus 1.5.2 (Xiph's release; the SHA-256 of its SHA256SUMS.txt): the
# Opus audio codec, for GStreamer's opusdec and opusenc (WebKit's media,
# 1.0.0, phase 13: YouTube's sound, the calls). The same version as
# Pegasus's port (userland/ports/opus). Static, without the programs.
name=opus
version=1.5.2
summary="libopus: the Opus audio codec (decoder and encoder)"
license=BSD-3-Clause
license_file=COPYING
url=https://downloads.xiph.org/releases/opus/opus-1.5.2.tar.gz
sha256=65c1d2f78b9f2fb20082c38cbe47c951ad5839345876e46941612ee87f9a7ce1
view="include lib"

build() {
    # PeOS's programs are built without the stack protector (no
    # __stack_chk_guard to link): opus's own -fstack-protector-strong out
    sed -i "s/additional_c_args += \['-fstack-protector-strong'\]/additional_c_args += []/" meson.build
    local cross
    cross="$(meson_cross)"
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release \
        -Dtests=disabled -Ddocs=disabled -Dextra-programs=disabled
    meson compile -C _b -j "$JOBS"
    DESTDIR="$DESTDIR" meson install -C _b --no-rebuild
}
