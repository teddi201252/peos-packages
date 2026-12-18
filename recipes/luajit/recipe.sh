# LuaJIT 2.1 (the commit of the LÖVE port, with its patch: PeOS is a POSIX
# target for LuaJIT), the JIT on: its pages RW then RX, so a program that
# uses it needs the "jit" capability. luajit, libluajit-5.1.a, the headers,
# luajit.pc and the jit.* modules
name=luajit
version=2.1.1794386141
summary="LuaJIT 2.1: Lua 5.1 with a just-in-time compiler"
license=MIT
license_file=COPYRIGHT
url=https://github.com/LuaJIT/LuaJIT/archive/63c8f1a9b479ba5518cf6a170ff7729178bc3cfd.tar.gz
sha256=8cad76f444b76001b7123dc626c5d0bfc24f1f790333737443345f7e6b41bb5f

build() {
    for p in "$PEOS"/userland/ports/love/patches/luajit/*.patch; do patch -p1 --quiet < "$p"; done
    local tc="$PEOS/build/toolchain/peos/bin/x86_64-peos-"
    lj() {
        env -u MAKEFLAGS make HOST_CC="cc" CROSS="$tc" TARGET_SYS=PeOS BUILDMODE=static \
            XCFLAGS="-DLUAJIT_DISABLE_PROFILE" TARGET_CFLAGS="-funwind-tables --sysroot=$SYSROOT" \
            PREFIX="$PREFIX" "$@"
    }
    lj -j"$JOBS"
    lj install DESTDIR="$DESTDIR"
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/lib/lua" "$DESTDIR$PREFIX/share/lua"
    find "$DESTDIR$PREFIX/lib" -name '*.so*' -delete
    "$STRIP" "$DESTDIR$PREFIX/bin/luajit-2.1."* 2>/dev/null || true
}
