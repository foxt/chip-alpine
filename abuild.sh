#!/bin/sh -ex

PKG=$1
[ -n "$PKG" ] || { echo "usage: $0 <package>" >&2; exit 1; }


export PACKAGER_PRIVKEY="$(ls /build/keys/*.rsa)"
echo "Using PACKAGER_PRIVKEY: $PACKAGER_PRIVKEY"
cp $PACKAGER_PRIVKEY.pub /etc/apk/keys/

mkdir -p /home/abuild/.local/share/abuild/alpine-pkgs
chown -R abuild:abuild /home/abuild/.local/share/abuild/alpine-pkgs

su abuild -c "cd /build/alpine-pkgs/$PKG && abuild -r"