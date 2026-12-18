# GLFW 3.4 with PeOS's platform (the Rift Ascend port's: userland/ports/rift/
# glfw/ and patches/glfw/): a window of Starlight with an OpenGL context of
# Mesa's peos_gl. libglfw3.a, the headers, CMake's and pkg-config's files
name=glfw
version=3.4
summary="GLFW 3: a window with OpenGL, its keyboard, mouse and controllers"
license=Zlib
license_file=LICENSE.md
url=https://github.com/glfw/glfw/archive/refs/tags/3.4.tar.gz
sha256=c038d34200234d071fae9345bc455e4a8f2f544ab60150765d7704e08f3dac01
depends=mesa
build_depends=mesa
view="include lib"

build() {
    patch -p1 --quiet < "$PEOS/userland/ports/rift/patches/glfw/0001-peos-platform.patch"
    cp "$PEOS/userland/ports/rift/glfw/peos_platform.h" "$PEOS/userland/ports/rift/glfw/peos_glfw.c" src/
    local t="$PEOS/build/packages/work/glfw/usr-stage"
    rm -rf "$t" build-peos
    cmake -S . -B build-peos -G "Unix Makefiles" -DCMAKE_TOOLCHAIN_FILE="$PEOS/userland/ports/d2decomped/toolchain-peos.cmake" \
        -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DGLFW_BUILD_X11=OFF -DGLFW_BUILD_WAYLAND=OFF \
        -DGLFW_BUILD_EXAMPLES=OFF -DGLFW_BUILD_TESTS=OFF -DGLFW_BUILD_DOCS=OFF -DGLFW_INSTALL=ON \
        -DCMAKE_INSTALL_PREFIX=/usr -DCMAKE_C_FLAGS="$CFLAGS $DEPS_CFLAGS"
    env -u MAKEFLAGS cmake --build build-peos -j"$JOBS"
    env -u DESTDIR DESTDIR="$t" cmake --install build-peos
    from_usr "$t"
    # its OpenGL is Mesa's; PeOS has no librt or libdl to link
    local pc="$DESTDIR$PREFIX/lib/pkgconfig/glfw3.pc"
    sed -e 's/^Requires.private:.*/Requires.private: peos-gl/' -e 's/^Libs.private:.*/Libs.private: -lm -lpthread/' "$pc" > "$pc.tmp"
    mv "$pc.tmp" "$pc"
}
