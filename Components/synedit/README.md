# SynEdit (TurboPack)

Syntax-highlighting editor control. Runtime units used by the text editor, the
text viewer and the syntax exporters (CE_SynExporters); the design-time units are
the IDE palette registration and property editors, needed only to install SynEdit
as a design-time package.

- Upstream: https://github.com/TurboPack/SynEdit
- Commit: e10625243e0b9e29d6fe2dbe97424f0ace5455aa (2026-10-11, "Added TSynPopupMenu")
- License: MPL 1.1, alternatively LGPL 2.1 or later (see LICENSE)
- Copied: Source/*.pas, *.inc, *.res and Source/Highlighters/, plus the design-time
  registration units SynEditReg and SynEditPropertyReg.
- Not copied: Demos, Art, Doc, Packages, SynGen, Tests, Source/DesignTimeEditors

## Layout

  source/     all runtime units (Syn*.pas, *.inc, *.res), the design-time units
              (SynEditReg.pas, SynEditPropertyReg.pas, SynEditReg.res), and the
              Highlighters/ folder (highlighter units + the Omni Highlighters .ini
              keyword lists)

There are no package projects here: upstream's Packages/ are not copied. To install
SynEdit as a design-time package for the form designer, build its design package
from the same upstream version (see BUILDING.md).

## Units used by CubicAdventurer

SynHighlighterPas. The Highlighters/ folder also holds the .ini keyword lists the
Omni highlighter reads at run time; keep both source/ and source/Highlighters on
the search path.
