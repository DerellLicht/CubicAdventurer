# CubicAdventurer: plan for a Lazarus port (specification only)

> **Status update (2026-12-28):** This plan is parked. CubicAdventurer is in
> maintenance mode on Delphi (bug fixes only), and no one is currently pursuing a
> Lazarus port. Since this plan was written, the independent MIT-licensed **Cubx**
> component library has been published; it provides LCL replacements for the
> Toolbar2000/SpTBXLib layer, so sections 4 and 5.2 below are superseded in part.
> Cubx targets **Win64** (the plan assumed Win32), and the Mustangpeak shell layer
> described in section 5.1 remains unsolved. See [`Lazarus_Cubx.md`](Lazarus_Cubx.md)
> for the current findings, what Cubx does, how to integrate it and where to obtain
> it. The text below is the original 2026-11-04 specification, kept for history.

Written 2026-11-04, updated the same day after Derell's decisions (Win32 only; the Lazarus
version would be an independent fork under a different name). Nothing in this document has
been built or compiled. It is a plan to decide on, not a commitment. Claims are marked **[verified]** (seen in the repo or on a web
page this session), **[recalled]** (from general knowledge, not rechecked) or **[open]**
(must be tested before anyone relies on it).

Terms used: LCL = Lazarus Component Library (Lazarus's counterpart of Delphi's VCL, the
Visual Component Library). FPC = Free Pascal Compiler. PIDL = pointer to an item ID list,
the Windows shell's way of naming items, including virtual ones such as "This PC".
COM = Component Object Model (Windows object technology). IDE = integrated development
environment.

## 1. Summary

- The port is large. The Delphi source outside `Source/Components` is 148 units, about
  83,000 lines, and 50 forms **[verified]**. Almost all of it sits on third-party Delphi
  libraries, and the three most important ones have no Lazarus equivalent:
  1. **SpTBXLib / Toolbar2000** (toolbars, menus, skins, tabs): used by 61 units; the code
     refers to `TSpTBXItem` 418 times **[verified]**.
  2. **Mustangpeak VirtualShellTools and EasyListview** (the file list and folder tree built
     on Windows shell PIDLs): used by about 38 units **[verified]**. No Lazarus port found.
  3. **JVCL JvDocking** (the dockable panels and `layout.xml`): used by 9 units **[verified]**.
- What ports easily: SynEdit (native in Lazarus), Graphics32 (supports Lazarus since 1.9,
  per its install page), the Free Pascal XML library (`fcl-xml` is FPC's own), the settings
  code, the sessions and bookmarks logic, and the language engine.
- Reasonable estimate: this is a rewrite of the user interface layer around a ported core,
  not a recompile. Treat it as a months-long project, not a weekend one. Phase 0 below is
  there to find out cheaply whether it is worth starting.
- **What the port is for (Derell, 2026-11-04):** lower the barrier for anyone who wants to
  build the program. The Reddit request was only a passing "why not Lazarus", so there is no
  known user waiting. Honest limit: Lazarus removes the Delphi Community Edition restrictions
  (it is free, and `lazbuild` can build from the command line) but the program would still
  need Virtual Treeview, Graphics32 and whatever replaces the three missing libraries, so
  the setup would be shorter, not trivial.
- **Scope decided:** Windows only, and **32-bit only**. Derell has the 32-bit Lazarus
  installed and does not consider 64-bit a priority; most of his programs are 32-bit and run
  fine on Windows 10 and 11. Linux and macOS are out (CubicAdventurer is a Windows shell
  browser: This PC, Desktop, Recycle Bin, shell context menus, shell notifications); anyone
  else may fork and try.

## 2. Goals and non-goals

Decided (Derell, 2026-11-04):

- Windows only, 32-bit only. Win64 is a non-goal.
- **An independent fork with a slightly different name.** The Delphi project (CubicAdventurer)
  and the Lazarus project share no code and no documents after the fork. Consequences: no
  conditional compilation, no shared units, no need to keep both builds in step, and bug
  fixes are made twice if wanted. The Delphi tree is not changed to help the port.
- No new features during the port; the text editor stays frozen.

Still to decide (see section 9): the new name; whether the fork keeps the `settings.xml`,
`layout.xml`, `sessions.xml` and `bookmarks.xml` formats and the XML root name `CubicExplorer`
(keeping them lets users move settings between the two programs; docking will make
`layout.xml` incompatible anyway, see 5.3); a separate `%APPDATA%` folder name so the two
programs do not overwrite each other's files; its own installer identity (the Inno Setup
`AppId`), exe name and version numbering.

Fork housekeeping that the license requires or good manners suggest: keep every MPL 1.1
header and the credit to Marko Savolainen, keep `LICENSE` and `THIRD-PARTY-NOTICES.txt`
(updated for the Lazarus libraries), and say in the README that it is a fork of
CubicAdventurer, which is itself a revival of CubicExplorer.

## 3. What the source depends on (measured 2026-11-04, `master`)

| Area | Where | Size of the dependency |
|---|---|---|
| SpTBX / TB2K (toolbars, menus, tabs, skins, dock) | 61 and 39 units | `TSpTBXItem` x418, `TSpTBXSeparatorItem` x101, `TSpTBXTabItem` x70, `TSpTBXToolbar` x59, `TTBDock` x27 |
| Virtual Treeview | 29 units | 6 tree classes of our own derive from it (stack, archive, filter, bookmark, playlist, folder tree) |
| Mustangpeak shell and list view | `MPShellUtilities` 38, `MPCommonUtilities` 38, `VirtualExplorer*` 20, `EasyListview` 13, `VirtualShellNotifier` 11 | `TCECustomFileView` derives from `TVirtualExplorerEasyListview`; `TCEFolderTree` from `TVirtualExplorerTreeview` |
| JVCL | 22 units | Docking (`JvDockControlForm` and friends), `JvAppXMLStorage` (layout), `JvSimpleXml`, `JvTrayIcon`, `JvBalloonHint`, `JvInspector`, `JvGif`, `JvFormPlacement` |
| JCL | 4 units | `JclCompression` (archive panel, 1 unit), `JclMime`, `JclStrings`, `JclFileUtils`, `JclResources` |
| SynEdit | 5 units | text editor and exporters |
| Graphics32 | 10 units | image handling |
| PNG | 10 units | `PngImage` (LCL reads PNG natively) |
| Windows shell and COM | `ShlObj` 29, `ActiveX` 20 units | `IDataObject` x38, `IContextMenu`/2/3, `IShellFolder`, `IDropTarget`, `SHGetDesktopFolder`, `SHGetFileInfo` |
| Media player | `WMPLib_TLB.pas` (5,717 lines), `CV_MediaPlayerEngines.pas` (1,820), `DirectX` headers | Quick View audio and video |
| Free Pascal XML (`fcl-xml`) | 21 units (`DOM`) | already FPC code |

Delphi language features that matter for FPC 3.2.x **[verified counts, recalled FPC rules]**:
48 inline `var` declarations, which FPC 3.2.2 does not accept (they must be hoisted); 0
anonymous methods (good); 7 uses of generics, `TStringBuilder` or threading classes; 4 uses
of Delphi RTTI/`TypInfo` (the settings code in `CE_AppSettings`, which reads published
properties; FPC has `TypInfo` but the API differs); 1 inline assembler block; Delphi unit
scope names (`System.Types`, `System.UITypes`, `System.Contnrs`, `System.Actions`) that need
FPC equivalents; `.dfm` forms (Lazarus uses `.lfm`; conversion is mostly automatic but each
form needs checking).

Current Lazarus: 4.8, released 2026-06-11, built with FPC 3.2.2 (FPC 3.2.4 release
candidate for macOS) **[verified from the fpc-other mailing list]**. Plan against FPC 3.2.2;
newer FPC trunk has inline variables and anonymous methods but is not a release.

## 4. Library by library

| Delphi library | Lazarus status | Options |
|---|---|---|
| **SynEdit** | Ships inside Lazarus as its own (different-lineage) SynEdit **[recalled]** | Use the Lazarus SynEdit. Highlighters and exporters need re-wiring; API names differ from the TurboPack Delphi version. Low risk, and the editor is frozen anyway. |
| **Graphics32** | Supports FPC/Lazarus since 1.9 (install page), tested on Win32 and OSX 10.4 | Use as is; package `GR32_DSGN_L`. Check which of our 10 units use GR32 and what for. Alternative: BGRABitmap. **[open]** current release still builds on Lazarus 4.8 |
| **PngComponents / PngImage** | Not needed | LCL has native PNG (`TPortableNetworkGraphic`). Replace image lists and `TPngImageList` usage with LCL image lists. |
| **fcl-xml** | Native FPC | Remove our in-tree copy; use FPC's. `CE_XmlUtils`, `CE_Sessions`, `CE_AppSettings` should need little. |
| **Virtual Treeview** | Maintained Lazarus fork (blikblum/VirtualTreeView-Lazarus, 549 commits on its master branch; also the "LazVirtualTreeView" Online Package Manager package **[recalled]**) | Use the fork. It trails upstream (we use 8.3), so check the six tree classes: event signatures, `string` vs `UnicodeString`, header and drawing differences. Medium risk. **[open]** which upstream version the fork matches and its Windows-only features (OLE drag and drop). |
| **Mustangpeak EasyListview, VirtualShellTools** | **No Lazarus port found.** The only EasyListview forks seen target Delphi (TurboPack, pyscripter: Win32/Win64 Delphi). Lazarus's own `ShellCtrls` are path-based (`TShellTreeView`, `TShellListView`), not PIDL-based **[recalled]**; the "Shell Controls Package" announced on the Lazarus list is Windows-only, GPL 3 and by its own author "will not build in Lazarus" | This is the real obstacle. See section 5. |
| **Toolbar2000 + SpTBXLib** | No Lazarus port found. Lazarus has `TToolBar`/`TMenu`, the SpkToolbar ribbon, and docking in the IDE only | See section 5. Biggest rework by line count of user-visible code. |
| **JvDocking** | JVCL has no Lazarus build. Lazarus has **AnchorDocking** (used by the Lazarus IDE itself) | Replace with AnchorDocking. Different model, different saved layout, known rough edges (a docked-form overlap issue is open in Lazarus's tracker). Our `layout.xml` writer/reader (`CE_Layout`, `CE_DockInfo`, 2,500 lines) is rewritten, not ported. |
| **JvAppXMLStorage, JvSimpleXml** | none | Replace with `TXMLConfig` or direct `fcl-xml` calls. Keep the XML root `CubicExplorer` and element names so old files still load (settings policy). |
| **JvTrayIcon** | none | LCL `TTrayIcon`. Our Windows-level hide/restore (`HideToTray`, `MakeVisible`) is plain Win32 already and carries over. |
| **JvBalloonHint, JvGif, JvInspector, JvFormPlacement** | none | Small; replace with LCL hints, `TGIFImage`/BGRA animation, a plain property list or drop, and our own placement code (we already save the window rectangle). |
| **JCL** | JCL itself also builds with FPC for part of its units **[recalled]** | Only 4 units. Replace string/file helpers with RTL (`SysUtils`, `LazFileUtils`) and `JclMime` with FPC `base64`. |
| **JclCompression (archive panel, 7z.dll)** | none | Options: (a) use `7z.dll` directly through a small Pascal binding (the `lazarus_7zip` project on GitHub is a candidate; its page could not be fetched, so **[open]**); (b) FPC's `zipper` unit for zip only; (c) call `7z.exe` as a child process; (d) drop the archive panel (see "removal candidates"). |
| **Media player (WMPLib_TLB, DirectX headers)** | FPC ships DirectShow units **[recalled, open]**; Lazarus has no type-library importer comparable to Delphi's **[open]** | Options: re-import the Windows Media Player type library with FPC's tool; late-bound `OleVariant` calls; libVLC or mpv through a binding; or drop media playback in Quick View. |
| **Toolbar2000 license** | n/a | The restriction on redistributing modified Toolbar2000 does not matter if it is not used; this is a point in favour of replacing it. |

## 5. The three hard problems and their alternatives

### 5.1 Shell namespace (Mustangpeak) - the core of the program

CubicAdventurer shows "This PC", Desktop, Libraries, Recycle Bin and network items by PIDL,
asks the shell for context menus (`IContextMenu`), receives shell notifications
(`SHChangeNotifyRegister`), and does shell drag and drop with `IDataObject`. Lazarus's
stock controls work on file system paths and cannot show those virtual items.

Options, with my recommendation first:

- **A. Port VirtualShellTools and EasyListview to FPC.** It is MPL 1.1 code, the same license
  as the project. Big but mechanical: Delphi-specific syntax, `WideString` handling,
  `TVirtualExplorer*` built on Virtual Treeview. Risk: very large units (tens of thousands of
  lines in total), written for the Delphi VCL, with the LCL differing in painting and message
  handling. Also this is where our vendored CA-058 fix lives. Estimated largest single task.
- **B. Write a thin new shell layer** (PIDL wrapper, enumeration, icons, notifications,
  context menus) and a new list view on Virtual Treeview or `TListView`. Smaller than A in
  code, but throws away years of tuned behaviour (sorting, columns, thumbnails, file-system
  watching) and reintroduces bugs already fixed.
- **C. Reduce scope: path-based file browsing** with LCL `ShellCtrls`. Fast, but "This PC",
  Recycle Bin and shell menus disappear; at that point it is a different, weaker program.
- **D. Do not port; keep Delphi as the product** and make the Delphi build easier for others
  (a build script; vendoring was already declined). Listed because it is a legitimate answer
  to the Reddit request.

### 5.2 Toolbars, menus, tabs and skins (SpTBX / TB2K)

The code builds menus and toolbars from `TSpTBXItem` objects, drives them through our action
system (`CE_TBActions`), draws tabs with `TSpTBXTabItem`, and loads `.skn` skin files from the
`Skins` folder. No LCL equivalent offers dockable toolbars with customizable items and skins.

- **A. Native LCL controls** (`TToolBar`, `TMainMenu`, `TPopupMenu`, `TActionList`) plus a
  small custom class for the item types we use. Loses toolbar drag-and-drop between docks,
  the Customize dialog behaviour and skin files unless rebuilt. The simplest path to a
  working program; the toolbar layer would be rewritten (`CE_Toolbar`, `CE_ToolbarButtons`,
  `CE_ToolbarEditorItems`, `CE_ScrollToolbar`, `CE_SpTBXItems`, `CE_AddressToolbar`).
- **B. A thin compatibility layer** that implements just the SpTBX/TB2K names we use
  (`TSpTBXItem`, `TSpTBXToolbar`, `TTBDock`, ...) on top of LCL controls, so most of the 61
  units compile unchanged. Attractive on paper; it is in effect writing a new toolbar
  library. Only worth it if the Lazarus tree and Delphi tree are meant to share source.
- **C. Port SpTBXLib itself** (MPL 1.1 option). It leans on Toolbar2000 internals, patched
  Windows drawing and VCL messages. Not recommended.
- **D. Skins:** keep ten `.skn` themes only if option B or C is chosen; with A, use the LCL
  widgetset theme plus a few colour settings, and drop skin files (a user-visible loss that
  Derell would need to accept; his favourite theme is Deviant Green).

### 5.3 Docking and layout

JvDocking provides the panels, tab hosts, floating windows and `layout.xml`. Alternatives:

- **A. AnchorDocking** (ships with Lazarus). Closest in spirit; handles floating, tabs and
  split zones; saves its own XML. Our fixes for dock restore (floating hosts, `FloatStrayForm`,
  the infinite-loop guard) are tied to JVCL and will not carry over; new quirks are expected.
- **B. Fixed layout** (a splitter-based main window with optional panels, no floating):
  much less work, but floating panels are lost. Confirm with Derell before dropping them.
- **C. Write a minimal docking container.** Not recommended.

Layout files will not be compatible across the two builds with A or B.

## 6. Other obstacles

- **Windows messages and subclassing.** The code hooks window procedures (`WM_SHELLNOTIFY`,
  `WM_EXITSIZEMOVE`, `WM_MakeVisible`) and uses "hack" classes to reach protected members
  (`TTBCustomDockableWindowHack`, `TCustomVirtualExplorerEasyListviewHack`). LCL on the
  `win32` widgetset passes most messages but not all in the same order; each needs testing.
- **Painting.** Custom item drawing (`CE_FileViewColors`) relies on EasyListview's custom
  draw events; redo after the shell list is settled.
- **Form files.** 50 `.dfm` forms. Lazarus converts them, but components it does not know
  (SpTBX, JVCL, Mustangpeak) vanish or break, and properties differ. The existing rule
  "never save forms in the IDE while components cannot load" gets reversed: in Lazarus the
  form editor is usable only once every replacement component exists.
- **Delphi language gaps (FPC 3.2.2):** inline variables (48), `System.*` unit names,
  Delphi RTTI in the settings loader, `TStringBuilder`, string types (`string` is
  `UnicodeString` in Delphi but depends on mode in FPC; use `{$mode delphiunicode}` and
  check the code page behaviour of `string`, `AnsiString`, file names and the Win32 wide
  APIs).
- **Resources.** `CE_Resources.res` (default layout and settings) is built by
  `tools/make_default_res.py`; FPC and Lazarus use their own resource flow (`.lrs`/`.rc`).
  Version info moves from the `.dproj` into Lazarus project options; `tools/version_tool.py`
  and `make check` must be adapted.
- **Build and release tooling.** The Makefile cannot run Delphi's compiler (Community
  Edition), but Lazarus has `lazbuild`, so a command-line build becomes **possible** (a real
  benefit: CI and `make release` could build the exe). Inno Setup flow, portable edition and
  `check-portable` stay.
- **Plugin interface.** `CE_PluginsIntf` and the sample plugin are Delphi COM-style
  interfaces; the plugin DLLs would need to be rebuilt. Check whether anyone uses plugins
  (candidate for removal; Derell to say).
- **Thumbnails.** `VirtualThumbnails.pas` (patched) is a Mustangpeak unit; goes with 5.1.
- **Testing.** Derell tests everything he can see. A port multiplies the test list; plan for
  small, staged milestones he can run, and the second (stock Windows 11) machine for
  OS-dependent checks.
- **Licenses.** Everything involved is MPL 1.1 / LGPL-family; Lazarus's SynEdit and
  AnchorDocking are Lazarus-licensed (modified LGPL, linking exception) **[recalled]**.
  Re-check `THIRD-PARTY-NOTICES.txt` for any added library.

### Removal candidates (reduce the port, Derell's call)

Seen from the code, not decided: media player in Quick View (`WMPLib_TLB`, `CV_MediaPlayer*`,
about 7,500 lines), plugin interface, archive panel, skins, GIF animation, Inspector use,
the Workspace panel. Each removal also removes tests.

## 7. Phased plan

**Phase 0 - questions and spikes (days).** No production code.
1. Optional: if the Reddit user returns, ask what they actually need and whether they would
   help. Not required to start.
2. With the installed 32-bit Lazarus (check its version; the current release is 4.8),
   confirm that `lazbuild`, the Virtual Treeview fork, Graphics32 and SynEdit install and
   build for Win32.
3. Throw-away spike 1: a window with the Virtual Treeview fork showing a PIDL-based "This PC"
   through a quick hand-written `IShellFolder` call - answers how hard option 5.1-B is.
4. Throw-away spike 2: try compiling `MPShellUtilities` and `MPCommonUtilities` under FPC to
   count errors - answers how hard option 5.1-A is.
5. Throw-away spike 3: AnchorDocking with three panels, save and restore.
6. Decide scope (section 2, removal candidates) and the three options in section 5.

**Phase 1 - fork and rename.** Copy the Delphi project into a new repository with the new
name. From then on the two projects are independent: nothing is merged back and nothing
in the Delphi tree changes for the port's sake. In the fork: new exe name, settings folder
name, installer identity and version numbering; README and `Build_instructions.md` rewritten
for Lazarus and FPC; license headers, `LICENSE` and the credit to Marko Savolainen kept.
Remove what Phase 0 chose to drop. Then, inside the fork only: hoist inline variables and
replace `System.*` unit names with FPC equivalents.

**Phase 2 - non-visual core on FPC.** Compile settings, XML, sessions, bookmarks, language
and utility units with FPC (command line, a Makefile target). Rewrite the RTTI settings
loader if needed. Add a small test program for each, producing files compared byte-for-byte
with the Delphi build's output (settings round trip).

**Phase 3 - shell layer and file list.** Implement the chosen option (5.1). Milestone: a
window that lists a folder, "This PC", Desktop, sorts, shows icons, updates on change, with
shell context menus and drag and drop.

**Phase 4 - folder tree and the other tree panels** (Folders, Bookmarks, Stacks, Filters,
Archive) on the Virtual Treeview fork.

**Phase 5 - toolbars, menus, tabs, actions** (option 5.2) and the session tab bar.

**Phase 6 - docking and layout** (option 5.3), default layout resource, Options dialog
(lazy pages and kept-alive dialog carry over as design rules), About box.

**Phase 7 - the rest:** text editor on Lazarus SynEdit, Quick View and previews, archive
panel, media (or its removal), tray icon, single-instance handling, language files.

**Phase 8 - packaging.** Version info, `lazbuild` Makefile targets, `make check`,
installer and portable editions, README and `Build_instructions.md` for Lazarus, release
notes. Decide whether the Lazarus build gets its own installer name and release assets.

Each phase ends with a commit Derell can build and run; none starts before the previous one
works, except documentation.

## 8. Risks, ranked

1. **Shell layer** (5.1): no ready library; most of the program's value sits here.
2. **Toolbar/menu layer** (5.2): biggest amount of UI code and visible behaviour.
3. **Docking** (5.3): AnchorDocking behaviour differs and some bugs are open upstream.
4. **Virtual Treeview fork lag** against version 8.3 behaviour.
5. **Maintainer time:** two independent code bases and one tester. Independence means no
   merge work, but a bug fixed in one is fixed again by hand in the other if wanted.
6. **Unknowns on Windows widgetset behaviour** (messages, painting, OLE drag and drop).

## 9. Questions for Derell

Answered 2026-11-04: Windows only; 32-bit only; independent fork under a different name; no
shared code or documents.

Still open:

1. The new name (and exe, settings folder and installer identity that follow from it).
2. Keep the settings file formats and the XML root name `CubicExplorer`, so settings can be
   moved between the two programs? (Docking changes `layout.xml` regardless.)
3. Which removal candidates are acceptable (media player, plugins, archive panel, skins)?
4. Is a fixed (non-floating) panel layout acceptable in the first Lazarus version?
5. Start Phase 0 now, or wait to see whether anyone asks to build it?

## 10. Sources checked

- Virtual Treeview Lazarus fork: https://github.com/blikblum/VirtualTreeView-Lazarus/ (page does not state upstream version, license or platforms)
- Lazarus wiki, Virtual Treeview: https://wiki.lazarus.freepascal.org/VirtualTreeview (listed in search; not read)
- Shell Controls Package announcement: https://lists.lazarus-ide.org/pipermail/lazarus/2018-June/234899.html
- Anchor Docking: https://wiki.lazarus.freepascal.org/Anchor_Docking (listed in search; not read), and the open overlap issue https://gitlab.com/freepascal.org/lazarus/lazarus/-/issues/39923 (listed; not read)
- Graphics32 installation (Lazarus support since 1.9): https://graphics32.github.io/Docs/Installation.htm
- Mustangpeak EasyListview (Delphi-only forks): https://github.com/pyscripter/MustangpeakEasyListView and https://github.com/TurboPack/MustangpeakEasyListview
- Lazarus 4.8 announcement (2026-06-11): https://lists.freepascal.org/pipermail/fpc-other/2026-June.txt
- lazarus_7zip candidate: https://github.com/pascalvault/lazarus_7zip (fetch refused; seen only as a search result)
- Repo measurements: `git` clone of `master` (commit 7e8658b), 2026-11-04.
