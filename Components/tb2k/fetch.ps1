#Requires -Version 5.1
<#
.SYNOPSIS
    Fetch, verify and patch Toolbar2000 for SpTBXLib (Windows PowerShell).

.DESCRIPTION
    Windows counterpart of fetch.sh. Downloads the pinned upstream archive,
    verifies its SHA-256, lays out source/ and packages/, and applies the
    SpTBXLib TB2K patch. Git is required to apply the patch.

.PARAMETER Destination
    Folder to receive source/ and packages/. Defaults to this script's folder.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File Components\tb2k\fetch.ps1
#>
[CmdletBinding()]
param(
    [string]$Destination
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$tb2kUrl     = 'https://jrsoftware.org/download/tb2k.zip'
$tb2kSha256  = '0f3a55d1c22a0498e02673de8ed9a5469935f09aea5b86f6fe08e49bc83c5ca3'
$tb2kZipName = 'tb2k-2.2.2.zip'

$scriptDir = $PSScriptRoot
if (-not $scriptDir) {
    $scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
}
$repoRoot  = Split-Path (Split-Path $scriptDir -Parent) -Parent
$patchFile = Join-Path $repoRoot 'Components\sptbxlib\patch\tb2kdiff.txt'
$packagesPatchFile = Join-Path $scriptDir 'tb2k_win64_dproj.patch'
$zipPath   = Join-Path $scriptDir $tb2kZipName

function Say([string]$message) { Write-Host $message }
function Die([string]$message) { throw $message }

$tmp = $null
try {
    if ([string]::IsNullOrWhiteSpace($Destination)) {
        $Destination = $scriptDir
    }
    $dest     = [IO.Path]::GetFullPath($Destination)
    $sentinel = Join-Path $dest 'source\TB2Acc.pas'
    $packagesProj = Join-Path $dest 'packages\tb2k_d12.dproj'

    # Idempotent: the patched tree already has the marker in TB2Acc.pas.
    if (Test-Path -LiteralPath $sentinel) {
        if ((Select-String -LiteralPath $sentinel -Pattern 'Robert XE4' -Quiet) -and
            (Test-Path -LiteralPath $packagesProj) -and
            (Select-String -LiteralPath $packagesProj -Pattern 'TargetedPlatforms' -Quiet)) {
            Say "Toolbar2000 already fetched and patched in: $dest"
            return
        }
    }

    if (-not (Test-Path -LiteralPath $patchFile)) {
        Die "SpTBXLib patch not found: $patchFile"
    }
    if (-not (Test-Path -LiteralPath $packagesPatchFile)) {
        Die "TB2K package patch not found: $packagesPatchFile"
    }
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Die 'git not found (needed to apply the SpTBXLib patch)'
    }
    if (-not (Get-Command Expand-Archive -ErrorAction SilentlyContinue)) {
        Die 'Expand-Archive not found (PowerShell 5.1 or later is required)'
    }

    if (-not (Test-Path -LiteralPath $zipPath)) {
        Say "Downloading $tb2kUrl"
        if ($PSVersionTable.PSVersion.Major -lt 6) {
            [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -Uri $tb2kUrl -OutFile $zipPath -UseBasicParsing
        }
        else {
            Invoke-WebRequest -Uri $tb2kUrl -OutFile $zipPath
        }
    }

    $got = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($got -ne $tb2kSha256) {
        Die @"
SHA-256 mismatch for $zipPath
  got:      $got
  expected: $tb2kSha256
jrsoftware may have updated tb2k.zip. Update the pin in this script deliberately.
"@
    }

    $tmp = Join-Path ([IO.Path]::GetTempPath()) ('tb2k-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $tmp | Out-Null
    Expand-Archive -LiteralPath $zipPath -DestinationPath $tmp -Force

    $src = Join-Path $tmp 'Source'
    if (-not (Test-Path -LiteralPath $src)) {
        Die 'unexpected archive layout: no Source/ folder'
    }

    Say "Laying out patched Toolbar2000 in: $dest"
    foreach ($sub in @('source', 'packages')) {
        $path = Join-Path $dest $sub
        if (Test-Path -LiteralPath $path) {
            Remove-Item -LiteralPath $path -Recurse -Force
        }
    }
    $sourceDir   = Join-Path $dest 'source'
    $packagesDir = Join-Path $dest 'packages'
    New-Item -ItemType Directory -Path $sourceDir -Force | Out-Null
    New-Item -ItemType Directory -Path $packagesDir -Force | Out-Null
    Get-ChildItem -LiteralPath $src -Force |
        Copy-Item -Destination $sourceDir -Recurse -Force

    foreach ($name in @(
            'tb2k_d12.dpk', 'tb2k_d12.dproj', 'tb2k_d12.res',
            'tb2kdsgn_d12.dpk', 'tb2kdsgn_d12.dproj', 'tb2kdsgn_d12.res')) {
        $file = Join-Path $tmp "Packages\$name"
        if (Test-Path -LiteralPath $file) {
            Copy-Item -LiteralPath $file -Destination $packagesDir
        }
    }
    foreach ($name in @('LICENSE.txt', 'TB2k-LICENSE.txt', 'GPL-LICENSE.txt', 'README.txt')) {
        $file = Join-Path $tmp $name
        if (Test-Path -LiteralPath $file) {
            Copy-Item -LiteralPath $file -Destination $dest
        }
    }

    Say 'Applying SpTBXLib TB2K patch'
    Push-Location $sourceDir
    try {
        git apply --binary --whitespace=nowarn -p0 $patchFile
        if ($LASTEXITCODE -ne 0) {
            Die "git apply failed (exit $LASTEXITCODE)"
        }
    }
    finally {
        Pop-Location
    }

    if (-not (Select-String -LiteralPath $sentinel -Pattern 'Robert XE4' -Quiet)) {
        Die "patch did not apply (marker 'Robert XE4' missing in TB2Acc.pas)"
    }

    Say 'Applying Toolbar2000 Win64 package patch'
    Push-Location $packagesDir
    try {
        git apply --binary --whitespace=nowarn -p0 $packagesPatchFile
        if ($LASTEXITCODE -ne 0) {
            Die "git apply failed for package patch (exit $LASTEXITCODE)"
        }
    }
    finally {
        Pop-Location
    }
    $packagesProj = Join-Path $packagesDir 'tb2k_d12.dproj'
    if (-not (Select-String -LiteralPath $packagesProj -Pattern 'TargetedPlatforms' -Quiet)) {
        Die "package patch did not apply (TargetedPlatforms missing in tb2k_d12.dproj)"
    }

    # The archive is only an intermediate artifact; free it on success.
    Remove-Item -LiteralPath $zipPath -Force
    Say "Done. Patched Toolbar2000 is in $sourceDir and $packagesDir"
}
catch {
    [Console]::Error.WriteLine('ERROR: ' + $_.Exception.Message)
    exit 1
}
finally {
    if ($tmp -and (Test-Path -LiteralPath $tmp)) {
        Remove-Item -LiteralPath $tmp -Recurse -Force
    }
}
