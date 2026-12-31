# PeOS packages

The recipes of **Atlas**, the package manager of PeOS: libraries and
command-line programs, already built for PeOS, installed with one command.
Apps with a window are on PeStore, not here.

## Using Atlas

In PeOS's Terminal:

```sh
atlas update            # the index of the packages, its signature checked
atlas search compress   # by name or summary
atlas info zlib
atlas install gcc zlib  # with what they need, dependencies first
atlas list              # what is installed, and what has a newer version
atlas upgrade           # everything to the index's versions
atlas remove zlib       # refused while an installed package needs it
```

Packages go in `/packages/<name>/<version>/`. The programs, headers and
libraries of every installed package are linked in one place,
`/packages/bin`, `/packages/include`, `/packages/lib` and
`/packages/lib/pkgconfig`, and the Terminal already looks there: `PATH`,
`C_INCLUDE_PATH`, `CPLUS_INCLUDE_PATH`, `LIBRARY_PATH`, `PKG_CONFIG_PATH`.
So after `atlas install gcc zlib`:

```sh
gcc hello.c -o hello -lz
```

Atlas installs nothing the signed index does not name: every archive is
checked against the index's SHA-256 before it is unpacked. An install is
unpacked beside the others and moved into place only when whole; an
interrupted one is cleaned by the next `atlas` (or `atlas repair`).

## Writing a recipe

A recipe is `recipes/<name>/recipe.sh`, a shell file (plain `sh`):

```sh
name=zlib
version=1.4
summary="Compression library: deflate, gzip and zlib streams"
license=Zlib
license_file=LICENSE        # copied into share/licenses/<name>/
url=https://zlib.net/zlib-1.4.tar.xz
sha256=4f11c512053d7bab8d9e9b89bde3575add3e4c50a383b42ef6cb837035fc5a7c
depends=                    # packages it needs to be used
build_depends=              # packages it needs to be built
view="include lib"          # the folders linked in /packages (bin include lib when not set)

build() {
    CHOST=$HOST ./configure --static --prefix="$PREFIX"
    make -j"$JOBS" libz.a
    make install DESTDIR="$DESTDIR"
}
```

`build()` runs in the unpacked source and installs into
`$DESTDIR$PREFIX`, where `PREFIX=/packages/<name>/<version>`: a `.pc` file
or a script that names its prefix names the right one. It has the
cross toolchain for PeOS in `$CC`, `$CXX`, `$AR`, `$RANLIB`, `$STRIP`,
`$HOST` (`x86_64-peos`), `$BUILD`, `$SYSROOT`, `$JOBS`; `$CONFIG_SUB`, a
`config.sub` that knows `peos` (the driver puts it in the source already);
and, for each build dependency, `-I` and `-L` in `$DEPS_CFLAGS` and
`$DEPS_LDFLAGS`.

A recipe's patches go in `recipes/<name>/patches/` (`$RECIPE/patches`).
A recipe of a port that installs for `/usr` (the ports of this tree) calls
`from_usr <dir>`: what is in `<dir>/usr` goes into `$DESTDIR$PREFIX`, and
its `.pc` files, `*-config` scripts and CMake files name `$PREFIX`.

PeOS links every program whole: libraries are static (`.a`), and a
package of a library is needed to build a program, not to run it. There is
no `fork`: a program that needs it is ported with `posix_spawn`.

A package built again from the same source (a library inside it has a fix)
gets `-1`, `-2`... after its version: `version=8.24.0-1`. Atlas takes it as
newer, and who has `8.24.0` receives it with `atlas upgrade`. With the same
number it never would.

## Building the packages

The recipes are built by the driver in PeOS's tree, with PeOS's cross
toolchain (see [docs/BUILDING.md](docs/BUILDING.md)). PeOS's own
repository is private: the packages are built and published by us, at
`https://packages.peoverse.com/`, and their index is signed with PeOS's
key. In PeOS's tree, where these files are `packages/`, one package and
then the index:

```sh
tools/atlas/build_package.sh packages/recipes/zlib build/packages/out
tools/atlas_index.py build/packages/out
```

The archive is the same byte for byte at every build (names in order,
dates 0, owner root, gzip without a date): a package rebuilt from its
recipe can be checked against the published index.

## Proposing a recipe

Open a pull request with `recipes/<name>/recipe.sh` (and its `patches/`,
if any). We build it, try it in PeOS and publish it; it is checked by
hand, so say what you tried. Programs with a window belong on PeStore,
with the [Starlight App Kit](https://github.com/teddi201252/starlight-app-kit).

## Licences

Each recipe builds software under its own licence, named in the recipe
and shipped in the package (`share/licenses/<name>/`). The recipes
themselves are under the MIT licence.
