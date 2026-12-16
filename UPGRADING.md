# Moving a mod to a newer release

1. Read [CHANGELOG.md](CHANGELOG.md): which edit-here files changed, and what behaves
   differently.
2. `Scripts/Game/Command/OECore/`: replace the files you never changed with the new ones.
   For a file you did change, merge by hand from a diff of the old and new release (files are
   small on purpose).
3. `config/OECoreConfig.script`: keep your values, add the new settings with their defaults
   and drop the removed ones.
4. `strings/`: add the new keys to your tables.
5. Refresh the helper copies in all your scripts, including your own commands:
   `python3 tools/oecore_sync.py --config <your config folder> <your mod>/Scripts`
   Anything between the `OECore helper` markers is replaced; nothing else is. If you changed
   a helper inside a script, give your version another class name and remove the markers
   first, or the change is lost. `--check` shows what would change without writing.
6. Run your mod's own tests or play it.

The sync tool keeps the whole mod on one version of each helper. To keep one module's commands
at an older version, keep that module's files and skip step 2 for them.

Semantic versioning: documented commands, functions, `core.` keys and config names stay within
a major version. A function is deprecated for one minor release before it is removed.
