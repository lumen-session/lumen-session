#!/bin/bash
# Clone the repositories of Lumen into components/, and bring those already there
# up to date. ./fetch.sh [COMPONENT...]: these and what they need; none: all.
# LUMEN_REF picks a branch or tag. LUMEN_NO_UPDATE=1 leaves existing clones alone.
#
# An existing clone only moves forward: it is left as it is when it has changes of
# its own, is on no branch, or its branch follows none or has gone another way.
set -eu
. "$(dirname "$0")/lib.sh"
if [ $# -gt 0 ]; then list=$(closure "$@"); else list=$(all_components); fi
mkdir -p "$SRC"
failed=

keep() { echo "fetch.sh: $1 left as it is: $2" >&2; }

# update NAME: fetch, go to LUMEN_REF if one is asked for, and fast-forward
update() {
    local dir=$SRC/$1
    [ -e "$dir/.git" ] || { keep "$1" "not a git clone"; return 0; }
    git -C "$dir" fetch --quiet --tags origin || return 1
    if [ -n "$(git -C "$dir" status --porcelain --untracked-files=no)" ]; then
        keep "$1" "it has changes not committed"; return 0
    fi
    if [ -n "${LUMEN_REF:-}" ]; then
        git -C "$dir" checkout --quiet "$LUMEN_REF" -- || return 1
    fi
    if ! git -C "$dir" symbolic-ref --quiet HEAD >/dev/null; then
        [ -n "${LUMEN_REF:-}" ] || keep "$1" "it is on no branch"
        return 0
    fi
    git -C "$dir" rev-parse --quiet --verify '@{upstream}' >/dev/null 2>&1 ||
        { keep "$1" "its branch follows no remote one"; return 0; }
    git -C "$dir" merge --quiet --ff-only '@{upstream}' >/dev/null 2>&1 ||
        keep "$1" "its branch and the remote one have gone different ways"
}

for c in $list; do
    if [ ! -e "$SRC/$c" ]; then
        git clone ${LUMEN_REF:+--branch "$LUMEN_REF"} "$ORG/$c.git" "$SRC/$c"
    elif [ -z "${LUMEN_NO_UPDATE:-}" ]; then
        update "$c" || failed="$failed $c"
    fi
done
[ -z "$failed" ] || { echo "fetch.sh: could not update:$failed (LUMEN_NO_UPDATE=1 builds what is there)" >&2; exit 1; }
