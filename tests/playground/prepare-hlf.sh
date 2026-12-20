#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
dest=$1
here=$(cd "$(dirname "$0")" && pwd)
engine=${OE_ENGINE:-"$here/../../../OpenEmery"}
tool=${OE_TOOL:-"${OE_BUILD:-$engine/build/release}/apps/oe-tool/oe-tool"}
source_dir="Prototypes/Vehicles/01 Feuerwehr Auenburg"
target_dir="Prototypes/Vehicles/OECore"
proto="$target_dir/OECore_HLF_1.oeproto.toml"
markers=OECore_HLF_1.oeproto.oemarkers.toml
mkdir -p "$dest/$target_dir"

# Seed editable files once. Convert in isolation so existing overrides cannot
# shadow the original vehicle or change the light layout during a rebuild.
if [ ! -f "$dest/$proto" ] || [ "${OECORE_REBUILD_HLF:-0}" = 1 ]; then
    [ -x "$tool" ] || { echo "Build oe-tool or set OE_TOOL to its executable" >&2; exit 1; }
    stage=$(mktemp -d)
    trap 'rm -rf "$stage"' EXIT
    mkdir -p "$stage/$source_dir"
    cp "$dest/$source_dir/1_HLF_1.e4p" "$here/1_HLF_1.oelights.toml" "$stage/$source_dir/"
    "$tool" prototype-convert --base "$stage" --mod "$stage" "mod:$source_dir/1_HLF_1.e4p" \
        --name OECore_HLF_1 --path "mod:$proto" --strip-commands \
        --remove-child POS_D1 --remove-child POS_D2 --remove-child POS_D3 --remove-child POS_D4 \
        --remove-child POS_G1 --remove-child POS_G2 --remove-child POS_G3 --remove-child POS_G4 \
        --remove-child POS_G5 --remove-child POS_G6 --remove-child POS_GR --remove-child wasservers \
        >"$stage/native.toml"
    mv "$stage/native.toml" "$dest/$proto"
fi
if [ ! -f "$dest/$target_dir/$markers" ] || [ "${OECORE_REBUILD_HLF:-0}" = 1 ]; then
    cp "$here/$markers" "$dest/$target_dir/"
fi
