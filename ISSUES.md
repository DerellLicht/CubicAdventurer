# CubicAdventurer: known issues, bugs and feature requests

This is the maintainer's working list. Reports from users arrive on the GitHub
[Issues](https://github.com/DerellLicht/CubicAdventurer/issues) page and are copied here
once confirmed. When an item is fixed, dropped or closed, move it to `HISTORY.md` (newest
first, with how it ended) and describe the fix in `CHANGELOG.md`.

Entry format: `CA-nnn  [bug|feature|task]  short title`, then a few lines of detail.
Numbers are never reused (highest used so far: CA-121). The exception is CA-051 to CA-059,
which were reused before 2026-10-30; `HISTORY.md` labels those.

Last updated: 2026-12-01 (version 1.10 in progress).

## Open bugs and gaps

- **CA-114 [feature] Session groups: Manage Open Sessions as a Group (MSAG).** A different way of
  using CA, for a fixed family of sessions, each in its own window. At first for Derell only; to
  be discussed again if he does not like how it works. Rules agreed 2026-12-01; coded on branch
  `session-groups`, awaiting testing (see Checks still owed):

  | Subject | Rule with MSAG on |
  |---|---|
  | Setting | **Sessions > Manage Open Sessions as a Group**. One setting for all windows. |
  | Closing | Every way of closing a window closes all of them and saves the group, except File > Close This Window Only. |
  | Saved group | Every open window: session name (if any), its tabs as they are now, position and size. |
  | Starting CA | All windows in the group come back as they were. No saved group yet: one default tab. |
  | On Startup | Not used; its choices are greyed out. |
  | Saved sessions | Changed only as they are now. A restored window may differ from its saved session. |
  | History | Not needed for restoring. The automatic history setting works as before; "Continue from last time" adds nothing. |
  | Last tab closed | Always opens a new tab, as now; the exit-on-last-tab option is not used. |
  | Single Instance Only on | MSAG is greyed out. |
  | Individual windows | Any window open at closing time joins the group. File > Close This Window Only (named session or not) closes one window, which then drops out. On the only window it works like Exit. Greyed with MSAG off. |
  | CA started with a folder or session on its command line, including as default file manager | Not designed for; no special handling. |

  When it works, add a short part to `Documents/Tips_and_Tricks.md` that says plainly that in
  this mode closing one window closes them all.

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
  - Also to clarify (Derell, 2026-12-01): "Continue from last time" only chooses which session
    opens. With Save Session Changes Automatically off, tab changes made since the last save do
    not come back, which looks like a fault.
  When the design is agreed to be right, update the Sessions part of `Documents/Tips_and_Tricks.md`
  to say, concisely, what the user needs to keep in mind to avoid confusion.

## Checks still owed

CA-114, session groups. Turn Single Instance Only off, then:

1. Sessions > Manage Open Sessions as a Group can be ticked, and the tick shows in every window.
2. With three windows, move and size each differently (one maximized). Close one with its X:
   all close. Start CA: all three come back with their sessions, tabs, positions and sizes. Overlap them too: they come back stacked in the same order.
3. Repeat 2 using File > Exit, File > Exit All and the taskbar's "Close all windows".
4. A window with no saved session comes back with its tabs.
5. With automatic saving off, change a tab in a named session, close and restart: the changed
   tab is there. Reload that session from the menu: the saved version returns.
6. Restart Windows with the windows open, then start CA: all of them come back.
7. Open Sessions > Session Manager in one window and close another: a message says a window is
   busy, and nothing closes. (Options does not count: it does not block closing.)
8. Close the last tab in a window: a new tab opens.
9. Options > General: On Startup is greyed out. Ticking Single Instance Only makes On Startup
   available again.
10. Untick Sessions > Manage Open Sessions as a Group: closing a window closes only that window.
11. With three windows, File > Close This Window Only closes just that one. Close the rest and
    start CA: two come back. On the only window, it saves that window as the group.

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
