#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
mod="$root/tests/testmod"
mode=${1:-smoke}
case "$mode" in
    smoke|full|play|sim|prepare) ;;
    *) echo "usage: tests/run.sh [smoke|full|sim|play|prepare]" >&2; exit 2 ;;
esac
if [ "$mode" = prepare ] || [ "$mode" = play ]; then
    "$root/tests/playground/prepare.sh"
    mod="$root/tests/AUBMP-OECore"
    [ "$mode" != prepare ] || exit 0
else
    rm -rf "$mod/Scripts/Game/Command/OECore" "$mod/Strings"
    cp -R "$root/Scripts/Game/Command/OECore" "$mod/Scripts/Game/Command/OECore"
    cp -R "$root/strings" "$mod/Strings"

    python3 -I "$root/tools/oecore_sync.py" --check "$root/Scripts" "$mod/Scripts"
fi

build=${OE_BUILD:-}
if [ -z "$build" ]; then
    for preset in check release dev; do
        dir="$engine/build/$preset"
        case "$mode" in
            play) exe="$dir/apps/oe-viewer/oe-viewer" ;;
            sim) exe="$dir/tests/oe_tests_script" ;;
            *) exe="$dir/apps/oe-tool/oe-tool" ;;
        esac
        if [ -x "$exe" ] && { [ -z "$build" ] || [ "$exe" -nt "$latest" ]; }; then
            build="$dir"
            latest="$exe"
        fi
    done
fi
if [ -z "$build" ] && [ -z "${OE_TOOL:-}" ]; then
    echo "Missing OpenEmery executable for $mode. Build it or set OE_BUILD." >&2
    exit 1
fi
tool=${OE_TOOL:-"$build/apps/oe-tool/oe-tool"}
case "$mode" in
    play) exec "$build/apps/oe-viewer/oe-viewer" --sim --audio "$game" "$mod" mod:Maps/freeplay.e4m ;;
    sim)
        [ -d "$game" ] || { echo "Set OE_GAME_DIR to the game directory" >&2; exit 1; }
        export OE_GAME_DIR="$game" OE_CORE_MOD="$mod"
        exec "$build/tests/oe_tests_script" '--test-case=OECore:*' ;;
esac
[ -x "$tool" ] || { echo "Build oe-tool or set OE_TOOL to its executable" >&2; exit 1; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/empty"
base="$tmp/empty"
if [ "$mode" = full ]; then base="$game"; fi
status=0
"$engine/tools/heavy.sh" "$tool" scripts "$base" "$mod" >"$tmp/report" || status=$?
cat "$tmp/report"
[ "$status" = 0 ] || exit "$status"
# oe-tool itself only fails on load failures. Enforce callback and registration checks too.
awk '
/^== / { mod = $2 == "testmod" }
mod && /^scripts / { loaded = $2+0 > 0 && $2+0 == $4+0 && $NF == 0 }
mod && /^calls into scripts/ { calls = $4+0 > 0 && $NF == 0 }
mod && /^command scripts/ { commands = $3+0 > 0 && $NF == 0 }
END { exit !(loaded && calls && commands) }
' "$tmp/report"
