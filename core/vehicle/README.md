# Vehicle commands (stub, no code yet)

**Purpose:** put a vehicle in service, crew mount and dismount, upgrade or downgrade variant,
raise or lower the light mast, change outfit (breathing apparatus, chemical suit).

**Planned public surface:** commands `OECoreStart`, `OECoreMount`, `OECoreUpgrade`,
`OECoreMast`, `OECoreChangeOutfit`; functions `PutInService`, `Mount`, `Dismount`. What a
vehicle can do comes from tags and the config tables, not from flag commands.

**Waits for:** **E3** (tags), **E4** (nearest crew), **E5** (waits); config tables.

**Replaces in KH:** `VCmdStart`, `VCmdMount`, `VCmdUpgrade`, `VCmdLichtmast`, `VCmdChange`.
