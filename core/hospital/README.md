# Hospital and beds (stub, no code yet)

**Purpose:** hospitals with wards and bed counts, choosing a hospital for a transported
patient, transfer when full, the bed display.

**Planned public surface:** functions `Hospital::Beds`, `Reserve`, `Release`, `Choose`; event
`core.beds_changed`; hospitals and capacities from the config table. No player limit.

**Waits for:** **E6** (events); an HUD API for a good display. E2 is built.

**Replaces in KH:** `VCmdHospital`, `FOXKHDisplay`, `PCmdStretcher`, `GetPatient`, `Sichtung`,
`heal`, `Evacuate`.
