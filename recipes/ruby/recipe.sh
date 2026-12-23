# Ruby 4.0: WebKit's generators are written in it (docs/webkit-port-plan.md,
# question 10). One static program with its extensions in C inside it (PeOS
# has no shared libraries), its library and the bundled gems all in Ruby.
# The patch: programs start with posix_spawn (system, `...`, IO.popen,
# Open3), PeOS has no fork; a thread that waits in a call is not woken by a
# signal, PeOS has none. Without YJIT and ZJIT (they want Rust).
name=ruby
version=4.0.10
summary="Ruby 4.0, with its standard library"
license="Ruby OR BSD-2-Clause"
license_file=COPYING
url=https://cache.ruby-lang.org/pub/ruby/4.0/ruby-4.0.10.tar.xz
sha256=1537f7a6003c436546ecab6b48b6e7725a9af2328f45a8af7f42f41c5df90ab8
build_depends="libyaml zlib"
view=bin

build() {
    # (the install runs this Ruby's own library, Pathname among it: with an
    # older one it stops at the end of the build)
    ruby -e 'exit RUBY_VERSION.start_with?("4.0.")' ||
        { echo "ruby: it is built by a Ruby 4.0, here there is: $(ruby -v 2>&1) (sh tools/host_tools.sh makes one)"; return 1; }
    patch -p1 --quiet < "$RECIPE/patches/0001-peos.patch"
    cp "$CONFIG_SUB" tool/config.sub
    # extensions for Ruby's own tests, the one that is all fork (pty), socket
    # and openssl (not yet; with an OpenSSL left in the sysroot by another port
    # it went in, on that machine only: 2026-12-24), and the gems with a part
    # in C: a shared library each
    rm -rf ext/-test- ext/pty ext/socket ext/openssl
    local g d yaml zlib
    for g in bigdecimal-4.0.1 debug-1.11.1 fiddle-1.1.8 nkf-0.2.0 racc-1.8.1 rbs-3.10.0 syslog-0.3.0 win32ole-1.9.2; do
        [ -f "gems/$g.gem" ] || { echo "ruby: no gem $g"; return 1; }
        rm -rf "gems/$g.gem" ".bundle/gems/$g" ".bundle/specifications/$g.gemspec"
        sed_i "/^${g%-*} /d" gems/bundled_gems   # (make unpacks what is named here)
    done
    for d in $DEPS; do case "$d" in */libyaml/*) yaml=$d ;; */zlib/*) zlib=$d ;; esac; done
    # PeOS's C library has no -lc: with it no extension's check would link
    sed_i 's/^    DLDLIBS="${DLDLIBS:+$DLDLIBS }-lc"$/    :/' configure
    ! grep -q 'DLDLIBS }-lc' configure
    # (fork is there in libpeos-compat, and says it cannot; no tables of
    # shared libraries to name a crash's functions from; no descriptors of
    # folders, which Dir[] would go by; what a cross configure cannot try, said)
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --with-baseruby="$(command -v ruby)" \
        --disable-shared --with-static-linked-ext --disable-dln --disable-yjit --disable-zjit \
        --disable-install-doc --without-gmp --with-coroutine=amd64 --with-mantype=man --without-git \
        NM="${AR%ar}nm" OBJDUMP="${AR%ar}objdump" OBJCOPY="${AR%ar}objcopy" LD="${AR%ar}ld" AS="${AR%ar}as" \
        --with-libyaml-dir="$yaml" --with-zlib-dir="$zlib" \
        optflags=-O2 debugflags= \
        ac_cv_func_fork=no ac_cv_func_fork_works=no ac_cv_func_vfork=no \
        ac_cv_func_fdopendir=no ac_cv_func_dirfd=no ac_cv_func_fchdir=no \
        ac_cv_header_elf_h=no ac_cv_func_dladdr=no ac_cv_func_memcmp_working=yes
    env -u MAKEFLAGS make -j"$JOBS"
    # (an extension that does not build is left out without an error)
    for g in date_core digest/md5 digest/sha1 digest/sha2 erb/escape etc io/console json/ext/parser json/ext/generator \
        psych stringio strscan zlib; do
        grep -q "\"$g\"" ext/extinit.c || { echo "ruby: no extension $g"; return 1; }
    done
    # (Homebrew's Ruby says where its gems go in this file, and the install
    # would put these there too: an empty one is found first)
    local own="rubygems/defaults/operating_system.rb"
    mkdir -p lib/rubygems/defaults && : > "lib/$own"
    env -u MAKEFLAGS RUBYLIB="$PWD/lib" make install DESTDIR="$DESTDIR" \
        INSTRUBY='$(SUDO) $(INSTRUBY_ENV) $(MINIRUBY) -I$(srcdir)/lib -r./$(arch)-fake $(tooldir)/rbinstall.rb'
    rm -r "$DESTDIR$PREFIX/lib/ruby/4.0.0/rubygems/defaults"
    rm -rf "$DESTDIR$PREFIX/share/man"   # (compressed only where there is a gzip)
    "$STRIP" "$DESTDIR$PREFIX/bin/ruby"
    # who built it is not in the package: the compiler of the ports SDK is
    # x86_64-peos-gcc in the PATH, here and there
    local rc="$DESTDIR$PREFIX/lib/ruby/4.0.0/x86_64-peos/rbconfig.rb"
    sed -e "s#${CC%% *}#x86_64-peos-gcc#g" -e "s#${CXX%% *}#x86_64-peos-g++#g" -e "s#${AR%ar}#x86_64-peos-#g" \
        -e "s# --sysroot=$SYSROOT##g" -e 's# -ffile-prefix-map=[^ "]*##g' \
        -e 's#^\(  CONFIG\["configure_args"\] = \).*#\1""#' -e 's#^\(  CONFIG\["build[a-z_]*"\] = \).*#\1"x86_64-pc-peos"#' \
        -e 's#^\(  CONFIG\["INSTALL"\] = \).*#\1"install -c"#' -e 's#^\(  CONFIG\["CHDIR"\] = \).*#\1"cd"#' \
        -e 's#^\(  CONFIG\["SHELL"\] = \).*#\1"/bin/sh"#' -e 's#^\(  CONFIG\["M[AKE]*DIR[S_P]*"\] = \).*#\1"mkdir -p"#' \
        -e 's#^\(  CONFIG\["RMDIR"\] = \).*#\1"rmdir"#' -e 's#^\(  CONFIG\["RMDIRS"\] = \).*#\1"rmdir -p"#' \
        -e 's#^\(  CONFIG\["ECHO_N"\] = \).*#\1"-n"#' -e 's#^\(  CONFIG\["ECHO_C"\] = \).*#\1""#' "$rc" > rbconfig.new
    cat rbconfig.new > "$rc"
    ! grep -n "$PEOS\|darwin\|linux\|homebrew" "$rc" || { echo "ruby: rbconfig.rb names the machine that built it"; return 1; }
}
