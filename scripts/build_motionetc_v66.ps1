$ErrorActionPreference = 'Stop'
if ([IntPtr]::Size -ne 4) { throw 'SysWOW64 required' }
param(
    [Parameter(Mandatory=$true)][string]$BackupEtc,
    [Parameter(Mandatory=$true)][string]$OutEtc,
    [string]$BrawlLibPath = "$env:LOCALAPPDATA\Programs\BrawlCrate\BrawlLib.dll"
)
[Reflection.Assembly]::LoadFrom($BrawlLibPath) | Out-Null
$bkEtc = $BackupEtc
$outEtc = $OutEtc
if (Test-Path $outEtc) { Remove-Item $outEtc -Force }

function Get-OrCreate-Srt0($g,$n,$f,$l){ $x=$g.FindChild($n,$false); if(-not $x){ $x=New-Object BrawlLib.SSBB.ResourceNodes.SRT0Node; $x.Name=$n; $x.FrameCount=$f; $x.Loop=$l; $g.AddChild($x) } else { $x.Populate() }; return $x }
function Reset-Srt0Entry($s,$m){ $e=$s.FindChild($m,$false); if($e){$e.Remove()}; $e=New-Object BrawlLib.SSBB.ResourceNodes.SRT0EntryNode; $e.Name=$m; $s.AddChild($e); return $e }
function Get-OrCreate-Clr0($g,$n,$f,$l){ $x=$g.FindChild($n,$false); if(-not $x){ $x=New-Object BrawlLib.SSBB.ResourceNodes.CLR0Node; $x.Name=$n; $x.FrameCount=$f; $x.Loop=$l; $g.AddChild($x) } else { $x.Populate() }; return $x }
function Lerp-Argb([int[]]$c1,[int[]]$c2,[double]$t) {
    $t = [Math]::Max(0.0, [Math]::Min(1.0, $t))
    return New-Object BrawlLib.Imaging.ARGBPixel(
        [int][Math]::Round($c1[0] + ($c2[0]-$c1[0])*$t),
        [int][Math]::Round($c1[1] + ($c2[1]-$c1[1])*$t),
        [int][Math]::Round($c1[2] + ($c2[2]-$c1[2])*$t),
        [int][Math]::Round($c1[3] + ($c2[3]-$c1[3])*$t))
}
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
    foreach ($ent in $entriesByTarget) {
        $e = $m.CreateEntry()
        $e.Target = [BrawlLib.SSBB.Types.Animations.EntryTarget]::($ent.Target)
        $e.ColorMask = if ($useAll) { $maskAll } else { $maskKeepA }
        $pl = $ent.Colors
        if ($pl.Count -eq 1) { $e.MakeSolid($pl[0]) }
        else { $e.MakeList(); for ($f=0; $f -lt $clr.FrameCount; $f++) { $e.SetColor($f, 0, $pl[$f]) } }
    }
}

$rGlow  = @(205, 165,  22,  62)
$rAmber = @(245, 205,  28,  68)
$rCore  = @(255, 238,  42,  78)
$vGlow  = @(205, 195,  32,  92)
$vAmber = @(245, 255, 168, 212)
$vCore  = @(255, 255, 255, 255)

$listA = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listC = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listK = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$listH = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
for ($f=0; $f -lt $fuwaFrames; $f++) {
    $a = 2.0 * [Math]::PI * $f / $fuwaFrames
    $wA = [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 0.0), 3.2)
    $wB = [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 2.0 * [Math]::PI / 3.0), 3.2)
    $wC = [Math]::Pow(0.5 + 0.5 * [Math]::Sin($a + 4.0 * [Math]::PI / 3.0), 3.2)
    $listA.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](195*$wA), [int](230*$wA), [int](255*$wA))))
    $listB.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](255*$wB), [int](215*$wB), [int](135*$wB))))
    $listC.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int](225*$wC), [int](190*$wC), [int](255*$wC))))
    $listK.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, 0, 0, 0)))
    $hb = 0.65 + 0.35 * (0.5 + 0.5 * [Math]::Sin($a))
    $listH.Add((New-Object BrawlLib.Imaging.ARGBPixel([int][Math]::Round(152*$hb), [int][Math]::Round(185*$hb), [int][Math]::Round(28*$hb), [int][Math]::Round(92*$hb))))
}
$fuwaClr = Get-OrCreate-Clr0 $clrGrp 'Fuwafuwa' $fuwaFrames $true
foreach ($mn in @('Body_DS','Head_DS')) {
    Set-Clr0Mat $fuwaClr $mn @(
        @{ Target='ColorRegister0'; Colors=$listB },
        @{ Target='ColorRegister1'; Colors=$listA },
        @{ Target='ColorRegister2'; Colors=$listC },
        @{ Target='ConstantColorRegister0'; Colors=$listK }
    )
}
Set-Clr0Mat $fuwaClr 'BrdHalo_DS'  @( @{ Target='ColorRegister0'; Colors=$listH } ) $true
Set-Clr0Mat $fuwaClr 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=(Make-Solid $vGlow)  } )
Set-Clr0Mat $fuwaClr 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=(Make-Solid $vAmber) } )
Set-Clr0Mat $fuwaClr 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=(Make-Solid $vCore)  } )

$endChr = $chrGrp.FindChild('FuwafuwaEnd',$false); $endFrames = if ($endChr) { [int]$endChr.FrameCount } else { 14 }
$eA = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eB = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eC = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eG = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eM = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eK = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eT = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
$eH = New-Object 'System.Collections.Generic.List[BrawlLib.Imaging.ARGBPixel]'
for ($f=0; $f -lt $endFrames; $f++) {
    $t = if ($endFrames -gt 1) { [double]$f / ($endFrames - 1) } else { 1.0 }
    $k = (1.0 - $t) * (1.0 - $t)
    $eA.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int]($listA[0].R*$k), [int]($listA[0].G*$k), [int]($listA[0].B*$k))))
    $eB.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int]($listB[0].R*$k), [int]($listB[0].G*$k), [int]($listB[0].B*$k))))
    $eC.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, [int]($listC[0].R*$k), [int]($listC[0].G*$k), [int]($listC[0].B*$k))))
    $eG.Add((Lerp-Argb $vGlow  $rGlow  $t))
    $eM.Add((Lerp-Argb $vAmber $rAmber $t))
    $eK.Add((Lerp-Argb $vCore  $rCore  $t))
    $eT.Add((New-Object BrawlLib.Imaging.ARGBPixel(0, 0, 0, 0)))
    $eH.Add((New-Object BrawlLib.Imaging.ARGBPixel([int]($listH[0].A*$k), [int]($listH[0].R*$k), [int]($listH[0].G*$k), [int]($listH[0].B*$k))))
}
$endClr = Get-OrCreate-Clr0 $clrGrp 'FuwafuwaEnd' $endFrames $false
foreach ($mn in @('Body_DS','Head_DS')) {
    Set-Clr0Mat $endClr $mn @(
        @{ Target='ColorRegister0'; Colors=$eB },
        @{ Target='ColorRegister1'; Colors=$eA },
        @{ Target='ColorRegister2'; Colors=$eC },
        @{ Target='ConstantColorRegister0'; Colors=$eT }
    )
}
Set-Clr0Mat $endClr 'BrdHalo_DS'  @( @{ Target='ColorRegister0'; Colors=$eH } ) $true
Set-Clr0Mat $endClr 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$eG } )
Set-Clr0Mat $endClr 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$eM } )
Set-Clr0Mat $endClr 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$eK } )

# Reset EVERY combat/movement/special/aerial/damage/cliff animation (everything except Fuwafuwa, FuwafuwaEnd, Dark!)
# so canceling hover into NAir, FAir, BAir, UAir, DAir, Shadow Ball, Teleport, Confusion, etc. NEVER leaves a white halo!
$zBody = @(
    @{ Target='ColorRegister0'; Colors=(Make-Solid @(0,0,0,0)) },
    @{ Target='ColorRegister1'; Colors=(Make-Solid @(0,0,0,0)) },
    @{ Target='ColorRegister2'; Colors=(Make-Solid @(0,0,0,0)) },
    @{ Target='ConstantColorRegister0'; Colors=(Make-Solid @(0,0,0,0)) }
)
$rhOne = Make-Solid @(0,0,0,0); $rgOne = Make-Solid $rGlow; $raOne = Make-Solid $rAmber; $rcOne = Make-Solid $rCore
$resetCount = 0
foreach ($c in $chrGrp.Children) {
    $rn = $c.Name
    if ($rn -in @('Fuwafuwa','FuwafuwaEnd','Dark')) { continue }
    # Cover every action where hover/overlays could persist!
    if ($rn -match '^(Wait|Walk|Run|Dash|Turn|Fall|Jump|Squat|Landing|Guard|Escape|Attack|Special|Catch|Throw|Cliff|Damage|AirCatch|Passive|Rebound|Stop|Down|Slip|Ottotto)') {
        $cl = Get-OrCreate-Clr0 $clrGrp $rn ([int]$c.FrameCount) $c.Loop
        foreach ($mn in @('Body_DS','Head_DS')) { Set-Clr0Mat $cl $mn $zBody }
        Set-Clr0Mat $cl 'BrdHalo_DS'  @( @{ Target='ColorRegister0'; Colors=$rhOne } ) $true
        Set-Clr0Mat $cl 'BrdGlow_DS'  @( @{ Target='ColorRegister0'; Colors=$rgOne } )
        Set-Clr0Mat $cl 'BrdAmber_DS' @( @{ Target='ColorRegister0'; Colors=$raOne } )
        Set-Clr0Mat $cl 'BrdCore_DS'  @( @{ Target='ColorRegister0'; Colors=$rcOne } )
        $resetCount++
    }
}
Write-Output "Added clean CLR0 resets to $resetCount animations!"
$etc.Export($outEtc); $etc.Dispose()

$sz = (Get-Item $outEtc).Length
if ($sz -gt 3615000) { throw "MotionEtc v66 too large: $sz B (> 3.615 MB safe limit!)" }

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
if ($lost -gt 0) { throw "LOST=$lost!" }
Write-Output ("v66 Etc OK: {0:N0} B | LOST=0" -f $sz)
