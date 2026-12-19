# Vehicle commands

**Status:** Vehicle commands use TOML tables and the lights helper. The freeplay drill covers one engine and its crew.

**Purpose:** put vehicles in service at game start, mount and dismount crew, upgrade or
downgrade vehicle variants, deploy and aim the light mast, and change crew outfits
(SCBA, chemical suits, heat/chainsaw/wetsuit/infection/crime-scene gear).

**Planned public surface:**
- Commands: `OECoreStart`, `OECoreMount`, `OECoreUpgrade`, `OECoreMast`,
  `OECoreChangeOutfit`.
- Helper functions: `OECoreVehicle::PutInService(v)`, `Mount(v)`, `Dismount(v)`.

**Needs:** `OEData` (E1), `OETags` (E3), `OEQuery` (E4), `OETimer` (E5), `OEEvent` (E6),
and config tables (module 2).

**Replaces in KH:** `VCmdStart.script`, `VCmdMount.script`, `VCmdUpgrade.script`,
`VCmdLichtmast.script`, `VCmdChange.script`.

---

## Shared state mapping

| Concept | Old way in KH | New way in OpenEmery Core |
|---|---|---|
| Vehicle capabilities (has SCBA, CSA, mast, upgrade chain) | ~85 dummy commands (`ALARM_DUMMY`, `ICH_HABE_PA`, `ICH_HABE_CSA`, `ICH_HABE_CSA2`, `ICH_HABE_HS`, `ICH_HABE_FSR`, `GENERATOR_ON`, `LMA`) | `OEData` / `OETags` on the vehicle + static config table keyed by prototype |
| Per-vehicle suit stock (`pa_*`, `csa_*`, `csa2_*`) | Global variables per vehicle name (`pa_01_46_01`, etc.) | `OEData::GetInt` / `SetInt` on the vehicle (`core.vehicle.stock.<suit>`) |
| Vehicle crew association | `PersonList(Caller->GetName())` (name-matching hack) | `OETags` or `OEData::SetObject(person, "core.vehicle.home", v)` |
| Deployed mast link | Shared vehicle name + `Game::GetGameObjects(name)` | `OEData::SetObject(v, "core.mast.obj", mast)` and `core.mast.deployed` |
| Outfit change / action locks | `PA_BLOCK`, `FOXEquipBlock`, `MIT_PA` / `OHNE_PA` | `OEData::SetBool(obj, "core.vehicle.busy", true)` |
| Delayed spawns, animations, outfit swaps | `PushActionWait` + helper vehicle (`empty.e4p`) + re-entry `childID` | `OETimer` callbacks |
| Variant costs & prototype chains | Hardcoded `if/else` chains + `GetGameString("<name>_Kosten")` | Config table (module 2) |

---

## `OECoreStart` (replaces `VCmdStart.script`)

Replaces `VCmdStartInit`, `DUMMYStartSpawn`, `SpawnAll`, and the helper commands `esetzen`,
`estart`, `estop`, `eboost`, `soundDebug`.

### What the player sees
- Either the player triggers initialization on a station/map controller object
  (`VCmdStartInit`) or triggers full-map startup (`SpawnAll`), which spawns the configured
  fleet at map spawn points (`Fzspwn`) staggered over time, assigns multiplayer ownership,
  and runs per-vehicle initialization.
- In KH, `esetzen` / `estart` / `estop` / `eboost` also expose buttons to save, restore,
  pause (`0.0`), or boost (`22.0`) the global freeplay event frequency with a help-text
  banner, and `soundDebug` (holding Left Ctrl) stops all playing audio samples `0..49999`.

### When it is possible (`CheckPossible` / `CheckTarget`)
- `OECoreStart`: `CheckPossible` and `CheckTarget` return `true` (controller-driven).
- Debug event-frequency / audio helpers (if kept as separate debug commands): `CheckTarget`
  requires self-target (`Caller == Target`); `soundDebug` `CheckPossible` requires
  `Input::LCtrlPressed()`.

### Step-by-step behaviour
1. Read the fleet list for the controller/station from the config table instead of
   hardcoded `FF10`/`FF01`..`RD05` counts and `GetGameString` keys (`FF011`, `POL011`, ...).
2. If the controller represents all stations (`BFE_ALL`), spawn per-station sub-controllers
   staggered via `OETimer` instead of chaining `PushActionWait` + `PushActionDeleteOwner`.
3. For each entry in the fleet list, create the vehicle at the configured spawn actor
   (`Fzspwn`), copy `PlayerMP` from the controller, and run vehicle initialization
   (`OECoreVehicle::PutInService`).
4. Once all vehicles are spawned, initialize dispatch/call-overview controllers if present
   and delete the temporary controller object.

### State kept
- `OEData::SetGlobalFloat("core.start.saved_event_freq", ...)` for event-frequency
  pause/restore.
- `OETimer` for staggered spawning without dummy wait actions.
- Config table for station -> vehicle prototype lists.

### Edge cases and known bugs in KH
- `startfreq` is `0.0f` if `estart` is called before `esetzen`.
- `VCmdStartInit` has an off-by-one prototype-to-counter mapping (`Feuerwehr_BF01` ->
  `FF10`, `Feuerwehr_BF02` -> `FF01`, `Feuerwehr_FF03` -> `FF02`, etc.).
- `SpawnAll` contains a leftover debug line (`if (Math::rand() % 2 == 0) v.SetPlayerMP(1);`)
  that reassigns ownership even in single-player.
- `DUMMYStartSpawn` and `SpawnAll` call `v.RemoveCommand("VCmdInit")` immediately before
  queueing `PushActionExecuteCommand("VCmdInit")`.

---

## Positioning and station return

A vehicle with a `position_marker` prototype in its vehicles row can use oriented
movement. The marker belongs to the unit via `core.position.marker`. A direction
click sets its rotation matrix immediately without changing the route. On successful
arrival within 500 units, the vehicle takes that rotation. Cancel, replacement,
damage that destroys the unit and return orders discard the marker.

`OECoreReturn` requires an alarmed, intact vehicle with a home, no patients,
no used hose connectors, no installed ladder and no deployed mast. It starts
recall when assigned crew are outside. A matching `OECoreVehicleMounted` event
rechecks crew identity and equipment before departure. A 90-second boarding
timeout cancels the pending return and raises `OECoreBoardingFailed`.
Cancelling a pending return lets the crew finish boarding. A new driving order
supersedes the return. Successful arrival inside the station radius restores
the original facing, clears busy and alarmed state and raises `OECoreVehicleAvailable`.

## `OECoreMount` (replaces `VCmdMount.script`)

Replaces `VCmdMount` and the dummy marker `Geraet_abbauen`.

### What the player sees
- A button on a vehicle (`mount` icon/cursor) that recalls its assigned crew back into
  the vehicle.
- If the vehicle is a turntable ladder (`VT_FIREFIGHTERS_DLK`) with an extended basket,
  it lowers the basket and deinstalls first.
- Healthy crew members stow any carried equipment, detach firehoses, and walk into the
  vehicle; the last boarding event raises `OECoreVehicleMounted`. Station return is a separate command.

### When it is possible (`CheckPossible` / `CheckTarget`)
- `CheckPossible`: `true` when `Caller` is a valid vehicle (optionally checking that at
  least one crew member is outside).
- `CheckTarget`: `Caller == Target` (`RESTRICT_SELFEXECUTE`, `ACTOR_VEHICLE`).

### Step-by-step behaviour
1. If `Caller` is a DLK and `IsUplifted()` (with crew in basket via `OEQuery` / person
   state), queue `PushActionBasketDown`, `PushActionDeinstall`, and re-run `OECoreMount`.
2. Query the vehicle's assigned crew via `OETags` / `OEData` (`core.vehicle.home`)
   instead of `PersonList(Caller->GetName())`.
3. For each non-injured crew member outside the vehicle:
   - Cancel pending pickup and return reserved equipment to its source.
   - Queue `PushActionRemoveEquipment` for equipment or a connected hose. This
     also disconnects the hose. Append the boarding action, or start it immediately
     when empty-handed.
   - Count each assigned person's `EnteredVehicle` event once, in arrival order.
4. If the final crew member is injured, queue `await_bording_personal` + wait on the
   vehicle so it waits for medical loading.

### State kept
- Reads `OEData` (`core.vehicle.home`, `core.equip.item`).
- Uses `OETags` to find crew belonging to the vehicle without scanning by name.

### Edge cases and known bugs in KH
- `VCmdMount.script` line 28 checks `p->IsInDLKBasket()` before `Person *p` is declared
  (only declared later inside the `for` loop).
- Line 35 executes `"mount"` instead of `"VCmdMount"`.
- A brace/indentation mismatch around `if (Caller->GetFirehoseID() != 1)` causes
  `RemoveFirehose` (`ACTION_NEWLIST`) to overwrite `Geraet_abbauen` when
  `GetFirehoseID() == 1`, or queues `RemoveFirehose` with `ACTION_APPEND` when no prior
  action was queued (`UserData <= 0`).

---

## `OECoreUpgrade` (replaces `VCmdUpgrade.script`)

Replaces `VCmdUpgrade`.

### What the player sees
- A button (`Upgrade` icon) on un-alarmed vehicles at base that upgrades the vehicle to
  its next configured variant (e.g. `_1.e4p` -> `_2.e4p`), deducts the upgrade cost from
  the mission budget, and shows a hint with the amount spent (or an insufficient-funds
  message).

### When it is possible (`CheckPossible` / `CheckTarget`)
- `CheckPossible`: `Caller` is a valid vehicle, has not been alarmed (`!GetBool(v,
  "core.vehicle.alarmed")` replacing `ALARM_DUMMY`), and has an upgrade target in the
  config table.
- `CheckTarget`: `Caller == Target` (`RESTRICT_SELFEXECUTE`, `ACTOR_VEHICLE`).

### Step-by-step behaviour
1. Look up the target prototype and cost from the config table (replacing the 8 hardcoded
   `_1.e4p` -> `_2.e4p` branches and `<name>_Kosten` game strings). If no upgrade exists,
   abort cleanly.
2. Check `Mission::GetMoneyLeft() >= cost` **before** spawning the new vehicle. If
   insufficient, show the localized insufficient-funds ticker/hint and `return`.
3. Deduct `cost` via `Mission::SetMoney`.
4. Spawn the upgraded vehicle, copy selection, `PlayerMP`, speed, position, rotation,
   and all `OEData` / `OETags` state from the old vehicle.
5. Reset traffic/blinker/special/head lights (preserving blue-light state if active),
   assign the configured commands (including `OECoreMast` if the new prototype has an
   `LM` child), and delete the old vehicle.
6. Show the localized upgrade confirmation hint with the deducted cost.

### State kept
- Copies `OEData` and `OETags` from the old vehicle to the upgraded vehicle.
- Reads variant chain and cost from the config table.

### Edge cases and known bugs in KH
- KH spawns the new vehicle `v` **before** checking `Money < NewCash`, and then uses
  `break;` outside a loop instead of `return;`, leaking the spawned vehicle when funds
  are insufficient.
- If the vehicle prototype does not match the 8 hardcoded paths, `v` is uninitialized.
- Hardcodes vehicle names (`"03_65_01"`, `"03_43_01"`) and prototype paths.

---

## `OECoreMast` (replaces `VCmdLichtmast.script`)

Replaces `VCmdLiMa`, `TurnLM`, `RWLightOff`, and `RWLightOff02`.

### What the player sees
- On an alarmed vehicle with a light mast: a `floodlight` button deploys the mast at the
  vehicle's `LM` child position, hides the stowed mast child, locks vehicle movement
  (`MoveTo`), and replaces/enables an aim-and-retract command (`lightoff` / `Aim`).
- Clicking the ground/an object aims the deployed mast toward that point and turns on
  its special lights.
- Clicking the vehicle itself turns off the special lights, animates the mast retracting,
  deletes the mast object, restores the stowed `LM` child, and re-enables `MoveTo`.

### When it is possible (`CheckPossible` / `CheckTarget`)
- Deploy (`OECoreMast` when stowed):
  - `CheckPossible`: `Caller` is a valid vehicle and is alarmed.
  - `CheckTarget`: `Caller == Target` (`RESTRICT_SELFEXECUTE`).
  - Inside `PushActions`: requires generator running (`OEData::GetBool(v, "core.generator.on")`
    replacing `GENERATOR_ON`), otherwise shows a hint (`FHint_7` equivalent) and aborts.
- Aim / Retract (when deployed):
  - `CheckPossible`: `Caller` is a valid vehicle with `core.mast.deployed == true`.
  - `CheckTarget`: `Target` is valid (`ACTOR_VEHICLE` self-click to retract, or
    `ACTOR_FLOOR | ACTOR_OBJECT | ACTOR_VIRTUAL | ACTOR_HOUSE | ACTOR_OPEN_HOUSE | ACTOR_VEHICLE`
    to aim).

### Step-by-step behaviour
1. **Deploy:**
   - Disable `MoveTo` and set `core.mast.deployed = true`.
   - Pick mast prototype (`THW` vs `BFE` from config/vehicle tag) and spawn it at
     `v.GetChildPosition("LM")` with `PlayerMP` copied.
   - Store `OEData::SetObject(v, "core.mast.obj", &mast)` (no shared-name `GetGameObjects`
     scan needed).
   - Play `"close"` animation, turn toward loadup direction, hide child `"LM"` on the
     vehicle, and select the mast if the vehicle was selected.
2. **Aim (non-self target):**
   - Read `mast = OEData::GetObject(v, "core.mast.obj")`.
   - Turn `mast` toward `Game::GetCommandPos()` at speed `3.0f` and call
     `mast->EnableSpecialLights(true)`.
3. **Retract (self target):**
   - Disable special lights on `mast`, turn it back toward the vehicle's loadup
     direction, align rotation to the vehicle, play `"open"` animation, and after the
     animation delay (`OETimer`, 3.0 s) delete `mast`, re-enable child `"LM"` on the
     vehicle, clear `core.mast.deployed` / `core.mast.obj`, and re-enable `MoveTo`.

### State kept
- `OEData::SetBool(v, "core.mast.deployed", ...)`
- `OEData::SetObject(v, "core.mast.obj", mast)`
- `OETimer` for the 1.0 s turn wait and 3.0 s retract animation wait.

### Edge cases and known bugs in KH
- `TurnLM` sets `SetRestrictions(RESTRICT_SELFEXECUTE)` in its constructor even though
  `PushActions` uses non-self targets (`Game::GetCommandPos()`) to aim the floodlight.
- `TurnLM` finds the mast by `Game::GetGameObjects(c.GetName())` and checking `!HasCommand("TurnLM") && HasCommand("LM")`, which breaks if two vehicles share a name or the mast `.e4p` lacks the `LM` command.

---

## `OECoreChangeOutfit` (replaces `VCmdChange.script`)

Replaces `PushChangePA`, `PushChangeCSA`, `PushChangeCSA2`, `ChangeHupf`, `ChangeKDD`,
`ChangeISA`, `DummyChange`, `PERSON_ANI`, `PA_BLOCK`, `MIT_PA`, `OHNE_PA`, `PCmd_AGT`,
`FOXSwitchWater`, and `RESETAGT`.

### What the player sees
- **On foot:** firefighters, medics, divers, and crime-scene officers see outfit buttons
  (SCBA/PA, CSA, CSA2, heat suit, chainsaw suit, wetsuit, infection suit, Spusi gear, or
  revert to standard turnout/HuPF). Clicking a vehicle (or self for KDD/ISA/wetsuit) sends
  the person to the vehicle's equipment door, plays a changing animation, and swaps their
  prototype and fire/hazard resistance.
- **Inside a vehicle (`PCmd_AGT`):** when a staffed vehicle is en route (`ALARM_DUMMY`
  and `>= 3` passengers), the player can click the vehicle's AGT button to equip up to 2
  non-leader firefighters inside with SCBA after a short delay.
- **At base (`RESETAGT`):** resets a vehicle's suit stock counters when returning/refilling.

### When it is possible (`CheckPossible` / `CheckTarget`)
- **On-foot change:**
  - `CheckPossible` / `CheckGroupVisibility`: caller is `ACTOR_PERSON`, not contaminated,
    not in DLK basket (`!IsInDLKBasket()` and no `DLKDummyBasket`), has no equipment
    (`GetEquipment() == EQUIP_NONE`), not carrying/linked/busy (`!OEData::GetBool(p, "core.equip.busy")`,
    not sweeping/sealing leaks). `ChangeHupf` also requires `!IsInsideWater()`.
  - `CheckTarget`: target is a valid `ACTOR_VEHICLE` (not a standpipe/divider/`VT_NOSQUAD`)
    with remaining stock (`OEData::GetInt(v, "core.vehicle.stock.<suit>") > 0`) or unlimited
    supply flag in config. `ChangeKDD` / `ChangeISA` / `FOXSwitchWater` are self-targeted
    and look up the home vehicle via `OEData::GetObject(p, "core.vehicle.home")`.
- **In-vehicle PA (`PCmd_AGT`):**
  - `CheckPossible`: vehicle is alarmed, not busy (`!OEData::GetBool(v, "core.vehicle.busy")`),
    has `>= 3` passengers, and has `>= 2` PA stock remaining.
  - `CheckTarget`: `Caller == Target`.

### Step-by-step behaviour
1. **Reserve stock:** decrement `core.vehicle.stock.<suit>` on the target vehicle (or
   check unlimited flag). If reverting (`ChangeHupf`) from PA/CSA, increment PA stock
   back up to the vehicle's configured maximum; if a non-diver has `Dive`, restore FSR
   availability.
2. **Move & animate:** open the configured compartment door, move the person to the door
   position, turn toward the vehicle, lock commandability, and play `"treatinjured2"`
   (or `"scout_work"` for wetsuit).
3. **Swap after delay (`OETimer`):**
   - Look up target prototype and resistance string from the config table.
   - Use `OECorePrototype::Swap` (which preserves `OEData` and `OETags` in OpenEmery) or
     respawn when required by base animations, copying `OEData`, `OETags`, position,
     rotation, health, life, and `PlayerMP`.
   - Apply the configured resistance (e.g. `RESISTANCE_AGT_FIRE`, `RESISTANCE_FWM_FIRE`,
     `RESISTANCE_ZIV_FIRE`), restore commandability, and set `"idle"` (or `"scout_standup"`).
4. **In-vehicle `PCmd_AGT`:**
   - Set `core.vehicle.busy = true`, subtract `2` from PA stock, start an `OETimer`
     (`8..17` s), and on completion clear `busy` and convert up to 2 non-leader
     firefighter passengers to AGT prototypes (if no AGT is already inside).
5. **Reset (`RESETAGT`):** restore `core.vehicle.stock.<suit>` to each vehicle's
   configured capacity from the config table.

### State kept
- `OEData::SetInt(v, "core.vehicle.stock.<suit>", count)` on vehicles.
- `OEData::SetBool(v, "core.vehicle.busy", ...)` replacing `PA_BLOCK`.
- `OEData::SetString(p, "core.vehicle.outfit", ...)` on persons.
- `OETimer` for the 4 s / 6 s / 12 s / 8–17 s change delays (no `empty.e4p` helper object).

### Edge cases and known bugs in KH
- **Variable shadowing:** `PushChangePA` (line 411) and `ChangeHupf` (lines 617–618)
  declare local `Vector pos = ...` inside `if/else` blocks, shadowing the global `pos`
  used on the next line by `p.PushActionMove(ACTION_NEWLIST, pos)`.
- **Stock counter mismatches:** `pa_10_40_01` is initialized to `2` but capped/reset at
  `4` in `ChangeHupf` and `RESETAGT`; `PCmd_AGT` subtracts `2` without checking `>= 2`
  (allowing `-1`) and never disables `ICH_HABE_PA` when stock hits `0`.
- **Operator precedence bug in `PCmd_AGT`:** `!HasCommand("ich_bin_ein_einsatzleiter") && A || B || C`
  binds `&&` tighter than `||`, so leaders with `PROTO_FWM_FF` or `PROTO_FWM_FR` still
  get converted.
- **Missing `return` statements:** `DummyChange::CheckTarget` and `PERSON_ANI::CheckTarget`
  have empty bodies `{ }`.
- **Unreachable cases & minor bugs:** `DummyChange` cases `4` (heat suit) and `5`
  (chainsaw suit) have no trigger in `VCmdChange.script`; `PushChangeCSA` uses
  `ACTION_APPEND` instead of `ACTION_NEWLIST` for `01_56_01`; `ChangeHupf` contains a
  hardcoded `"Florian Bieberfelde"` ticker string.
