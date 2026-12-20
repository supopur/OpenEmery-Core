# Updating a mod

OECore is under active development. Commands, settings and events can change
between revisions. Review the [change log](CHANGELOG.md) and update all
callers, prototype command lists and configuration together.

1. Save your changes in version control. Replace the bundle's command directory
   with the current files. Keep custom commands in a separate directory.
2. Review [the table fields](core/tables/README.md), marker names, model
   attachments, [helper settings](config/OECoreConfig.script) and
   [translation keys](strings/OECore_en.xml).
3. Refresh shared code from this checkout. Only marked helper blocks are
   replaced. Use `--check` to preview changes.

   ```sh
   python3 tools/oecore_sync.py --config path/to/config path/to/mod/Scripts
   ```

4. Load your mod and verify any changed commands. The
   [playground checks](README.md#runner) exercise the example fleet.
