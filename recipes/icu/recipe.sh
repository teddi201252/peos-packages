# ICU 79 (unicode-org's release; its SHA-512 file checked, this is the
# file's SHA-256): Unicode for WebKit and HarfBuzz (1.0.0, phase 13).
# Cross-built as ICU wants: first ICU for this machine (its tools make the
# data), then for PeOS with the data inside libicudata.a. icuuc, icui18n,
# icudata, static; no tools, tests, samples, icuio or layout.
name=icu
version=79.1
summary="ICU: Unicode, locales, collation and text boundaries"
license=Unicode-3.0
license_file=LICENSE
url=https://github.com/unicode-org/icu/releases/download/release-79.1/icu4c-79.1-sources.tgz
sha256=06fa63ecb521048f8082f12ad988f6b678d90cbd88aafce24cbc94902b191d99
view="include lib"

build() {
    # TARGET is a name ICU's makefiles use: one set in the shell (a kernel
    # cross compiler's) breaks them
    local s="$PWD/source"
    # PeOS is a platform of the Linux kind for ICU's makefiles (static
    # libraries, GCC's flags)
    sed_i 's/^\*-\*-linux\*|\*-\*-gnu|/*-*-peos*|*-*-linux*|*-*-gnu|/' "$s/configure"
    # (static for this machine too: PeOS, where it may be, has no shared ones)
    # (the data as an object file, written by ICU itself, on PeOS too)
    sed_i 's/^#if U_PLATFORM_IS_LINUX_BASED && U_HAVE_ELF_H/#if (U_PLATFORM_IS_LINUX_BASED || defined(__peos__) || defined(__APPLE__)) \&\& U_HAVE_ELF_H/' "$s/tools/toolutil/pkg_genc.cpp"
    grep -q 'defined(__APPLE__)) && U_HAVE_ELF_H' "$s/tools/toolutil/pkg_genc.cpp"
    sed_i 's/^#if defined(WINDOWS_WITH_MSVC) || U_PLATFORM_IS_LINUX_BASED$/& || defined(__peos__) || defined(__APPLE__)/' "$s/tools/toolutil/pkg_genc.h"
    grep -q 'LINUX_BASED || defined(__peos__) || defined(__APPLE__)' "$s/tools/toolutil/pkg_genc.h"
    sed_i 's/^#if U_PLATFORM_IS_LINUX_BASED$/& || defined(__peos__) || defined(__APPLE__)/' "$s/tools/pkgdata/pkgdata.cpp"
    grep -q 'LINUX_BASED || defined(__peos__) || defined(__APPLE__)' "$s/tools/pkgdata/pkgdata.cpp"
    # (and on a Mac, which has no elf.h: PeOS's; else it wrote the data as
    # 4,322 small objects, the same data in another archive)
    local elf=""
    if [ "$(uname -s)" = Darwin ]; then
        mkdir -p _elf && cp "$PEOS/userland/compat/include/elf.h" _elf/ && elf="CPPFLAGS=-I$PWD/_elf"
    fi
    mkdir -p _host _peos
    ( cd _host && env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u AR -u RANLIB -u DESTDIR -u TARGET \
        "$s/configure" --build="$BUILD" --enable-static --disable-shared --disable-tests --disable-samples --disable-extras --disable-icuio --disable-layoutex $elf \
        && env -u DESTDIR -u TARGET make -j"$JOBS" )
    ( cd _peos && "$s/configure" --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --with-cross-build="$PWD/../_host" \
        --enable-static --disable-shared --disable-tools --disable-tests --disable-samples --disable-extras \
        --disable-icuio --disable-layoutex --disable-dyload --with-data-packaging=static \
        && env -u TARGET make -j"$JOBS" && env -u TARGET make install )
    # the data, not the empty stand-in it is built with (32 MB)
    [ "$(wc -c < "$DESTDIR$PREFIX/lib/libicudata.a")" -gt 20000000 ] || { echo "icu: libicudata.a has no data"; return 1; }
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/lib/icu" "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/sbin"
}
