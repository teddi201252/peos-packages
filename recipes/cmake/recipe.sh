# CMake (the SHA-256 is Kitware's, in cmake-4.4.4-SHA-256.txt), with the
# libraries it needs inside: cmake, ctest, cpack. The patch: libuv (its
# way to run programs) starts them with posix_spawn and waits on their
# process descriptors, PeOS has no fork and no SIGCHLD. PeOS's platform
# file is the ports' one.
name=cmake
version=4.4.4
summary="CMake: writes the build of a program from its CMakeLists.txt"
license=BSD-3-Clause
license_file=LICENSE.rst
url=https://github.com/Kitware/CMake/releases/download/v4.4.4/cmake-4.4.4.tar.gz
sha256=bd24c30d80a7744ae84b845ff080cc8453b06c622ef01066564108e9cefc44cf
view=bin

build() {
    local p
    for p in "$RECIPE"/patches/*.patch; do patch -p1 --quiet < "$p"; done
    cp "$PEOS/userland/ports/d2decomped/cmake/Platform/PeOS.cmake" Modules/Platform/PeOS.cmake
    cmake -S . -B _b -G Ninja -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_USE_OPENSSL=OFF -DBUILD_TESTING=OFF -DBUILD_CursesDialog=OFF \
        -DBUILD_QtDialog=OFF -DCMake_BUILD_LTO=OFF
    cmake --build _b -j "$JOBS"
    DESTDIR="$DESTDIR" cmake --install _b --strip
    rm -rf "$DESTDIR$PREFIX/doc" "$DESTDIR$PREFIX/share/cmake-4.4/Help" "$DESTDIR$PREFIX/share/vim" \
        "$DESTDIR$PREFIX/share/emacs" "$DESTDIR$PREFIX/share/bash-completion"
}
