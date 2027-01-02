param(
    [Parameter(Mandatory=$true)][string]$SdRawPath,
    [ValidateSet('EventHorizon','PinkStardust','DeepSpace','RainbowGX','All3','CSPPatchAll3')][string]$Skin = 'All3',
    [ValidateSet('Complete','Minimal')][string]$Variant = 'Complete',
    [string]$DriveLetter = 'Z'
)
$ErrorActionPreference = 'Stop'
$repoRoot = Split-Path -Parent $PSScriptRoot
if ($Skin -eq 'All3') {
    $distRoot = Join-Path $repoRoot 'dist\All3\project+'
} elseif ($Skin -eq 'CSPPatchAll3') {
    $distRoot = Join-Path $repoRoot 'dist\CSP-Patch-All3\project+'
} else {
    $distRoot = Join-Path $repoRoot "dist\$Skin\$Variant\project+"
}
if (-not (Test-Path $distRoot)) { throw "Missing package folder: $distRoot" }

$dol = Get-Process -Name 'Dolphin*' -ErrorAction SilentlyContinue
if ($dol) { throw 'Please close Dolphin before writing to sd.raw.' }

$mount = "${DriveLetter}:"
if (Test-Path "$mount\") { imdisk -D -m $mount | Out-Null; Start-Sleep -Milliseconds 300 }

imdisk -a -f $SdRawPath -m $mount -o rw
if ($LASTEXITCODE -ne 0) { throw "imdisk mount failed ($LASTEXITCODE)" }
try {
    Get-ChildItem $distRoot -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($distRoot.Length).TrimStart('\')
        $dst = Join-Path "$mount\project+" $rel
        $dstDir = Split-Path -Parent $dst
        if (-not (Test-Path $dstDir)) { New-Item -ItemType Directory -Path $dstDir -Force | Out-Null }
        $bytes = [IO.File]::ReadAllBytes($_.FullName)
        $fs = New-Object IO.FileStream($dst, [IO.FileMode]::Create, [IO.FileAccess]::Write, [IO.FileShare]::None, 65536, [IO.FileOptions]::WriteThrough)
        try { $fs.Write($bytes, 0, $bytes.Length); $fs.Flush($true) } finally { $fs.Dispose() }
        Write-Output "Installed [$Skin/$Variant]: project+\$rel ($($bytes.Length) B)"
    }
} finally {
    imdisk -D -m $mount
}
if (Get-Command 7z -ErrorAction SilentlyContinue) {
    7z l $SdRawPath `
        'project+\pf\fighter\mewtwo\FitMewtwo04.pac' `
        'project+\pf\fighter\mewtwo\FitMewtwo05.pac' `
        'project+\pf\fighter\mewtwo\FitMewtwo06.pac' `
        'project+\pf\fighter\mewtwo\FitMewtwo21.pac' `
        'project+\pf\fighter\mewtwo\FitMewtwoMotionEtc.pac' `
        'project+\pf\menu\common\char_bust_tex\MenSelchrFaceB270.brres' `
        'project+\pf\info\portrite\InfFace1355.brres' `
        'project+\pf\info\portrite\InfFace1356.brres' `
        'project+\pf\info\portrite\InfFace1357.brres' `
        'project+\pf\info\portrite\InfFace1358.brres'
}
