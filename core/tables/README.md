# Configuration tables

Copy [the example](../../tests/testmod/Config/oetables.toml) into your mod as
`Config/oetables.toml`. Restart freeplay after editing. Each row has an `id`
unique within its table. Higher-priority mods replace the entire row with the
same ID. Prototype paths must match the vehicle's script path exactly.

| Table | ID | Settings |
|---|---|---|
| `stations` | Station name | Use a matching map marker. To explicitly allow road placement, set `nearest_road = true` and supply `x`, `y`, `z`. |
| `fleet` | Unit name | `station`, `vehicle`, optional `spawn` marker, `crew`, optional first-seat `pump_operator`, `seats`, `alarmed`, `horn` and `horn_interrupts`. |
| `vehicles` | Prototype path | [Response settings](../lights/README.md), hardware bindings, suit counts, optional `divider` and `upgrade` prototypes and upgrade `cost`. |
| `equipment` | Inventory row name | `vehicle`, `item` and integer `count`. |
| `outfits` | Suit name | `prototype` and optional numeric `fire` resistance. |

A fleet row uses its station marker unless `spawn` names a different one.
A missing explicit unit marker logs a warning and skips the unit. The
[playground](../../tests/playground/oetables.toml) shows a complete example.

## Hardware

- `compartment_menu` enables the shutter panel. `close_on_move` closes open
  shutters on departure. Set it to false to require manual closure.
- `generator_marker` identifies where the operator stands.
  `generator_animation` names the optional moving part. `generator_anyone`
  allows other crew to operate the generator.
- `mast_child` selects the stowed attachment and `mast` supplies the deployed
  prototype. Attachment names match the model in the editor.

## Inventory

[Marker equipment](../../tests/playground/OECore_HLF_1.oeproto.oemarkers.toml)
sets the capacity and location of an item. Use an equipment row for an item
without a marker. The vehicle prototype must support the equipment.

Suit counts default to zero. Use `scba`, `chemical_suit`,
`alternate_chemical_suit`, `heat`, `chainsaw`, `wetsuit`, `infection` and
`forensics`. The outfit ID `turnout` selects ordinary protective clothing.
