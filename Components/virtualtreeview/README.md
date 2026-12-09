# Virtual Treeview

Tree view control by Mike Lischke, now maintained by JAM Software. Used by the
bookmark tree and as the base of the Mustangpeak shell tree views.

- Upstream: https://github.com/JAM-Software/Virtual-TreeView
- Commit: 194a43c11f83d0e6c07ced983b73442f3eb53007 (tag V8.3, 2026-01-11)
- License: MPL 1.1 and LGPL 2.1 with static linking exception (upstream README,
  "License"). Upstream ships no standalone license file; seven units carry the full
  MPL header. CubicAdventurer uses it under MPL 1.1.
- No dependency on JCL, JVCL or any other third-party library.

## Layout

  source/   every unit of upstream Source/ (25 in all) plus the design-time
            units VirtualTreesReg.pas and VirtualTrees.dcr

There are no package projects here: upstream's Packages/ are not copied. To
install Virtual Treeview as a design-time package for the form designer, build
its design package from the same upstream version (see BUILDING.md).

## Units used by CubicAdventurer

VirtualTrees, VirtualTrees.BaseTree, VirtualTrees.Types, VirtualTrees.DrawTree,
VirtualTrees.EditLink. The design-time unit VirtualTreesReg registers the
components in the IDE and is not used by the exe.
