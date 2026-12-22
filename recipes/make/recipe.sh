# GNU make, the port of userland/ports/make (its build.sh fetches, checks
# and patches the source)
name=make
version=4.4.1
summary="GNU make: builds programs from their Makefile"
license=GPL-3.0-or-later
license_file=build/make/make-4.4.1/COPYING
source_dir=.
view=bin

build() {
    sh "$PEOS/userland/ports/make/build.sh" all
    mkdir -p "$DESTDIR$PREFIX/bin"
    cp "$PEOS/build/make/out/make" "$DESTDIR$PREFIX/bin/make"
}
