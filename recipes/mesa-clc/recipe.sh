# mesa_clc and vtn_bindgen2 of Mesa 26.2.7 (Mesa's release notes list its
# SHA-256): OpenCL C into the shaders Mesa's Intel driver has inside. Mesa
# runs them while it is built, on every machine; this package is the two
# programs for PeOS, so that Mesa is built there too
# (docs/webkit-port-plan.md, question 10). LLVM and Clang are in them.
name=mesa-clc
version=26.2.7
summary="mesa_clc: compiles the shaders inside Mesa, to build it"
license=MIT
license_file=docs/license.rst
url=https://archive.mesa3d.org/mesa-26.2.7.tar.xz
sha256=04294f75d22e9f61cd1e050206bc48b3d39366e788f1803a3368e3d5a872ce18
build_depends="llvm spirv-tools spirv-llvm-translator"
view=bin

# llvm-config, which Mesa asks what to link: the static libraries of the
# llvm package, in one group
llvm_config() {
    local l="$PKW/depsroot/packages/llvm" libs
    l="$l/$(ls "$l")"
    libs="$(cd "$l/lib" && ls libLLVM*.a libclang*.a | sed 's/^lib\(.*\)\.a$/-l\1/' | tr '\n' ' ')"
    cat > "$PKW/llvm-config" <<EOF
#!/bin/sh
for a; do case "\$a" in
    --version) echo 18.1.3 ;;
    --components) echo all all-targets analysis bitreader bitwriter core coroutines coverage engine executionengine frontenddriver frontendhlsl instcombine irreader libdriver linker lto mcdisassembler mcjit native option passes scalaropts target transformutils windowsdriver ;;
    --cppflags|--cxxflags|--cflags) echo "-I$l/include -D_GNU_SOURCE -D__STDC_CONSTANT_MACROS -D__STDC_FORMAT_MACROS -D__STDC_LIMIT_MACROS" ;;
    --ldflags) echo "-L$l/lib" ;;
    --libs) echo "-Wl,--start-group $libs-Wl,--end-group" ;;
    --system-libs) echo ;;
    --shared-mode) echo static ;;
    --libdir) echo "$l/lib" ;;
    --includedir) echo "$l/include" ;;
    --has-rtti) echo NO ;;
esac; done
EOF
    chmod +x "$PKW/llvm-config"
}

build() {
    local p cross
    for p in "$PEOS"/userland/ports/mesa/patches/*.patch; do patch -p1 --quiet < "$p"; done
    cp "$PEOS/userland/ports/mesa/include/peos_gl.h" src/gallium/frontends/peos/peos_gl.h
    # the port's small libdrm, made here: the sysroot may have none
    cp "$PEOS"/userland/ports/mesa/drm/include/*.h include/
    local f
    for f in xf86drm_peos syncobj_peos virtgpu_peos; do
        # shellcheck disable=SC2086
        $CC $CFLAGS -std=gnu11 -Iinclude -c "$PEOS/userland/ports/mesa/drm/$f.c" -o "$PKW/$f.o"
    done
    "$AR" rcs "$PKW/libdrm.a" "$PKW/xf86drm_peos.o" "$PKW/syncobj_peos.o" "$PKW/virtgpu_peos.o"
    sed_i "s|'-ldrm'|'$PKW/libdrm.a'|" meson.build
    grep -q "$PKW/libdrm.a" meson.build
    # the two programs for PeOS, not for the machine that builds them
    sed_i 's/native : not meson.can_run_host_binaries(),/native : false,/' src/compiler/clc/meson.build
    sed_i 's/native : not meson.can_run_host_binaries(),/native : false,/' src/compiler/spirv/meson.build
    cross="$(meson_cross)"
    llvm_config
    { echo '[binaries]'; echo "llvm-config = '$PKW/llvm-config'"; sed 1d "$cross"; } > "$cross.new" && mv "$cross.new" "$cross"
    # Mesa's Python modules, as its port gets them
    PYTHONPATH="$(sh "$PEOS/userland/ports/mesa/build.sh" pymods)"
    export PYTHONPATH
    meson setup _b --cross-file "$cross" --prefix="$PREFIX" --buildtype=release -Dcpp_rtti=false -Db_ndebug=true \
        -Dmesa-clc=enabled -Dinstall-mesa-clc=true -Dgallium-drivers= -Dvulkan-drivers= -Dplatforms= -Dglx=disabled \
        -Degl=disabled -Dgbm=disabled -Dllvm=enabled -Dshared-llvm=disabled -Dbuild-tests=false -Dtools= \
        -Dvalgrind=disabled -Dlibunwind=disabled -Dzstd=disabled -Dzlib=disabled -Dxmlconfig=disabled -Dopengl=false \
        -Dgles1=disabled -Dgles2=disabled -Dexpat=disabled -Dshader-cache=disabled -Dlmsensors=disabled
    ninja -C _b -j "$JOBS" src/compiler/clc/mesa_clc src/compiler/spirv/vtn_bindgen2
    mkdir -p "$DESTDIR$PREFIX/bin"
    "$STRIP" -o "$DESTDIR$PREFIX/bin/mesa_clc" _b/src/compiler/clc/mesa_clc
    "$STRIP" -o "$DESTDIR$PREFIX/bin/vtn_bindgen2" _b/src/compiler/spirv/vtn_bindgen2
}
