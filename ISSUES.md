# CubicAdventurer: known issues, bugs and feature requests

This is the maintainer's working list. Reports from users arrive on the GitHub
[Issues](https://github.com/DerellLicht/CubicAdventurer/issues) page and are copied here
once confirmed. When an item is fixed, dropped or closed, move it to `HISTORY.md` (newest
first, with how it ended) and describe the fix in `CHANGELOG.md`.

Entry format: `CA-nnn  [bug|feature|task]  short title`, then a few lines of detail.
Numbers are never reused (highest used so far: CA-121). The exception is CA-051 to CA-059,
which were reused before 2026-10-30; `HISTORY.md` labels those.

Last updated: 2026-12-01 (version 1.09 in progress).

## Open bugs and gaps

- **CA-120 [feature] Reorganize how tabs and sessions are managed** (Derell, 2026-12-01).
  Start after CA-114. Tabs are the center of the program and sessions are a core tool for
  managing them, so an ordinary user (including an elderly one) must be able to understand the
  whole group of functions. Now the controls are spread over Options > General (On Startup),
  Options > Tabs and the Sessions menu, which is utterly confusing. Derell's first ideas:
  1. A separate "Tabs / Sessions Options" dialog (TSO), opened from the Sessions menu.
  2. No tab or session settings left in Tools > Options.
  3. All session options move from the Sessions menu into TSO.
  4. Add "Session" to the "Save..." and "Open in New Window" menu items. It sounds redundant,
     but the menu is long and confusing.
  5. Tooltips on every Sessions menu entry.
  6. Give some thought to what else would make this area more natural.
  When the design is agreed to be right, update the Sessions part of `Documents/Tips_and_Tricks.md`
  to say, concisely, what the user needs to keep in mind to avoid confusion.

- **CA-113 [feature] Tabs on more than one row.** Asked for by user Aenon1, who keeps 12 tabs open
  (Tablacus Explorer has this), and wanted by Derell. Look at this one before CA-114.
  Research of 2026-11-30, from reading source only (nothing was run):
  - CA's tab bar is not the Windows (Common Controls) tab control, so its multi-line style is not
    available without replacing the whole tab bar. SpTBXLib's tab unit has no multi-row option.
  - SpTBXLib tabs are Toolbar2000 toolbar items, and Toolbar2000 has a wrap mode
    (`ShrinkMode = tbsmWrap`). CA sets `tbsmNone`. Read in a public copy of Toolbar2000 2.1.6,
    not the installed one.
  - In wrap mode tabs keep their order and rows do not move when a tab is clicked.
  - Wrap mode turns off the code that hides tabs and works the scroll arrows, so the arrows must
    be hidden. It also turns off tab stretching ("Fit tabs to labels" unticked) and the sizing of
    stretch spacers on the tab bar.
  - Likely drawing fault: the line under the tabs would get a gap below an active tab that is not
    in the bottom row. `InternalDrawBackground` can be overridden to fix it.
  - To check on screen: the tab bar growing and shrinking with the window, how upper rows look in
    the themes, dragging tabs between rows, dropping files on tabs.
  - If separators have been added to the tab bar, Toolbar2000 prefers to start new rows at them.
  - Trial built (2026-11-30): Options > Tabs > "Show tabs on multiple rows", off by default.
    The scroll arrows are hidden, the gap in the line under the tabs is handled, and "Fit tabs
    to labels" is greyed out while it is ticked. Waiting for Derell's test.

- **CA-114 [feature] Open and close a set of sessions in one operation.** Derell now uses three
  sessions, each in its own window. Wanted: an option to open, at startup, all the sessions that
  were open before. That also needs one operation that closes all the windows and saves the list
  of their sessions (File > Exit All already closes all windows, but saves no list).
  Wait for CA-113, which may change the approach. To be decided: what happens to a window with no
  saved session, whether each window's position and size must be restored (only one is saved
  now), and what closing a single window does to the list.

## Checks still owed

- **CA-119 [task] Test: drag a tab into the empty space at the end of a row** (Derell,
  2026-12-01). With multiple rows on, the dragged tab should move to the end of that row as soon
  as the pointer is in the empty space, without flickering between rows.
- **CA-118 [bug] Test: a tab's close button also clicked what slid under the pointer** (Derell,
  2026-12-01). Closing Desktop seemed to move it to the end: it closed, Add Tab moved under the
  pointer and the same press clicked it, opening a new Desktop tab. The press now ends at the
  close button.
- **CA-116 [task] Test: one automatic-save setting for all sessions** (Derell, 2026-11-30).
  Sessions > Save Session Changes Automatically replaces the per-session check box in the Save
  dialog and Session Manager. It is kept in `sessions.xml`; on first run it is on only if every
  saved session had it on. Check that it stays set after a restart, and that with it off, tab
  changes are not saved into the active session.
- **CA-115 [task] Test: Sessions > Append to Current Session** (asked for by Derell, 2026-11-30,
  as a quick way to fill multiple tab rows). Check that the tabs of the chosen session are added
  after the open ones, and that the active tab and active session do not change. If the active
  session saves changes automatically, the added tabs are saved into it.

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
