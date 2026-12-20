#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/../.." && pwd)
source_mod=${AUBMP_DIR:-"${OE_ENGINE:-$root/../OpenEmery}/reference/mods/AUBMP"}
dest="$root/tests/AUBMP-OECore"
if [ ! -d "$dest" ]; then
    python3 - "$source_mod" "$dest" <<'PY'
import pathlib, shutil, sys

source, dest = map(pathlib.Path, sys.argv[1:])
def exclude(folder, names):
    return [n for n in names if n.lower() == 'scripts' or n.lower().endswith('.script')]

shutil.copytree(source, dest, ignore=exclude)
PY
fi
test -f "$dest/Maps/freeplay.e4m"
sh "$root/tests/playground/prepare-hlf.sh" "$dest"
mkdir -p "$dest/Config" "$dest/Strings" "$dest/Scripts/Game/Command" "$dest/Scripts/Game/Mission"
cp "$root/tests/playground/oetables.toml" "$dest/Config/"
cp "$root"/strings/*.xml "$dest/Strings/"
cp "$root"/tests/testmod/Scripts/Game/Mission/*.script "$dest/Scripts/Game/Mission/"
cp "$root/tests/testmod/Scripts/Game/Command/OECoreDrill.script" "$dest/Scripts/Game/Command/"
cp -R "$root/Scripts/Game/Command/OECore" "$dest/Scripts/Game/Command/"
cp "$root/tests/playground/freeplay.oemarkers.toml" "$dest/Maps/"

# Seed the English command icons once so local replacement art survives refreshes.
python3 - "$root/tests/playground/icons.toml" "$dest/UI/Game/Icons/Commands" <<'PYTHON'
from pathlib import Path
import shutil, sys, tomllib

mapping, folder = map(Path, sys.argv[1:])
files = {p.name.lower(): p for p in folder.iterdir()}
for icon, source in tomllib.loads(mapping.read_text()).items():
    for state in ("normal", "over", "mousedown", "disable"):
        suffix = f"_{state}.dds"
        original = files.get(source.lower() + suffix)
        target = folder / (icon + suffix)
        if original and not target.exists():
            shutil.copyfile(original, target)
PYTHON
