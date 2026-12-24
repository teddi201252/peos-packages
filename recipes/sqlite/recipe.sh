# SQLite (the amalgamation; sqlite.org publishes a SHA3-256, this is the
# file's SHA-256), with its own record locks (peos_file_lock below them: a
# program that dies leaves none). No WAL: it wants a file mapped shared and
# writable, which PeOS does not have; asked for, the journal stays as it is.
# As in Python's (userland/ports/cpython/build.sh)
name=sqlite
version=3.55.0
summary="SQLite: an SQL database in a file, the library and the sqlite3 shell"
license=blessing
url=https://www.sqlite.org/2026/sqlite-autoconf-3550000.tar.gz
sha256=1d9c4569215c99f8e8e1c4a8aa405a89105de45bb1ce010a6bfba9dfa74049e8

build() {
    set -- -DSQLITE_OMIT_LOAD_EXTENSION -DSQLITE_OMIT_WAL -DSQLITE_THREADSAFE=1 \
        -DSQLITE_ENABLE_FTS5 -DSQLITE_ENABLE_MATH_FUNCTIONS
    $CC $CFLAGS "$@" -c sqlite3.c -o sqlite3.o
    $AR rcs libsqlite3.a sqlite3.o
    $CC $CFLAGS "$@" shell.c sqlite3.o -o sqlite3
    mkdir -p "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/include" "$DESTDIR$PREFIX/lib/pkgconfig"
    cp sqlite3 "$DESTDIR$PREFIX/bin/"
    cp sqlite3.h sqlite3ext.h "$DESTDIR$PREFIX/include/"
    cp libsqlite3.a "$DESTDIR$PREFIX/lib/"
    printf 'prefix=%s\nlibdir=${prefix}/lib\nincludedir=${prefix}/include\n\nName: SQLite\nDescription: SQL database engine\nVersion: %s\nLibs: -L${libdir} -lsqlite3\nCflags: -I${includedir}\n' \
        "$PREFIX" "$version" > "$DESTDIR$PREFIX/lib/pkgconfig/sqlite3.pc"
}
