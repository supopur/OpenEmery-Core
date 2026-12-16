# Lights and siren (stub, no code yet)

**Purpose:** blue lights, hazard lights, rear warning bar, siren and the emergency speed rule.
Only the mod's siren is heard; it stops on arrival or when the vehicle stops.

**Planned public surface:** commands `OECoreBlueLights`, `OECoreSiren`, `OECoreHazard`,
`OECoreRearWarning` (each one button with a state); functions `Blue`, `Siren`, `IsSirenOn`,
`Hazard`, `RearWarning`. State in `OEData` (`core.siren`, `core.blue`).

**Waits for:** lights step 8 in the engine (rotating beacons, flash patterns). Stopping the
siren on arrival is better with **E5** (timers) and **E6** (events).

**Replaces in KH:** `Sirens.SCRIPT`, `VCmdLights`, `LADirectionalLights`, the siren stop in
`move.script`, the "has siren" dummy commands and the helper objects with their 2 s loops.
