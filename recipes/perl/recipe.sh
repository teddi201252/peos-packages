# Perl 5.42, configured by perl-cross (its own Configure runs what it
# compiles, and builds a miniperl for this machine first). The patches:
# 0001, Perl: programs start with posix_spawn (system, `...`, a pipe opened
# to a program, IPC::Open3), PeOS has no fork; 0002, perl-cross: PeOS, and
# macOS as the machine that builds (no readelf, BSD sed). One static
# program, the modules in C inside it.
name=perl
version=5.42.3
summary="Perl 5.42, with its standard modules"
license="Artistic-1.0-Perl OR GPL-1.0-or-later"
license_file=Artistic
url=https://www.cpan.org/src/5.0/perl-5.42.3.tar.xz
sha256=c9387e1473a1866935cb047ece7c2e0a80767a3acdecb79d4a375f8a95970ddc
more_url=https://github.com/arsv/perl-cross/releases/download/1.6.5/perl-cross-1.6.5.tar.gz
more_sha256=81130cd4b8c6d9eb2a1959f37d44391a46ad6a6794fc41fed5441f74e85e3dd0
view=bin

build() {
    chmod -R u+w .
    patch -p1 --quiet < "$RECIPE/patches/0001-peos.patch"
    tar -xf "$MORE" -C ..
    # (1.6.5 came out before 5.42.3: its changes for 5.42.0 are the series')
    [ -d ../perl-cross-1.6.5/cnf/diffs/perl5-$version ] ||
        cp -R ../perl-cross-1.6.5/cnf/diffs/perl5-5.42.0 ../perl-cross-1.6.5/cnf/diffs/perl5-$version
    cp -R ../perl-cross-1.6.5/. .
    patch -p1 --quiet < "$RECIPE/patches/0002-perl-cross-peos-darwin.patch"
    # (perl-cross reads CC and CFLAGS as the target's by itself: these are said)
    local tools="${AR%ar}"
    env -u CC -u CXX -u AR -u RANLIB -u STRIP -u CFLAGS -u CXXFLAGS ./configure --mode=cross \
        --buildarch="$BUILD" --target="$HOST" --target-tools-prefix="$tools" --sysroot="$SYSROOT" --prefix="$PREFIX" --all-static \
        -Dcf_by=peos -Dcf_email=peos@localhost -Dmyhostname=peos -Dmydomain= -Dcf_time="Thu Jan  1 00:00:00 UTC 1970"
    env -u MAKEFLAGS -u CC -u CFLAGS make -j"$JOBS"
    env -u MAKEFLAGS make install.perl DESTDIR="$DESTDIR"
    "$STRIP" "$DESTDIR$PREFIX/bin/perl"
    # the modules with a part in C have their Perl part too
    local m
    for m in Cwd List/Util POSIX Fcntl IO/Handle Data/Dumper Storable Encode Socket File/Spec; do
        [ -n "$(find "$DESTDIR$PREFIX/lib" -path "*5.42.3/$m.pm" -o -path "*x86_64-peos/$m.pm")" ] || { echo "perl: no $m.pm"; return 1; }
    done
}
