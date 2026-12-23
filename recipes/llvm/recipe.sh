# LLVM and Clang 18.1.3 (the GitHub release; its SHA-256), the libraries only:
# what mesa_clc is made of, which turns OpenCL C into the shaders Mesa's
# Intel driver has inside (docs/webkit-port-plan.md, question 10: Mesa built
# inside PeOS). No code generator for any processor, no programs, static.
# The version is the one of Ubuntu 24.04, so that the shaders are the same.
name=llvm
version=18.1.3
summary="LLVM and Clang: their libraries, to build Mesa"
license="Apache-2.0 WITH LLVM-exception"
license_file=llvm/LICENSE.TXT
url=https://github.com/llvm/llvm-project/releases/download/llvmorg-18.1.3/llvm-project-18.1.3.src.tar.xz
sha256=2929f62d69dec0379e529eb632c40e15191e36f3bd58c2cb2df0413a0dc48651
view="include lib"

build() {
    local p common
    for p in "$RECIPE"/patches/*.patch; do [ -f "$p" ] && patch -p1 --quiet < "$p"; done
    common="-G Ninja -DCMAKE_BUILD_TYPE=Release -DLLVM_ENABLE_PROJECTS=clang -DLLVM_TARGETS_TO_BUILD= \
        -DLLVM_INCLUDE_TESTS=OFF -DLLVM_INCLUDE_BENCHMARKS=OFF -DLLVM_INCLUDE_EXAMPLES=OFF -DLLVM_INCLUDE_DOCS=OFF \
        -DLLVM_ENABLE_ZLIB=OFF -DLLVM_ENABLE_ZSTD=OFF -DLLVM_ENABLE_LIBXML2=OFF -DLLVM_ENABLE_TERMINFO=OFF \
        -DLLVM_ENABLE_LIBEDIT=OFF -DLLVM_ENABLE_LIBPFM=OFF -DLLVM_ENABLE_BINDINGS=OFF -DLLVM_ENABLE_PLUGINS=OFF \
        -DCLANG_ENABLE_ARCMT=OFF -DCLANG_ENABLE_STATIC_ANALYZER=OFF -DCLANG_PLUGIN_SUPPORT=OFF -DCLANG_INCLUDE_TESTS=OFF \
        -DLLVM_APPEND_VC_REV=OFF"
    # (LLVM asks this script what machine it is on, and it knows no PeOS)
    [ "$(uname -s)" != PeOS ] || printf '#!/bin/sh\necho %s\n' "$BUILD" > llvm/cmake/config.guess
    # first the two programs that write the tables, for this machine
    # shellcheck disable=SC2086
    env -u CC -u CXX -u CFLAGS -u CXXFLAGS -u AR -u RANLIB -u DESTDIR cmake -S llvm -B _host $common -DLLVM_ENABLE_THREADS=OFF
    env -u DESTDIR cmake --build _host -j "$JOBS" --target llvm-tblgen clang-tblgen
    # shellcheck disable=SC2086
    cmake -S llvm -B _b $common -DCMAKE_TOOLCHAIN_FILE="$(cmake_cross)" -DCMAKE_INSTALL_PREFIX="$PREFIX" \
        -DLLVM_TABLEGEN="$PWD/_host/bin/llvm-tblgen" -DCLANG_TABLEGEN="$PWD/_host/bin/clang-tblgen" \
        -DLLVM_NATIVE_TOOL_DIR="$PWD/_host/bin" \
        -DLLVM_HOST_TRIPLE=x86_64-unknown-linux-gnu -DLLVM_DEFAULT_TARGET_TRIPLE=x86_64-unknown-linux-gnu \
        -DLLVM_ENABLE_BACKTRACES=OFF -DLLVM_ENABLE_CRASH_OVERRIDES=OFF -DLLVM_ENABLE_PIC=OFF \
        -DLLVM_BUILD_TOOLS=OFF -DCLANG_BUILD_TOOLS=OFF -DLLVM_INCLUDE_UTILS=OFF \
        -DLLVM_DISTRIBUTION_COMPONENTS="llvm-headers;clang-headers;clang-resource-headers"
    # shellcheck disable=SC2046
    cmake --build _b -j "$JOBS" --target $(cat "$RECIPE/libs")
    DESTDIR="$DESTDIR" cmake --build _b --target install-distribution
    mkdir -p "$DESTDIR$PREFIX/lib"
    cp _b/lib/*.a "$DESTDIR$PREFIX/lib/"
}
