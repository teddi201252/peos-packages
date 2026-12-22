# SDL 3.4, the port of userland/ports/sdl3 (PeOS's video, audio, input and
# controller drivers): libSDL3.a, the headers with SDL_peos.h, and the
# CMake and pkg-config files. OpenGL through Mesa: the mesa package
name=sdl3
version=3.4.12
summary="SDL 3: windows, input, sound and controllers for games and apps"
license=Zlib
license_file=build/sdl3/SDL3-3.4.12/LICENSE.txt
source_dir=.
view="include lib"

build() {
    sh "$PEOS/userland/ports/sdl3/build.sh" build
    local t="$PEOS/build/packages/work/sdl3/usr-stage"
    rm -rf "$t"
    env -u DESTDIR cmake --install "$PEOS/build/sdl3/build" --prefix "$t/usr"
    cp "$PEOS/userland/ports/sdl3/include/SDL_peos.h" "$t/usr/include/SDL3/"
    from_usr "$t"
    rm -rf "$DESTDIR$PREFIX/share/licenses/SDL3"
}
