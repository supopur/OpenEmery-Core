# Vehicles

## Starting a fleet

Define stations, vehicles and crew in [the tables](../tables/README.md).
The [drill mission](../../tests/testmod/Scripts/Game/Mission/fp_freeplay.script)
calls `OECoreFleet::SpawnStation(row, player)` once per station. The helper
skips units already present by fleet ID. It uses each spawn marker's position and
heading, records the parking pose, puts the vehicle in service and boards its crew.
Use `OECoreStart` to start all stations for the caller's player. It raises
`OECoreStationReady` on the caller after processing the station rows.

`OECoreVehicle::PutInService` initializes lights, inventory and commands.
`AssignCrew` records each person's home vehicle. `SetAlarmed` changes the
response state. See [emergency driving](../lights/README.md).

## Crew and station return

| Action | Behavior |
|---|---|
| `OECoreDismount` | Unload passengers and preserve their home assignment. |
| `OECoreMount` | Recall assigned crew, stow equipment, disconnect hoses and lower a raised ladder. |
| `OECoreReturn` | Check for patients and connected hoses, recall crew, then drive home when boarding and stowage finish. Repeat to cancel. |
| `OECoreUpgrade` | Replace an empty, unalarmed unit with the configured upgrade. Check funds before spawning and refund the cost on spawn failure. |

Parking restores the recorded heading, clears the alarm and raises
`OECoreVehicleAvailable`. Stowage times out after 75 seconds with
`OECoreStowFailed`. A 90-second boarding timeout raises `OECoreBoardingFailed`.

## Compartments and power

The [HLF markers](../../tests/playground/OECore_HLF_1.oeproto.oemarkers.toml)
hold standing positions, facing, shutter bindings and item capacities. A marker
with a door appears in the compartment panel. Edit the marker name to change
its label. The panel updates on `OECoreCompartmentsChanged` and closes on
deselection.

1. With the vehicle stopped, have the empty-handed pump operator run
   `OECoreGenerator`. The operator walks to `generator_marker`, faces the unit,
   opens its shutter and deploys the optional `generator_animation` part.
2. After two seconds, `OECoreGeneratorStarted` signals that power is available.
   The looping sound belongs to the vehicle. The generator bay stays open.
3. `OECoreMast` hides the configured `mast_child` and positions the deployed
   `mast` model there. `AnimationFinished` enables `OECoreMastAim`. Aim at a
   target to turn on the floodlights.
4. Lowering the mast turns off the lights, folds it and restores the stowed
   child. Generator shutdown waits for `OECoreMastRetracted` before stopping
   the sound and retracting the generator. `OECoreGeneratorStopped` signals
   that shutdown is complete.

Driving is blocked while powered equipment is deployed or being stowed.
Recall sends the pump operator to shut down power and close open shutters in
marker order. If no operator is outside, the vehicle runs the sequence directly.
`OECoreStowed` and `OECoreVehicleMounted` signal completion.

## Outfits

`OECoreChangeSCBA` equips breathing apparatus. `OECoreChangeChemicalSuit` and
`OECoreChangeAlternateChemicalSuit` select the two configured chemical suits.
Heat protection, chainsaw gear, wetsuits, infection protection and forensics
gear use their corresponding suit keys. `OECoreChangeTurnout` returns the previous
suit to stock. `OECoreInVehicleSCBA` equips up to two eligible passengers and
returns unused sets to stock. Both paths use the same outfit table.
