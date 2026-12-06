# PngComponents, runtime, design and package projects

PNG image support from TurboPack's PngComponents. This is the source used by
the program, the design-time units, and the package projects for the latest
(11AndAbove) Delphi Win32 set.

- Upstream: https://github.com/TurboPack/PNGComponents
- Commit: 8f9aea1 (2025-04-02, upstream master at the time of copying)
- License: MPL 1.1 (LICENSE.txt, the package's root license.txt).
  NOTE: upstream also ships the original Martijn Saly EULA in Docs/License.txt,
  while the TurboPack readme and root license.txt declare MPL 1.1. We treat MPL
  as governing; clarification with upstream is pending.

## Version choice

The repository ships package projects for several Delphi versions (Berlin,
Tokyo, Rio, Sydney, 11AndAbove) plus C++Builder. The source units are shared;
we followed the latest Delphi package set, `Packages/11AndAbove/Delphi`. The
older package folders and the C++Builder projects are not copied.

## pngimage comes from the RTL

Both the program and the package use the unit scopes `Vcl;Vcl.Imaging`, so the
unqualified `uses pngimage` resolves to Delphi's own `Vcl.Imaging.PngImage`.
The package's `PngObject/pngimage.pas` is the legacy ANSI implementation for
pre-Unicode Delphies and is deliberately NOT bundled: on a modern Delphi it
would shadow the RTL unit and does not compile (old `Byte(Dest^) := ...` code).
Not bundling it also means no Win32-only zlib objects; this works for Win64 too.

## Layout

  Source/     6 runtime units (the 11AndAbove runtime package contains these)
  Packages/   the 11AndAbove/Delphi runtime and design package projects, their
              group project, package .res files and icons
  design/     3 design-time units + PngImageListEditor.dfm + PngComponents.dcr
              (in Components/design/pngcomponents, not on the program path)

Search path (unit) for the program: Source only. The package projects are
separate and are not part of the program's search path.

## Building and installing the design package (from the repo)

1. Open `Packages\PNGComponentsDelphi.groupproj` in the IDE.
2. **Build All**: `PngComponentsD` (runtime) then `PngComponentsDDesign`.
   BPL/DCP go to the standard `$(BDSCOMMONDIR)\Bpl` and `$(BDSCOMMONDIR)\Dcp`
   folders, so the design package's `requires PngComponentsD` resolves
   automatically; DCUs go to `Packages\Win32\Release` (ignored by git).
3. Install **`PngComponentsDDesign`** (right-click -> Install, or
   Component -> Install Packages -> Add).
4. Restart the IDE.

## Units

Runtime (Components/runtime/pngcomponents/Source):
  PngBitBtn, PngButtonFunctions, PngCheckListBox, PngFunctions, PngImageList,
  PngSpeedButton
Design (Components/design/pngcomponents):
  PngComponentsRegister, PngComponentEditors, PngImageListEditor

The program uses PngImageList (which pulls in PngFunctions and the RTL PngImage);
the other runtime units are part of the same package and are used by the design
units / PngComponentsRegister.

## Not copied

- `PngObject/` (legacy ANSI pngimage/pnglang/pngzlib and their zlib objects):
  modern Delphi uses `Vcl.Imaging.PngImage` instead.
- `PngTBXOfficeXPTheme.pas`: TB2K/SpTBXLib integration, not part of the package.
- `Design/CustomPngImageListEditor.*`, `Design/LowDPI/`, `Design/HighDPI/`:
  not used by the 11AndAbove design package.
- `Include/Thany.inc`: not referenced by these units.
- The older Delphi package folders (Berlin/Tokyo/Rio/Sydney), `CBuilder/`,
  `Docs/`, `Example Images/`, `Images/`, `Tests/`.
