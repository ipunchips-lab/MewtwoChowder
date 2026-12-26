param(
    [Parameter(Mandatory=$true)][string]$BasePac,
    [Parameter(Mandatory=$true)][string]$OutUncompPac,
    [Parameter(Mandatory=$true)][string]$CornersPath,
    [string]$TexturesDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'assets\textures'),
    [string]$BrawlLibPath = "$env:LOCALAPPDATA\Programs\BrawlCrate\BrawlLib.dll"
)
$ErrorActionPreference = 'Stop'
if ([IntPtr]::Size -ne 4) { throw 'SysWOW64 required' }
[Reflection.Assembly]::LoadFrom($BrawlLibPath) | Out-Null
Add-Type -AssemblyName System.Drawing

$dir   = $TexturesDir
$inS5  = $BasePac
$tmpUn = $OutUncompPac
if (Test-Path $tmpUn) { Remove-Item $tmpUn -Force }

function Replace-Tex0-Format($texNode, $pngPath, $pixelFormat) {
    $name = $texNode.Name
    $bmp = New-Object System.Drawing.Bitmap($pngPath)
    try {
        $fmt = [BrawlLib.Wii.Textures.WiiPixelFormat]::$pixelFormat
        $map = [BrawlLib.Wii.Textures.TextureConverter]::Get($fmt).EncodeTEX0Texture($bmp, 1)
        $texNode.ReplaceRaw($map); $texNode.Name = $name
    } finally { $bmp.Dispose() }
}
function Get-VcdStride([uint32]$lo, [uint32]$hi) {
    $sz=0; if($lo -band 1){$sz+=1}; for($t=0;$t -lt 8;$t++){if($lo -band (1 -shl ($t+1))){$sz+=1}}
    foreach($sh in @(9,11,13,15)){$v=($lo -shr $sh) -band 3; if($v -eq 2){$sz+=1}elseif($v -eq 3){$sz+=2}}
    for($tc=0;$tc -lt 8;$tc++){$v=($hi -shr ($tc*2)) -band 3; if($v -eq 2){$sz+=1}elseif($v -eq 3){$sz+=2}}
    return $sz
}
function Compute-ArtistSmoothNormals($objsList, $vertsG, $normsG) {
    $acc = @{}
    foreach ($obj in $objsList) {
        $va = $vertsG.FindChild($obj.VertexNode, $false).Vertices
        $na = $normsG.FindChild($obj.NormalNode, $false).Normals
        $addr = $obj.WorkingUncompressed.Address; $len = $obj.WorkingUncompressed.Length
        $b = New-Object byte[] $len; [Runtime.InteropServices.Marshal]::Copy($addr, $b, 0, $len)
        $lo=([uint32]$b[0x0C] -shl 24) -bor ([uint32]$b[0x0D] -shl 16) -bor ([uint32]$b[0x0E] -shl 8) -bor [uint32]$b[0x0F]
        $hi=([uint32]$b[0x10] -shl 24) -bor ([uint32]$b[0x11] -shl 16) -bor ([uint32]$b[0x12] -shl 8) -bor [uint32]$b[0x13]
        $dlSz=([int]$b[0x28] -shl 24) -bor ([int]$b[0x29] -shl 16) -bor ([int]$b[0x2A] -shl 8) -bor [int]$b[0x2B]
        $dlSt=0x20+(([int]$b[0x2C] -shl 24) -bor ([int]$b[0x2D] -shl 16) -bor ([int]$b[0x2E] -shl 8) -bor [int]$b[0x2F])
        $off = 0; if ($lo -band 1) { $off += 1 }
        for ($t=0; $t -lt 8; $t++) { if ($lo -band (1 -shl ($t+1))) { $off += 1 } }
        $posType = ($lo -shr 9) -band 3; $posOff = $off; $off += $(if($posType -eq 2){1}elseif($posType -eq 3){2}else{0})
        $nrmType = ($lo -shr 11) -band 3; $nrmOff = $off
        $stride = Get-VcdStride $lo $hi
        $end = $dlSt + $dlSz; $p = $dlSt
        while ($p -lt $end) {
            $op = $b[$p]
            if ($op -eq 0) { $p++; continue }
            elseif ($op -in @(0x20,0x28,0x30,0x38)) { $p += 5 }
            elseif (($op -band 0x87) -eq 0x80 -and $op -ge 0x80 -and $op -le 0xB8) {
                $cnt = ([int]$b[$p+1] -shl 8) -bor [int]$b[$p+2]; $p += 3
                for ($v=0; $v -lt $cnt; $v++) {
                    $vp = $p + $posOff; $np = $p + $nrmOff
                    $vi = if ($posType -eq 2) { [int]$b[$vp] } else { ([int]$b[$vp] -shl 8) -bor [int]$b[$vp+1] }
                    $ni = if ($nrmType -eq 2) { [int]$b[$np] } else { ([int]$b[$np] -shl 8) -bor [int]$b[$np+1] }
                    $pt = $va[$vi]; $nm = $na[$ni]
                    $k = "{0}|{1}|{2}" -f [int][Math]::Round($pt._x*100),[int][Math]::Round($pt._y*100),[int][Math]::Round($pt._z*100)
                    if (-not $acc.ContainsKey($k)) { $acc[$k] = [double[]]@(0,0,0) }
                    $arr = $acc[$k]; $arr[0]+=[double]$nm._x; $arr[1]+=[double]$nm._y; $arr[2]+=[double]$nm._z
                    $p += $stride
                }
            } else { throw "Bad DL opcode" }
        }
    }
    return $acc
}

Write-Output '=== Building tmp_v100_uncomp.pac (v41 Event Horizon + seamless cosmic crimson-violet tail bulb (world-space TailJ5/TailJ6)!) ==='
$s = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $inS5); $s.Populate()
$tg = $s.FindChild('Texture Data [0]/Textures(NW4R)', $false); $tg.Populate()
Replace-Tex0-Format ($tg.FindChild('Mewtwo_Body', $false)) "$dir\fod_nebula_v63_256.png" 'RGB565'
Replace-Tex0-Format ($tg.FindChild('Mewtwo_Head', $false)) "$dir\star_twinkle_v79_128.png" 'RGB565'
# Reuse Ref1 ('Edge', previously unused 16x16 black!) with CMPR (32 KB!) Gargantua molten bulb texture!
Replace-Tex0-Format ($tg.FindChild('Edge', $false)) "$dir\tail_bulb_v54_128.png" 'CMPR'
Replace-Tex0-Format ($tg.FindChild('Edge2', $false)) "$dir\eye_flare_v92_64.png" 'RGB565'

$md     = $s.FindChild('Model Data [0]/3DModels(NW4R)/FitMewtwo00', $false); $md.Populate()
$mats   = $md.FindChild('Materials', $false); $mats.Populate()
$shs    = $md.FindChild('Shaders', $false);   $shs.Populate()
$objs   = $md.FindChild('Objects', $false);   $objs.Populate()
$vertsG = $md.FindChild('Vertices', $false);  $vertsG.Populate()
$normsG = $md.FindChild('Normals', $false);   $normsG.Populate()
$colsG  = $md.FindChild('Colors', $false);    $colsG.Populate()

# 1. Create dedicated Colors_BodyMask (0,0,0,0) for body/head/limbs (zero nebula AND zero blue glow!)
$bodyMaskCol = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ColorNode
$bodyMaskCol.Name = 'Colors_BodyMask'
$bodyMaskCol.Colors = [BrawlLib.Imaging.RGBAPixel[]]@((New-Object BrawlLib.Imaging.RGBAPixel(0, 0, 0, 0)))
$bodyMaskCol.IsDirty = $true
$colsG.AddChild($bodyMaskCol)

# 2. Expand tail-only color node to 101 RGBA gradient entries (0..100):
#    Alpha drives Stage5 nebula blend (0 -> 255); RGB drives Stage6 locked obsidian-plum -> wine-burgundy -> cosmic crimson-ruby tip!
$tailCol = $colsG.FindChild('newertail3_polygon3__01 - Default', $false)
$ramp = New-Object 'BrawlLib.Imaging.RGBAPixel[]' 101
function Lerp-Rgb3([double[]]$c1, [double[]]$c2, [double]$u) {
    return @([int][Math]::Round($c1[0]+($c2[0]-$c1[0])*$u), [int][Math]::Round($c1[1]+($c2[1]-$c1[1])*$u), [int][Math]::Round($c1[2]+($c2[2]-$c1[2])*$u))
}
for ($i=0; $i -le 100; $i++) {
    $t = [double]$i / 100.0
    $a = [byte][Math]::Round(104.0 * [Math]::Pow($t, 1.20))
    if ($t -lt 0.35)     { $rgb = Lerp-Rgb3 @(0,0,0) @(18,3,26) ($t / 0.35) }
    elseif ($t -lt 0.72) { $rgb = Lerp-Rgb3 @(18,3,26) @(38,5,28) (($t - 0.35) / 0.37) }
    else                 { $rgb = Lerp-Rgb3 @(38,5,28) @(54,9,22) (($t - 0.72) / 0.28) }
    $ramp[$i] = New-Object BrawlLib.Imaging.RGBAPixel([byte]$rgb[0], [byte]$rgb[1], [byte]$rgb[2], $a)
}
$tailCol.Colors = $ramp
$tailCol.IsDirty = $true

# Rebind ONLY polygon0,1,2,4,5,6,7 to Colors_BodyMask (leaving polygon8/9 eyes on original 128,128,128!)
$objType  = [BrawlLib.SSBB.ResourceNodes.MDL0ObjectNode]
$colType  = [BrawlLib.SSBB.ResourceNodes.MDL0ColorNode]
$fClrSet  = $objType.GetField('_colorSet', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fElemIdx = $objType.GetField('_elementIndices', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fClrObjs = $colType.GetField('_objects', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$bodyMaskList = $fClrObjs.GetValue($bodyMaskCol)

$tailList = $fClrObjs.GetValue($tailCol)
foreach ($on in @('polygon1','polygon3')) {
    $ob = $objs.FindChild($on, $false)
    $cs = $fClrSet.GetValue($ob)
    $cs[0] = $tailCol
    if ($tailList -and -not $tailList.Contains($ob)) { $tailList.Add($ob) }
    $ea = [int16[]]($fElemIdx.GetValue($ob).Clone())
    $ea[2] = [int16]$tailCol.Index
    $fElemIdx.SetValue($ob, $ea)
    $ob.IsDirty = $true
}
foreach ($on in @('polygon0','polygon2','polygon4','polygon5','polygon6','polygon7')) {
    $ob = $objs.FindChild($on, $false)
    $cs = $fClrSet.GetValue($ob)
    $cs[0] = $bodyMaskCol
    if ($bodyMaskList -and -not $bodyMaskList.Contains($ob)) { $bodyMaskList.Add($ob) }
    $ea = [int16[]]($fElemIdx.GetValue($ob).Clone())
    $ea[2] = [int16]$bodyMaskCol.Index
    $fElemIdx.SetValue($ob, $ea)
    $ob.IsDirty = $true
}

# 3. Configure Body_DS & Head_DS: unlit vertex color pass-through (LightChannel0 = raw Color0 0..1!) + Ref1 EnvCamera!
$tMatSrc = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorMaterialSource').PropertyType
$tAmbSrc = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorAmbientSource').PropertyType
$tDiffFn = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorDiffuseFunction').PropertyType
$tAttnFn = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorAttenuation').PropertyType

$zeroC  = New-Object BrawlLib.Imaging.GXColorS10(0, 0, 0, 0)
$zeroC1 = New-Object BrawlLib.Imaging.GXColorS10(255, 0, 0, 0)
foreach ($mn in @('Body_DS','Head_DS')) {
    $bm = $mats.FindChild($mn, $false); $bm.Populate()
    $bm.Color0 = $zeroC; $bm.Color1 = $zeroC1; $bm.Color2 = $zeroC; $bm.ConstantColor0 = $zeroC; $bm.ConstantColor2 = $zeroC; $bm.ConstantColor3 = $zeroC
    $bm.LightSetIndex = [sbyte]-1; $bm.FogIndex = [sbyte]-1
    $bm.C1ColorEnabled = $false; $bm.C1AlphaEnabled = $false
    $bm.C1ColorMaterialSource  = [Enum]::Parse($tMatSrc, 'Vertex')
    $bm.C1ColorDiffuseFunction = $bm.C2ColorDiffuseFunction
    $bm.C1AlphaMaterialSource  = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1AlphaMaterialSource').PropertyType, 'Vertex')
    $bm.C1AlphaDiffuseFunction = $bm.C2AlphaDiffuseFunction
    # Ref1 ('Edge') -> exact EnvCamera Geometry mapping matching Ref0 (no bone seams after TM1 patch!)
    $r0 = $bm.Children[0]; $r1 = $bm.Children[1]
    $r1.MapMode = $r0.MapMode
    $r1.Coordinates = $r0.Coordinates
    $r1.InputForm = $r0.InputForm
    $r1.Projection = $r0.Projection
    $r1.Normalize = $r0.Normalize
    $r1.IdentityMatrix = $false
    $r1.HasTextureMatrix = $true
    $r1.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $r1.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $r1.Scale = New-Object BrawlLib.Internal.Vector2(0.32, 0.32)
    $r1.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)
    $r1.Rotation = 0.0
    $bm.Children[2].Scale = New-Object BrawlLib.Internal.Vector2(0.28, 0.28)
}

$regPrev  = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('ColorRegister').PropertyType, 'OutputColor')
$aRegPrev = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('AlphaRegister').PropertyType, 'OutputAlpha')
$rasC0    = [BrawlLib.Wii.Graphics.ColorSelChan]::LightChannel0

# 4. Keep Shader 1 Stages 0..4 exact v41 (Swap1/2/3 stars!), ADD Stage5 lerp(Output, TailBulb(Ref1), RasterColor)!
$sh1 = $shs.FindChild('Shader 1', $false); $sh1.Populate()
$swapProp = [BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('TextureSwap')
$swapType = $swapProp.PropertyType
function To-SwapVal($idx) {
    if ($swapType.IsEnum) { return [Enum]::ToObject($swapType, $idx) }
    return [Convert]::ChangeType($idx, $swapType)
}
$sh1.Swap1Red='Red';   $sh1.Swap1Green='Red';   $sh1.Swap1Blue='Red';   $sh1.Swap1Alpha='Alpha'
$sh1.Swap2Red='Green'; $sh1.Swap2Green='Green'; $sh1.Swap2Blue='Green'; $sh1.Swap2Alpha='Alpha'
$sh1.Swap3Red='Blue';  $sh1.Swap3Green='Blue';  $sh1.Swap3Blue='Blue';  $sh1.Swap3Alpha='Alpha'
foreach ($cfg in @(
    @{ Stage='Stage2'; Swap=1; ColorArg='Color1' },
    @{ Stage='Stage3'; Swap=2; ColorArg='Color0' },
    @{ Stage='Stage4'; Swap=3; ColorArg='Color2' }
)) {
    $st = $sh1.FindChild($cfg.Stage, $false)
    $st.TextureEnabled = $true
    $st.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap2
    $st.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord2
    $st.TextureSwap = (To-SwapVal $cfg.Swap)
    $st.RasterColor = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
    $st.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
    $st.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::TextureColor
    $st.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::($cfg.ColorArg)
    $st.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
    $st.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add
    $st.ColorClamp = $true; $st.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.ColorRegister = $regPrev
    $st.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
    $st.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
    $st.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
    $st.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
    $st.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
    $st.AlphaClamp = $true; $st.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.AlphaRegister = $aRegPrev
}
# Ensure Stage0 does NOT leak TailBulb texture onto body (Output=Zero before Stage1 Mewtwo_Body!)
$sh1s0 = $sh1.FindChild('Stage0', $false)
$sh1s0.TextureEnabled = $false; $sh1s0.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero; $sh1s0.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::Zero; $sh1s0.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::Zero; $sh1s0.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::Zero

# Stage5: clamp(OutputColor * (1 - K2)) -> darkens ONLY body/nebula/stars (BEFORE ears & tail bulb are drawn!)
$st5 = $sh1.FindChild('Stage5', $false)
if (-not $st5) { $st5 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $st5.Name = 'Stage5'; $sh1.AddChild($st5) }
$st5.TextureEnabled = $false
$st5.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7
$st5.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$st5.TextureSwap = (To-SwapVal 0)
$st5.RasterColor = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$st5.ConstantColorSelection = [BrawlLib.Wii.Graphics.TevKColorSel]::ConstantColor2_RGB
$st5.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st5.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st5.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::ConstantColorSelection
$st5.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st5.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Subtract
$st5.ColorClamp = $true; $st5.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st5.ColorRegister = $regPrev
$st5.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st5.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st5.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st5.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
$st5.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
$st5.AlphaClamp = $true; $st5.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st5.AlphaRegister = $aRegPrev

# Stage6: lerp(OutputColor, TailBulb(Ref1/TexMap1/TexCoord1), RasterAlpha) -> wine-crimson mist UNTOUCHED by K2 darkening!
$st6 = $sh1.FindChild('Stage6', $false)
if (-not $st6) { $st6 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $st6.Name = 'Stage6'; $sh1.AddChild($st6) }
$st6.TextureEnabled = $true
$st6.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap1
$st6.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord1
$st6.TextureSwap = (To-SwapVal 0)
$st6.RasterColor = $rasC0
$st6.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st6.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$st6.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::RasterAlpha
$st6.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st6.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st6.ColorClamp = $true; $st6.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st6.ColorRegister = $regPrev
$st6.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st6.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st6.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st6.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
$st6.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
$st6.AlphaClamp = $true; $st6.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st6.AlphaRegister = $aRegPrev

# Stage7: clamp(OutputColor + RasterColor) -> locked wine-crimson tip UNTOUCHED by K2 darkening!
$st7 = $sh1.FindChild('Stage7', $false)
if (-not $st7) { $st7 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $st7.Name = 'Stage7'; $sh1.AddChild($st7) }
$st7.TextureEnabled = $false
$st7.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7
$st7.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$st7.RasterColor = $rasC0
$st7.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::RasterColor
$st7.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st7.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st7.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st7.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st7.ColorClamp = $true; $st7.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st7.ColorRegister = $regPrev
$st7.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st7.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st7.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st7.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
$st7.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
$st7.AlphaClamp = $true; $st7.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st7.AlphaRegister = $aRegPrev

# Stage8: clamp(OutputColor * (1 + K3)) pass 1
$st8 = $sh1.FindChild('Stage8', $false)
if (-not $st8) { $st8 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $st8.Name = 'Stage8'; $sh1.AddChild($st8) }
$st8.TextureEnabled = $false
$st8.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7
$st8.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$st8.RasterColor = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$st8.ConstantColorSelection = [BrawlLib.Wii.Graphics.TevKColorSel]::ConstantColor3_RGB
$st8.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st8.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st8.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::ConstantColorSelection
$st8.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st8.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st8.ColorClamp = $true; $st8.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st8.ColorRegister = $regPrev
$st8.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st8.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st8.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st8.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
$st8.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
$st8.AlphaClamp = $true; $st8.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st8.AlphaRegister = $aRegPrev

# Stage9: clamp(OutputColor * (1 + K3)) pass 2 -> total boost = (1 + K3)^2
$st9 = $sh1.FindChild('Stage9', $false)
if (-not $st9) { $st9 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $st9.Name = 'Stage9'; $sh1.AddChild($st9) }
$st9.TextureEnabled = $false
$st9.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7
$st9.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$st9.RasterColor = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$st9.ConstantColorSelection = [BrawlLib.Wii.Graphics.TevKColorSel]::ConstantColor3_RGB
$st9.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$st9.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st9.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::ConstantColorSelection
$st9.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st9.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$st9.ColorClamp = $true; $st9.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st9.ColorRegister = $regPrev
$st9.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st9.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st9.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st9.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
$st9.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
$st9.AlphaClamp = $true; $st9.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st9.AlphaRegister = $aRegPrev

# 5. Exact v41 3-stage lit Event Horizon Shader 7 & shells (+0.24 / +0.125 / +0.068)
$sh7 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ShaderNode
$sh7.Name = 'Shader 7'; $shs.AddChild($sh7)
$sh7.TextureRef0 = $false; $sh7.TextureRef1 = $false; $sh7.TextureRef2 = $false; $sh7.TextureRef3 = $false
$sh7.TextureRef4 = $false; $sh7.TextureRef5 = $false; $sh7.TextureRef6 = $false; $sh7.TextureRef7 = $false

$s0 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode
$s0.Name = 'Stage0'; $sh7.AddChild($s0)
$s0.TextureEnabled = $false; $s0.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7; $s0.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$s0.RasterColor = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$s0.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Color0; $s0.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$s0.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::Zero; $s0.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$s0.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add; $s0.ColorClamp = $true; $s0.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $s0.ColorRegister = $regPrev
$s0.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $s0.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$s0.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $s0.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::Alpha0
$s0.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $s0.AlphaClamp = $true; $s0.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $s0.AlphaRegister = $aRegPrev

foreach ($sc in @(@{Name='Stage1'; Col='Color1'}, @{Name='Stage2'; Col='Color2'})) {
    $st = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode
    $st.Name = $sc.Name; $sh7.AddChild($st)
    $st.TextureEnabled = $false; $st.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7; $st.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
    $st.RasterColor = $rasC0
    $st.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
    $st.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::RasterColor
    $st.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::($sc.Col)
    $st.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::OutputColor
    $st.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add; $st.ColorClamp = $true; $st.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.ColorRegister = $regPrev
    $st.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
    $st.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
    $st.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $st.AlphaClamp = $true; $st.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.AlphaRegister = $aRegPrev
}

$bodyMatRef = $mats.FindChild('Body_DS', $false)
$matWhite   = New-Object BrawlLib.Imaging.RGBAPixel(255, 255, 255, 255)
$ambZero    = New-Object BrawlLib.Imaging.RGBAPixel(0, 0, 0, 255)
function New-GwLitRimPair($name, $insertIdx, $c0, $c1, $c2, $blend, $dstFactor) {
    $m = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
    $m.Name = $name; $mats.InsertChild($m, $true, $insertIdx)
    $m.ShaderNode = $sh7; $m.XLUMaterial = $false
    $m.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Outside
    $m.EnableDepthTest = $true; $m.EnableDepthUpdate = $false
    $m.DepthFunction = [BrawlLib.Wii.Graphics.GXCompare]::LessOrEqual
    $m.EnableBlend = $blend
    $m.SrcFactor = [BrawlLib.Wii.Graphics.BlendFactor]::SourceAlpha; $m.DstFactor = $dstFactor
    $m.Comp0 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always; $m.Comp1 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always
    $m.Ref0 = 0; $m.Ref1 = 0; $m.CompareBeforeTexture = $true
    $m.LightSetIndex = [sbyte]20; $m.FogIndex = [sbyte]-1
    $m.C1ColorEnabled = $true; $m.C1AlphaEnabled = $false
    $m.C1ColorMaterialSource  = [Enum]::Parse($tMatSrc, 'Register')
    $m.C1ColorAmbientSource   = [Enum]::Parse($tAmbSrc, 'Register')
    $m.C1ColorDiffuseFunction = [Enum]::Parse($tDiffFn, 'Clamped')
    $m.C1ColorAttenuation     = [Enum]::Parse($tAttnFn, 'Spotlight')
    $m.C1MaterialColor = $matWhite; $m.C1AmbientColor = $ambZero
    $m.C1AlphaDiffuseFunction = $bodyMatRef.C2AlphaDiffuseFunction
    $m.Color0 = $c0; $m.Color1 = $c1; $m.Color2 = $c2
    $m.IndirectShaderStages = 0

    $em = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
    $em.Name = "${name}_ExtMtl"; $mats.AddChild($em)
    $em.ShaderNode = $sh7; $em.XLUMaterial = $false
    $em.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Outside
    $em.EnableDepthTest = $true; $em.EnableDepthUpdate = $false
    $em.Color0 = $c0; $em.Color1 = $c1; $em.Color2 = $c2
    $em.LightSetIndex = [sbyte]-1; $em.FogIndex = [sbyte]-1
    $em.IndirectShaderStages = 0
    return $m
}

$glowC0  = New-Object BrawlLib.Imaging.GXColorS10(205, 165,  22,  62)
$glowC1  = New-Object BrawlLib.Imaging.GXColorS10(255, 255, 255, 255)
$glowC2  = New-Object BrawlLib.Imaging.GXColorS10(255, 165, 165, 165)
$amberC0 = New-Object BrawlLib.Imaging.GXColorS10(245, 205,  28,  68)
$coreC0  = New-Object BrawlLib.Imaging.GXColorS10(255, 238,  42,  78)
# BrdHalo_DS removed in v93 (freed ~180 KB for EyeFlare_DS!)




$matGlow  = New-GwLitRimPair 'BrdGlow_DS'  7 $glowC0  $glowC1 $glowC2 $true  ([BrawlLib.Wii.Graphics.BlendFactor]::One)
$matAmber = New-GwLitRimPair 'BrdAmber_DS' 8 $amberC0 $glowC1 $glowC2 $true  ([BrawlLib.Wii.Graphics.BlendFactor]::InverseSourceAlpha)
$matCore  = New-GwLitRimPair 'BrdCore_DS' 9 $coreC0  $glowC1 $glowC2 $false ([BrawlLib.Wii.Graphics.BlendFactor]::InverseSourceAlpha)

foreach ($o in $objs.Children) {
    foreach ($dc in $o.DrawCalls) { $dc.DrawPriority = [byte]([int]$dc.DrawPriority + 8) }
    $o.OnDrawCallsChanged(); $o.IsDirty = $true
}

$multiNames = @('polygon0','polygon1','polygon2','polygon3','polygon4','polygon5')
$headNames  = @('polygon6','polygon7')
$multiObjs  = $multiNames | ForEach-Object { $objs.FindChild($_, $false) }
$headObjs   = $headNames  | ForEach-Object { $objs.FindChild($_, $false) }
$normMulti  = Compute-ArtistSmoothNormals $multiObjs $vertsG $normsG
$normHead   = Compute-ArtistSmoothNormals $headObjs  $vertsG $normsG

$vtxType  = [BrawlLib.SSBB.ResourceNodes.MDL0VertexNode]
$fVtxNode = $objType.GetField('_vertexNode', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fVtxObjs = $vtxType.GetField('_objects', [Reflection.BindingFlags]'Public,NonPublic,Instance')

$shells = @(
    
    @{ Prefix='brdG'; Mat=$matGlow;  Inflate=[single]0.28;  Prio=[byte]2 },
    @{ Prefix='brdA'; Mat=$matAmber; Inflate=[single]0.135; Prio=[byte]3 },
    @{ Prefix='brdC'; Mat=$matCore;  Inflate=[single]0.068; Prio=[byte]4 }
)
foreach ($shCfg in $shells) {
    foreach ($group in @(@{Names=$multiNames; Norms=$normMulti})) {
        foreach ($on in $group.Names) {
            $srcObj = $objs.FindChild($on, $false)
            $srcVerts = $vertsG.FindChild($srcObj.VertexNode, $false).Vertices
            $newVerts = New-Object 'BrawlLib.Internal.Vector3[]' $srcVerts.Length
            for ($vi = 0; $vi -lt $srcVerts.Length; $vi++) {
                $pt = $srcVerts[$vi]
                $k = "{0}|{1}|{2}" -f [int][Math]::Round($pt._x*100),[int][Math]::Round($pt._y*100),[int][Math]::Round($pt._z*100)
                $ac = $group.Norms[$k]
                if ($ac) {
                    $ln = [Math]::Sqrt($ac[0]*$ac[0]+$ac[1]*$ac[1]+$ac[2]*$ac[2])
                    if ($ln -gt 1e-6) {
                        $newVerts[$vi] = New-Object BrawlLib.Internal.Vector3(
                            [single]($pt._x + $shCfg.Inflate*($ac[0]/$ln)),
                            [single]($pt._y + $shCfg.Inflate*($ac[1]/$ln)),
                            [single]($pt._z + $shCfg.Inflate*($ac[2]/$ln)))
                        continue
                    }
                }
                $newVerts[$vi] = $pt
            }
            $vNode = New-Object BrawlLib.SSBB.ResourceNodes.MDL0VertexNode
            $vNode.Name = "Verts_$($shCfg.Prefix)_$on"; $vNode.ForceFloat = $true; $vNode.ForceRebuild = $true; $vNode.Vertices = $newVerts
            $vertsG.AddChild($vNode)

            $newObj = $srcObj.HardCopy(); $newObj.Name = "$($shCfg.Prefix)_$on"; $objs.AddChild($newObj)
            $fVtxNode.SetValue($newObj, $vNode)
            $objList = $fVtxObjs.GetValue($vNode)
            if ($objList -and -not $objList.Contains($newObj)) { $objList.Add($newObj) }
            $ea = [int16[]]($fElemIdx.GetValue($newObj).Clone()); $ea[0] = [int16]$vNode.Index; $fElemIdx.SetValue($newObj, $ea)

            while ($newObj.DrawCalls.Count -gt 1) {
                $extra = $newObj.DrawCalls[$newObj.DrawCalls.Count - 1]; $extra.MaterialNode = $null
                $newObj.DrawCalls.RemoveAt($newObj.DrawCalls.Count - 1)
            }
            $visBone = $srcObj.DrawCalls[0].VisibilityBoneNode
            $dc0 = $newObj.DrawCalls[0]; $dc0.MaterialNode = $shCfg.Mat
            $dc0.DrawPass = [BrawlLib.SSBB.ResourceNodes.DrawCall+DrawPassType]::Opaque; $dc0.DrawPriority = $shCfg.Prio
            if ($visBone) { $dc0.VisibilityBoneNode = $visBone }
            $newObj.OnDrawCallsChanged(); $newObj.IsDirty = $true
        }
    }
}


# 6. Slot-5-isolated cosmic eye flare (Shader 8 + EyeFlare_DS + eyeF_polygon8/9, 100% off at rest, additive cyan-white glint on Hover!)
$sh8 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ShaderNode
$sh8.Name = 'Shader 8'; $shs.AddChild($sh8)
$sh8.TextureRef0 = $true;  $sh8.TextureRef1 = $false; $sh8.TextureRef2 = $false; $sh8.TextureRef3 = $false
$sh8.TextureRef4 = $false; $sh8.TextureRef5 = $false; $sh8.TextureRef6 = $false; $sh8.TextureRef7 = $false
$e0 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode
$e0.Name = 'Stage0'; $sh8.AddChild($e0)
$e0.TextureEnabled = $true
$e0.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap0
$e0.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord0
$e0.RasterColor = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$e0.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$e0.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$e0.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::Color0
$e0.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$e0.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$e0.ColorClamp = $true; $e0.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $e0.ColorRegister = $regPrev
$e0.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$e0.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$e0.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$e0.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::Alpha0
$e0.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
$e0.AlphaClamp = $true; $e0.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $e0.AlphaRegister = $aRegPrev

$matEye = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$matEye.Name = 'EyeFlare_DS'; $mats.InsertChild($matEye, $true, 10)
$matEye.ShaderNode = $sh8; $matEye.XLUMaterial = $false
$matEye.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
$matEye.EnableDepthTest = $true; $matEye.EnableDepthUpdate = $false
$matEye.DepthFunction = [BrawlLib.Wii.Graphics.GXCompare]::LessOrEqual
$matEye.EnableBlend = $true
$matEye.SrcFactor = [BrawlLib.Wii.Graphics.BlendFactor]::One
$matEye.DstFactor = [BrawlLib.Wii.Graphics.BlendFactor]::One
$matEye.Comp0 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always; $matEye.Comp1 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always
$matEye.Ref0 = 0; $matEye.Ref1 = 0; $matEye.CompareBeforeTexture = $true
$matEye.LightSetIndex = [sbyte]-1; $matEye.FogIndex = [sbyte]-1
$matEye.C1ColorEnabled = $false; $matEye.C1AlphaEnabled = $false
$matEye.Color0 = $zeroC
$matEye.IndirectShaderStages = 0

$rEye = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode
$rEye.Name = 'Edge2'; $matEye.AddChild($rEye)
$rEye.Texture = 'Edge2'
$tMapMode   = $rEye.GetType().GetProperty('MapMode').PropertyType
$tSrcRow    = $rEye.GetType().GetProperty('Coordinates').PropertyType
$tInputForm = $rEye.GetType().GetProperty('InputForm').PropertyType
$tProj      = $rEye.GetType().GetProperty('Projection').PropertyType
$rEye.MapMode = [Enum]::Parse($tMapMode, 'TexCoord')
$rEye.Coordinates = [Enum]::Parse($tSrcRow, 'TexCoord0')
$rEye.InputForm = [Enum]::Parse($tInputForm, 'AB11')
$rEye.Projection = [Enum]::Parse($tProj, 'ST')
$rEye.Normalize = $false
$rEye.IdentityMatrix = $true
$rEye.HasTextureMatrix = $false
$rEye.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp
$rEye.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp
$rEye.Scale = New-Object BrawlLib.Internal.Vector2(1.0, 1.0)
$rEye.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)
$rEye.Rotation = 0.0

$matEyeExt = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$matEyeExt.Name = 'EyeFlare_DS_ExtMtl'; $mats.AddChild($matEyeExt)
$matEyeExt.ShaderNode = $sh8; $matEyeExt.XLUMaterial = $false
$matEyeExt.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
$matEyeExt.EnableDepthTest = $true; $matEyeExt.EnableDepthUpdate = $false
$matEyeExt.Color0 = $zeroC; $matEyeExt.LightSetIndex = [sbyte]-1; $matEyeExt.FogIndex = [sbyte]-1
$matEyeExt.IndirectShaderStages = 0

foreach ($en in @('polygon8','polygon9')) {
    $srcObj = $objs.FindChild($en, $false)
    $srcVerts = $vertsG.FindChild($srcObj.VertexNode, $false).Vertices
    $srcNorms = $normsG.FindChild($srcObj.NormalNode, $false).Normals
    $cx=0.0; $cy=0.0; $cz=0.0
    foreach ($pt in $srcVerts) { $cx += $pt._x; $cy += $pt._y; $cz += $pt._z }
    $cx /= $srcVerts.Length; $cy /= $srcVerts.Length; $cz /= $srcVerts.Length
    $nx=0.0; $ny=0.0; $nz=0.0
    foreach ($nm in $srcNorms) { $nx += $nm._x; $ny += $nm._y; $nz += $nm._z }
    $nl = [Math]::Sqrt($nx*$nx + $ny*$ny + $nz*$nz)
    if ($nl -gt 1e-6) { $nx /= $nl; $ny /= $nl; $nz /= $nl } else { $nx=0; $ny=0; $nz=1 }
    if ($nz -lt 0) { $nx = -$nx; $ny = -$ny; $nz = -$nz }
    Write-Output ("  EyeFlare $en centroid=({0:F2},{1:F2},{2:F2}) fwdNrm=({3:F2},{4:F2},{5:F2})" -f $cx,$cy,$cz,$nx,$ny,$nz)
    $newVerts = New-Object 'BrawlLib.Internal.Vector3[]' $srcVerts.Length
    $rad = 1.48; $push = 0.045
    for ($vi=0; $vi -lt $srcVerts.Length; $vi++) {
        $pt = $srcVerts[$vi]
        $newVerts[$vi] = New-Object BrawlLib.Internal.Vector3(
            [single]($cx + ($pt._x - $cx)*$rad + $nx*$push),
            [single]($cy + ($pt._y - $cy)*$rad + $ny*$push),
            [single]($cz + ($pt._z - $cz)*$rad + $nz*$push))
    }
    $vNode = New-Object BrawlLib.SSBB.ResourceNodes.MDL0VertexNode
    $vNode.Name = "Verts_eyeF_$en"; $vNode.ForceFloat = $true; $vNode.ForceRebuild = $true; $vNode.Vertices = $newVerts
    $vertsG.AddChild($vNode)

    $newObj = $srcObj.HardCopy(); $newObj.Name = "eyeF_$en"; $objs.AddChild($newObj)
    $fVtxNode.SetValue($newObj, $vNode)
    $objList = $fVtxObjs.GetValue($vNode)
    if ($objList -and -not $objList.Contains($newObj)) { $objList.Add($newObj) }
    $ea = [int16[]]($fElemIdx.GetValue($newObj).Clone()); $ea[0] = [int16]$vNode.Index; $fElemIdx.SetValue($newObj, $ea)

    $fDCs = $objType.GetField('_drawCalls', [Reflection.BindingFlags]'Public,NonPublic,Instance')
    $dcList = $fDCs.GetValue($newObj)
    while ($dcList.Count -gt 1) {
        $extra = $dcList[$dcList.Count - 1]; $extra.MaterialNode = $null
        $dcList.RemoveAt($dcList.Count - 1)
    }
    $visBone = $srcObj.DrawCalls[0].VisibilityBoneNode
    $dc0 = $dcList[0]; $dc0.MaterialNode = $matEye
    $dc0.DrawPass = [BrawlLib.SSBB.ResourceNodes.DrawCall+DrawPassType]::Opaque; $dc0.DrawPriority = [byte]10
    if ($visBone) { $dc0.VisibilityBoneNode = $visBone }
    $newObj.OnDrawCallsChanged(); $newObj.IsDirty = $true
}


# 7. Slot-5-isolated Fair/Dair limb flare overlays (Shader 9 + LHandFlare_DS + RFootFlare_DS, KColor3=0 at rest, Zero ColAnim clash!)
$colHand = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ColorNode
$colHand.Name = 'Colors_LHandFlare'
$colFoot = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ColorNode
$colFoot.Name = 'Colors_RFootFlare'
$rampHand = New-Object 'BrawlLib.Imaging.RGBAPixel[]' 101
$rampFoot = New-Object 'BrawlLib.Imaging.RGBAPixel[]' 101
$rampHand[0] = New-Object BrawlLib.Imaging.RGBAPixel(0, 0, 0, 0)
$rampFoot[0] = New-Object BrawlLib.Imaging.RGBAPixel(0, 0, 0, 0)
for ($i=1; $i -le 100; $i++) {
    $t = [double]$i / 100.0
    # True zero-cliff smooth exponential wine-crimson -> ruby ramp (preserves exact base->tip gradient, zero cutoff band!)
    $r = [byte][Math]::Round(245.0 * [Math]::Pow($t, 1.75))
    $g = [byte][Math]::Round(52.0  * [Math]::Pow($t, 2.35))
    $b = [byte][Math]::Round(126.0 * [Math]::Pow($t, 1.80))
    $px = New-Object BrawlLib.Imaging.RGBAPixel($r, $g, $b, [byte](155 + $i))
    $rampHand[$i] = $px
    $rampFoot[$i] = $px
}
$colHand.Colors = $rampHand; $colHand.IsDirty = $true; $colsG.AddChild($colHand)
$colFoot.Colors = $rampFoot; $colFoot.IsDirty = $true; $colsG.AddChild($colFoot)

# Wine-crimson tail bulb flare color ramp (matching existing bulb hue, incandescent glow on Bair/Uair/Ftilt/Dtilt!)
$colTailF = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ColorNode
$colTailF.Name = 'Colors_TailFlare'
$rampTailF = New-Object 'BrawlLib.Imaging.RGBAPixel[]' 101
$rampTailF[0] = New-Object BrawlLib.Imaging.RGBAPixel(0, 0, 0, 0)
for ($i=1; $i -le 100; $i++) {
    $t = [double]$i / 100.0
    $r = [byte][Math]::Round(245.0 * [Math]::Pow($t, 1.75))
    $g = [byte][Math]::Round(52.0  * [Math]::Pow($t, 2.35))
    $b = [byte][Math]::Round(126.0 * [Math]::Pow($t, 1.80))
    $rampTailF[$i] = New-Object BrawlLib.Imaging.RGBAPixel($r, $g, $b, [byte](155 + $i))
}
$colTailF.Colors = $rampTailF; $colTailF.IsDirty = $true; $colsG.AddChild($colTailF)

# Right hand flare (mirror of left hand, Side B Confusion grab + Pummel pulse!) & Ears flare (matches wine-crimson ears/tail!)
$colRHand = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ColorNode
$colRHand.Name = 'Colors_RHandFlare'
$colRHand.Colors = $rampHand; $colRHand.IsDirty = $true; $colsG.AddChild($colRHand)

$colEarsF = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ColorNode
$colEarsF.Name = 'Colors_EarsFlare'
$colEarsF.Colors = $rampTailF; $colEarsF.IsDirty = $true; $colsG.AddChild($colEarsF)

# Shader 9: 1-stage untextured clamp(RasterColor * KColor3) -> 0 at rest, blazing cosmic gradient on Fair/Dair!
$sh9 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ShaderNode
$sh9.Name = 'Shader 9'; $shs.AddChild($sh9)
$sh9.TextureRef0 = $false; $sh9.TextureRef1 = $false; $sh9.TextureRef2 = $false; $sh9.TextureRef3 = $false
$sh9.TextureRef4 = $false; $sh9.TextureRef5 = $false; $sh9.TextureRef6 = $false; $sh9.TextureRef7 = $false
$f0 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode
$f0.Name = 'Stage0'; $sh9.AddChild($f0)
$f0.TextureEnabled = $false
$f0.TextureMapID = [BrawlLib.Wii.Graphics.TexMapID]::TexMap7
$f0.TextureCoordID = [BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$f0.RasterColor = $rasC0
$f0.ConstantColorSelection = [BrawlLib.Wii.Graphics.TevKColorSel]::ConstantColor3_RGB
$f0.ColorSelectionA = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$f0.ColorSelectionB = [BrawlLib.Wii.Graphics.ColorArg]::RasterColor
$f0.ColorSelectionC = [BrawlLib.Wii.Graphics.ColorArg]::ConstantColorSelection
$f0.ColorSelectionD = [BrawlLib.Wii.Graphics.ColorArg]::Zero
$f0.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add
$f0.ColorClamp = $true; $f0.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $f0.ColorRegister = $regPrev
$f0.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$f0.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$f0.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
$f0.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::Alpha0
$f0.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add
$f0.AlphaClamp = $true; $f0.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $f0.AlphaRegister = $aRegPrev

function New-LimbFlarePair($name, $insertIdx) {
    $m = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
    $m.Name = $name; $mats.InsertChild($m, $true, $insertIdx)
    $m.ShaderNode = $sh9; $m.XLUMaterial = $false
    $m.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
    $m.EnableDepthTest = $true; $m.EnableDepthUpdate = $false
    $m.DepthFunction = [BrawlLib.Wii.Graphics.GXCompare]::LessOrEqual
    $m.EnableBlend = $true
    $m.SrcFactor = [BrawlLib.Wii.Graphics.BlendFactor]::One
    $m.DstFactor = [BrawlLib.Wii.Graphics.BlendFactor]::One
    $m.Comp0 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always; $m.Comp1 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always
    $m.Ref0 = 0; $m.Ref1 = 0; $m.CompareBeforeTexture = $true
    $m.LightSetIndex = [sbyte]-1; $m.FogIndex = [sbyte]-1
    $m.C1ColorEnabled = $false; $m.C1AlphaEnabled = $false
    $m.C1ColorMaterialSource  = [Enum]::Parse($tMatSrc, 'Vertex')
    $m.C1ColorDiffuseFunction = $bodyMatRef.C2ColorDiffuseFunction
    $m.C1AlphaMaterialSource  = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1AlphaMaterialSource').PropertyType, 'Vertex')
    $m.C1AlphaDiffuseFunction = $bodyMatRef.C2AlphaDiffuseFunction
    $m.Color0 = $zeroC; $m.ConstantColor3 = $zeroC
    $m.IndirectShaderStages = 0

    $em = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
    $em.Name = "${name}_ExtMtl"; $mats.AddChild($em)
    $em.ShaderNode = $sh9; $em.XLUMaterial = $false
    $em.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
    $em.EnableDepthTest = $true; $em.EnableDepthUpdate = $false
    $em.Color0 = $zeroC; $em.ConstantColor3 = $zeroC
    $em.LightSetIndex = [sbyte]-1; $em.FogIndex = [sbyte]-1
    $em.IndirectShaderStages = 0
    return $m
}

$matHand = New-LimbFlarePair 'LHandFlare_DS' 11
$matFoot = New-LimbFlarePair 'RFootFlare_DS' 12
$matTailF = New-LimbFlarePair 'TailFlare_DS' 13
$matRHand = New-LimbFlarePair 'RHandFlare_DS' 14
$matEarsF = New-LimbFlarePair 'EarsFlare_DS' 15
$matFingF = New-LimbFlarePair 'FingFlare_DS' 16

function Smooth01([double]$u) {
    if ($u -lt 0.0) { $u = 0.0 } elseif ($u -gt 1.0) { $u = 1.0 }
    return $u * $u * (3.0 - 2.0 * $u)
}

# Load exact bind-pose world coords per (polygon, vertexIndex) because single-bind finger/toe verts are bone-local!
$wcMap = @{ 'polygon0' = @{}; 'polygon1' = @{}; 'polygon2' = @{}; 'polygon3' = @{} }
foreach ($line in [IO.File]::ReadAllLines($CornersPath)) {
    $sp = $line.Split(' ')
    if ($sp.Length -ge 6 -and $wcMap.ContainsKey($sp[0])) {
        $wcMap[$sp[0]][[int]$sp[2]] = @([double]$sp[3], [double]$sp[4], [double]$sp[5])
    }
}
$limbCfgs = @(
    @{ Src='polygon2'; Dst='lhandF_polygon2'; Mat=$matHand; Col=$colHand; Kind='lhand' },
    @{ Src='polygon0'; Dst='rfootF_polygon0'; Mat=$matFoot; Col=$colFoot; Kind='rfoot' },
    @{ Src='polygon3'; Dst='tailF_polygon3';  Mat=$matTailF; Col=$colTailF; Kind='tail' },
    @{ Src='polygon2'; Dst='rhandF_polygon2'; Mat=$matRHand; Col=$colRHand; Kind='rhand' },
    @{ Src='polygon1'; Dst='earsF_polygon1';  Mat=$matEarsF; Col=$colEarsF; Kind='ears' },
    @{ Src='polygon2'; Dst='fingF_polygon2';  Mat=$matFingF; Col=$colHand;  Kind='fing' }
)
foreach ($lc in $limbCfgs) {
    $srcObj = $objs.FindChild($lc.Src, $false)
    $srcVerts = $vertsG.FindChild($srcObj.VertexNode, $false).Vertices
    $wmap = $wcMap[$lc.Src]
    $newVerts = New-Object 'BrawlLib.Internal.Vector3[]' $srcVerts.Length
    $nzV = 0
    for ($vi=0; $vi -lt $srcVerts.Length; $vi++) {
        $pt = $srcVerts[$vi]
        $wc = $wmap[$vi]
        if (-not $wc) { $newVerts[$vi] = $pt; continue }
        $t = if ($lc.Kind -eq 'lhand') { Smooth01 (($wc[0] - 4.00) / 3.10) }
             elseif ($lc.Kind -eq 'rhand') { Smooth01 ((-4.00 - $wc[0]) / 3.10) }
             elseif ($lc.Kind -eq 'tail')  { Smooth01 ((-10.5 - $wc[2]) / 8.0) }
             elseif ($lc.Kind -eq 'fing')  { Smooth01 (([Math]::Abs($wc[0]) - 6.60) / 0.85) }
             elseif ($lc.Kind -eq 'ears')  { (Smooth01 (($wc[1] - 14.95) / 1.25)) * (Smooth01 (([Math]::Abs($wc[0]) - 0.60) / 0.55)) }
             elseif ($wc[0] -lt -0.5)      { Smooth01 ((3.95 - $wc[1]) / 3.00) }
             else                          { 0.0 }
        if ($t -gt 0.0) {
            $nzV++
            $k = "{0}|{1}|{2}" -f [int][Math]::Round($pt._x*100),[int][Math]::Round($pt._y*100),[int][Math]::Round($pt._z*100)
            $ac = $normMulti[$k]
            if ($ac) {
                $ln = [Math]::Sqrt($ac[0]*$ac[0]+$ac[1]*$ac[1]+$ac[2]*$ac[2])
                if ($ln -gt 1e-6) {
                    $inf = [double]0.068 * $t
                    $newVerts[$vi] = New-Object BrawlLib.Internal.Vector3(
                        [single]($pt._x + $inf*($ac[0]/$ln)),
                        [single]($pt._y + $inf*($ac[1]/$ln)),
                        [single]($pt._z + $inf*($ac[2]/$ln)))
                    continue
                }
            }
        }
        $newVerts[$vi] = $pt
    }
    Write-Output ("  LimbFlare $($lc.Dst): verts=$($srcVerts.Length) inflated=$nzV")
    $vNode = New-Object BrawlLib.SSBB.ResourceNodes.MDL0VertexNode
    $vNode.Name = "Verts_$($lc.Dst)"; $vNode.ForceFloat = $true; $vNode.ForceRebuild = $true; $vNode.Vertices = $newVerts
    $vertsG.AddChild($vNode)

    $newObj = $srcObj.HardCopy(); $newObj.Name = $lc.Dst; $objs.AddChild($newObj)
    $fVtxNode.SetValue($newObj, $vNode)
    $objList = $fVtxObjs.GetValue($vNode)
    if ($objList -and -not $objList.Contains($newObj)) { $objList.Add($newObj) }
    $cs = $fClrSet.GetValue($newObj); $cs[0] = $lc.Col
    $cObjs = $fClrObjs.GetValue($lc.Col)
    if ($cObjs -and -not $cObjs.Contains($newObj)) { $cObjs.Add($newObj) }
    $ea = [int16[]]($fElemIdx.GetValue($newObj).Clone())
    $ea[0] = [int16]$vNode.Index
    $ea[2] = [int16]$lc.Col.Index
    $fElemIdx.SetValue($newObj, $ea)

    $fDCs = $objType.GetField('_drawCalls', [Reflection.BindingFlags]'Public,NonPublic,Instance')
    $dcList = $fDCs.GetValue($newObj)
    while ($dcList.Count -gt 1) {
        $extra = $dcList[$dcList.Count - 1]; $extra.MaterialNode = $null
        $dcList.RemoveAt($dcList.Count - 1)
    }
    $visBone = $srcObj.DrawCalls[0].VisibilityBoneNode
    $dc0 = $dcList[0]; $dc0.MaterialNode = $lc.Mat
    $dc0.DrawPass = [BrawlLib.SSBB.ResourceNodes.DrawCall+DrawPassType]::Opaque; $dc0.DrawPriority = [byte]10
    if ($visBone) { $dc0.VisibilityBoneNode = $visBone }
    $newObj.OnDrawCallsChanged(); $newObj.IsDirty = $true
}

$s.Compression = 'None'
$s.Export($tmpUn)
$uncomp = (Get-Item $tmpUn).Length
$s.Dispose()
if ($uncomp -gt 1602304) { throw "Uncomp $uncomp too big!" }
Write-Output ("Exported ${tmpUn}: {0:N0} B" -f $uncomp)
