# CubicAdventurer: issue history

This file records every item that has left `ISSUES.md`: what it was, how it ended and when. It is the
story of how the project got where it is, wrong turns included. Open work lives in `ISSUES.md`, what
changed for users is in `CHANGELOG.md`, and the code is in git.

**How it is kept.** When an item is fixed, dropped or closed, its entry is moved here from `ISSUES.md`
instead of being deleted. Newest first, grouped by the day it closed. Each entry says when it was opened
and closed, the version in progress at the time, and how it ended (fixed, dropped, closed with no action).

**How this first version was made.** It was rebuilt on 2026-11-03 from the 116 versions of `ISSUES.md` in
git, the commit messages, `CHANGELOG.md` and the saved chats of this project. Notes on reading it:

- "Closed" is the date of the commit that removed the item from `ISSUES.md`.
- "Version" is the newest changelog version at that moment. 0.97 (2026-10-24) was the first release.
- Items that first appear on 2026-10-23 were carried over from the old handoff list when `ISSUES.md` was
  created, so they may be older than the "Opened" date shown.
- Where the reason for a close was never written down, the entry says so.
- Numbers CA-009 and CA-019 were never used. Numbers CA-051 to CA-059 were each reused for different
  problems between 2026-10-24 and 2026-10-30 (the `ISSUES.md` header said "never reused", which was true
  only until 2026-10-24). A reused number is shown as, for example, "CA-053 (3rd use)". Every number from
  CA-060 on is unique.
- CA-016 once held four unrelated items. It was split on 2026-10-27 (see that day).

## 2026-12-28

### CA-159 [feature] Options for the Attributes column
Opened and done 2026-12-28 (1.20), tested by Derell. Two checkboxes on Options > Display > Fileview, both off by
default: "Always show Attributes column in Details view" and "NDIR-compatible attributes display".

### CA-160 [bug] Details view columns were lost after switching view style
Opened and done 2026-12-28 (1.20), tested by Derell, including switching tabs after a resize. The library
rebuilds default columns on every view change; CA now puts the previous ones back. The `perfolder.dat`
format is unchanged.

### CA-157 [bug] Column choice and column widths were not remembered
Opened and done 2026-12-28 (1.20), tested by Derell with "Use per folder settings" both on and off. Loading a
folder's settings applied the view first, which saved the current default columns over the stored ones before
they were read. The `perfolder.dat` format is unchanged.

### CA-158 [feature] Attributes shown in fixed positions, like `ndir`
Opened and done 2026-12-28 (after 1.19), tested by Derell. The Attributes column shows `d a s h r l`, with `_`
for each one not set, one position per character. `l` marks links, shortcuts included. Other attributes are not
shown.

## 2026-12-25

### CA-156 [bug] A restored session window opened all tabs in Large Icons
Opened and done 2026-12-25 (1.19), tested by Derell over 3 reloads. With three grouped sessions and "Use
per folder settings" on, the windows that start together could not all read `perfolder.dat`, because it
was opened for one reader only. They can now read it at the same time.

## 2026-12-23

### CA-155 [bug] The box for renaming a file hid light text
Done 2026-12-23 (1.19), confirmed by Derell: the rename box now uses the "Selected folder and file
background" color and the normal file list text color.

### CA-154 [task] Finish configuring the Makefile for a 64-bit-only release
Done 2026-12-23 (1.18): the installer, portable zip and release targets use the 64-bit files, and
the Delphi project opens on Windows 64-bit. The 1.18 release itself waits for bliptron's approval.

### CA-153 [task] Larger color dropdown lists
Done 2026-12-23 (1.18): the color lists on the Fileview options page show 16 colors at a time.
A pop-up grid of colors was considered and not taken up (much work, and it would need feedback
from other users). Tested by Derell.

### CA-152 [task] User-settable background color for selected files
Done 2026-12-23 (1.18): the file list now uses the same color as the selected folder, set in
Options > Display > Fileview > Attributes, "Selected folder and file background". Tested by Derell.

### CA-146 [documents] Tips and Tricks - document `settings.path`
Done 2026-12-23 (1.18): "Where your settings live" now says what the file holds in an installed
and in a portable copy.

- **CA-127 [feature] 64-bit (Win64) build** (user request, 2026-12-03).   
  This was fully implemented by user @bliptron via GitHub

- **CA-145 [task] Scaling-change warning (GitHub #45).** Build, then change the Windows scaling with
  the program open: a warning should appear, each time. It should not appear at a normal start. 
  The cause of the oversized panels in `layout.xml` is not determined; restarting is the workaround.

## 2026-12-22

### CA-151 [bug] "Restore Default Layout" keeps the current theme (GitHub #50)
Opened 2026-12-22, closed 2026-12-22 (1.18). Fixed; Derell tested it. It now also restores the default theme.
Font and open tabs are kept, as in CubicExplorer. It is not a full "as first installed" reset.

### CA-150 [bug] "Highlight row completely" seems to do nothing (GitHub #51)
Opened 2026-12-22, closed 2026-12-22 (1.18). Works as designed, in Details view only; tooltip added.

### CA-149 [bug] "Show gridlines" seems to do nothing (GitHub #52)
Opened 2026-12-22, closed 2026-12-22 (1.18). Works as designed, in Details view only; tooltip added.

### CA-148 [bug] Hidden system folders not listed (GitHub #59)
Opened 2026-12-22, closed 2026-12-22 (1.18). Fixed; Derell reproduced it on Windows 10 and tested the fix.
"Show hidden files" asked Windows for hidden items but not for hidden system items.

### CA-147 [bug] 64-bit program closed when closing a text file tab (GitHub #60)
Opened 2026-12-22, closed 2026-12-22 (1.18). Fixed; Derell tested both parts.
The question dialog passed its icon as a 32-bit number, which crashed the 64-bit program. It was only
reached because opening a file marked it as modified.

## 2026-12-14

### CA-144 [feature] Script to copy control colors from one skin to another
Opened 2026-12-12, closed 2026-12-14 (1.13). Done; Derell: "this gives me everything that I want".
`copy_skin_elements.py` follows a config file (source, destination and output skins, then the entries):
whole groups, single lines, `From -> To`, `*` for every state, and `bevel` for button borders. A changed
button fill gets a matching hover color. Like the other skin tools, it is kept outside the repo.

## 2026-12-12

### CA-143 [bug] Many skins show nothing when the mouse is over a button
Opened 2026-12-12, closed 2026-12-12 (1.13). Closed by Derell.
The skins' `HotTrack` colors were missing, the same as `Normal`, or too close to it. SkinPreview's
`3dc` conversion now gives buttons and check boxes a visible hover. For skins already converted,
Derell has the script `fix_skin_hover.py`, still to be run when this was closed.

## 2026-12-10

### CA-141 [bug] Installer forgot that "Launch CubicAdventurer" was unchecked
Opened 2026-12-10, closed 2026-12-10 (1.13). Fixed; Derell checked it.
Setup does not remember the last page's boxes. It is now saved in `SetupChoices.ini` in the program
folder when Finish is clicked.

### CA-136 [feature] Should a tab showing a zip reopen as the zip after a restart?
Opened 2026-12-04, closed 2026-12-10 (1.13). Dropped by Derell: not important to him, and doing it
would raise the same question for any file type opened in a tab. In his view a file manager should
open files in their own programs. The tab still comes back at the folder holding the zip.

### CA-142 [bug] File list icons touched each other vertically
Opened 2026-12-10, closed 2026-12-10 (1.13). Fixed; Derell checked it at 150%.
Rows were only as tall as the text. Details, List and Small Icons now use the Folders tree's rule:
text height plus 2, and never less than the small icon plus 1.

### CA-140 [bug] Address bar wrong at 150% display scaling (GitHub #19)
Opened 2026-12-10, closed 2026-12-10 (1.13). Fixed; Derell checked it on his laptop at 150%.
The path was 1.5 times too large (menu font scaled twice). Fixing that left it cut off, then in a box
too tall, then glued to the bottom. Wrong turns: relying on MinClientHeight, which does not size a
docked toolbar, and a height that could only grow, so it kept the value taken while the font was
briefly oversized. Temporary traces found both. The icon code also assumed a 16 pixel icon.

## 2026-12-08

### CA-139 [bug] Options dialog minimized to a small title bar and could not be reopened
Opened 2026-12-08, closed 2026-12-08 (1.13). Fixed; to be tested by Derell.
Found by Derell: with Options open, a shaking mouse hand on another window (Aero Shake) minimized all the
other windows, Options included. Options is an owned pop-up (`WndParent` = main window) with no taskbar
button, so Windows left it as a mini title bar above the taskbar. Restoring the main window did not bring
it back, and Options > Options did nothing: the dialog is kept alive and hidden on close, so it counts as
visible, and `Show` neither restores a minimized window nor un-hides it. The right-click Restore on the
mini title bar worked. (The Aero Shake mechanism is inferred, not verified.)
Fix: `ShowOptionsDialog` (`fCE_OptionsDialog.pas`) calls `ShowWindow(SW_RESTORE)` when `IsIconic`. Blocking
the minimize itself was not attempted. Other owned dialogs (Customizer, PoEditor, CreateSymlink,
ItemSelectSaveDlg) use the same setup; not checked, they are modal or short-lived.

### CA-132 [bug] Delete key sometimes ignored after a drop
Opened 2026-12-04, closed 2026-12-08 (1.12). Fixed; confirmed by Nikita Leontiev. Reported by email and
in GitHub #8 (item 2); #8 closed 2026-12-08.
Not reproducible here, and two 1.11 guesses (a keep-alive for the drop target, a re-check of cached
"cannot delete" attributes) did nothing and were removed. Nikita asked for logging, so a trace build
(branch `ca-132-trace`, `OutputDebugString` plus DbgView, never merged) was made. His logs showed a race:
the Enabled state of an action is refreshed only by `UpdateTimer` every 500 ms, so Delete pressed right
after the selection changed found `act_edit_delete` still disabled, `Action.Execute` returned False and
the key was dropped. Not reproducible here because the keypress has to come within 500 ms.
Fix: `ExecuteShortcut` (`dCE_Actions.pas`) refreshes a disabled main-list action with `UpdateCEAction`
before executing it (064131f). It covers every shortcut, not only Delete. Nikita could not reproduce
it with the fixed build.
Lesson: a logging-only build that follows the whole dispatch chain beat guessing; the reporter's
timing (small file, immediate Delete) was the key detail.

## 2026-12-06

### CA-138 [task] Test: tabs on multiple rows by default
Opened 2026-12-06, closed 2026-12-06 (1.12). Done; tested by Derell.
Derell asked for "Show tabs on multiple rows" (CA-113, 1.09) to be ON by default, so the README and web
page pictures can show multi-row tabs. First try set it in the `TCESpTabSet` constructor and failed at
start-up ("Control TCESpTabSet has no parent window"): changing `ShrinkMode` needs a window handle.
Fixed by setting `TabSet.CEMultiRow:= true` in `Main.pas` right after `TabSet.Parent:= MainPanel`.
Confirmed with all config files removed. A saved `MultiRow` value in `settings.xml` still wins.

## 2026-12-04

### CA-131 [bug] Drop target never called `IAsyncOperation::EndOperation` (Windows bug, not fixed)
Opened 2026-12-04, closed 2026-12-04 after the 1.11 release. Dropped as a Windows bug. CA passes every
drop unchanged to the folder's own shell drop target, which calls StartOperation itself; Nikita
(GitHub #8) agreed the standard shell implementation is what fails to call EndOperation. CA cannot
safely call it for Windows. A 1.11 candidate (keep the shell drop target alive after the drop) did
not help and was removed in 1.12.

### CA-135 [bug] Cut and paste out of a zip left the file in the archive
Opened 2026-12-04, closed 2026-12-04 after the 1.11 release. Confirmed fixed in 1.11 by Nikita
(GitHub #8). The file was in fact removed by Windows' zip handling; what Nikita saw was CA's listing
not updating. CA-137 (reload a zip tab's listing when the zip changes) fixed that. A CA-side
delete-on-paste object was written and removed unused. Nikita also confirmed CA-133 and CA-134.

### CA-137 [bug] Copy from a zip failed ("not found") after other files were moved out of it
Opened and closed 2026-12-04 (1.11, not yet released). Fixed, tested by Derell. Found while testing
CA-135. After Windows rewrote the zip, the entries left in CA's listing still pointed at the old
zip; F5 or a restart cured it. `TCEFileView.DoAfterShellNotify` (`CE_FileView.pas`) now posts
`WM_CA_ZIPREBUILD` when a zip shown in the tab changes, and the handler reloads the listing like F5
(skipped while a rename box is open, CA-088) (1f9fd1e). Tested: copy works right after the moves.

### CA-134 [bug] Move by drag out of a zip left the file in the archive
Opened and closed 2026-12-04 (1.11, not yet released). Fixed, tested by Derell. GitHub #8.
A target that cannot move zip contents itself copies them, returns Move and sets
`CFSTR_PERFORMEDDROPEFFECT` to Move; the source must then delete the originals, and CA never did.
`TCECustomFileView.DoOLEDragEnd` (`CE_BaseFileView.pas`) now deletes the dragged items with
`IFileOperation` (no confirmation) when both say Move; the items are recorded at drag start (f7b6b42).
Tested: Move removes the file from the zip, Copy leaves it, ordinary moves unchanged.
Later the same day: with Explorer or the desktop as the target, Windows' zip handling removes the
file itself and the new code does not run. It is for targets that copy and ask the source to delete
(as Nikita's program appears to do); not yet confirmed with such a target.

### CA-133 [bug] Dragging out of a zip offered Link
Opened and closed 2026-12-04 (1.11, not yet released). Fixed, tested by Derell. Reported by Nikita
Leontiev by email and in GitHub #8 (with CA-131, CA-132, CA-134, CA-135).
The library offered Copy, Move and Link for every drag. `TCECustomFileView.DoOLEDragStart`
(`CE_BaseFileView.pas`) now removes any effect that a selected item lacks in its shell attributes
(`SFGAO_CANCOPY`/`CANMOVE`/`CANLINK`), as Explorer does (c12d942). A right-drag from a zip shows only
Move and Copy; ordinary files still offer "Create shortcuts here".

## 2026-12-03

### CA-129 [bug] View style with per-folder settings off
Opened and closed 2026-12-03 (1.10, not yet released). Fixed, tested by Derell.
With "Use per folder settings" cleared, a view change affected only the current tab (and any tab
whose file list was built later), and after a restart every tab took the last view used, because
a tab's own view style is never written to sessions. Decision: with the option cleared there is
one view style for all tabs. `TCEFileViewPage.HandleViewStyleChange` now copies the new style to
every other file view page (fd9e917). With the option ticked the view stays per folder.

### CA-130 [feature] Keyboard shortcut document
Opened and closed 2026-12-03 (1.10, not yet released). Done.
`tools/keyboard_doc.py` writes `Documents/Keyboard.md` from the actions in `dCE_Actions.dfm`,
`fCE_TextEditor.dfm` and `fCV_SumatraPDF.dfm` (default keys only; TAction and TCEToolbarAction),
then appends the hand-kept `tools/keyboard_fixed.md` (keys and mouse actions that are not commands).
`make keyboard` regenerates it and the portable copy; `make installer` runs `--check` and stops if
the committed file is stale. The installer copies it to `{app}\Documents` and adds a
"Keyboard Shortcuts" Start Menu link to the GitHub page (like the other .md links). Tips and Tricks
has a short "Keys worth knowing" section linking to it. The old CubicExplorer
`Documents/Default Shortcuts.rtf` is superseded and was deleted.

### CA-117 [task] Remove unused source files
Opened 2026-11-30, closed 2026-12-03 (1.10, not yet released). Done.
Twelve files no unit, project file or package used, except each other: `CE_AppStorage`, `CE_PaneHost`,
`CE_SettingsIntf`, `CE_SettingsStorage`, `ControlResizeBugFix` (plus its commented-out `.dpr` line),
`dCE_Settings` (`.pas` and `.dfm`), CubicCore `ccConsts`, `ccLog`, `ccPlugins`, `ccTimers`, fcl-xml
`XMLConf`. Removed on branch `ca117-remove-unused` (3bd9cc8); Derell's build was clean, then it was
merged into master and the branch deleted. Restore from 3bd9cc8's parent if ever needed.

### CA-128 [task] Test the single zip option
Opened 2026-12-03, closed 2026-12-03 (1.10, not yet released). Done; Derell tested it ("working properly").
Two unlinked options (Folders "Show Zip files", Fileview "Browse Zip Files") became one, Options >
Display > Folders > Show zip files as folders. A click on a zip in the Folders panel seemed to do
nothing: with the file list's zip option off, the library shows the zip's parent folder. Fixed by
turning `eloBrowseExecuteZipFolder` on for the one call in `TCEFileViewPage.GlobalPIDLChanged`; the
file list always opens a zip with its program on double-click, as in Explorer (88881c2). The same
day the Sessions menu tooltips, written long ago but never shown (no `tboShowHint`), were turned on.

### CA-120 [feature] Reorganize how tabs and sessions are managed
Opened 2026-12-01, closed 2026-12-03 (1.10, not yet released). Done (tab part); Derell closed it.
Tab and session controls were spread over Options > General, Options > Tabs and the Sessions menu.
First plan: a separate "Tabs / Sessions Options" dialog. Dropped on 2026-12-03 in favor of keeping
Options in one place: On Startup and Single Instance Only moved to Options > Tabs, Single Instance Only
became Allow Multiple Windows (old `SingleInstance` value converted once at startup; `FindNode` in the
fcl-xml copy always returns nil, so the lookup walks the child nodes), clearer captions for Reuse tabs
and the two "switch to" boxes (626fa7d). Derell found this solved most of his tab issues; the Sessions
menu review (tooltips, "Session" in menu captions) was left until he meets a real problem.

### CA-122 [task] Convert 3D Color Changer (.3dc) schemes into skins
Opened 2026-12-01, closed 2026-12-03 (1.10, not yet released). Done; Derell marked it complete.
`tools/3dc2skn.py` (db76fa0) converts the 29-color `.3dc` schemes into `.skn` skins; later the same day
it learned `.3dl` scheme libraries and 31-color schemes. The converted `desert` skin was checked in CA and
added to `Skins` (2245860); looking at it led to CA-123 (file list colors from the theme). The rest of
Derell's schemes were converted with SkinPreview (CA-124: 64 skins, 6 duplicates skipped). The sample
files `tools/desert.3dc`/`.skn` were removed in a9e5758. Publishing the unshipped skins is CA-126.

## 2026-12-02

### CA-124 [feature] SkinPreview converts .3dc/.3dl schemes too
Opened and closed 2026-12-02 (1.10, not yet released). Done; tested by Derell. Run without a parameter,
`tools/SkinPreview` now works in its own folder: every 3D Color Changer scheme there (`.3dc` file, or each
row of a `.3dl` library) without a `.skn` is converted, then every `.skn` without a `.png` gets its
picture. Existing files are never replaced. The converter is the new unit
`tools/SkinPreview/Skin3dcConvert.pas`, a Pascal port of `tools/3dc2skn.py`; its output was checked
byte-identical to the script's with Free Pascal. Notes go to `SkinPreview.log`. A folder parameter works
as before. Not part of the CA build, so no changelog entry.

Changed while testing:
- 5 of the first 38 pictures showed the Delphi IDE: it had come up in front of the sample window, and the
  picture is copied from the screen. The sample window now stays on top, as CA's does.
- A scheme present both as a `.3dc` and in a `.3dl` (same name and colors) was written twice, the second
  as `<name> (2)`. Such duplicates are now skipped and counted (also in `3dc2skn.py`); same name with
  other colors still gets `(2)`.
- The last sample window stayed on screen over the summary box; it is now hidden first.

Derell's full run: 64 skins and pictures made, 6 duplicates skipped, no failures.

## 2026-12-01

### CA-123 [feature] File list colors from the theme
Opened and closed 2026-12-01 (1.10, not yet released). Done; tested by Derell. Suggested by Derell
while looking at the converted `desert` skin. A skin file can carry a `[CubicAdventurer]` section with
`WindowColor` and `WindowTextColor` (`tools/3dc2skn.py` writes them from the 3D Color Changer scheme's
Window and Window Text colors). When **Options > Display > File View > Display > Use colors from
theme** is on (the default) and the current theme has both, they replace the file list's background and
text color, and the Folders tree background. The colors chosen on the File View page are never
overwritten, so turning the box off, or choosing a theme without the colors, brings them back. The
logic is in `Source/CE_SkinColors.pas`.

Changed while testing:
- The check box was first put on Options > Display, which suggested that all theme colors were
  optional; moved to File View > Display, where the choice means something.
- It is greyed out when the theme has no such colors, and shows no check mark then (the choice is kept
  and returns with another theme). It follows the theme chosen on the Display page before Apply.

Known limit: the Folders tree text color still follows the chosen font, not the theme.

### CA-114 [feature] Session groups: Manage Open Sessions as a Group
Opened and closed 2026-12-01 (1.10, not yet released). Done; tested by Derell, all checks passed. A
different way of using CA, for a fixed family of sessions, each in its own window. At first for
Derell only; to be discussed again if he does not like how it works. With **Sessions > Manage Open
Sessions as a Group** ticked, closing any window closes all of them and saves each one's session
name, tabs, position and size, and the next start brings them back. Details for users are in
`Documents/Tips_and_Tricks.md`; the logic is in `Source/CE_SessionGroup.pas`.

Changed while testing:
- Closing from some windows took about 30 seconds: the lead window slept while waiting and did not
  answer messages from the closing windows (b089ca8).
- Windows started one after another, which was tedious; now the first starts all the others at
  once and the last one up restores the stacking order (43ba48c).
- Added **File > Close This Window Only** after Derell used the feature (9d57e34). The first design
  had no way to close a single window.
- The menu item was first called "Manage Open Windows as a Group".

Known limit: pressing Cancel for an unsaved Text Editor tab during a group close can leave that
window open after others have closed; closing it later saves a group of only the windows then open.
CA started with a folder or session on its command line was not designed for.

### CA-113 [feature] Tabs on more than one row
Opened 2026-11-30, closed 2026-12-01 (1.09). Done; tested by Derell. Asked for by user Aenon1, who
keeps 12 tabs open, and wanted by Derell. CA's tab bar is not the Windows tab control, and
SpTBXLib has no multi-row option, but its tabs are Toolbar2000 items, so Toolbar2000's wrap mode
(`ShrinkMode = tbsmWrap`) does the work. Options > Tabs > "Show tabs on multiple rows", off by
default. While it is on there are no scroll arrows and tabs are sized to their labels.

### CA-115 [task] Sessions > Append to Current Session
Opened 2026-11-30, closed 2026-12-01 (1.09). Done; tested by Derell. Adds a saved session's tabs
after the open ones without changing the active tab or session.

### CA-116 [task] One automatic-save setting for all sessions
Opened 2026-11-30, closed 2026-12-01 (1.09). Done; tested by Derell. The per-session setting was
hard to see and keep track of. Sessions > Save Session Changes Automatically replaces it and is
kept in `sessions.xml`.

### CA-118 [bug] A tab's close button also clicked what slid under the pointer
Opened and closed 2026-12-01 (1.09). Fixed; tested by Derell. Closing a tab seemed only to move it
to the end: it closed, Add Tab moved under the pointer, and the same press clicked it. The tab was
closed on mouse down and the press was then passed on; now it ends at the close button.

### CA-119 [task] Drag a tab into the empty space at the end of a row
Opened and closed 2026-12-01 (1.09). Done; tested by Derell. With multiple rows, the dragged tab
now moves as soon as the pointer is in the empty space.

## 2026-11-29

### CA-111 [task] Document where startup time goes
Opened 2026-11-29, closed 2026-11-29 (1.08). Done: startup was timed and one delay fixed.
Temporary stage timing, on Derell's desktop (Windows 10 Pro, 8 tabs, installed copy, no recent
reboot), showed that each tab's file list window was made twice. Measuring the row height used the
file list's drawing surface, which created the window before the tab was in the main window. The
height is now measured without it (62717ee). Total startup went from 5.9-6.5 seconds (seven runs)
to 5.0 (two runs). Derell checked List view, with and without check boxes.

The two runs after the fix, in milliseconds:

| Component | Run 1 | Run 2 |
|---|---|---|
| Loading the program and creating the main window | 190 | 198 |
| Toolbars, icons, status bar and language | 469 | 437 |
| Side panels | 397 | 1135 |
| Menus, sessions and settings (including skin) | 198 | 141 |
| Showing the window | 616 | 393 |
| Bookmarks and the layout file | 97 | 106 |
| Opening 8 tabs: building them | 1096 | 801 |
| Opening 8 tabs: activating them (makes each file list window) | 759 | 628 |
| Opening 8 tabs: loading their settings and folders | 125 | 87 |
| Applying the active tab's layout (about 320 of it docking panels) | 605 | 604 |
| Rest of selecting the active tab (mostly the folder tree) | 233 | 224 |
| Final updates and screen painting | 226 | 274 |
| **Total** | **5011** | **5028** |

Not tried: waiting to activate the 7 hidden tabs until they are clicked (estimated saving 0.5-0.7
seconds). Stage times vary between runs (see the side panels). A start right after a reboot was not
timed. Wrong turns: the icon cache flush first suspected is not run at startup, and Claude's guess
that reading each tab's folder was the main cost did not hold. The timing code
(`CE_StartupTimer.pas`) was removed afterwards; it is in git at 5a027aa.

### CA-101 [task] Tips and Tricks: explain font settings
Closed 2026-11-29 (1.08) with no action; the font text was not added to `Documents/Tips_and_Tricks.md`.
It came from GitHub #4 (a font that looks too large on a high-resolution laptop). CA-108 probably
fixes what was reported there; neither reporter has confirmed it with 1.08. Reopen if #4 shows a need.
Notes as they stood: cover the font settings, including that a size not in the font window's list can
be typed into its Size box (6 point tested and works); Windows display scaling above 100% makes text
larger, and a smaller font size offsets it.

### CA-110 [bug] Top two Bookmarks menu entries clipped at 150% display scaling
Opened 2026-11-29, closed 2026-11-29 (1.08). Fixed; Derell checked it at 150%.
"Bookmark current folder" and "Open All in Tabs" had a fixed height of 24 pixels. It was removed from
them, and from the two Sessions menu entries that also had it (36ba989).

### CA-112 [bug] Startup hung with the Bookmarks panel open
Opened 2026-11-29, closed 2026-11-29 (1.08). Fixed; Derell checked it.
Seen on his laptop; his desktop did not hang, even with copies of the laptop's layout and bookmarks.
The panel had to be open at startup, with bookmarks; valid folders were enough. A DbgView log stopped
inside the first request for a folder's icon overlay. The panel no longer asks for overlays (c0c4640),
and its icons still show. Derell confirmed the fix, also with the temporary logging removed (911b41a).
Why the request never returned is not known.

### CA-109 [bug] A bookmark to a missing folder opens a tab for it
Opened 2026-11-29, closed 2026-11-29 (1.08). Fixed; Derell checked it.
Such a bookmark now opens a tab on Desktop, as a saved tab does at program start. Bookmarks are saved
as Windows item IDs by default, which load whether or not the folder exists; the check is made at
click time. Derell's first try still opened the missing folder, then a temporary diagnostic build and
the build after removing it both worked. The cause of the first failure was never found.

### CA-108 [bug] File list font too large and List view names cut off at 150% scaling
Opened 2026-11-29, closed 2026-11-29 (1.08). Fixed; Derell checked it at 150%.
Reported by Aenon1: large font after a restart and in new tabs. The settings are now applied again
once a tab is in the window (why the font grew is a guess: Delphi scaling). Names then showed "...":
measuring with the list font (also now done for row height) did not fix it by itself. The column
width allowed too little room for a larger icon, and for the check box with Checkbox Selection on.
The Workspace panel's file list was not covered by the font fix; Derell checked it afterwards and it
looks fine.

## 2026-11-28

### CA-082 [feature] Linked Multiple Windows ("derelict mode")
Dropped 2026-11-28 (1.07), never started. Derell: the more he read the notes, the less he cared about it.

Notes as they stood:

Not started; on Derell's think-about list (2026-11-11). A third mode in Options > General, beside Single Instance
Only and Multiple Windows (a group box with three radio buttons replaces the single check
box; the Options dialog may grow). Off by default; the other two modes stay as they are.
In Linked mode the windows act as one program: Minimize on any window minimizes all (and
restoring one restores all), the Close button closes all, and the next start brings back
every window with its own session or tab set and position. It bypasses the On Startup
and Tray settings. Needs a per-window record file, leader election at start, and a serial
Exit All (one window at a time, so only one process writes the settings files). A
preliminary spec with land-mines and open questions exists as `derelict_mode_spec.md`
(kept outside the repo, in Derell's notes).

### CA-085 [feature] Safer way to open a saved session (undecided)
Dropped 2026-11-28 (1.07), never started. Derell: the more he read the notes, the less he cared about it.

Notes as they stood:

Not started; Derell is not sure it matters (2026-11-12), and may be the only person it affects. Picking a session name in the
Sessions menu loads it into the current window; Sessions > Open in New Window is a separate entry,
and the two are easy to mix up (Derell did, during the CA-081 test). Ideas, cheapest first:
(a) regroup or relabel the menu so the two look different (separator, heading), a few lines;
(b) one submenu per session with "Open in this window" and "Open in New Window", so a click on a
name never loads anything (small; the common case costs one more click, unless SpTBX allows a split
item); (c) right-click on a session name for the same two choices (original idea; unknown whether
Toolbar2000/SpTBXLib menu items report a right click, so a small test comes first; also hard to
discover). Every place that lists sessions (menu, "Open in New Window" submenu, sessions toolbar)
would need the same change.

### CA-097 [feature] File Search: a trailing `\` in an Exclude mask means a folder
Opened 2026-11-27, closed 2026-11-28 (1.07). Added: a line such as `.git\` or `obj\` under Exclude
File Masks skips every folder of that name: it is not searched or listed. The starting folder is
always searched. Users learn of it from a tooltip on the Exclude box and from Tips and Tricks.
Derell tested it: works very nicely. Decided: folder exclusion beats Include masks, and no more work
goes into Include masks reaching inside excluded folders (Derell: unlikely anyone needs that). Full
`.gitignore` syntax was not proposed: partial support would mislead Git users, and others do not
know it.

### CA-103 [bug] Hotkeys: Alt-Shift-T was offered as available but opens the Tools menu
Opened and closed 2026-11-28 (1.07). The menu bar takes Alt and Alt+Shift with the first letter of
each menu name, so the keys taken depend on the language in use. The Hotkeys page checked only CA's
commands. Fixed with CA-104: the message and the chart now name the menu. Derell: resolved.

### CA-107 [task] Check that an update keeps changed language files
Opened and closed 2026-11-28 (1.07). Derell tested the installer: updates do not touch his own
`English (dialect)` language file.

### CA-104 [feature] Hotkeys: show which key combinations are free
Opened and closed 2026-11-28 (1.07). Added: Options > Hotkeys > Show free keys, a chart with
modifier rows (key alone, Ctrl, Alt, Ctrl+Shift, Alt+Shift) and key columns (A-Z; 0-9 and F1-F12).
The rows and keys-across layout were Derell's choices, as was leaving out Shift alone, Ctrl+Alt and
Ctrl+Alt+Shift. He found it better and clearer than the keyboard picture he first imagined. Known
limits: "free" means nothing was found. CA's own use is reported first, so other programs are not
checked for that key. With EPIM Mail, Ctrl+Shift+S showed as taken. Ctrl+0, also on EPIM's list,
showed as free, and it works in CA. (It first seemed not to: the key had not been assigned with Add.
So at Derell's request the chart's Use button now adds the key itself. A key typed in the box still
needs Add or Replace; OK alone discards it.)

### CA-102 [task] Test the language editor
Opened and closed 2026-11-28 (1.07). Goal: the windows open and every control works without errors;
translation quality was not tested. Derell tested with a copy of English that he could read. His
testing led to the fixes and design changes in 1.07, including Delete, no Save As or file paths, and
a warning about unsaved changes when CA exits.

### CA-020 [feature] Language support
Deferred for lack of a user with another language; taken up in 1.07 after a report of Chinese font
trouble, and closed 2026-11-28 when Derell was content with the language editor. Tools > Translate
CubicAdventurer is back and was reworked from his testing, using a copy of English. Known limits at
closing: translation is partial (some menu items, sub-menus, the Options dialog and other text stay
in English), and `Locale/default.pot` dates from 2012 and lacks many newer strings (only the editor's
new ones were added). The dxgettext tools that rebuilt it were deleted on 2026-10-27 (the commit
before the deletion is bf3816f; GNU gettext is an alternative).

### CA-105 [task] Tips and Tricks: how to "rename" a language file
Opened and closed 2026-11-28 (1.07). Derell's idea after Save As was removed from the language
editor: New already makes a copy under another name. Added a Tips and Tricks section on copying
a language, removing the original, and what an update does to the language files.

## 2026-11-27

### CA-100 [bug] Non-English text is garbled after restarting CA
Opened 2026-11-27, closed 2026-11-27 (1.06). Found by Derell with Cyrillic text in the File
Search word box. The XML reader compared a character with the literal `#$80`, which Delphi
converts using the Windows code page, so UTF-8 text was read one byte at a time; it now compares
numbers. Derell checked saving and restoring. Text already saved garbled has to be entered again.

### CA-098 [bug] File Search results show some Unicode file names as boxes
Opened 2026-11-27, closed 2026-11-27 (1.06). Found by Derell; the file list showed the same
names correctly. The search results list did not use the fallback font that the file list uses
when the list font lacks a character; it now does. Derell checked it with a Cyrillic search.

### CA-099 [bug] File Search content: matches missed, and wrong Whole Word matches
Opened 2026-11-27, closed 2026-11-27 (1.06). Fixed and checked by Derell. The search did not
go back after a partial match failed, so `Widget` was not found in `WWidget`; in UTF-8 files
with a BOM, Whole Word could also accept part of a longer word. Every start position is now
tried.

### CA-095 [task] Test: File Search content options
Opened 2026-11-27, closed 2026-11-27 (1.06). Passed, including some variants. Only one of
Case Sensitive and Whole Word had taken effect when both were ticked. Content search reads
every file that passes the other settings, binary files included; left as in CE.

### CA-094 [task] Test: File Search Filters tab
Opened 2026-11-27, closed 2026-11-27 (1.06). Passed, including an exclude of `*` (empty list).
CE 1582 read the Exclude box twice (once marked as include, which won) and never read the
Include box, so neither box did anything. A mask now matches the file name only unless it
contains `\`, in which case it matches the full path. An interim version that tried both was
dropped: `d*` would have matched everything on drive D:.

### CA-091 [task] Test: File Search works (GitHub #3)
Opened 2026-11-27, closed 2026-11-27 (1.06). Passed, including the Location dropdown.
Two faults: a check box style that Virtual Treeview 8.3 no longer has stopped the tab from
opening, and then clicking Search raised a thread error (the search thread was started from
its own constructor).

### CA-093 [task] Test: File Search masks match long names only
Opened 2026-11-27, closed 2026-11-27 (1.06). Passed.
A `*.cpp` search listed `.suppress.cppcheck`, because Windows also matches the short (8.3) name
(`SUPPRE~1.CPP`). Results are now checked against the long name. `*.*` still lists a file with
no extension.

### CA-096 [bug] File does not show up in listing when it does not exist
Opened 2026-11-27, closed 2026-11-27 (1.06). Closed with no action.
`no_extension` was missing from the file list and from a `*.*` search. Derell then found that
he had not put the file in the folder he intended to. Not a program bug.

### CA-092 [task] Test: column settings window opens
Opened 2026-11-27, closed 2026-11-27 (1.06). Passed.
The window had a check box style (ckXP) that Virtual Treeview 8.3 no longer has. Derell changed
columns, added Folder path and used Live Update.

## 2026-11-26

### CA-089 [task] Test: rename safeguard
Opened 2026-11-26, closed 2026-11-26 (1.05). Passed.
Added as a second protection after CA-088: before applying a new name, CA checks that the
original item is still there. Derell confirmed that normal renames work. Then rename_test.py
renamed test.txt while CA had a rename open on it. The rename box stayed open; on Enter, CA
showed its cancel message and the script's name stayed.

### CA-090 [feature] Add "New File" to the file list right-click menu
Opened 2026-11-26, closed 2026-11-26 (1.05). Fixed.
Asked for by Derell. No separate item was needed: Windows' own New submenu was meant to be
there. CA opened the registry list of menu add-ons asking for full access, so the list stayed
empty; it now asks for read access (confirmed: New then appeared). Opening the submenu then
raised a range check error, because unsigned Windows menu IDs were stored in a signed
Integer; three conversions now use an Integer() cast. Confirmed by Derell.

### CA-088 [bug] A rename could be applied to the wrong file or folder
Opened 2026-11-26, closed 2026-11-26 (1.05). Fixed.
First seen as a crash while the VS Code installer was finishing; reproduced with
assoc_notify.py, which renamed other folders (tools, sl23). Cause (from the code): the main
window rebuilt every tab on "file types changed" while a rename box was open. The rebuild now
waits for the rename to finish. Derell ran the fixed build successfully four times.
Wrong turns: Claude first thought CA ignored that notice, and read the crash as an empty pointer.

## 2026-11-12

### CA-087 [task] Test: new windows stack above and to the right
Opened 2026-11-12, closed 2026-11-12 (1.04). Done; Derell tested it and it works.
Derell's own way of stacking windows on his 3840x1600 screen: each new window opens a fixed step to the right of the
window already open and one title bar height higher, so every title bar stays readable (`CascadeFromOtherWindow` in
`Main.pas`, step `CA_CASCADE_DX`). Wrong turn: the step was first set to 800 pixels from his message; his screenshot
showed about 150 (window edges at roughly 90, 240 and 405), and he corrected it the same evening. It wraps to the
top-left of the work area when the window would not fit. Whether the step should scale with screen scaling was not decided.

### CA-081 [task] Test: the tray with several windows, including Exit All
Opened 2026-11-11, closed 2026-11-12 (1.04). Done; Derell tested it and it works.
With the tray icon on and Single Instance Only off: each window got its own tray icon and taskbar button;
Minimize to Tray, restore from the tray, and File > Exit All with windows open closed every window, and the
next start opened `standard`. Notes from the day: a first-try oddity ("Entertain Me" replaced `standard`) was a
menu mix-up (a session picked directly from the Sessions menu loads into the current window; Open in New Window
is a separate entry), not a bug, and led to the wishlist idea CA-085. Turning Tray Icon > Show off in Options with two
windows open collapsed the two tray icons to one; left alone, it belongs with "do not change Options while more than
one window is open". Mixed tray settings between windows were deliberately not tested. Late in the day Derell found
that turning the tray icon on removes the taskbar button's window previews (CA-086, deferred).

### CA-084 [bug] Tray menu "Show main window" does nothing while the window is visible
Opened 2026-11-12, closed 2026-11-12 (1.04). Fixed; Derell tested it.
The menu item only restored, while a left click on the icon toggled. Derell chose the toggle over removing the
item: the item now reads "Show main window" or "Hide main window" and does what a left click does
(`TrayToggleClick` calls `ToggleVisibility`). Commit 1ffdd6e. He said the tray icons add little, and removing the
item would have left a menu with only Exit.

### CA-083 [bug] The tray icon tip shows the folder path although "Show Path in Title bar" is off
Opened 2026-11-12, closed 2026-11-12 (1.04). Fixed; Derell tested it, it works for each window.
`SetGlobalPathCaption` always put the path in the tray tip. The tip now follows the window title (with the
session name) unless the path is shown in the title; `UpdateTitle` and `SetPathInTitle` keep it current.
Commit 1ffdd6e.

### CA-070 [task] Test: Default File Manager (Register / Unregister)
Opened 2026-11-09, closed 2026-11-12 (1.04). Closed as working; sl23 tested it.
The 1.03 default file manager (Options > General, per-user registry entry under `HKCU\Software\Classes\Folder\shell`,
removed again by `/unregister` at uninstall) waited for a test by sl23, the Portable Freeware forum user who asked
for it. Derell reported on 2026-11-12 that sl23 said it worked fine for him. Which Windows version sl23 used was not
said, so the open question (does Windows 11 honour a per-user default verb?) is still unanswered; the fallbacks
(machine-wide key with elevation, or removing the feature) were not needed.

## 2026-11-11

### CA-017 [bug] Dock layout hardening
Opened before 2026-10-27, closed 2026-11-11 (1.04). Fixed; Derell tested it in a Debug build.
Two loose ends in the docking code. (1) Floating panels have border style 5 (a tool window); JVCL keeps it in a
0..1 type, so storing it needed range checking switched off (the `{$R-}` block in `CE_DockInfo.pas`, added
2026-10-22 after an `ERangeError` at startup). Fix: `TCEDockInfoZone` keeps the value in a full-range property and
re-implements the two methods that copy a zone to and from a form; the `{$R-}` block is gone and `layout.xml` is
unchanged (values still 0 and 5). (2) JVCL's un-auto-hide routine calls the base show routine directly, so it
skipped the dock-chain guard against the endless loop; `TJvDockVSNetStyleTBX.DoUnAutoHideDockForm` now runs it.
It had been deferred on 2026-10-27 ("take it up when a user reports a layout hang"); Derell took it up on
2026-11-11 so a first-time user never meets a freeze. The note that only top-level floating hosts are created in
advance was left as it is: no failure was found.

### CA-079 [feature] Sessions > Open in New Window
Opened 2026-11-10, closed 2026-11-11 (1.04). Done; Derell tested it and uses it.
With several windows the usual routine was "new window, then load a session". The Sessions menu now has an
"Open in New Window" sub-menu that lists the saved sessions; a click starts another copy of the program
with the switch `/session:<name>` (also usable from a shortcut), which loads that session at startup
instead of the On Startup choice. Disabled while Single Instance Only is on. A session that is already
active in another window is simply opened again (the later save wins). Known limit: a session name that
contains a double quote cannot be passed this way.

### CA-051 (2nd use) [feature] Text editor: Alt-drag column selection
Opened 2026-10-27 (split out of the old CA-016), closed 2026-11-11. Dropped.
Not re-checked since the SynEdit swap; `eoAltSetsColumnMode` was missing from the editor's `Options`. Derell
(2026-11-11): it is one of hundreds of programmer-editor features the built-in text editor lacks, and the
editor stays frozen, so the ticket was removed.

### CA-023 [feature] Move to a free toolchain (Lazarus / Free Pascal)
Opened before 2026-10-23 (carried over from the old handoff list), closed 2026-11-11. Dropped.
A Lazarus port was studied on 2026-11-04 and parked. Derell (2026-11-11): will not be implemented, due to
library conflicts (SpTBXLib with Toolbar2000, the Mustangpeak shell tools and EasyListview, and JVCL
docking have no Lazarus versions).

### CA-021 [feature] Win64 build
Opened before 2026-10-23 (carried over from the old handoff list), closed 2026-11-11. Dropped.
Derell (2026-11-11): will not be implemented, due to library conflicts. The ticket never said more than its
title. Reopened as the deferred CA-127 on 2026-12-03 after a user asked for it; that ticket lists the
obstacles.

### CA-016 [feature] Text editor: highlighter color settings
Opened before 2026-10-27 (once part of a four-item "Text editor" ticket), closed 2026-11-11. Dropped.
There is no page for editing highlighter colors; the highlighters use the SynEdit default colors. Deferred on
2026-10-27 when Derell froze the built-in text editor, and removed on 2026-11-11 together with CA-051.

### CA-080 [task] File > Exit All
Opened 2026-11-10, closed 2026-11-11 (1.04). Done; Derell tested it with several windows. The tray
case (windows hidden in the tray) was not tested and became CA-081.
Each window is its own program, so closing one never closed the others. Derell checked
CubicExplorer first: its Close button also closed only that window. Decision: the Close button stays
as it is, and File > Exit All (after Exit, disabled while Single Instance Only is on) sends WM_CLOSE to
every other window, waits for them, then closes the window it was used in. Each window saves its own
session and History as usual.

### CA-078 [task] No renaming of a session that is active in a window
Opened 2026-11-10, closed 2026-11-11 (1.04). Done; Derell tested it.
Renaming a session in one window left another window that had it active showing both the old and the
new name (a window never refreshes its active session, and a rename looks like one session gone and
one new). Ideas weighed: match a rename by identical tabs, or a hidden id on each session (Derell dislikes
hidden flags). His idea was chosen: Manage Sessions greys the Name field of any session that is active in
a window and shows a note under the check box. Each window publishes its active session name as a window
property, so this works across windows with nothing stored on disk. Delete is not locked.

### CA-077 [task] A new window opens offset from the first
Opened 2026-11-10, closed 2026-11-11 (1.04). Done; Derell tested it: works well enough.
A new window opened exactly on top of the one that was open, which was disconcerting. It now opens one
title bar height down and to the right of the topmost other window (its real position, not the saved one).
Derell would like the offset a little larger; he called it sufficient and did not ask for a change.

### CA-076 [task] Session name in the window title
Opened 2026-11-10, closed 2026-11-11 (1.04). Done; Derell tested it.
The title reads "<session name> - CubicAdventurer vX.YY" while a saved session is active, also with one
window. A plain hyphen, never an em dash; not used when Show Path in Title bar is on. Known and accepted:
that option is stored per window and Options changes are not passed to other windows, so it affects only
the window where it was changed.

### CA-075 [task] History at exit and its new caption
Opened 2026-11-10, closed 2026-11-11 (1.04). Done; Derell tested it.
History items now read "Tabs saved at <date time>" (they were "Session at ..."). No exit History item is
written when the plain tab set is unchanged since it was loaded.

### CA-074 [task] Sessions kept when several windows save
Opened 2026-11-10, closed 2026-11-11 (1.04). Done; Derell tested it in several rounds.
Each window used to rewrite the whole sessions.xml, so the last window closed won everything. Windows now
merge what is on disk into their own copy before every change and at exit. Three bugs turned up in his
testing and were fixed on the way: the XML library has no ImportNode (EDOMNotSupported), a refreshed
session wrote into its destroyed old node (access violation), and a loop deleting old "last time"
History items counted upward (list index out of bounds). Limit: two windows changing the same session,
the later save wins.

## 2026-11-09

### CA-073 [bug] File check boxes and Group By headers ignored the theme
Opened 2026-11-09, closed 2026-11-09 (1.04). Fixed; Derell built it and confirmed it in a dark theme.
Reported by sl23: with Advanced > FileView > CheckBoxSelection on, the check boxes were plain white
Windows boxes, while CubicExplorer drew them in the theme colors. Cause: the installed EasyListview
draws themed controls only when compiled with its `SpTBX` switch, which is off (and that code calls an
older SpTBXLib routine, so the switch cannot just be turned on). Fix in `CE_FileViewColors.pas`: the item
view classes draw the check box with SpTBXLib's own routine, and a new group view class (`TCEViewGroup`,
via `DoGroupCustomView`) does the same for the Group By headers, plus the plus/minus box (drawn like the
Folders tree draws its boxes) and the caption.
Wrong turns: the caption first took the theme's list item text color, which is dark on Derell's list
background; it now uses the Display > Font color, the one file names use. CubicExplorer had the same
unreadable caption, so that part is new behavior, not a restore. Checked and left alone: grid lines
(already follow the theme), selection (the gray fill when the list loses focus is the library's own
inactive-selection color), hover (off in CA; the pop-up is the info tip) and Tiles view (text uses the
file extension colors the user sets). Group By is only really useful in Details view.

### CA-072 [task] Plugins page removed
Opened 2026-11-09, closed 2026-11-09 (1.03). Done; Derell built it and confirmed Options opens and
nothing mentions plugins.
Requested by sl23 and agreed by Derell. The Options Plugins page, the plugin engine, its two forms and
the sample plugin (`Source/Plugins`) were deleted because nothing used them. Last commit before the
removal: eb5d8b3.

### CA-071 [task] Help > Download Latest Version
Opened 2026-11-09, closed 2026-11-09 (1.03). Done; confirmed by Derell.
Replaces sl23's Updater idea: the menu item opens the Releases "latest" page in the browser.

### CA-069 [task] Single Instance Only and File > New Window
Opened 2026-11-09, closed 2026-11-09 (1.03). Done; confirmed by Derell.
Requested by sl23. Restored the Single Instance Only check box (Options > General, on by default) and
File > New Window above Exit, greyed out while single instance is on. Windows share one set of settings
files, so Options changes made with several windows open can be lost; the Tips guide warns about it
and Derell chose a plain "do not" warning rather than disabling Options in other windows.

## 2026-11-08

### CA-068 [task] Check the automatic theme preview pictures
Opened 2026-11-08, closed 2026-11-08 (1.02). Done; Derell tried it in the installed program and
called it done.
Idea from Derell the morning after the preview feature shipped: the SkinPreview generator is short,
so build it into the program, so a user who adds a skin file never has to make its picture. New unit
CE_SkinPreview.pas (shared with tools/SkinPreview); when Options > Display is built or reopened and a
theme has a skin file but no .png, a window explains what is going on, shows the sample window beside
it, applies each theme in turn, saves the picture and restores the current theme; Cancel becomes
Okay when done. Wrong turn: the window's labels and height were fixed pixel sizes, so a large
Windows message font clipped the text (fixed by laying the controls out from the measured text).
Known and accepted: the whole program shows each theme for a moment while its picture is made; rare
in practice, so left as it is (a button per picture was kept in mind as a fallback). Window text is
English only.

## 2026-11-07

### CA-005a [task] Spread the word further
Opened 2026-10-24, closed 2026-11-07 (1.01). Closed with no further action.
Wrap-up of the announcement effort. Done: r/Delphi, r/pascal and r/TrueOpenSource (a few other
groups refused the post); AlternativeTo (listed after the paid fast track; a request to link it to
CubicExplorer as its port is pending); his own Scoop bucket; portablefreeware.com, which gave the only
concrete response so far (user sl23, whose skins are now shipped). Blocked or not worth it: Hacker News
(new account, Show HN restricted), Neowin (permanently banned, no reason given), Softpedia (AI
involvement), SoftTonic (needs code signing), MajorGeeks (still in their queue). Considered and
dropped on 2026-11-07: winget (his earlier submission of another program sat in the queue for weeks
and was rejected over a changed version requirement), awesome lists (judged no longer useful). Not done,
optional: GitHub repository topics (delphi, object-pascal, file-manager, windows, cubicexplorer) and a
Website link to the Releases page, about two minutes in the repo's About box. Chocolatey was mentioned
and not pursued.

### CA-067 [task] Make preview pictures for the shipped themes
Opened 2026-11-07, closed 2026-11-07 (1.01). Done.
`tools/SkinPreview/SkinPreview.dpr` applies each skin to a sample window and saves `<skin>.png` next to
it (client area only, existing pictures kept, `/force` replaces them). Wrong turns: `CAPTUREBLT` is not
declared in Delphi's Windows unit; the tab strip at a fixed top covered the second toolbar row (now
aligned); the first pictures included the outer frame and, with WindowBlinds running, its colors on
the controls, so they were regenerated under a stock Windows theme. `/export` writes a `.skn` for the
13 skins that are built into SpTBXLib and CA (Aluminum, Athen, Dream, Eos, Human, Leopard, Xito, the
Office skins, Chrome), which have no file; the program keeps using its built-in copy. Default has no
picture. The pictures were committed with the skins.

### CA-066 [task] Check the theme preview on Options > Display
Opened 2026-11-07, closed 2026-11-07 (1.01). Done; confirmed by Derell in the installed program.
Options > Display shows `<skin file>.png` to the right of the Theme box and updates as the selection
changes, including when arrowing through the open list (the theme applies only at OK or Apply). The
skin name is not the file name, so `Main.pas` remembers which file each skin came from. Wrong turn:
the page was clipped at 441 pixels by the width cap every Options page inherits, although the dialog's
page area is 521 wide; the Display page now lifts the cap. The Restore Default Layout button was
narrowed to the Theme box's width.

## 2026-11-04

### CA-058 (2nd use) [bug] File view sometimes misses added or renamed files
Opened 2026-10-30 (formerly CA-011), closed 2026-11-04 (1.00). Fixed 2026-10-30 (0.99); confirmed by
Derell on 2026-11-04 after several days of heavy downloading: the view updated every time, whether or
not Downloads was the folder being viewed.
Symptom: a folder view, mostly the Downloads tab, stopped showing new or renamed files until F5, while
Windows Explorer always updated. Chromium-based browsers download as `.tmp`, rename to `.crdownload`, then
to the final name; CubicAdventurer kept showing the temporary name.
Cause, found with trace builds, DbgView logs and probe files written from a console: in the Mustangpeak
library's `RebuildWatchNotify` (`VirtualShellNotifier.pas`) the array that maps watch slots to views was
written but never cleared, so stale entries survived every rebuild. The Workspace panel (closed, and never
opened by Derell) built a file view at startup that registered a folder watch; it took a slot about two
seconds after launch, every later tab's slot shifted, and change signals went to the wrong view.
Fix: the array is cleared on each rebuild (a vendored copy of upstream `VirtualShellNotifier.pas` with one
marked change), and the Workspace panel's view only watches while the panel is shown. Verified in logs.
The trace builds are in git history (commits 98703df to abc896b) if it ever returns. See also CA-011.

## 2026-11-01

### CA-065 [bug] Folders panel used a different font from the file list
Opened 2026-11-01, closed 2026-11-01 (1.00). Fixed.
Reported from Derell's Windows 11 laptop: the Folders panel showed Segoe UI beside a Caligula file list.
CA-059 had made the tree follow only the file list's font size; the face still came from the Windows icon
font, which on Derell's desktop is also Caligula, so the bug could not show there. The tree now takes face,
character set and size from the file list. Confirmed on the laptop the same day.

## 2026-10-30

### CA-064 [task] Options dialog slow to open
Opened 2026-10-30, closed 2026-10-30 (0.99). Fixed, confirmed by Derell.
Opening Options took about 5 seconds. Timing builds showed the Display > Fileview page alone cost about
2.7 seconds on first open (seven color-box handle creations were about 1 second of that); every other page
was under 130 ms. Pages are now built the first time they are selected, and the dialog is hidden instead of
freed, so a reopen takes under 0.1 second. Deferring the color-box handles to save another second was
offered and declined.

### CA-063 Window position and size saved after a move or resize
Opened 2026-10-30, closed 2026-10-30 (0.99). Done, confirmed by Derell.
Before, the window position was saved only at a normal exit. It is now saved a second after a move,
resize, maximize or restore. Tested with `make stop`.

### CA-062 Options OK and Apply save `settings.xml` at once
Opened 2026-10-30, closed 2026-10-30 (0.99). Done, confirmed by Derell.
Changes made in Options were lost if the program was killed before a normal exit. OK and Apply now write
`settings.xml` immediately. Tabs, panel layout and toolbars are still saved only at exit (Derell decided
that is fine).

### CA-061 Title bar shows the program name and version
Opened 2026-10-30, closed 2026-10-30 (0.99). Done, confirmed by Derell.
With "Show Path in Title bar" off, the title bar and taskbar button read `CubicAdventurer v<version>`
(the version of the running exe). Other user-facing "CubicExplorer" strings were renamed at the same time
(startup text, tray tooltip); credits to the original author stay.

### CA-060 Folders tree top-level labels ignored the Folder text color
Opened 2026-10-30, closed 2026-10-30 (0.99). Fixed, confirmed by Derell.
Desktop, This PC, Network and the drives stayed dark on a dark background. The first attempt fixed the
labels that are not real directories (This PC, Network, ...) but not the Desktop root and the drives; the
second attempt applies the Folder text color to every node in the tree.

### CA-059 (2nd use) [task] Folders tree font size
Opened 2026-10-30, closed 2026-10-30 (0.99). Done, confirmed by Derell.
Folder names in the Folders panel now use the file list's font size, and the row height follows the font,
so descenders (g, j, p, y) are no longer cut off by the next row. Only the size was shared; the font face
was fixed later under CA-065.

## 2026-10-27

### CA-057 (2nd use) [task] Stale `Components\fcl-xml` on Derell's disk
Opened 2026-10-27, closed 2026-10-27 (0.98). Closed.
The ticket meant an untracked old copy in a repo-root `Components` folder on Derell's disk. Its wording was
unclear, and Derell deleted the live `Source/Components/fcl-xml` instead (commit 3980de6). It is the XML
library the program uses for settings and sessions; it was restored (commit 5f45e3d) before he built.
Lesson: give the full path from the repo root, and grep for the units a folder provides before calling it dead.

### CA-056 (2nd use) [task] Review `BuildCE/`
Opened 2026-10-27, closed 2026-10-27 (0.98). Done: the folder was deleted.
It held the original author's SVN snapshot scripts, NSIS installer scripts (replaced by Inno Setup) and
about 8 MB of dxgettext tools. A note in CA-020 says to fetch dxgettext again when language support is taken
up. The last commit that still has the folder is bf3816f.

### CA-055 (3rd use) [bug] Toolbar button for a missing action
Opened 2026-10-27, closed 2026-10-27 (0.98). Dropped.
Found while reviewing the settings loaders (CA-030): a `layout.xml` from another version could leave an
empty toolbar button. Never reproduced; Derell does not care about it.

### CA-054 (4th use) [bug] Tray icon options hid the window with no way back
Opened 2026-10-27, closed 2026-10-27 (0.98). Fixed, confirmed by Derell.
Derell tried the tray icon options for the first time: Minimize to tray, Close to tray and Start minimized
to tray made the window disappear for good. Cause (deduced from the JVCL source): JVCL's
`HideApplication` / `ShowApplication` do not work with `Application.MainFormOnTaskbar`, which had been
switched on the day before. Hiding and restoring is now plain Win32 in `Main.pas`. The tray menu was
simplified at Derell's suggestion to "Show main window" and Exit (the odd bookmarks list is gone).

### CA-053 (5th use) [task] Toolbar combo box SkinType (cosmetic)
Opened 2026-10-27, closed 2026-10-27 (0.98). Dropped.
Made from a `TODO` comment (`TSpTBXComboBox` no longer has `SkinType`). Derell could not see any symptom,
so the ticket was deleted and the TODO stays in the code. Lesson: do not file a bug from a TODO comment alone.

### CA-052 (3rd use) [bug] Tab strip gap
Opened 2026-10-27, closed 2026-10-27 (0.98). Dropped.
Also made from a `TODO` comment. Derell explained that the gap between tabs is simply how the active theme
draws them, and that nobody had reported a problem.

### CA-042 [task] Housekeeping, then ".gitattributes / line endings: decision"
Opened 2026-10-23, closed 2026-10-27 (0.98). Done, with one decision.
It started as a bundle of clean-ups. Done: the dead vendored Mustangpeak copies and the `Options.inc` stubs
removed (the parent of commit 6b4cd44 still has them), and the unused Default File Manager registry code and
Single Instance setting removed. The stale `fcl-xml` item became CA-057. The old item about removing
`OutputDebugString` lines from `CE_DockInfo.pas` / `CE_Layout.pas` was not recorded as done (two such calls
remain in `CE_DockInfo.pas`). Line endings: the repo has mixed
CRLF and LF, some inside one file. Derell decided to leave them alone ("many of the worst evils in the
world have come from trying to normalize line endings").

### CA-041 [task] Vendor the hand-installed libraries into the repo
Opened 2026-10-23, closed 2026-10-27 (0.98). Dropped by Derell's decision.
Vendoring would not remove the need to install the design packages, so it gains little. Toolbar2000's
license also forbids redistributing modified copies, and SpTBXLib needs a patched Toolbar2000. Library
versions and install steps stay in `Build_instructions.md`. The one exception is a single patched Mustangpeak
file added later for CA-058.

### CA-040 [task] Retire old packages
Opened 2026-10-23, closed 2026-10-27 (0.98). Done.
Removed `CEToolbar.dpk`, `CE_Actions.dpk` and their files, and the old `TNT` and `PngComponents` copies.
`CE_Design.dpk` stays (design-time only; it lets the IDE open the forms).

### CA-031 [task] Settings save check after the UTF-8 changes
Opened 2026-10-23, closed 2026-10-27 (0.98). Done.
Originally "non-ASCII test of the UTF-8 changes". Ten generated test files (ASCII, UTF-8 with and without a
byte-order mark, UTF-16 both orders, Windows-1252, multi-byte characters straddling byte 1024, an empty
file) all previewed correctly in Quick View, and settings still saved. Testing the PO editor moved to CA-020.

### CA-030 [task] Settings loaders and old files
Opened 2026-10-23, closed 2026-10-27 (0.98). Done.
Checked that every loader (settings, sessions, hotkeys, bookmarks, `layout.xml`, `perfolder.dat`) ignores
unknown keys and defaults missing ones. It became a standing rule. The one gap found became CA-055 (3rd use).

**CA-016 split (2026-10-27).** The ticket "Text editor" bundled four unrelated items. At Derell's request
it was split: highlighter color settings stayed CA-016, Alt-drag column selection became CA-051 (2nd use),
the tab strip gap CA-052 (3rd use) and the combo box SkinType CA-053 (5th use). The same day Derell froze
the built-in text editor: it stays basic, programmers have their own editors, and drag and drop from the
List view works. CA-016 and CA-051 are in "Deferred" in `ISSUES.md`.

## 2026-10-26

### CA-054 (3rd use) [task] Check the Options and Customize clean-up
Opened 2026-10-26, closed 2026-10-26 (0.98). Done.
A checklist for the Hotkeys, Customize > Buttons, General and Tips and Tricks changes of that day. All checked.

### CA-018 [bug] Options > Hotkeys page clean-up
Opened 2026-10-23, closed 2026-10-26 (0.98). Done.
The list showed dead actions, the same icon on many rows, and truncated names. Icons removed, the dialog
made 80 px wider, the Name column widened, the "Swith to Previous Tab" typo fixed (also in the Locale
files), non-command entries hidden, Archiver and the Global child page deleted, Restore Default Layout moved
to the View menu. Customize > Buttons got one icon per row and a clearer hint.

### CA-055 (2nd use) [bug] Default File Manager entry still said CubicExplorer
Opened 2026-10-26, closed 2026-10-26 (0.98). Resolved by removal.
The Register / Unregister buttons (Options > General) wrote a `Folder\shell\cubicexplorer` registry key
and were untested on current Windows. The buttons were removed that day, together with the Single Instance
option and File > New Window (only one window runs; a second start brings it forward). The registry code
behind them was removed on 2026-10-27 under CA-042.

### CA-053 (3rd and 4th use) [task] Installer: Start Menu entries for the guide
Opened 2026-10-26, closed 2026-10-26 (0.98). Done.
First a "Bookmarks and Sessions Guide" Start Menu entry, then Readme, Changelog and the guide became
`.url` shortcuts to their GitHub pages, because Windows opens `.md` files in Notepad. The installer script
was untested when the item closed; the Start Menu links were checked again under CA-054 (3rd use). The guide
link was later replaced by a "Tips and Tricks" link (see CA-052, 1st use).

### CA-054 (2nd use) [task] Selected folders keep the Folder text color
Opened 2026-10-26, closed 2026-10-26 (0.98). Fixed, confirmed by Derell.
Selected folders turned black instead of keeping the Folder text color, unlike files with extension colors.

### CA-053 (2nd use) [feature] Folders tree uses the file view's colors
Opened 2026-10-26, closed 2026-10-26 (0.98). Done, confirmed by Derell.
The Folders tree now uses the file view's background color, Folder text color, System / Read-only / Hidden
backgrounds and the glyph fallback font; expand and collapse signs stay visible on a dark background. Derell
decided on no separate setting for the tree.

### CA-052 (1st and 2nd use) [feature] Make Bookmarks easier to discover
Opened 2026-10-24, closed 2026-10-26 (0.98). Done.
Derell's own experience: he went years without finding Bookmarks. Decision: no usage hints in `README.md`;
write a short new-user document linked from the Start Menu. It became `Documents/Tips_and_Tricks.md`
(expanded on 2026-10-27 with address bar modes, tab options, file list colors, File Search, the tray icon,
settings folders and command-line switches). Closed when the Start Menu entry was added, untested at the time.

### CA-015 [bug] Folder text color not applied to selected items, other panels lack colors and fallback font
Opened 2026-10-23, closed 2026-10-26 (0.98). Closed with no code change; the open parts moved on.
The Folders tree work became CA-053 (2nd use) and the selected-folder color became CA-054 (2nd use); both
were done the same day. The worry that emoji names would show as boxes was tested on 2026-10-26 and they
display correctly in the file view.

### CA-014 [bug] `layout.xml` holds about 2000 blank lines
Opened 2026-10-23, closed 2026-10-26 (0.98). Fixed, confirmed by Derell.
Stray indentation-only text nodes in the FileView toolbar section were harmless but ugly. They are now
stripped when the file is loaded, so the saved file is clean.

### CA-012 [bug] Docking a floating panel back only works at the window edge
Opened 2026-10-23, closed 2026-10-26 (0.98). Closed with no action.
An override that docks when the panel's border touches an empty window edge was tried and reverted. The
program behaves like the original CubicExplorer here (JVCL drop-zone logic), so it was left alone.

### CA-011 [bug] File view does not auto-update when files are added
Opened 2026-10-23, closed 2026-10-26 (0.98). Closed as "Zen browser specific". **That conclusion was
wrong; see CA-058 (2nd use), 2026-10-30.**
Downloads appeared only after F5. The first suspicion, a drive-type test in `SetNotifyFolder`, was not it:
the watch was set for Downloads. A per-view directory watch fixed it but was reverted for side-effect risk.
Files made with `copy` or `ren`, and Firefox downloads, showed up at once, while downloads from Claude
chat pages in the Zen browser arrived late, so it was filed as Zen-only. Helium and Waterfox showed the same
on 2026-10-30 and the ticket was reopened as CA-058.

## 2026-10-25

### CA-059 (1st use) [task] Address bar folder suggestions
Opened 2026-10-25, closed 2026-10-25 (0.98). Done, confirmed by Derell.
The address bar text box is now a single-line edit with the Windows AutoComplete drop-down (folders only).
Typing, Enter and Esc work; the Ctrl+A check was waived; the breadcrumb toggle was checked last.

### CA-058 (1st use) [task] Test Open All in Tabs after the launch-file items were removed
Opened 2026-10-25, closed 2026-10-25 (0.98). Done, confirmed by Derell.
Derell found no use for "And Launch Files" and "Launch Files Only" under Bookmarks > Open All in Tabs, and
did not want to design tests for them, so both were removed. The plain "Open All in Tabs" item stays. A
separator before it was also removed because it looked noisy.

### CA-057 (1st use) [feature] A first-class "default" session
Opened 2026-10-25, closed 2026-10-25. Dropped by Derell's decision.
The idea: make the plain tab set a real, always-present session. Not wanted; do not propose again.

### CA-056 (1st use) [feature] Merge the Save Session and Manage Sessions dialogs
Opened 2026-10-25, closed 2026-10-25. Dropped by Derell's decision.
The two dialogs overlap, but merging them is a form redesign that would need checking on screen. Not wanted;
do not propose again.

### CA-055 (1st use) [bug] "Save settings automatically" did not do what it said
Opened 2026-10-25, closed 2026-10-25 (0.98). Fixed, tested by Derell.
The per-session flag was honored only at exit or when switching sessions. Now, while a session with the
flag is active, tab changes are written to `sessions.xml` within a few seconds (a 3 second timer). The check
box caption now says "Save changes to this session automatically" and is also in the Save Session dialog.

### CA-054 (1st use) [bug] Saved sessions were gone after restarting the program
Opened 2026-10-25, closed 2026-10-25 (0.98). Fixed; the original cause was never confirmed.
Sessions worked until the program was closed and reopened. Save only changed memory and `sessions.xml` was
written once at shutdown. Save now writes the file at once and makes the saved session the active one. A
DbgView log showed sessions surviving restarts. The 0.98 session rules (History for plain tab sets only,
Continue from last time returns to the active session) were settled the same day.

### CA-053 (1st use) [feature] "New Session" menu item
Opened 2026-10-25, closed 2026-10-25 (0.98). Done, tested by Derell.
Sessions > New Session closes all tabs (after a History snapshot) and opens one tab at This PC.

### CA-051 (1st use) [feature] "Add to Bookmarks" in the file view's right-click menu
Opened 2026-10-24, closed 2026-10-25 (0.98). Partly done; the rest was dropped, reason not recorded.
Without the Bookmarks panel open, a new user would never find how to add a bookmark. Done on 2026-10-24: the
Bookmarks menu starts with "Bookmark current folder". The right-click entry (it would mean hooking the
standard Explorer shell menu) was removed from the list on 2026-10-25 with no reason written down.

### CA-050 [feature] Background color for selected extensions
Opened 2026-10-23, closed 2026-10-25 (0.98). Done, tested by Derell in all views.
Wanted for files that should stand out (mainly `.bak`), as in Derell's `ndir32` directory lister. Each entry
in the extension color list got "Enable background color" and a second color box, stored as optional extra
fields so old `settings.xml` files still load. Attribute backgrounds win over extension backgrounds (Derell's
decision: an attribute must never be concealed).

### CA-043 [task] `command-line-build.md` is obsolete
Opened 2026-10-23, closed 2026-10-25 (0.98). Retired.
Delphi Community Edition cannot compile from the command line. Derell removed the item himself ("remove
issue from list"); the document is no longer among the project documents.

### CA-010 [feature] Attribute backgrounds in Tile and Thumbnail views
Opened 2026-10-23, closed 2026-10-25 (0.98). Done, tested by Derell in all views.
The System / Read-only / Hidden / Combined backgrounds showed only in Report, List and SmallIcon views. Added
Icon, Thumbnail and Tile view items. Filmstrip behaves like the original CubicExplorer and is accepted.

## 2026-10-24

### CA-032 (2nd use) [task] Follow-ups to the third-party notices
Opened 2026-10-24, closed 2026-10-24 (0.98). Done.
The notices now describe where `VirtualThumbnails` and `FindFileW` came from, and the unused vendored
`TB2Item.pas` was deleted (Toolbar2000 forbids redistributing modified copies).

### CA-008 [feature] Re-arrange bookmarks by dragging in the Bookmarks panel
Opened 2026-10-24, closed 2026-10-24 (0.97). Done, confirmed by Derell.
Found while testing Bookmarks (CA-006). It took seven rounds: a crash walking past the tree's root node,
a missing drop indicator and drop zones, and the real obstacle, that Virtual Treeview 8 never delivers a
Delphi (VCL) drop for internal drags. Switching the tree to an OLE drag fixed it. Along the way, opening a
bookmark no longer replaces the active tab, a folder tab can be dragged onto the panel to bookmark its
folder, and the Single click mode and Open in new tab by default options were removed.

### CA-007 (2nd use) [bug] Bookmarks panel entries show two icons
Opened 2026-10-24, closed 2026-10-24 (0.97). Fixed, confirmed by Derell.
Virtual Treeview 8 also asks for the state image, so the same icon was drawn twice. The tree now returns no
image for that request.

### CA-006 [task] Test Bookmarks and Sessions
Opened 2026-10-23, closed 2026-10-24 (0.97). Done.
The only thing the first release waited for. Derell's test notes produced CA-007 (2nd use), CA-008, CA-051
(1st use) and CA-052 (1st use).

### CA-005 [task] Announce on the old CubicExplorer forum threads
Opened 2026-10-23, closed 2026-10-24 (0.97). Done.
The first announcement reached fewer places than hoped, which became CA-005a (still open).

### CA-004 [task] Discussion page
Opened 2026-10-23, closed 2026-10-24 (0.97). Done.
GitHub Discussions was chosen and linked from `README.md` before anyone was told about the program.

### CA-003 [task] `make release` for the first version
Opened 2026-10-23, closed 2026-10-24 (0.97). Done.
Version 0.97, dated 2026-10-24, "Initial release (beta)", the first CubicAdventurer release. The item was
removed as done on 2026-10-23, restored the same day because the release had not happened, and closed on
2026-10-24.

### CA-002 [task] THIRD-PARTY-NOTICES.txt
Opened 2026-10-23, closed 2026-10-24 (0.97). Done.
Authors, sources and licenses of the libraries, with the Toolbar2000, PngComponents and Free Pascal linking
exception texts verbatim. It was first installed with a Start Menu entry. On 2026-10-25 Derell decided
developer-only documents stay out of the installer, so it lives in the repo root and is not installed.

## 2026-10-23

### CA-032 (1st use) [task] Options > Tabs "Fit tabs to labels"
Opened 2026-10-23, closed 2026-10-23 (0.97). Fixed, verified.
The "Auto fit tabs" check box worked backwards. It is now "Fit tabs to labels" and checked by default.

### CA-013 [bug] Quickview does not remember its file
Opened 2026-10-23, closed 2026-10-23 (0.97). Closed as by design.
The original CubicExplorer stores no last file either.

### CA-007 (1st use) [task] Wrap up `README.md`
Opened 2026-10-23, closed 2026-10-23 (0.97). Done.
The discussion-page link waited on CA-004.

### CA-001 [task] Installer extras
Opened 2026-10-23, closed 2026-10-23 (0.97). Closed as done.
The ticket asked for the README and other wanted files in the installer and Start Menu, a hand run of the
setup wizard, and a first run from a folder with no XML files and no `settings.path`.
