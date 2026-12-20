#!/bin/sh
# SPDX-License-Identifier: MIT-0
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
engine=${OE_ENGINE:-"$root/../OpenEmery"}
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT
"${CXX:-c++}" -std=c++20 -pthread -I"$engine/src/sim/include" -I"$engine/src/core/include" \
    "$root/tests/water-balance.cpp" "$engine/src/sim/src/water_worker.cpp" -o "$out/balance"
"$out/balance"
