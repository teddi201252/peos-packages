# SPIRV-Tools 2025.1 (Khronos' tag; the archives' SHA-256) with the
# SPIRV-Headers its DEPS file names: the linker and validator of SPIR-V
# mesa_clc uses (docs/webkit-port-plan.md, question 10: Mesa built inside
# PeOS). Static, the libraries only.
name=spirv-tools
version=2025.1
summary="SPIRV-Tools: reads, checks and links SPIR-V, to build Mesa"
license=Apache-2.0
license_file=LICENSE
url=https://github.com/KhronosGroup/SPIRV-Tools/archive/refs/tags/v2025.1.tar.gz
sha256=6a9313fa68e061d463f616357cd24cdf1c3a27d906ea791d7ba67dd1b6666a40
more_url=https://github.com/KhronosGroup/SPIRV-Headers/archive/09913f088a1197aba4aefd300a876b2ebbaa3391.tar.gz
more_sha256=6d4aad5a86d7d5af144747aee1d616f624897d64d842f282aca7777f84244318
view="include lib"

build() {
    tar -xf "$MORE" -C external
    mv external/SPIRV-Headers-* external/spirv-headers
    # PeOS as Linux for its CMake, which knows a few names only
    sed_i 's/^if("${CMAKE_SYSTEM_NAME}" STREQUAL "Linux")/if("${CMAKE_SYSTEM_NAME}" MATCHES "Linux|PeOS")/' CMakeLists.txt
    grep -q 'MATCHES "Linux|PeOS"' CMakeLists.txt
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_INSTALL_LIBDIR=lib -DSPIRV_SKIP_TESTS=ON -DSPIRV_SKIP_EXECUTABLES=ON \
        -DSPIRV_WERROR=OFF -DSPIRV_TOOLS_BUILD_STATIC=ON -DBUILD_SHARED_LIBS=OFF
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b
    rm -f "$DESTDIR$PREFIX"/lib/*-shared* "$DESTDIR$PREFIX"/lib/pkgconfig/SPIRV-Tools-shared.pc
}
