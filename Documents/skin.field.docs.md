# Skin file (.skn) reference

A theme and a skin are the same thing here: one `.skn` file in CA's `Skins` folder.

- To find what to change for something you see, go to [What you see](#what-you-see-and-what-to-change).
- To find what an entry does, go to [Every block](#every-block).
- To identify a color on screen, use [the reference skin](#the-reference-skin).

This was worked out from the source code of SpTBXLib (the library that draws skins, commit 5837996) and
of CA, not by trying every entry on screen. If the screen disagrees with this file, the screen is right.

## How an entry is written

```
[Separator]                                      block: the kind of element
Normal.Body=0, $003A3F31, $008BA68B              state.line = type, color1 .. color4
Normal.Borders=0
Normal.TextColor=$00000000                       one color
```

`skn_colors.py` names one color as `Block.State.Line.Number`: `Separator.Normal.Body.2` is the second
color of that `Body` line. The type number is `Body.Type` or `Borders.Type`.

Colors in the file are `$00BBGGRR` (blue first). The script also accepts `#RRGGBB`. A Windows color name
such as `clBtnFace` is looked up on each user's own machine. A color left out is the same as `clNone`:
nothing is drawn. When `set` changes a line it writes all five values, so unused `clNone` entries appear.

States are `Normal`, `Disabled`, `HotTrack` (mouse over), `Pushed` (being clicked), `Checked` (selected or
switched on) and `CheckedAndHotTrack`. Many blocks have only `Normal`.

### Body: how an area is filled

| Type | Fill | Colors used |
|---|---|---|
| 0 | solid | 1 |
| 1 | gradient, top to bottom | 1 to 2 |
| 2 | gradient, left to right | 1 to 2 |
| 3 / 4 | glass, top to bottom / left to right | three equal bands: 1 to 2, 2 to 3, 3 to 4 |
| 5 / 6 | mirror, top to bottom / left to right | first half 1 to 2, second half 3 to 4 |
| 7 / 8 | mirror top, top to bottom / left to right | first third 1 to 2, rest 3 to 4 |
| 9 / 10 | "9 pixels", top to bottom / left to right | first third (9 pixels at most) 1 to 2, rest 3 to 4 |

The area is filled once, whatever the number of colors. Colors the type does not use are ignored; if you
change to a type that uses more, set all of them. On a bar docked vertically the two directions are swapped.

### Borders: the frame around an area

| Type | Corners |
|---|---|
| 0 | square |
| 1 | slightly rounded |
| 2 | more rounded |

Higher numbers draw no frame. Each color is its own edge, and `clNone` leaves that edge out:

| Color | Edge |
|---|---|
| 1 | outer, left and top |
| 2 | outer, right and bottom |
| 3 | inner (one pixel inside), left and top |
| 4 | inner, right and bottom |

1 dark and 2 light looks sunken; the other way round looks raised.

### Blocks that read their colors differently

For these the type number has no effect, and nothing in a `.skn` file tells you so.

| Entry | What the colors are |
|---|---|
| `Separator.Normal.Body` | 1 is the divider line, 2 a second line beside it (below it, in menus). 3 and 4 do nothing. |
| `StatusBarGrip.Normal.Body`, `ToolbarGrip.Normal.Body` | 1 and 2 are the two colors of each grip dot. |
| `Gutter.Normal.Borders` | 1 and 2 are two vertical lines at the right edge of the menu's icon strip. |
| `Window.Normal.Borders` | four frames, one inside the other: 1 is the outermost, 4 the innermost. |
| `RadioButton.*.Borders` | only 1 is used: the circle's outline. |
| `EditFrame.*.Borders` | where 1 and 2 are `clNone`, some controls draw 3 and 4 as the visible frame. |
| `MenuItem.*.Borders` | 1 is also the divider inside a split menu item. |

### Text colors

If a `TextColor` line is missing, a Windows color is used, so it differs between machines. Status bar,
docked panel titles, floating toolbar titles and the folder tab strip take the `ToolbarItem` text color of
the same state when their own line is missing.

## What you see, and what to change

`*` means any state. "Body" and "Borders" are the lines in that block.

### Menus and toolbars

| What you see | Entry |
|---|---|
| Menu bar background | `MenuBar.Normal` Body, Borders |
| Menu bar words (File, Edit ...) | `MenuBarItem.*` |
| Open menu: background and frame | `Popup.Normal` Body, Borders |
| Open menu: icon strip on the left | `Gutter.Normal` |
| Open menu: entry text, and its check mark | `MenuItem.*.TextColor` |
| Open menu: highlight under the mouse | `MenuItem.HotTrack` Body, Borders |
| Open menu: box around a checked entry's icon | `MenuItem.Checked`, `MenuItem.CheckedAndHotTrack` |
| Toolbar background | `Toolbar.Normal` |
| Area around the toolbars | `Dock.Normal` |
| Toolbar button and its text | `ToolbarItem.*` |
| Toolbar button whose drop-down is open | `OpenToolbarItem.Normal` |
| Dotted drag handle on a toolbar | `ToolbarGrip.Normal.Body.1`, `.2` |
| Floating toolbar: title bar | `WindowTitleBar.Normal` |
| Floating toolbar: frame around it | `Window.Normal` Body, Borders |
| Any divider line (menus, toolbars, status bar, tabs) | `Separator.Normal.Body.1`, `.2` |

### Address bar

| What you see | Entry |
|---|---|
| Breadcrumb folder names and their buttons | `ToolbarItem.*` |
| The two buttons at the end of the address bar | `Button.*` |
| Background behind breadcrumb and buttons | `Toolbar.Normal`, drawn over `Dock.Normal` |
| Arrow on the drop-down button | always black; not in the skin |

### Folder tabs

| What you see | Entry |
|---|---|
| Strip behind the tabs | `TabToolbar.Normal` Body, Borders (`Toolbar` if it has no Body) |
| Line or band under the tabs | `TabBackground.Normal` |
| Selected tab | `Tab.Checked`, `Tab.CheckedAndHotTrack` |
| Tab under the mouse | `Tab.HotTrack` |
| Unselected tab: text | `TabToolbar.Normal.TextColor` (`Tab.Normal.TextColor` is not read here) |
| Unselected tab: a box around it | `Tab.Normal` Body, Borders; giving them removes the divider lines |
| Divider between unselected tabs | `Separator.Normal.Body.1`, `.2` |
| Tab scroll arrows | `ToolbarItem.*.TextColor` |

### File list, folder tree, panels

| What you see | Entry |
|---|---|
| File list and folder tree background and text | `[CubicAdventurer] WindowColor`, `WindowTextColor`; see below |
| Column headers (Name, Size ...) | `Header.Normal`, `Header.HotTrack`, `Header.Pushed` |
| Docked panel title bar and its text | `DockablePanelTitleBar.Normal` |
| Buttons on that title bar | `ToolbarItem.*` |
| Tabs of panels stacked in one place | `Tab.*` (here `Tab.Normal.TextColor` is read) |
| Draggable bar between panes: fill | `Splitter.Normal.Body` |
| Dots on that bar | `ToolbarGrip.Normal.Body.1`, `.2` |
| Info bar: background | `Dock.Normal.Body.1` |
| Info bar: name and values / labels | `ToolbarItem.Normal.TextColor` / `ToolbarItem.Disabled.TextColor` |
| Search page background | `Dock.Normal.Body.1` |

### Status bar

| What you see | Entry |
|---|---|
| Background and frame | `StatusBar.Normal` Body, Borders |
| Text | `StatusBar.Normal.TextColor` |
| Divider between fields | `Separator.Normal.Body.1`, `.2` |
| Resize dots in the corner | `StatusBarGrip.Normal.Body.1`, `.2` |

### Dialogs

| What you see | Entry |
|---|---|
| Panels and group boxes | `Panel.Normal` (its `TextColor` is the group box caption) |
| Labels | `Label.Normal`, `Label.Disabled` (`TextColor`) |
| Buttons | `Button.*` |
| Check box: box, mark, label | `CheckBox.*` Body and Borders for the box, `TextColor` for mark and label |
| Check box in the "partly checked" look | the filled square is `CheckBox.Checked.Borders.1` |
| Radio button | `RadioButton.*` Body (circle), `Borders.1` (outline), `TextColor` (dot and label) |
| Frame of an edit box, combo box or list | `EditFrame.Normal`, `.HotTrack`, `.Disabled` |
| Drop-down button of a combo box, and its arrow | `EditButton.*` (`TextColor` is the arrow) |
| Rows in a list or drop-down | `ListItem.*` |
| Tab control page area | `TabBackground.Normal` |
| Slider groove / filled part / tick marks | `TrackBar.Normal` / `TrackBar.HotTrack` / `TrackBar.Normal.TextColor` |
| Slider knob | `TrackBarButton.Normal`, `.Pushed` |

## Every block

"Lines" lists what is actually drawn. Any other line in the block is accepted and ignored.

| Block | States that matter | Lines | Where |
|---|---|---|---|
| `Button` | all | Body, Borders, TextColor | dialog buttons, address bar buttons, grip of a bar under the mouse |
| `CheckBox` | all | Body, Borders, TextColor | dialogs |
| `Dock` | Normal | Body, Borders | around toolbars; under address bar, info bar, search page |
| `DockablePanel` | Normal | Body, Borders | **not used by CA** |
| `DockablePanelTitleBar` | Normal | Body, Borders, TextColor | docked panel titles |
| `EditButton` | Normal, Disabled, HotTrack, Pushed | Body, Borders, TextColor | combo box buttons |
| `EditFrame` | Normal, Disabled, HotTrack | Body, Borders | edit boxes, combos, lists. Body shows only in the thin gap inside the frame |
| `Gutter` | Normal | Body, Borders | menus |
| `Header` | Normal, HotTrack, Pushed | Body, Borders, TextColor | file list columns. Without `Pushed` colors, `HotTrack` is used |
| `Label` | Normal, Disabled | TextColor | dialogs |
| `ListItem` | all but Pushed | Body, Borders, TextColor | lists. `Normal` has only its text; fills are drawn for selected or hovered rows |
| `MenuBar` | Normal | Body, Borders | menu bar |
| `MenuBarItem` | all | Body, Borders, TextColor | menu bar words |
| `MenuItem` | all | Body, Borders, TextColor | menu entries |
| `OpenToolbarItem` | Normal | Body, Borders | toolbar button with its menu open |
| `Panel` | Normal | Body, Borders, TextColor | dialogs |
| `Popup` | Normal | Body, Borders | menus |
| `ProgressBar` | Normal (empty part), HotTrack (filled part) | Body, Borders, TextColor | only the theme preview window |
| `RadioButton` | all | Body, Borders, TextColor | dialogs |
| `Separator` | Normal | Body | every divider line |
| `Splitter` | Normal | Body | bars between panes |
| `StatusBar` | Normal | Body, Borders, TextColor | status bar |
| `StatusBarGrip` | Normal | Body | corner of the status bar |
| `Tab` | all but Pushed | Body, Borders, TextColor | folder tabs, panel tabs, dialog tabs |
| `TabBackground` | Normal | Body, Borders | under the tabs |
| `TabToolbar` | Normal | Body, Borders, TextColor | behind the tabs |
| `Toolbar` | Normal | Body, Borders | toolbars, address bar |
| `ToolbarGrip` | Normal | Body | drag handles, splitter dots |
| `ToolbarItem` | all | Body, Borders, TextColor | toolbar and breadcrumb buttons; default text color for several blocks |
| `TrackBar` | Normal, HotTrack | Body, Borders, TextColor (Normal) | sliders |
| `TrackBarButton` | Normal, Disabled, Pushed | Body, Borders | slider knob |
| `Window` | Normal | Body, Borders | floating toolbar frame, theme preview window |
| `WindowTitleBar` | Normal | Body, Borders, TextColor | floating toolbar title, theme preview window |

## The [Skin] and [CubicAdventurer] sections

| Line | Effect |
|---|---|
| `Name` | the name CA lists. A file whose name is already taken is not loaded. |
| `ColorBtnFace` | a fallback background, for example behind info bar thumbnails |
| `FloatingWindowBorderSize` | width of a floating toolbar's frame |
| `OfficeIcons` | 1 draws icons in the Office style |
| `OfficeMenu` | 1 gives no highlight on disabled menu entries, and changes divider spacing |
| `OfficeStatusBar` | **ignored**: SpTBXLib reads the misspelled name `OfficeStautsBar` |
| `TitleBarBorderSize` | not read by this version of SpTBXLib |

`[CubicAdventurer]` is CA's own section:

```
[CubicAdventurer]
WindowColor=$00E2FFFF          file list and folder tree background
WindowTextColor=$00550000      file list text
```

Both must be present, and **Options > Display > Use colors from theme** must be checked. Otherwise the
colors chosen on Options > Display > File View are used.

## Not from the skin

- The main window's title bar and outer frame (Windows draws them).
- The inside of a text box, scroll bars, Windows file dialogs, and Explorer's right-click menu on files.
- The arrow on the address bar's drop-down button (always black).
- File list and folder tree colors, unless the skin has the `[CubicAdventurer]` section.

## The reference skin

`CA Reference.skn`, in this folder, has every block, state and line filled in, each color different.
It is ugly on purpose. To identify something on screen:

1. Copy `CA Reference.skn` into CA's `Skins` folder, restart CA and pick **CA Reference**.
2. Read the color with a color picker (for example PowerToys Color Picker).
3. Ask which entry it is, from the `tools` folder:

```
python make_reference_skin.py find "#E20038"
```

Things to know:

- Pick from a solid area. The edge of a letter is a blend of two colors and matches nothing.
- Every type is 0, so only color 1 of an ordinary `Body` shows. To see where the others go, change the
  type in a copy: `python ..\skn_colors.py set "CA Reference.skn" "Toolbar.Normal.Body.Type=1" -o "Ref Test"`
- Because `Tab.Normal` is filled, unselected tabs are boxes with no divider lines. To get the dividers,
  make the file with `python make_reference_skin.py make --plain-tabs`.
- `make_reference_skin.py make` writes the file again if it is ever lost or changed.
