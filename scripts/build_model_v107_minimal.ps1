param(
    [Parameter(Mandatory=$true)][string]$BasePac,
    [Parameter(Mandatory=$true)][string]$OutUncompPac,
    [string]$TexturesDir = '',
    [string]$BrawlLibPath = "$env:LOCALAPPDATA\Programs\BrawlCrate\BrawlLib.dll"
)
$ErrorActionPreference = 'Stop'
if (-not $TexturesDir) { $TexturesDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'assets\textures' }
if ([IntPtr]::Size -ne 4) { throw 'SysWOW64 required' }
[Reflection.Assembly]::LoadFrom($BrawlLibPath) | Out-Null
Add-Type -AssemblyName System.Drawing

if (Test-Path $OutUncompPac) { Remove-Item $OutUncompPac -Force }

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

$s = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $BasePac); $s.Populate()
$tg = $s.FindChild('Texture Data [0]/Textures(NW4R)', $false); $tg.Populate()
# Reuse existing 4 TEX0 slots + add tiny 8x8 Black8 RGB565 (192 B) for Body_DS on proven 4-stage Shader 9:
#   Mewtwo_Body = rich cross-free galaxy (RGB565 256x256)
#   Edge        = UV0 ears_glow_uv_v106_128.png (RGB565 128x128) -> Head_DS (polygon1)
#   Mewtwo_Head = UV0 tail_glow_uv_v106_128.png (RGB565 128x128) -> Tail_DS (polygon3)
#   Edge2       = eye_flare_v92_64.png (RGB565 64x64) -> EyeFlare_DS
#   Black8      = pure #000000 (RGB565 8x8) -> Body_DS Ref[1] so Body_DS shares exact working 4-stage Shader 9!
Replace-Tex0-Format ($tg.FindChild('Mewtwo_Body', $false)) "$TexturesDir\fod_nebula_v106_rich_256.png" 'RGB565'
Replace-Tex0-Format ($tg.FindChild('Edge', $false))        "$TexturesDir\ears_glow_uv_v106_128.png" 'RGB565'
Replace-Tex0-Format ($tg.FindChild('Mewtwo_Head', $false)) "$TexturesDir\tail_glow_uv_v106_128.png" 'RGB565'
Replace-Tex0-Format ($tg.FindChild('Edge2', $false))       "$TexturesDir\eye_flare_v92_64.png" 'RGB565'

$blackTex = New-Object BrawlLib.SSBB.ResourceNodes.TEX0Node
$blackTex.Name = 'Black8'
$tg.AddChild($blackTex)
Replace-Tex0-Format $blackTex "$TexturesDir\black_8.png" 'RGB565'

$md     = $s.FindChild('Model Data [0]/3DModels(NW4R)/FitMewtwo00', $false); $md.Populate()
$mats   = $md.FindChild('Materials', $false); $mats.Populate()
$shs    = $md.FindChild('Shaders', $false);   $shs.Populate()
$objs   = $md.FindChild('Objects', $false);   $objs.Populate()
$vertsG = $md.FindChild('Vertices', $false);  $vertsG.Populate()
$normsG = $md.FindChild('Normals', $false);   $normsG.Populate()

$tMatSrc = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorMaterialSource').PropertyType
$tAmbSrc = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorAmbientSource').PropertyType
$tDiffFn = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorDiffuseFunction').PropertyType
$tAttnFn = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorAttenuation').PropertyType
$regPrev  = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('ColorRegister').PropertyType, 'OutputColor')
$aRegPrev = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('AlphaRegister').PropertyType, 'OutputAlpha')
$rasC0    = [BrawlLib.Wii.Graphics.ColorSelChan]::LightChannel0
$zeroC    = New-Object BrawlLib.Imaging.GXColorS10(0, 0, 0, 0)
$eyeAuraC0 = New-Object BrawlLib.Imaging.GXColorS10(255, 118, 134, 178)

# Create Shader 9 (4-stage UV0-glow shader shared by Body_DS, Head_DS, AND Tail_DS — proven 100% working in BO!):
#   Stage0 = ZERO
#   Stage1 = CPREV + Mewtwo_Body[tc0] (EnvCamera)
#   Stage2 = CPREV * (1 + KColor0) [kc=12, gentle Shadow Ball / Invincibility pop]
#   Stage3 = CPREV + GlowUV[tc1] (UV0 Clamp, NO Color0, NO RASA, NO RASC!)
$shGlow = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ShaderNode; $shGlow.Name = 'Shader 9'; $shs.AddChild($shGlow)
$shGlow.TextureRef0 = $true; $shGlow.TextureRef1 = $true; $shGlow.TextureRef2 = $false; $shGlow.TextureRef3 = $false
$shGlow.TextureRef4 = $false; $shGlow.TextureRef5 = $false; $shGlow.TextureRef6 = $false; $shGlow.TextureRef7 = $false
foreach ($nm in @('Stage0','Stage1','Stage2','Stage3')) {
    $st = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $st.Name = $nm; $shGlow.AddChild($st)
    $st.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add; $st.ColorClamp = $true; $st.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.ColorRegister = $regPrev
    $st.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
    $st.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
    $st.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $st.AlphaClamp = $true; $st.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.AlphaRegister = $aRegPrev
}
$g0 = $shGlow.FindChild('Stage0', $false)
$g0.TextureEnabled=$false; $g0.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap7; $g0.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$g0.RasterColor=[BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$g0.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $g0.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$g0.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $g0.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$g0.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::Zero

$g1 = $shGlow.FindChild('Stage1', $false)
$g1.TextureEnabled=$true; $g1.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap0; $g1.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord0
$g1.RasterColor=[BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$g1.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::TextureColor; $g1.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$g1.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $g1.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::OutputColor

$g2 = $shGlow.FindChild('Stage2', $false)
$g2.TextureEnabled=$false; $g2.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap7; $g2.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$g2.RasterColor=[BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$g2.ConstantColorSelection=[BrawlLib.Wii.Graphics.TevKColorSel]::ConstantColor0_RGB
$g2.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $g2.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$g2.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::ConstantColorSelection; $g2.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::OutputColor

$g3 = $shGlow.FindChild('Stage3', $false)
$g3.TextureEnabled=$true; $g3.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap1; $g3.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord1
$g3.RasterColor=[BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$g3.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::TextureColor; $g3.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$g3.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $g3.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::OutputColor

# Helper to configure Ref[0]=Mewtwo_Body (EnvCamera) + Ref[1]=UV0 glow map (Clamp, IdentityMatrix) on Shader 9
function Set-TwoRefGlowMat($mat, $uvTexName) {
    $mat.Populate()
    while ($mat.Children.Count -gt 2) { $mat.RemoveChild($mat.Children[$mat.Children.Count - 1]) }
    $mat.ShaderNode = $shGlow
    $mat.Color0 = $zeroC; $mat.Color1 = $zeroC; $mat.Color2 = $zeroC
    $mat.ConstantColor0 = $zeroC; $mat.ConstantColor1 = $zeroC; $mat.ConstantColor2 = $zeroC; $mat.ConstantColor3 = $zeroC
    $mat.LightSetIndex = [sbyte]-1; $mat.FogIndex = [sbyte]-1
    $mat.C1ColorEnabled = $false; $mat.C1AlphaEnabled = $false
    $r0 = $mat.Children[0]
    $r0.Scale = New-Object BrawlLib.Internal.Vector2(0.28, 0.28)
    $r0.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $r0.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $r1 = $mat.Children[1]
    $r1.Name = $uvTexName; $r1.Texture = $uvTexName
    $r1.MapMode = [Enum]::Parse($r1.GetType().GetProperty('MapMode').PropertyType, 'TexCoord')
    $r1.Coordinates = [Enum]::Parse($r1.GetType().GetProperty('Coordinates').PropertyType, 'TexCoord0')
    $r1.InputForm = [Enum]::Parse($r1.GetType().GetProperty('InputForm').PropertyType, 'AB11')
    $r1.Projection = [Enum]::Parse($r1.GetType().GetProperty('Projection').PropertyType, 'ST')
    $r1.Normalize = $false; $r1.IdentityMatrix = $true; $r1.HasTextureMatrix = $false
    $r1.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp
    $r1.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp
    $r1.Scale = New-Object BrawlLib.Internal.Vector2(1.0, 1.0)
    $r1.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)
    $r1.Rotation = 0.0
}

# Head_DS (polygon1): proven 100% working in BO (galaxy + silky magenta ears, ZERO line/dots!)
$headMat = $mats.FindChild('Head_DS', $false)
Set-TwoRefGlowMat $headMat 'Edge'

# Body_DS (polygon0, 2, 4, 5): ALSO use proven 4-stage Shader 9 with Ref[1]=Black8 (fixes solid black limbs in BO!)
$bodyMat = $mats.FindChild('Body_DS', $false)
Set-TwoRefGlowMat $bodyMat 'Black8'
$bodyMat.CompareBeforeTexture = $headMat.CompareBeforeTexture

# Tail_DS + Tail_DS_ExtMtl for polygon3 (UV0 tail bulb glow, matching Head_DS identically!)
$tailMat = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$tailMat.Name = 'Tail_DS'
$mats.InsertChild($tailMat, $true, 3)
$tailMat.XLUMaterial = $false
$tailMat.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
$tailMat.EnableDepthTest = $true; $tailMat.EnableDepthUpdate = $true
$tailMat.DepthFunction = [BrawlLib.Wii.Graphics.GXCompare]::LessOrEqual
$tailMat.EnableBlend = $false
$tailMat.Comp0 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always; $tailMat.Comp1 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always
$tailMat.Ref0 = 0; $tailMat.Ref1 = 0; $tailMat.CompareBeforeTexture = $headMat.CompareBeforeTexture
$tailMat.IndirectShaderStages = 0
$rT0 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode; $rT0.Name = 'Mewtwo_Body'; $tailMat.AddChild($rT0); $rT0.Texture = 'Mewtwo_Body'
$h0 = $headMat.Children[0]
$rT0.MapMode = $h0.MapMode; $rT0.Coordinates = $h0.Coordinates; $rT0.InputForm = $h0.InputForm
$rT0.Projection = $h0.Projection; $rT0.Normalize = $h0.Normalize
$rT0.IdentityMatrix = $h0.IdentityMatrix; $rT0.HasTextureMatrix = $h0.HasTextureMatrix
$rT0.Translation = $h0.Translation; $rT0.Rotation = $h0.Rotation
$rT1 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode; $rT1.Name = 'Mewtwo_Head'; $tailMat.AddChild($rT1); $rT1.Texture = 'Mewtwo_Head'
Set-TwoRefGlowMat $tailMat 'Mewtwo_Head'

$tailExt = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$tailExt.Name = 'Tail_DS_ExtMtl'
$mats.AddChild($tailExt)
$tailExt.ShaderNode = $shGlow; $tailExt.XLUMaterial = $false
$tailExt.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
$tailExt.EnableDepthTest = $true; $tailExt.EnableDepthUpdate = $true
$tailExt.Color0 = $zeroC; $tailExt.Color1 = $zeroC; $tailExt.Color2 = $zeroC
$tailExt.LightSetIndex = [sbyte]-1; $tailExt.FogIndex = [sbyte]-1; $tailExt.IndirectShaderStages = 0

# Also point Body_DS_ExtMtl to Shader 9 for complete consistency
$bodyExt = $mats.FindChild('Body_DS_ExtMtl', $false)
if ($bodyExt) { $bodyExt.ShaderNode = $shGlow }

# Reassign polygon3 -> Tail_DS, polygon4 (mouth/tongue) -> Body_DS!
$objs.FindChild('polygon3', $false).DrawCalls[0].MaterialNode = $tailMat
$objs.FindChild('polygon3', $false).OnDrawCallsChanged(); $objs.FindChild('polygon3', $false).IsDirty = $true
$objs.FindChild('polygon4', $false).DrawCalls[0].MaterialNode = $bodyMat
$objs.FindChild('polygon4', $false).OnDrawCallsChanged(); $objs.FindChild('polygon4', $false).IsDirty = $true

# Build BrdGlow_DS, BrdAmber_DS, BrdCore_DS (Shader 7, Cull_Outside!)
$sh7 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ShaderNode; $sh7.Name = 'Shader 7'; $shs.AddChild($sh7)
$sh7.TextureRef0=$false;$sh7.TextureRef1=$false;$sh7.TextureRef2=$false;$sh7.TextureRef3=$false;$sh7.TextureRef4=$false;$sh7.TextureRef5=$false;$sh7.TextureRef6=$false;$sh7.TextureRef7=$false
$s0 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $s0.Name='Stage0'; $sh7.AddChild($s0)
$s0.TextureEnabled=$false; $s0.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap7; $s0.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
$s0.RasterColor=[BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$s0.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Color0; $s0.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $s0.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $s0.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$s0.ColorOperation=[BrawlLib.Wii.Graphics.TevColorOp]::Add; $s0.ColorClamp=$true; $s0.ColorScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $s0.ColorRegister=$regPrev
$s0.AlphaSelectionA=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $s0.AlphaSelectionB=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $s0.AlphaSelectionC=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $s0.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::Alpha0
$s0.AlphaOperation=[BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $s0.AlphaClamp=$true; $s0.AlphaScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $s0.AlphaRegister=$aRegPrev
foreach ($sc in @(@{Name='Stage1'; Col='Color1'}, @{Name='Stage2'; Col='Color2'})) {
    $st = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $st.Name=$sc.Name; $sh7.AddChild($st)
    $st.TextureEnabled=$false; $st.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap7; $st.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord7
    $st.RasterColor=$rasC0
    $st.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $st.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::RasterColor; $st.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::($sc.Col); $st.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::OutputColor
    $st.ColorOperation=[BrawlLib.Wii.Graphics.TevColorOp]::Add; $st.ColorClamp=$true; $st.ColorScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.ColorRegister=$regPrev
    $st.AlphaSelectionA=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionB=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionC=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
    $st.AlphaOperation=[BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $st.AlphaClamp=$true; $st.AlphaScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.AlphaRegister=$aRegPrev
}

$matWhite = New-Object BrawlLib.Imaging.RGBAPixel(255, 255, 255, 255)
$ambZero  = New-Object BrawlLib.Imaging.RGBAPixel(0, 0, 0, 255)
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
    $m.C1AlphaDiffuseFunction = $bodyMat.C2AlphaDiffuseFunction
    $m.Color0 = $c0; $m.Color1 = $c1; $m.Color2 = $c2; $m.IndirectShaderStages = 0

    $em = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
    $em.Name = "${name}_ExtMtl"; $mats.AddChild($em)
    $em.ShaderNode = $sh7; $em.XLUMaterial = $false
    $em.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Outside
    $em.EnableDepthTest = $true; $em.EnableDepthUpdate = $false
    $em.Color0 = $c0; $em.Color1 = $c1; $em.Color2 = $c2
    $em.LightSetIndex = [sbyte]-1; $em.FogIndex = [sbyte]-1; $em.IndirectShaderStages = 0
    return $m
}
$glowC0  = New-Object BrawlLib.Imaging.GXColorS10(205, 165,  22,  62)
$glowC1  = New-Object BrawlLib.Imaging.GXColorS10(255, 255, 255, 255)
$glowC2  = New-Object BrawlLib.Imaging.GXColorS10(255, 165, 165, 165)
$amberC0 = New-Object BrawlLib.Imaging.GXColorS10(245, 205,  28,  68)
$coreC0  = New-Object BrawlLib.Imaging.GXColorS10(255, 238,  42,  78)
$matGlow  = New-GwLitRimPair 'BrdGlow_DS'  8  $glowC0  $glowC1 $glowC2 $true  ([BrawlLib.Wii.Graphics.BlendFactor]::One)
$matAmber = New-GwLitRimPair 'BrdAmber_DS' 9  $amberC0 $glowC1 $glowC2 $true  ([BrawlLib.Wii.Graphics.BlendFactor]::InverseSourceAlpha)
$matCore  = New-GwLitRimPair 'BrdCore_DS'  10 $coreC0  $glowC1 $glowC2 $false ([BrawlLib.Wii.Graphics.BlendFactor]::InverseSourceAlpha)

foreach ($o in $objs.Children) {
    foreach ($dc in $o.DrawCalls) { $dc.DrawPriority = [byte]([int]$dc.DrawPriority + 8) }
    $o.OnDrawCallsChanged(); $o.IsDirty = $true
}

$objType  = [BrawlLib.SSBB.ResourceNodes.MDL0ObjectNode]
$vtxType  = [BrawlLib.SSBB.ResourceNodes.MDL0VertexNode]
$fElemIdx = $objType.GetField('_elementIndices', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fVtxNode = $objType.GetField('_vertexNode', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fVtxObjs = $vtxType.GetField('_objects', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$multiNames = @('polygon0','polygon1','polygon2','polygon3','polygon4','polygon5')
$multiObjs  = $multiNames | ForEach-Object { $objs.FindChild($_, $false) }
$normMulti  = Compute-ArtistSmoothNormals $multiObjs $vertsG $normsG
$shells = @(
    @{ Prefix='brdG'; Mat=$matGlow;  Inflate=[single]0.28;  Prio=[byte]2 },
    @{ Prefix='brdA'; Mat=$matAmber; Inflate=[single]0.135; Prio=[byte]3 },
    @{ Prefix='brdC'; Mat=$matCore;  Inflate=[single]0.068; Prio=[byte]4 }
)
foreach ($shCfg in $shells) {
    foreach ($on in $multiNames) {
        $srcObj = $objs.FindChild($on, $false)
        $srcVerts = $vertsG.FindChild($srcObj.VertexNode, $false).Vertices
        $newVerts = New-Object 'BrawlLib.Internal.Vector3[]' $srcVerts.Length
        for ($vi = 0; $vi -lt $srcVerts.Length; $vi++) {
            $pt = $srcVerts[$vi]
            $k = "{0}|{1}|{2}" -f [int][Math]::Round($pt._x*100),[int][Math]::Round($pt._y*100),[int][Math]::Round($pt._z*100)
            $ac = $normMulti[$k]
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
        $fDCs = $objType.GetField('_drawCalls', [Reflection.BindingFlags]'Public,NonPublic,Instance')
        $dcList = $fDCs.GetValue($newObj)
        while ($dcList.Count -gt 1) { $extra = $dcList[$dcList.Count - 1]; $extra.MaterialNode = $null; $dcList.RemoveAt($dcList.Count - 1) }
        $visBone = $srcObj.DrawCalls[0].VisibilityBoneNode
        $dc0 = $dcList[0]; $dc0.MaterialNode = $shCfg.Mat
        $dc0.DrawPass = [BrawlLib.SSBB.ResourceNodes.DrawCall+DrawPassType]::Opaque; $dc0.DrawPriority = $shCfg.Prio
        if ($visBone) { $dc0.VisibilityBoneNode = $visBone }
        $newObj.OnDrawCallsChanged(); $newObj.IsDirty = $true
    }
}

# Build Shader 8 + EyeFlare_DS (subtle always-on cobalt cosmic eyes)
$sh8 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ShaderNode; $sh8.Name = 'Shader 8'; $shs.AddChild($sh8)
$sh8.TextureRef0=$true;$sh8.TextureRef1=$false;$sh8.TextureRef2=$false;$sh8.TextureRef3=$false;$sh8.TextureRef4=$false;$sh8.TextureRef5=$false;$sh8.TextureRef6=$false;$sh8.TextureRef7=$false
$e0 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $e0.Name='Stage0'; $sh8.AddChild($e0)
$e0.TextureEnabled=$true; $e0.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap0; $e0.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord0
$e0.RasterColor=[BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$e0.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $e0.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$e0.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::Color0; $e0.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$e0.ColorOperation=[BrawlLib.Wii.Graphics.TevColorOp]::Add; $e0.ColorClamp=$true; $e0.ColorScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $e0.ColorRegister=$regPrev
$e0.AlphaSelectionA=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $e0.AlphaSelectionB=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $e0.AlphaSelectionC=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $e0.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::Alpha0
$e0.AlphaOperation=[BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $e0.AlphaClamp=$true; $e0.AlphaScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $e0.AlphaRegister=$aRegPrev

$matEye = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$matEye.Name = 'EyeFlare_DS'; $mats.InsertChild($matEye, $true, 11)
$matEye.ShaderNode = $sh8; $matEye.XLUMaterial = $false
$matEye.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
$matEye.EnableDepthTest = $true; $matEye.EnableDepthUpdate = $false
$matEye.DepthFunction = [BrawlLib.Wii.Graphics.GXCompare]::LessOrEqual
$matEye.EnableBlend = $true; $matEye.SrcFactor = [BrawlLib.Wii.Graphics.BlendFactor]::One; $matEye.DstFactor = [BrawlLib.Wii.Graphics.BlendFactor]::One
$matEye.Comp0 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always; $matEye.Comp1 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always
$matEye.Ref0 = 0; $matEye.Ref1 = 0; $matEye.CompareBeforeTexture = $true
$matEye.LightSetIndex = [sbyte]-1; $matEye.FogIndex = [sbyte]-1
$matEye.C1ColorEnabled = $false; $matEye.C1AlphaEnabled = $false
$matEye.Color0 = $eyeAuraC0; $matEye.IndirectShaderStages = 0
$rEye = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode; $rEye.Name = 'Edge2'; $matEye.AddChild($rEye); $rEye.Texture = 'Edge2'
$rEye.MapMode = [Enum]::Parse($rEye.GetType().GetProperty('MapMode').PropertyType, 'TexCoord')
$rEye.Coordinates = [Enum]::Parse($rEye.GetType().GetProperty('Coordinates').PropertyType, 'TexCoord0')
$rEye.InputForm = [Enum]::Parse($rEye.GetType().GetProperty('InputForm').PropertyType, 'AB11')
$rEye.Projection = [Enum]::Parse($rEye.GetType().GetProperty('Projection').PropertyType, 'ST')
$rEye.Normalize = $false; $rEye.IdentityMatrix = $true; $rEye.HasTextureMatrix = $false
$rEye.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp; $rEye.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp
$rEye.Scale = New-Object BrawlLib.Internal.Vector2(1.0, 1.0); $rEye.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0); $rEye.Rotation = 0.0

$matEyeExt = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$matEyeExt.Name = 'EyeFlare_DS_ExtMtl'; $mats.AddChild($matEyeExt)
$matEyeExt.ShaderNode = $sh8; $matEyeExt.XLUMaterial = $false
$matEyeExt.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Inside
$matEyeExt.EnableDepthTest = $true; $matEyeExt.EnableDepthUpdate = $false
$matEyeExt.Color0 = $eyeAuraC0; $matEyeExt.LightSetIndex = [sbyte]-1; $matEyeExt.FogIndex = [sbyte]-1; $matEyeExt.IndirectShaderStages = 0

foreach ($en in @('polygon8','polygon9')) {
    $srcObj = $objs.FindChild($en, $false)
    $srcVerts = $vertsG.FindChild($srcObj.VertexNode, $false).Vertices
    $srcNorms = $normsG.FindChild($srcObj.NormalNode, $false).Normals
    $cx=0.0; $cy=0.0; $cz=0.0; foreach ($pt in $srcVerts) { $cx+=$pt._x; $cy+=$pt._y; $cz+=$pt._z }
    $cx/=$srcVerts.Length; $cy/=$srcVerts.Length; $cz/=$srcVerts.Length
    $nx=0.0; $ny=0.0; $nz=0.0; foreach ($nm in $srcNorms) { $nx+=$nm._x; $ny+=$nm._y; $nz+=$nm._z }
    $nl=[Math]::Sqrt($nx*$nx+$ny*$ny+$nz*$nz); if($nl -gt 1e-6){$nx/=$nl;$ny/=$nl;$nz/=$nl}else{$nx=0;$ny=0;$nz=1}
    if($nz -lt 0){$nx=-$nx;$ny=-$ny;$nz=-$nz}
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
    while ($dcList.Count -gt 1) { $extra = $dcList[$dcList.Count - 1]; $extra.MaterialNode = $null; $dcList.RemoveAt($dcList.Count - 1) }
    $visBone = $srcObj.DrawCalls[0].VisibilityBoneNode
    $dc0 = $dcList[0]; $dc0.MaterialNode = $matEye
    $dc0.DrawPass = [BrawlLib.SSBB.ResourceNodes.DrawCall+DrawPassType]::Opaque; $dc0.DrawPriority = [byte]10
    if ($visBone) { $dc0.VisibilityBoneNode = $visBone }
    $newObj.OnDrawCallsChanged(); $newObj.IsDirty = $true
}

$s.Compression = 'None'
$s.Export($OutUncompPac)
$s.Dispose()
Write-Output ("Exported Minimal v107 uncomp: {0:N0} B" -f (Get-Item $OutUncompPac).Length)
