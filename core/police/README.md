# Police and traffic (stub, no code yet)

**Purpose:** patrols, arrests, traffic control (checkpoints, diversions, road blocks), pursuits,
police dogs, motorway signals.

**Planned public surface:** commands `OECoreArrest`, `OECoreChase` (on the engine's
`OEPolice` pursuits), `OECoreCheckpoint`, `OECoreDiversion`, `OECorePatrol`.

**Waits for:** **E4**, **E5**, **E6**. `OEPolice` and E1 are built.

**Replaces in KH:** `FOXPOL`, `FOXPuma`, `FOXEquipPol`, `VCmdStreife`, `FOXAutobahn`, `arrest`,
`arrest2`, `Verkehrskontrolle`, `SendDog`, `CallDog`, `hund`, `PCmdUmleitung`, `LZA`.
