# git 2.56 (kernel.org's signed SHA-256), HTTPS through curl: clone, pull
# and push over https://; no SSH (git@...) for now. PeOS has no fork: git
# starts its programs (git-*, the pager, the editor, hooks) with posix_spawn
# (patches/); and no daemons (NO_POSIX_GOODIES: maintenance stays in the
# foreground). Its templates and the git-* programs in its own libexec
name=git
version=2.56.1
summary="git: version control, local and over HTTPS"
license=GPL-2.0-only
license_file=COPYING
url=https://mirrors.edge.kernel.org/pub/software/scm/git/git-2.56.1.tar.xz
sha256=f0b0bf89264b9bd2e1c640363e7529643989da76281600473c50745cd34a607f
depends="curl openssl zlib"
build_depends="curl openssl zlib"
view=bin

build() {
    local p
    for p in "$RECIPE"/patches/*.patch; do [ -f "$p" ] && patch -p1 --quiet < "$p"; done
    local inc="" lib=""
    for p in $DEPS; do inc="$inc -I$p/include"; lib="$lib -L$p/lib"; done
    cat > config.mak <<MAK
CC = $CC
AR = $AR
CFLAGS = $CFLAGS -DCURL_STATICLIB $inc
LDFLAGS = $lib
prefix = $PREFIX
gitexecdir = libexec/git-core
template_dir = share/git-core/templates
sysconfdir = /system/config/git
HOST_CPU = x86_64
CURL_LDFLAGS = -lcurl -lssl -lcrypto -lz -lpthread
CURL_CONFIG = false
NO_PERL = YesPlease
NO_PYTHON = YesPlease
NO_TCLTK = YesPlease
NO_GETTEXT = YesPlease
NO_EXPAT = YesPlease
NO_INSTALL_HARDLINKS = YesPlease
INSTALL_SYMLINKS = YesPlease
NO_OPENSSL = YesPlease
NO_REGEX = YesPlease
NO_ICONV = YesPlease
NO_MMAP = YesPlease
NO_SVN_TESTS = YesPlease
NO_UNIX_SOCKETS = YesPlease
NO_IPV6 = YesPlease
NEEDS_LIBICONV =
SKIP_DASHED_BUILT_INS = YesPlease
NO_RUST = YesPlease
CSPRNG_METHOD = getentropy
NO_STRLCPY = YesPlease
NO_MEMMEM = YesPlease
NO_STRCASESTR = YesPlease
NO_STRUCT_ITIMERVAL = YesPlease
NO_POSIX_GOODIES = YesPlease
MAK
    # the system git is built for (config.mak.uname reads the build host's uname)
    local un="uname_S=PeOS uname_M=x86_64 uname_O=PeOS uname_R=1 uname_P=x86_64 uname_V=1"
    env -u MAKEFLAGS make $un -j"$JOBS" all
    env -u MAKEFLAGS make $un install DESTDIR="$DESTDIR"
    # what needs Perl or bash, which PeOS has not
    rm -rf "$DESTDIR$PREFIX/share/man" "$DESTDIR$PREFIX/share/gitweb" "$DESTDIR$PREFIX/share/perl5" \
        "$DESTDIR$PREFIX/share/bash-completion" "$DESTDIR$PREFIX/bin/git-cvsserver"
    local f
    for f in "$DESTDIR$PREFIX"/bin/* "$DESTDIR$PREFIX"/libexec/git-core/*; do
        [ -f "$f" ] && [ ! -L "$f" ] && head -c4 "$f" | grep -q ELF && "$STRIP" "$f"
    done
    return 0
}
