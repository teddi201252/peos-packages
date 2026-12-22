# CPython 3.15, the port of userland/ports/cpython (with decimal, lzma,
# zstd, sqlite3 inside): it finds its library from where it is, so it runs
# from /packages/python/<version> as from /system/sdk/python
name=python
version=3.15.3
summary="Python 3.15 (CPython), with its standard library"
license=PSF-2.0
license_file=build/cpython/Python-3.15.3/LICENSE
source_dir=.
view=bin

build() {
    [ -x "$PEOS/build/cpython/root/system/sdk/python/bin/python3.15" ] || sh "$PEOS/userland/ports/cpython/build.sh" all
    mkdir -p "$DESTDIR$PREFIX"
    cp -R "$PEOS/build/cpython/root/system/sdk/python/." "$DESTDIR$PREFIX/"
    ln -sf python3.15 "$DESTDIR$PREFIX/bin/python3"
    ln -sf python3.15 "$DESTDIR$PREFIX/bin/python"
}
