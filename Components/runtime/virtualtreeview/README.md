# Virtual Treeview (runtime)

Tree view control by Mike Lischke, now maintained by JAM Software. Used by the
bookmark tree and as the base of the Mustangpeak shell tree views.

- Upstream: https://github.com/JAM-Software/Virtual-TreeView
- Commit: 194a43c11f83d0e6c07ced983b73442f3eb53007 (tag V8.3, 2026-01-11)
- License: MPL 1.1 and LGPL 2.1 with static linking exception (upstream README,
  "License"). Upstream ships no standalone license file; seven units carry the full
  MPL header. CubicAdventurer uses it under MPL 1.1.
- Copied: every unit of upstream Source/, 25 in all.
- Design-time units: Components/design/virtualtreeview.
- Not copied: Demos, Doc, Help, Packages, Resources, Tests, Contrib, the makefile.
- No dependency on JCL, JVCL or any other third-party library.

CubicAdventurer uses directly: VirtualTrees, VirtualTrees.BaseTree, VirtualTrees.Types,
VirtualTrees.DrawTree, VirtualTrees.EditLink.
