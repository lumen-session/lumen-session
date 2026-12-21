#!/bin/sh
# The source of the RPM: this repository and components/, in one tarball.
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
out=${1:?usage: dist/fedora/tarball.sh DIR}
version=$(sed -n "s/^  version: '\(.*\)',/\1/p" "$root/components/lumen-wm/meson.build")
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
top=$tmp/lumen-wm-$version
mkdir -p "$top/components" "$out"
git -C "$root" archive HEAD | tar -x -C "$top"
for c in "$root"/components/*; do
    mkdir "$top/components/$(basename "$c")"
    git -C "$c" archive HEAD | tar -x -C "$top/components/$(basename "$c")"
done
cp "$top/components/lumen-wm/COPYING" "$top/"
tar -czf "$out/lumen-wm-$version.tar.gz" -C "$tmp" "lumen-wm-$version"
