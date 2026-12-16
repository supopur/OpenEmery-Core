# Config tables (stub, no code yet)

**Purpose:** typed settings and tables that a mod edits as data (vehicle catalogue, shift
hours, call limits, bed counts, ranges, speeds, sample names, which module is on), instead of
numbers in code and `GetGameString` + `atoi`.

**Planned public surface:** functions `OECore::Config` reading `GetInt`, `GetFloat`,
`GetBool`, `GetString` and tables (rows, fields, find a row by key); data files in a mod's
`Config/` folder.

**Waits for:** an engine feature `OEConfig` (read-only layered tables, not built) and the
choice of its file format. E1 is built.

**Replaces in KH:** the `GetGameString` + `atoi` configuration in `FOXBFE`, `FOXPersonal`,
`FOXCallManager` and `VCmdHospital`; the numbers kept in step by hand across files (vehicle
count, call limit); the vehicle catalogue repeated in two files.
