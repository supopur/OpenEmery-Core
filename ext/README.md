# Extension hooks (edit here)

Empty for now: core utils need no hooks.

A module that lets a mod add behaviour will call a command by a fixed name (for example
`OECoreOnCallOpened`) at the point concerned; the mod writes that command in its own file.
Because it is a command, no shared code or include is needed. An upgrade never touches a
mod's hook files.
