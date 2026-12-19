# Changelog

Every release lists what was added, changed (behaviour) and removed, and **which edit-here
files changed** (`config/`, `ext/`, `strings/`). Breaking changes only in major versions.

## 0.1.0 (not released)

**Edit-here files:** all new: `config/OECoreConfig.script`, `strings/OECore_en.xml`, `ext/`
(empty).

**Added**
- Repository layout, MIT-0 licence, a description of every planned module.
- Core utils: commands `OECoreUnstuck`, `OECoreDebug`; helpers `OECoreVersion`, `OECoreLog`,
  `OECoreText`, `OECoreRandom`, `OECoreSpawn`, `OECorePrototype`, `OECoreRotation`,
  `OECoreTime`, `OECorePlayer`, `OECoreCheck`, `OECoreList`.
- `tools/oecore_sync.py` and the test mod.
- TOML fleet, equipment and outfit configuration in `Config/oetables.toml`.
- Blue lights, siren, hazard lights, per-unit air horns and emergency driving.
- Traffic advisor sequences, immediate destination marker rotation, crew recall
  before returning to station and restored parking orientation.
- Vehicle startup, mounting, dismounting, station return, upgrades, mast and outfit commands.
- Equipment tabs, pickup, inventory returns, use commands and a portable pump.
- A freeplay drill and separate runner modes for staging, playing and checking the mod.

**Changed**

- The bundle requires OpenEmery's table, road point and response APIs. Existing
  station OEData counts still take precedence over fleet rows. New command labels
  are in `strings/OECore_en.xml`.
