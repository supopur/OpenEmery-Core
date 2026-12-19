#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
viewer=${OE_BUILD:-"$engine/build/release"}/apps/oe-viewer/oe-viewer
out=$(mktemp -d "$root/tests/.viewer-XXXXXXXX")
echo "Drill artifacts in $out"
"$root/tests/run.sh" prepare
cp -al "$root/tests/AUBMP-OECore" "$out/mod"
trap 'rm -rf "$out/mod"' EXIT
mission="$out/mod/Scripts/Game/Mission/fp_freeplay.script"
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::Every(1.0f, "DrillProbe", fleet.GetObject(0));' "$mission"
cat "$root/tests/drill_probe.script" >>"$mission"
cd "$out"
"$viewer" --sim --size 1280x720 --graphics low --fire high --log-stubs --input "$root/tests/drill.input" "$game" "$out/mod" mod:Maps/freeplay.e4m >viewer.log 2>&1

awk '
/script error:|--input:/ { print; failed = 1 }
/DRILL .*seated=0 smoke=1 firepoint=1 burning=0/ { outside = 1 }
outside && /GEAR held=1 stock=1/ { equipped = 1 }
equipped && /DRILL .*seated=0 smoke=0 .*burning=0/ { treated = 1 }
treated && /GEAR held=0 stock=2/ { stowed = 1 }
stowed && /DRILL .*seated=2/ { recalled = 1 }
recalled && /DRILL .*burning=1/ { ignited = 1 }
END {
    if (failed || !ignited) {
        print "Check viewer.log and stub-log.txt", "outside", outside+0, "equipped", equipped+0, "treated", treated+0, "stowed", stowed+0, "recalled", recalled+0, "ignited", ignited+0
        exit 1
    }
    print "OECore drill passed: smoke, equipment pickup, treatment, stock return, crew recall and ignition"
}' viewer.log
