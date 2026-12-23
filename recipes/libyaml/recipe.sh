# libyaml 0.2.5 (the GitHub release; its SHA-256): YAML for Ruby's psych,
# which WebKit's generators read their settings with
# (docs/webkit-port-plan.md, question 10).
name=libyaml
version=0.2.5
summary="libyaml: reads and writes YAML"
license=MIT
license_file=License
url=https://github.com/yaml/libyaml/releases/download/0.2.5/yaml-0.2.5.tar.gz
sha256=c642ae9b75fee120b2d96c712538bd2cf283228d2337df2cf2988e3c02678ef4
view="include lib"

build() {
    cp "$CONFIG_SUB" config/config.sub
    ./configure --host="$HOST" --build="$BUILD" --prefix="$PREFIX" --enable-static --disable-shared
    make -j"$JOBS"
    make install DESTDIR="$DESTDIR"
    rm -f "$DESTDIR$PREFIX/lib/libyaml.la"
}
