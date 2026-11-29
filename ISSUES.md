# CubicAdventurer: known issues, bugs and feature requests

This is the maintainer's working list. Reports from users arrive on the GitHub
[Issues](https://github.com/DerellLicht/CubicAdventurer/issues) page and are copied here
once confirmed. When an item is fixed, dropped or closed, move it to `HISTORY.md` (newest
first, with how it ended) and describe the fix in `CHANGELOG.md`.

Entry format: `CA-nnn  [bug|feature|task]  short title`, then a few lines of detail.
Numbers are never reused (highest used so far: CA-111). The exception is CA-051 to CA-059,
which were reused before 2026-10-30; `HISTORY.md` labels those.

Last updated: 2026-11-29 (version 1.08 in progress).

## Open bugs and gaps

- **CA-110 [bug] Top two Bookmarks menu entries clipped at 150% display scaling.** Found by
  Derell on 2026-11-29 on his laptop. "Bookmark current folder" and "Open All in Tabs" are cut
  off at the bottom; no other menu entry is. Does not happen on his desktop. Likely cause (from
  the code, not tested): these two have a fixed height of 24 pixels (`CE_BookmarkBar.pas`).

- **CA-109 [bug] A bookmark to a missing folder opens a tab for it.** Found by Derell on
  2026-11-29 after copying his settings from his desktop (has a D: drive) to his laptop (C:
  only). Opening a bookmark to `d:\notes` gives a tab for that path, shown in the tab's
  tooltip, with "Empty folder" in the file list. In contrast, saved tabs for missing folders or
  drives open on the Desktop at program start. Not tried: working inside such a tab.

- **CA-108 [bug] File list font too large in new tabs at 150% display scaling.** Reported by
  Aenon1; Derell reproduced it on 2026-11-29 (Windows 11, JhengHei 9 pt). Large after a restart
  and in each new tab; the Folders panel is right. Options > Display > Fileview, then OK, fixes
  the tabs already open. A fix is in (settings applied again once a tab is in the window).
  Derell confirmed on 2026-11-29 that this fixes the font size. Why the font grew is a guess
  (Delphi scaling), not confirmed. He then saw names cut off with "..." in List view, even after
  F5. Loading the list font before measuring (c7cd730) did not help. Second fix: the column
  padding now grows with the icon size. Derell confirmed both problems resolved. Then added:
  row and caption heights are also measured with the list font. Names were still cut off with
  Checkbox Selection on; a fix (room for the box) is in, waiting for his check.

- **CA-101 [task] Tips and Tricks: explain font settings** (from GitHub #4, a font that
  looks larger on a high-resolution laptop). The font discussion is on hold until #4 has been
  discussed; do not add it to `Documents/Tips_and_Tricks.md` before then. Other changes to
  that document are not on hold.
  - Cover the font settings, including that a size not in the font window's list can be
    typed into its Size box (6 point tested and works).
  - Windows display scaling above 100% makes text larger; a smaller font size offsets it.

## Checks still owed

(none at the moment)

## Wishlist

Nice-to-have ideas, taken up when there is no bug list to work on.

- **CA-111 [task] Document where startup time goes.** Derell, 2026-11-29: CubicAdventurer takes
  about 5 seconds to start, and CubicExplorer took even longer, on a modern 8-core PC with M.2
  SSDs. Take up after higher-priority items. First goal: time each stage of startup and record
  the results.
  - One possible contributor, seen in the code and not timed: the icon cache flush in
    `Main.pas` (changes the registry "Shell Icon Size" and back, reloading icons each time).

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
    (GitHub #4) looks solved by choosing a smaller font. He expects the controls, which use the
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
