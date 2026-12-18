# OpenAL 1.1 on PeOS (userland/ports/openal: PeOS's own, on its sound
# service): libopenal.a, the AL headers, openal.pc; the licence of the
# Starlight App Kit, like libpeos
name=openal
version=1.1.0
summary="OpenAL 1.1: 3D sound for games, on PeOS's sound service"
license=LicenseRef-PeOS
source_dir=.
view="include lib"

build() {
    local P="$DESTDIR$PREFIX" o="$PEOS/build/packages/work/openal/al_peos.o"
    mkdir -p "$P/include" "$P/lib/pkgconfig"
    cp -R "$PEOS/userland/ports/openal/include/AL" "$P/include/"
    $CC $CFLAGS -c "$PEOS/userland/ports/openal/al_peos.c" -o "$o"
    "$AR" rcs "$P/lib/libopenal.a" "$o"
    cat > "$P/lib/pkgconfig/openal.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: OpenAL
Description: OpenAL 1.1 on PeOS's sound service
Version: $version
Libs: -L\${libdir} -lopenal -lpthread
Cflags: -I\${includedir}
PC
}
