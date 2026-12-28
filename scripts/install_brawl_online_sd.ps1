<#
.SYNOPSIS
    Installs the Mewtwo Cosmic Chowder FULL skins (with dynamic MotionEtc animations)
    directly into Brawl Online's sd.raw, with automatic one-time backup and restore.

.DESCRIPTION
    Because Brawl Online has no slot 06, Event Horizon installs to slot 04, Pink Stardust
    to slot 05, and Deep Space (All3 mode only) temporarily replaces slot 03.
    Brawl Online's native MenSelchrFaceB270.brres (15 entries, preserving Armored Mewtwo .277)
    and StockFaceTex.brres are patched in place without overwriting other costumes
    (requires Python + Pillow + numpy for portrait/stock patching).

.EXAMPLE
    .\scripts\install_brawl_online_sd.ps1 -Mode EH_PS
    .\scripts\install_brawl_online_sd.ps1 -Mode All3
    .\scripts\install_brawl_online_sd.ps1 -Mode Restore
#>
param(
    [ValidateSet('All3','EH_PS','Restore')][string]$Mode = 'All3',
    [string]$SdRawPath = (Join-Path $env:APPDATA 'Brawl Online\netplay\User\Wii\sd.raw'),
    [string]$BackupDir = (Join-Path $env:APPDATA 'Brawl Online\netplay\User\Wii\backup_mewtwochowder'),
    [string]$DriveLetter = 'Z',
    [switch]$SkipPortraits,
    [switch]$DryRun
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path $SdRawPath)) {
    throw "Brawl Online sd.raw not found: $SdRawPath (pass -SdRawPath explicitly)."
}
if (-not (Get-Command imdisk -ErrorAction SilentlyContinue)) {
    throw "ImDisk is required to mount sd.raw. Install ImDisk Toolkit (https://sourceforge.net/projects/imdisk-toolkit/ or 'winget install -e --id ImDisk.ImDiskToolkit') and re-run."
}

$running = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match 'Dolphin|WiiCompiled|Emissary' }
if ($running) {
    throw "Please close Brawl Online / WiiCompiled / Dolphin before writing to sd.raw ($($running.ProcessName -join ', '))."
}

$relBackup = @(
    'project+\pf\fighter\mewtwo\FitMewtwo03.pac',
    'project+\pf\fighter\mewtwo\FitMewtwo04.pac',
    'project+\pf\fighter\mewtwo\FitMewtwo05.pac',
    'project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac',
    'project+\pf\info\portrite\InfFace1354.brres',
    'project+\pf\info\portrite\InfFace1355.brres',
    'project+\pf\info\portrite\InfFace1356.brres',
    'project+\pf\menu\common\char_bust_tex\MenSelchrFaceB270.brres',
    'project+\pf\menu\common\StockFaceTex.brres'
)

function Write-FileThrough([string]$src, [string]$dst) {
    $dir = Split-Path -Parent $dst
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $bytes = [IO.File]::ReadAllBytes($src)
    $fs = New-Object IO.FileStream($dst, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None, 65536, [IO.FileOptions]::WriteThrough)
    try { $fs.Write($bytes, 0, $bytes.Length); $fs.Flush($true) } finally { $fs.Dispose() }
}

function Find-Python {
    foreach ($cmd in @('py','python3','python')) {
        $c = Get-Command $cmd -ErrorAction SilentlyContinue | Where-Object { $_.Source -notmatch 'WindowsApps' } | Select-Object -First 1
        if ($c) { return $c.Source }
    }
    return $null
}

$mount = "${DriveLetter}:"
$verifyDrive = 'Y:'
if ($DryRun) {
    Write-Output "[DRY-RUN] Mode=$Mode | sd.raw=$SdRawPath | backup=$BackupDir | SkipPortraits=$SkipPortraits"
    return
}

if ($Mode -eq 'Restore') {
    if (-not (Test-Path $BackupDir)) { throw "No backup found in $BackupDir" }
    if (Test-Path "$mount\") { imdisk -D -m $mount | Out-Null; Start-Sleep -Milliseconds 300 }
    imdisk -a -f $SdRawPath -m $mount -o rw
    if ($LASTEXITCODE -ne 0) { throw "ImDisk mount failed ($LASTEXITCODE)" }
    $restored = @()
    try {
        foreach ($rel in $relBackup) {
            $src = Join-Path $BackupDir (Split-Path -Leaf $rel)
            if (Test-Path $src) {
                Write-FileThrough $src (Join-Path "$mount\" $rel)
                $restored += @{ Src = $src; Rel = $rel }
                Write-Output "Restored: $rel"
            }
        }
    } finally { imdisk -D -m $mount }
    if ($restored.Count -gt 0) {
        Start-Sleep -Milliseconds 300
        if (Test-Path "$verifyDrive\") { imdisk -D -m $verifyDrive | Out-Null; Start-Sleep -Milliseconds 200 }
        imdisk -a -f $SdRawPath -m $verifyDrive -o ro
        try {
            foreach ($r in $restored) {
                if ((Get-FileHash $r.Src -Algorithm SHA256).Hash -ne (Get-FileHash (Join-Path "$verifyDrive\" $r.Rel) -Algorithm SHA256).Hash) {
                    throw "SHA-256 mismatch after restore: $($r.Rel)"
                }
            }
            Write-Output "RESTORE VERIFIED ($($restored.Count) files, SHA-256 OK)."
        } finally { imdisk -D -m $verifyDrive }
    }
    return
}

# 1. One-time backup of original Brawl Online files
New-Item -ItemType Directory -Path $BackupDir -Force | Out-Null
$tmpDir = Join-Path $env:TEMP 'mewtwochowder_bo_work'
if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force }
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

try {
    if (Test-Path "$mount\") { imdisk -D -m $mount | Out-Null; Start-Sleep -Milliseconds 300 }
    imdisk -a -f $SdRawPath -m $mount -o ro
    if ($LASTEXITCODE -ne 0) { throw "ImDisk read-only mount failed ($LASTEXITCODE)" }
    try {
        foreach ($rel in $relBackup) {
            $dstBk = Join-Path $BackupDir (Split-Path -Leaf $rel)
            $srcSd = Join-Path "$mount\" $rel
            if ((Test-Path $srcSd) -and -not (Test-Path $dstBk)) {
                Copy-Item $srcSd $dstBk
                Write-Output "Created original backup: $(Split-Path -Leaf $rel)"
            }
        }
    } finally { imdisk -D -m $mount }

    # 2. Full files to install
    $plan = @(
        @{ Src = Join-Path $repoRoot 'dist\EventHorizon\Complete\project+\pf\fighter\mewtwo\FitMewtwo04.pac';        Rel = 'project+\pf\fighter\mewtwo\FitMewtwo04.pac' },
        @{ Src = Join-Path $repoRoot 'dist\PinkStardust\Complete\project+\pf\fighter\mewtwo\FitMewtwo05.pac';        Rel = 'project+\pf\fighter\mewtwo\FitMewtwo05.pac' },
        @{ Src = Join-Path $repoRoot 'dist\All3\project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac';                  Rel = 'project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac' },
        @{ Src = Join-Path $repoRoot 'dist\EventHorizon\Complete\project+\pf\info\portrite\InfFace1355.brres';       Rel = 'project+\pf\info\portrite\InfFace1355.brres' },
        @{ Src = Join-Path $repoRoot 'dist\PinkStardust\Complete\project+\pf\info\portrite\InfFace1356.brres';       Rel = 'project+\pf\info\portrite\InfFace1356.brres' }
    )
    if ($Mode -eq 'All3') {
        $plan += @{ Src = Join-Path $repoRoot 'dist\DeepSpace\Complete\project+\pf\fighter\mewtwo\FitMewtwo06.pac';  Rel = 'project+\pf\fighter\mewtwo\FitMewtwo03.pac' }
        $plan += @{ Src = Join-Path $repoRoot 'dist\DeepSpace\Complete\project+\pf\info\portrite\InfFace1357.brres'; Rel = 'project+\pf\info\portrite\InfFace1354.brres' }
    }

    # 3. Safe in-place patch of native BO CSP (.274/.275/.276) & Stock icons (1354/1355/1356)
    if (-not $SkipPortraits) {
        $pyExe = Find-Python
        if ($pyExe) {
            $cspIn  = Join-Path $BackupDir 'MenSelchrFaceB270.brres'
            $stkIn  = Join-Path $BackupDir 'StockFaceTex.brres'
            $cspOut = Join-Path $tmpDir 'MenSelchrFaceB270.brres'
            $stkOut = Join-Path $tmpDir 'StockFaceTex.brres'
            $pyArgs = @(
                (Join-Path $PSScriptRoot 'patch_bo_portraits.py'),
                '--csp-in', $cspIn, '--csp-out', $cspOut,
                '--stock-in', $stkIn, '--stock-out', $stkOut,
                '--repo-root', $repoRoot
            )
            if ($Mode -eq 'All3') { $pyArgs += '--include-dp' }
            & $pyExe @pyArgs
            if ($LASTEXITCODE -eq 0) {
                $plan += @{ Src = $cspOut; Rel = 'project+\pf\menu\common\char_bust_tex\MenSelchrFaceB270.brres' }
                $plan += @{ Src = $stkOut; Rel = 'project+\pf\menu\common\StockFaceTex.brres' }
            } else {
                Write-Warning "Portrait/stock patching skipped (install dependencies with: pip install pillow numpy)."
            }
        } else {
            Write-Warning "Python not found: models and MotionEtc installed, native portraits/stock icons left untouched."
        }
    }

    # 4. WriteThrough copy + read-only SHA-256 verification
    Start-Sleep -Milliseconds 300
    imdisk -a -f $SdRawPath -m $mount -o rw
    if ($LASTEXITCODE -ne 0) { throw "ImDisk read-write mount failed ($LASTEXITCODE)" }
    try {
        foreach ($f in $plan) {
            if (-not (Test-Path $f.Src)) { throw "Missing source file: $($f.Src)" }
            Write-FileThrough $f.Src (Join-Path "$mount\" $f.Rel)
            Write-Output ("Wrote: {0} ({1:N0} B)" -f $f.Rel, (Get-Item $f.Src).Length)
        }
    } finally { imdisk -D -m $mount }

    Start-Sleep -Milliseconds 300
    if (Test-Path "$verifyDrive\") { imdisk -D -m $verifyDrive | Out-Null; Start-Sleep -Milliseconds 200 }
    imdisk -a -f $SdRawPath -m $verifyDrive -o ro
    try {
        foreach ($f in $plan) {
            if ((Get-FileHash $f.Src -Algorithm SHA256).Hash -ne (Get-FileHash (Join-Path "$verifyDrive\" $f.Rel) -Algorithm SHA256).Hash) {
                throw "SHA-256 mismatch: $($f.Rel)"
            }
            Write-Output "VERIFIED SHA-256 OK: $($f.Rel)"
        }
    } finally { imdisk -D -m $verifyDrive }

    Write-Output "`nDone [$Mode]! Original backup kept in: $BackupDir"
    Write-Output "To restore originals: .\scripts\install_brawl_online_sd.ps1 -Mode Restore"
} finally {
    if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
}
