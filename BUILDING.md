# Building CubicAdventurer

This guide takes you from a fresh clone to a running program, then covers the designer and the release workflow. It was verified end-to-end on a clean Windows 10 VM with Delphi 13 Florence (version 37.0 Community Edition).

## What you need

- **Windows 10 or 11.**
- **Delphi 13 Florence** (IDE 37.0). The Community Edition is enough; a trial or paid edition also works and can additionally build from the command line.
- **Git for Windows**, which provides the Bash shell and `git apply` used by the
  TB2K fetch scripts (Windows PowerShell is built in if you prefer that route).
- Nothing else for a normal build. Python 3 is needed only for packaging and a few maintenance scripts.

Both **Win32** and **Win64** build from the same project; releases and the installer currently package the Win32 build.
Win64 is experimental: it uses the classic Windows 64-bit (Win64) target, not Windows 64-bit Modern (Win64x), and needs a 64-bit `7z.dll` in `64\`.

## Step 1 - Get the source

```bash
git clone https://github.com/DerellLicht/CubicAdventurer.git
cd CubicAdventurer
```

## Step 2 - Fetch Toolbar2000

Most libraries are bundled in the repository, so the executable gets them through the project's own search path. The one exception is **Toolbar2000**: its licence is GPL-or-commercial, so this repository carries the recipe rather than the code. Fetch it once, after cloning.

Git Bash:

```bash
bash Components/tb2k/fetch.sh
```

Windows PowerShell (or `Components\tb2k\fetch.cmd`):

```powershell
powershell -ExecutionPolicy Bypass -File Components\tb2k\fetch.ps1
```

Either script downloads the pinned official zip archive, verifies its SHA-256, applies the SpTBXLib patch, lays out `Components\tb2k\source` and `packages`, and deletes the archive on success. They are idempotent: running again does nothing. The Bash version uses Windows' built-in `tar.exe` (no Python or `unzip` needed); the PowerShell version uses built-in PowerShell 5.1 cmdlets and `git apply`. See `Components\tb2k\README.md` for the details.

## Step 3 - Build the components

Open `build\CubicAdventurerBuild.groupproj` and select **Project > Build All Projects**. This is an umbrella group with every library in dependency order and consolidates all building operations in one group project. If an Error Reading Form error with "Class TTBToolbar not found" appears, choose `Ignore All`. This happens because a necessary package has not been compiled and installed yet.

The group builds, in order:

1. `PngComponentsD`, `PngComponentsDDesign`
2. `tb2k_d12`, `tb2kdsgn_d12`
3. `SpTBXLib`, `SpTBXLibDsgn`
4. `CE_JvDesign`
5. `CE_Design`
6. `CubicAdventurer`

The Win32 executable is created in `32\` (`32\CubicAdventurer.exe`), with compiled units in `dcu\32\`. Win64 builds go to `64\` (`64\CubicAdventurer.exe`) with compiled units in `dcu\64\`. `7z.dll` must sit beside the executable: copy the 32-bit `7z.dll` from the repo root into `32\` (a Win64 build needs a 64-bit `7z.dll` in `64\`).

To build Win64, select the Win64 target in the Project Manager before **Build All Projects**; do not select Windows 64-bit Modern (Win64x).

The Embarcadero Community Edition cannot compile from the command line, so build in the IDE as above. Professional and Architect editions can additionally compile from the command line with MSBuild.

## Step 4 - Install the design packages

This step is optional: the executable is fully static and does not import any **`.bpl`** files. The design packages below are only for opening and editing forms in the Delphi designer; they are not needed to build or run the program.

Keep `build\CubicAdventurerBuild.groupproj` open. After **Build All Projects** find the **Projects Panel**, right click on the below files and choose **Install**:

1. **PngComponentsDDesign370.bpl** (the `370` is the Delphi version suffix)
2. **tb2kdsgn_d12.bpl**
3. **SpTBXLibDsgn.bpl**
4. **CE_JvDesign.bpl**
5. **CE_Design.bpl**

You can now open the main project file `Source\CubicAdventurer.dproj` with no error messages. If a form still reports a missing class, restart the IDE and reopen the project.

## Run it

Run `32\CubicAdventurer.exe` (or `64\CubicAdventurer.exe`), with `7z.dll` beside it. When run from the IDE or the repo, the program keeps `settings.xml`, `layout.xml` and `sessions.xml` next to the executable; these are git-ignored. An installed copy instead reads its settings from `%APPDATA%\CubicAdventurer\`.

A new user starts with the layout that is built into the executable: Folders on the left, the file list on the right, and the other panels closed.

## Designer rules of thumb

- **Do not add any bundled library to the IDE Library path.** The project's `DCC_UnitSearchPath` already points at the `Components\` folders, and a second copy shadows the bundled one, possibly producing "unit not found" or a version mismatch.
- **Never save forms in the IDE while a class is missing.** The files on disk are the truth; an IDE save rewrites them in its own formatting.
- **Use Build, not Compile, after pulling changes.** The `dcu\32\` and `dcu\64\` outputs are shared per platform, and a plain Compile can leave stale units behind.

## Third-party libraries

| Library            | Where it is                                            | What it does                                                                                            |
| ------------------ | ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------- |
| DirectX headers    | `Components\directx`                                   | Direct3D, DirectDraw, DirectShow and DirectSound headers; the media-player preview uses `DirectShow9`.  |
| fcl-xml            | `Components\fcl-xml`                                   | Free Pascal's XML units (`DOM`, `XMLRead`, `XMLWrite`); settings and session files.                     |
| FindFile           | `Components\findfile`                                  | `FindFileW`, the threaded file search behind the Search page.                                           |
| Graphics32         | `Components\graphics32`                                | 2D graphics for the image viewer and thumbnail resampling.                                              |
| JCL                | `Components\jcl`                                       | JEDI Code Library runtime subset: utility units and compression.                                        |
| JVCL               | `Components\jvcl`                                      | JEDI Visual Component Library runtime subset; `CE_JvDesign` registers `TJvTrayIcon` and `TJvInspector`. |
| Mustangpeak        | `Components\mustangpeak`                               | Common, EasyListView and VirtualShellTools; the folder tree and file list.                              |
| PngComponents      | `Components\pngcomponents`                             | PNG image support (`TPngImageList` and friends); its design package is needed to edit forms.            |
| SpTBXLib           | `Components\sptbxlib`                                  | Skins, Unicode and VCL-style support on top of Toolbar2000; bundled under the MPL.                      |
| SynEdit            | `Components\synedit`                                   | Syntax-highlighting editor for the text editor and viewer.                                              |
| Toolbar2000 (TB2K) | `Components\tb2k` — fetched by `fetch.sh`, not bundled | Toolbars and menus; GPL-or-commercial, so the repository carries only the fetch recipe.                 |
| Virtual Treeview   | `Components\virtualtreeview`                           | Tree view for the bookmark tree and as the base of the Mustangpeak shell trees.                         |

Apart from Toolbar2000, every library here is bundled in the repository. The executable reaches all of them through the project's search path, so none needs a Library-path entry.

## Troubleshooting

- **A library unit is "not found" (F1026 or F2613).** A bundled `Components` folder was moved, or the project search path was altered. Restore the path; do not add the library to the Library path.
- **Opening a form reports a missing class.** The matching design package is not installed - install it, restart the IDE, reopen the form, and do not save it.
- **Unexpected errors right after `git pull`.** **File > Close All** (answer No to any save prompts), then Build.
- **A package installs twice, or an old one lingers.** In *Component > Install Packages*, remove it, then install again from the new `.dproj`.

## Optional: changing the built-in defaults

The default layout and settings are embedded in the executable from `Source\Defaults\layout.xml` and `Source\Defaults\settings.xml`, compiled through `Source\CE_Resources.rc`. To change them, replace those two files, run `python tools\make_default_res.py`, and rebuild. `python tools\make_default_res.py --check` reports whether the resource is current.

## Releasing

Packaging and publishing are documented in `release_procedure.md`. In short:

- Put the new version at the top of `CHANGELOG.md`, then `make sync-version`.
- Rebuild, and optionally `make check`.
- `make dist` builds the Inno Setup installer; `make portable` builds the portable zip and checks that the `portable\` skeleton still matches the repository.
- `make release` tags and publishes; `make update` refreshes an existing release.

Run `make help` for the full list. These targets need GNU make (Cygwin), Inno Setup 7, Python 3 and the `gh` command-line tool.

## Can I build this with Lazarus?

Not today. CubicAdventurer builds with Delphi only. Three of its core libraries have no Lazarus equivalent: SpTBXLib with Toolbar2000 (toolbars and menus), the Mustangpeak shell tools (the file list and folder tree), and the JVCL docking components. Replacing all three would make a different program, not a different way to build this one. Forks are welcome under the project's licence.

## Licence and third-party code

CubicAdventurer is released under the **Mozilla Public License 1.1**. The bundled `7z.dll` is LGPL. Toolbar2000 is fetched from its official source because it is GPL-or-commercial and therefore cannot be bundled; SpTBXLib is bundled under the MPL. See `Documents\License.txt` and `THIRD-PARTY-NOTICES.txt` for the full texts and attributions.
