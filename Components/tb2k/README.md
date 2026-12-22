# Toolbar2000 (fetched, not bundled)

This folder carries the **recipe** for Toolbar2000 (TB2K), not its source.
TB2K is licensed **GPL or commercial**, so its source cannot be committed to
this MPL project. Instead `fetch.sh` (Git Bash) or `fetch.ps1` (PowerShell)
downloads the pinned upstream archive, verifies it, and applies the SpTBXLib
patch locally; the result (`source/`,
`packages/`, the licences and the zip) is git-ignored.

## Run

Git Bash:

```
bash Components/tb2k/fetch.sh
```

Windows PowerShell (or cmd):

```
powershell -ExecutionPolicy Bypass -File Components\tb2k\fetch.ps1
Components\tb2k\fetch.cmd
```

The Bash version needs Git Bash (`curl`, `sha256sum`, `patch` are built in;
the zip is extracted with Windows' own `tar.exe`, falling back to `unzip`,
`bsdtar` or Python's `zipfile` only if needed). The PowerShell version needs
Windows PowerShell 5.1+ and Git (for `git apply`); it uses the built-in
archive and hash cmdlets. Run either after a fresh clone and before building
the `tb2k_d12` / `tb2kdsgn_d12` packages.

## What it does

1. Downloads <https://jrsoftware.org/download/tb2k.zip> (pinned to the 2.2.2
   bytes below) into this folder, unless the archive is already here. The
   archive is temporary: it is removed again after a successful patch.
2. Verifies SHA-256:
   `0f3a55d1c22a0498e02673de8ed9a5469935f09aea5b86f6fe08e49bc83c5ca3`
3. Extracts it, lays out `source/` and the two D12 packages in `packages/`, and
   copies the licences.
4. Applies the SpTBXLib TB2K patch,
   `Components/sptbxlib/patch/tb2kdiff.txt` (MPL, the delta SpTBXLib requires),
   into `source/` (with `patch` in Bash, `git apply` in PowerShell).
5. Applies the local `tb2k_win64_dproj.patch` to `packages/tb2k_d12.dproj`,
   enabling the Win64 platform alongside Win32 in the runtime package.

Both scripts are idempotent: if `source/TB2Acc.pas` already carries the patch
and `packages/tb2k_d12.dproj` enables Win64, they stop.

## Legal

- TB2K is **not** redistributed by this repository. Each user fetches it from
  the official source and uses it under their **own** TB2K licence (GPL or
  commercial).
- The SpTBXLib patch (`Components/sptbxlib/patch/tb2kdiff.txt`) is MPL 1.1 and
  is bundled with SpTBXLib.
- **Distribution caveat:** a *compiled binary* that links TB2K still has to
  satisfy TB2K's licence (GPL, or a commercial licence). Keeping TB2K out of the
  repository does not change that; it only keeps the *repository* MPL-clean.
