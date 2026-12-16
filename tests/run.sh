#!/bin/sh
# SPDX-License-Identifier: MIT-0
# Checks that the bundle's scripts parse, load and run in OpenEmery, without
# building anything: needs an already built oe-tool and a game copy.
#
#   OE_ENGINE=<OpenEmery folder> [OE_GAME_DIR=<game folder>] tests/run.sh
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:?set OE_ENGINE to the OpenEmery folder}
game=${OE_GAME_DIR:-$engine/reference/game/911 - First Responders}
tool=$engine/build/dev/apps/oe-tool/oe-tool
mod=$root/tests/testmod

rm -rf "$mod/Scripts/Game/Command/OECore" "$mod/Strings"
cp -R "$root/Scripts/Game/Command/OECore" "$mod/Scripts/Game/Command/OECore"
cp -R "$root/strings" "$mod/Strings"

python3 -I "$root/tools/oecore_sync.py" --check "$root/Scripts" "$mod/Scripts"

"$engine/tools/heavy.sh" "$tool" scripts "$game" "$mod"
