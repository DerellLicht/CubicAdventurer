# Building CubicAdventurer (2026)

How to assemble the tools and libraries and build CubicAdventurer from source with
**Embarcadero Delphi 13 Florence**. Win32 only for now.

> **DRAFT.** Written from notes and checked on a clean Windows VM for the program build.
> Library versions are those used for the first release; a full review is pending.

## What you need

- Windows 10 or 11 and **Delphi 13 Florence** (IDE version 37.0), installed and registered. The
  Community Edition is enough; a trial or paid edition also works and can additionally build from
  the command line (see "Build the program").
- Git.
- **SpTBXLib** is bundled in the repository. **Toolbar2000** is *not* bundled (it is GPL-or-
  commercial); `Components\tb2k\fetch.sh` fetches and patches it from the
  official source. See "Toolbar2000 and SpTBXLib" below.
- For opening forms in the IDE: the design-time packages listed under "Design-time packages".
  The exe does not need them, and the full JCL/JVCL sources are not needed (see the JVCL
  note below).
- Only for packaging a release: GNU make (Cygwin; *not* Delphi's own `make.exe`), Python 3,
  Inno Setup 7 and the `gh` command-line tool. See "Packaging" at the end.

## Get the source

```
git clone https://github.com/DerellLicht/CubicAdventurer.git
```

Work on the `master` branch. The project file is `Source\CubicAdventurer.dproj`
(`CubicAdventurer.dpr` is its main source).

## Libraries

Most libraries are in the repository. The project's `DCC_UnitSearchPath` points at them, so the
exe builds without any Library-path entries for them.

| Library | Where it is | What you do |
|---|---|---|
| SynEdit | `Components\synedit` | Nothing for the exe. The designer needs its design package (see below). |
| Graphics32 | `Components\graphics32` | Nothing for the exe. The designer needs its design package. |
| Virtual Treeview | `Components\virtualtreeview` | Nothing for the exe. The designer needs its design package. |
| JCL | `Components\jcl` | Nothing for the exe. Full JCL source is needed only to build JVCL's design packages. |
| JVCL | `Components\jvcl` | Nothing for the exe. Full JVCL source is needed only for its design packages. |
| Mustangpeak | `Components\mustangpeak`; patched units in `Source\Components\Mustangpeak` | Nothing for the exe. The designer needs the upstream design packages. |
| PngComponents | `Components\pngcomponents`; package projects in `Components\pngcomponents\package` | Build and install its design package from the repo (see below). |
| Toolbar2000 (TB2K) and SpTBXLib | `Components\tb2k` (fetched, not bundled) and `Components\sptbxlib` | Run `Components\tb2k\fetch.sh` once. The designer needs the design packages (see below). |

All bundled libraries are under `Components`, each in its own `Components\<name>` folder
(SynEdit, Graphics32, Virtual Treeview, JCL, JVCL, Mustangpeak, PngComponents, Toolbar2000,
SpTBXLib). Do not add them to the IDE Library path: the project's search path supplies them,
and an extra copy can shadow the bundled version.

fcl-xml, the DirectX headers, CubicCore and the patched Mustangpeak copies under
`Source\Components` are also in the repository and need no installation.

Everything is built for the **Win32** platform only.

### The Community Edition caveat (JCL and JVCL)

The Community Edition cannot run Delphi's command-line compiler. GetIt's JCL and JVCL installers
therefore only download the source and still report success. This matters only for the
design-time packages; the exe uses the bundled JCL/JVCL sources. Build the packages in the IDE
from the group projects - only relevant for the optional upstream path below.

### JVCL components (design-time) - bundle shim

The forms place only two JVCL components: `TJvTrayIcon` (Main.dfm) and `TJvInspector` (the
advanced options page). The full upstream JVCL/JCL design packages are therefore **not used**.
Instead, the small in-repo package `Source\CE_JvDesign.dproj` registers just those two,
compiled from the vendored runtime subset (`Components\jvcl`, `Components\jcl`). Build and
install it with the other packages (see "Design-time packages").

Consequences, stated plainly:

- Nothing is downloaded from GetIt for JCL or JVCL, and no IDE Library paths have to be added
  for them. The build is fully self-contained.
- You lose JVCL's specialised IDE property/component editors for those two components. They
  still load, place and edit normally through the Object Inspector.

If you later use another JVCL component, add its unit to `Source\CE_JvDesignReg.pas`. If you
want the full upstream JVCL editor experience, install the upstream JVCL design packages from
GetIt as an optional, out-of-tree step (GetIt source only, under `CatalogRepository`; build
`packages\D37 Packages.groupproj`; install `JvCoreDesign` and `JvCustomDesign`; add
`lib\d37\win32`, `common`, `run`, `resources` to the Library path), then disable
`CE_JvDesign` so the two components are not registered twice.

### Toolbar2000 and SpTBXLib (SpTBXLib bundled; Toolbar2000 fetched)

`Components\sptbxlib` is the bundled SpTBXLib source (MPL 1.1). Toolbar2000 is **not**
bundled: it is GPL-or-commercial, so the repository carries only the recipe. Run once, after
cloning:

```
bash Components/tb2k/fetch.sh
```

It downloads the pinned official archive, verifies its SHA-256, and applies the SpTBXLib TB2K
patch (the MPL delta SpTBXLib requires) into `Components\tb2k\source`
(git-ignored). See `Components\tb2k\README.md`. The build will not find `tb2k`
until this has run.

Then build and install the design packages in this order (each `requires` the previous):

1. `Components\tb2k\packages\tb2k_d12.dproj` (runtime).
2. `Components\tb2k\packages\tb2kdsgn_d12.dproj` (design) - Install.
3. `Components\sptbxlib\packages\SpTBXLib.dproj` (runtime).
4. `Components\sptbxlib\packages\SpTBXLibDsgn.dproj` (design) - Install.

The exe compiles all of this from source via the project search path, so nothing needs to go
on the IDE Library path.

### PngComponents (bundled)

The runtime units, design units and package projects are in the repository.

1. Open `Components\pngcomponents\package\PNGComponentsDelphi.groupproj`.
2. Build All: `PngComponentsD` (runtime) then `PngComponentsDDesign` (design). BPL/DCP go to
   `$(BDSCOMMONDIR)\Bpl` and `\Dcp`; DCUs go to `package\runtime\Win32\Release` (git-ignored).
3. Install `PngComponentsDDesign` (right-click > Install, or Component > Install Packages).
4. Restart the IDE.

The exe uses `Components\pngcomponents\source` automatically. `pngimage` resolves to
Delphi's own `Vcl.Imaging.PngImage`, not the legacy `PngObject`.

### Graphics32, SynEdit and Virtual Treeview (design-time only)

Their runtime sources are in the repository; the exe needs nothing extra. For the form
designer, build and install the design package from the same upstream version:

- Graphics32: `Source\Packages\D11 and later\GR32_R.dpk` then `GR32_D.dpk`.
- SynEdit: `Packages\11AndAbove\Delphi\SynEditDR.dpk` then `SynEditDD.dpk`.
- Virtual Treeview: `Packages\RAD Studio 10.4+\VirtualTreesR.dpk` then `VirtualTreesD.dpk`.

Each runtime (R) package must be built before its design (D) package. Add the upstream
`Source` folder to the Library path only while building these packages.

### Mustangpeak (design-time only)

The runtime sources are in the repository. For the form designer, use the upstream
Mustangpeak design packages (Common, EasyListView and VirtualShellTools), built from their
full sources, if you need those components. The exe needs nothing extra.

## Design-time packages

The exe does not need any of these; they are for opening forms in the IDE. Install them in this
order, then the project's own package last.

- Toolbar2000 and SpTBXLib: build `tb2k_d12`, `tb2kdsgn_d12`, `SpTBXLib` and `SpTBXLibDsgn`
  from the bundled source (see the Toolbar2000 steps above).
- JVCL components: `CE_JvDesign` (registers `TJvTrayIcon` and `TJvInspector`; see the JVCL
  note above).
- PngComponents: *Png Components Designtime*, built from the repository.
- Graphics32, SynEdit, Virtual Treeview, Mustangpeak: their upstream design packages, only if
  you need those components in the designer. The exe compiles their runtime units from the repo.
- **This project's own package:** *CubicAdventurer design-time components (TCEToolbar,
  TCEToolbarAction, ...)*. Open `Source\CE_Design.dproj`, build it and install it **last**,
  after the libraries above. It requires `tb2k_d12`, `tb2kdsgn_d12` and `SpTBXLib`;
  `TPngImageList` comes from the installed PngComponents design package. The package is
  design-time only: `CubicAdventurer.dproj` does not refer to it, and the exe compiles the
  toolbar units (`CE_Toolbar`, `CE_SpTBXItems`, `CE_TBActions`) from source.

If a form reports a component class as missing, the corresponding design package is not
installed. Do not save the form; install the package and reopen the project.

## The Library path

The Win32 Library path (Tools > Options > Language > Delphi > Library > Win32) lists only the
libraries that are **not** in the repository. The bundled libraries are supplied by the project's
own search path (`DCC_UnitSearchPath` in `Source\CubicAdventurer.dproj`), so they must not be on
the Library path.

Do not add the bundled libraries (SynEdit, Graphics32, Virtual Treeview, JCL, JVCL, Mustangpeak,
PngComponents, Toolbar2000, SpTBXLib) to the Library path. The project's search path supplies
them all; a second copy shadows the bundled one and produces either "unit not found" or a
version mismatch.

The JCL and JVCL source folders are also on the Library path only while you build their design
packages (see JCL and JVCL above). They are not needed to build the exe. The relevant folders are:

- JCL: `lib\d37\win32`, `source\include`, `source\common`, `source\windows`, `source\vcl`.
- JVCL: `lib\d37\win32`, `common`, `run`, `resources`.

`$(BDSCatalogRepository)` is the GetIt download folder
(`Documents\Embarcadero\Studio\37.0\CatalogRepository`); GetIt paths under it carry version
numbers, so adjust them if you installed different versions. Greyed entries in the IDE's list are
paths that do not exist.

## Build the program

All builds target **Win32**. Choose the **Debug** or **Release** configuration: Debug defines
`DEBUG` and turns range checking on; Release defines `RELEASE` and leaves it off.

### Community Edition: build in the IDE

The Community Edition licence does **not** include command-line compilation, so the exe must be
built in the IDE. (The same restriction is why the JCL/JVCL GetIt installers do nothing.)

1. Open `Source\CubicAdventurer.dproj`.
2. Close every form (File > Close All). Building does not load forms, and the "TCEToolbar /
   TPngImageList not found" warnings appear only when a form is opened in the designer. With
   all forms closed, the build needs no design-time packages.
3. Set the target to **Win32**, choose Debug or Release, and Build (Shift+F9). If errors look
   stale after pulling changes, use Project > Build, not Compile.

The exe lands in the **repository root** (`CubicAdventurer.exe`) and the compiled units in
`dcu\` next to it. `7z.dll` must sit beside the exe; it is in the repo root already.

### Professional and above (optional): build from the command line

A licensed edition can build the same project with MSBuild, without opening the IDE or any
forms:

```
call "C:\Program Files (x86)\Embarcadero\Studio\37.0\bin\rsvars.bat"
msbuild Source\CubicAdventurer.dproj /t:Build /p:Config=Release /p:Platform=Win32
```

`rsvars.bat` sets the environment for the current shell; run it once, then `msbuild`. Package
groups build the same way (for example `msbuild <group>.groupproj`). The exe lands in the same
place as an IDE build.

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

- **A library unit is "not found" (F1026 or F2613):** a bundled library's `Components` folder was
  probably moved, or the project's search path was altered; restore the path rather than adding the
  library to the Library path.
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
