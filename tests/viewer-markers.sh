#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
viewer=${OE_BUILD:-"$engine/build/release"}/apps/oe-viewer/oe-viewer
out=$(mktemp -d "$root/tests/.viewer-XXXXXXXX")
echo "Marker artifacts in $out"
"$root/tests/run.sh" prepare
cp -al "$root/tests/AUBMP-OECore" "$out/mod"
trap 'rm -rf "$out/mod"' EXIT
mission="$out/mod/Scripts/Game/Mission/fp_freeplay.script"
sed -i "s/^yaw = 0$/yaw = 90/" "$out/mod/Maps/freeplay.oemarkers.toml"
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::Every(0.5f, "MarkerProbe", fleet.GetObject(0));' "$mission"
cat "$root/tests/markers_probe.script" >>"$mission"
cd "$out"
"$viewer" --sim --size 1280x720 --graphics low --fire high --log-stubs --input "$root/tests/markers.input" "$game" "$out/mod" mod:Maps/freeplay.e4m >viewer.log 2>&1

if grep -E "script error:|--input:" viewer.log; then exit 1; fi
grep -F "ROTATED marker and home" viewer.log
grep -F "INTERRUPTED attachment=g_2 opening=1" viewer.log
grep -F "CLOSED attachment=g_2" viewer.log
