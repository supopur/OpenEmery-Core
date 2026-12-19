# Crew and equipment

**Status:** Partially implemented. The example focuses on extinguisher pickup, use, return and crew recall.

**Purpose:** manage who rides where and who carries what; taking and returning equipment
from vehicles; using specialized gear (portable pump, standpipes, suction hoses,
battering ram, rescue platforms/boards, stretchers, chimney sweep, hazmat drums/sealing,
foam proportioner/canisters, extinguishers, oil absorbent and brooms, dividers).

**Planned public surface:**
- Helper functions: `OECoreEquip::Give(person, item)`, `Take(person)`, `Has(person, item)`,
  `Carried(person)`.
- Commands: `OECoreEquipTab1..3` (menu tabs), `OECoreEquipGet*` (take/return items),
  `OECorePumpTS*` (4-person portable pump), `OECoreUse*` (item actions).

**Needs:** `OEData` (E1), `OETags` (E3), `OEQuery` (E4), `OETimer` (E5), `OEEvent` (E6),
config tables (module 2), and the engine's equipment functions.

**Replaces in KH:** `FOXEquip.script`, `FOXEquipUse.script`, `FOXEquipTS.script`,
`FOXEquipDummy.script`, `FOXEquipPol.script`, `Equipment.script`, and the empty
`GetAxe.script`, `GetEmcase.script`, `GetExtinguisher.script`, `GetFirehose.script`,
`GetShears.script`.

---

## Shared state mapping

| Concept | Old way in KH | New way in OpenEmery Core |
|---|---|---|
| Open equipment menu tab | Global `activeEgroup`, `egroupOwner`, `tx[4]`, `lshift`, `pMP` | `OEData::SetPlayerInt(player, "core.equip.tab", ...)` and `SetPlayerObject(player, "core.equip.owner", ...)` |
| Person is carrying custom item / locked | `FOXEquipBlock` + 14 `FOXHabe*` dummy commands + `UserData = vehicleID` | `OEData::SetString(p, "core.equip.item", item)` and `SetObject(p, "core.equip.source", v)` |
| Vehicle equipment availability & stock | `FOXHabe*` commands + `OF_HAS_*` flags + global `bin_*` / `aSchaum[5]` | Config table per prototype + `OEData::SetInt(v, "core.equip.stock.<item>", n)` |
| Home vehicle lookup | `Game::GetGameObjects(Caller->GetName())` | `OEData::GetObject(p, "core.vehicle.home")` |
| Nearest vehicle search | `P.GetObjectsInRange(2500.0f, ACTOR_VEHICLE)` distance loop | `OEQuery::Nearest(pos, radius, OEQuery::VEHICLES, ...)` |
| 4-person portable pump rendezvous | `UserData = v.GetID() + 777` + `FOXTSReturn` + hiding 4 persons | `OETags` (`core.ts.carriers`) + `OEData::SetObject(ts, "core.ts.source", v)` |
| Divider (`Verteiler`) hidden original person | Hiding original person (`OF_HIDDEN`, `UserData = v.GetID()`) + spawning dummy person | `OEData::SetObject(divider, "core.equip.operator", p)` |
| Delays & polling loops | `PushActionWait` + `FOXEquipDummy` / `-99` / `-2` re-entry loops | `OETimer` callbacks |

---

## Equipment menu tabs (`OECoreEquipTab1..3`, replaces `FOXEG1..3`)

The freeplay drill uses the native `CGROUP_GETEQUIPMENT` submenu for the hose and
extinguisher. Assign those item commands directly. The HUD supplies its own toggle,
hides the main commands while open and closes on selection change. The three
category tabs below describe the wider design.

### What the player sees
- Three tab buttons (`ICON_EG1`, `ICON_EG2`, `ICON_EG3`) on personnel:
  1. **Tab 1 (Fire / Water):** firehose, B-hose, divider, foam proportioner, foam
     canister, foam nozzle, standpipe, suction hose, portable pump (TS), extinguisher,
     SCBA, heat suit, chimney-sweep kit.
  2. **Tab 2 (Technical rescue):** cutter (`Schere`), spreader (`Spreizer`), GlasMaster,
     cribbing (`Unterbau`), rescue platform, spineboard, broom, oil absorbent.
  3. **Tab 3 (Special / Hazmat / Medical):** fire axe, ZiehFix, hazmat absorbent,
     hazmat sealing kit, hazmat drum, traffic cones, rescue board (`Brt`), basket
     stretcher (`SKT`), submersible pump, MTS, e-case, CSA/CSA2, wetsuit, chainsaw suit.
- Clicking a tab shows only that tab's equipment commands; clicking it again (or holding
  Left Ctrl) closes the menu.

### When it is possible (`CheckPossible` / `CheckTarget`)
- `CheckPossible`: `Caller` is a valid `ACTOR_PERSON`.
- `CheckTarget`: `Caller == Target` (`RESTRICT_SELFEXECUTE`).

### Step-by-step behaviour
1. Read `player = OECorePlayer::Issuer()`.
2. If Left Ctrl is pressed or `core.equip.tab` already equals this tab, set
   `core.equip.tab = 0`; otherwise set `core.equip.tab = tab` and `core.equip.owner = Caller`.
3. Each equipment command's `CheckGroupVisibility` checks that the local player's
   `core.equip.owner` is still valid and selected (resetting `tab = 0` if deselected),
   then matches `core.equip.tab == myTab`.

### Edge cases and known bugs in KH
- KH uses single global variables (`activeEgroup`, `egroupOwner`, `tx[4]`, `lshift`,
  `pMP`), which collide across players in multiplayer.
- `FOXEG1::CheckPossible` silently updates global `lshift` and `pMP` as a side effect.

---

## Taking and returning equipment (`OECoreEquipGet*`, replaces `FOXEquip.script`, `FOXEquipDummy.script`, `FOXEquipPol.script`, `DummyEquipment`)

### What the player sees
- Clicking an equipment button in the menu and clicking **self** (unless Left Shift is
  held) automatically walks the person to the nearest compatible vehicle within range
  (`2500.0f`). Clicking a specific **vehicle** (or deployed item on the ground, e.g.
  standpipe, suction hoses, cribbing, rescue platform, submersible pump, basket stretcher)
  sends the person there instead.
- The person walks to the right compartment, opens it, plays the take animation (`2.0` s),
  and equips the item (in-hand model, engine equipment type, prototype swap, or shield
  with shot resistance).

### When it is possible (`CheckPossible` / `CheckTarget`)
- `CheckPossible`:
  - Active menu tab matches (unless command has direct visibility fallback `dcheck`).
  - Caller has no carried item (`!OECoreEquip::Has(p)`), `GetEquipment() == EQUIP_NONE`,
    is not in DLK basket, is not carrying a person, is not linked, and is not arresting
    anyone (`GetArrestedID() == -1`).
  - Police variants (`FOXGetRifle`, `FOXGetRamme`, `FOXGetSchild`) also require caller
    not to be inside a vehicle and `GetEquipment() != EQUIP_FLASHGRENADE`.
- `CheckTarget`:
  - Self-target (`Caller == Target`) is valid when `!Input::LShiftPressed()` (triggers
    nearest-vehicle search).
  - Vehicle target is valid if it carries the requested item (from config table /
    `OEData` stock `> 0`) and is not destroyed or burning.
  - Ground-pickup targets (standpipe, suction hose `S1..S4`, cribbing `U1..U4`,
    submersible pump, rescue platform, DLK stretcher) are valid when deployed and idle
    (e.g. `GetNumUsedConnectors() == 0` for standpipe/pump, no patient for stretcher).

### Step-by-step behaviour
1. If target is self, find the nearest valid vehicle within `2500.0f` using
   `OEQuery::Nearest` (filtering by tag/ownership/config); if none, show localized
   "no vehicle in range" hint (`FHint_68`) and abort.
2. Look up compartment position (`POS_G1..G4`, `POS_GR`, or `TARGET_EQUIPMENTDOOR`) from
   the config table, move the person there, turn toward the vehicle, open the compartment,
   and play `"treatinjured2"` for `2.0` s (`OETimer`).
3. Re-verify the vehicle still has the item in stock and is within `200.0f` (if not,
   play `"idle"` and show "vehicle too far" hint).
4. Apply the item definition from the config table:
   - Set engine equipment (`SetEquipment` / `PushActionGetEquipment`), right-hand mesh
     (`PlaceObjectInRightHand`), or swap prototype (`OECorePrototype::Swap`).
   - Decrement vehicle stock in `OEData` if limited (absorbent `bin_*`, foam canisters
     `aSchaum`, cones `1..5`, etc.).
   - Record `core.equip.item` and `core.equip.source` on the person via `OEData`.
   - Assign the matching `OECoreUse*` command(s) and restore commandability.
5. **E-case (`GetEmcase`):** looks up the medic's home vehicle via
   `OEData::GetObject(p, "core.vehicle.home")`, moves to `POS_G1` or
   `TARGET_PASSENGERDOOR`, equips `EQUIP_EMERGENCY_CASE`, and assigns `Heal`.

### Edge cases and known bugs in KH
- `FOXEquip.script` lines 176–177: missing `else` causes `AB_RUEST` (`ic = 3`) to be
  overwritten by `ic = 1`.
- Line 226 has `"21_22_54"` (likely typo for `"21_38_54"`).
- Line 683 has a syntax typo with an extra `)` on `Z Tauchpumpe`.
- `GetShears` equips the spreader (`equip=13`, `FOXHabeSpreitzer`), whereas `FOXGetSchere`
  equips the cutter (`equip=4`, `FOXHabeSchere`).
- `FOXEquipBlock::CheckTarget` has no `return` statement.
- `Equipment.script` `DummyEquipment` is missing `break;` in `case 17` (falls into `18`)
  and `case 19` (falls into `20`).
- `GetEmcase` searches `Game::GetGameObjects(Caller->GetName())` and fails with `BHint_70`
  if the medic's name differs from the vehicle's.

---

## Portable pump (`OECorePumpTS`, replaces `FOXEquipTS.script`)

### What the player sees
- **Take / pick up (`FOXTSGet` / `FOXTSGet2`):** requires **4 selected firefighters** with
  the command. All 4 walk to the vehicle's TS compartment (or a deployed TS on the ground
  with no hoses attached), hide, and are replaced by a carried 4-person TS unit (`FFTS.e4p`).
- **Set down (`FOXTSDown`):** places `Equipment_TS.e4p` (`TS`) on the ground and restores
  the 4 firefighters around it.
- **Open / close at water (`FOXTSOpen` / `FOXTSClose`):** clicking water within
  `100..400` units turns the TS toward the water, waits `10.0` s, plays `"open"`, and
  enables suction-hose attachment (`S1..S4` hidden). Closing reverses it after `10.0` s.
- **Return (`FOXTSReturn`):** clicking a vehicle with `habe_TS` carries the TS back to
  the compartment, closes the door, restores `habe_TS`, deletes the carried TS, and
  unhides the 4 firefighters.

### When it is possible (`CheckPossible` / `CheckTarget`)
- `FOXTSGet` / `FOXTSGet2`: `CheckPossible` requires `Game::GetSelectedObjects()` to
  contain **4** valid persons, all with the command and free hands. `CheckTarget` accepts
  a vehicle with `habe_TS` enabled, or a deployed TS with `GetNumUsedConnectors() == 0`
  and no `"has_wv"`.
- `FOXTSOpen`: `CheckPossible` requires `GetNumUsedConnectors() == 0` and child `"S4"`
  enabled; `CheckTarget` requires `ACTOR_FLOOR` (`!Target->IsValid()`) on water
  (`Game::IsWater`) at distance `100 < d < 400`.

### State kept
- `OETags::Add(p, "core.ts.carrier.<ts_id>")` and `OEData::SetObject(ts, "core.ts.source", v)`
  instead of `UserData = v.GetID() + 777`.
- `OETimer` for the `1.0` s, `1.7` s, `1.9` s, and `10.0` s waits.

---

## Equipment use commands (`OECoreUse*`, replaces `FOXEquipUse.script`, `Equipment.script`)

### 1. Standpipe (`FOXUseStandrohr`)
- **Player sees:** clicks an unused hydrant (`install` cursor). Firefighter plays
  `"putobj03"` (1.4 s), spawns `Standrohr.e4p` with `"cover"` enabled, and frees hands.
  If the hydrant is a defective city hydrant (`STADTAction`), it plays `"FHint_69"`, loops
  `"Hose01.wav"`, spawns splash particles, and keeps the standpipe in hand.
- **CheckTarget:** `ACTOR_OBJECT`, `IsHydrant() && !IsHydrantInUse()`, not `FOX_Hyd_OF`,
  no `Stand` or `FOXCMBLOCK`.
- **State:** `OEData::SetObject(standpipe, "core.equip.hydrant", hydrant)` and
  `SetObject(hydrant, "core.equip.source", homeVehicle)`.

### 2. Suction hose (`FOXUseSaug`)
- **Player sees:** clicks an open TS (`drop` cursor). Firefighter attaches the next
  suction hose (`S1`..`S4` child on TS), clears equipment, and reverts to `FWM_PROTO`.
- **CheckTarget:** valid vehicle with `FOXTSOpen` and `!IsChildEnabled("S4")`.
- **KH note:** relies on `ChangePrototype(FWM_PROTO)` to wipe `FOXEquipBlock` and
  `FOXUseSaug` rather than removing them explicitly.

### 3. Battering ram (`FOXUseRamme`)
- **Player sees:** clicks a locked `OpenHouse` (outside) or a `FOXOpenDoor` object
  (inside house). Plays `"OpenUp.wav"` and `"pumping_water"` (5 s), unlocks the house
  (or deletes the door object).
- **CheckTarget:** inside house -> `ACTOR_OBJECT` with `FOXOpenDoor` and `!FOXOpenedDoor`;
  outside -> `OpenHouse` without `FOXUseRamme`.

### 4. Stretcher (`FOXUseSKT`), rescue board (`FOXUseBrt`), spineboard (`FOXUseSpineboard`)
- **SKT:** targets `DLKDummyBasket`, attaches stretcher (`ZZDLK` `21`), transfers vehicle
  link, reverts to `FWM_PROTO`.
- **Brt:** targets object with `FOXUseBrt`, progressively enables `w1..w16` with `1.5` s
  `"scout_sitdown"` steps; on `w16` clears `FOXUseBrt` and deletes the carrier vehicle.
- **Spineboard:** targets injured person with `FOXHabeSpineboard`, spawns `Spineboard.e4p`,
  sets `"layingwounded03"`, and watches patient validity/distance via `OETimer` (replacing
  the `childID=-2` polling loop) to clean up the board when the patient is picked up.

### 5. Chimney sweep (`FOXUseSTF`) and hazmat drum (`FOXUseFass`)
- **STF:** targets `"Schornstein"` with `FOXCMBURNBLOCK && FOXCMDLKTAR` within `200.0f`
  (else `"FHint_28"`). Runs 2 s `"useobjmidloop"` cycles until `OEData` count `>= 3`
  (replacing `UserData` + `Math::rand() % 8 == 0`), then clears burn/target flags and
  disables `"feu"`.
- **Fass:** targets hazmat object (`"gefahrgut"` + `"FOXUseFass"`), plays `"scout_sitdown"`
  (2 s) + `"scout_work"` (12 s), deletes target and linked `FOXCM`/`FOXCMEFFECT` objects.

### 6. Foam proportioner (`FOXUseZumischer`) and foam canister (`FOXUseSchaumkanister`)
- **Zumischer:** targets `ACTOR_FLOOR`, places `Equipment_ZU.e4p` (`"ZU"`) with
  `k1..k10` disabled, removes from router, records home vehicle, reverts to `FWM_PROTO`.
- **Schaumkanister:** targets `Equipment_Zumischer`, enables the next `k1..k10` child,
  notifies `ZZ_Schnitt` (`204`), reverts to `FWM_PROTO`.

### 7. Fire extinguisher (`FOXUseFeuerloescher`)
- **Player sees:** targets smoking vehicle or burning object (`extinguish` cursor). Spawns
  `useextinguish.e4p` particle, plays `"useextinguis"` for `10.0` s, extinguishes all
  fire children / stops smoking, and clears equipment.

### 8. Divider (`DummyEquipment` 12 / 120 / 13 in `Equipment.script`)
- **Player sees:** places `verteiler.e4p` or `Kupplung.e4p` 35 units ahead; when picked
  up again (`case 13`), detaches any connected hoses (`RemoveFirehose`, `FHint_44` + 14 s
  wait) before returning `verteiler2.v3o` to the firefighter's hand.
- **State:** `OEData::SetObject(divider, "core.equip.operator", person)` replaces hiding
  the original person (`OF_HIDDEN`, `UserData = v.GetID()`) and spawning a dummy clone.

### 9. Oil absorbent (`UseBindemittel`) and broom (`UseBesen`)
- **Bindemittel:** targets non-burning oil spill (`DummyIsOelspur`; checks `FOXGetFass`
  if `"gsg"` child is enabled). Plays `"usesaw"` + `"cardust01"` (10 s), swaps spill to
  its `*b.e4p` absorbed variant, marks `DummyIsOelspurAbgestreut`, removes contamination,
  and clears equipment.
- **Besen:** targets `DummyIsOelspurAbgestreut`. Plays `"useobjmidloop"` + `"cardust01"`
  (15 s), then deletes the spill and its linked actor (`OEData` replacing `UserData`).
- **KH bug:** `SPERRE` in `Equipment.script` checks `Caller->GetType() == ACTOR_VEHICLE`
  in `CheckTarget` but casts `Person p(Caller)` in `PushActions`.
