param(
    [Parameter(Mandatory=$true)][string]$BackupEtc,
    [Parameter(Mandatory=$true)][string]$OutEtc,
    [string]$BrawlLibPath = "$env:LOCALAPPDATA\Programs\BrawlCrate\BrawlLib.dll"
)
$ErrorActionPreference = 'Stop'
if ([IntPtr]::Size -ne 4) { throw 'SysWOW64 required' }
[Reflection.Assembly]::LoadFrom($BrawlLibPath) | Out-Null

$bkEtc  = $BackupEtc
$outEtc = $OutEtc
if (Test-Path $outEtc) { Remove-Item $outEtc -Force }

function Get-OrCreate-Srt0($g,$n,$f,$l){ $x=$g.FindChild($n,$false); if(-not $x){ $x=New-Object BrawlLib.SSBB.ResourceNodes.SRT0Node; $x.Name=$n; $x.FrameCount=$f; $x.Loop=$l; $g.AddChild($x) } else { $x.Populate() }; return $x }
function Reset-Srt0Entry($s,$m){ $e=$s.FindChild($m,$false); if($e){$e.Remove()}; $e=New-Object BrawlLib.SSBB.ResourceNodes.SRT0EntryNode; $e.Name=$m; $s.AddChild($e); return $e }
function Get-OrCreate-Clr0($g,$n,$f,$l){ $x=$g.FindChild($n,$false); if(-not $x){ $x=New-Object BrawlLib.SSBB.ResourceNodes.CLR0Node; $x.Name=$n; $x.FrameCount=$f; $x.Loop=$l; $g.AddChild($x) } else { $x.Populate() }; return $x }
function Make-Solid($arr) {
    $l = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $l.Add((New-Object BrawlLib.Imaging.ARGBPixel($arr[0], $arr[1], $arr[2], $arr[3])))
    return $l
}

$etc = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $bkEtc); $etc.Populate()
$ad = $etc.Children[1].Children[0]; $ad.Populate()
$chrGrp = $ad.FindChild('AnmChr(NW4R)',$false); $chrGrp.Populate()
$srtGrp = $ad.FindChild('AnmTexSrt(NW4R)',$false); $srtGrp.Populate()
$clrGrp = $ad.FindChild('AnmClr(NW4R)',$false); $clrGrp.Populate()

$voidScale = New-Object BrawlLib.Internal.Vector2(0.28, 0.28)
$zeroVec   = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)
$fuwaChr   = $chrGrp.FindChild('Fuwafuwa',$false)
$fuwaFrames = if ($fuwaChr) { [int]$fuwaChr.FrameCount } else { 61 }

$srt = Get-OrCreate-Srt0 $srtGrp 'Fuwafuwa' $fuwaFrames $true
foreach ($mn in @('Body_DS','Head_DS')) {
    $me = Reset-Srt0Entry $srt $mn
    $t0 = New-Object BrawlLib.SSBB.ResourceNodes.SRT0TextureNode(0,$false); $me.AddChild($t0); $t0.SetKeyframeOnlyScale(0,$voidScale); $t0.SetKeyframeOnlyTrans(0,$zeroVec)
    $t2 = New-Object BrawlLib.SSBB.ResourceNodes.SRT0TextureNode(2,$false); $me.AddChild($t2); $t2.SetKeyframeOnlyScale(0,$voidScale); $t2.SetKeyframeOnlyTrans(0,$zeroVec)
}

$maskKeepA = New-Object BrawlLib.Imaging.ARGBPixel(255, 0, 0, 0)
$maskAll   = New-Object BrawlLib.Imaging.ARGBPixel(0, 0, 0, 0)
function Set-Clr0Mat($clr, $matName, $entriesByTarget, $useAll=$false) {
    $ex = $clr.FindChild($matName,$false); if ($ex) { $ex.Remove() }
    $m = New-Object BrawlLib.SSBB.ResourceNodes.CLR0MaterialNode; $m.Name = $matName; $clr.AddChild($m)
    $sorted = @($entriesByTarget | Sort-Object { [int][BrawlLib.SSBB.Types.Animations.EntryTarget]::($_.Target) })
    foreach ($ent in $sorted) {
        $e = $m.CreateEntry()
        $e.Target = [BrawlLib.SSBB.Types.Animations.EntryTarget]::($ent.Target)
        $e.ColorMask = if ($useAll -or ($ent.Target -eq 'ConstantColorRegister3' -or $ent.Target -eq 'ConstantColorRegister2')) { $maskAll } else { $maskKeepA }
        $pl = $ent.Colors
        if ($pl.Count -eq 1) { $e.MakeSolid($pl[0]) }
        else { $e.MakeList(); for ($f=0; $f -lt $clr.FrameCount; $f++) { $e.SetColor($f, 0, $pl[$f]) } }
    }
}

# Rest outline (wine-crimson Event Horizon rim)
$rGlow  = @(205, 165,  22,  62)
$rAmber = @(245, 205,  28,  68)
$rCore  = @(255, 238,  42,  78)
$reOff  = Make-Solid @(0, 0, 0, 0)
$rgOne  = Make-Solid $rGlow
$raOne  = Make-Solid $rAmber
$rcOne  = Make-Solid $rCore

# Peak v76 cosmic color surge (KColor3: R~1.75x, G~1.39x, B~1.89x) + EyeFlare_DS peak
$kPeak = @(172, 42, 108)
$ePeak = @(205, 225, 255)

function Apply-BoostAnim($clr, $frames, [scriptblock]$envFn, $withStars=$false) {
    $lK = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lE = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lA = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lC = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $frames; $f++) {
        $t = if ($frames -gt 1) { [double]$f / ($frames - 1) } else { 1.0 }
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $envFn $f $frames $t)))
        $lK.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($kPeak[0]*$g), [int][Math]::Round($kPeak[1]*$g), [int][Math]::Round($kPeak[2]*$g))))
        $lE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$g), [int][Math]::Round($ePeak[1]*$g), [int][Math]::Round($ePeak[2]*$g))))
        if ($withStars) {
            $a = 2.0 * [Math]::PI * $f / [Math]::Max(1, $frames)
            $wA = $g * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 0.0), 3.2)
            $wB = $g * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 2.0 * [Math]::PI / 3.0), 3.2)
            $wC = $g * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 4.0 * [Math]::PI / 3.0), 3.2)
            $lA.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](195*$wA), [int](230*$wA), [int](255*$wA))))
            $lB.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](255*$wB), [int](215*$wB), [int](135*$wB))))
            $lC.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](225*$wC), [int](190*$wC), [int](255*$wC))))
        }
    }
    $zOne = Make-Solid @(0,0,0,0)
    foreach ($mn in @('Body_DS','Head_DS')) {
        if ($withStars) {
            Set-Clr0Mat $clr $mn @(
                @{ Target='ColorRegister0'; Colors=$lB },
                @{ Target='ColorRegister1'; Colors=$lA },
                @{ Target='ColorRegister2'; Colors=$lC },
                @{ Target='ConstantColorRegister3'; Colors=$lK },
                @{ Target='ConstantColorRegister2'; Colors=$zOne }
            )
        } else {
            Set-Clr0Mat $clr $mn @(
                @{ Target='ColorRegister0'; Colors=$zOne },
                @{ Target='ColorRegister1'; Colors=$zOne },
                @{ Target='ColorRegister2'; Colors=$zOne },
                @{ Target='ConstantColorRegister3'; Colors=$lK },
                @{ Target='ConstantColorRegister2'; Colors=$zOne }
            )
        }
    }
    Set-Clr0Mat $clr 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$lE } ) $true
    Set-Clr0Mat $clr 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $clr 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $clr 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
}

# 1. Hover (Fuwafuwa): KColor3 v76 pulse + sparse v79 twinkling stars + EyeFlare_DS pulse
$listA = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listC = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listK = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listE = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
for ($f=0; $f -lt $fuwaFrames; $f++) {
    $a = 2.0 * [Math]::PI * $f / $fuwaFrames
    $wA = [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 0.0), 3.2)
    $wB = [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 2.0 * [Math]::PI / 3.0), 3.2)
    $wC = [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 4.0 * [Math]::PI / 3.0), 3.2)
    $sK = 0.5 + 0.5 * [Math]::Sin($a)
    $listA.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](195*$wA), [int](230*$wA), [int](255*$wA))))
    $listB.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](255*$wB), [int](215*$wB), [int](135*$wB))))
    $listC.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](225*$wC), [int](190*$wC), [int](255*$wC))))
    $listK.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round(46 + 52*$sK), [int][Math]::Round(12 + 22*$sK), [int][Math]::Round(36 + 40*$sK))))
    $listE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round(95 + 110*$sK), [int][Math]::Round(130 + 95*$sK), 255)))
}
$fuwaClr = Get-OrCreate-Clr0 $clrGrp 'Fuwafuwa' $fuwaFrames $true
foreach ($mn in @('Body_DS','Head_DS')) {
    Set-Clr0Mat $fuwaClr $mn @(
        @{ Target='ColorRegister0'; Colors=$listB },
        @{ Target='ColorRegister1'; Colors=$listA },
        @{ Target='ColorRegister2'; Colors=$listC },
        @{ Target='ConstantColorRegister3'; Colors=$listK },
        @{ Target='ConstantColorRegister2'; Colors=$reOff }
    )
}
Set-Clr0Mat $fuwaClr 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$listE } ) $true
Set-Clr0Mat $fuwaClr 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
Set-Clr0Mat $fuwaClr 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
Set-Clr0Mat $fuwaClr 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )

$endChr = $chrGrp.FindChild('FuwafuwaEnd',$false); $endFrames = if ($endChr) { [int]$endChr.FrameCount } else { 14 }
$eA = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eC = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eT = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eE = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
for ($f=0; $f -lt $endFrames; $f++) {
    $t = if ($endFrames -gt 1) { [double]$f / ($endFrames - 1) } else { 1.0 }
    $k = (1.0 - $t) * (1.0 - $t)
    $eA.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int]($listA[0].R*$k), [int]($listA[0].G*$k), [int]($listA[0].B*$k))))
    $eB.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int]($listB[0].R*$k), [int]($listB[0].G*$k), [int]($listB[0].B*$k))))
    $eC.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int]($listC[0].R*$k), [int]($listC[0].G*$k), [int]($listC[0].B*$k))))
    $eT.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($listK[0].R*$k), [int][Math]::Round($listK[0].G*$k), [int][Math]::Round($listK[0].B*$k))))
    $eE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($listE[0].R*$k), [int][Math]::Round($listE[0].G*$k), [int][Math]::Round($listE[0].B*$k))))
}
$endClr = Get-OrCreate-Clr0 $clrGrp 'FuwafuwaEnd' $endFrames $false
foreach ($mn in @('Body_DS','Head_DS')) {
    Set-Clr0Mat $endClr $mn @(
        @{ Target='ColorRegister0'; Colors=$eB },
        @{ Target='ColorRegister1'; Colors=$eA },
        @{ Target='ColorRegister2'; Colors=$eC },
        @{ Target='ConstantColorRegister3'; Colors=$eT },
        @{ Target='ConstantColorRegister2'; Colors=$reOff }
    )
}
Set-Clr0Mat $endClr 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$eE } ) $true
Set-Clr0Mat $endClr 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
Set-Clr0Mat $endClr 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
Set-Clr0Mat $endClr 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )

# 2. Smash + Side B + Up B + Down B cosmic boost (KColor3 + EyeFlare_DS; keep lean so <= 3.625 MB (testing ~1.2 KB above v45)!)
$envHold     = { param($f,$n,$t) 0.48 + 0.52 * (0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * $f / [Math]::Max(1, $n))) }
$envRampUp   = { param($f,$n,$t) 0.25 + 0.75 * $t }
$envSwing    = { param($f,$n,$t) if ($t -lt 0.14) { 0.75 + 0.25 * ($t / 0.14) } else { [Math]::Pow(1.0 - (($t - 0.14) / 0.86), 1.65) } }
$envPsychic  = { param($f,$n,$t) if ($t -lt 0.18) { $t / 0.18 } elseif ($t -lt 0.46) { 1.0 } else { [Math]::Pow(1.0 - (($t - 0.46) / 0.54), 1.4) } }
$envTeleMove = { param($f,$n,$t) 1.0 }
$envTeleEnd  = { param($f,$n,$t) [Math]::Pow(1.0 - $t, 1.5) }

$boostCount = 0
$boostedSet = @{}
foreach ($c in $chrGrp.Children) {
    $rn = $c.Name
    $fn = $null
    if ($rn -match '^Attack(S4|Hi4|Lw4)Hold$')       { $fn = $envHold }
    elseif ($rn -match '^Attack(S4|Hi4|Lw4)Start$')  { $fn = { param($f,$n,$t) 0.0 } }
    elseif ($rn -eq 'AttackS4S')                       { $fn = { param($f,$n,$t) if ($f -lt 4) { 0.35*($f/4.0) } elseif ($f -le 7) { 1.0 } elseif ($f -le 28) { [Math]::Pow(1.0 - (($f-7)/21.0), 1.6) } else { 0.0 } } }
    elseif ($rn -eq 'AttackLw4')                       { $fn = { param($f,$n,$t) if ($f -lt 3) { 0.45*($f/3.0) } elseif ($f -le 6) { 1.0 } elseif ($f -le 28) { [Math]::Pow(1.0 - (($f-6)/22.0), 1.6) } else { 0.0 } } }
    elseif ($rn -eq 'AttackHi4')                       { $fn = { param($f,$n,$t) if ($f -lt 7) { 0.0 } elseif ($f -lt 10) { ($f-6)/3.0 } elseif ($f -le 39) { 0.90 + 0.10*(0.5 + 0.5*[Math]::Sin(2.0*[Math]::PI*($f-9)/15.0)) } elseif ($f -le 52) { [Math]::Pow(1.0 - (($f-39)/13.0), 1.5) } else { 0.0 } } }
        elseif ($rn -match '^Special(Air)?HiStart$')     { $fn = $envRampUp }
    elseif ($rn -eq 'SpecialHiMove')                 { $fn = $envTeleMove }
    elseif ($rn -match '^Special(Air)?HiEnd')        { $fn = $envTeleEnd }
    elseif ($rn -match '^Entry(L|R)$')               { $fn = { param($f,$n,$t) if ($f -lt 24) { 0.0 } elseif ($f -lt 33) { ($f - 24) / 9.0 } elseif ($f -lt 98) { 0.88 + 0.12*(0.5 + 0.5*[Math]::Sin(2.0*[Math]::PI*($f-33)/65.0)) } else { [Math]::Pow(1.0 - (($f-98)/22.0), 1.5) } } }
    elseif ($rn -match '^Win[123]$')                 { $fn = { param($f,$n,$t) if ($t -lt 0.28) { 0.25 + 0.75*($t/0.28) } else { 0.78 + 0.22*(0.5 + 0.5*[Math]::Cos(2.0*[Math]::PI*($t-0.28)/0.72)) } } }
    if ($fn) {
        $cl = Get-OrCreate-Clr0 $clrGrp $rn ([int]$c.FrameCount) $false
        Apply-BoostAnim $cl ([int]$c.FrameCount) $fn ($rn -match '^Entry(L|R)$')
        $boostedSet[$rn] = $true
        $boostCount++
    }
}
Write-Output "Added cosmic boost (KColor3 + EyeFlare_DS) to $boostCount Smash/B-move animations!"

# 2b. Victory idle loops (Win1Wait/Win2Wait/Win3Wait): solid serene 0.78 cosmic glow + cobalt eyes (~300 B!)
$kWin = Make-Solid @(255, [int][Math]::Round($kPeak[0]*0.55), [int][Math]::Round($kPeak[1]*0.55), [int][Math]::Round($kPeak[2]*0.55))
$eWin = Make-Solid @(255, [int][Math]::Round($ePeak[0]*0.82), [int][Math]::Round($ePeak[1]*0.82), [int][Math]::Round($ePeak[2]*0.82))
$zWin = Make-Solid @(0,0,0,0)
foreach ($c in $chrGrp.Children) {
    if ($c.Name -match '^Win[123]Wait$') {
        $cl = Get-OrCreate-Clr0 $clrGrp $c.Name ([int]$c.FrameCount) $true
        foreach ($mn in @('Body_DS','Head_DS')) {
            Set-Clr0Mat $cl $mn @(
                @{ Target='ColorRegister0'; Colors=$zWin },
                @{ Target='ColorRegister1'; Colors=$zWin },
                @{ Target='ColorRegister2'; Colors=$zWin },
                @{ Target='ConstantColorRegister3'; Colors=$kWin },
                @{ Target='ConstantColorRegister2'; Colors=$zWin }
            )
        }
        Set-Clr0Mat $cl 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$eWin } ) $true
        Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
        Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
        Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
        $boostedSet[$c.Name] = $true
        $boostCount++
    }
}

# 2c. Up Taunt (AppealHi, 126f): deep empty void meditation (K2 extinguishes cosmos to ~12%/9%/17%, K3=0, EyeFlare=0, stars=0!)
$ahChr = $chrGrp.FindChild('AppealHi', $false)
if ($ahChr) {
    $ahN = [int]$ahChr.FrameCount
    $ahClr = Get-OrCreate-Clr0 $clrGrp 'AppealHi' $ahN $false
    # Exact same calm breathing shadow pulse as DownWaitU/D: (118,126,106) <-> (172,182,154), midpoint (145,154,130)!
    $ahMid = @(145, 154, 130)
    $ahLo  = @(118, 126, 106)
    $ahHi  = @(172, 182, 154)
    $tK2 = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $ahN; $f++) {
        if ($f -lt 26) {
            $b = [Math]::Pow([double]$f / 26.0, 1.2)
            $tK2.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ahMid[0]*$b), [int][Math]::Round($ahMid[1]*$b), [int][Math]::Round($ahMid[2]*$b))))
        } elseif ($f -le 96) {
            $s = 0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * ($f - 26) / 70.0)
            $tK2.Add((New-Object BrawlLib.Imaging.ARGBPixel(255,
                [int][Math]::Round($ahLo[0] + ($ahHi[0] - $ahLo[0]) * $s),
                [int][Math]::Round($ahLo[1] + ($ahHi[1] - $ahLo[1]) * $s),
                [int][Math]::Round($ahLo[2] + ($ahHi[2] - $ahLo[2]) * $s))))
        } else {
            $b = [Math]::Pow([Math]::Max(0.0, 1.0 - (($f - 96) / [Math]::Max(1.0, ($ahN - 1 - 96)))), 1.5)
            $tK2.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ahMid[0]*$b), [int][Math]::Round($ahMid[1]*$b), [int][Math]::Round($ahMid[2]*$b))))
        }
    }
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $ahClr $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$tK2 }
        )
    }
    Set-Clr0Mat $ahClr 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$reOff } ) $true
    Set-Clr0Mat $ahClr 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $ahClr 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $ahClr 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet['AppealHi'] = $true
    $boostCount++
    Write-Output "Added VOID EXTINCTION meditation to AppealHi ($ahN frames, EyeFlare=0)!"
}
# 2d. Down Taunt (AppealLw, 120f): agitated fast-twinkling stars (3.5 cycles!) + strong cosmic K3 intensification + subtle cobalt eyes!
$alChr = $chrGrp.FindChild('AppealLw', $false)
if ($alChr) {
    $alN = [int]$alChr.FrameCount
    $alClr = Get-OrCreate-Clr0 $clrGrp 'AppealLw' $alN $false
    $kLw = @(212, 54, 132)   # R*2.84 / G*2.03 / B*3.11 cosmic surge as Mewtwo turns!
    $eLw = @(190, 218, 255)   # crisp cobalt-blue eye sheen during turn
    $dK3 = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $dE  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $dA  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $dB  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $dC  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $alN; $f++) {
        $g = if ($f -lt 20) { 0.0 }
             elseif ($f -lt 42) { ($f - 20) / 22.0 }
             elseif ($f -le 86) { 0.84 + 0.16 * (0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * ($f - 42) / 22.0)) }
             else { [Math]::Pow([Math]::Max(0.0, 1.0 - (($f - 86) / [Math]::Max(1.0, ($alN - 1 - 86)))), 1.5) }
        $dK3.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($kLw[0]*$g), [int][Math]::Round($kLw[1]*$g), [int][Math]::Round($kLw[2]*$g))))
        $dE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eLw[0]*$g*0.85), [int][Math]::Round($eLw[1]*$g*0.85), [int][Math]::Round($eLw[2]*$g*0.85))))
        # Agitated stars: 3.5 rapid cycles across 120f (~1.8 Hz per channel, 120 deg out of phase!)
        $a = 2.0 * [Math]::PI * $f * 3.5 / $alN
        $wA = $g * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 0.0), 2.4)
        $wB = $g * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 2.0 * [Math]::PI / 3.0), 2.4)
        $wC = $g * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 4.0 * [Math]::PI / 3.0), 2.4)
        $dA.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](215*$wA), [int](255*$wA), [int](255*$wA))))
        $dB.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](255*$wB), [int](220*$wB), [int](175*$wB))))
        $dC.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](255*$wC), [int](195*$wC), [int](255*$wC))))
    }
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $alClr $mn @(
            @{ Target='ColorRegister0'; Colors=$dB },
            @{ Target='ColorRegister1'; Colors=$dA },
            @{ Target='ColorRegister2'; Colors=$dC },
            @{ Target='ConstantColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$dK3 }
        )
    }
    Set-Clr0Mat $alClr 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$dE } ) $true
    Set-Clr0Mat $alClr 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $alClr 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $alClr 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet['AppealLw'] = $true
    $boostCount++
    Write-Output "Added AGITATED STARS + COSMIC SURGE to AppealLw ($alN frames)!"
}
# 2e. Neutral B (SpecialN* / SpecialAirN*): star-siphon darkening (Start -> Hold -> Max -> Shoot flash / Cancel!)
# Note: SpecialNHold is a 9f loop in P+, so stepped CLR0 states keep 100% slot-5 isolation (zero FitMewtwo.pac edit).
$kHold   = @(142, 152, 128)   # ~44%/40%/50% balanced mid-charge (between v99 57% and v100 30%)
$kMax    = @(210, 220, 194)   # ~18%/14%/24% when fully charged (near-void abyss!)
$eHold   = @( 95, 112, 130)
$eMax    = @(155, 180, 215)
foreach ($c in $chrGrp.Children) {
    $rn = $c.Name
    if ($rn -notmatch '^Special(Air)?N(Start|Hold|Max|Shoot|Cancel)$') { continue }
    $nf = [int]$c.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp $rn $nf ($rn -match '(Hold|Max)$')
    $nA = $reOff; $nB = $reOff; $nC = $reOff
    if ($rn -match 'Start$') {
        $nK2 = $reOff
        $nK3 = $reOff
        $nE  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        $nA  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        $nB  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        $nC  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        $eStart = @(115, 145, 220)
        for ($f=0; $f -lt $nf; $f++) {
            # Start stays 100% bright (K2=0, K3=0); hover stars twinkle f0..f4 then vanish f5..f12 before darkening kicks in on Hold loop!
            $sEnv = if ($f -le 4) { 1.0 }
                    elseif ($f -lt ($nf - 1)) { [Math]::Pow(1.0 - (($f - 4.0) / ($nf - 5.0)), 1.2) }
                    else { 0.0 }
            $be = if ($f -le 7) { 0.0 } else { [double]($f - 7) / [Math]::Max(1, ($nf - 1 - 7)) }
            $a = 2.0 * [Math]::PI * $f * 1.5 / [Math]::Max(1, ($nf - 1))
            $wA = $sEnv * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 0.0), 1.8)
            $wB = $sEnv * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 2.0 * [Math]::PI / 3.0), 1.8)
            $wC = $sEnv * [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 4.0 * [Math]::PI / 3.0), 1.8)
            $nA.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int][Math]::Round(245*$wA), [int][Math]::Round(255*$wA), [int][Math]::Round(255*$wA))))
            $nB.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int][Math]::Round(255*$wB), [int][Math]::Round(240*$wB), [int][Math]::Round(175*$wB))))
            $nC.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int][Math]::Round(255*$wC), [int][Math]::Round(225*$wC), [int][Math]::Round(255*$wC))))
            $nE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eStart[0] + ($eHold[0]-$eStart[0])*$be), [int][Math]::Round($eStart[1] + ($eHold[1]-$eStart[1])*$be), [int][Math]::Round($eStart[2] + ($eHold[2]-$eStart[2])*$be))))
        }
    } elseif ($rn -match 'Hold$') {
        $nK2 = Make-Solid @(255, $kHold[0], $kHold[1], $kHold[2])
        $nE  = Make-Solid @(255, $eHold[0], $eHold[1], $eHold[2])
        $nK3 = $reOff
    } elseif ($rn -match 'Max$') {
        $nK2 = Make-Solid @(255, $kMax[0], $kMax[1], $kMax[2])
        $nE  = Make-Solid @(255, $eMax[0], $eMax[1], $eMax[2])
        $nK3 = $reOff
    } elseif ($rn -match 'Shoot$') {
        $nK2 = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        $nK3 = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        $nE  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        for ($f=0; $f -lt $nf; $f++) {
            $d2 = if ($f -lt 4) { 1.0 - ($f / 4.0) } else { 0.0 }
            $d3 = if ($f -lt 16) { 0.85 * [Math]::Pow(1.0 - ($f / 16.0), 1.5) } else { 0.0 }
            $nK2.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($kHold[0]*$d2), [int][Math]::Round($kHold[1]*$d2), [int][Math]::Round($kHold[2]*$d2))))
            $nK3.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($kPeak[0]*$d3), [int][Math]::Round($kPeak[1]*$d3), [int][Math]::Round($kPeak[2]*$d3))))
            $nE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$d3), [int][Math]::Round($ePeak[1]*$d3), [int][Math]::Round($ePeak[2]*$d3))))
        }
    } else { # Cancel
        $nK2 = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        $nE  = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        for ($f=0; $f -lt $nf; $f++) {
            $u = if ($nf -gt 1) { 1.0 - ([double]$f / ($nf - 1)) } else { 0.0 }
            $nK2.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($kHold[0]*$u), [int][Math]::Round($kHold[1]*$u), [int][Math]::Round($kHold[2]*$u))))
            $nE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eHold[0]*$u), [int][Math]::Round($eHold[1]*$u), [int][Math]::Round($eHold[2]*$u))))
        }
        $nK3 = $reOff
    }
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$nB },
            @{ Target='ColorRegister1'; Colors=$nA },
            @{ Target='ColorRegister2'; Colors=$nC },
            @{ Target='ConstantColorRegister2'; Colors=$nK2 },
            @{ Target='ConstantColorRegister3'; Colors=$nK3 }
        )
    }
    # Intensify BOTH hands/fingers (LHandFlare_DS + RHandFlare_DS, KColor3 ColAnim-proof!) cupping the Shadow Ball!
    $hHold = @(185, 155, 170)
    $hMax  = @(255, 215, 235)
    if ($rn -match 'Start$') {
        $nH = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        for ($f=0; $f -lt $nf; $f++) {
            $u = [double]$f / [Math]::Max(1, ($nf - 1))
            $nH.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($hHold[0]*$u), [int][Math]::Round($hHold[1]*$u), [int][Math]::Round($hHold[2]*$u))))
        }
    } elseif ($rn -match 'Hold$') {
        $nH = Make-Solid @(255, $hHold[0], $hHold[1], $hHold[2])
    } elseif ($rn -match 'Max$') {
        $nH = Make-Solid @(255, $hMax[0], $hMax[1], $hMax[2])
    } elseif ($rn -match 'Shoot$') {
        $nH = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        for ($f=0; $f -lt $nf; $f++) {
            $u = if ($f -le 10) { 1.0 } elseif ($f -le 28) { [Math]::Pow(1.0 - (($f - 10.0) / 18.0), 1.4) } else { 0.0 }
            $nH.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($hMax[0]*$u), [int][Math]::Round($hMax[1]*$u), [int][Math]::Round($hMax[2]*$u))))
        }
    } else { # Cancel
        $nH = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        for ($f=0; $f -lt $nf; $f++) {
            $u = if ($nf -gt 1) { 1.0 - ([double]$f / ($nf - 1)) } else { 0.0 }
            $nH.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($hHold[0]*$u), [int][Math]::Round($hHold[1]*$u), [int][Math]::Round($hHold[2]*$u))))
        }
    }
    Set-Clr0Mat $cl 'FingFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$nH } ) $true
    Set-Clr0Mat $cl 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$nE } ) $true
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet[$rn] = $true
    $boostCount++
}
Write-Output "Added Neutral B star-siphon states (total boosted=$boostCount)!"


# 2f. Fair (AttackAirF, 41f -> LHandFlare_DS) & Dair (AttackAirLw, 58f -> RFootFlare_DS) limb flares (KColor3, Zero ColAnim clash!)
$fColPeak = @(255, 215, 235)   # bright astral peak; vertex colors hold wine->magenta->lilac-white ramp!
$hfDefs = @(
    @{ Anim='AttackAirF';  Mat='LHandFlare_DS'; Reset='LandingAirF'; Fn={ param($f,$n) if ($f -lt 1) { 0.55 } elseif ($f -lt 2) { 0.85 } elseif ($f -le 16) { 1.0 } elseif ($f -le 34) { [Math]::Pow(1.0-(($f-16)/18.0), 1.2) } else { 0.0 } } },
    @{ Anim='AttackAirLw'; Mat='RFootFlare_DS'; Reset='LandingAirLw'; Fn={ param($f,$n) if ($f -lt 12) { 0.0 } elseif ($f -lt 17) { 0.90*(($f-12)/5.0) } elseif ($f -le 22) { 1.0 } elseif ($f -le 34) { [Math]::Pow(1.0-(($f-22)/12.0), 1.5) } else { 0.0 } } }
)
foreach ($hd in $hfDefs) {
    $ch = $chrGrp.FindChild($hd.Anim, $false)
    if (-not $ch) { throw "Missing anim $($hd.Anim)" }
    $nf = [int]$ch.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp $hd.Anim $nf $false
    $lk = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $hd.Fn $f $nf)))
        $lk.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($fColPeak[0]*$g), [int][Math]::Round($fColPeak[1]*$g), [int][Math]::Round($fColPeak[2]*$g))))
    }
    Set-Clr0Mat $cl $hd.Mat @( @{ Target='ConstantColorRegister3'; Colors=$lk } ) $true
    $rl = $chrGrp.FindChild($hd.Reset, $false)
    if ($rl) {
        $rcl = Get-OrCreate-Clr0 $clrGrp $hd.Reset ([int]$rl.FrameCount) $false
        Set-Clr0Mat $rcl $hd.Mat @( @{ Target='ConstantColorRegister3'; Colors=$reOff } ) $true
    }
    Write-Output "Added $($hd.Mat) flare to $($hd.Anim) ($nf frames) + reset on $($hd.Reset)!"
}


# 2g. Tail bulb flares (TailFlare_DS, KColor3, zero ColAnim clash!) on Bair, Uair, Ftilt (S/Hi/Lw), Dtilt!
$tPeak = @(255, 215, 235)
$tailDefs = @(
    @{ Anim='AttackS3S';   Reset=$null;          Fn={ param($f,$n) if ($f -lt 2) { 0.0 } elseif ($f -lt 5) { 0.35 + 0.55*(($f-2)/3.0) } elseif ($f -le 13) { 1.0 } elseif ($f -le 24) { [Math]::Pow(1.0-(($f-13)/11.0), 1.35) } else { 0.0 } } },
    @{ Anim='AttackS3Hi';  Reset=$null;          Fn={ param($f,$n) if ($f -lt 2) { 0.0 } elseif ($f -lt 5) { 0.35 + 0.55*(($f-2)/3.0) } elseif ($f -le 13) { 1.0 } elseif ($f -le 24) { [Math]::Pow(1.0-(($f-13)/11.0), 1.35) } else { 0.0 } } },
    @{ Anim='AttackS3Lw';  Reset=$null;          Fn={ param($f,$n) if ($f -lt 2) { 0.0 } elseif ($f -lt 5) { 0.35 + 0.55*(($f-2)/3.0) } elseif ($f -le 13) { 1.0 } elseif ($f -le 24) { [Math]::Pow(1.0-(($f-13)/11.0), 1.35) } else { 0.0 } } },
    @{ Anim='AttackLw3';   Reset=$null;          Fn={ param($f,$n) if ($f -lt 2) { 0.0 } elseif ($f -lt 4) { 0.45 + 0.40*(($f-2)/2.0) } elseif ($f -le 12) { 1.0 } elseif ($f -le 22) { [Math]::Pow(1.0-(($f-12)/10.0), 1.35) } else { 0.0 } } },
    @{ Anim='AttackHi3';   Reset=$null;          Fn={ param($f,$n) if ($f -lt 2) { 0.0 } elseif ($f -lt 5) { 0.35 + 0.55*(($f-2)/3.0) } elseif ($f -le 15) { 1.0 } elseif ($f -le 26) { [Math]::Pow(1.0-(($f-15)/11.0), 1.35) } else { 0.0 } } },
    @{ Anim='AttackAirB';  Reset='LandingAirB';  Fn={ param($f,$n) if ($f -lt 3) { 0.0 } elseif ($f -lt 7) { 0.25 + 0.65*(($f-3)/4.0) } elseif ($f -le 16) { 1.0 } elseif ($f -le 25) { [Math]::Pow(1.0-(($f-16)/9.0), 1.35) } else { 0.0 } } },
    @{ Anim='AttackAirHi'; Reset='LandingAirHi'; Fn={ param($f,$n) if ($f -lt 3) { 0.0 } elseif ($f -lt 7) { 0.25 + 0.65*(($f-3)/4.0) } elseif ($f -le 17) { 1.0 } elseif ($f -le 29) { [Math]::Pow(1.0-(($f-17)/12.0), 1.35) } else { 0.0 } } }
)
foreach ($td in $tailDefs) {
    $ch = $chrGrp.FindChild($td.Anim, $false)
    if (-not $ch) { throw "Missing anim $($td.Anim)" }
    $nf = [int]$ch.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp $td.Anim $nf $false
    $lk = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $td.Fn $f $nf)))
        $lk.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($tPeak[0]*$g), [int][Math]::Round($tPeak[1]*$g), [int][Math]::Round($tPeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'TailFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lk } ) $true
    if ($td.Reset) {
        $rl = $chrGrp.FindChild($td.Reset, $false)
        if ($rl) {
            $rcl = Get-OrCreate-Clr0 $clrGrp $td.Reset ([int]$rl.FrameCount) $false
            Set-Clr0Mat $rcl 'TailFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$reOff } ) $true
        }
    }
    Write-Output "Added TailFlare_DS bulb surge to $($td.Anim) ($nf frames)!"
}


# 2h. Side B grab hand (RHandFlare_DS) + Pummel smooth pulse (EarsFlare_DS + RHandFlare_DS)
$rhPeak = @(255, 215, 235)
$eaPeak = @(172, 128, 150)   # calmer deeper wine-crimson (~0.67x, zero neon blowout on already-lit ears!)
$sbDefs = @(
    @{ Anim='SpecialS';         Fn={ param($f,$n) if ($f -lt 2) { 0.0 } elseif ($f -lt 12) { ($f-2)/10.0 } elseif ($f -le 40) { 0.85 + 0.15*(0.5+0.5*[Math]::Sin(2.0*[Math]::PI*($f-12)/14.0)) } elseif ($f -le 54) { [Math]::Pow(1.0-(($f-40)/14.0), 1.4) } else { 0.0 } } },
    @{ Anim='SpecialAirS';      Fn={ param($f,$n) if ($f -lt 2) { 0.0 } elseif ($f -lt 12) { ($f-2)/10.0 } elseif ($f -le 40) { 0.85 + 0.15*(0.5+0.5*[Math]::Sin(2.0*[Math]::PI*($f-12)/14.0)) } elseif ($f -le 53) { [Math]::Pow(1.0-(($f-40)/13.0), 1.4) } else { 0.0 } } },
    @{ Anim='SpecialSThrow';    Fn={ param($f,$n) if ($f -lt 4) { 0.85 + 0.15*($f/4.0) } elseif ($f -le 24) { 0.88 + 0.12*(0.5+0.5*[Math]::Sin(2.0*[Math]::PI*($f-4)/14.0)) } elseif ($f -le 40) { [Math]::Pow(1.0-(($f-24)/16.0), 1.4) } else { 0.0 } } },
    @{ Anim='SpecialAirSThrow'; Fn={ param($f,$n) if ($f -lt 4) { 0.85 + 0.15*($f/4.0) } elseif ($f -le 24) { 0.88 + 0.12*(0.5+0.5*[Math]::Sin(2.0*[Math]::PI*($f-4)/14.0)) } elseif ($f -le 40) { [Math]::Pow(1.0-(($f-24)/16.0), 1.4) } else { 0.0 } } }
)
foreach ($sd in $sbDefs) {
    $ch = $chrGrp.FindChild($sd.Anim, $false)
    if (-not $ch) { throw "Missing anim $($sd.Anim)" }
    $nf = [int]$ch.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp $sd.Anim $nf $false
    $lk = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $sd.Fn $f $nf)))
        $lk.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($rhPeak[0]*$g), [int][Math]::Round($rhPeak[1]*$g), [int][Math]::Round($rhPeak[2]*$g))))
    }
    $lEyeSB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $sd.Fn $f $nf)))
        $lEyeSB.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$g), [int][Math]::Round($ePeak[1]*$g), [int][Math]::Round($ePeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'EyeFlare_DS'   @( @{ Target='ColorRegister0'; Colors=$lEyeSB } ) $true
    Set-Clr0Mat $cl 'RHandFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lk } ) $true
    $boostedSet[$sd.Anim] = $true
    # Clean Body_DS/Head_DS/Brd* resets on Side B (zero bulb/body glow!)
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    Write-Output "Added RHandFlare_DS + EyeFlare_DS (NO bulb boost) to $($sd.Anim) ($nf frames)!"
}
# Pummel (CatchAttack, 25f): silky cosine bell pulse on BOTH EarsFlare_DS & RHandFlare_DS (0 -> peak f12 -> 0, seamless with CatchWait!)
$caChr = $chrGrp.FindChild('CatchAttack', $false)
if ($caChr) {
    $nf = [int]$caChr.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp 'CatchAttack' $nf $false
    $lE = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lR = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $p = 0.5 - 0.5 * [Math]::Cos(2.0 * [Math]::PI * $f / [Math]::Max(1, ($nf - 1)))
        $lE.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eaPeak[0]*$p), [int][Math]::Round($eaPeak[1]*$p), [int][Math]::Round($eaPeak[2]*$p))))
        $lR.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($rhPeak[0]*$p*0.95), [int][Math]::Round($rhPeak[1]*$p*0.95), [int][Math]::Round($rhPeak[2]*$p*0.95))))
    }
    $lEyeP = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $p = 0.5 - 0.5 * [Math]::Cos(2.0 * [Math]::PI * $f / [Math]::Max(1, ($nf - 1)))
        $lEyeP.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$p), [int][Math]::Round($ePeak[1]*$p), [int][Math]::Round($ePeak[2]*$p))))
    }
    Set-Clr0Mat $cl 'EyeFlare_DS'   @( @{ Target='ColorRegister0'; Colors=$lEyeP } ) $true
    Set-Clr0Mat $cl 'RHandFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lR } ) $true
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet['CatchAttack'] = $true
    Write-Output "Added smooth cobalt EyeFlare_DS + RHandFlare_DS pulse (NO ears) to CatchAttack ($nf frames)!"
}


# 2i. Throws: Down Throw (TailFlare_DS at ground impact f14..f24), Forward Throw (EyeFlare_DS ONLY), Up Throw (Mewtwo K3 + EyeFlare at release f41!)
$thLwChr = $chrGrp.FindChild('ThrowLw', $false)
if ($thLwChr) {
    $nf = [int]$thLwChr.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp 'ThrowLw' $nf $false
    $lk = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = if ($f -lt 11) { 0.0 }
             elseif ($f -lt 14) { 0.25 + 0.65 * (($f - 11) / 3.0) }
             elseif ($f -le 24) { 1.0 }
             elseif ($f -le 36) { [Math]::Pow(1.0 - (($f - 24) / 12.0), 1.4) }
             else { 0.0 }
        $lk.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($tPeak[0]*$g), [int][Math]::Round($tPeak[1]*$g), [int][Math]::Round($tPeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'TailFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lk } ) $true
    Set-Clr0Mat $cl 'EyeFlare_DS'  @( @{ Target='ColorRegister0'; Colors=$reOff } ) $true
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet['ThrowLw'] = $true
    Write-Output "Added TailFlare_DS ground-slam surge to ThrowLw ($nf frames)!"
}
$thFChr = $chrGrp.FindChild('ThrowF', $false)
if ($thFChr) {
    $nf = [int]$thFChr.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp 'ThrowF' $nf $false
    $le = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = if ($f -lt 10) { 0.0 }
             elseif ($f -lt 24) { ($f - 10) / 14.0 }
             elseif ($f -le 70) { 0.80 + 0.20 * (0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * ($f - 24) / 14.0)) }
             elseif ($f -le 88) { [Math]::Pow(1.0 - (($f - 70) / 18.0), 1.4) }
             else { 0.0 }
        $le.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$g), [int][Math]::Round($ePeak[1]*$g), [int][Math]::Round($ePeak[2]*$g))))
    }
    $lEaF = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lRhF = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = if ($f -lt 10) { 0.0 }
             elseif ($f -lt 24) { ($f - 10) / 14.0 }
             elseif ($f -le 70) { 0.80 + 0.20 * (0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * ($f - 24) / 14.0)) }
             elseif ($f -le 88) { [Math]::Pow(1.0 - (($f - 70) / 18.0), 1.4) }
             else { 0.0 }
        $lEaF.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eaPeak[0]*$g), [int][Math]::Round($eaPeak[1]*$g), [int][Math]::Round($eaPeak[2]*$g))))
        $lRhF.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($rhPeak[0]*$g), [int][Math]::Round($rhPeak[1]*$g), [int][Math]::Round($rhPeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'EyeFlare_DS'   @( @{ Target='ColorRegister0'; Colors=$le } ) $true
    Set-Clr0Mat $cl 'EarsFlare_DS'  @( @{ Target='ConstantColorRegister3'; Colors=$lEaF } ) $true
    Set-Clr0Mat $cl 'RHandFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lRhF } ) $true
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet['ThrowF'] = $true
    Write-Output "Added EyeFlare_DS + EarsFlare_DS + RHandFlare_DS to ThrowF ($nf frames)!"
}
$thHiChr = $chrGrp.FindChild('ThrowHi', $false)
if ($thHiChr) {
    $nf = [int]$thHiChr.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp 'ThrowHi' $nf $false
    $envThHi = { param($f,$n,$t) if ($f -lt 35) { 0.0 } elseif ($f -lt 41) { 0.90*(($f-35)/6.0) } elseif ($f -le 49) { 1.0 } elseif ($f -le 64) { [Math]::Pow(1.0-(($f-49)/15.0), 1.5) } else { 0.0 } }
    Apply-BoostAnim $cl $nf $envThHi $false
    $lEarTh = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = if ($f -lt 5) { 0.40 + 0.60 * ($f / 5.0) }
             elseif ($f -le 56) { 0.85 + 0.15 * (0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * ($f - 5) / 14.0)) }
             else { [Math]::Pow([Math]::Max(0.0, 1.0 - (($f - 56) / [Math]::Max(1.0, ($nf - 1 - 56)))), 1.4) }
        $lEarTh.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eaPeak[0]*$g), [int][Math]::Round($eaPeak[1]*$g), [int][Math]::Round($eaPeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'EarsFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lEarTh } ) $true
    $boostedSet['ThrowHi'] = $true
    Write-Output "Added EarsFlare_DS (full throw) + KColor3/EyeFlare_DS release surge to ThrowHi ($nf frames)!"
}


# 2j. Down B (SpecialLw / SpecialAirLw): remove body K3 color boost, keep ONLY EyeFlare_DS cobalt stare!
foreach ($lwn in @('SpecialLw', 'SpecialAirLw')) {
    $ch = $chrGrp.FindChild($lwn, $false)
    if (-not $ch) { continue }
    $nf = [int]$ch.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp $lwn $nf $false
    $lEyeL = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $t = if ($nf -gt 1) { [double]$f / ($nf - 1) } else { 1.0 }
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $envPsychic $f $nf $t)))
        $lEyeL.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$g), [int][Math]::Round($ePeak[1]*$g), [int][Math]::Round($ePeak[2]*$g))))
    }
    $lEarL = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $t = if ($nf -gt 1) { [double]$f / ($nf - 1) } else { 1.0 }
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $envPsychic $f $nf $t)))
        $lEarL.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eaPeak[0]*$g), [int][Math]::Round($eaPeak[1]*$g), [int][Math]::Round($eaPeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'EarsFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lEarL } ) $true
    Set-Clr0Mat $cl 'EyeFlare_DS'  @( @{ Target='ColorRegister0'; Colors=$lEyeL } ) $true
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet[$lwn] = $true
    Write-Output "Removed body K3 boost on $lwn ($nf frames), kept EyeFlare_DS + EarsFlare_DS!"
}


$thBChr = $chrGrp.FindChild('ThrowB', $false)
if ($thBChr) {
    $nf = [int]$thBChr.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp 'ThrowB' $nf $false
    $lEyB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lEaB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lLhB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = if ($f -lt 4) { 0.0 }
             elseif ($f -lt 12) { ($f - 4) / 8.0 }
             elseif ($f -le 32) { 0.84 + 0.16 * (0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * ($f - 12) / 12.0)) }
             elseif ($f -le 46) { [Math]::Pow(1.0 - (($f - 32) / 14.0), 1.4) }
             else { 0.0 }
        $lEyB.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$g), [int][Math]::Round($ePeak[1]*$g), [int][Math]::Round($ePeak[2]*$g))))
        $lEaB.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eaPeak[0]*$g), [int][Math]::Round($eaPeak[1]*$g), [int][Math]::Round($eaPeak[2]*$g))))
        $lLhB.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($rhPeak[0]*$g), [int][Math]::Round($rhPeak[1]*$g), [int][Math]::Round($rhPeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'EyeFlare_DS'   @( @{ Target='ColorRegister0'; Colors=$lEyB } ) $true
    Set-Clr0Mat $cl 'EarsFlare_DS'  @( @{ Target='ConstantColorRegister3'; Colors=$lEaB } ) $true
    Set-Clr0Mat $cl 'LHandFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lLhB } ) $true
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet['ThrowB'] = $true
    Write-Output "Added EyeFlare_DS + EarsFlare_DS + LHandFlare_DS to ThrowB ($nf frames)!"
}


# 2k. Jab (Attack11 -> RHandFlare_DS, bone=54, f7-f9) & Rapid Jab (Attack100* -> LHandFlare_DS, 7f pulse!)
$jabDefs = @(
    @{ Anim='Attack11';       Mat='RHandFlare_DS'; Fn={ param($f,$n) if ($f -lt 3) { 0.0 } elseif ($f -lt 7) { 0.30 + 0.60*(($f-3)/4.0) } elseif ($f -le 15) { 1.0 } elseif ($f -le 25) { [Math]::Pow(1.0-(($f-15)/10.0), 1.35) } else { 0.0 } } },
    @{ Anim='Attack100Start'; Mat='LHandFlare_DS'; Fn={ param($f,$n) 0.85 * ($f / [Math]::Max(1.0, ($n - 1.0))) } },
    @{ Anim='Attack100';      Mat='LHandFlare_DS'; Fn={ param($f,$n) 0.65 + 0.35 * (0.5 + 0.5 * [Math]::Cos(2.0 * [Math]::PI * ($f - 2.0) / 7.0)) } },
    @{ Anim='Attack100End';   Mat='LHandFlare_DS'; Fn={ param($f,$n) 0.85 * [Math]::Pow([Math]::Max(0.0, 1.0 - ($f / [Math]::Max(1.0, ($n - 1.0)))), 1.4) } }
)
foreach ($jd in $jabDefs) {
    $ch = $chrGrp.FindChild($jd.Anim, $false)
    if (-not $ch) { throw "Missing anim $($jd.Anim)" }
    $nf = [int]$ch.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp $jd.Anim $nf $false
    $lk = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = [Math]::Max(0.0, [Math]::Min(1.0, (& $jd.Fn $f $nf)))
        $lk.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($rhPeak[0]*$g), [int][Math]::Round($rhPeak[1]*$g), [int][Math]::Round($rhPeak[2]*$g))))
    }
    Set-Clr0Mat $cl $jd.Mat @( @{ Target='ConstantColorRegister3'; Colors=$lk } ) $true
    Write-Output "Added $($jd.Mat) to $($jd.Anim) ($nf frames)!"
}


# 2l. Dash Attack (AttackDash, 50f): BOTH hands (LHandFlare_DS + RHandFlare_DS, bones 29+54, f9..f28 lunge!)
$daChr = $chrGrp.FindChild('AttackDash', $false)
if ($daChr) {
    $nf = [int]$daChr.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp 'AttackDash' $nf $false
    $lk = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = if ($f -lt 4) { 0.0 }
             elseif ($f -lt 9) { ($f - 4) / 5.0 }
             elseif ($f -le 28) { 1.0 }
             elseif ($f -le 40) { [Math]::Pow(1.0 - (($f - 28) / 12.0), 1.4) }
             else { 0.0 }
        $lk.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($rhPeak[0]*$g), [int][Math]::Round($rhPeak[1]*$g), [int][Math]::Round($rhPeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'LHandFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lk } ) $true
    Set-Clr0Mat $cl 'RHandFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lk } ) $true
    Write-Output "Added BOTH hands (LHandFlare_DS + RHandFlare_DS) to AttackDash ($nf frames)!"
}


# 2m. Missed-tech grounded shadow (DownBoundU/D ramp 0->K2, DownWaitU/D + DownDamageU/D solid K2, SlipWait solid K2!)
$kDown    = @(145, 154, 130)   # midpoint matching DownWait sine pulse start/end!
$kDownLo  = @(118, 126, 106)   # lighter breath (~54%/50%/58%)
$kDownHi  = @(172, 182, 154)   # deeper breath (~33%/29%/40%)
$kDownSol = Make-Solid @(255, $kDown[0], $kDown[1], $kDown[2])
foreach ($dn in @('DownBoundU','DownBoundD','DownWaitU','DownWaitD','DownDamageU','DownDamageD')) {
    $ch = $chrGrp.FindChild($dn, $false)
    if (-not $ch) { continue }
    $nf = [int]$ch.FrameCount
    $isLoop = ($dn -match '^DownWait')
    $cl = Get-OrCreate-Clr0 $clrGrp $dn $nf $isLoop
    if ($dn -match '^DownBound') {
        $dK2 = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        for ($f=0; $f -lt $nf; $f++) {
            $u = [double]$f / [Math]::Max(1, ($nf - 1))
            $b = [Math]::Pow($u, 1.2)
            $dK2.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($kDown[0]*$b), [int][Math]::Round($kDown[1]*$b), [int][Math]::Round($kDown[2]*$b))))
        }
    } elseif ($dn -match '^DownWait') {
        # Gentle 1-cycle breathing pulse (101f ~ 1.7s), seamless f0 == f100 == DownBound f26!
        $dK2 = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
        for ($f=0; $f -lt $nf; $f++) {
            $s = 0.5 + 0.5 * [Math]::Sin(2.0 * [Math]::PI * $f / [Math]::Max(1, ($nf - 1)))
            $dK2.Add((New-Object BrawlLib.Imaging.ARGBPixel(255,
                [int][Math]::Round($kDownLo[0] + ($kDownHi[0] - $kDownLo[0]) * $s),
                [int][Math]::Round($kDownLo[1] + ($kDownHi[1] - $kDownLo[1]) * $s),
                [int][Math]::Round($kDownLo[2] + ($kDownHi[2] - $kDownLo[2]) * $s))))
        }
    } else {
        $dK2 = $kDownSol
    }
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$dK2 },
            @{ Target='ConstantColorRegister3'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$reOff } ) $true
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $boostedSet[$dn] = $true
    Write-Output "Added grounded missed-tech shadow to $dn ($nf frames)!"
}


# 2n. Nair (AttackAirN, 55f): EarsFlare_DS (KColor3, ColAnim-proof!) + EyeFlare_DS pulsing across multi-hits f4..f36!
$naChr = $chrGrp.FindChild('AttackAirN', $false)
if ($naChr) {
    $nf = [int]$naChr.FrameCount
    $cl = Get-OrCreate-Clr0 $clrGrp 'AttackAirN' $nf $false
    $lEaN = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    $lEyN = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
    for ($f=0; $f -lt $nf; $f++) {
        $g = if ($f -lt 4) { [double]$f / 4.0 }
             elseif ($f -le 34) { 0.78 + 0.22 * (0.5 + 0.5 * [Math]::Cos(2.0 * [Math]::PI * ($f - 4.0) / 8.0)) }
             elseif ($f -le 44) { [Math]::Pow(1.0 - (($f - 34.0) / 10.0), 1.4) }
             else { 0.0 }
        $lEaN.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($eaPeak[0]*$g), [int][Math]::Round($eaPeak[1]*$g), [int][Math]::Round($eaPeak[2]*$g))))
        $lEyN.Add((New-Object BrawlLib.Imaging.ARGBPixel(255, [int][Math]::Round($ePeak[0]*$g), [int][Math]::Round($ePeak[1]*$g), [int][Math]::Round($ePeak[2]*$g))))
    }
    Set-Clr0Mat $cl 'EyeFlare_DS'  @( @{ Target='ColorRegister0'; Colors=$lEyN } ) $true
    Set-Clr0Mat $cl 'EarsFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$lEaN } ) $true
    foreach ($mn in @('Body_DS','Head_DS')) {
        Set-Clr0Mat $cl $mn @(
            @{ Target='ColorRegister0'; Colors=$reOff },
            @{ Target='ColorRegister1'; Colors=$reOff },
            @{ Target='ColorRegister2'; Colors=$reOff },
            @{ Target='ConstantColorRegister3'; Colors=$reOff },
            @{ Target='ConstantColorRegister2'; Colors=$reOff }
        )
    }
    Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
    Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
    Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
    $lnChr = $chrGrp.FindChild('LandingAirN', $false)
    if ($lnChr) {
        $lcl = Get-OrCreate-Clr0 $clrGrp 'LandingAirN' ([int]$lnChr.FrameCount) $false
        Set-Clr0Mat $lcl 'EarsFlare_DS' @( @{ Target='ConstantColorRegister3'; Colors=$reOff } ) $true
    }
    $boostedSet['AttackAirN'] = $true
    Write-Output "Added EarsFlare_DS + EyeFlare_DS pulse to AttackAirN ($nf frames) + reset on LandingAirN!"
}

# 3. Clean CLR0 resets on everything else (incl. AttackAir* & Shadow Ball SpecialN*)
$zBody = @(
    @{ Target='ColorRegister0'; Colors=(Make-Solid @(0,0,0,0)) },
    @{ Target='ColorRegister1'; Colors=(Make-Solid @(0,0,0,0)) },
    @{ Target='ColorRegister2'; Colors=(Make-Solid @(0,0,0,0)) },
    @{ Target='ConstantColorRegister3'; Colors=(Make-Solid @(0,0,0,0)) },
    @{ Target='ConstantColorRegister2'; Colors=(Make-Solid @(0,0,0,0)) }
)
$resetCount = 0
foreach ($c in $chrGrp.Children) {
    $rn = $c.Name
    if ($rn -in @('Fuwafuwa','FuwafuwaEnd','Dark') -or $boostedSet.ContainsKey($rn)) { continue }
    if ($rn -match '^(Wait|Walk|Run|Dash|Turn|Fall|Jump|Squat|Landing|Guard|Escape|Attack|Special|Catch|Throw|Cliff|Damage|AirCatch|Passive|Rebound|Stop|Down|Slip|Ottotto)') {
        $cl = Get-OrCreate-Clr0 $clrGrp $rn ([int]$c.FrameCount) $c.Loop
        foreach ($mn in @('Body_DS','Head_DS')) { Set-Clr0Mat $cl $mn $zBody }
        Set-Clr0Mat $cl 'EyeFlare_DS' @( @{ Target='ColorRegister0'; Colors=$reOff } ) $true
        Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
        Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
        Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
        $resetCount++
    }
}
Write-Output "Added clean CLR0 resets to $resetCount animations!"
$etc.Export($outEtc); $etc.Dispose()

$sz = (Get-Item $outEtc).Length
Write-Output ("Raw v119 Etc size: {0:N0} B" -f $sz)
if ($sz -gt 3625000) { throw "MotionEtc v119 too large: $sz B (> 3.625 MB (testing ~1.2 KB above v45) safe limit!)" }

$eBk = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $bkEtc); $eBk.Populate()
$eNw = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $outEtc); $eNw.Populate()
$adB = $eBk.Children[1].Children[0]; $adB.Populate(); $adN = $eNw.Children[1].Children[0]; $adN.Populate()
$lost = 0
foreach ($gn in @('AnmTexSrt(NW4R)','AnmClr(NW4R)')) {
    $gB=$adB.FindChild($gn,$false); $gB.Populate(); $gN=$adN.FindChild($gn,$false); $gN.Populate()
    foreach ($an in $gB.Children) {
        $an.Populate(); $vn=$gN.FindChild($an.Name,$false)
        if(-not $vn){$lost++;continue}; $vn.Populate()
        foreach($mc in $an.Children){ if(-not $vn.FindChild($mc.Name,$false)){$lost++} }
    }
}
$eBk.Dispose(); $eNw.Dispose()

$eChk = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $outEtc); $eChk.Populate()
$adC = $eChk.Children[1].Children[0]; $adC.Populate()
$clrC = $adC.FindChild('AnmClr(NW4R)', $false); $clrC.Populate()
foreach ($an in @('SpecialNStart','SpecialNHold','SpecialNMax')) {
    $c = $clrC.FindChild($an, $false); $c.Populate()
    $bm = $c.FindChild('Body_DS', $false); $bm.Populate()
    $em = $c.FindChild('EyeFlare_DS', $false); $em.Populate()
    $eC0 = $bm.Children | Where-Object { $_.Target -eq 'ColorRegister0' }
    $eC1 = $bm.Children | Where-Object { $_.Target -eq 'ColorRegister1' }
    $eC2 = $bm.Children | Where-Object { $_.Target -eq 'ColorRegister2' }
    $eK2 = $bm.Children | Where-Object { $_.Target -eq 'ConstantColorRegister2' }
    $eK3 = $bm.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    $eEye = $em.Children | Where-Object { $_.Target -eq 'ColorRegister0' }
    Write-Output "READBACK $an (frames=$($c.FrameCount)):"
    $nf = if ($an -eq 'SpecialNStart') { $c.FrameCount } else { 1 }
    for ($f=0; $f -lt $nf; $f++) {
        $pB = $eC0.GetColor($f, 0); $pA = $eC1.GetColor($f, 0); $pC = $eC2.GetColor($f, 0)
        $p2 = $eK2.GetColor($f, 0); $p3 = $eK3.GetColor($f, 0); $pe = $eEye.GetColor($f, 0)
        Write-Output ("  f{0:D2}: A=({1,3},{2,3},{3,3}) B=({4,3},{5,3},{6,3}) C=({7,3},{8,3},{9,3}) | K3=({10,3},{11,3},{12,3}) K2=({13,3},{14,3},{15,3}) Eye=({16,3},{17,3},{18,3})" -f $f,$pA.R,$pA.G,$pA.B,$pB.R,$pB.G,$pB.B,$pC.R,$pC.G,$pC.B,$p3.R,$p3.G,$p3.B,$p2.R,$p2.G,$p2.B,$pe.R,$pe.G,$pe.B)
    }
}

foreach ($pair in @(@{A='AttackAirF'; M='LHandFlare_DS'; Fs=@(0,1,2,6,12,16,20,24,28,32,34,36)}, @{A='AttackAirLw'; M='RFootFlare_DS'; Fs=@(0,11,13,15,17,19,20,22,26,30,34)})) {
    $c = $clrC.FindChild($pair.A, $false); $c.Populate()
    $m = $c.FindChild($pair.M, $false); if (-not $m) { throw "$($pair.M) missing in $($pair.A)" }; $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    Write-Output "READBACK $($pair.A) / $($pair.M):"
    foreach ($f in $pair.Fs) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: K3=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}


foreach ($pair in @(
    @{A='AttackS3S';   M='TailFlare_DS'; Fs=@(0,2,4,5,10,13,18,24)},
    @{A='AttackLw3';   M='TailFlare_DS'; Fs=@(0,2,4,8,12,17,22)},
    @{A='AttackHi3';   M='TailFlare_DS'; Fs=@(0,2,4,5,10,15,20,26)},
    @{A='AttackAirB';  M='TailFlare_DS'; Fs=@(0,3,6,7,12,16,20,25)},
    @{A='AttackAirHi'; M='TailFlare_DS'; Fs=@(0,3,6,7,12,17,23,29)}
)) {
    $c = $clrC.FindChild($pair.A, $false); $c.Populate()
    $m = $c.FindChild($pair.M, $false); if (-not $m) { throw "$($pair.M) missing in $($pair.A)" }; $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    Write-Output "READBACK $($pair.A) / $($pair.M):"
    foreach ($f in $pair.Fs) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: K3=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}


foreach ($pair in @(
    @{A='SpecialS';      M='RHandFlare_DS'; Fs=@(0,2,7,12,26,40,47,54)},
    @{A='SpecialSThrow'; M='RHandFlare_DS'; Fs=@(0,4,14,24,32,40)},
    @{A='CatchAttack';   M='RHandFlare_DS'; Fs=@(0,4,8,12,16,20,24)},
    @{A='ThrowLw';       M='TailFlare_DS';  Fs=@(0,10,13,14,20,24,30,36)},
    @{A='ThrowHi';       M='Body_DS';       Fs=@(0,34,38,41,45,49,56,64)}
)) {
    $c = $clrC.FindChild($pair.A, $false); $c.Populate()
    $m = $c.FindChild($pair.M, $false); if (-not $m) { throw "$($pair.M) missing in $($pair.A)" }; $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    Write-Output "READBACK $($pair.A) / $($pair.M):"
    foreach ($f in $pair.Fs) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: K3=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}


foreach ($pair in @(
    @{A='SpecialS';    Fs=@(0,12,26,40,54)},
    @{A='CatchAttack'; Fs=@(0,6,12,18,24)},
    @{A='ThrowF';      Fs=@(0,10,24,46,70,88)},
    @{A='ThrowHi';     Fs=@(0,34,41,49,64)}
)) {
    $c = $clrC.FindChild($pair.A, $false); $c.Populate()
    $m = $c.FindChild('EyeFlare_DS', $false); $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ColorRegister0' }
    Write-Output "READBACK $($pair.A) / EyeFlare_DS:"
    foreach ($f in $pair.Fs) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: C0=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}
# Assert Side B Body_DS K3=0 and CatchAttack has NO EarsFlare_DS!
$sbB = ($clrC.FindChild('SpecialS',$false).FindChild('Body_DS',$false).Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }).GetColor(0,0)
if ($sbB.R -ne 0 -or $sbB.G -ne 0 -or $sbB.B -ne 0) { throw "SpecialS Body_DS K3 not 0!" }
if ($clrC.FindChild('CatchAttack',$false).FindChild('EarsFlare_DS',$false)) { throw "CatchAttack still has EarsFlare_DS!" }
Write-Output "ASSERT OK: SpecialS Body_DS K3=0 (no bulb!), CatchAttack EarsFlare_DS removed!"


foreach ($an in @('SpecialS','SpecialAirS','SpecialSThrow','SpecialAirSThrow','SpecialLw','SpecialAirLw')) {
    $bm = $clrC.FindChild($an,$false).FindChild('Body_DS',$false); $bm.Populate()
    $k3 = ($bm.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }).GetColor(0,0)
    if ($k3.R -ne 0 -or $k3.G -ne 0 -or $k3.B -ne 0) { throw "$an Body_DS K3 != 0!" }
}
$lwEye = ($clrC.FindChild('SpecialLw',$false).FindChild('EyeFlare_DS',$false).Children | Where-Object { $_.Target -eq 'ColorRegister0' }).GetColor(10,0)
Write-Output ("ASSERT OK: Side B & Down B Body_DS K3=0 | SpecialLw EyeFlare f10=({0},{1},{2})" -f $lwEye.R,$lwEye.G,$lwEye.B)


foreach ($pair in @(
    @{A='SpecialLw';    Fs=@(0,5,10,18,28,39)},
    @{A='SpecialAirLw'; Fs=@(0,5,10,18,28,39)},
    @{A='ThrowHi';      Fs=@(0,5,20,41,56,64,69)}
)) {
    $c = $clrC.FindChild($pair.A, $false); $c.Populate()
    $m = $c.FindChild('EarsFlare_DS', $false); if (-not $m) { throw "EarsFlare_DS missing in $($pair.A)" }; $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    Write-Output "READBACK $($pair.A) / EarsFlare_DS:"
    foreach ($f in $pair.Fs) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: K3=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}


foreach ($pair in @(
    @{A='ThrowF'; M='EarsFlare_DS';  Fs=@(0,10,24,46,70,88)},
    @{A='ThrowF'; M='RHandFlare_DS'; Fs=@(0,10,24,46,70,88)},
    @{A='ThrowB'; M='EarsFlare_DS';  Fs=@(0,4,12,24,32,46)},
    @{A='ThrowB'; M='LHandFlare_DS'; Fs=@(0,4,12,24,32,46)}
)) {
    $c = $clrC.FindChild($pair.A, $false); $c.Populate()
    $m = $c.FindChild($pair.M, $false); if (-not $m) { throw "$($pair.M) missing in $($pair.A)" }; $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    Write-Output "READBACK $($pair.A) / $($pair.M):"
    foreach ($f in $pair.Fs) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: K3=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}
$tbEye = ($clrC.FindChild('ThrowB',$false).FindChild('EyeFlare_DS',$false).Children | Where-Object { $_.Target -eq 'ColorRegister0' }).GetColor(20,0)
Write-Output ("READBACK ThrowB / EyeFlare_DS f20=({0},{1},{2})" -f $tbEye.R,$tbEye.G,$tbEye.B)


foreach ($pair in @(
    @{A='Attack11';       M='RHandFlare_DS'; Fs=@(0,3,6,7,11,15,20,25)},
    @{A='Attack100';      M='LHandFlare_DS'; Fs=@(2,5,9,12,16,30,44)},
    @{A='Attack100End';   M='LHandFlare_DS'; Fs=@(0,7,14)}
)) {
    $c = $clrC.FindChild($pair.A, $false); $c.Populate()
    $m = $c.FindChild($pair.M, $false); if (-not $m) { throw "$($pair.M) missing in $($pair.A)" }; $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    Write-Output "READBACK $($pair.A) / $($pair.M):"
    foreach ($f in $pair.Fs) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: K3=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}


foreach ($mName in @('LHandFlare_DS','RHandFlare_DS')) {
    $m = $clrC.FindChild('AttackDash',$false).FindChild($mName,$false); $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' }
    Write-Output "READBACK AttackDash / ${mName}:"
    foreach ($f in @(0,4,7,9,20,28,34,40)) { $p = $e.GetColor($f, 0); Write-Output ("  f{0:D2}: K3=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B) }
}


foreach ($dn in @('DownBoundU','DownWaitU','DownDamageU')) {
    $m = $clrC.FindChild($dn,$false).FindChild('Body_DS',$false); $m.Populate()
    $e = $m.Children | Where-Object { $_.Target -eq 'ConstantColorRegister2' }
    if ($dn -eq 'DownBoundU') {
        $p0 = $e.GetColor(0,0); $pm = $e.GetColor(13,0); $pe = $e.GetColor(26,0)
        Write-Output ("READBACK DownBoundU / K2: f00=({0},{1},{2}) f13=({3},{4},{5}) f26=({6},{7},{8})" -f $p0.R,$p0.G,$p0.B,$pm.R,$pm.G,$pm.B,$pe.R,$pe.G,$pe.B)
    } elseif ($dn -eq 'DownWaitU') {
        $p0 = $e.GetColor(0,0); $p25 = $e.GetColor(25,0); $p50 = $e.GetColor(50,0); $p75 = $e.GetColor(75,0); $p100 = $e.GetColor(100,0)
        Write-Output ("READBACK DownWaitU / K2 (pulse): f00=({0},{1},{2}) f25=({3},{4},{5}) f50=({6},{7},{8}) f75=({9},{10},{11}) f100=({12},{13},{14})" -f $p0.R,$p0.G,$p0.B,$p25.R,$p25.G,$p25.B,$p50.R,$p50.G,$p50.B,$p75.R,$p75.G,$p75.B,$p100.R,$p100.G,$p100.B)
    } else {
        $p0 = $e.GetColor(0,0)
        Write-Output ("READBACK $dn / K2 (solid): ({0},{1},{2})" -f $p0.R,$p0.G,$p0.B)
    }
}


$ahB = $clrC.FindChild('AppealHi',$false).FindChild('Body_DS',$false); $ahB.Populate()
$ahE = $ahB.Children | Where-Object { $_.Target -eq 'ConstantColorRegister2' }
Write-Output "READBACK AppealHi / K2 (breathing pulse, eyes=0):"
foreach ($f in @(0,13,26,43,61,78,96,112,125)) {
    $p = $ahE.GetColor($f,0)
    Write-Output ("  f{0:D3}: K2=({1,3},{2,3},{3,3})" -f $f,$p.R,$p.G,$p.B)
}


$naC = $clrC.FindChild('AttackAirN',$false); $naC.Populate()
$naEa = ($naC.FindChild('EarsFlare_DS',$false).Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' })
$naEy = ($naC.FindChild('EyeFlare_DS',$false).Children  | Where-Object { $_.Target -eq 'ColorRegister0' })
Write-Output "READBACK AttackAirN / EarsFlare_DS + EyeFlare_DS:"
foreach ($f in @(0,2,4,8,12,20,34,40,44)) {
    $pe = $naEa.GetColor($f,0); $py = $naEy.GetColor($f,0)
    Write-Output ("  f{0:D2}: Ears=({1,3},{2,3},{3,3}) Eye=({4,3},{5,3},{6,3})" -f $f,$pe.R,$pe.G,$pe.B,$py.R,$py.G,$py.B)
}


foreach ($an in @('SpecialNStart','SpecialNHold','SpecialNMax','SpecialNShoot','SpecialNCancel')) {
    $mc = $clrC.FindChild($an,$false); $mc.Populate()
    $fg = ($mc.FindChild('FingFlare_DS',$false).Children | Where-Object { $_.Target -eq 'ConstantColorRegister3' })
    $p0 = $fg.GetColor(0,0); $pm = $fg.GetColor([int]($mc.FrameCount/2),0); $pe = $fg.GetColor($mc.FrameCount-1,0)
    if ($mc.FindChild('LHandFlare_DS',$false) -or $mc.FindChild('RHandFlare_DS',$false)) { throw "$an still has full hand flare!" }
    Write-Output ("READBACK $an / FingFlare_DS: f0=({0},{1},{2}) mid=({3},{4},{5}) end=({6},{7},{8})" -f $p0.R,$p0.G,$p0.B,$pm.R,$pm.G,$pm.B,$pe.R,$pe.G,$pe.B)
}

$eChk.Dispose()

if ($lost -gt 0) { throw "LOST=$lost!" }
Write-Output ("v119 Etc OK: {0:N0} B | LOST=0" -f $sz)
