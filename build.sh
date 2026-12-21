#!/bin/bash
# Build and install Lumen's repositories into PREFIX (DESTDIR is honoured).
#
#   ./build.sh PREFIX [COMPONENT...]
#
# These and what they need; none: all. MESON_ARGS goes to each meson setup.
set -eu
. "$(dirname "$0")/lib.sh"
PREFIX=${1:?usage: ./build.sh PREFIX [COMPONENT...]}; shift
if [ $# -gt 0 ]; then list=$(closure "$@"); else list=$(all_components); fi
for c in $list; do
    echo "==> $c"
    b=$BUILD_ROOT/$c
    reconfigure=; [ -e "$b/build.ninja" ] && reconfigure=--reconfigure
    # shellcheck disable=SC2086 # MESON_ARGS is split on purpose
    meson setup $reconfigure "$b" "$SRC/$c" --prefix="$PREFIX" ${MESON_ARGS:-}
    meson compile -C "$b"
    meson install -C "$b" --no-rebuild
done
