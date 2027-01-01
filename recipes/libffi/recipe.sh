# libffi: calls to C functions whose types are known only while running
# (GLib's closures; the release's SHA-256 on GitHub)
name=libffi
version=3.8.3-1   # -1: the same source, with closures that work on PeOS
summary="libffi: calls and closures to C functions known only at run time"
license=MIT
license_file=LICENSE
url=https://github.com/libffi/libffi/releases/download/v3.8.3/libffi-3.8.3.tar.gz
sha256=ec4eced49619165c5a18a66b00a0a501250e74eb1b0e7b6547c8beabf95a98e2
view="include lib"

build() {
    # closures without memory both writable and executable (patches/)
    for p in "$RECIPE"/patches/*.patch; do patch -p1 --quiet < "$p"; done
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --disable-shared --enable-static \
        --disable-docs --disable-multi-os-directory --disable-builddir
    env -u MAKEFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share" "$DESTDIR$PREFIX/lib/libffi.la"
}
