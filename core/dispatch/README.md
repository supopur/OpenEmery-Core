# Dispatch, alarm and callouts (stub, no code yet)

**Purpose:** callouts, the call board, the alarm menu, alarm chains, call states, call abort and
the call generator. A callout is a config row. **A unit moves only because a player dispatched
it**; callouts are only added or improved.

**Planned public surface:** functions `Dispatch::OpenCall`, `CloseCall`, `Calls`, `Assign`,
`Eta`, `NearestFree`; events `core.call_opened`, `core.call_assigned`, `core.call_closed`;
commands for the alarm menu. Call state keyed by id, with no fixed number of calls.

**Waits for:** **E3**, **E4** (driving time, nearest by road), **E5**, **E6**; config tables;
the stations module; an HUD API for the menu; possibly an engine call board.

**Replaces in KH:** `FOXCallManager`, `FOXCMUtils`, `FOXBFEEinsatz`, `FOXDemo`,
`FOXEinsatzAbbruch`, the alarm menus `FOXAlarmMenuFIREA`, `FIREB`, `POL`, `RDA`, `RDB`.
