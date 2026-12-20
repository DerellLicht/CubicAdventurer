# JVCL (JEDI Visual Component Library), runtime subset

Runtime units from the JEDI Visual Component Library. This is a SUBSET of JVCL,
not the whole library: 41 units from `run/`, which is what the program pulls in
(transitively) through its own `uses` clauses.

- Upstream: https://github.com/project-jedi/jvcl
- Commit: b045b99e (2026-05-29, upstream master at the time of copying)
- Folder layout preserved from upstream under `source/`: run, common, resources.
  The `jvcl/` prefix from upstream is dropped, as the GetIt copy drops it too.
- License: MPL 1.1 (LICENSE.md).
- Version check: the GetIt copy installed here (2026.08) is byte-identical
  (line endings aside) to this upstream commit for all 41 units and every
  include/resource copied below. No version question.

## Local deviations

- `source/run/JvDockVSNetStyle.pas` (high DPI): the VS.NET auto-hide channel
  (the strip of hidden panels on a dock edge) scaled its hard-coded 96-DPI
  channel width, block widths, offsets, caption padding and active-pane cap
  with `JvDockChannelPPI` / `MulDiv`. Upstream left them at 22/24/2/13/10 and
  100 px, so at high DPI the strip was too narrow for the scaled caption and
  the panel list did not fit. At 100% the values are unchanged.

## What is where

  source/run/        41 units + the three .dfm files JvDockControlForm.pas links
  source/common/     the include files the units need:
              jvcl.inc, jvcld37.inc, jvcld37_x64.inc,
              windowsonly.inc, crossplatform.inc
  source/resources/  JvConsts.res, linked by JvJVCLUtils.pas ({$R JvConsts.res})

`jvcl.inc` includes `jedi\jedi.inc`; that file is NOT copied here. It comes
from the bundled JCL (`Components/jcl/source/include/jedi/jedi.inc`), which is
on the same search path. The sub-path spelling `jedi\jedi.inc` is what keeps the
two libraries from colliding.

`jvcld37*.inc` is the JVCL configuration include for Delphi 13 (Win32 and
Win64); `jvcl.inc` selects it by compiler define.

Search path (unit and include): source/run, source/common, source/resources.

## Units (41)

  JvAni, JvAppIniStorage, JvAppRegistryStorage, JvAppStorage, JvAppXMLStorage,
  JvAutoComplete, JvBalloonHint, JVCLVer, JvComponent, JvComponentBase,
  JvConsts, JvDockAdvTree, JvDockControlForm, JvDockGlobals, JvDockInfo,
  JvDockSupportClass, JvDockSupportControl, JvDockSupportProc, JvDockTree,
  JvDockVIDStyle, JvDockVSNetStyle, JvExControls, JvExForms, JvExStdCtrls,
  JvGIF, JvGnugettext, JvIconList, JvInspector, JvJCLUtils, JvJVCLUtils,
  JvPropertyStore, JvPropertyStoreEditorIntf, JvResources, JvSimpleXml,
  JvStrings, JvThemes, JvTranslateString, JvTrayIcon, JvTypes, JvWin32,
  JvWndProcHook

## Not copied

- `design/`: no design-time JVCL unit is reached by the program's sources.
- The rest of `run/` (the other ~350 units).
- `packages/`, `lib/` (precompiled .dcu), `include/`, `examples/`, `help/`,
  `images/`, `locale/`, `install/`, `devtools/`, `converter/`, `archive/`.
- Only `JvConsts.res` is copied from `resources/`; the other .res/.dcr files
  belong to units we do not bundle.
