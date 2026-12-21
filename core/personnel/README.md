# Personnel (stub, no code yet)

**Purpose:** the people of a station: roster, roles (emergency doctor, paramedic, first aider,
breathing-apparatus wearer, commander), day and night shifts, spare crew, filling the seats of
an alarmed vehicle.

**Planned public surface:** functions `Crew::Fill`, `Roster`, `Role`; shift settings; roles as
data, not one flag command per role.

**Waits for:** **E3** (tags), **E5** (shift change by game time); config tables. E2 (global
shift state) is built.

**Replaces in KH:** `FOXPersonal`, `FOXBFEPers`, the crew pass of the 10 s loop in `FOXBFE`,
role changes by swapping prototypes.
