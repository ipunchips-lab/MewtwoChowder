<#
.SYNOPSIS
    Installs custom Project+ / Brawl Online skins directly into Brawl Online's sd.raw
    (plus native HD DX10 BC7 portraits when included), with automatic one-time backup and restore.

.DESCRIPTION
    Supports installing:
      - All4      : Event Horizon (04), Pink Stardust (05), Deep Space (replaces 03), Rainbow Rare GX (21 + HD)
      - RainbowGX : Rainbow Rare GX (slot 21) standalone + Wii/HD portraits (zero MotionEtc edits)
      - All3      : Cosmic Chowder Trio (Event Horizon 04, Pink Stardust 05, Deep Space 03)
      - EH_PS     : Event Horizon (04) + Pink Stardust (05) only
      - Restore   : Restores all backed-up original Brawl Online files and removes installed HD .dds overrides

.EXAMPLE
    .\scripts\install_brawl_online_sd.ps1 -Mode RainbowGX
    .\scripts\install_brawl_online_sd.ps1 -Mode All4
    .\scripts\install_brawl_online_sd.ps1 -Mode All3
    .\scripts\install_brawl_online_sd.ps1 -Mode EH_PS
    .\scripts\install_brawl_online_sd.ps1 -Mode Restore
#>
param(
    [ValidateSet('All4','RainbowGX','All3','EH_PS','Restore')][string]$Mode = 'All4',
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
    'project+\pf\fighter\mewtwo\FitMewtwo21.pac',
    'project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac',
    'project+\pf\info\portrite\InfFace1354.brres',
    'project+\pf\info\portrite\InfFace1355.brres',
    'project+\pf\info\portrite\InfFace1356.brres',
    'project+\pf\info\portrite\InfFace1358.brres',
    'project+\pf\menu\common\char_bust_tex\MenSelchrFaceB270.brres',
    'project+\pf\menu\common\StockFaceTex.brres'
)

$boNetplay = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $SdRawPath))
$hdTargetDirs = @(
    (Join-Path $boNetplay 'emissary-recomp\UserData\texture_replacements\RSBE01\LegacyTE\Character Cosmetics\Mewtwo'),
    (Join-Path $boNetplay 'emissary-recomp\playback\UserData\texture_replacements\RSBE01\LegacyTE\Character Cosmetics\Mewtwo'),
    (Join-Path $boNetplay 'User\Load\Textures\RSBE01-pplus\Project+ HD\LegacyTE\Character Cosmetics\Mewtwo')
)
$rgxHdSrcDir = Join-Path $repoRoot 'dist\RainbowGX\Complete\hd_textures'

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
    if (Test-Path $rgxHdSrcDir) {
        $ddsNames = Get-ChildItem $rgxHdSrcDir -Filter 'tex1_*.dds' | ForEach-Object { $_.Name }
        $removed = 0
        foreach ($hdDir in $hdTargetDirs) {
            if (Test-Path $hdDir) {
                foreach ($fn in $ddsNames) {
                    $p = Join-Path $hdDir $fn
                    if (Test-Path $p) { Remove-Item $p -Force; $removed++ }
                }
            }
        }
        if ($removed -gt 0) { Write-Output "Removed $removed Rainbow Rare GX HD .dds portrait override(s)." }
    }
    return
}

# 1. One-time backup of original Brawl Online files + grab current live BRRES for surgical patching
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
        # In RainbowGX-only mode, preserve any existing custom portraits already on sd.raw!
        if ($Mode -eq 'RainbowGX') {
            Copy-Item (Join-Path "$mount\" 'project+\pf\menu\common\char_bust_tex\MenSelchrFaceB270.brres') (Join-Path $tmpDir 'live_csp.brres')
            Copy-Item (Join-Path "$mount\" 'project+\pf\menu\common\StockFaceTex.brres') (Join-Path $tmpDir 'live_stk.brres')
        }
    } finally { imdisk -D -m $mount }

    # 2. Build install plan for selected mode
    $plan = @()
    if ($Mode -in @('All4','All3','EH_PS')) {
        $plan += @{ Src = Join-Path $repoRoot 'dist\EventHorizon\Complete\project+\pf\fighter\mewtwo\FitMewtwo04.pac';  Rel = 'project+\pf\fighter\mewtwo\FitMewtwo04.pac' }
        $plan += @{ Src = Join-Path $repoRoot 'dist\PinkStardust\Complete\project+\pf\fighter\mewtwo\FitMewtwo05.pac';  Rel = 'project+\pf\fighter\mewtwo\FitMewtwo05.pac' }
        $plan += @{ Src = Join-Path $repoRoot 'dist\All3\project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac';            Rel = 'project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac' }
        $plan += @{ Src = Join-Path $repoRoot 'dist\EventHorizon\Complete\project+\pf\info\portrite\InfFace1355.brres'; Rel = 'project+\pf\info\portrite\InfFace1355.brres' }
        $plan += @{ Src = Join-Path $repoRoot 'dist\PinkStardust\Complete\project+\pf\info\portrite\InfFace1356.brres'; Rel = 'project+\pf\info\portrite\InfFace1356.brres' }
    }
    if ($Mode -in @('All4','All3')) {
        $plan += @{ Src = Join-Path $repoRoot 'dist\DeepSpace\Complete\project+\pf\fighter\mewtwo\FitMewtwo06.pac';     Rel = 'project+\pf\fighter\mewtwo\FitMewtwo03.pac' }
        $plan += @{ Src = Join-Path $repoRoot 'dist\DeepSpace\Complete\project+\pf\info\portrite\InfFace1357.brres';    Rel = 'project+\pf\info\portrite\InfFace1354.brres' }
    }
    if ($Mode -in @('All4','RainbowGX')) {
        $plan += @{ Src = Join-Path $repoRoot 'dist\RainbowGX\Complete\project+\pf\fighter\mewtwo\FitMewtwo21.pac';     Rel = 'project+\pf\fighter\mewtwo\FitMewtwo21.pac' }
        $plan += @{ Src = Join-Path $repoRoot 'dist\RainbowGX\Complete\project+\pf\info\portrite\InfFace1358.brres';    Rel = 'project+\pf\info\portrite\InfFace1358.brres' }
    }

    # 3. Safe in-place patch of native BO CSP & Stock icons
    if (-not $SkipPortraits) {
        $pyExe = Find-Python
        if ($pyExe) {
            $cspIn  = if ($Mode -eq 'RainbowGX') { Join-Path $tmpDir 'live_csp.brres' } else { Join-Path $BackupDir 'MenSelchrFaceB270.brres' }
            $stkIn  = if ($Mode -eq 'RainbowGX') { Join-Path $tmpDir 'live_stk.brres' } else { Join-Path $BackupDir 'StockFaceTex.brres' }
            $cspOut = Join-Path $tmpDir 'MenSelchrFaceB270.brres'
            $stkOut = Join-Path $tmpDir 'StockFaceTex.brres'
            $pyArgs = @(
                (Join-Path $PSScriptRoot 'patch_bo_portraits.py'),
                '--csp-in', $cspIn, '--csp-out', $cspOut,
                '--stock-in', $stkIn, '--stock-out', $stkOut,
                '--repo-root', $repoRoot
            )
            if ($Mode -in @('All4','All3')) { $pyArgs += '--include-dp' }
            if ($Mode -eq 'All4')           { $pyArgs += '--include-rgx' }
            if ($Mode -eq 'RainbowGX')      { $pyArgs += '--only-rgx' }
            & $pyExe @pyArgs
            if ($LASTEXITCODE -eq 0) {
                $plan += @{ Src = $cspOut; Rel = 'project+\pf\menu\common\char_bust_tex\MenSelchrFaceB270.brres' }
                $plan += @{ Src = $stkOut; Rel = 'project+\pf\menu\common\StockFaceTex.brres' }
            } else {
                Write-Warning "Portrait/stock patching skipped (install dependencies with: pip install pillow numpy)."
            }
        } else {
            Write-Warning "Python not found: models installed, native Wii portraits/stock icons left untouched."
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

    # 5. Install native HD DX10 BC7 portraits for Rainbow Rare GX into Brawl Online HD texture folders
    if (($Mode -in @('All4','RainbowGX')) -and (-not $SkipPortraits) -and (Test-Path $rgxHdSrcDir)) {
        $ddsFiles = Get-ChildItem $rgxHdSrcDir -Filter 'tex1_*.dds'
        foreach ($hdDir in $hdTargetDirs) {
            if (Test-Path $hdDir) {
                foreach ($df in $ddsFiles) {
                    $dst = Join-Path $hdDir $df.Name
                    Copy-Item $df.FullName $dst -Force
                    if ((Get-FileHash $df.FullName -Algorithm SHA256).Hash -ne (Get-FileHash $dst -Algorithm SHA256).Hash) {
                        throw "HD .dds SHA-256 mismatch: $dst"
                    }
                }
                Write-Output "VERIFIED HD DX10 BC7 ($($ddsFiles.Count) .dds) -> $hdDir"
            }
        }
    }

    Write-Output "`nDone [$Mode]! Original backup kept in: $BackupDir"
    Write-Output "To restore originals: .\scripts\install_brawl_online_sd.ps1 -Mode Restore"
} finally {
    if (Test-Path $tmpDir) { Remove-Item $tmpDir -Recurse -Force -ErrorAction SilentlyContinue }
}
