#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
viewer=${OE_BUILD:-"$engine/build/release"}/apps/oe-viewer/oe-viewer
out=$(mktemp -d "$root/tests/.viewer-XXXXXXXX")
echo "Hardware artifacts in $out"
"$root/tests/run.sh" prepare
cp -al "$root/tests/AUBMP-OECore" "$out/mod"
trap 'rm -rf "$out/mod"' EXIT
mission="$out/mod/Scripts/Game/Mission/fp_freeplay.script"
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::Every(0.5f, "HardwareProbe", fleet.GetObject(0));' "$mission"
cat "$root/tests/hardware_probe.script" >>"$mission"
cd "$out"
"$viewer" --sim --size 1280x720 --graphics low --fire high --log-stubs --input "$root/tests/hardware.input" "$game" "$out/mod" mod:Maps/freeplay.e4m >viewer.log 2>&1

awk '
/script error:|--input:/ { print; failed=1 }
/HLF mod:Prototypes\/Vehicles\/OECore\/OECore_HLF_1\.oeproto\.toml/ { native=1 }
/MARKERS map=1 vehicle=12 item=2/ { markers=1 }
/BAYS RightRear=1/ { manual=1 }
/door=1 moving=1 phase=1 generator=1/ { starting=1 }
starting && /phase=2 generator=1 mast=1 ready=1/ { raised=1 }
raised && /LIGHTS on=1/ { aimed=1 }
aimed && /phase=3 generator=1 mast=1 ready=0 seats=1/ { folding=1 }
folding && /phase=0 generator=0 mast=0 ready=0 seats=1/ { unplugged=1 }
unplugged && /BAYS RightRear=0/ { shut=1 }
shut && /door=0 moving=0 phase=0 generator=0 mast=0 ready=0 seats=2/ { aboard=1 }
END {
    if (failed || !native || !markers || !manual || !aboard) {
        print "Check viewer.log", markers, manual, starting, raised, aimed, folding, unplugged, shut, aboard
        exit 1
    }
    print "OECore hardware passed: marker inventory, shutters, generator, mast, stowage and boarding"
}' viewer.log
