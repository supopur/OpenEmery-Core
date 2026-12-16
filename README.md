# OpenEmery Core

Command and utility scripts that Emergency 4 mods can start from, written for
OpenEmery's script API. You copy them into your mod and change them
freely, the way most mods are copies of an older mod. **Licence: MIT-0** (no credit needed).

The bundle is **not** shipped with the engine and does **not** run in the original game.

Status: early. The layout is in place and the first module (core utils) is written. The
other modules are descriptions only.

## Needs

- OpenEmery with script data for objects, the whole game and players (`OEData`; commit
  `bf07fd6` of 2026-12-16 or later). No release numbers exist yet.
- Nothing else. No `#include`: every script file stands on its own.

## Layout

| Folder | What | Who edits it |
|---|---|---|
| `Scripts/Game/Command/OECore/` | the commands; copy this into your mod | do not edit |
| `config/` | settings the helpers use | **you** |
| `core/<module>/` | helper classes and each module's description | do not edit |
| `ext/` | your hooks (none yet) | **you** |
| `strings/` | player text | you may translate |
| `tools/oecore_sync.py` | copies helpers and settings into scripts | |
| `tests/` | the check that the scripts load and run | |

Modules: [core utils](core/util/README.md) (written). Planned:
[config tables](core/tables/README.md), [lights and siren](core/lights/README.md),
[vehicle commands](core/vehicle/README.md), [crew and equipment](core/crew/README.md),
[personnel](core/personnel/README.md), [stations and FMS](core/station/README.md),
[dispatch and callouts](core/dispatch/README.md), [hospital](core/hospital/README.md),
[police and traffic](core/police/README.md), [HUD buttons](core/hud/README.md),
[water, ladder and boat](core/water/README.md),
[base commands](core/basecommands/README.md).

## Copying it into a mod

1. Copy `Scripts/Game/Command/OECore/` to the same path in your mod. OpenEmery loads every
   script under `Scripts/Game/Command/`, subfolders included.
2. Copy `strings/OECore_en.xml` to your mod's `Strings/` and add this line to
   `Specs/metastrings.xml`:
   `<file name="mod:Strings/OECore_en.xml" />`
3. To use a command, add it to a prototype's command list or run it from a script, for
   example `Game::ExecuteCommand("OECoreUnstuck", vehicle);`
4. To use helpers in your own scripts, see [core utils](core/util/README.md).
5. To change a setting, edit `config/OECoreConfig.script` (your copy), then run
   `python3 tools/oecore_sync.py --config <your config folder> <your mod>/Scripts`.

Names: everything the bundle owns starts with `OECore` (commands, classes) or `core.` (data
and string keys). Command names ignore case, so do not add one that differs only in case.

## Checking

```bash
OE_ENGINE=/path/to/OpenEmery tests/run.sh
```

It copies the scripts into `tests/testmod/`, checks that the helper copies are current and
runs `oe-tool scripts` (already built; nothing is compiled). This shows that the scripts load
and that their callbacks run without a simulation. It does not test behaviour in a game.

See [CHANGELOG.md](CHANGELOG.md), [UPGRADING.md](UPGRADING.md) and
[PROVENANCE.md](PROVENANCE.md).
