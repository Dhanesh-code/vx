# Copyright (c) 2026 Dhanesh Singh. All Rights Reserved.
# User-level Windows installer for vx (no admin required).
param(
    [string]$Version = "latest",
    [string]$Repo = "Dhanesh-code/vx",
    [string]$InstallDir = (Join-Path $env:LOCALAPPDATA "Programs\VortexVX")
)

$ErrorActionPreference = "Stop"
$asset = "vx-windows-x86_64.zip"
$base = if ($Version -eq "latest") {
    "https://github.com/$Repo/releases/latest/download"
} else {
    "https://github.com/$Repo/releases/download/$Version"
}

$tmp = Join-Path $env:TEMP ("vx-install-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    $zipPath = Join-Path $tmp $asset
    $sumPath = Join-Path $tmp "SHA256SUMS.txt"
    Write-Host "Downloading $asset..."
    Invoke-WebRequest -Uri "$base/$asset" -OutFile $zipPath -UseBasicParsing
    Invoke-WebRequest -Uri "$base/SHA256SUMS.txt" -OutFile $sumPath -UseBasicParsing

    $expected = (Get-Content $sumPath | Where-Object { $_ -match [regex]::Escape($asset) } | Select-Object -First 1)
    if (-not $expected) { throw "Checksum entry missing for $asset in SHA256SUMS.txt" }
    $expectedHash = ($expected -split "\s+")[0].ToLowerInvariant()
    $actualHash = (Get-FileHash -Path $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualHash -ne $expectedHash) {
        throw "SHA-256 mismatch! expected=$expectedHash actual=$actualHash"
    }
    Write-Host "SHA-256 verified OK."

    New-Item -ItemType Directory -Force -Path $InstallDir | Out-Null
    Expand-Archive -Path $zipPath -DestinationPath $InstallDir -Force
    $vxExe = Join-Path $InstallDir "vx.exe"
    if (-not (Test-Path $vxExe)) { throw "vx.exe not found inside archive" }
    & $vxExe install-path
    Write-Host "Installed vx to $InstallDir"
    Write-Host "Restart your terminal or MCP client, then run: vx --version"
} finally {
    Remove-Item -Path $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
