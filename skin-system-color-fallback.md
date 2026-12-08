# Legacy skins fall back to Windows colors (2026-12-08)

Symptom (Derell): with `Deviant Dark` the status bar, tab text, headers and breadcrumb drew in the Windows
(WindowBlinds) colors; `LED - Aqua` (made by `tools/3dc2skn.py`) drew everything in theme colors. The preview
`.png` of Deviant Dark was right because it was made under stock Windows colors.

## Cause (verified in SpTBXLib `SpTBXSkins.pas`, `TSpTBXSkinOptions.GetTextColor`)
- A `.skn` entry with no `<State>.TextColor` line (or `clNone`) is answered with a SYSTEM color: `clGrayText` for
  Disabled, `clMenuText` for MenuBarItem / MenuItem / ToolbarItem, `clBtnText` for everything else.
- StatusBar, DockablePanelTitleBar, WindowTitleBar and TabToolbar take ToolbarItem's text color for the state, so
  a skin with no `ToolbarItem.Normal.TextColor` gets Windows' menu text there.
- Header (file list columns, `CE_BaseFileView.pas` 2165), breadcrumb, tabs, InfoBar, scroll toolbar all call
  `GetTextColor`, so they follow the same rule.
- Windows color NAMES inside values (`clBtnFace`, `clBtnShadow`, `clHighlightText` ...) are resolved at paint time,
  on the user's machine, so they are Windows colors too.
- Deviant Dark has 21 TextColor lines, no `[Label]` section, and 18 Windows color names; LED - Aqua writes every
  state of every component as literals.
- Not part of this: the file list / Folders tree colors come from `[CubicAdventurer] WindowColor/WindowTextColor`
  (CE_SkinColors.pas) or the user's own File View colors; legacy skins have no such section (theming rule: user-set
  colors need not track the theme).

## Fix: `tools/fix_skin_colors.py`
`python fix_skin_colors.py [-w] [--text-only] [--all] [-q] PATH...` (default is a report only; `-w` writes).
Adds each missing text color as the classic-Windows literal (black, `$00808080` disabled), replaces Windows color
names by classic literals (`clBtnFace` = `$00C0C0C0`, `clBtnShadow` = `$00808080`, ...; table at the top of the
script), keeps line endings and order, idempotent. Skips the built-in skin names (CA ignores those files) and
Windows Classic. 16 of the 30 `Skins\*.skn` change; `Skins_3dc` and `LED - Aqua` need nothing.
Preview pictures stay valid because the baked values are what stock Windows supplied.
