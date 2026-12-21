#!/bin/bash
# Clone the repositories of Lumen into components/ (those already there are left
# as they are). ./fetch.sh [COMPONENT...]: these and what they need; none: all.
# LUMEN_REF picks a branch or tag.
set -eu
. "$(dirname "$0")/lib.sh"
if [ $# -gt 0 ]; then list=$(closure "$@"); else list=$(all_components); fi
mkdir -p "$SRC"
for c in $list; do
    [ -e "$SRC/$c" ] || git clone ${LUMEN_REF:+--branch "$LUMEN_REF"} "$ORG/$c.git" "$SRC/$c"
done
