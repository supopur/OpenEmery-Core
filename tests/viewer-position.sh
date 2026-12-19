#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
viewer=${OE_BUILD:-"$engine/build/release"}/apps/oe-viewer/oe-viewer
out=$(mktemp -d "$root/tests/.viewer-XXXXXXXX")
echo "Position artifacts in $out"
"$root/tests/run.sh" prepare
cp -al "$root/tests/AUBMP-OECore" "$out/mod"
trap 'rm -rf "$out/mod"' EXIT
mission="$out/mod/Scripts/Game/Mission/fp_freeplay.script"
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::Every(0.5f, "PositionProbe", fleet.GetObject(0));' "$mission"
cat "$root/tests/position_probe.script" >>"$mission"
cd "$out"
"$viewer" --sim --size 1280x720 --graphics low --fire high --log-stubs --input "$root/tests/position.input" "$game" "$out/mod" mod:Maps/freeplay.e4m >viewer.log 2>&1

awk '
/script error:|--input:/ { print; failed=1 }
/ADVISOR/ && (length(sequence) == 0 || $NF != last) { sequence = sequence "/" $NF; last=$NF }
/MARKER/ {
    facing = $(NF-1) " " $NF
    if (facing != previous) changes++
    previous = facing
    marker=1
}
/UNIT/ {
    if (!marker && changes == 3 && index($0, facing)) aligned=1
    marker=0
    if (/crew=0 alarm=1/ && aligned) outside=1
    if (/crew=2 alarm=1/ && outside) seated=1
    if (/crew=2 alarm=0/ && returning && /x=1.000000 y=0.000000/) available=1
}
/STATION state=1/ && outside { waiting=1 }
/STATION state=2/ && waiting && seated { returning=1 }
/STATION state=0/ && available {
    split($NF, field, "=")
    if (field[2]+0 < 500) parked=1
}
END {
    if (failed || sequence != "/000/100/010/001/000/100/000" || changes != 3 || !parked) {
        print "Check viewer.log", sequence, changes, aligned, outside, waiting, returning, parked
        exit 1
    }
    print "OECore positioning passed: advisor cycle, two heading changes, alignment, recall and parking"
}' viewer.log
