# Mustangpeak (Common, EasyListView, VirtualShellTools), runtime subset

Runtime units from the three Mustangpeak libraries, as used by the program.
This is a SUBSET, computed from the program's `uses` clauses.

- Common:      https://github.com/TurboPack/MustangpeakCommonLib       `1023777` (2026-09-18)
- EasyListView: https://github.com/TurboPack/MustangpeakEasyListView   `d43fa35` (2026-09-28)
- VirtualShellTools: https://github.com/TurboPack/MustangpeakVirtualShellTools  `6712997` (2026-09-15)
- License: MPL 1.1, alternatively LGPL 2.1 (LICENSE.txt, identical in all three repos).

Version check: the GetIt copies (CommonLibrary 2026.10, ListView 2026.10) are
byte-identical to these upstream commits for the copied files; the Desktop
VirtualShellTools clone is exactly `6712997`. No version question.

## Local deviations

- `source/easylistview/Source/EasyListview.pas`: `TEasyHeader.GetFixedSingleColumn`
  only adds the fallback column when `FixedSingleColumn` is set. It used to add
  one whenever the property was read while the header had no columns, even for
  a normal multi-column header; a header rebuild could then leave a stray empty
  column and break per-folder column restore (GitHub issue #34).
- `source/virtualshelltools/Source/VirtualExplorerTree.pas` and
  `source/common/Source/MPCommonObjects.pas`: Win64 wrote per-folder storage
  counts/lengths as 64-bit `NativeInt` while the loaders read 32-bit `Integer`,
  corrupting `perfolder.dat` and causing huge allocations on reload. Stores now
  write 32-bit values (including `SortColumn`), and the loader validates
  count/size fields, PIDL lengths and user-data class names before allocating.

## Layout

  source/common/Source/            8 units
  source/easylistview/Source/      4 units + EasyRes.res
  source/virtualshelltools/Source/ 8 units + ColumnForm.dfm + VirtualExplorerTreeExt.res
  source/virtualshelltools/Include/Addins.inc

Every VirtualShellTools unit includes `..\Include\Addins.inc` by relative path,
so `Source/` and `Include/` must stay siblings. That include is NOT put on the
search path; the relative directive finds it.

Search path (unit): the three `Source` folders under `source/`. The compiler derives the include
path from them, and the `.res` files sit next to their units.

## Two units deliberately NOT copied

`VirtualShellNotifier.pas` and `VirtualThumbnails.pas` are compiled from the
repo's existing patched copies in `Source/Components/Mustangpeak/VSTools/`,
which `CubicAdventurer.dpr` lists explicitly (so they win over the library copy):

- `VirtualShellNotifier` = upstream `6712997` plus one local CA-058 fix
  (clear the Controls array explicitly); the file says so at the top.
- `VirtualThumbnails` = the local TNT/WideString variant of this unit.

Those two units include the repo's own `Source/Components/Mustangpeak/Include/Addins.inc`,
which differs from the upstream copy bundled here (it defines `SpTBX`, turns
`TNTSUPPORT` off, and carries project notes). Keep both files.

`ColumnFormSpTBX.pas` is also not copied: upstream `Addins.inc` leaves `SpTBX`
undefined, so the program compiles `ColumnForm` instead (`{$IFDEF SpTBX}` chooses).

## Units copied (20)

common:
  MPCommonObjects, MPCommonUtilities, MPDataObject, MPResources,
  MPShellFunc, MPShellTypes, MPShellUtilities, MPThreadManager
easylistview:
  EasyListview, EasyListviewAccessible, EasyLVResources, EasyTaskPanelForm
virtualshelltools:
  ColumnForm, VirtualExplorerEasyListview, VirtualExplorerTree, VirtualResources,
  VirtualScrollbars, VirtualShellAutoComplete, VirtualShellHistory, VirtualShellNewMenu

Plus the two repo-provided units above = the 22 compiled Mustangpeak units.

## Not copied

Design-time units, `Demos/`, `Docs/`, `CBuilder/`, the remaining units of each
library (including the other VSTools forms), and the Desktop local edits to
`MPCommonWizardTemplates.pas` / `MPResources.pas` / `MPShellTypes.pas` (the
build uses the GetIt Common copy, which matches upstream).
