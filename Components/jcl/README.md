# JCL (JEDI Code Library), runtime subset

Utility units from the JEDI Code Library. CubicAdventurer names six of them
directly (JclBase, JclStrings, JclMime, JclResources, JclFileUtils, JclCompression);
the others here are what those six pull in.

This is a SUBSET of JCL (32 of about 500 units), not the whole library. The list was
computed by following uses clauses from the program's sources; see "Units" below.
Recompute it if the program starts using another JCL unit.

- Upstream: https://github.com/project-jedi/jcl
- Commit: cf16d5d31 (2026-11-13, upstream master at the time of copying)
- Folder layout preserved from upstream: jcl/source/<common|windows>,
  jcl/source/include.
- License: MPL 1.1 (LICENSE.txt), EXCEPT three units that are other people's code,
  bundled by JCL and kept here with their own notices:
    common/bzip2.pas    bzip2, Julian Seward      LICENSE-BZIP2.txt
    common/zlibh.pas    zlib, Gailly and Adler    LICENSE-ZLIB.txt
    windows/sevenzip.pas 7-Zip interface, Igor Pavlov   LICENSE-SEVENZIP.txt (LGPL)
- jcld37win32.inc and jcld37win64.inc are copies of jcl.template.inc under the names
  jcl.inc expects for Delphi 13, Win32 and Win64. Upstream never tracks these files;
  the JCL installer normally creates them. They contain no machine-specific settings.
- DELIBERATE CHANGE (ours), line 111 of both: `ZLIB_RTL` is defined, so JCL uses Delphi's
  own zlib (System.ZLib) instead of linking JCL's 11 zlib .obj files. JCL documents this
  switch as "DXE2 and newer only". Apart from that one line, both files are the template.
  bzip2 has no RTL equivalent and still needs JCL's .obj files; those 14 (7 per platform)
  are bundled under `source/windows/obj/bzip2/<win32|win64>/`, at the relative path the
  `{$LINK}` directives in `common/bzip2.pas` expect.
- jcl.template.inc is kept only as the origin of those two files; no unit includes it.
- Not copied: everything else in JCL (experts, install, packages, docs, examples,
  the units for Free Pascal and other compilers).
- Units reached only under Free Pascal (JwaWinNT, JwaPsApi, JwaTlHelp32) are NOT
  included. They would be needed for a Lazarus port.

Search path (unit): source/common, source/windows. Include path: source/include.

## Units (32)

common:
  bzip2, Jcl8087, JclAnsiStrings, JclBase, JclCharsets, JclCompression,
  JclDateTime, JclFileUtils, JclIniFiles, JclLogic, JclMath, JclMime, JclResources,
  JclRTTI, JclSimpleXml, JclStreams, JclStringConversions, JclStrings, JclSynch,
  JclSysInfo, JclSysUtils, JclUnicode, JclUnitVersioning, JclWideStrings, zlibh
windows:
  JclConsole, JclRegistry, JclSecurity, JclShell, JclWin32, sevenzip, Snmp

## Resource files

  source/common/JclUnicode.res  the Unicode database compiled into JclUnicode.pas
                        (`{$R JclUnicode.res}`). Requires no edit: jcl.inc defaults
                        to UNICODE_RAW_DATA, so this resource is the one loaded.

## Include files

  jcl.inc              pulled in by all 32 units; chooses one version include by compiler
  windowsonly.inc      used by 7 units
  crossplatform.inc    used by 3 units
  jcld37win32.inc      generated: copy of the template, for Delphi 13 Win32
  jcld37win64.inc      generated: copy of the template, for Delphi 13 Win64
  jcl.template.inc     origin of the two above
