# Emergency response

The [playground profile](../../tests/playground/oetables.toml) starts the HLF alarmed
with automatic mode enabled. The fleet assigns `OECoreDrive` to each unit.
At least one passenger is required. The driver qualification system is deferred.

| Control | Effect |
|---|---|
| Blue lights | Enables headlights and emergency speed. Switching off ends audio and restores civilian speed, leaving headlights unchanged. |
| Siren | Plays the configured attached loop and enables blue lights. Manual playback can be started while stationary. |
| Automatic (`OECoreAutomaticResponse`) | Sets the policy for the next order. The icon shows the action available. |
| Headlights, hazards, scene | Independent controls. Driving clears hazards and scene lighting. |
| Right Ctrl + move | Suppresses automatic response for this order and switches off emergency lights and audio. |

Vehicle settings use script speeds and world distances. With automatic mode enabled,
moves longer than `response_distance` (800) use `emergency_speed` (6.5), while
shorter moves use `short_speed` (3). Manual mode uses `civilian_speed` (5).
The siren stops within `approach_distance` (400). Arrival or interruption releases
lights activated by the order. Manually enabled blue lights stay on.
An automatic emergency departure raises `OECoreResponseStarted`. Successful
arrival without patients raises `OECoreOnScene` for an alarmed unit or
`OECoreDriveCompleted` otherwise.

The engine handles beacons and civilian yielding. Set `yield_traffic = false` on a
vehicle to disable yielding for it. A native ResponseBlocked event triggers one
attention signal per blockage. On lights alone, positive `attention_seconds` plays
a timed burst of the normal siren. Set this to 0 for horn-only operation.
When already running a siren, the vehicle plays the configured `horn` once.
Set `horn` and `horn_interrupts` on each `[[fleet]]` unit. Omitted values inherit
from its `[[vehicles]]` prototype. An empty path disables that unit's horn.
The playground HLF looks for `Audio/FX/car sounds/1_HLF_1/airhorn.wav` in the mod.
Missing audio is skipped. With `horn_interrupts = true` the loop is muted until
the horn ends. Set false to mix both sounds. No repeating timer polls the vehicle.

## Traffic advisor

Set `traffic_advisor = true` in a vehicle row to install a single advisor button.
It reads the native light groups and cycles off, `ta_left`, `ta_center`,
`ta_right`, off. Starting a drive clears these groups. The HLF uses
[a six-lamp rear bar](../../tests/playground/1_HLF_1.oelights.toml) with a
center-out sweep in the middle setting. No traffic redirection objects are created.
