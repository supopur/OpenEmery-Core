# Configuration tables

Copy [the example](../../tests/testmod/Config/oetables.toml) to `Config/oetables.toml` in your mod.
Restart freeplay after editing. No script regeneration is needed for TOML changes.

Each row has a unique string `id` within its table. Higher-priority mods replace the
entire row with the same ID. Prototype paths must match the vehicle's script path exactly.

| Table | ID | Other fields |
|---|---|---|
| `stations` | Map marker name | Optional fallback `x`, `y`, `z` for the nearest road. |
| `fleet` | Unique vehicle name | `station`, `vehicle` prototype, optional `spawn` map marker (legacy actor fallback), `crew` and optional first-seat `machinist` prototypes, integer `seats` and initial `alarmed` state |
| `vehicles` | Vehicle prototype | `blue` initial switch, `siren` sample path, [response settings](../lights/README.md), `mast` prototype, `upgrade` prototype, integer `cost` and suit counts |
| `equipment` | Unique inventory row | `vehicle` prototype, `item` such as `extinguisher` or `firehose`, integer `count` |
| `outfits` | Suit name | `prototype`, optional numeric `fire` resistance |

Suit keys are `scba`, `csa`, `csa2`, `heat`, `chainsaw`, `wetsuit`, `infection` and `forensics`.
The [playground](../../tests/playground/oetables.toml) uses native position markers.
Set `generator_marker` to the marker name for the generator, `generator_anyone` to
allow other crew to operate it, `compartment_menu` to show manual controls, and
`close_on_move` to close shutters on departure (false blocks movement until closed).
Each item in [marker equipment](../../tests/playground/OECore_HLF_1.oeproto.oemarkers.toml) overrides
its equipment table row. For other items use one equipment row per vehicle and item. A positive count grants the matching
`core.equip.has.<item>` tag. The prototype must also support that equipment.

Freeplay calls `OECoreFleet::Spawn(station, position, player)` directly.
For a station controller run `Game::ExecuteCommand("OECoreStart", controller, controller)` once per station.
The controller's name or `core.start.station` selects the fleet. Without a named
spawn, the script uses `core.start.position` or the controller position.
The older `core.start.count` and indexed OEData keys take precedence when set.
