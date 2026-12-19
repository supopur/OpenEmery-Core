# Provenance

The code is new: written to give the same behaviour as the originals named below, without
copying their text or structure. One line per module.

| Module | Replaces (originals read) |
|---|---|
| Core utils | from the Králové Hradiště mod: `FOXUTILS` (the unstick command), and the `Xmlutil`, `FoxEquipHelper`, `THHelper`, `FOXCMOBJHelper`, `KHHelper` helpers (day check, random pick, spawn, rotation, "is free" checks, marker searches) |
| Vehicle commands | Behaviour references listed in [the vehicle spec](core/vehicle/README.md). |
| Crew and equipment | Behaviour references listed in [the crew spec](core/crew/README.md). |
| Tables, lights and drill | AUBMP and Fuchsburg vehicle commands, siren states and movement thresholds informed the response logic. OECore uses native events. The Git-ignored playground uses locally supplied AUBMP assets. |

Contributions are accepted only under MIT-0, and only as your own writing: no copied code,
comments or texts from other mods or the game.
