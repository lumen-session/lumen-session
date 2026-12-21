#!/bin/bash
# Run the tests of repositories built and installed with build.sh.
#
#   ./test.sh PREFIX [COMPONENT...]        none: all
#
# RCDIR says where rc.xml went, when not PREFIX/etc/xdg/openbox.
set -u
. "$(dirname "$0")/lib.sh"
PREFIX=${1:?usage: ./test.sh PREFIX [COMPONENT...]}; shift
[ $# -gt 0 ] || set -- $(all_components)
failed=
for c in "$@"; do
    echo "==> $c"
    BUILD=$BUILD_ROOT/$c "$SRC/$c/tests/run.sh" "$PREFIX" || failed="$failed $c"
done
[ -z "$failed" ] && { echo "all passed"; exit 0; }
echo "FAILED:$failed"; exit 1
