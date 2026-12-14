# CubicAdventurer Python scripts

Examples assume the folders under `D:\SourceCode\Git\CubicAdventurer`.
`python SCRIPT -h` lists the options of the skin scripts marked (h).

## Skin scripts

| Script | What it does | Writes |
|---|---|---|
| `SkinManager/skn_colors.py` (h) | Look at and edit a skin's colors: `list`, `replace`, `set`, `rename`, `contrast` | only with `-w` or `-o NAME` |
| `Skins_3dc/copy_skin_elements.py` | Copy colors from one skin into a new copy of another, following a config file; can build button bevels; makes button hover colors to match | always writes the `output=` skin |
| `tools/fix_skin_hover.py` (h) | Make a mouse-over color visible where it is missing or too close to Normal | only with `-w` |
| `SkinManager/fix_skin_colors.py` (h) | Fill in missing text colors and replace Windows color names, so Windows/WindowBlinds colors do not show through | only with `-w` |
| `SkinManager/make_reference_skin.py` (h) | `make`: a skin with a different color in every slot. `find COLOR`: which slot a picked color came from | `make` writes a skin |
| `SkinManager/3dc2skn.py` (h) | **Retired.** Convert `.3dc`/`.3dl` schemes to skins; SkinPreview does this now | yes (keeps existing files unless `-f`) |

### Typical commands (run from `Skins_3dc`)

```
python copy_skin_elements.py [CONFIG]
python ..\tools\fix_skin_hover.py -w SKIN.skn --only Button
python ..\SkinManager\skn_colors.py contrast desert_mist.skn
python ..\SkinManager\fix_skin_colors.py -w desert_mist.skn
```

- `fix_skin_hover.py`: put the file name before `--only`.
- `copy_skin_elements.py`: the default config is `copy_skin_elements.txt`.

## Build and release scripts (`tools/`)

Run from the repository root. Most are run for you by `make`.

| Script | What it does |
|---|---|
| `version_tool.py` | `sync` puts the CHANGELOG version into the Delphi project; `check-dproj` and `check-exe` verify it |
| `release_notes.py VERSION` | Print one version's CHANGELOG section, for GitHub release notes |
| `keyboard_doc.py` | Write `Documents/Keyboard.md` from the program's shortcuts (`--check`: is it current?) |
| `sync_portable.py portable` | Copy changed Skins, Locale and Documents into portable/. **Deletes files that are only in portable/Skins or portable/Locale** |
| `stop_app.py NAME` | Force-close NAME.exe if it is running |
| `make_default_res.py` | **By hand:** rebuild the built-in default layout and settings after editing `Source/Defaults` (`--check`) |

## Test aids (`tools/`)

| Script | What it does |
|---|---|
| `rename_test.py` | After 10 seconds, renames `test.txt` in the current folder (tests CA's rename box). Use a temporary folder |
| `assoc_notify.py` | After 10 seconds, sends the "file associations changed" notice installers send. Changes nothing |
