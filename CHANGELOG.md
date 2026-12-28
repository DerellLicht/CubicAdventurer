# CubicAdventurer Changelog

## [1.20] - 2026-12-28
- Fixed: added columns and column widths in Details view are now remembered after a restart
- Fixed: Details view columns are no longer reset after switching to another view style and back

## [1.19] - 2026-12-25
- Updated `README.md` to disclose that the project is no longer under active development.
- Fixed: with "Use per folder settings" on, a restored session window could open its tabs in Large Icons view
- The box for renaming a file now uses the "Selected folder and file background" color, so the name stays readable
- The "Paint It Black" theme is now named "Purple Rain"; if you use it, select it again on Options > Display

## [1.18] - 2026-12-23
- Now 64-bit only; 1.17 is the last 32-bit version
- Tips and Tricks: explains the `settings.path` file

## [1.17] - 2026-12-21
- Fixed #45: a warning to restart the program when display scaling changes
- Fixed #38: Extend status bar sizes to TB and PB
- Fixed #37: Default new text files to UTF-8
- Fixed #36: Normalise line endings and force CRLF checkout
- Fixed #42: Fix high-DPI scaling in the Language Editor

## [1.16] - 2026-12-20
- Fix Issue #34 - crash when opening program at 250% 

## [1.15] - 2026-12-18
- Fixed: +/- signs in Folder tree lines, now gets consistent color
- update skins with complete fill colors

## [1.14] - 2026-12-17
- Apply theme colors to controls in Options dialog pages
- merged the new integrated libraries and BUILDING.md
- Folders tree: folders with no subfolders no longer show a + box

## [1.13] - 2026-12-10
- merged PR15 - Update default font
- Added: Help > Project page opens the project's GitHub page (the About dialog still shows the link)
- Fixed: Options menu restores a minimized dialog; the dialog does not follow the main window's restore after a shake, left alone
- Fixed (GitHub #19): with display scaling above 100%, the address bar path (breadcrumbs off) was too large or cut off, and the address bar too tall
- Fixed: icons in Details, List and Small Icons views touched each other; rows are now spaced like the Folders panel
- Fixed: Setup now remembers whether "Launch CubicAdventurer" was checked

## [1.12] - 2026-12-04
- Fixed (GitHub #8): a keyboard shortcut pressed right after the selection changed (for example Delete on a file that had just been dropped) could be ignored
- Changed: tabs now show on multiple rows by default (Options > Tabs); a saved setting is kept

## [1.11] - 2026-12-04
- Fixed (GitHub #8): dragging files out of a zip no longer offers to make a shortcut, which zip contents do not support
- Fixed (GitHub #8): moving files out of a zip by drag and drop now removes them from the zip
- Fixed (GitHub #8): possible fixes for dropping files from programs that copy in the background, and for Delete sometimes being ignored afterward (to be confirmed)
- Fixed: copying a file out of a zip could fail with "not found" after other files had been moved out of it

## [1.10] - 2026-12-03
- Added: a theme (skin) can supply the file list colors, and Options > Display > File View > Display has "Use colors from theme" to turn that off
- Added: Sessions Groups which manage multiple sessions as one set, closing and opening together
- Re-factored Tab controls and options to be in one window, and function consistently
- Changed: Sessions > History is now Unsaved Tab History, and the Sessions menu entries show tooltips
- Added: Documents/Keyboard.md lists the default keyboard shortcuts, with a Keyboard Shortcuts link in the Start Menu; Tips and Tricks has a short Keys worth knowing section
- Added: about 65 extra themes converted from 3D Color Changer schemes, as a separate download (Skins_3dc.zip on the release page)
- Fixed: with Use per folder settings cleared, changing the view style in one tab now changes it in every tab
- Changed: one zip option, Options > Display > Folders > Show zip files as folders; clicking a zip in the Folders panel shows its contents, and double-clicking one in the file list opens its program

## [1.09] - 2026-12-01
- Added: Options > Tabs can show tabs on multiple rows
- Fixed: closing a tab with its close button could also click what moved under the pointer, such as Add Tab
- Added: Sessions > Append to Current Session adds a saved session's tabs to the open ones
- Changed: Save Session Changes Automatically is now one setting in the Sessions menu, not one per session

## [1.08] - 2026-11-29
- Fixed: with display scaling above 100%, a too-large font in the file list and file names cut off in List view
- Fixed: a bookmark to a folder that does not exist now opens a tab on Desktop
- Fixed: CA could hang at startup with the Bookmarks panel open
- Fixed: with display scaling at 150%, two Bookmarks menu entries were cut off
- Added: resting the mouse on a bookmark in a bookmarks menu or the Bookmarks panel shows its full path
- Changed: faster startup, especially with several tabs

## [1.07] - 2026-11-28
- Added: Tools > Translate CubicAdventurer (the language file editor) is back; it remembers its window size and column width
- Added: the status bar shows the language in use
- Added: Options > Hotkeys can show a chart of free key combinations
- Added: in File Search, an Exclude mask ending in \ (such as .git\) skips folders with that name

## [1.06] - 2026-11-27
- Fixed: File Search functionality (GitHub #3)
- Fixed: the column settings window (right-click a column header > More...)
- Fixed: non-English text was garbled after restarting CA

## [1.05] - 2026-11-26
- Fixed: the right-click menu on an empty part of the file list did not include the Windows add-ons for folders, such as the New submenu
- Added: before applying a new name, CA checks that the item being renamed is still there; if not, nothing is renamed and a message says so
- Fixed: when file types changed (for example while a program was being installed) during a rename, the typed name could be applied to a different file or folder, or the program could crash. The refresh now waits until the rename is finished; Refresh (F5) waits the same way by doing nothing during a rename

## [1.04] - 2026-11-11
- Added: the window title starts with the name of the active session (for example "Entertain Me - CubicAdventurer v1.04"), so several windows can be told apart in the taskbar
- Changed: with several windows open, saving a session in one window no longer discards sessions or History saved by another; sessions and History are merged before they are written
- Added: File > Exit All closes every open window (available when Single Instance Only is off); the Close button of a window still closes only that window
- Changed: a new window opens 150 pixels to the right of the window already open and one title bar higher, so all the title bars stay readable (instead of exactly on top of it)
- Changed: Manage Sessions no longer lets you rename a session that is active in any open window (this one or another), with a note saying why
- Changed: History no longer gets an entry at exit when the tabs are as they were when loaded, and its items are now listed as "Tabs saved at" instead of "Session at"
- Added: Sessions > Open in New Window starts another window with the chosen saved session loaded (available when Single Instance Only is off); a shortcut can do the same with the switch /session:name
- Fixed: showing a panel that was auto-hidden now runs the same safety check as other ways of showing a panel, so a damaged panel layout cannot freeze the program there
- Fixed: the check boxes shown by Advanced > FileView > CheckBoxSelection now use the colors of the selected theme, and so do the check box, caption and plus/minus box of the group headers shown by Group By
- Changed: the tray icon tip shows the window title (with the session name) unless Show Path in Title bar is on; the tray menu item is now "Show main window" or "Hide main window" and works like a left click on the icon

## [1.03] - 2026-11-09
- Added: Options > General > Single Instance Only (on by default) and File > New Window are back; with the option off, every start opens its own window
- Added: Help > Download Latest Version opens the releases page, where the installer and the portable zip can be downloaded
- Added: Options > General can register CubicAdventurer as the Windows default file manager (experimental; tick "Show Default File Manager" to reveal the Register and Unregister buttons; uninstalling removes the entry)
- Removed: the Plugins page in Options (the plugin interface was never finished and nothing used it)

## [1.02] - 2026-11-08
- Added: a theme that has no preview picture gets one made automatically when Options > Display is opened (a window explains what is happening)

## [1.01] - 2026-11-07
- Added: Options > Display shows a preview picture of the selected theme, for themes that have one

## [1.00] - 2026-11-02
- Changed: folder names in the Folders panel now use the same font as the file list, not just the same size (before, the font came from the Windows icon font, so the two could differ)
- Added a portable edition (a zip file) that runs from any folder and keeps its settings next to the exe

## [0.99] - 2026-10-30
- Fixed: a folder view sometimes stopped showing new or renamed files until you pressed F5 (mostly the Downloads folder; the browser's temporary name stayed on screen). The library mixed up which view a folder-change signal belonged to; each signal now reaches its own view
- Fixed: the closed Workspace panel no longer watches the Desktop folder in the background until you open it
- Changed: folder names in the Folders panel now use the same font size as the file list, and the rows grow with the font so letters like g and y are no longer cut off
- Fixed: top-level labels in the Folders panel (Desktop, This PC, ...) now use the Folder text color instead of staying dark on a dark background
- Changed: with Options > General > "Show Path in Title bar" off, the title bar and taskbar now show "CubicAdventurer v0.99" (the running version) instead of "CubicExplorer"; the tray icon tooltip and the startup text also say CubicAdventurer
- Changed: Options > OK and Apply now save your settings right away, so they are no longer lost if the program is stopped or crashes before a normal exit
- Changed: the window position and size are now saved shortly after you move or resize the window, not only when the program exits
- Changed: Options now opens much faster; each page is built the first time you open it, and kept until you exit

## [0.98] - 2026-10-26
- History now keeps the last 30 entries by default (was 10).
- Made various improvements to the Sessions engine
- Changed: only one CubicAdventurer window runs at a time; starting it again brings the existing window forward (the Single Instance option and File > New Window are gone)
- Removed: the Default File Manager Register / Unregister buttons
- Added: the Hotkeys page now tells you, as you press a key combination, whether it is free or which command already uses it
- Cleaned up the Hotkeys page (wider, no icons, commands that cannot take a hotkey are hidden, Global page removed) and the Customize > Buttons page (clearer instructions)
- Added: a Tips and Tricks guide (bookmarks, sessions, the Workspace panel, toolbar buttons, hotkeys), linked from the Start Menu
- Added: third-party notices file (authors and licenses of the libraries used), kept in the repository (not installed)
- Added: attribute background colors (System, Read-only, Hidden) now also show in the Icon, Thumbnail and Tile views
- Added: background colors for file extensions (Options > Display > Fileview > Colors)
- Added: the address bar now suggests matching folder names as you type, like Windows Explorer
- Removed: the "And Launch Files" and "Launch Files Only" choices under Bookmarks > Open All in Tabs (which still opens every folder bookmark in tabs)
- Fixed: `layout.xml` no longer collects thousands of blank lines (existing files are cleaned when loaded)
- Fixed: selected folders now keep the folder text color instead of turning black
- Added: the Folders tree now uses the file view's background, folder text, System / Read-only / Hidden colors and Unicode fallback font
- Fixed: the tray icon options (Minimize to tray, Close to tray, Start minimized to tray) could hide the window with no way to bring it back; clicking the tray icon now restores it
- Changed: the tray icon menu now offers "Show main window" and Exit (the bookmarks list is gone)
- Removed: the separate Breadcrumb Navigation toolbar (the Address Bar already shows breadcrumbs)
- Changed: the Filters and Stacks entries in the Toolbars list are now labeled "(panel toolbar)", since they only show or hide the button strip inside those panels
- Changed: new installations start with a simple Explorer-style layout (the Folders panel on the left, the file list on the right); the other panels can be opened from the View menu

## [0.97] - 2026-10-24
- Initial release (beta)
- Fixed: range-check error when listing `.png` files in Thumbnail mode
- Fixed: Options > Tabs "Auto fit tabs" worked backwards; it is now "Fit tabs to labels" and checked by default
- Added demo program image to README file
- Fixed: shortcut (`.lnk`) files were always shown without their extension; they now follow "Show file extensions"
- Changed: the tooltip of a shortcut shows the full path of its target
- Fixed: Bookmarks panel entries showed two icons
- Added: bookmarks can be re-arranged by dragging them in the Bookmarks panel, and a folder tab can be dragged onto the panel to bookmark its folder

FIRST CUBICADVENTURER RELEASE: A REVIVAL OF CUBICEXPLORER 0.96.0.1582 (MARKO SAVOLAINEN)
FOR CURRENT WINDOWS AND DELPHI 13 (WIN32). YOUR EXISTING CUBICEXPLORER SETTINGS,
layout and sessions files load.

### Added
- Folder text color, plus background colors for System, Read-only, Hidden and
  combined-attribute files (Tools > Options > Display > Fileview > Attributes).
- Fallback font for file names with characters the main font lacks (CJK, symbols).
- New About banner and credits.

### Changed
- The program is now Unicode throughout (the old TNT Unicode Controls are gone).
- Settings files ignore keys they do not know and keep defaults for missing ones.
- The dock layout (floating panels) restores correctly after a restart.
- The text editor works with the current SynEdit; syntax highlighting uses the
  highlighters' default colors.
- Help menu trimmed to what works. Version numbers are now `X.YY`.
- "Show hidden files" and "Show file extensions" moved from the View menu to
  Tools > Options > Display > Fileview > Options.
- "Restore Default Layout" moved from the Help menu to the bottom of the View menu.

### Removed
- Update check, donate and web-site menu items, Version Manager and Translate menu items

### Known limitations
- Win32 only, and not yet DPI-aware.
- English only for now; language support is not re-enabled yet.
