# SPIRV-LLVM-Translator 18.1.8 (Khronos' tag for LLVM 18; the archives'
# SHA-256): LLVM's code written as SPIR-V, for mesa_clc
# (docs/webkit-port-plan.md, question 10: Mesa built inside PeOS). The
# library alone, compiled here: its CMake wants an installed LLVM with its
# programs. The headers are those of the spirv-tools recipe.
name=spirv-llvm-translator
version=18.1.8
summary="SPIRV-LLVM-Translator: LLVM's code as SPIR-V, to build Mesa"
license=NCSA
license_file=LICENSE.TXT
url=https://github.com/KhronosGroup/SPIRV-LLVM-Translator/archive/refs/tags/v18.1.8.tar.gz
sha256=99f9045cfac79e9f5951546949f1dd075062daa42e8e0afe80c8d67e139f9fe3
more_url=https://github.com/KhronosGroup/SPIRV-Headers/archive/09913f088a1197aba4aefd300a876b2ebbaa3391.tar.gz
more_sha256=6d4aad5a86d7d5af144747aee1d616f624897d64d842f282aca7777f84244318
build_depends=llvm
view="include lib"

build() {
    tar -xf "$MORE"
    # the sources its CMakeLists.txt lists, in a makefile
    local srcs
    srcs="$(sed -n '/^set(SRC_LIST/,/^)/p' lib/SPIRV/CMakeLists.txt | grep '\.cpp')"
    {
        echo "SRCS := $(echo $srcs)"
        echo 'OBJS := $(addprefix obj/,$(SRCS:.cpp=.o))'
        printf 'libLLVMSPIRVLib.a: $(OBJS)\n\trm -f $@ && $(AR) rcs $@ $^\n'
        printf 'obj/%%.o: lib/SPIRV/%%.cpp\n\t@mkdir -p $(dir $@)\n\t$(CXX) $(FLAGS) -c $< -o $@\n'
    } > peos.mk
    env -u MAKEFLAGS make -f peos.mk -j"$JOBS" FLAGS="$CXXFLAGS $DEPS_CFLAGS -std=c++17 -DNDEBUG -D_GNU_SOURCE \
        -D__STDC_CONSTANT_MACROS -D__STDC_FORMAT_MACROS -D__STDC_LIMIT_MACROS -fno-exceptions -fno-rtti -w \
        -Iinclude -I$(echo SPIRV-Headers-*)/include -Ilib/SPIRV -Ilib/SPIRV/libSPIRV -Ilib/SPIRV/Mangler"
    mkdir -p "$DESTDIR$PREFIX/include/LLVMSPIRVLib" "$DESTDIR$PREFIX/lib/pkgconfig"
    cp include/LLVMSPIRV* "$DESTDIR$PREFIX/include/LLVMSPIRVLib/"
    cp libLLVMSPIRVLib.a "$DESTDIR$PREFIX/lib/"
    # (the version of LLVM it is for: Mesa compares the two)
    printf 'prefix=%s\nlibdir=${prefix}/lib\nincludedir=${prefix}/include\n\nName: LLVMSPIRVLib\nDescription: LLVM and SPIR-V, one from the other\nVersion: 18.1.0.0\nLibs: -L${libdir} -lLLVMSPIRVLib\nCflags: -I${includedir}\n' \
        "$PREFIX" > "$DESTDIR$PREFIX/lib/pkgconfig/LLVMSPIRVLib.pc"
}
