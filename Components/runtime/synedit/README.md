# SynEdit (TurboPack)

Syntax-highlighting editor control. Runtime units only; used by the text editor,
the text viewer and the syntax exporters (CE_SynExporters).

- Upstream: https://github.com/TurboPack/SynEdit
- Commit: e10625243e0b9e29d6fe2dbe97424f0ace5455aa (2026-10-11, "Added TSynPopupMenu")
- License: MPL 1.1, alternatively LGPL 2.1 or later (see LICENSE)
- Copied: Source/*.pas, *.inc, *.res and Source/Highlighters/, except the two
  registration units (SynEditReg, SynEditPropertyReg), which are in Components/design/synedit
- Not copied: Demos, Art, Doc, Packages, SynGen, Tests, Source/DesignTimeEditors

CubicAdventurer uses SynHighlighterPas. Highlighters folder also holds the .ini keyword
lists the highlighters read at run time; keep both folders on the search path.
