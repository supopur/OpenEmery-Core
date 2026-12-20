#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
viewer=${OE_BUILD:-"$engine/build/release"}/apps/oe-viewer/oe-viewer
out=$(mktemp -d "$root/tests/.viewer-XXXXXXXX")
echo "Water artifacts in $out"
"$root/tests/run.sh" prepare
cp -al "$root/tests/AUBMP-OECore" "$out/mod"
trap 'rm -rf "$out/mod"' EXIT
mission="$out/mod/Scripts/Game/Mission/fp_freeplay.script"
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::Every(0.5f, "WaterProbe", fleet.GetObject(0));' "$mission"
scenario=${1:-water}
cat "$root/tests/${scenario}_probe.script" >>"$mission"
cd "$out"
"$viewer" --sim --size 1280x720 --graphics low --fire high --log-stubs --input "$root/tests/water.input" "$game" "$out/mod" mod:Maps/freeplay.e4m >viewer.log 2>&1

awk -v scenario="$scenario" '
/script error:|script warning:|--input:/ { print; failed=1 }
/PICKUP animation equipment=0/ { pickup=1 }
/PICKUP animation equipment=[1-9]/ { failed=1 }
/WATER tick=2 .*ports=4 pump=0 coupled=0 litres=2000/ { tank=1 }
/WATER tick=3[01] .*pump=1 coupled=1 litres=199[0-9].* flow=1[0-9][0-9]/ { cooling=1 }
/WATER tick=36 .*pump=1 coupled=1 .*flow=0\./ { closed=1 }
/WATER tick=40 .*pump=1 coupled=1 .*flow=1[0-9][0-9]/ { reopened=1 }
/WATER tick=43 .*pump=0 coupled=1 .*flow=0\./ { stopped=1 }
/WATER tick=51 .*pump=1 coupled=1/ { restarted=1 }
/WATER tick=53 .*pump=0 coupled=1 .*dead=1/ { casualty=1 }
/WATER tick=65 .*pump=0 coupled=0 .*equipment=0/ { stowed=1 }
/ATTACK tick=31 / { start=$NF }
/ATTACK tick=32 .*flow=80\./ && start == $NF { held=1 }
/ATTACK tick=4[6-9] .*flow=46\./ && start != $NF { repositioned=1 }
/ATTACK .*fire=1/ { burning=1 }
/ATTACK .*pump=1 coupled=1 .*flow=[1-8][0-9]\./ { attack=1 }
attack && /ATTACK .*pump=1 coupled=1 .*fire=0/ { suppressed=1 }
suppressed && /ATTACK .*pump=0 coupled=0 litres=2000.*seats=2/ { returned=1 }
END {
    ok = scenario == "attack" ? burning && attack && held && repositioned && suppressed && returned : pickup && tank && cooling && closed && reopened && stopped && restarted && casualty && stowed
    if (failed || !ok) { print "Check viewer.log for " scenario; exit 1 }
    print "OECore " scenario " passed"
}' viewer.log
