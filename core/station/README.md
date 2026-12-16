# Stations and FMS (stub, no code yet)

**Purpose:** the station registry (stations, their vehicles, parking and exit lights), radio
status codes (German FMS 1-9) as data and events, the free-play start that spawns each
station's vehicles, and the clock and loop that run the day. The loop keeps its pace.

**Planned public surface:** functions `Station::Find`, `Vehicles`, `Status`, `SetStatus`;
event `core.status_changed`; settings for loop pace and clock factor.

**Waits for:** **E3**, **E4**, **E5**, **E6**; config tables. E2 is built.

**Replaces in KH:** `FOXBFE`, `FOXBFEINIT`, `FOXSpawn`, `FOXGF`, `FOXTHL`, `FOXGSteuerung`,
`FOXExtern`, `wachampel`.
