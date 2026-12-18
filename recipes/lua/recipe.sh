# Lua 5.4 (lua.org's SHA-256): the interpreter, luac and the library.
# PeOS's stdio has no flockfile (a FILE is not shared between threads
# here), and its setjmp keeps no signal mask: _setjmp is setjmp
name=lua
version=5.4.8
summary="Lua 5.4: the interpreter, its compiler and the library to embed it"
license=MIT
url=https://www.lua.org/ftp/lua-5.4.8.tar.gz
sha256=4f18ddae154e793e46eeab727c59ef1c0c0c2b744e7b94219710d76f530629ae

build() {
    env -u MAKEFLAGS make -j"$JOBS" -C src a lua luac CC="$CC" AR="$AR rcu" RANLIB="$RANLIB" \
        MYCFLAGS="$CFLAGS -DLUA_USE_POSIX -D'l_getc(f)=getc(f)' -D'l_lockfile(f)=((void)0)' -D'l_unlockfile(f)=((void)0)' -D_setjmp=setjmp -D_longjmp=longjmp" \
        MYLIBS="" ALL="a lua luac"
    mkdir -p "$DESTDIR$PREFIX/bin" "$DESTDIR$PREFIX/include" "$DESTDIR$PREFIX/lib" "$DESTDIR$PREFIX/share/licenses/lua"
    cp src/lua src/luac "$DESTDIR$PREFIX/bin/"
    cp src/lua.h src/luaconf.h src/lualib.h src/lauxlib.h src/lua.hpp "$DESTDIR$PREFIX/include/"
    cp src/liblua.a "$DESTDIR$PREFIX/lib/"
    sed -n '/^Copyright/,/^THE SOFTWARE/p' src/lua.h | sed 's/^\* *//' > "$DESTDIR$PREFIX/share/licenses/lua/LICENSE"
}
