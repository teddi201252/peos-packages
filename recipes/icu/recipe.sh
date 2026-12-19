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
    sed -i 's/^\*-\*-linux\*|\*-\*-gnu|/*-*-peos*|*-*-linux*|*-*-gnu|/' "$s/configure"
    mkdir -p _host _peos
    ( cd _host && env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u AR -u RANLIB -u DESTDIR -u TARGET \
        "$s/configure" --disable-tests --disable-samples --disable-extras --disable-icuio --disable-layoutex \
        && env -u DESTDIR -u TARGET make -j"$JOBS" )
    ( cd _peos && "$s/configure" --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --with-cross-build="$PWD/../_host" \
        --enable-static --disable-shared --disable-tools --disable-tests --disable-samples --disable-extras \
        --disable-icuio --disable-layoutex --disable-dyload --with-data-packaging=static \
        && env -u TARGET make -j"$JOBS" && env -u TARGET make install )
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/lib/icu" "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/sbin"
}
