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
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::Every(0.5f, "ResponseProbe", fleet.GetObject(0));' "$mission"
sed -i '/GameObjectList fleet =/a\        if (fleet.GetNumObjects() > 0) OETimer::After(26.0f, "TrafficProbe", fleet.GetObject(0), 0);' "$mission"
cat "$root/tests/response_probe.script" >>"$mission"
cd "$out"
"$viewer" --sim --size 1280x720 --graphics low --log-stubs --input "$root/tests/response.input" "$game" "$out/mod" mod:Maps/freeplay.e4m >viewer.log 2>&1
awk '
/script error:|--input:/ { print; failed=1 }
/EVENT response started/ { departed++ }
/EVENT on scene/ { onScene++ }
/RESPONSE auto=0 blue=1 sound=1 head=1/ { manual=1 }
manual && /DRIVING active=0 scene=1 hazards=1/ { scene=1 }
scene && /DRIVING active=1 scene=0 hazards=0 speed=6.5/ { drive=1 }
drive && /RESPONSE auto=1 blue=1 sound=1/ { siren=1 }
siren && /RESPONSE auto=1 blue=1 sound=0/ { quiet=1 }
quiet && /DRIVING active=1/ { approach=1 }
approach && /RESPONSE auto=1 blue=0 sound=0/ { arrived=1 }
arrived && /TRAFFIC stage=1 horn=1 burst=0 sound=1/ { horn=1 }
horn && /TRAFFIC stage=2 horn=0 burst=0 sound=1/ { cleared=1 }
cleared && /TRAFFIC stage=3 horn=0 burst=1 sound=1/ { burst=1 }
burst && /TRAFFIC stage=4 horn=0 burst=0 sound=0/ { stopped=1 }
END {
    if (failed || !stopped || departed != 1 || onScene != 1) {
        print "Check viewer.log", departed, onScene, manual, scene, drive, siren, approach, arrived, horn, cleared, burst, stopped
        exit 1
    }
    print "OECore response passed: manual, automatic, scene, approach, arrival, horn and attention burst"
}' viewer.log
