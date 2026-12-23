# GNU gperf 3.1 (ftp.gnu.org; the archive's SHA-256): perfect hash
# functions, WebKit's tables of names (docs/webkit-port-plan.md, question
# 10).
name=gperf
version=3.1
summary="GNU gperf: writes perfect hash functions"
license=GPL-3.0-or-later
license_file=COPYING
url=https://ftp.gnu.org/gnu/gperf/gperf-3.1.tar.gz
sha256=588546b945bba4b70b6a3a616e80b4ab466e3f33024a352fc2198112cdbb3ae2
view=bin

build() {
    # (its sources are older than C23, GCC 16's own language)
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" CFLAGS="$CFLAGS -std=gnu17" \
        CXXFLAGS="$CXXFLAGS -std=gnu++14"
    env -u MAKEFLAGS make -j"$JOBS" -C lib
    env -u MAKEFLAGS make -j"$JOBS" -C src
    mkdir -p "$DESTDIR$PREFIX/bin"
    "$STRIP" -o "$DESTDIR$PREFIX/bin/gperf" src/gperf
}
