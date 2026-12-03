# Building CubicAdventurer (2026)

How to assemble the tools and libraries and build CubicAdventurer from source with
**Embarcadero Delphi 13 Florence, Community Edition**. Win32 only for now.

> **DRAFT.** Written from notes and the project files. Items marked **[CONFIRM]** have not been
> checked on a machine that has actually built the project. Library versions are those used for
> the first release.

## What you need

- Windows 10 or 11 and **Delphi 13 Florence Community Edition** (IDE version 37.0). It must be
  installed and registered.
- Git.
- The third-party libraries below.
- Only for packaging a release: GNU make (Cygwin; *not* Delphi's own `make.exe`), Python 3,
  Inno Setup 7 and the `gh` command-line tool. See "Packaging" at the end.

## Get the source

```
git clone https://github.com/DerellLicht/CubicAdventurer.git
```

Work on the `master` branch. The project file is `Source\CubicAdventurer.dproj`
(`CubicAdventurer.dpr` is its main source).

## Libraries

| Library | Source | How it was installed |
|---|---|---|
| Virtual Treeview 8.3 | GetIt | GetIt, built-in installer |
| Mustangpeak Common Library and Mustangpeak ListView (GetIt folders `MustangpeakCommonLibrary-13` and `MustangpeakListView-13`, version 2026.10) | GetIt | GetIt, built-in installer |
| Mustangpeak VirtualShellTools (the shell components) | Git clone | **Manual**: cloned from `https://github.com/TurboPack/MustangpeakVirtualShellTools.git` into its own folder, with its `Source` folder added to the Library path |
| SynEdit | GetIt | GetIt, built-in installer |
| JCL | GetIt (source only) | **Manual build**, see below |
| JVCL | GetIt (source only) | **Manual build**, see below |
| Toolbar2000 (TB2K) and SpTBXLib | GitHub (SilverpointDev/sptbxlib for SpTBX) | **Manual**, see below |
| Graphics32 | GitHub (graphics32/graphics32) | **Manual**; source folder added to the Library path; packages in `Source\Packages\D11 and later` |
| PngComponents | GitHub (UweRaabe/PngComponents) | **Manual**; source folder added to the Library path; packages in `Packages` |

Components that ship inside the repo (CEAction, fcl-xml, DirectX headers, CubicCore, and the
patched Mustangpeak copies under `Source\Components`) need no installation.

Everything is installed for the **Win32** platform only.

### The Community Edition caveat (JCL and JVCL)

The Community Edition cannot run Delphi's command-line compiler. GetIt's installers for JCL and
JVCL therefore fail with "does not support command line compiling" **and still report
success**, so the "installed" label in GetIt is not reliable for them. GetIt only downloads the
source into its `CatalogRepository` folder. Build the packages by hand in the IDE from the group
projects as below.

### JCL

1. In GetIt, install JCL (this only downloads the source).
2. In the JCL source folder, copy `source\include\jcl.template.inc` to `jcld37win32.inc`.
3. Open `packages\JclPackagesD370.groupproj` in the IDE and choose Build All.
4. Add these to the Win32 Library path (Tools > Options > Language > Delphi > Library),
   each under the JCL folder: `lib\d37\win32`, `source\include`, `source\common`,
   `source\windows`, `source\vcl`. Use full paths.

### JVCL

1. In GetIt, install JVCL (source only).
2. Open `packages\D37 Packages.groupproj` and choose Build All (large: about 3 million lines;
   it takes a while).
3. Install the JVCL design-time packages (they show up in the IDE as *JVCL Core Components*,
   *JVCL Custom Controls* and *JVCL Runtime Design Components*).
4. Add these to the Win32 Library path (each under the JVCL folder): `lib\d37\win32`, `common`,
   `run` and `resources`. Without `resources` the build fails on `JvConsts.res`.

### Toolbar2000 and SpTBXLib

1. Get Toolbar2000 and apply its "TB2K Patch" step (SpTBXLib requires it).
2. Build and install the packages `tb2k_d12` and `tb2kdsgn_d12`.
3. Get SpTBXLib (it needs Delphi XE2 or newer; it works with Delphi 13) and build and install
   `SpTBXLib` and `SpTBXLibDsgn`.
4. Add the `Source` folder of each to the Win32 Library path.

### Graphics32 and PngComponents

Both were installed by hand from their GitHub sources. Add the `Source` folder of each to the
Win32 Library path (see the list below). Build and install their design packages (*Graphics32
Design Time Package* and *Png Components Designtime* in the IDE's list).

Where the packages are (from the two repositories as of 2026-11-04; the exact files used for
the first release were not recorded):

- Graphics32: `Source\Packages\D11 and later` holds the runtime package (`GR32_R`) and the
  design-time package (`GR32_D`). Build the runtime package first.
- PngComponents: `Packages\PngComponents.groupproj` builds `PngComponents` (runtime) and
  `PngComponentsDesign` (design-time). This is the fork by Uwe Raabe, not the original
  library.

### VirtualShellTools

```
git clone https://github.com/TurboPack/MustangpeakVirtualShellTools.git
```

Clone it anywhere convenient and add its `Source` folder to the Win32 Library path.

## Design-time packages

After the libraries are built, these design packages should be installed in the IDE
(Component > Install Packages), with their boxes checked. Delphi's own packages are not listed.

- Virtual Treeview: *VirtualTreeView Controls*
- Mustangpeak: *Mustangpeak Common Library Delphi DesignTime Package*, *Mustangpeak EasyListview
  Designtime Package* and *Virtual Shell Tools Delphi Designtime Package*
- SynEdit: *TurboPack SynEdit Delphi designtime package*
- JVCL: *JVCL Core Components*, *JVCL Custom Controls*, *JVCL Runtime Design Components*
- Toolbar2000: *Toolbar2000 Design Package (Jordan Russell)* and *Toolbar2000 -- SpTBXLib Design
  Package*
- Graphics32: *Graphics32 Design Time Package*
- PngComponents: *Png Components Designtime*
- **This project's own package:** *CubicAdventurer design-time components (TCEToolbar,
  TCEToolbarAction, ...)*. Open `Source\CE_Design.dproj`, build it and install it **last**, after
  the libraries above. Without it the forms that use these components cannot be opened in the
  form designer. The package is design-time only: `CubicAdventurer.dproj` does not refer to
  it, and the exe compiles the toolbar units (`CE_Toolbar`, `CE_SpTBXItems`, `CE_TBActions`)
  from source, so building the exe should not need it. **[CONFIRM: not yet tried on a machine
  without the package]**

## The Library path

This is the Win32 Library path the project was built with (Tools > Options > Language >
Delphi > Library > Win32), after the Delphi defaults. `$(BDSCatalogRepository)` is the GetIt
download folder (`Documents\Embarcadero\Studio\37.0\CatalogRepository`). Entries under it come
from GetIt; the others are wherever you cloned or unpacked the library.

```
$(BDSCatalogRepository)\VirtualTreeview_by_JamSoftware-13\8.3\source\
$(BDSCatalogRepository)\MustangpeakCommonLibrary-13\2026.10\source\
$(BDSCatalogRepository)\MustangpeakListView-13\2026.10\source\
<VirtualShellTools clone>\Source
$(BDSCatalogRepository)\SynEdit-13\2026.10\source\
$(BDSCatalogRepository)\SynEdit-13\2026.10\source\Highlighters\
<Toolbar2000>\Source
<SpTBXLib>\Source
$(BDSCatalogRepository)\JEDICodeLibraryJCL-13\2026.08\lib\d37\win32
$(BDSCatalogRepository)\JEDICodeLibraryJCL-13\2026.08\source\include
$(BDSCatalogRepository)\JEDICodeLibraryJCL-13\2026.08\source\common
$(BDSCatalogRepository)\JEDICodeLibraryJCL-13\2026.08\source\windows
$(BDSCatalogRepository)\JEDICodeLibraryJCL-13\2026.08\source\vcl
$(BDSCatalogRepository)\JEDIVisualComponentLibraryJVCL-13\2026.08\lib\d37\win32
$(BDSCatalogRepository)\JEDIVisualComponentLibraryJVCL-13\2026.08\common
$(BDSCatalogRepository)\JEDIVisualComponentLibraryJVCL-13\2026.08\run
<graphics32>\Source
<PngComponents>\Source
$(BDSCatalogRepository)\JEDIVisualComponentLibraryJVCL-13\2026.08\resources
```

The GetIt folder names carry version numbers (`8.3`, `2026.10`, `2026.08`); if you install
different versions, adjust them. Greyed entries in the IDE's list are paths that do not exist.

## Build the program

1. Open `Source\CubicAdventurer.dproj` in the IDE.
2. Make sure the target is **Win32**. Choose the **Debug** or **Release** configuration.
   Debug defines `DEBUG` and turns range checking on. Release defines `RELEASE` and leaves
   range checking off.
3. Build (Shift+F9). If the compiler shows errors that look stale after pulling changes, use
   Project > Build (not Compile) and close all files first (File > Close All).
4. The exe lands in the **repository root** (`CubicAdventurer.exe`) and the compiled units in
   `dcu\` next to it. `7z.dll` must sit beside the exe; it is in the repo root already.

Notes:

- Do not save forms in the IDE if the toolbar components cannot load (a message about
  `TCEToolbar`, `TCEToolbarAction` or `TPngImageList` means the libraries are not installed
  correctly yet). Saving then would damage the `.dfm` files.
- If you run from the IDE, the program keeps its settings next to the exe (there is no
  `settings.path` in the repo root); `settings.xml`, `layout.xml` and `sessions.xml` are
  created there and are ignored by git.
- The installed program reads its settings from `%APPDATA%\CubicAdventurer\`, controlled by
  `settings.path` in its folder (see `installer\settings.path`).

## Default layout and settings

A new user (no settings folder yet) starts with the layout and settings built into the exe: the
Folders panel on the left and the file list on the right, with the other panels closed. The
source files are `Source\Defaults\layout.xml` and `Source\Defaults\settings.xml`; the exe embeds
them through `Source\CE_Resources.rc` and the compiled `Source\CE_Resources.res`.

To change the defaults, replace those two files (for example with ones the program wrote after a
clean start and the layout you want), then run `python tools\make_default_res.py` and rebuild the
program. `python tools\make_default_res.py --check` reports whether the `.res` is up to date.
Python 3 is enough; the Delphi resource compiler (`BRCC32`) is not needed.

## Other compilers (Lazarus)

CubicAdventurer builds with Delphi only. It cannot be built with Lazarus (the free Pascal
environment based on the Free Pascal Compiler), because three libraries it depends on have no
Lazarus version: SpTBXLib with Toolbar2000 (toolbars and menus), the Mustangpeak shell tools
(the file list and folder tree, which are built on Windows shell items) and the JVCL docking
components (the dockable panels). A Lazarus version would have to replace all three, which
makes it a separate program, not a different way to build this one. Forks are welcome under
the project's license.

## Troubleshooting

- **A library unit is "not found" (F1026 or F2613):** its source folder is missing from the
  Library path, or only the package was built and the paths were never added.
- **`JvConsts.res` not found:** add the JVCL `resources` folder to the Library path.
- **JCL or JVCL "installed" in GetIt but nothing works:** see the Community Edition caveat above.
- **Unexpected errors right after `git pull`:** File > Close All (answer No to save prompts),
  then Build.

## Packaging a release

The program itself is built in the IDE. A `Makefile` handles the rest (GNU make required):

1. Put the new version at the top of `CHANGELOG.md` (`## [x.yy] - YYYY-MM-DD`).
2. `make sync-version` writes that version into the project file.
3. Rebuild in the IDE (Shift+F9). `make check` verifies the exe carries the version.
4. `make dist` builds the Inno Setup installer and zips it (output in `installer\output\`).
5. `make release` tags the release, pushes the tag and creates the GitHub release. It uploads the
   installer zip, the portable zip and `Skins_3dc.zip` (the optional themes, built by
   `make skins-zip`; a separate download, not part of the installer).

`make installer` (and so `make dist`) stops if `Documents\Keyboard.md` no longer matches the keys in
the source: after changing a default hotkey in a `.dfm` file, or `tools\keyboard_fixed.md` (the keys
that are not commands), run `make keyboard` and commit the two files it writes (`Documents\Keyboard.md`
and its copy in `portable\Documents`).

Run `make help` for the other targets.

## Building the portable edition

The portable edition is a zip file that runs from any folder (a USB stick, for example) and keeps
its settings next to the exe. It is the installed program folder with one change: `settings.path`
holds only `.\`, which means "the folder the exe is in".

The `portable\` folder in the repo root is its skeleton. It holds what rarely changes: `Skins`,
`Locale`, `Documents\License.txt`, `Documents\CA.display.example.jpg` (the image the README
shows) and the portable `settings.path`. It does not hold the files that `make portable` copies
in (`CubicAdventurer.exe`, `7z.dll`, `README.md`, `CHANGELOG.md`), which `.gitignore` keeps out
of git.

### Building the zip for a new version

After the version is built and checked (steps 1 to 3 of "Packaging a release"):

    make portable

This first makes `portable\Locale` match `Locale` (`make sync-locale` does only that step) and
checks that the rest of `portable\` has not fallen behind the repo (see below). It then copies
`CubicAdventurer.exe`, `7z.dll`, `README.md` and `CHANGELOG.md` into `portable\` and writes
`portable\CubicAdventurerV<version>.portable.zip`. Each run first deletes the zip files already in
`portable\`, so only the newest one is there. `make portable` does not depend on `make dist`, and
the order does not matter. `make release` and `make update` run both and upload both zip files.

To test a build, unzip it into a new folder, run it, and check that nothing is created in
`%APPDATA%\CubicAdventurer`. Do not run the program from `portable\` itself: it would write its
settings files there (`.gitignore` ignores them and `make portable` leaves them out of the zip, but
delete them anyway).

### Keeping `portable\` in step with the installer

The skeleton is a copy, so it can fall behind. `make portable` (or `make check-portable`) compares
`Skins` and `Locale` with the repo root, and each file in `portable\Documents` with its twin in
`Documents`, prints every difference and stops. Update `portable\` to match. For `Locale`,
`make sync-locale` does this: it copies new and changed files, and deletes any that are only in
`portable\Locale`. Commit what it changes. `make release` and `make update` check before they
sync, so they stop if the committed copy is out of date. The check cannot
see a change to the file list in `installer\CubicAdventurer.iss`, so when that list changes,
update `portable\` by hand. To see exactly what the installer ships: `make installer`, uninstall the
program (an upgrade install never removes files that a newer installer no longer ships, so only a
fresh install shows the true list), `make install` (it opens the setup wizard when the program is
not installed), then compare the install folder with `portable\`. The only differences should be
the files `make portable` adds (including `7z.dll`), `unins000.*`, and `settings.path`.
