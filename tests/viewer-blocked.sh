#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
viewer=${OE_BUILD:-"$engine/build/release"}/apps/oe-viewer/oe-viewer
out=$(mktemp -d "$root/tests/.viewer-XXXXXXXX")
echo "OECore response artifacts in $out"
"$root/tests/run.sh" prepare
cp -al "$root/tests/AUBMP-OECore" "$out/mod"
trap 'rm -rf "$out/mod"' EXIT
# An existing short WAV exercises the one-shot channel only in the test copy.
sed -i "s|FX/car sounds/1_HLF_1/airhorn.wav|FX/Fuchsburg/AUF.wav|" "$out/mod/Config/oetables.toml"
mission="$out/mod/Scripts/Game/Mission/fp_freeplay.script"
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::After(0.5f, "PlaceTraffic", fleet.GetObject(0));' "$mission"
cat "$root/tests/blocked_probe.script" >>"$mission"
cd "$out"
"$viewer" --sim --size 1280x720 --graphics low --log-stubs --input "$root/tests/blocked.input" "$game" "$out/mod" mod:Maps/freeplay.e4m >viewer.log 2>&1
awk '
/script error:|--input:/ { print; failed=1 }
/BLOCKED by OECoreQueue/ { blocked=1 }
blocked && /TRAFFIC horn=1/ { sounded=1 }
END {
    if (failed || !sounded) exit 1
    print "OECore traffic passed: vehicle blockage triggered one-shot playback"
}' viewer.log
