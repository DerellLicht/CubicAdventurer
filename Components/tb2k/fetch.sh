#!/usr/bin/env bash
# Fetch, verify and patch Toolbar2000 for SpTBXLib.
#
# Toolbar2000 source is NOT part of this repository (it is GPL-or-commercial;
# see README.md). This script downloads the pinned upstream archive, verifies
# its SHA-256, extracts it, and applies the SpTBXLib TB2K patch (the MPL delta
# shipped with SpTBXLib). The result lands in this folder (source/, packages/)
# and is git-ignored.
#
# Usage:  bash Components/tb2k/fetch.sh [DEST_DIR]
# Windows PowerShell: fetch.ps1 (or fetch.cmd) does the same job.
# Run it from anywhere; it locates the repo relative to its own path.
# Idempotent: does nothing if the patched tree is already present.

set -euo pipefail

TB2K_URL="https://jrsoftware.org/download/tb2k.zip"
TB2K_SHA256="0f3a55d1c22a0498e02673de8ed9a5469935f09aea5b86f6fe08e49bc83c5ca3"
TB2K_ZIP_NAME="tb2k-2.2.2.zip"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
PATCH_FILE="$REPO_ROOT/Components/sptbxlib/patch/tb2kdiff.txt"
PACKAGES_PATCH_FILE="$SCRIPT_DIR/tb2k_win64_dproj.patch"
DEST="${1:-$SCRIPT_DIR}"
ZIP_PATH="$SCRIPT_DIR/$TB2K_ZIP_NAME"
SENTINEL="$DEST/source/TB2Acc.pas"

say()  { printf '%s\n' "$*"; }
die()  { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

extract_zip() {
  local zip="$1" dest="$2"
  # Windows 10+ ships bsdtar, which reads .zip; Git Bash's GNU tar cannot.
  # Prefer it so a clean machine needs no Python or unzip.
  local wtar="/c/Windows/System32/tar.exe"
  if [ -x "$wtar" ]; then "$wtar" -xf "$zip" -C "$dest"; return; fi
  if command -v unzip   >/dev/null 2>&1; then unzip -q "$zip" -d "$dest"; return; fi
  if command -v bsdtar  >/dev/null 2>&1; then bsdtar -xf "$zip" -C "$dest"; return; fi
  if command -v py      >/dev/null 2>&1; then py -3 -m zipfile -e "$zip" "$dest"; return; fi
  if command -v python3 >/dev/null 2>&1; then python3 -m zipfile -e "$zip" "$dest"; return; fi
  if command -v python  >/dev/null 2>&1; then python  -m zipfile -e "$zip" "$dest"; return; fi
  die "need Windows tar.exe, unzip, or Python to extract the archive"
}

command -v curl      >/dev/null 2>&1 || die "curl not found (Git Bash provides it)"
command -v sha256sum >/dev/null 2>&1 || die "sha256sum not found"
command -v patch     >/dev/null 2>&1 || die "patch not found (Git Bash provides it)"
[ -f "$PATCH_FILE" ] || die "SpTBXLib patch not found: $PATCH_FILE"
[ -f "$PACKAGES_PATCH_FILE" ] || die "TB2K package patch not found: $PACKAGES_PATCH_FILE"

if [ -f "$SENTINEL" ] && grep -q 'Robert XE4' "$SENTINEL" 2>/dev/null \
   && [ -f "$DEST/packages/tb2k_d12.dproj" ] \
   && grep -q 'TargetedPlatforms' "$DEST/packages/tb2k_d12.dproj" 2>/dev/null; then
  say "Toolbar2000 already fetched and patched in: $DEST"
  exit 0
fi

if [ ! -f "$ZIP_PATH" ]; then
  say "Downloading $TB2K_URL"
  curl -fL --output "$ZIP_PATH" "$TB2K_URL" || die "download failed"
fi

GOT="$(sha256sum "$ZIP_PATH" | awk '{print $1}')"
if [ "$GOT" != "$TB2K_SHA256" ]; then
  die "SHA-256 mismatch for $ZIP_PATH
  got:      $GOT
  expected: $TB2K_SHA256
jrsoftware may have updated tb2k.zip. Update the pin in this script deliberately."
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
extract_zip "$ZIP_PATH" "$TMP"
[ -d "$TMP/Source" ] || die "unexpected archive layout: no Source/ folder"

say "Laying out patched Toolbar2000 in: $DEST"
rm -rf "$DEST/source" "$DEST/packages"
mkdir -p "$DEST/packages"
cp -R "$TMP/Source" "$DEST/source"
for f in tb2k_d12.dpk tb2k_d12.dproj tb2k_d12.res          tb2kdsgn_d12.dpk tb2kdsgn_d12.dproj tb2kdsgn_d12.res; do
  src="$TMP/Packages/$f"
  if [ -e "$src" ]; then cp "$src" "$DEST/packages/"; fi
done
for f in LICENSE.txt TB2k-LICENSE.txt GPL-LICENSE.txt README.txt; do
  if [ -e "$TMP/$f" ]; then cp "$TMP/$f" "$DEST/"; fi
done

say "Applying SpTBXLib TB2K patch"
( cd "$DEST/source" && patch -p0 --binary < "$PATCH_FILE" )

grep -q 'Robert XE4' "$DEST/source/TB2Acc.pas" \
  || die "patch did not apply (marker 'Robert XE4' missing in TB2Acc.pas)"

say "Applying Toolbar2000 Win64 package patch"
( cd "$DEST/packages" && patch -p0 --binary < "$PACKAGES_PATCH_FILE" )
grep -q 'TargetedPlatforms' "$DEST/packages/tb2k_d12.dproj" \
  || die "package patch did not apply (TargetedPlatforms missing in tb2k_d12.dproj)"
# The archive is only an intermediate artifact; free it on success. Re-fetching
# later (for example after deleting source/ and packages/) downloads it again.
rm -f "$ZIP_PATH"

say "Done. Patched Toolbar2000 is in $DEST/source and $DEST/packages"
