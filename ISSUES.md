# CubicAdventurer: known issues, bugs and feature requests

This is the maintainer's working list. Reports from users arrive on the GitHub
[Issues](https://github.com/DerellLicht/CubicAdventurer/issues) page and are copied here
once confirmed. When an item is fixed, dropped or closed, move it to `HISTORY.md` (newest
first, with how it ended) and describe the fix in `CHANGELOG.md`.

Entry format: `CA-nnn  [bug|feature|task]  short title`, then a few lines of detail.
Numbers are never reused (highest used so far: CA-127). The exception is CA-051 to CA-059,
which were reused before 2026-10-30; `HISTORY.md` labels those.

Last updated: 2026-12-03 (version 1.10 in progress).

## Open bugs and gaps

- **CA-120 [feature] Reorganize how tabs and sessions are managed** (Derell, 2026-12-01).
  To be released together with CA-114 (Derell, 2026-12-01: no release before then).
  Tabs are the center of the program and sessions are a core tool for managing them, so an ordinary user (including an elderly one) must be able to understand the
  whole group of functions. Now the controls are spread over Options > General (On Startup),
  Options > Tabs and the Sessions menu, which is utterly confusing.
  - Changed plan (Derell, 2026-12-03): no separate "Tabs / Sessions Options" dialog; Options stays
    in one place, with the tab settings organized more coherently.
  - Step 1, done 2026-12-03, to be tried in daily use: On Startup and Single Instance Only moved
    from Options > General to Options > Tabs; Single Instance Only became Allow Multiple Windows
    (setting `AllowMultipleWindows`; an old `SingleInstance` value is converted once at startup);
    clearer captions for Reuse tabs and the two "switch to" boxes. Options > General keeps Tray Icon
    and Default File Manager.
  - Next, once step 1 has been used for a while: review the Sessions settings. Ideas still open
    from the first plan: add "Session" to the "Save..." and "Open in New Window" menu items (it
    sounds redundant, but the menu is long and confusing); tooltips on every Sessions menu entry;
    anything else that would make this area more natural.
  - Also to clarify (Derell, 2026-12-01): "Continue from last time" only chooses which session
    opens. With Save Session Changes Automatically off, tab changes made since the last save do
    not come back, which looks like a fault.
  When the design is agreed to be right, update the Sessions part of `Documents/Tips_and_Tricks.md`
  to say, concisely, what the user needs to keep in mind to avoid confusion.

## Checks still owed

(none at the moment)

## Wishlist

Nice-to-have ideas, taken up when there is no bug list to work on.

- **CA-121 [feature] Give stretched tabs a readable minimum width** (Derell, 2026-12-01). With
  one row and "Fit tabs to labels" unticked, the bar's width is divided among all the tabs (there
  is a maximum width but in practice no minimum), so with many tabs the names are cut to
  uselessness. Idea: a reasonable minimum width, with the scroll arrows once the tabs no longer
  fit. This means changing the scroll-arrow code in `CE_SpTabBar.pas`. Low priority: ticking "Fit
  tabs to labels" or using multiple rows avoids it.
- **CA-117 [task] Remove unused source files** (Derell, 2026-11-30: for later, when no live code
  changes are in progress). Found by following `uses` clauses from `CubicAdventurer.dpr`; not yet
  checked by building without them. Do the removal on a separate branch, then rebuild both CA and
  `CE_Design.dpk`.
  - In `Source`: `CE_AppStorage`, `CE_PaneHost`, `CE_SettingsIntf`, `CE_SettingsStorage`,
    `ControlResizeBugFix`, `dCE_Settings` (`.pas`, plus any `.dfm`).
  - Under `Source/Components`: `CubicCore/ccConsts`, `ccLog`, `ccPlugins`, `ccTimers`, and
    `fcl-xml/XMLConf`.
  - Keep `CE_ActionsReg` and `CE_ToolbarReg`: CA does not use them, but `CE_Design.dpk` does.
- **CA-106 [feature] Language files changed by the user miss our later fixes.** To be considered
  later (Derell, 2026-11-28). For now the installer keeps a changed file as it is, so it gets none
  of our later corrections to that language, and new program text appears in English.
  Why it is tricky (Derell, 2026-11-28):
  - A user's own update may be sent to us and become the official file. Replacing their copy would
    then be fine, but the installer cannot tell that this is the case.
  - Our updated file may have only some strings translated, while the user has edited the same file.
    That needs a merge, including strings that both sides translated differently.
  **On hold until someone actually produces a translation file** (in his experience many ask for
  them, but few type in all the strings).

## Deferred (not started)

- **CA-127 [feature] 64-bit (Win64) build** (user request, 2026-12-03; reopens CA-021, dropped
  2026-11-11). CA is a 32-bit program; it runs on 64-bit Windows, and Derell considers 32-bit enough
  for his own use. Not scheduled. Notes for anyone who wants to take it on:
  - **What a user would gain.** A 32-bit program can only load 32-bit shell extensions, so right-click
    menu entries and icon overlays installed only in 64-bit form (common today) are missing from CA's
    file lists. A 32-bit program also gets Windows' redirected view of `C:\Windows\System32` (it shows
    `SysWOW64`); CA has a setting for this, but it is switched off in code (`Main.pas`, Wow64Enabled).
    Memory use is not a reason: CA is far below the 32-bit limit. A 64-bit build would not fix the
    display scaling problems; that is CA-022.
  - **Toolchain.** The project has a Win64 platform entry, disabled (`CubicAdventurer.dproj`). Delphi 13
    Community Edition is expected to include the Win64 compiler; confirm with Project > Target
    Platforms > Add.
  - **Libraries (the main work).** Every library in `Build_instructions.md` has to be built and installed
    a second time for Win64, with its own Win64 library paths. JCL and JVCL are the big job: in the
    Community Edition they are built by hand in the IDE (JVCL is about 3 million lines). Toolbar2000
    needs its patch step again. All of these libraries are believed to support Win64 in their current
    versions, but none has been tried here. The patched copies in `Source/Components` (Mustangpeak,
    fcl-xml, DirectX headers, CubicCore, SpSkins, FindFile) must compile too; a quick search found no
    pointer-to-integer casts in them.
  - **Code that breaks in 64-bit** (pointers are 8 bytes, Integer/Longint/Cardinal stay 4). Found by
    search on 2026-12-03, not a complete list; the compiler's truncation warnings will show the rest:
    - `CE_Classes.pas` and `dCE_Input.pas` replace a window procedure with `SetWindowLong`/`GetWindowLong`
      and `Longint(...)`; must become `SetWindowLongPtr`/`GetWindowLongPtr` with `LONG_PTR`, or the
      program crashes.
    - `fCV_SumatraPDF.pas` passes `Longint(Self)` and `Longint(@fBookmarksWindow)` as the `LPARAM` of
      `EnumWindows`/`EnumChildWindows`; use `LPARAM(...)`.
    - `WMPLib_TLB.pas` (generated Windows Media Player type library) computes an offset with
      `Cardinal(@...) - Cardinal(Self)`; regenerate the unit or use `NativeUInt`.
    - About 14 places store something in a control's `Tag` through an `Integer(...)` cast; check
      each one that holds a pointer or object (`Tag` itself is already pointer-sized).
    - No inline assembler is used in live code (`ControlResizeBugFix.pas` has some, but it is
      commented out of the project).
  - **7-Zip.** The shipped `7z.dll` is 32-bit; a 64-bit build needs the 64-bit `7z.dll` from the same
    7-Zip version (the archive view loads it from the program folder).
  - **Media preview.** The Quick View player uses Windows Media Player and DirectShow. Both exist in
    64-bit Windows, but a user's extra codecs must also be installed in 64-bit form or some files will
    not play in the 64-bit build.
  - **Packaging.** A second installer (Inno Setup 64-bit mode, installs to `Program Files`, not
    `Program Files (x86)`) and a second zip; `make dist`/`make release`, the Scoop manifest and
    distribution site listings each need a 64-bit entry. Both builds would share the settings in
    `%APPDATA%\CubicAdventurer`, which should be fine but must be tested.
  - **Testing.** Every release would have to be tried in both builds.
  - CA-021 was dropped "due to library conflicts", with no more detail recorded. Since the libraries
    appear to support Win64, the real cost looks like the library rebuild, the packaging and the
    doubled testing above.
- **CA-126 [task] Optional skins folder** (Derell, 2026-12-02). Put the converted 3D Color Changer
  skins (`.skn` + `.png` pairs, made with `tools/SkinPreview`) that are not shipped in `Skins` into a
  separate repo folder (e.g. `Skins-extra`) with a README: a contact sheet of the pictures and how to
  install one (copy both files into CA's Skins folder, pick it in Options > Display). Check first where
  users should copy them (an installed copy's Skins folder under Program Files needs admin rights; can
  CA also load skins from the settings folder?). Maybe later a zip attached to each release by the
  Makefile. Licensing: some schemes are not Derell's (JaSMiN's Jote/Win3000/Tutorial sets, others
  downloaded long ago); note their origin in `THIRD-PARTY-NOTICES.txt` or ship only schemes known to be
  his or free.
- **CA-125 [task] Lazarus version of the 3dc2skn converter** (Derell, 2026-12-02; after CA-124 is
  confirmed working). A small Lazarus program that makes `.skn` files from `.3dc`/`.3dl` schemes using
  `tools/SkinPreview/Skin3dcConvert.pas` unchanged (it already builds with Free Pascal). Console exe, or
  a small GUI that shows a scheme's colors and maybe lets him adjust them before saving. Purpose: Lazarus
  experience for Derell. SkinPreview itself stays in Delphi: its pictures need SpTBXLib/Toolbar2000
  (VCL only).
- **CA-022 [feature] High-DPI support** (users report it is missing; the README says it
  is not supported). Findings of 2026-11-03, from reading the repo only (nothing was run at
  a scaled display). The chat is saved as `Documents/High-DPI support plan.md`; its remark
  that the skins are bitmaps is wrong, see below.
  - The exe is already Per-Monitor (v2) aware (checked in Task Manager), so Windows does
    not stretch it. At 125% or more, any problem is the program's own drawing.
  - Skins (`Skins/*.skn`) are plain text files of colors, drawn live by SpTBXLib, whose
    draw calls in our code already pass `CurrentPPI`. No new art is needed; only the
    1-pixel borders and the fixed `TitleBarBorderSize` might look thin.
  - Main cost is icons: the five `TPngImageList`s in `dCE_Images.dfm` (`SmallIcons`,
    `MediumIcons`, `BookmarkImages`, `MiscImages`, `QuickViewImages`) are fixed at 16 or
    24 px. Options: stretch the existing art (soft, no new art), a vector icon set under a
    suitable license (check each one), or larger icons only at high scaling.
  - Unknown, and decides how far we get: DPI support in the patched Toolbar2000, the
    Mustangpeak list view and tree, and JVCL docking (vendoring is dropped).
  - Also to check: pixel values saved in `layout.xml`, column widths and window position
    when settings are used at a different scale; pixel sizes hard-coded in the code.
  - First step when taken up: screenshots at 150% (main window with a few panels open, and
    the Options dialog) from the Windows 11 laptop or a user; not from the desktop.
  - Derell, 2026-11-28: to be talked about at some point. The first display-scaling report
    (GitHub #4) looks solved by choosing a smaller font. (2026-11-29: CA-108 in 1.08 may be the real fix; the reporter has not confirmed it.) He expects the controls, which use the
    system desktop font, probably to scale like other dialog-based programs (not tested).
    Code check the same day: the main window, file lists, several panels and a few other places
    take the desktop icon font (`SetDesktopIconFonts`). Not all do: for example, the Options dialog
    and the new hotkey chart specify Tahoma in their form files and do not call it.
  - **Additional thoughts** (2026-12-03).
    - Testing so far: at 125% on the laptop (2026-11-28, for GitHub #4) the only finding was a
      slightly large font, solved by choosing a smaller size. At 150% (2026-11-29) CA-108 (file list
      font, List view names cut off) and CA-110 (clipped Bookmarks menu entries) were found and
      fixed in 1.08; the Workspace panel's file list was checked afterwards and looked fine. Nothing
      else was noticed.
    - Likeliest spots for remaining trouble: the 16/24 pixel icons, which do not grow and may look
      small next to the text; the Options dialog and hotkey chart (Tahoma set in their layouts, so
      check that text and controls fit); and changing the scale while CA is running, rather than
      starting it at 150%.
    - What "DPI scaling" means: almost always the Windows Scale setting (125%, 150%, ...). DPI is
      "dots per inch"; Windows treats 100% as 96 DPI, so 150% is 144 DPI. Related things that get
      lumped in with it:
      - Two monitors at different scales (e.g. a laptop at 150% with an external monitor at 100%).
        A window dragged between them should redraw at the new size; many programs get this wrong.
        Not yet tested with CA.
      - Blurry versus sharp: programs that do not handle scaling are stretched by Windows and look
        fuzzy. CA handles it itself, so its problems show as wrong sizes or cut-off text instead.
      - Settings > Accessibility > Text size: a separate slider that enlarges text only. Less
        common, but can cause the same kind of clipped text.
    - When a user reports a DPI issue, ask for the scale percentage, whether more than one monitor
      is used, and a screenshot.

- **CA-086 [bug] Turning the tray icon on disables the taskbar button's window previews.** Found by
  Derell on 2026-11-12 while testing CA-081. With the tray icon off and several windows open,
  hovering the CubicAdventurer taskbar button shows a preview of every window, and one can be
  clicked to pick it. With the tray icon on, the hover shows nothing at all, and the taskbar button
  is not drawn as active even when its window is. Derell did not click the button to see if anything
  else happens. Cause not investigated (the tray component, `TJvTrayIcon` with Visibility
  `tvVisibleTaskBar, tvVisibleTaskList`, is only a suspect, unverified). Derell decided on
  2026-11-12 to give up on the tray icon, which he finds of little use; if a user who relies on
  the tray reports this or feels strongly about it, take it up then. The tray icon itself still
  works for each window (tip, left click, menu).

## Misc tasks

(none at the moment)

## Maintenance (internal)

(none at the moment)
