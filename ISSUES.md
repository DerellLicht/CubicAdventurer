# CubicAdventurer: known issues, bugs and feature requests

This is the maintainer's working list. Reports from users arrive on the GitHub
[Issues](https://github.com/DerellLicht/CubicAdventurer/issues) page and are copied here
once confirmed. When an item is fixed, dropped or closed, move it to `HISTORY.md` (newest
first, with how it ended) and describe the fix in `CHANGELOG.md`.

Entry format: `CA-nnn  [bug|feature|task]  short title`, then a few lines of detail.
Numbers are never reused (highest used so far: CA-160). The exception is CA-051 to CA-059,
which were reused before 2026-10-30; `HISTORY.md` labels those.

Last updated: 2026-12-28 (version 1.20 in progress).

## Open bugs and gaps

- **CA-160 [bug] Details view columns are lost after switching view style.** With "Use per folder settings"
  on, switching a folder to List and back to Details loses the added columns and widths (Explorer keeps them).
  Reported by Derell 2026-12-28. Likely cause, from reading the code: the view switch rebuilds default columns,
  which then get saved over the folder's layout. Idea: save columns only in Details view and restore them on
  switching back; no change to the `perfolder.dat` format.
- **CA-159 [feature] Always show the "Attributes" column in Details view.** Explorer does not, but Derell is used
  to it from `ndir`.

## Checks still owed

(none at the moment)

## Wishlist

Nice-to-have ideas, taken up when there is no bug list to work on.

(none at the moment)

## Deferred (not started)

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

- **CA-121 [feature] Give stretched tabs a readable minimum width** (Derell, 2026-12-01). With
  one row and "Fit tabs to labels" unticked, the bar's width is divided among all the tabs (there
  is a maximum width but in practice no minimum), so with many tabs the names are cut to
  uselessness. Idea: a reasonable minimum width, with the scroll arrows once the tabs no longer
  fit. This means changing the scroll-arrow code in `CE_SpTabBar.pas`. Low priority: ticking "Fit
  tabs to labels" or using multiple rows avoids it. Moved from Wishlist to
  Deferred on 2026-12-03: Derell sees no need for it now that multiple rows are supported.

## Misc tasks

(none at the moment)

## Maintenance (internal)

(none at the moment)
