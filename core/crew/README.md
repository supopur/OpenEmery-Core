# Crew and equipment

The [playground](../../tests/playground/oetables.toml) gives the crew a hose,
an extinguisher and the return command. Open the equipment button to see the
available items. Open it again to return to the main command bar.

See [water and attack lines](water.md) for pump operation and automatic hose pickup.
Pickup animations run only during the timed action. Cancelling the order removes
the animation with it.

## Pickup and return

1. Choose `OECoreEquipGetExtinguisher` or `OECoreEquipGetFirehose`.
   Target a vehicle directly or target the firefighter to search for a tagged
   vehicle within `EquipSearchRadius`. Left Shift disables the self-target search.
2. `OEMarkers::ForItem` resolves the compartment. The person walks to the marker
   and turns along its forward axis. Equipment configured without a marker uses
   the vehicle door.
3. At handover, `OECoreCollect` checks the vehicle and person again and opens
   the shutter. Walking away before handover leaves stock unchanged.
   `OECoreVerifyPickup` checks that the equipment reached the person.
4. `OECoreReturnEquipment` takes the item back to its source. Returning reserved
   stock raises `OECoreCompartmentsChanged` so an open panel can refresh.

Use `OECoreEquip::Has`, `Carried` and `Source` to read the carried item and its
source. `Give` and `Take` update that state. Stock belongs to each vehicle.
See [equipment configuration](../tables/README.md).

## Optional commands

Assign these commands to roles that need them. The playground exercises only
the extinguisher and hose loadout.

| Menu | Items |
|---|---|
| `OECoreFireEquipment` | Portable pump |
| `OECoreRescueEquipment` | Rescue shears |
| `OECoreSpecialEquipment` | Axe, chainsaw and medical kit |

Menu selection belongs to the issuing player. Left Ctrl closes an optional
menu. `OECoreTakeMedicalKit` uses the person's assigned vehicle. The item key
is `medical_kit`.

The item actions include `OECoreUseExtinguisher`, `OECoreUseStandpipe`,
`OECoreUseDivider`, `OECoreUseAbsorbent` and `OECoreUseBroom`. Configure
`divider` on the source vehicle to select the placed model.

## Portable pump

`OECoreTakePortablePump` requires four selected carriers. They must reach
the same source. The source uses the `core.portable_pump.available` tag
when stocked and the return target uses `core.portable_pump.home`.
Each carrier holds a reference to its source so releasing one crew leaves
other crews alone.

Use `OECoreSetDownPortablePump` to deploy the pump. `OECoreOpenPortablePump`
requires a water target within the configured distance range. Disconnect
hoses before closing or lifting the pump. `OECoreReturnPortablePump` waits
for arrival at the home vehicle before returning the pump to stock.
