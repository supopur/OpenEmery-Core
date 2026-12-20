# Change log

## Unreleased

### Changes for mod authors

- [Water and attack lines](core/crew/water.md) require the enhanced OEWater API
  and matching protocol 31 client and server. Configure pump ratings per
  vehicle and author each port on the prototype.
- Equipment handling uses timed animations. Pickup and outfit changes complete
  through the action queue. Interrupted handovers no longer leave a pickup loop.

- Start fleets from [station and fleet rows](core/tables/README.md). The
  station ID selects the default map marker. Choose `nearest_road` explicitly
  for coordinate-based placement. The first-seat operator uses `pump_operator`.
- Configure `generator_marker`, `generator_animation`, `mast_child`, `mast`,
  `divider`, upgrade settings and suit counts in vehicle rows. Missing suit
  counts mean zero stock. Outfit prototypes come from the outfit table.
- Update prototype command lists using the [equipment guide](core/crew/README.md)
  and [vehicle guide](core/vehicle/README.md). Replace the whole command
  directory to remove retired scripts. Portable pump state uses
  `core.portable_pump.*`.
- Use `OECoreAutomaticResponse` for automatic driving policy. Subscribe to
  `OECoreResponseStarted`, `OECoreOnScene` and `OECoreDriveCompleted` for
  movement updates. `OECoreStopResponseAudio` stops tracked horns and sirens.
- HLF markers use English location names. Update existing local marker names
  and `generator_marker` together. Back up editor changes before rebuilding
  the [playground](README.md#run-the-drill).
- Refresh [English command labels](strings/OECore_en.xml) and translations.

### Included features

- Emergency lighting, sirens, configurable per-unit horn audio and traffic advisors.
- Destination facing, boarding, crew recall and parking.
- Compartment inventory, generator controls and an aimable light mast.
- A freeplay drill with a smoking training car and optional ignition.
- Shared helpers, a script synchronization tool and OECore gameplay checks.
