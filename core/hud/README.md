# HUD buttons (stub, no code yet)

**Purpose:** buttons with states, badges, numeric displays and panels, written against an
engine HUD API instead of swapping command objects. Until then, other modules keep the old
button technique in one place here.

**Planned public surface:** functions `Ui::StateButton`, `Badge`, `Number` (names depend on
the HUD API).

**Waits for:** an engine HUD API (`OEHud`, not designed yet) and **E6** (events). E2
(per-player data) is built.

**Replaces in KH:** the button code spread over `FOXAlarmMenu*`, `FOXKHDisplay` and `FOXCM*`
(`SetIcon`, `SetCursor`, `SetPriority` and `SetGroupID` swaps).
