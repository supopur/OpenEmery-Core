# Core utils

The small shared layer every other module uses. Helpers are classes that you copy into a
script (see "Using a helper"); two commands are whole files.

## Commands

In `Scripts/Game/Command/OECore/util/`:

| Command | What it does |
|---|---|
| `OECoreUnstuck` | moves the unit to free room nearby and shows it if it was hidden. Queue it after spawning or unloading: `unit->PushActionExecuteCommand(ACTION_APPEND, "OECoreUnstuck", unit);` |
| `OECoreDebug` | turns the debug messages in the log on and off (global `core.debug`). No prototype lists it |

## Helpers

| File | Class | Functions | Needs |
|---|---|---|---|
| `config/OECoreConfig` (edit here) | `OECoreConfig` | the default settings | |
| `util/OECoreVersion` | `OECoreVersion` | `Text`, `Major`, `Minor` | |
| `util/OECoreLog` | `OECoreLog` | `Error`, `Warn`, `Info`, `Debug(tag, text)`, `IsDebug`, `SetDebug`, `First(key)` | config |
| `util/OECoreText` | `OECoreText` | `Get`, `Format` (`{1}` `{2}` `{3}`), `Ticker`, `TickerFormat`, `TickerForAll` | Log |
| `util/OECoreRandom` | `OECoreRandom` | `Index(count)` (-1 when empty), `Between`, `Chance`, `FromStrings(list, ...)` | |
| `util/OECoreSpawn` | `OECoreSpawn` | `Place`, `PlaceNew`, `NewVehicle`, `NewPerson`, `NewObject` | Log |
| `util/OECorePrototype` | `OECorePrototype` | `Swap(obj, prototype)` | |
| `util/OECoreRotation` | `OECoreRotation` | `CopyTurned(obj, like, degrees)` | |
| `util/OECoreTime` | `OECoreTime` | `Hour`, `HourBetween`, `IsDay` | config |
| `util/OECorePlayer` | `OECorePlayer` | `Issuer`, `Owner`, `RememberIssuer`, `RememberedIssuer` | |
| `util/OECoreCheck` | `OECoreCheck` | `IsSelf`, `CanAct`, `HandsFree` | |
| `util/OECoreList` | `OECoreList` | `Add`, `Remove`, `Count`, `Get` (named object lists for the whole game) | Log |

## Using a helper

Scripts cannot include each other: each script file is on its own. So a script that uses a
helper holds a copy of it between two markers, with the helpers it needs above it:

```cpp
// >>> OECore helper: config/OECoreConfig
// <<< OECore helper: config/OECoreConfig
// >>> OECore helper: util/OECoreLog
// <<< OECore helper: util/OECoreLog

object MyCommand : CommandScript
{
    MyCommand() { SetIcon("aim"); }
    bool CheckTarget(GameObject *Caller, Actor *Target, int childID) { return true; }
    void PushActions(GameObject *Caller, Actor *Target, int childID)
    {
        OECoreLog::Info("mymod", "ordered");
    }
};
```

Write the two marker lines, then run `tools/oecore_sync.py <your scripts folder>`; it fills
the blocks, and refreshes them after you upgrade the bundle or change `config/`. Without
Python, paste the block from the helper's file by hand. A marker pair with nothing between it
is fine as far as the game is concerned, but the classes are then missing, so always sync
before testing.

## Rules

- `CheckPossible` and `CheckTarget` only read. Do not call `OECoreLog::First`,
  `OECorePlayer::RememberIssuer`, `OECoreList::Add` or `Remove`, or anything that spawns or
  moves, from them.
- Keys start with `core.`; `core.internal.` is private to the bundle.
- A global value overrides a default without editing any file, for example in a mission or
  free-play `OnLoad()`: `OEData::SetGlobalInt("core.day.start", 6);`

## Not here yet

- Timers ("do this in 10 seconds"): waits for **E5** (`OETimer`). `OECoreTime` only reads.
- Finding objects by tag: waits for **E3** (`OETags`); `OECoreList` will use it.
- Nearest unit or place: waits for **E4** (`OEQuery`).
- "Has arrived", "was deleted": waits for **E6** (`OEEvent`).
- Checking which engine features exist (`OE::HasFeature`) is not built in the engine.
  Which modules a mod copied is not detected either: a script only sees its own file.

## Replaces in KH

| Helper | What it replaces |
|---|---|
| `OECoreLog` | bare `System::Log` calls with hand-made tags |
| `OECoreText` | `GetGameString` + `snprintf` + ticker calls (for example in `FOXUTILS`, `Xmlutil`) |
| `OECoreRandom` | picking from numbered string lists (`Xmlutil::GetRandomCar`, `GetRandomPer`) and `rand()%n` with `n` possibly 0 |
| `OECoreSpawn` | create + find free position + move, as in `Xmlutil` and the spawn scripts |
| `OECorePrototype` | role changes by `ChangePrototype` |
| `OECoreRotation` | `Xmlutil::DreheUm` |
| `OECoreTime` | `Xmlutil::Tag` (day or night) |
| `OECorePlayer` | `GetPlayerMP` checks and the remembered-player global in the call menu |
| `OECoreCheck` | the "is this person free" tests in the equipment and triage helpers, the click-on-itself test |
| `OECoreList` | hidden marker commands plus searches through all objects by command or name |
| `OECoreUnstuck` | `FOXUnstuck` |

Not taken over, because they belong to other modules: the alarm and call helpers (dispatch),
the equipment helpers (crew), the triage helpers (police and hospital), the vehicle spawn and
icon helpers (stations) and the bed display (hospital).
