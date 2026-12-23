# CubicAdventurer: known issues, bugs and feature requests

This is the maintainer's working list. Reports from users arrive on the GitHub
[Issues](https://github.com/DerellLicht/CubicAdventurer/issues) page and are copied here
once confirmed. When an item is fixed, dropped or closed, move it to `HISTORY.md` (newest
first, with how it ended) and describe the fix in `CHANGELOG.md`.

Entry format: `CA-nnn  [bug|feature|task]  short title`, then a few lines of detail.
Numbers are never reused (highest used so far: CA-150). The exception is CA-051 to CA-059,
which were reused before 2026-10-30; `HISTORY.md` labels those.

Last updated: 2026-12-14 (version 1.13 in progress).

## Open bugs and gaps

**CA-146 [documents] Tips & Tricks - document `settings.path`  
  the Tips entry should cover both cases: the installed copy (file points to %APPDATA%) and local use (.\ or no file), plus the warning about upgrades. 

## Checks still owed

- **CA-150 [bug] "Highlight row completely" seems to do nothing (GitHub #51).** Hover over the box in
  Options: the tooltip should appear. In Details view, a selected row should be highlighted all across.

- **CA-149 [bug] "Show gridlines" seems to do nothing (GitHub #52).** Hover over the box in Options:
  the tooltip "Applies to Details view only" should appear.

- **CA-145 [task] Scaling-change warning (GitHub #45).** Build, then change the Windows scaling with
  the program open: a warning should appear, each time. It should not appear at a normal start. The cause of
  the oversized panels in `layout.xml` is not fixed; restarting is the workaround.

## Wishlist

Nice-to-have ideas, taken up when there is no bug list to work on.

(none at the moment)

## Deferred (not started)

- **CA-106 [feature] Language files changed by the user miss our later fixes.** To be considered
  later (Derell, 2026-11-28). For now the installer keeps a changed file as it is, so it gets none
  of our later corrections to that language, and new program text appears in English.
  Why it is tricky (Derell, 2026-11-28):
  - A user's own update may be sent to us and become the official file. Replacing their copy would
    then be fine, but the installer cannot tell that this is the case.
  - Our updated file may have only some strings translated, while the user has edited the same file.
    That needs a merge, including strings that both sides translated differently.  
    
  **On hold until someone actually produces a translation file** (in his experience many ask for
  them, but few type in all the strings).
- **CA-127 [feature] 64-bit (Win64) build** (user request, 2026-12-03). CA is a 32-bit program; it runs on 64-bit Windows, and Derell considers 32-bit enough
  for his own use. Not scheduled. Notes for anyone who wants to take it on:
  - **What a user would gain.** A 32-bit program can only load 32-bit shell extensions, so right-click
    menu entries and icon overlays installed only in 64-bit form (common today) are missing from CA's
    file lists. A 32-bit program also gets Windows' redirected view of `C:\Windows\System32` (it shows
    `SysWOW64`); CA has a setting for this, but it is switched off in code (`Main.pas`, Wow64Enabled).
    Memory use is not a reason: CA is far below the 32-bit limit. A 64-bit build would not fix the
    display scaling problems; that is CA-022.
  - **Toolchain.** The project has a Win64 platform entry, disabled (`CubicAdventurer.dproj`). Delphi 13
    Community Edition is expected to include the Win64 compiler; confirm with Project > Target
    Platforms > Add.
  - **Libraries (the main work).** Every library in `Build_instructions.md` has to be built and installed
    a second time for Win64, with its own Win64 library paths. JCL and JVCL are the big job: in the
    Community Edition they are built by hand in the IDE (JVCL is about 3 million lines). Toolbar2000
    needs its patch step again. All of these libraries are believed to support Win64 in their current
    versions, but none has been tried here. The patched copies in `Source/Components` (Mustangpeak,
    fcl-xml, DirectX headers, CubicCore, SpSkins, FindFile) must compile too; a quick search found no
    pointer-to-integer casts in them.
  - **Code that breaks in 64-bit** (pointers are 8 bytes, Integer/Longint/Cardinal stay 4). Found by
    search on 2026-12-03, not a complete list; the compiler's truncation warnings will show the rest:
    - `CE_Classes.pas` and `dCE_Input.pas` replace a window procedure with `SetWindowLong`/`GetWindowLong`
      and `Longint(...)`; must become `SetWindowLongPtr`/`GetWindowLongPtr` with `LONG_PTR`, or the
      program crashes.
    - `fCV_SumatraPDF.pas` passes `Longint(Self)` and `Longint(@fBookmarksWindow)` as the `LPARAM` of
      `EnumWindows`/`EnumChildWindows`; use `LPARAM(...)`.
    - `WMPLib_TLB.pas` (generated Windows Media Player type library) computes an offset with
      `Cardinal(@...) - Cardinal(Self)`; regenerate the unit or use `NativeUInt`.
    - About 14 places store something in a control's `Tag` through an `Integer(...)` cast; check
      each one that holds a pointer or object (`Tag` itself is already pointer-sized).
    - No inline assembler is used in live code (`ControlResizeBugFix.pas` has some, but it is
      commented out of the project).
  - **7-Zip.** The shipped `7z.dll` is 32-bit; a 64-bit build needs the 64-bit `7z.dll` from the same
    7-Zip version (the archive view loads it from the program folder).
  - **Media preview.** The Quick View player uses Windows Media Player and DirectShow. Both exist in
    64-bit Windows, but a user's extra codecs must also be installed in 64-bit form or some files will
    not play in the 64-bit build.
  - **Packaging.** A second installer (Inno Setup 64-bit mode, installs to `Program Files`, not
    `Program Files (x86)`) and a second zip; `make dist`/`make release`, the Scoop manifest and
    distribution site listings each need a 64-bit entry. Both builds would share the settings in
    `%APPDATA%\CubicAdventurer`, which should be fine but must be tested.
  - **Testing.** Every release would have to be tried in both builds.
  - CA-021 was dropped "due to library conflicts", with no more detail recorded. Since the libraries
    appear to support Win64, the real cost looks like the library rebuild, the packaging and the
    doubled testing above.

- **CA-086 [bug] Turning the tray icon on disables the taskbar button's window previews.** Found by
  Derell on 2026-11-12 while testing CA-081. With the tray icon off and several windows open,
  hovering the CubicAdventurer taskbar button shows a preview of every window, and one can be
  clicked to pick it. With the tray icon on, the hover shows nothing at all, and the taskbar button
  is not drawn as active even when its window is. Derell did not click the button to see if anything
  else happens. Cause not investigated (the tray component, `TJvTrayIcon` with Visibility
  `tvVisibleTaskBar, tvVisibleTaskList`, is only a suspect, unverified). Derell decided on
  2026-11-12 to give up on the tray icon, which he finds of little use; if a user who relies on
  the tray reports this or feels strongly about it, take it up then. The tray icon itself still
  works for each window (tip, left click, menu).

- **CA-121 [feature] Give stretched tabs a readable minimum width** (Derell, 2026-12-01). With
  one row and "Fit tabs to labels" unticked, the bar's width is divided among all the tabs (there
  is a maximum width but in practice no minimum), so with many tabs the names are cut to
  uselessness. Idea: a reasonable minimum width, with the scroll arrows once the tabs no longer
  fit. This means changing the scroll-arrow code in `CE_SpTabBar.pas`. Low priority: ticking "Fit
  tabs to labels" or using multiple rows avoids it. Moved from Wishlist to
  Deferred on 2026-12-03: Derell sees no need for it now that multiple rows are supported.

## Misc tasks

(none at the moment)

## Maintenance (internal)

(none at the moment)
