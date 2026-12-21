# shared by fetch.sh, build.sh and test.sh
ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
ORG=${LUMEN_ORG:-https://github.com/lumen-session}
SRC=${LUMEN_SRC:-$ROOT/components}
BUILD_ROOT=${LUMEN_BUILD:-$ROOT/build}

all_components() { sed -n 's/^\([a-z-]*\):.*/\1/p' "$ROOT/components.txt"; }

# closure NAME...: them and all they need, each once
closure() {
    local -A seen=()
    local todo=("$@") out=() n line
    while [ ${#todo[@]} -gt 0 ]; do
        n=${todo[0]}; todo=("${todo[@]:1}")
        [ -n "${seen[$n]:-}" ] && continue
        line=$(grep "^$n:" "$ROOT/components.txt") || { echo "unknown component: $n" >&2; return 1; }
        seen[$n]=1; out+=("$n")
        todo+=(${line#*:})
    done
    printf '%s\n' "${out[@]}"
}
