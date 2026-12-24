<#
.SYNOPSIS
    Construit FitMewtwo05.pac et FitMewtwoMotionEtc.pac (version v8 Dark Star / Chowder)
    a partir des sauvegardes originales non modifiees via BrawlLib.dll (PowerShell 32 bits).

.EXAMPLE
    C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe -NoProfile -ExecutionPolicy Bypass `
        -File .\scripts\build_darkstar_v8.ps1 `
        -BackupDir "C:\chemin\vers\backup_05" `
        -OutDir ".\out"
#>
param(
    [Parameter(Mandatory = $true)]
    [string]$BackupDir,

    [string]$OutDir = (Join-Path $PSScriptRoot '..\out'),

    [string]$BrawlLibPath = (Join-Path $env:LOCALAPPDATA 'Programs\BrawlCrate\BrawlLib.dll')
)

$ErrorActionPreference = 'Stop'
if ([IntPtr]::Size -ne 4) {
    throw 'BrawlLib.dll est une DLL 32 bits : lance ce script avec C:\Windows\SysWOW64\WindowsPowerShell\v1.0\powershell.exe'
}
if (-not (Test-Path $BrawlLibPath)) { throw "BrawlLib.dll introuvable : $BrawlLibPath" }

$texDir = Join-Path $PSScriptRoot '..\assets\textures'
$bk05   = Join-Path $BackupDir 'FitMewtwo05.pac'
$bkEtc  = Join-Path $BackupDir 'FitMewtwoMotionEtc.pac'
foreach ($p in @($bk05, $bkEtc)) { if (-not (Test-Path $p)) { throw "Fichier source manquant : $p" } }

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$outS5  = Join-Path $OutDir 'FitMewtwo05.pac'
$outEtc = Join-Path $OutDir 'FitMewtwoMotionEtc.pac'
if (Test-Path $outS5)  { Remove-Item $outS5 -Force }
if (Test-Path $outEtc) { Remove-Item $outEtc -Force }

[Reflection.Assembly]::LoadFrom($BrawlLibPath) | Out-Null
Add-Type -AssemblyName System.Drawing

function Replace-Tex0-Format($texNode, $pngPath, $pixelFormat) {
    $name = $texNode.Name
    $bmp = New-Object System.Drawing.Bitmap($pngPath)
    try {
        if ($pixelFormat -eq 'KEEP') {
            $texNode.Replace($bmp)
        } else {
            $fmt  = [BrawlLib.Wii.Textures.WiiPixelFormat]::$pixelFormat
            $conv = [BrawlLib.Wii.Textures.TextureConverter]::Get($fmt)
            $map  = $conv.EncodeTEX0Texture($bmp, 1)
            $texNode.ReplaceRaw($map)
            $texNode.Name = $name
        }
    } finally {
        $bmp.Dispose()
    }
}

Write-Output '=== 1. Construction de FitMewtwo05.pac (3 refs TM0..TM2 uniquement, 0 lumiere, 0 brouillard) ==='
$s5 = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $bk05)
$s5.Populate()

$texGrp = $s5.FindChild('Texture Data [0]/Textures(NW4R)', $false); $texGrp.Populate()
Replace-Tex0-Format ($texGrp.FindChild('Mewtwo_Body', $false)) (Join-Path $texDir 'dark_star_void_v8_256.png')     'RGBA8'
Replace-Tex0-Format ($texGrp.FindChild('Edge', $false))        (Join-Path $texDir 'edge_dark_star_rim_v5_128.png') 'KEEP'
Replace-Tex0-Format ($texGrp.FindChild('Edge2', $false))       (Join-Path $texDir 'edge_dark_star_rim_v5_128.png') 'KEEP'
Replace-Tex0-Format ($texGrp.FindChild('Mewtwo_Head', $false)) (Join-Path $texDir 'aura_wave_v7_128.png')          'RGB565'

$md   = $s5.FindChild('Model Data [0]/3DModels(NW4R)/FitMewtwo00', $false); $md.Populate()
$mats = $md.FindChild('Materials', $false); $mats.Populate()
# GXColorS10 : ordre (A, R, G, B). Noir (0,0,0) au repos => aucun contour interne entre membres.
$zeroRim = New-Object BrawlLib.Imaging.GXColorS10(255, 0, 0, 0)

foreach ($pair in @(
    @{ Old = 'Body'; New = 'Body_DS' },
    @{ Old = 'Head'; New = 'Head_DS' }
)) {
    $mat = $mats.FindChild($pair.Old, $false)
    if (-not $mat) { throw "Materiau manquant : $($pair.Old)" }
    # Renommer Body/Head ET leurs paires _ExtMtl : isole le slot 5 + evite le blocage BrawlLib au rechargement.
    $mat.Name = $pair.New
    $extMat = $mats.FindChild("$($pair.Old)_ExtMtl", $false)
    if ($extMat) { $extMat.Name = "$($pair.New)_ExtMtl" }

    $mat.Color1 = $zeroRim
    $mat.LightSetIndex = [sbyte]-1
    $mat.FogIndex = [sbyte]-1
    $mat.C1ColorEnabled = $false
    $mat.C1AlphaEnabled = $false
    $mat.C1ColorDiffuseFunction = $mat.C2ColorDiffuseFunction
    $mat.C1AlphaDiffuseFunction = $mat.C2AlphaDiffuseFunction
    $mat.Populate()

    # Ref 0 (TexMap0) : vide cosmique + etoiles (AB11 + ST ignore Z => moins de stries sur la queue)
    $ref0 = $mat.Children[0]
    $ref0.Texture = 'Mewtwo_Body'
    $ref0.Scale = New-Object BrawlLib.Internal.Vector2(0.26, 0.26)
    $ref0.HasTextureMatrix = $true
    $ref0.IdentityMatrix = $false
    $ref0.MapMode = [BrawlLib.SSBB.ResourceNodes.MappingMethod]::EnvCamera
    $ref0.Projection = [BrawlLib.Wii.Graphics.TexProjection]::ST
    $ref0.Coordinates = [BrawlLib.Wii.Graphics.TexSourceRow]::Geometry
    $ref0.InputForm = [BrawlLib.Wii.Graphics.TexInputForm]::AB11
    $ref0.Normalize = $false
    $ref0.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $ref0.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat

    # Ref 1 (TexMap1) : masque Fresnel Edge conserve tel quel (EnvCamera / Normals / STQ)

    # Ref 2 (TexMap2) : vague plasma rose montante (reste dans TM0..TM2 natif, jamais de TM3 !)
    $ref2 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode
    $ref2.Name = 'Mewtwo_Head'
    $mat.AddChild($ref2)
    $ref2.Texture = 'Mewtwo_Head'
    $ref2.Scale = New-Object BrawlLib.Internal.Vector2(0.38, 0.38)
    $ref2.HasTextureMatrix = $true
    $ref2.IdentityMatrix = $false
    $ref2.MapMode = [BrawlLib.SSBB.ResourceNodes.MappingMethod]::EnvCamera
    $ref2.Projection = [BrawlLib.Wii.Graphics.TexProjection]::ST
    $ref2.Coordinates = [BrawlLib.Wii.Graphics.TexSourceRow]::Geometry
    $ref2.InputForm = [BrawlLib.Wii.Graphics.TexInputForm]::AB11
    $ref2.Normalize = $false
    $ref2.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $ref2.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $ref2.MinFilter = $ref0.MinFilter
    $ref2.MagFilter = $ref0.MagFilter
}

# Pipeline TEV a 3 stages sur OutputColor uniquement (0 registre temporaire Color0, 0 TM3) :
#   Stage0 (Edge)       : OutputColor = Edge * Color1      (0 au repos, blanc-rose en Hover)
#   Stage1 (AuraWave)   : OutputColor = OutputColor * Wave (0 au repos, vagues plasma montantes)
#   Stage2 (Space+Stars): OutputColor = OutputColor + Space
#   Stage3 (desactive)  : passe-plat
$sh1 = $md.FindChild('Shaders/Shader 1', $false); $sh1.Populate()
$sh1.TextureRef0 = $true
$sh1.TextureRef1 = $true
$sh1.TextureRef2 = $true
$sh1.TextureRef3 = $false

$regType = [BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('ColorRegister').PropertyType
$regPrev = [Enum]::Parse($regType, 'OutputColor')

$st0 = $sh1.FindChild('Stage0', $false)
$st0.TextureEnabled  = $true
$st0.TextureMapID    = [BrawlLib.Wii.Graphics.TexMapID]::TexMap1
$st0.TextureCoordID  = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord1
$st0.RasterColor     = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$st0.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st0.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$st0.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::Color1
$st0.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st0.ColorOperation  = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st0.ColorClamp      = $true
$st0.ColorScale      = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1
$st0.ColorRegister   = $regPrev
$st0.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st0.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st0.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st0.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::TextureAlpha

$st1 = $sh1.FindChild('Stage1', $false)
$st1.TextureEnabled  = $true
$st1.TextureMapID    = [BrawlLib.Wii.Graphics.TexMapID]::TexMap2
$st1.TextureCoordID  = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord2
$st1.RasterColor     = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$st1.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st1.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st1.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$st1.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st1.ColorOperation  = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st1.ColorClamp      = $true
$st1.ColorScale      = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1
$st1.ColorRegister   = $regPrev
$st1.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st1.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st1.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st1.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha

$st2 = $sh1.FindChild('Stage2', $false)
$st2.TextureEnabled  = $true
$st2.TextureMapID    = [BrawlLib.Wii.Graphics.TexMapID]::TexMap0
$st2.TextureCoordID  = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord0
$st2.RasterColor     = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$st2.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$st2.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st2.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st2.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st2.ColorOperation  = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st2.ColorClamp      = $true
$st2.ColorScale      = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1
$st2.ColorRegister   = $regPrev
$st2.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st2.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st2.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st2.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha

$st3 = $sh1.FindChild('Stage3', $false)
$st3.TextureEnabled  = $false
$st3.TextureMapID    = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7
$st3.TextureCoordID  = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$st3.RasterColor     = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$st3.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st3.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st3.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st3.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st3.ColorOperation  = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st3.ColorScale      = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1
$st3.ColorRegister   = $regPrev

$s5.Export($outS5)
$s5.Dispose()
Write-Output "  Exporte FitMewtwo05.pac ($((Get-Item $outS5).Length) o)"

Write-Output '=== 2. Construction de FitMewtwoMotionEtc.pac (SRT0 boucles entieres + CLR0 Hover) ==='
$etc = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $bkEtc)
$etc.Populate()
$ad     = $etc.Children[1].Children[0]; $ad.Populate()
$chrGrp = $ad.FindChild('AnmChr(NW4R)', $false); $chrGrp.Populate()
$srtGrp = $ad.FindChild('AnmTexSrt(NW4R)', $false); $srtGrp.Populate()
$clrGrp = $ad.FindChild('AnmClr(NW4R)', $false); $clrGrp.Populate()

$dsMats    = @('Body_DS', 'Head_DS')
$voidScale = New-Object BrawlLib.Internal.Vector2(0.26, 0.26)
$waveScale = New-Object BrawlLib.Internal.Vector2(0.38, 0.38)
$zeroVec   = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)

function Add-V8Track($srt, $animName, $frameCount) {
    $srt.Populate()
    $fc = [int]$frameCount
    if ($fc -lt 2) { return }
    $last = $fc - 1
    $mid  = [int]($last / 2)
    foreach ($matName in $dsMats) {
        $matNode = $srt.FindChild($matName, $false)
        if ($matNode) { $matNode.Remove() }
        $matNode = New-Object BrawlLib.SSBB.ResourceNodes.SRT0EntryNode
        $matNode.Name = $matName
        $srt.AddChild($matNode)

        $tex0 = New-Object BrawlLib.SSBB.ResourceNodes.SRT0TextureNode(0, $false)
        $matNode.AddChild($tex0)
        $tex0.SetKeyframeOnlyScale(0, $voidScale)
        $tex0.SetKeyframeOnlyScale($last, $voidScale)

        if ($animName -eq 'Guard' -or $fc -ge 260) {
            $tex0.SetKeyframeOnlyTrans(0, $zeroVec)
            $tex0.SetKeyframeOnlyTrans($last, (New-Object BrawlLib.Internal.Vector2(2.0, -1.0)))
        } elseif ($fc -ge 90) {
            $tex0.SetKeyframeOnlyTrans(0, $zeroVec)
            $tex0.SetKeyframeOnlyTrans($last, (New-Object BrawlLib.Internal.Vector2(1.0, -1.0)))
        } elseif ($animName -eq 'Fuwafuwa') {
            $tex0.SetKeyframeOnlyTrans(0, $zeroVec)
            $tex0.SetKeyframeOnlyTrans($last, (New-Object BrawlLib.Internal.Vector2(1.0, 0.0)))
            $tex2 = New-Object BrawlLib.SSBB.ResourceNodes.SRT0TextureNode(2, $false)
            $matNode.AddChild($tex2)
            $tex2.SetKeyframeOnlyScale(0, $waveScale)
            $tex2.SetKeyframeOnlyScale($last, $waveScale)
            $tex2.SetKeyframeOnlyTrans(0, $zeroVec)
            $tex2.SetKeyframeOnlyTrans($last, (New-Object BrawlLib.Internal.Vector2(0.0, -1.0)))
        } else {
            $amp0 = [single]([Math]::Min(0.10, $fc * 0.0022))
            $tex0.SetKeyframeOnlyTrans(0, $zeroVec)
            $tex0.SetKeyframeOnlyTrans($mid, (New-Object BrawlLib.Internal.Vector2($amp0, [single](-$amp0 * 0.55))))
            $tex0.SetKeyframeOnlyTrans($last, $zeroVec)
        }
    }
}

$existingNames = New-Object 'System.Collections.Generic.HashSet[string]'
foreach ($srt in @($srtGrp.Children)) {
    [void]$existingNames.Add($srt.Name)
    Add-V8Track $srt $srt.Name $srt.FrameCount
}
foreach ($chr in @($chrGrp.Children)) {
    if ($existingNames.Contains($chr.Name)) { continue }
    if ($chr.Name -match '^(Wait|Walk|Dash|Run|Jump|Fall|Squat|Guard|Escape|Fuwafuwa|Landing|Turn|Special|Attack)') {
        $srt = New-Object BrawlLib.SSBB.ResourceNodes.SRT0Node
        $srt.Name = $chr.Name
        $srt.FrameCount = $chr.FrameCount
        $srt.Loop = if ($chr.Name -match '^(Fuwafuwa|Wait1|Wait2|Wait3|SquatWait|Guard)$') { $true } else { $chr.Loop }
        $srtGrp.AddChild($srt)
        Add-V8Track $srt $chr.Name $chr.FrameCount
    }
}

function Add-Clr0Anim($animName, $frames, $loop, $pixelList) {
    $existing = $clrGrp.FindChild($animName, $false)
    if ($existing) { $existing.Remove() }
    $clr = New-Object BrawlLib.SSBB.ResourceNodes.CLR0Node
    $clr.Name = $animName
    $clr.FrameCount = $frames
    $clr.Loop = $loop
    $clrGrp.AddChild($clr)
    foreach ($matName in $dsMats) {
        $mat = New-Object BrawlLib.SSBB.ResourceNodes.CLR0MaterialNode
        $mat.Name = $matName
        $clr.AddChild($mat)
        $entry = $mat.CreateEntry()
        $entry.Target = [BrawlLib.SSBB.Types.Animations.EntryTarget]::ColorRegister1
        # Meme ColorMask que le CLR0 officiel 'Dark' : preserve Alpha (255), anime RGB (0,0,0)
        $entry.ColorMask = New-Object BrawlLib.Imaging.ARGBPixel(255, 0, 0, 0)
        if ($pixelList.Count -eq 1) {
            $entry.MakeSolid($pixelList[0])
        } else {
            $entry.MakeList()
            for ($f = 0; $f -lt $frames; $f++) { $entry.SetColor($f, 0, $pixelList[$f]) }
        }
    }
}

$fuwaChr = $chrGrp.FindChild('Fuwafuwa', $false)
$fuwaFrames = if ($fuwaChr) { [int]$fuwaChr.FrameCount } else { 61 }
$hoverColors = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
for ($f = 0; $f -lt $fuwaFrames; $f++) {
    $wave = [Math]::Sin(2.0 * [Math]::PI * $f / [Math]::Max(1, $fuwaFrames)) * 0.5 + 0.5
    $hoverColors.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, 255, [int](205 + 50 * $wave), [int](232 + 23 * $wave))))
}
Add-Clr0Anim 'Fuwafuwa' $fuwaFrames $true $hoverColors

$endChr = $chrGrp.FindChild('FuwafuwaEnd', $false)
$endFrames = if ($endChr) { [int]$endChr.FrameCount } else { 14 }
$endColors = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
for ($f = 0; $f -lt $endFrames; $f++) {
    $t = if ($endFrames -gt 1) { [double]$f / ($endFrames - 1) } else { 1.0 }
    $endColors.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](255*(1-$t)), [int](215*(1-$t)), [int](240*(1-$t)))))
}
Add-Clr0Anim 'FuwafuwaEnd' $endFrames $false $endColors

$zeroColor = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$zeroColor.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, 0, 0, 0)))
$resetNames = @(
    'Wait1','Wait2','Wait3','WalkSlow','WalkMiddle','WalkFast','Run','Dash','Turn',
    'Fall','FallF','FallB','FallAerial','FallAerialF','FallAerialB',
    'JumpF','JumpB','JumpAerialF','JumpAerialB',
    'Squat','SquatWait','LandingHeavy','LandingLight','LandingAirN','LandingAirF','LandingAirB','LandingAirHi','LandingAirLw',
    'GuardOn','EscapeAir','EscapeF','EscapeB','EscapeN','SpecialNStart'
)
foreach ($rn in $resetNames) {
    $c = $chrGrp.FindChild($rn, $false)
    if ($c) { Add-Clr0Anim $rn ([int]$c.FrameCount) $c.Loop $zeroColor }
}

$etc.Export($outEtc)
$etc.Dispose()
Write-Output "  Exporte FitMewtwoMotionEtc.pac ($((Get-Item $outEtc).Length) o)"

# Verification round-trip
$v5 = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $outS5); $v5.Populate()
$vo = $v5.FindChild('Model Data [0]/3DModels(NW4R)/FitMewtwo00/Objects/polygon0', $false)
if ($vo.TextureMatrix3Enabled -or $vo.WorkingUncompressed.Length -ne 25408) {
    throw "Verification TM3 echouee : len=$($vo.WorkingUncompressed.Length) TM3=$($vo.TextureMatrix3Enabled)"
}
$v5.Dispose()

$ve = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $outEtc); $ve.Populate()
$vs = $ve.Children[1].Children[0].FindChild('AnmTexSrt(NW4R)', $false); $vs.Populate()
$vc = $ve.Children[1].Children[0].FindChild('AnmClr(NW4R)', $false); $vc.Populate()
Write-Output "  Round-trip OK : polygon0=25408 TM3=False | SRT0=$($vs.Children.Count) | CLR0=$($vc.Children.Count)"
$ve.Dispose()
