# Mesa 26.2 (OpenGL 4.x and OpenGL ES 3 through PeOS's GPU drivers), the
# port of userland/ports/mesa: libGL-peos.a with libdrm.a, the GL, GLES,
# EGL and KHR headers, peos_gl.h (a window's OpenGL context; EGL is in the
# same archive, docs/webkit-port-plan.md, phase 7) and peos-gl.pc. A
# program links -lGL-peos -ldrm -lz (pkg-config --libs peos-gl)
name=mesa
version=26.2.7
summary="Mesa: OpenGL for PeOS (libGL-peos), on the GPU or in software"
license=MIT
license_file=build/mesa/mesa-26.2.7/docs/license.rst
source_dir=.
depends=zlib
view="include lib"

build() {
    local M="$PEOS/build/mesa" P="$DESTDIR$PREFIX"
    # built here when missing, or older than a file of the port
    if [ ! -f "$M/libGL-peos.a" ] || [ ! -f "$M/drm/libdrm.a" ] ||
        [ -n "$(find "$PEOS/userland/ports/mesa" -type f -newer "$M/libGL-peos.a" | head -1)" ]; then
        bash "$PEOS/userland/ports/mesa/build.sh" all
    fi
    mkdir -p "$P/include/GL" "$P/include/KHR" "$P/lib/pkgconfig"
    cp "$M/mesa-$version/include/GL/gl.h" "$M/mesa-$version/include/GL/glext.h" "$P/include/GL/"
    cp "$M/mesa-$version/include/KHR/khrplatform.h" "$P/include/KHR/"
    # Khronos' EGL and OpenGL ES headers (libepoxy and WebKit include
    # them). In eglplatform.h PeOS gets the generic native types of the
    # other Unix systems (the port's patch 0008)
    mkdir -p "$P/include/EGL" "$P/include/GLES2" "$P/include/GLES3"
    cp "$M/mesa-$version/include/EGL/egl.h" "$M/mesa-$version/include/EGL/eglext.h" \
        "$M/mesa-$version/include/EGL/eglplatform.h" "$P/include/EGL/"
    grep -q '__peos__' "$P/include/EGL/eglplatform.h"
    cp "$M/mesa-$version/include/GLES2/"*.h "$P/include/GLES2/"
    cp "$M/mesa-$version/include/GLES3/"*.h "$P/include/GLES3/"
    cp "$M/mesa-$version/src/gallium/frontends/peos/peos_gl.h" "$P/include/"
    cp "$PEOS/userland/ports/mesa/drm/include/xf86drm.h" "$PEOS/userland/ports/mesa/drm/include/peos_drm.h" "$P/include/"
    # without their debugging symbols: 400 MB with them
    "$STRIP" --strip-debug -o "$P/lib/libGL-peos.a" "$M/libGL-peos.a"
    "$STRIP" --strip-debug -o "$P/lib/libdrm.a" "$M/drm/libdrm.a"
    cat > "$P/lib/pkgconfig/peos-gl.pc" <<PC
prefix=$PREFIX
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: peos-gl
Description: OpenGL on PeOS (Mesa) and peos_gl.h
Version: $version
Requires.private: zlib
Libs: -L\${libdir} -lGL-peos -ldrm -lz -lstdc++ -lm -lpthread
Cflags: -I\${includedir}
PC
}
