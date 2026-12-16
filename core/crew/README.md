# Crew and equipment (stub, no code yet)

**Purpose:** who rides where and who carries what; taking and putting back equipment; using it
(hoses, portable pump, chainsaw, shears, e-case); carried state per person.

**Planned public surface:** functions `Equip::Give`, `Take`, `Has`, `Carried`; commands
`OECoreEquip*` (a menu of what a unit has); the item catalogue in a config table; carried items
in `OEData`, never a flag command per item.

**Waits for:** **E3**, **E4**, **E5**; config tables. The engine's equipment functions exist.

**Replaces in KH:** `FOXEquip`, `FOXEquipUse`, `FOXEquipTS`, `FOXEquipDummy`, `FOXEquipPol`,
the empty `GetAxe`, `GetEmcase`, `GetExtinguisher`, `GetFirehose`, `GetShears`,
`Equipment.script` and the block flag commands.
