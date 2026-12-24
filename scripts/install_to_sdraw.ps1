<#
.SYNOPSIS
    Copie les 4 fichiers du skin Mewtwo slot 5 (depuis dist\) dans une image sd.raw Project+FR
    en utilisant ImDisk + WriteThrough + verification via 7-Zip.

.EXAMPLE
    .\scripts\install_to_sdraw.ps1 -SdRawPath "C:\chemin\vers\sd.raw"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$SdRawPath,

    [string]$DriveLetter = 'Z:',

    [switch]$KillDolphin
)

$ErrorActionPreference = 'Stop'
if (-not (Test-Path $SdRawPath)) { throw "sd.raw introuvable : $SdRawPath" }

$dolph = Get-Process -Name '*Dolphin*' -ErrorAction SilentlyContinue
if ($dolph) {
    if ($KillDolphin) {
        $dolph | Stop-Process -Force
        Start-Sleep -Milliseconds 800
    } else {
        throw "Dolphin est ouvert (PID $($dolph.Id -join ', ')). Ferme-le ou passe -KillDolphin."
    }
}

$dist = Join-Path $PSScriptRoot '..\dist'
$files = @(
    'project+\pf\fighter\mewtwo\FitMewtwo05.pac',
    'project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac',
    'project+\pf\info\portrite\InfFace1356.brres',
    'project+\pf\menu\common\char_bust_tex\MenSelchrFaceB270.brres'
)

function Write-Through($src, $dst) {
    $bytes = [System.IO.File]::ReadAllBytes($src)
    $fs = New-Object System.IO.FileStream(
        $dst,
        [System.IO.FileMode]::Create,
        [System.IO.FileAccess]::Write,
        [System.IO.FileShare]::None,
        4096,
        [System.IO.FileOptions]::WriteThrough
    )
    try {
        $fs.Write($bytes, 0, $bytes.Length)
        $fs.Flush($true)
    } finally {
        $fs.Dispose()
    }
    Write-Output "Ecrit : $dst ($($bytes.Length) o)"
}

& imdisk -a -f $SdRawPath -m $DriveLetter -o rw
if ($LASTEXITCODE -ne 0) { throw "Echec imdisk mount : $LASTEXITCODE" }
try {
    Start-Sleep -Milliseconds 500
    foreach ($rel in $files) {
        $src = Join-Path $dist $rel
        if (-not (Test-Path $src)) { throw "Fichier manquant : $src" }
        Write-Through $src (Join-Path "$DriveLetter\" $rel)
    }
    Start-Sleep -Seconds 1
} finally {
    # Utiliser -D (majuscule) : -d echoue souvent sous Windows avec FAT32.
    & imdisk -D -m $DriveLetter
}

$z7 = (Get-Command 7z -ErrorAction SilentlyContinue).Source
if ($z7) {
    Start-Sleep -Seconds 1
    & $z7 l $SdRawPath @files
}
