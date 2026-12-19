# PCRE2: Perl-compatible regular expressions (GLib's GRegex; the release's
# SHA-256 on GitHub). 8-bit only, no JIT.
name=pcre2
version=10.50
summary="PCRE2: Perl-compatible regular expressions"
license=BSD-3-Clause
license_file=LICENCE.md
url=https://github.com/PCRE2Project/pcre2/releases/download/pcre2-10.50/pcre2-10.50.tar.bz2
sha256=7fab184d17d8f24f52deb4eb3782af7484541913cbc75295c5d292b1cf9e1a1d
view="include lib"

build() {
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static \
        --enable-pcre2-8 --disable-pcre2-16 --disable-pcre2-32 --disable-jit --disable-pcre2grep-jit \
        --disable-pcre2grep-libz --disable-pcre2grep-libbz2 --disable-pcre2test-libedit --disable-pcre2test-libreadline
    env -u MAKEFLAGS make -j"$JOBS" libpcre2-8.la
    env -u MAKEFLAGS make install-libLTLIBRARIES install-includeHEADERS install-nodist_includeHEADERS \
        install-pkgconfigDATA DESTDIR="$DESTDIR"
    rm -f "$DESTDIR$PREFIX/lib/"*.la
}
