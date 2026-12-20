#!/bin/sh
# SPDX-License-Identifier: MIT-0
# Exercise only OECore playground assets. Editor saves replace files atomically.
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
game=${OE_GAME_DIR:-"$engine/reference/game/911 - First Responders"}
editor=${OE_BUILD:-"$engine/build/release"}/apps/oe-editor/oe-editor
out=$(mktemp -d "$root/tests/.viewer-XXXXXXXX")
echo "Editor marker artifacts in $out"
"$root/tests/run.sh" prepare
cp -al "$root/tests/AUBMP-OECore" "$out/mod"
trap 'rm -rf "$out/mod"' EXIT
cd "$out"
run_editor() {
    kind=$1
    shift
    "$editor" --hidden --config-dir "$out/prefs-$kind" --project "$out/mod" \
        --ui-script "$root/tests/markers-$kind.ui" "$@" >"$kind.log" 2>&1
}
run_editor prototype "$game" "mod:Prototypes/Vehicles/OECore/OECore_HLF_1.oeproto.toml"
run_editor map --map mod:Maps/freeplay.e4m "$game"
python3 - <<'PY'
from pathlib import Path
import tomllib

directory = Path("mod/Prototypes/Vehicles/OECore")
prototype = directory / "OECore_HLF_1.oeproto.toml"
data = tomllib.loads(prototype.read_text())
assert "extends" not in data and data["path"] == "mod:" + prototype.relative_to("mod").as_posix()
root = data["node"][0]
assert root["props"]["Name"] == "OECore_HLF_1"
groups = {g["name"]: g.get("child", []) for g in root["child"]}
assert not groups.get("commands")
assert [c["props"]["Name"] for c in groups["Children"]] == ["TH", "LM"]
assert len(groups["Doors"]) == 16 and len(groups["Wheels"]) == 4
assert len(groups["Superstructures"]) == 4
assert {"ta_left", "ta_center", "ta_right"} <= {g["name"] for g in data["lights"]["group"]}

def markers(path):
    with Path("mod", path).open("rb") as stream:
        return tomllib.load(stream)["marker"]

vehicle = markers("Prototypes/Vehicles/OECore/OECore_HLF_1.oeproto.oemarkers.toml")
assert vehicle[-1]["locked"] and markers("Maps/freeplay.oemarkers.toml")[-1]["locked"]
assert len(vehicle) == 13 and vehicle[-1]["name"] == "POS_1"
assert abs(vehicle[-1]["yaw"] - 90) < .01
assert all(vehicle[-1]["scale_" + axis] == 2 for axis in "xyz")
assert {m["name"] for m in vehicle[:-1]} == {
    "LeftFront", "RightFront", "LeftMiddle", "RightMiddle", "LeftRear", "RightRear", "Rear",
    "FrontLeftDoor", "FrontRightDoor", "RearLeftDoor", "RearRightDoor", "Pump",
}
assert vehicle[2]["equipment"]["extinguisher"] == 2
assert [m["name"] for m in markers("Maps/freeplay.oemarkers.toml")] == ["Station1", "POS_1"]
print("OECore marker editing passed")
PY
