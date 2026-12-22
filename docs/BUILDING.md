# Building the packages

The recipes build against **PeOS's tree** (private): its cross toolchain
(`x86_64-peos-gcc`), its C library, and for some recipes the libraries
already ported there (`userland/ports/`: OpenSSL, FreeType, SDL3, Mesa,
OpenAL). A recipe that names `$PEOS` or a `userland/ports/...` folder
builds that port with the port's own `build.sh`, then packs what it
installed.

**PeOS's own repository is private, and stays private.** What is public:
PeOS's C library and its headers, in the
[Starlight App Kit](https://github.com/teddi201252/starlight-app-kit)
(`sdk/`), the toolchain's recipe (in
[peos-d2d](https://github.com/teddi201252/peos-d2d), `toolchain/`), and
the ports, each in its own repository. So this repository is to read and
to propose recipes; the packages themselves are built and published by
us, already built for PeOS, at `https://packages.peoverse.com/`.

## In PeOS's tree

These files are `packages/` there. One package, then all of them in the
order of their build dependencies, then the index:

```sh
tools/atlas/build_package.sh packages/recipes/zlib build/packages/out
make packages            # every recipe, its index in build/packages/out
make packages-sign       # the index signed with the packages' key
```

`build_package.sh` downloads the source (checked by its SHA-256), unpacks
it, applies `patches/`, runs `build()` with the cross toolchain, and packs
`$DESTDIR$PREFIX`, with a `package.ini` (name, version, summary, licence,
dependencies), into `<name>/<version>/<name>-<version>.tar.gz`. The archive
is the same byte for byte at every build.

A recipe built with Meson or CMake calls a helper of `build_package.sh`:
`meson_cross` writes Meson's cross file for PeOS (static libraries, the
build dependencies seen through their own `pkg-config`, GLib's Python
scripts run on the build machine), `cmake_cross` writes CMake's toolchain
file the same way. Both are in the recipes of GLib, libsoup, HarfBuzz,
libpng and the other libraries WebKit's port needs.

The packages are built on Linux and on macOS: a recipe edits a file with
`sed_i <script> <file>` (macOS and GNU spell `sed -i` differently). A file
installed outside `$PREFIX` stops the build.

## Trying a recipe

`make test-atlas` builds a few packages, serves them to PeOS in QEMU with a
key of the test's own, and installs and runs them there (lua, gcc against
zlib, git cloning over HTTPS). `make test-atlas-server` does the same with
the published packages, from `https://packages.peoverse.com/`.
