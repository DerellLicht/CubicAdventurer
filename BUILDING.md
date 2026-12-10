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
- **Toolbar2000 and SpTBXLib**, installed as described below. They are the only third-party
  libraries the exe needs from outside the repository.
- For opening forms in the IDE: the full JCL/JVCL sources and the design-time packages listed
  under "Design-time packages". The exe does not need them.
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
| Toolbar2000 (TB2K) and SpTBXLib | outside the repository | Install manually (see below). This is the only external pair the exe needs. |

The six MPL libraries (SynEdit, Graphics32, Virtual Treeview, JCL, JVCL, Mustangpeak) are
bundled under `Components`: PngComponents, Virtual Treeview, SynEdit, Graphics32, JVCL, JCL and Mustangpeak are all in their own `Components\<name>` folders. Do not add them
to the IDE Library path: the project's search path supplies them, and an extra copy can shadow
the bundled version.

fcl-xml, the DirectX headers, CubicCore and the patched Mustangpeak copies under
`Source\Components` are also in the repository and need no installation.

Everything is built for the **Win32** platform only.

### The Community Edition caveat (JCL and JVCL)

The Community Edition cannot run Delphi's command-line compiler. GetIt's JCL and JVCL installers
therefore only download the source and still report success. This matters only for the
design-time packages; the exe uses the bundled JCL/JVCL sources. Build the packages in the IDE
from the group projects as described below.

### JCL (design-time only)

The exe does not use these packages; they are needed only to build JVCL's design packages.

1. Get the full JCL source: install JCL from GetIt. It downloads only the source. Note where it
   installs: GetIt uses a versioned folder under
   `Documents\Embarcadero\Studio\37.0\CatalogRepository` (for example
   `JEDICodeLibraryJCL-13\2026.08`). The paths in the next steps are relative to that folder.
2. Copy the ready-made compiler includes from this repo into the GetIt JCL's `source\include`
   folder: `Components\jcl\source\include\jcld37win32.inc` and `jcld37win64.inc`.
   They are upstream's `jcl.template.inc` with `ZLIB_RTL` enabled (Delphi 13 uses the RTL
   zlib), so nothing has to be created by hand. Upstream does not track these; `jcl.inc`
   selects one by compiler. (If the GetIt JCL version's own template differs, regenerate from
   that template instead.)
3. Open `packages\JclPackagesD370.groupproj`. In the Project Manager, right-click
   `JclPackagesD370` and choose Build All. If `JclVcl.dcp` is not produced, build
   `JclVcl.dproj` explicitly: JVCL's packages require it.
4. Add these to the Win32 Library path (Tools > Options > Language > Delphi > Library >
   Win32): `lib\d37\win32`, `source\include`, `source\common`, `source\windows`,
   `source\vcl`.

### JVCL (design-time only)

The exe does not use these packages.

1. Get the full JVCL source: install JVCL from GetIt. It downloads only the source. Note where it
   installs (a versioned folder under `CatalogRepository`, for example
   `JEDIVisualComponentLibraryJVCL-13\2026.08`); the next step is relative to it.
2. Open `packages\D37 Packages.groupproj`. In the Project Manager, right-click `D37 Packages`
   and choose Build All (large; it takes a while).
3. Install the design packages: `JvCoreDesign` (*JVCL Core Components*), `JvCustomDesign`
   (*JVCL Custom Controls*) and `JvRuntimeDesignDesign` (*JVCL Runtime Design Components*).
   Install further `*Design.dpk` packages only if a form needs their components. Building is
   not installing.
4. Add these to the Win32 Library path: `lib\d37\win32`, `common`, `run`, `resources`.
   `resources` is needed for `JvConsts.res`. `lib\d37\win32` holds the compiled packages, so
   the design packages can resolve their runtime packages.

### Toolbar2000 and SpTBXLib

This is the only external pair the exe needs.

1. Get Toolbar2000 and apply its "TB2K Patch" step (SpTBXLib requires it).
2. Build and install the packages `tb2k_d12` and `tb2kdsgn_d12`.
3. Get SpTBXLib (it needs Delphi XE2 or newer) and build and install `SpTBXLib` and
   `SpTBXLibDsgn`.
4. Add the `Source` folder of each to the Win32 Library path.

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
full sources, as with JVCL. The exe needs nothing extra.

## Design-time packages

The exe does not need any of these; they are for opening forms in the IDE. Install them in this
order, then the project's own package last.

- Toolbar2000: *Toolbar2000 Design Package (Jordan Russell)* and *Toolbar2000 -- SpTBXLib
  Design Package* — required by the project's package.
- JVCL: *JVCL Core Components*, *JVCL Custom Controls* and *JVCL Runtime Design Components*
  (see the JVCL steps above).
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

For the exe, add the `Source` folder of each of the two external libraries, after the Delphi
defaults:

```
<Toolbar2000>\Source
<SpTBXLib>\Source
```

Do not add the bundled libraries (SynEdit, Graphics32, Virtual Treeview, JCL, JVCL, Mustangpeak,
PngComponents) to the Library path. A second copy shadows the bundled one and produces either
"unit not found" or a version mismatch.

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

- **A library unit is "not found" (F1026 or F2613):** for Toolbar2000 or SpTBXLib, its `Source`
  folder is missing from the Library path. For a bundled library, the `Components` folders were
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
