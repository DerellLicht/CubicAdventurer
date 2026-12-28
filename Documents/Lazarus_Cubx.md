# CubicAdventurer, Lazarus and Cubx (developer note)

Status date: 2026-12-28. This is a developer-facing update to
[`Lazarus_port_plan.md`](Lazarus_port_plan.md), which remains the detailed
2026-11-04 specification for a possible Lazarus port.

## Current status

- CubicAdventurer is in **maintenance mode** on the Delphi/VCL codebase:
  bug fixes only, no new features.
- The Lazarus port is **not currently being pursued**, and no one is
  committed to carrying one forward. The Lazarus plan is therefore parked,
  not active work.
- Since the original plan was written, an independent Lazarus/FPC component
  library called **Cubx** has been published. It covers the Toolbar2000 /
  SpTBXLib layer that the plan identified as the largest missing piece.
- Cubx does not make a Lazarus port small on its own. The shell-namespace
  layer (Mustangpeak) is still unsolved, and Cubx is a new Win64-only
  library with no real-world application integration yet.

If someone decides to take up a Lazarus port, this note and the Cubx
repository are the starting point. Anything below is information and options,
not a commitment to do the work.

## What Cubx is

- Repository: <https://github.com/bliptron/cubx>
- License: **MIT** (`LICENSE.txt` in the Cubx repository).
- Target: **Lazarus 4.8 / Free Pascal 3.2.2**, Windows
  **`x86_64-win64`**, LCL `win32` widgetset.
- Scope: LCL-only. There is no VCL/Delphi support and no dependency on
  Toolbar2000, SpTBXLib or Delphi-only libraries. It is an independent
  reimplementation of that API surface, with its own documentation,
  demo and tests.
- Cubx declares itself an independent, MIT-licensed implementation; its
  `internal/LEGAL.md` records the provenance of the work. The shipped
  source, packages, demo and tests carry no reference-library identifiers
  (a scrub audit runs as part of the build).

### What Cubx provides

Cubx is a component library (24 units: 23 runtime units plus a design-time
registration unit) built around the same item/toolbar/skin model that
CubicAdventurer uses:

- **Toolbars, menus and items** — `CubxToolbar`, `CubxItem`,
  `CubxSkinItems`, `CubxExtItems`, `CubxMDIMRU`, `CubxFormPopupMenu`.
- **Docking and tool windows** — `CubxDock`, `CubxDockPanels`,
  `CubxToolWindow`.
- **Skins** — `CubxSkins`, `CubxDefaultSkins` (`Default` plus 14 built-in
  skins), and the `CubxCustomizer` / `CubxCustomizerForm` customizer.
- **Tabs** — `CubxTabs` (tab set, tab control, tab sheet, tab item).
- **Controls and editors** — `CubxControls`, `CubxEditors`,
  `CubxExtEditors`, `CubxColorPickerForm`, `CubxPageScroller`.
- **High DPI** — `CubxDpi` (process awareness opt-in, scaling helpers).
- **Image-list helpers** — `CubxImageList` (glyph loading/scanning).
- Design-time package — `cubxdsgn.lpk` / `CubxReg.pas`.

The repository includes:

- `demo/cubxshow/` — a working showcase application using toolbars,
  docking, skins, icon sets, layout locking, the customizer and a widgets
  gallery. It is the best proof that the library runs end to end.
- `tests/` — five test programs (`SmokeTests`, `DpiScalingTests`,
  `DockPersistenceTests`, `DockNCProbe`, `DockPanelsProbe`).
- `docs/` — architecture, getting started, subsystem guides, API
  reference, limitations, roadmap, naming map and migration guide.
- `build/build.sh` — package build, optional test build, and scrub audit.

### Documented gaps

The Cubx docs are explicit about current limits (see its
`docs/limitations.md` and `docs/roadmap.md`):

- LCL-only; VCL/Delphi style backend, glass painting and some legacy
  design-time editors are dropped.
- Accessibility (MSAA), print support, form-popup animation and DWM glass
  are not implemented.
- Save/restore and docking behavior are covered by its own tests and
  demo, but **real application integration** remains the next validation
  step. The demo and test programs build; the library has not yet been
  exercised inside CubicAdventurer or another full application.
- `ImageName`, `Padding`, `AutoDropDownWidth`, `Ctl3D`/`ParentCtl3D`,
  `StyleName` and `OnCanResize` are intentionally not part of the API;
  `docs/naming-map.md` lists the dropped/reshaped members and enums.

## How it would fit into a Lazarus port

The 2026-11-04 plan divided the work into three hard problems. Cubx changes
the second one substantially and offers a docking implementation for the
third, but does not solve the first:

| Area | Original plan (2026-11-04) | With Cubx | Still needed |
|---|---|---|---|
| Toolbars, menus, tabs, skins, customizer | No Lazarus equivalent; rewrite or port SpTBXLib/TB2K | Cubx provides an independent implementation of the API surface, including skins and customizer | Apply the naming map, integrate the units, test and fix behaviour gaps |
| Docking and layout | Replace JvDocking with AnchorDocking or rewrite | Cubx has `CubxDock` / `CubxDockPanels`; it is not a drop-in replacement for JvDocking | Choose between Cubx docking and AnchorDocking; rewrite `layout.xml` handling |
| Shell namespace / file list / folder tree | No Lazarus port of Mustangpeak; hardest problem | **Not covered by Cubx** | Port or replace `VirtualShellTools` / `EasyListview` (PIDL shell items, context menus, thumbnails, notifications, drag/drop) |

Cubx also does not replace the other libraries listed in the plan
(SynEdit, Graphics32, Virtual Treeview fork, `fcl-xml`, PNG handling, JCL,
archive panel, media player). Those remain separate decisions.

Two platform points differ from the original 2026-11-04 assumptions:

- The original plan assumed a **Win32-only** Lazarus target. Cubx currently
  targets **Win64 only** (`x86_64-win64`). A port using Cubx would either
  be Win64-only or require Cubx to gain a Win32 target.
- Cubx is **LCL-only**. It is not usable from the current Delphi/VCL
  CubicAdventurer build; it only becomes useful after a separate Lazarus
  fork/project exists.

## How to obtain and integrate Cubx

### Obtain and build

```text
git clone https://github.com/bliptron/cubx.git
cd cubx
bash build/build.sh          # packages + scrub audit
bash build/build.sh --tests  # also builds the five test programs
```

Requirements are Lazarus 4.8, FPC 3.2.2, Windows 64-bit, and the LCL
`win32` widgetset. `lazbuild` is found on `PATH` or in
`%LOCALAPPDATA%\Lazarus`; set `LAZBUILD` if it lives elsewhere.

Manual package build:

```text
lazbuild --build-mode=Default packages/cubx.lpk
lazbuild --build-mode=Default packages/cubxdsgn.lpk
```

Run `demo/cubxshow/cubxshow.exe` to see the library in action.

### Use in a Lazarus project

1. Add the `cubx` package as a project dependency, or compile/install
   `packages/cubxdsgn.lpk` to put the components on the Lazarus palette.
2. Add the required Cubx units to the `uses` clauses. The usual entry
   points are `CubxDock`, `CubxDockPanels`, `CubxToolbar`,
   `CubxToolWindow`, `CubxItem`, `CubxSkinItems`, `CubxSkins`,
   `CubxDefaultSkins`, `CubxControls`, `CubxEditors`, `CubxTabs` and
   `CubxDpi`.
3. Call `CubxSetProcessDpiAwareness(True)` early, before creating windows.
   Include `CubxDefaultSkins` if you want the built-in skin names, then
   select one if desired:

   ```pascal
   uses
     ..., CubxDpi, CubxDock, CubxDockPanels, CubxToolbar, CubxToolWindow,
     CubxItem, CubxSkinItems, CubxSkins, CubxDefaultSkins;

   begin
     CubxSetProcessDpiAwareness(True);
     Application.Initialize;
     Application.CreateForm(TMainForm, MainForm);
     CubxSkinManager.SetSkin('Office 2007 Blue'); // optional
     Application.Run;
   end.
   ```

4. See `docs/getting-started.md` for a code-built form, and the guides
   under `docs/guides/` for docking/persistence, toolbars/items, skins,
   controls/editors/tabs, form popups/MRU and High-DPI.
5. For a migration from Toolbar2000/SpTBXLib, use
   `docs/naming-map.md` as the rename map for units, types and routines.
   Members, enum values and Win32 API names are mostly preserved; the
   dropped/reshaped identifiers are listed in `docs/limitations.md` and
   `docs/naming-map.md`.

### What integration still needs

- Replace the Mustangpeak shell layer (the plan's section 5.1). Without
  this, a Lazarus program cannot show "This PC", Recycle Bin, virtual
  shell folders, shell context menus or shell thumbnails the way
  CubicAdventurer does.
- Decide how to replace the 9 units using JvDocking and rewrite the
  `layout.xml` code; Cubx's docking API is available but is not a
  source-compatible JvDocking replacement.
- Port the remaining non-visual and supporting units (XML/settings,
  sessions, bookmarks, language, SynEdit, Graphics32, Virtual Treeview
  fork, archive panel, media player) and convert the 50 DFM forms.
- Do the real-world testing that Cubx has not yet received: docking,
  skins, DPI and behaviour differences under a real application.

## Developer experience: headless Lazarus with OpenCode/Zed

The Cubx work also produced a practical observation worth recording for
anyone who considers the Lazarus route later: **Lazarus/FPC is a much
better fit for a command-line, AI-assisted workflow than Embarcadero
Delphi Community Edition is.**

Cubx was developed without needing the Lazarus IDE for the routine
edit/build/test loop. `lazbuild` compiles packages and projects from the
console, the test programs build and run headlessly, and
`build/build.sh` wraps the package build, the scrub audit and the test
builds in one command. Editing in Zed with OpenCode worked well because
the loop was simply edit, run `lazbuild` or `build/build.sh`, inspect the
result, repeat. The same setup can be used by CI.

By comparison, the Delphi Community Edition cannot compile from the
command line and has no scripting access. That forces development and
agent-assisted work back through the IDE and screenshots, which makes the
same loop slower and harder to reproduce.

This is exactly the barrier-lowering benefit the original plan hoped for
and it is stronger than expected: free tools, a real command-line build,
scriptable tests and a workflow that works with modern editors and
coding agents. If that had been clear at the start, starting from a
Lazarus codebase would have looked much more attractive from day one.
It does not shrink the remaining work by itself - the shell layer is
still the hard part - but it makes the day-to-day development experience
on the Lazarus side clearly better.

## Where to obtain it

- Source and releases: <https://github.com/bliptron/cubx>
- License: MIT (`LICENSE.txt` in the repository)
- Documentation: `README.md`, `docs/` and `docs/api/` in that repository
- Issues/feedback: the Cubx repository issue tracker

## Bottom line

Cubx removes the old plan's biggest missing UI library (Toolbar2000 /
SpTBXLib) and gives a would-be Lazarus port a concrete, MIT-licensed
foundation with a naming map for migration. It does not solve the shell
namespace problem, does not make the port a small job, and has not been
validated in a real application yet. The repository remains in
maintenance mode on Delphi; Cubx is published separately for anyone who
wants to pursue an LCL path.
