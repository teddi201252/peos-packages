# Meson: writes the build of a program from its meson.build. All Python:
# mesonbuild/ and its command, run by Atlas's python (or the system's).
name=meson
version=1.13.0
summary="Meson: writes the build of a program from its meson.build"
license=Apache-2.0
license_file=COPYING
url=https://github.com/mesonbuild/meson/releases/download/1.13.0/meson-1.13.0.tar.gz
sha256=9c689a80a73bd51d98868f463f3554a64e4def838a609c2bfd223f048b0c2d02
depends="ninja python"
view=bin

build() {
    local d="$DESTDIR$PREFIX"
    mkdir -p "$d/bin" "$d/lib/meson"
    cp -R mesonbuild meson.py "$d/lib/meson/"
    printf '#!/bin/sh\nexec python3 "%s/lib/meson/meson.py" "$@"\n' "$PREFIX" > "$d/bin/meson"
    chmod +x "$d/bin/meson"
}
