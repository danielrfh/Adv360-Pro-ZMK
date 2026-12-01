#!/usr/bin/env bash

# Draws every layer of config/adv360.keymap with keymap-drawer
# (https://github.com/caksoylar/keymap-drawer) as adv360.svg, plus adv360.yaml, the
# legends it was drawn from. Usage: bin/draw.sh [folder]
#
# Without a folder, it writes to adv360-keymap-drawer in $TMPDIR, never to keymap-drawer/,
# and prints the SVG's path, so `open "$(bin/draw.sh)"` previews a change. CI runs it with
# keymap-drawer as the folder and commits the result, which KEYMAP.md shows. The legends
# are set in keymap_drawer.config.yaml. The first run installs keymap-drawer in
# ~/.cache/adv360-keymap-drawer ($XDG_CACHE_HOME instead of ~/.cache if that's set).

set -u

version=0.23.0

die() {
    echo "draw.sh: $*" >&2
    exit 1
}

[ $# -le 1 ] || {
    echo "Usage: bin/draw.sh [folder]" >&2
    exit 2
}
tmpdir=${TMPDIR:-/tmp}
tmpdir=${tmpdir%/}
out=${1:-$tmpdir/adv360-keymap-drawer}
mkdir -p "$out" || die "can't create $out"
out=$(cd "$out" && pwd) || exit 1
cd "$(dirname "$0")/.." || exit 1

venv=${XDG_CACHE_HOME:-$HOME/.cache}/adv360-keymap-drawer/$version
if [ ! -f "$venv/.installed" ]; then
    # keymap-drawer needs Python 3.12 or later, and some of the packages it uses have no
    # builds for 3.15 yet.
    python=
    for p in python3.13 python3.12 python3.14 python3; do
        if "$p" -c 'import sys; sys.exit(not (3, 12) <= sys.version_info[:2] <= (3, 14))' 2>/dev/null; then
            python=$p
            break
        fi
    done
    [ -n "$python" ] || die "needs Python 3.12, 3.13 or 3.14 to install keymap-drawer"
    echo "Installing keymap-drawer $version in $venv" >&2
    rm -rf "$venv"
    mkdir -p "$(dirname "$venv")" || die "can't create $(dirname "$venv")"
    "$python" -m venv "$venv" || die "$python couldn't create $venv"
    "$venv/bin/pip" install --quiet --disable-pip-version-check "keymap-drawer==$version" ||
        die "installing keymap-drawer failed"
    touch "$venv/.installed" || die "can't write to $venv"
fi

# Draw into a temporary folder first, so a failed run leaves the old drawing in place
work=$(mktemp -d "$tmpdir/adv360-draw.XXXXXX") || die "can't create a temporary folder"
trap 'rm -rf "$work"' EXIT
keymap=("$venv/bin/keymap" -c keymap_drawer.config.yaml)
"${keymap[@]}" parse -z config/adv360.keymap > "$work/adv360.yaml" ||
    die "keymap-drawer couldn't read config/adv360.keymap"
"${keymap[@]}" draw "$work/adv360.yaml" -d config/boards/arm/adv360/adv360-layouts.dtsi > "$work/adv360.svg" ||
    die "keymap-drawer couldn't draw config/adv360.keymap"

# For a binding it can't read, such as a macro, a tap-dance or "&once LG(X)",
# keymap-drawer shows the binding itself unless raw_binding_map gives it a legend.
unnamed=$("$venv/bin/python" - "$work/adv360.yaml" << 'EOF'
import re
import sys

import yaml

with open(sys.argv[1], encoding="utf-8") as f:
    keymap = yaml.safe_load(f)


def bindings(key):
    legends = key.values() if isinstance(key, dict) else [key]
    return [legend for legend in legends if isinstance(legend, str) and re.match(r"&\w", legend)]


for layer, keys in keymap["layers"].items():
    for position, key in enumerate(keys):
        for binding in bindings(key):
            print(f"{binding} ({layer} layer, key {position})")
for combo in keymap.get("combos", []):
    for binding in bindings(combo["k"]):
        print(f"{binding} (combo of keys {' and '.join(map(str, combo['p']))})")
EOF
) || die "couldn't check the legends"
while IFS= read -r binding; do
    [ -n "$binding" ] || continue
    if [ "${GITHUB_ACTIONS:-}" = true ]; then
        echo "::warning file=keymap_drawer.config.yaml,title=No legend::$binding has no legend in raw_binding_map, so the diagram shows the binding"
    else
        echo "draw.sh: $binding has no legend in raw_binding_map in keymap_drawer.config.yaml" >&2
    fi
done <<< "$unnamed"

mv -f "$work/adv360.yaml" "$work/adv360.svg" "$out/" || die "can't write to $out"
echo "$out/adv360.svg"
