# Graphics32

2D graphics library used for the image viewer and thumbnail resampling
(CV_ImageView, CE_InfoBar). Runtime units only.

- Upstream: https://github.com/graphics32/graphics32
- Commit: f552f38969f9f0ff83dacbef6cbb91d426c748ed (2026-12-02, "[svg] Handle <mask>
  without dimensions (old Inkscape bug)"). Upstream HEAD at the time of copying.
- Version: Graphics32Version = 4.0
- License: MPL 1.1, or alternatively LGPL 2.1 with linking exception (LICENSE-MPL-1.1,
  LICENSE-LGPL-2.1). CubicAdventurer uses it under MPL 1.1.
- Copied: Source/*.pas and Source/*.inc (158 units, 4 include files).
- Design-time units: Components/design/graphics32 (Source/Design).
- Not copied: Examples, Benchmarks, Tests, docs, Source/Packages, _clean.bat.

CubicAdventurer uses directly: GR32, GR32_Image, GR32_Layers, GR32_LowLevel, GR32_Math,
GR32_Resamplers. The remaining units are dependencies of those.
