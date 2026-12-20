# OpenEmery Core

Command and utility scripts that Emergency 4 mods can start from, written for
OpenEmery's script API. You copy them into your mod and change them
freely, the way most mods are copies of an older mod. **Licence: MIT-0** (no credit needed).

The bundle is **not** shipped with the engine and does **not** run in the original game.

The first freeplay drill uses one fire engine, two firefighters and a smoking training car.
It runs on the local AUBMP freeplay map with OECore scripts. The drill disables random incidents while you practise.

## Run the drill

Use an OpenEmery build with OEMarkers, OEAnimation and OELights. With the engine in the sibling OpenEmery directory, run

```sh
tests/run.sh play
```

This opens the viewer with sound. On first use it copies the local AUBMP installation
from `../OpenEmery/reference/mods/AUBMP` (override with `AUBMP_DIR`), excluding scripts.
The copy in `tests/AUBMP-OECore` is ignored by Git. Each launch refreshes OECore
commands, mission, strings and configuration there. Run `tests/run.sh prepare` to refresh
without launching. Build the matching `oe-tool` target first (default
`../OpenEmery/build/release`, override with `OE_BUILD` or `OE_TOOL`).

In the editor, open **tests/AUBMP-OECore** and search **OECore_HLF_1** under
**Prototypes → Vehicles → OECore**. The fleet spawns `OECore_HLF_1.oeproto.toml`
directly. The first preparation converts the local AUBMP HLF, embeds the advisor
lights and replaces the bottle and tennis ball helpers with native markers.
OECore assigns the vehicle commands in service. The original model and functional
parts still come from the mod.

Normal preparation preserves editor changes to the native HLF and its markers.
`OECORE_REBUILD_HLF=1 tests/run.sh prepare` **overwrites both files** from the
local source and the tracked conversion settings. Back up edits before rebuilding.

The [map marker](tests/playground/freeplay.oemarkers.toml) sets the home position and facing.
[Vehicle markers](tests/playground/OECore_HLF_1.oeproto.oemarkers.toml) define the equipment bays.
[Configuration](tests/playground/oetables.toml) selects the vehicle, crew and response settings.

1. Select the HLF and right-click more than 800 units down the road. The siren
   stops on approach. Try disabling automatic response and controlling the lights manually.
2. Once parked, choose **Place smoking training car**, then **Unload crew**.
3. Select a firefighter and click the equipment button at the top left of
   the command bar. It replaces the regular commands with equipment. Click the
   extinguisher to fetch one from the nearest equipped engine. Click the same
   button again to return to the main commands.
4. Choose **Use extinguisher** and right-click the smoking car. Allow about ten
   seconds after the firefighter arrives. **Return equipment** stows the extinguisher.
5. Use **Recall crew** to board without leaving. **Return to station** also recalls
   the crew, then drives home and ends the alarm. Click it again to cancel the return.
6. For a live fire, select the engine and choose **Ignite training car** after placing
   the car. Ignition is manual. Placing another car removes the old one.

## HLF compartments, generator and light mast

1. Select the parked HLF and choose **Compartments and equipment**. Click G6 to
   open the shutter and click again to close it. G5 shows current and maximum
   hose and extinguisher counts. Fetching gear opens the corresponding shutter.
2. Unload the crew. Select the Maschinist (first seat), choose **Start or stop
   generator** and target the HLF. Watch the firefighter walk to G2 and start the unit.
3. Select the HLF, choose **Raise or lower light mast**, wait two seconds, then
   aim at the ground or an object. Lowering the mast keeps the generator running.
4. Try stopping the generator with the mast raised. It folds before the generator
   shuts down. G2 stays open. **Recall crew** also stows the hardware, closes
   open compartments and boards the crew.

In the editor, open the freeplay map and choose **Add → Position marker**, then
click the terrain. For the HLF, open the prototype, choose **Edit prototype**, and
click **+** beside **Position markers** in the Outliner. Select a marker in the
viewport or Outliner to edit its transform, door and equipment in the Inspector.
Use **Ctrl+S** to save. Copy map marker
edits back to `tests/playground` before refreshing the local mod.

## Vehicle positioning and traffic advisor

- Hold **Left Ctrl** and right-click the destination. Release Ctrl and right-click
  towards the desired facing. The marker snaps immediately. Repeat while driving
  to adjust the heading. Left Ctrl plus another right-click replaces the destination.
  **Cancel final facing** removes the marker and continues the drive.
- While stopped, **Cycle traffic advisor** switches from off to left, center, right
  and back to off. Driving clears the rear bar. The advisor is visual only.
- Each fleet unit can configure its own air horn WAV. See [response settings](core/lights/README.md).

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

Implemented in whole or part are [core utils](core/util/README.md),
[config tables](core/tables/README.md), [lights and siren](core/lights/README.md),
[vehicle commands](core/vehicle/README.md), [crew and equipment](core/crew/README.md),
and the equipment return commands. Planned modules include [personnel](core/personnel/README.md), [stations and FMS](core/station/README.md),
[dispatch and callouts](core/dispatch/README.md), [hospital](core/hospital/README.md),
[police and traffic](core/police/README.md), [HUD buttons](core/hud/README.md),
[water, ladder and boat](core/water/README.md),
[base commands](core/basecommands/README.md).

## Copying it into a mod

1. Copy `Scripts/Game/Command/OECore/` to the same path in your mod. OpenEmery loads every
   script under `Scripts/Game/Command/`, subfolders included.
2. Adapt [Config/oetables.toml](tests/testmod/Config/oetables.toml) in your mod. See [table fields](core/tables/README.md).
3. Copy `strings/OECore_en.xml` to your mod's `Strings/` and add this line to
   `Specs/metastrings.xml`:
   `<file name="mod:Strings/OECore_en.xml" />`
4. To use a command, add it to a prototype's command list or run it from a script, for
   example `Game::ExecuteCommand("OECoreUnstuck", vehicle);`
5. To use helpers in your own scripts, see [core utils](core/util/README.md).
6. To change a setting, edit `config/OECoreConfig.script` (your copy), then run
   `python3 tools/oecore_sync.py --config <your config folder> <your mod>/Scripts`.

Use clear English names for OECore commands, settings and editor objects. Name
markers by function, such as `Pump`, or by the matching compartment label, such
as `G5`. Keep original asset identifiers where required to load or convert them.

Prefix commands and classes with `OECore` and data and string keys with `core.`.
Command names ignore case, so do not add one that differs only in case.

## Runner

| Command | Purpose |
|---|---|
| `tests/run.sh prepare` | Stage the scripts and strings only |
| `tests/run.sh play` | Launch the staged mod in oe-viewer |
| `tests/run.sh smoke` (default) | Probe the mod alone against an empty base with oe-tool |
| `tests/run.sh full` | Probe the base game, campaign and mod with oe-tool |
| `tests/viewer-response.sh` | OECore-only HLF response and traffic audio check |
| `tests/editor-markers.sh` | OECore-only map and HLF marker editing, transforms, undo and save |
| `tests/viewer-markers.sh` | OECore-only rotated spawn, local marker transforms and interrupted door animation |
| `tests/viewer-hardware.sh` | OECore-only compartment panel, generator, light mast and stowage |
| `tests/viewer-position.sh` | OECore-only TA cycle, marker heading, boarding and station return check |
| `tests/viewer-blocked.sh` | OECore-only traffic obstruction and attached WAV check |
| `tests/viewer-drill.sh` | OECore-only viewer check with timed inputs, logs and screenshots in a temporary directory |
| `tests/run.sh sim` | Run the optional two-cycle freeplay case in a freshly built oe_tests_script |

Set `OE_ENGINE` to the engine checkout and `OE_GAME_DIR` to the game installation if
they differ from the defaults in [tests/run.sh](tests/run.sh). The runner selects the newest
applicable executable in build/check, build/release or build/dev. Override the build
directory with `OE_BUILD`, or just the script probe with `OE_TOOL`. Build the required
targets first. Smoke and full check script loading, callback errors and duplicate command
names. The viewer drill uses the release viewer by default and needs a graphical desktop.

See [CHANGELOG.md](CHANGELOG.md), [UPGRADING.md](UPGRADING.md) and
[PROVENANCE.md](PROVENANCE.md).
