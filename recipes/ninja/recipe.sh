# Ninja: runs the builds CMake and Meson write. Its own configure.py is
# not used: a C++ program of one folder, compiled here file by file (no
# "ninja -t browse", which wants to run Python as a server).
name=ninja
version=1.13.2
summary="Ninja: runs the builds CMake and Meson write"
license=Apache-2.0
license_file=COPYING
url=https://github.com/ninja-build/ninja/archive/refs/tags/v1.13.2.tar.gz
sha256=974d6b2f4eeefa25625d34da3cb36bdcebe7fbce40f4c16ac0835fd1c0cbae17
view=bin

build() {
    local f objs=""
    printf 'all: ninja\n%%.o: %%.cc\n\t$(CXX) $(CXXFLAGS) -std=c++17 -DNDEBUG -c $< -o $@\n' > peos.mk
    for f in src/*.cc; do
        case "$f" in *_test.cc | *_perftest.cc | *win32.cc | *.in.cc | src/test.cc | src/browse.cc | src/hash_collision_bench.cc) continue ;; esac
        objs="$objs ${f%.cc}.o"
    done
    printf 'ninja:%s\n\t$(CXX) -s $^ -o $@\n' "$objs" >> peos.mk
    env -u MAKEFLAGS make -f peos.mk -j"$JOBS"
    mkdir -p "$DESTDIR$PREFIX/bin"
    cp ninja "$DESTDIR$PREFIX/bin/ninja"
}
