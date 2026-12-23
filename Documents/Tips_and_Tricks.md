# CubicAdventurer: Tips and Tricks

CubicAdventurer has very few tooltips and no built-in help, so this is the closest thing to a manual.
It explains the features that are easy to miss.

- [**WARNING:** restart after changing display scaling](#warning-restart-after-changing-display-scaling)
- [Small things worth knowing](#small-things-worth-knowing)
- [Bookmarks and Sessions](#bookmarks-and-sessions): get back to where you were
- [Managing open sessions as a group](#managing-open-sessions-as-a-group): several windows that
  close and come back together
- [Panels at a glance](#panels-at-a-glance) (Ctrl+1 to Ctrl+6)
- [Workspace: a second file list](#workspace-a-second-file-list) (dual-pane layout)
- [The address bar: breadcrumbs or typing](#the-address-bar-breadcrumbs-or-typing)
- [Tabs: options and Undo Tab Close](#tabs-options-and-undo-tab-close)
- [File list options and colors](#file-list-options-and-colors)
- [File Search](#file-search)
- [Toolbars and the Customize dialog](#toolbars-and-the-customize-dialog)
- [Keys worth knowing](#keys-worth-knowing) (the full list is in [Keyboard.md](Keyboard.md))
- [Hotkeys](#hotkeys)
- [Language files: copy, rename or delete](#language-files-copy-rename-or-delete)
- [Commands with no menu item](#commands-with-no-menu-item)
- [The tray icon](#the-tray-icon)
- [If CubicAdventurer misbehaves](#if-cubicadventurer-misbehaves): start fresh without losing anything
- [Where your settings live](#where-your-settings-live)
- [Starting from the command line](#starting-from-the-command-line)

## WARNING: restart after changing display scaling

If you change **Scale** in Windows display settings while CubicAdventurer is open, **close it and
start it again** before doing anything else. Carrying on can leave the panels far too large, hide
the file list, or end in an "Out of system resources" error. The program shows a reminder when it
notices the change, including when you move it to a monitor with different scaling.

If a panel is missing or the layout looks wrong afterwards, use **View > Restore Default Layout**.

## Small things worth knowing

- **One window, or several.** By default only one window runs: starting CubicAdventurer again
  (from the Start Menu, for example) brings the existing window forward. To allow more than one,
  tick **Options > Tabs > Allow Multiple Windows**, then use **File > New Window** or start
  the program again. All windows share the same settings files, so the window you close last
  writes them last and its settings win. **Do not change Options while more than one window is
  open.** Saved sessions and Unsaved Tab History are the exception: each window merges in what the others
  saved before it writes. A window that has a saved session active shows the session's name at
  the start of its title, so you can tell the windows apart in the taskbar. **Sessions > Open in
  New Window** starts a new window with a saved session already loaded; a desktop shortcut can do
  the same with the switch `/session:Name` after the program path (put quotes around the whole
  switch when the name has spaces). Tabs, sessions and the Workspace panel are often an easier way
  to work in several places at once.
- **Default file manager (experimental).** CubicAdventurer can ask Windows to open folders with it
  instead of Windows Explorer. Open **Options > General**, tick **Show Default File Manager**, and
  use **Register**. **Unregister** puts back what was there before, and uninstalling the program
  removes the entry too. Only your own Windows account is changed, but this is a change to the
  Windows registry, so use it with care. If you delete or move the program without using
  Unregister first, folders may stop opening until the entry is removed. If that happens, start
  Registry Editor (`regedit`), go to `HKEY_CURRENT_USER\Software\Classes\Folder\shell`, delete
  the `cubicadventurer` key under it, and delete the (Default) value of `shell` itself. This is
  lightly tested, and Windows 11 may still use Explorer for some ways of opening a folder (the
  Win+E key, for example).
- **Refresh** (F5) reloads the file list and also rebuilds its thumbnails. **Refresh Fileview**
  (Shift+F5) reloads the list without touching the thumbnail cache.
- **Scroll Left** and **Scroll Right** move the tab bar when you have more tabs than fit.
- **Text files** are previewed (their first lines, with accented letters and other Unicode text
  shown correctly) in the **Quickview** panel (Ctrl+3). The file list's Thumbnails view shows only
  an icon for a text file.
- **Unicode file names** (accented letters, Chinese, Japanese and so on) show correctly in the file
  list, even in a font that lacks those characters; the program borrows glyphs from another font.
  Emoji in file names are shown, but some other programs, such as the Windows `dir` command,
  cannot display them.

## Bookmarks and Sessions

Two ways to get back to where you were. **Bookmarks** remember places (folders, files, even
sessions). **Sessions** remember a whole set of open tabs.

### Bookmarks

Open the Bookmarks panel with **Ctrl+2** (or the **Bookmarks** menu). It is a tree of
categories and bookmarks, stored in `bookmarks.xml` in the settings folder.

**Add a category or bookmark**
1. Right-click in the panel and choose **Add Category** to make a folder-like group.
2. Select the category where the new item should go, switch to a file-list tab, then right-click
   in the panel and choose **Add Bookmark**. The folder shown in that tab is bookmarked.
3. **Rename** and **Delete** are on the same menu. Drag items inside the tree to reorder them or
   move them between categories.

**Quick way:** open the **Bookmarks** menu and choose **Bookmark current folder**. The folder
shown in the active tab is added at the top level of the list, and the panel does not have to
be open. (Drag it into a category afterwards if you want it there.) You can also drag a folder's
tab onto the open Bookmarks panel and drop it where you want the bookmark.

**Use a bookmark**
- Double-click a folder bookmark to open it in a **new tab**. A bookmark never replaces the folder
  of the tab you are in. Where the new tab goes and whether it is selected follow
  Tools > Options > Tabs. A single click only selects the bookmark. Right-click >
  **Open in new tab**, Alt+click or a middle-click do the same.
- Double-click a file bookmark to launch the file.

**Open a whole category at once**: select the category, then right-click > **Open All in Tabs**.
Every folder bookmark in it opens in its own tab (file bookmarks are skipped).

**Properties...** shows a bookmark's target. You can change it, browse for another one, or store
it as a relative path.

**Add Session** puts a session in the tree (you pick one from your saved sessions). Opening that
bookmark loads the session.

Other options on the same page: **Auto expand tree** and **Auto collapse tree**.

### Sessions

A session is the set of tabs you have open: each tab's folder and settings, and which tab was
selected. Sessions are stored in `sessions.xml` in the settings folder.

**Start a new session**: **Sessions > New Session** closes all tabs (if they were not part of a
saved session they are first copied to Unsaved Tab History) and opens a single tab at **This PC**. Open the
folders you want, then use **Sessions > Save...** to give the session a name.

**Update a session once**: **Sessions > Update Current Session** saves the open tabs into the active
session right away. Use it for a one-time change (for example, adding a drive while
**Sessions > Save Session Changes Automatically** is off).

**Leave a session, keeping the tabs**: **Sessions > Detach from Session**. The tabs stay open but
are no longer part of the session; they are a plain tab set again (and are handled like one at
exit). With **Save Session Changes Automatically** on, the session is brought up to date
first; otherwise it keeps what was saved.

**Save the current tabs**: **Sessions > Save...**, type a name, OK. Using an existing name
overwrites that session. The session is written to disk at once, and it becomes the active
session (the one shown with a check mark in the Sessions menu).

**Load a session**: pick it from the **Sessions** menu (saved sessions are listed there) or from
the Sessions toolbar. **Loading closes all current tabs first**, then opens the saved ones.
If the tabs you had open were not part of a saved session, a copy of them is put in **Unsaved Tab
History** first, so you can get them back from there.

**Sessions > Manage...** lets you delete and rename sessions and change their order by dragging.

**Save automatically**: tick **Sessions > Save Session Changes Automatically** if sessions should
follow your tabs. It is one setting for all sessions and windows. While it is on, any change to
your tabs (a folder, a tab added, closed or moved, the selected tab) is saved into the active
session within a few seconds, and again when you switch to another session or exit.

**Unsaved Tab History** (a submenu of **Sessions**) is a safety net for tabs that are *not* part
of a saved session. If you never save sessions, that means all your tabs. It keeps copies of them,
each listed as **Tabs saved at** with the date and time. Picking one closes the open tabs and opens
the copied ones, still as unsaved tabs, not as a session. The last 30 copies are kept.

A copy is added:
- when you load a saved session or start a new one, so the tabs you had are not lost;
- when you exit, if **Auto Save History** is ticked and your tabs changed since they were loaded;
- when you exit with **On Startup** set to **Continue from last time** (only the latest of these is
  kept, for the next start);
- when you use **Add History Item** (this works at any time, also while a saved session is open).

**Clear History** deletes them all.

While a saved session is open, nothing is added automatically: the session itself holds your tabs,
and the program remembers its name. The history is stored in `sessions.xml` alongside the saved
sessions, which is why it sits in the Sessions menu.

**Start with your tabs back**: Tools > Options > Tabs > **On Startup** (not used while
[open sessions are managed as a group](#managing-open-sessions-as-a-group)):
- **Open default tab**: the normal start.
- **Continue from last time**: if a saved session was active when you closed the program, that
  session is loaded again exactly as saved (with **Save Session Changes Automatically**
  off, it returns to the folders you saved, whatever you changed since; with it on, it returns
  to where you left off). Otherwise the tabs you had when you last closed the program are
  restored.
- **Load session**: starts with a saved session of your choice.

Note: a session holds only your open **tabs**.

## Managing open sessions as a group

This is for working with the same few windows every day, for example three windows, each with its
own session (version 1.10 and later). To turn it on, tick
**Sessions > Manage Open Sessions as a Group**. It is one setting for all windows. It is greyed out
while **Allow Multiple Windows** (Tools > Options > Tabs) is not ticked.

**While it is on, closing one window closes them all.** That includes the window's X button,
**File > Exit**, **File > Exit All** and the taskbar's **Close all windows**. (With **Close to
tray** on, the X still only hides its window.) Before closing, CubicAdventurer saves the group:
each window's session (if it has one), its tabs as they are then, and its size and position. The
next time you start the program, all the windows come back, including after Windows restarts.
Start it normally for this, without a folder name or other switch.

- **To close just one window**, use **File > Close This Window Only**. That window is no longer in
  the group the next time it is saved. If it is the only window, this works like **Exit**.
- **To add a window**, just open it. Every window that is open when the group is closed is saved.
- **On Startup** (Tools > Options > Tabs) is not used, so it is greyed out.
- **Closing the last tab** of a window always opens a new one. **Exit program when last tab is
  closed** is not used.
- **Saved sessions are saved as before.** With **Save Session Changes Automatically** off, a window
  comes back with the tabs it had, which may differ from its saved session. Pick the session from
  the **Sessions** menu to get the saved version.
- **"Another window is busy"** means nothing was closed. Finish what that window is doing, such as
  an open **Session Manager** or a message box, or unsaved changes in the language editor, then
  close again. An open Options window does not count, and changes you have not applied there are
  lost.
- **Save your work in Text Editor tabs first.** If you are asked about an unsaved one while the
  group is closing and choose **Cancel**, that window may stay open after others have closed.
  Closing it then saves a group of only the windows that were still open.

## Panels at a glance

The View menu turns the side panels on and off. Each has a keyboard shortcut.

| Panel | Shortcut | What it is |
|---|---|---|
| Folders | Ctrl+1 | The folder tree. |
| Bookmarks | Ctrl+2 | Your saved places (see above). |
| Quickview | Ctrl+3 | A preview of the file you have selected. |
| Filters | Ctrl+4 | Type some text to show only the matching names in the file list. |
| Stack | Ctrl+5 | A holding area: drag files into it from several folders, then drag them out to a destination later. |
| Workspace | Ctrl+6 | A second file list (see below). |

Panels can be dragged to other places in the window, or left floating. **View > Panels > Lock
Panels** stops them from moving by accident, and **View > Toolbars > Lock Toolbars** does the same for the toolbars.
If you cannot drag a panel or toolbar, check whether the matching Lock item is ticked.

## Workspace: a second file list

The **Workspace** panel is a second, smaller file browser. It has its own address box, its own
Back, Forward and Up buttons, and its own view style: right-click an empty spot in it to switch
between Large Icons, Details, Thumbnails and so on. Docked beside your main file list, it gives
you a dual-pane file manager, like XTree or Total Commander.

**Set up a dual-pane layout**
1. Turn it on with **View > Workspace** (or Ctrl+6).
2. Make sure **View > Panels > Lock Panels** is not ticked.
3. Drag the Workspace panel by its title bar (or its tab) toward the edge where you want it
   (for example the right side). Watch the mouse pointer, not the panel: as soon as the
   **pointer touches that edge** of the window, a shaded block appears showing where the panel
   will land. Release the mouse button and it snaps into place. This works the same way for
   every dockable panel.

   ![The shaded block shows where the Workspace panel will land](CA.panel.docking.shadow.jpg)

   *The shaded area on the right is the drop target: the panel will fill it when you release the mouse.*
4. Browse each pane to a different folder, then drag files from one to the other as you would in
   Windows Explorer (hold Ctrl to copy, Shift to move).

**Browse To** (Ctrl+E) points the Workspace at the folder shown in your current tab, a quick way
to start from the same place.

The layout is remembered when you close the program. To put everything back the way it was
installed, use **View > Restore Default Layout**. It also goes back to the default theme.

## The address bar: breadcrumbs or typing

The address bar has two modes. In **breadcrumb** mode it shows the path as a row of clickable
parts (for example `This PC > Documents > Projects`): click any part to jump to that folder.
In **typing** mode it is an ordinary text box.

- **To type a path**, click the empty space to the right of the breadcrumbs, or use the toggle
  button. The text is selected, so you can type or paste a path straight away. As you type, it
  suggests matching folder names.
- **Escape** puts the current folder's path back and returns to breadcrumbs.
- When you click in the empty space to type, the bar goes back to breadcrumbs by itself when you
  leave the box. The toggle button, on the other hand, stays in the mode you picked.
- The bar has two small buttons at its right end. One is the toggle just mentioned; the other is
  a **drop-down button** that opens a small folder tree, so you can jump to another folder
  without typing.

**Moving between folders with keys** (in the file list; the current tab changes folder):
- **Backspace** goes up to the parent folder.
- **Alt+Left** and **Alt+Right** go back and forward through the folders this tab has shown.

After going up, back or forward, the folder you just left is highlighted, so you can see where you
came from. This is **Select previous folder** in Options > Display > Fileview > Options (on by
default). The **Back**, **Forward** and **Folder Up** buttons of the Navigation toolbar do the same.

## Tabs: options and Undo Tab Close

**Tools > Options > Tabs** controls how tabs behave. The ones people ask about:

- **Open new tab as**: what a new tab shows (a copy of the active tab, the Desktop, or a folder you
  choose with **Custom...**).
- **Opening a folder in a new tab: use an existing tab if one already shows it**: when you open a folder in a new tab (middle-click,
  right-click > **Open in New Tab**, a bookmark, or a folder sent from outside the program) and a
  tab already shows that folder, that tab is selected instead. A normal click still shows the
  folder in the current tab, and **New Tab** is not affected.
- **Exit program when last tab is closed**: with this off, closing the last tab simply opens a new
  one, so the window is never empty. With it on, closing the last tab exits the program.
- **Fit tabs to labels**: ticked, each tab is only as wide as its name. Cleared, the tabs stretch
  to fill the whole tab bar.
- **Close tab on double click**.

**Undo Tab Close** (Ctrl+Shift+T) reopens the tab you closed last, with its folder. Where the
command appears with a small arrow beside it, the arrow lists the tabs you closed recently so you
can choose one.

## File list options and colors

**Tools > Options > Display > Fileview** has the settings for the main file list. Three are easy
to misread:

- **Use per folder settings**: when ticked, the program remembers how each folder was shown (things
  like its view style, sorting and columns) and restores that the next time you open the folder.
  Cleared, one setting applies everywhere: changing the view style (List, Details, Thumbnails and
  so on) in one tab changes it in every tab. The memory is kept in `perfolder.dat` in the settings
  folder (see below).
- **Zip files**: double-clicking a `.zip` file in the file list opens it with the program registered
  for zip files, as in Windows Explorer. To look inside zip files, tick **Options > Display >
  Folders > Show zip files as folders**: they then appear in the Folders panel, and clicking one
  shows its contents in the current tab (right-click > **Open in New Tab** works too).
- **Remember thumbnails**: saves thumbnails so they do not have to be redrawn every time.
  **Refresh** (F5) rebuilds them.

The **Colors** tab sets text colors for file types, and the **Attributes** tab sets a color for
folder names, a background for the selected folder in the Folders panel, and background colors
for files with the System, Read-only or Hidden attribute.
- **Extension colors:** type a comma separated list of extensions (for example `txt,doc,rtf`), pick
  a color, and choose Bold, Italic or Underline if you want. Tick **Enable background color** to
  give those files a background color as well.
- **Attribute backgrounds win.** A file that is System, Read-only or Hidden always shows its
  attribute color, even if its extension has a background color, so an attribute is never hidden.
  A file with more than one of those attributes uses the **Combined** color.
- Choose **Default** for any of these colors to turn it off.

## File Search

**File Search** (Ctrl+F) opens a search in a new tab. The
location box starts out with the folder shown in the tab you were in, so searching "from here"
needs no typing.

**Skipping folders.** On the **Filters** tab, end a line under **Exclude File Masks** with `\` to
skip every folder with that name. For example, `.git\` leaves out Git's folders, and `obj\` leaves
out build output. The search does not look inside a skipped folder, so Include masks cannot bring
back files from it. Wildcards work too: `backup*\` skips `backup`, `backup2` and `backup-old`. The
folder you start the search in is always searched.

## Toolbars and the Customize dialog

**Tools > Customize...** opens a small window with three tabs.

**Toolbars.** Tick a toolbar to show it, clear the tick to hide it. For the selected toolbar you
can also change its look (large icons, borders, stretch, drag handle).

**Buttons.** This is how you add your own buttons to the toolbars, or remove the ones you do not
use. While this tab is open, the toolbars are in edit mode:
- **Add a button:** drag a command from the list onto a toolbar. The commands are grouped by
  type (Edit, View, Tabs and so on).
- **Remove a button:** drag it off the toolbar.
- **Separators** are the thin divider lines between groups of buttons. Drag one onto a toolbar
  the same way to space your buttons out.

Switch to another tab, or close the window, to leave edit mode.

**Theme.** Pick the look of the program. The same choice is available under **View > Themes**.

## Keys worth knowing

A few keys that are easy to miss. **[Keyboard.md](Keyboard.md)** lists them all (also in the Start
Menu as **Keyboard Shortcuts**).

- **Ctrl+Tab** / **Ctrl+Shift+Tab** (or **Ctrl+PgDn** / **Ctrl+PgUp**): next / previous tab. Rolling
  the mouse wheel over the tab bar, or **Ctrl**+wheel anywhere, does the same.
- **Ctrl+T** new tab, **Ctrl+W** close tab, **Ctrl+Shift+T** reopen the tab you closed last.
- **Backspace**: up to the parent folder. **Alt+Left** / **Alt+Right** (or **Shift**+wheel): back
  and forward through the folders this tab has shown.
- **Alt+D** or **F4**: jump to the address bar to type a path; **Esc** puts the path back.
- **Ctrl+1** to **Ctrl+6**: show or hide the panels; **F11**: full screen.
- **Ctrl+R**: copy the path of the selected items; **Ctrl+E**: show the current folder in the
  Workspace panel.

## Hotkeys

**Tools > Options > Hotkeys** lists every command with its keyboard shortcut.
1. Click a command in the list. Its current keys appear in the **Hotkeys** box on the right.
2. Click the empty box under **Modify Hotkey** and press the keys you want. The box shows them.
3. **Add** gives the command an extra key. **Replace** swaps the selected key for the new one.
   **Delete** removes the selected key. **Reset to default** puts the original keys back (it takes
   effect after you restart the program).

A command can have more than one hotkey. If the keys you pressed already belong to another
command, you are asked before they are reassigned.

**Show free keys** (below the command list) opens a chart of key combinations. An **X** means the
key is in use, a **-** marks a key that is best avoided, and a green box means that nothing was
found using it. Point at a box to see the details. To assign a free key, first select a command in the
list, then open the chart, click the box and click **Use**, or just double-click the box. The key is
added to the command right away, with no need to click **Add**. (A key that you type under
**Modify Hotkey** still needs **Add** or **Replace**.) A green box is not a guarantee: some other
programs take keys in ways that cannot be detected, so try a new key to make sure it works.

## Language files: copy, rename or delete

**Tools > Translate CubicAdventurer** (version 1.07 and later) opens the language editor.

**To make a copy under a new name:**
1. In the language editor, select the language you want to copy. CubicAdventurer switches to it.
2. Click **New**, type the new name, and click **Create**. If you are asked to save changes, choose
   **Yes** so that your latest edits are in the copy. The editor and CubicAdventurer switch to the
   new language.

The copy has all the text of the original, and any entry the original had not translated is filled
in with the English text. The details on the **Translation** tab, such as the translator's name,
are not copied, so enter them again if you want them.

**To delete a language file:** click **Delete**, choose the language, click **Delete**, and answer
**Yes**. The file goes to the Recycle Bin. If CubicAdventurer was using that language, it switches
to English. The built-in **English (default)** cannot be deleted.

**To rename a language:** make a copy under the new name, then delete the original.

**Installing an update** with the installer keeps your language files:
- A language file that you changed is kept as it is. It does not get later corrections to that
  language, and text that is new in the program appears in English.
- A language file that you deleted is not brought back.
- A language file that you have not changed is updated.
- Languages that you created under your own names are left alone.

To get back a language file that came with CubicAdventurer, restore it from the Recycle Bin if you
deleted it. Uninstalling and then installing again also brings back all of those files, and
replaces any of them that you changed.

This protection comes from the installer. If you update by copying program files yourself, back up
your language files first.

## Commands with no menu item

A few useful commands are not in any menu. You can give them a hotkey (see above) or put them on
a toolbar as a button (see **Customize > Buttons**):
- **Open Command Prompt** opens a command window in the folder shown in the current tab.
- **Empty Recycle Bin** empties the Recycle Bin.

## The tray icon

**Tools > Options > General > Tray Icon** has four check boxes:

- **Show** puts the CubicAdventurer icon in the notification area (the system tray, at the right
  end of the taskbar). The next three work only while **Show** is on.
- **Minimize to tray**: the Minimize button hides the window into the tray instead of the taskbar.
- **Close to tray**: the Close button (X) hides the window into the tray instead of exiting. To
  really exit, use **File > Exit** or the tray menu (below).
- **Start minimized to tray**: the program starts hidden. Click the tray icon to show the window.

**Left-click** the tray icon to bring the window back. **Right-click** it for
a small menu: **Show main window** and **Exit**. Starting CubicAdventurer a second time while it
is hidden in the tray also brings the window back.

If the icon does not appear after a restart, Windows may be keeping it in the overflow area (the
small arrow in the taskbar); you can drag it out from there.

## If CubicAdventurer misbehaves

If something has gone badly wrong (a garbled window, a theme you cannot read, or a program that
will not start), give it a fresh start:

1. Close CubicAdventurer (**File > Exit**). Close every window if you have more than one.
2. Open the settings folder: with the installed copy, type `%APPDATA%\CubicAdventurer` into the
   address bar of an Explorer window.
3. **Rename**, do not delete, these files: `settings.xml`, `layout.xml` and `perfolder.dat`. For
   example, `settings.xml` becomes `settings.xml.bak`. Some may not exist.
4. Start CubicAdventurer. It starts with the default options, layout and theme.

Your bookmarks and saved sessions are not touched. If the problem is still there, do the same
with `sessions.xml` and `bookmarks.xml`.

To go back, close the program, delete the new file and remove `.bak` from the old one.

## Where your settings live

Everything the program remembers is kept as small text files in one **settings folder**. With the
installer that folder is `%APPDATA%\CubicAdventurer\` (type that into the address bar of any
Explorer window to open it).

| File | What it holds |
|---|---|
| `settings.xml` | Options pages, window and panel settings |
| `layout.xml` | Where the toolbars and panels are |
| `sessions.xml` | Saved sessions and Unsaved Tab History |
| `bookmarks.xml` | The Bookmarks tree |
| `perfolder.dat` | The per-folder view memory |

- **When it is saved.** The options and layout are written when the program exits normally
  (**File > Exit**, or the window's Close button when Close to tray is off). Sessions and
  bookmarks are written as soon as you change them. If the program is ended from outside (the
  Task Manager, a crash, a power cut), changes made since it started are lost.
- **Starting fresh.** See [If CubicAdventurer misbehaves](#if-cubicadventurer-misbehaves). If only
  the toolbars and panels are wrong, **View > Restore Default Layout** is enough; it also goes
  back to the default theme and keeps your other settings.
- **Backing up or moving.** Copy the whole settings folder. Files from an older CubicExplorer
  load too, and keys the program does not know are ignored.
- **Choosing the folder.** A file named `settings.path`, next to the program, says where the
  settings are kept. Its first line that does not start with `;` names the folder.
  - **Installed copy:** the line is `%APPDATA%\CubicAdventurer\`.
  - **Local use:** the line is `.\`, meaning the program's own folder. Having no `settings.path`
    file at all does the same.
  - Starting the line with `[READONLY]` makes the program read the settings but never write them.
- **A portable copy.** The Releases page offers a portable edition that is already set up for
  local use (see the README). Use it if you want the settings to stay with the program.
- **WARNING: upgrades and local use.** Do not switch an *installed* copy to local use. The next
  upgrade **deletes** `bookmarks.xml`, `sessions.xml` and `layout.xml` from the program folder.
  It also puts `settings.path` back if you removed it, which sends the program to `%APPDATA%`
  again.

## Starting from the command line

You can start CubicAdventurer with a folder name and it opens that folder in a new tab (or, if
the program is already running, hands it to the running window):

- `CubicAdventurer.exe "C:\Some Folder"` opens one tab.
- `CubicAdventurer.exe /n "C:\First" /n "D:\Second"` opens each folder in its own tab.
- `/link "C:\Path\To\Shortcut.lnk"` opens the folder a shortcut points to.

Paths may contain system variables such as `%USERPROFILE%` or `%TEMP%`. The complete list is in
`Documents\CommandLine Switches.rtf`.
