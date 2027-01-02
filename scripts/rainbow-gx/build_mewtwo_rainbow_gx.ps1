param(
    [Parameter(Mandatory=$true)][string]$BasePac,
    [string]$TexDir       = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'assets\textures\rainbow-gx'),
    [string]$OutDir       = (Join-Path (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) 'out\rainbow-gx'),
    [string]$BrawlLibPath = "$env:LOCALAPPDATA\Programs\BrawlCrate\BrawlLib.dll"
)
$ErrorActionPreference = 'Stop'
if ([IntPtr]::Size -ne 4) { throw 'SysWOW64 (32-bit PowerShell) required for BrawlLib.dll' }
[Reflection.Assembly]::LoadFrom($BrawlLibPath) | Out-Null
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Path $OutDir -Force | Out-Null

$pass1Pac  = Join-Path $OutDir 'tmp_pass1_3ref.pac'
$outUncomp = Join-Path $OutDir 'FitMewtwoRGX_uncomp.pac'
if (Test-Path $pass1Pac) { Remove-Item $pass1Pac -Force }
if (Test-Path $outUncomp) { Remove-Item $outUncomp -Force }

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
            } else { throw "Bad DL opcode: 0x$($op.ToString('X2'))" }
        }
    }
    return $acc
}

# =====================================================================
# PASS 1 (14 vanilla materials -> safe reload for native TM0..TM2 emission)
# =====================================================================
$s1 = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $BasePac); $s1.Populate()
$tg1 = $s1.FindChild('Texture Data [0]/Textures(NW4R)', $false); $tg1.Populate()

Replace-Tex0-Format ($tg1.FindChild('Mewtwo_Body', $false))        (Join-Path $TexDir 'body_256.png')     'RGB5A3'
Replace-Tex0-Format ($tg1.FindChild('Mewtwo_Head', $false))        (Join-Path $TexDir 'head_256.png')     'RGB5A3'
Replace-Tex0-Format ($tg1.FindChild('Edge', $false))               (Join-Path $TexDir 'edge_128.png')     'RGB5A3'
Replace-Tex0-Format ($tg1.FindChild('Edge2', $false))              (Join-Path $TexDir 'rim_256.png')      'RGB565'
Replace-Tex0-Format ($tg1.FindChild('MewtwoEyeBase', $false))      (Join-Path $TexDir 'eye_base_128.png') 'RGB565'
Replace-Tex0-Format ($tg1.FindChild('MewtwoEyeIris', $false))      (Join-Path $TexDir 'eye_iris_128.png') 'RGB5A3'
Replace-Tex0-Format ($tg1.FindChild('MewtwoEyeHighlight', $false)) (Join-Path $TexDir 'eye_hi_128.png')   'RGB5A3'

$rimTex = New-Object BrawlLib.SSBB.ResourceNodes.TEX0Node
$rimTex.Name = 'RimRainbow'
$tg1.AddChild($rimTex)
Replace-Tex0-Format $rimTex (Join-Path $TexDir 'rim_256.png') 'RGB565'

$md1   = $s1.FindChild('Model Data [0]/3DModels(NW4R)/FitMewtwo00', $false); $md1.Populate()
$mats1 = $md1.FindChild('Materials', $false); $mats1.Populate()
$shs1  = $md1.FindChild('Shaders', $false);   $shs1.Populate()

$regPrev  = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('ColorRegister').PropertyType, 'OutputColor')
$aRegPrev = [Enum]::Parse([BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode].GetProperty('AlphaRegister').PropertyType, 'OutputAlpha')
$rasC0    = [BrawlLib.Wii.Graphics.ColorSelChan]::LightChannel0

# Configure Shader 1 -> 3 stages, 3 active TextureRefs (V9 100% ASYMMETRIC PASTEL BODY + SHINY CHOWDER CONTOURS ONLY)
$sh1 = $shs1.FindChild('Shader 1', $false); $sh1.Populate()
$sh1.TextureRef0 = $true; $sh1.TextureRef1 = $true; $sh1.TextureRef2 = $true
$sh1.TextureRef3 = $false; $sh1.TextureRef4 = $false; $sh1.TextureRef5 = $false; $sh1.TextureRef6 = $false; $sh1.TextureRef7 = $false
while ($sh1.Children.Count -lt 3) {
    $ns = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode
    $ns.Name = "Stage$($sh1.Children.Count)"
    $sh1.AddChild($ns)
}
while ($sh1.Children.Count -gt 3) { $sh1.RemoveChild($sh1.Children[$sh1.Children.Count - 1]) }
foreach ($st in $sh1.Children) {
    $st.ColorOperation = [BrawlLib.Wii.Graphics.TevColorOp]::Add; $st.ColorClamp = $true; $st.ColorRegister = $regPrev
    $st.ColorBias = [BrawlLib.Wii.Graphics.Bias]::Zero; $st.ColorScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1
    $st.RasterColor = [BrawlLib.Wii.Graphics.ColorSelChan]::Zero
    $st.AlphaSelectionA = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionB = [BrawlLib.Wii.Graphics.AlphaArg]::Zero
    $st.AlphaSelectionC = [BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st.AlphaSelectionD = [BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
    $st.AlphaOperation = [BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $st.AlphaClamp = $true
    $st.AlphaBias = [BrawlLib.Wii.Graphics.Bias]::Zero; $st.AlphaScale = [BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $st.AlphaRegister = $aRegPrev
}
$st0 = $sh1.Children[0]
$st0.TextureEnabled=$true; $st0.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap0; $st0.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord0
$st0.RasterColor=$rasC0
$st0.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $st0.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$st0.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::RasterColor; $st0.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$st0.AlphaSelectionA=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st0.AlphaSelectionB=[BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st0.AlphaSelectionC=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st0.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::TextureAlpha

$st1 = $sh1.Children[1]
$st1.TextureEnabled=$true; $st1.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap1; $st1.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord1
$st1.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $st1.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st1.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::TextureColor; $st1.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$st1.AlphaSelectionA=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st1.AlphaSelectionB=[BrawlLib.Wii.Graphics.AlphaArg]::OutputAlpha
$st1.AlphaSelectionC=[BrawlLib.Wii.Graphics.AlphaArg]::TextureAlpha; $st1.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::Zero

$st2 = $sh1.Children[2]
$st2.TextureEnabled=$true; $st2.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap2; $st2.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord2
$st2.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::TextureColor; $st2.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::OutputColor
$st2.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::OutputAlpha;  $st2.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$st2.ConstantAlphaSelection=[BrawlLib.Wii.Graphics.TevKAlphaSel]::Constant1_1
$st2.AlphaSelectionA=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st2.AlphaSelectionB=[BrawlLib.Wii.Graphics.AlphaArg]::Zero
$st2.AlphaSelectionC=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $st2.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::ConstantAlphaSelection

$k2 = New-Object BrawlLib.Imaging.GXColorS10(255, 234, 232, 236)
$k3 = New-Object BrawlLib.Imaging.GXColorS10(255, 255, 255, 255)
$tMatSrc      = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1ColorMaterialSource').PropertyType
$tAlphaMatSrc = [BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode].GetProperty('C1AlphaMaterialSource').PropertyType

foreach ($mName in @('Body', 'Head')) {
    $m = $mats1.FindChild($mName, $false); $m.Populate()
    $m.ConstantColor2 = $k2; $m.ConstantColor3 = $k3
    $m.LightSetIndex = [sbyte]-1; $m.FogIndex = [sbyte]-1
    $m.C1ColorEnabled = $false; $m.C1AlphaEnabled = $false
    $m.C1ColorMaterialSource  = [Enum]::Parse($tMatSrc, 'Vertex')
    $m.C1ColorDiffuseFunction = $m.C2ColorDiffuseFunction
    $m.C1AlphaMaterialSource  = [Enum]::Parse($tAlphaMatSrc, 'Vertex')
    $m.C1AlphaDiffuseFunction = $m.C2AlphaDiffuseFunction

    $r1 = $m.Children[1]
    $r1.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp
    $r1.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Clamp
    $r1.Scale = New-Object BrawlLib.Internal.Vector2(1.0, 1.0)
    $r1.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)
    $r1.Rotation = 0.0

    $r2 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode
    $r2.Name = 'Edge2'; $m.AddChild($r2); $r2.Texture = 'Edge2'
    $r2.MapMode     = [Enum]::Parse($r2.GetType().GetProperty('MapMode').PropertyType, 'EnvCamera')
    $r2.Coordinates = [Enum]::Parse($r2.GetType().GetProperty('Coordinates').PropertyType, 'Geometry')
    $r2.InputForm   = [Enum]::Parse($r2.GetType().GetProperty('InputForm').PropertyType, 'ABC1')
    $r2.Projection  = [Enum]::Parse($r2.GetType().GetProperty('Projection').PropertyType, 'STQ')
    $r2.Normalize   = $false; $r2.IdentityMatrix = $false; $r2.HasTextureMatrix = $true
    $r2.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $r2.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
    $r2.Scale = New-Object BrawlLib.Internal.Vector2(0.085, 0.085)
    $r2.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)
    $r2.Rotation = 0.0

    $m.Name = "${mName}_RGX"
    $ext = $mats1.FindChild("${mName}_ExtMtl", $false)
    if ($ext) {
        $ext.Name = "${mName}_RGX_ExtMtl"; $ext.ConstantColor2 = $k2; $ext.ConstantColor3 = $k3
        $ext.LightSetIndex = [sbyte]-1; $ext.FogIndex = [sbyte]-1
    }
}

$s1.Compression = 'None'
$s1.Export($pass1Pac)
$s1.Dispose()
Write-Output ("Pass 1 exported: {0:N0} B" -f (Get-Item $pass1Pac).Length)

# =====================================================================
# PASS 2 (add Shader 7 + BrdPrism_RGX Cull_Outside shell + Colors_RainbowPastel)
# =====================================================================
$s2     = [BrawlLib.SSBB.ResourceNodes.NodeFactory]::FromFile($null, $pass1Pac); $s2.Populate()
$md2    = $s2.FindChild('Model Data [0]/3DModels(NW4R)/FitMewtwo00', $false); $md2.Populate()
$mats2  = $md2.FindChild('Materials', $false); $mats2.Populate()
$shs2   = $md2.FindChild('Shaders', $false);   $shs2.Populate()
$objs2  = $md2.FindChild('Objects', $false);   $objs2.Populate()
$vertsG = $md2.FindChild('Vertices', $false);  $vertsG.Populate()
$normsG = $md2.FindChild('Normals', $false);   $normsG.Populate()
$colsG  = $md2.FindChild('Colors', $false);    $colsG.Populate()

$sh7 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ShaderNode; $sh7.Name = 'Shader 7'; $shs2.AddChild($sh7)
$sh7.TextureRef0=$false;$sh7.TextureRef1=$true;$sh7.TextureRef2=$false;$sh7.TextureRef3=$false
$sh7.TextureRef4=$false;$sh7.TextureRef5=$false;$sh7.TextureRef6=$false;$sh7.TextureRef7=$false
$rs0 = New-Object BrawlLib.SSBB.ResourceNodes.MDL0TEVStageNode; $rs0.Name = 'Stage0'; $sh7.AddChild($rs0)
$rs0.TextureEnabled=$true; $rs0.TextureMapID=[BrawlLib.Wii.Graphics.TexMapID]::TexMap1; $rs0.TextureCoordID=[BrawlLib.Wii.Graphics.TexCoordID]::TexCoord1
$rs0.RasterColor=[BrawlLib.Wii.Graphics.ColorSelChan]::Zero
$rs0.ColorSelectionA=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $rs0.ColorSelectionB=[BrawlLib.Wii.Graphics.ColorArg]::Zero
$rs0.ColorSelectionC=[BrawlLib.Wii.Graphics.ColorArg]::Zero; $rs0.ColorSelectionD=[BrawlLib.Wii.Graphics.ColorArg]::TextureColor
$rs0.ColorOperation=[BrawlLib.Wii.Graphics.TevColorOp]::Add; $rs0.ColorClamp=$true; $rs0.ColorScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $rs0.ColorRegister=$regPrev
$rs0.AlphaSelectionA=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $rs0.AlphaSelectionB=[BrawlLib.Wii.Graphics.AlphaArg]::Zero
$rs0.AlphaSelectionC=[BrawlLib.Wii.Graphics.AlphaArg]::Zero; $rs0.AlphaSelectionD=[BrawlLib.Wii.Graphics.AlphaArg]::Zero
$rs0.AlphaOperation=[BrawlLib.Wii.Graphics.TevAlphaOp]::Add; $rs0.AlphaClamp=$true; $rs0.AlphaScale=[BrawlLib.Wii.Graphics.TevScale]::MultiplyBy1; $rs0.AlphaRegister=$aRegPrev

$rimMat = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$rimMat.Name = 'BrdPrism_RGX'; $mats2.InsertChild($rimMat, $true, 7)
$rimMat.ShaderNode = $sh7; $rimMat.XLUMaterial = $false
$rimMat.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Outside
$rimMat.EnableDepthTest = $true; $rimMat.EnableDepthUpdate = $false
$rimMat.DepthFunction = [BrawlLib.Wii.Graphics.GXCompare]::LessOrEqual
$rimMat.EnableBlend = $false
$rimMat.Comp0 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always; $rimMat.Comp1 = [BrawlLib.Wii.Graphics.AlphaCompare]::Always
$rimMat.Ref0 = 0; $rimMat.Ref1 = 0; $rimMat.CompareBeforeTexture = $true
$rimMat.LightSetIndex = [sbyte]-1; $rimMat.FogIndex = [sbyte]-1
$rimMat.C1ColorEnabled = $false; $rimMat.C1AlphaEnabled = $false
$rimMat.IndirectShaderStages = 0

$rRimDummy = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode
$rRimDummy.Name = 'Mewtwo_Body'; $rimMat.AddChild($rRimDummy); $rRimDummy.Texture = 'Mewtwo_Body'
$rRimDummy.MapMode     = [Enum]::Parse($rRimDummy.GetType().GetProperty('MapMode').PropertyType, 'TexCoord')
$rRimDummy.Coordinates = [Enum]::Parse($rRimDummy.GetType().GetProperty('Coordinates').PropertyType, 'TexCoord0')
$rRimDummy.InputForm   = [Enum]::Parse($rRimDummy.GetType().GetProperty('InputForm').PropertyType, 'AB11')
$rRimDummy.Projection  = [Enum]::Parse($rRimDummy.GetType().GetProperty('Projection').PropertyType, 'ST')
$rRimDummy.Normalize   = $false; $rRimDummy.IdentityMatrix = $true; $rRimDummy.HasTextureMatrix = $false
$rRimDummy.Scale = New-Object BrawlLib.Internal.Vector2(1.0, 1.0); $rRimDummy.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0); $rRimDummy.Rotation = 0.0

$rRim = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialRefNode
$rRim.Name = 'RimRainbow'; $rimMat.AddChild($rRim); $rRim.Texture = 'RimRainbow'
$rRim.MapMode     = [Enum]::Parse($rRim.GetType().GetProperty('MapMode').PropertyType, 'EnvCamera')
$rRim.Coordinates = [Enum]::Parse($rRim.GetType().GetProperty('Coordinates').PropertyType, 'Geometry')
$rRim.InputForm   = [Enum]::Parse($rRim.GetType().GetProperty('InputForm').PropertyType, 'ABC1')
$rRim.Projection  = [Enum]::Parse($rRim.GetType().GetProperty('Projection').PropertyType, 'STQ')
$rRim.Normalize   = $false; $rRim.IdentityMatrix = $false; $rRim.HasTextureMatrix = $true
$rRim.UWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
$rRim.VWrapMode = [BrawlLib.SSBB.ResourceNodes.MatWrapMode]::Repeat
$rRim.Scale = New-Object BrawlLib.Internal.Vector2(0.085, 0.085)
$rRim.Translation = New-Object BrawlLib.Internal.Vector2(0.0, 0.0)
$rRim.Rotation = 0.0

$rimExt = New-Object BrawlLib.SSBB.ResourceNodes.MDL0MaterialNode
$rimExt.Name = 'BrdPrism_RGX_ExtMtl'; $mats2.AddChild($rimExt)
$rimExt.ShaderNode = $sh7; $rimExt.XLUMaterial = $false
$rimExt.CullMode = [BrawlLib.SSBB.Types.CullMode]::Cull_Outside
$rimExt.EnableDepthTest = $true; $rimExt.EnableDepthUpdate = $false
$rimExt.LightSetIndex = [sbyte]-1; $rimExt.FogIndex = [sbyte]-1; $rimExt.IndirectShaderStages = 0

foreach ($o in $objs2.Children) {
    foreach ($dc in $o.DrawCalls) { $dc.DrawPriority = [byte]([int]$dc.DrawPriority + 8) }
    $o.OnDrawCallsChanged(); $o.IsDirty = $true
}

$objType  = [BrawlLib.SSBB.ResourceNodes.MDL0ObjectNode]
$vtxType  = [BrawlLib.SSBB.ResourceNodes.MDL0VertexNode]
$fElemIdx = $objType.GetField('_elementIndices', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fVtxNode = $objType.GetField('_vertexNode', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fVtxObjs = $vtxType.GetField('_objects', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fDCs     = $objType.GetField('_drawCalls', [Reflection.BindingFlags]'Public,NonPublic,Instance')

$multiNames = @('polygon0','polygon1','polygon2','polygon3','polygon4','polygon5')
$multiObjs  = $multiNames | ForEach-Object { $objs2.FindChild($_, $false) }
$normMulti  = Compute-ArtistSmoothNormals $multiObjs $vertsG $normsG
$inflate    = [single]0.105

foreach ($on in $multiNames) {
    $srcObj = $objs2.FindChild($on, $false)
    $srcVerts = $vertsG.FindChild($srcObj.VertexNode, $false).Vertices
    $newVerts = New-Object 'BrawlLib.Internal.Vector3[]' $srcVerts.Length
    for ($vi = 0; $vi -lt $srcVerts.Length; $vi++) {
        $pt = $srcVerts[$vi]
        $k = "{0}|{1}|{2}" -f [int][Math]::Round($pt._x*100),[int][Math]::Round($pt._y*100),[int][Math]::Round($pt._z*100)
        $ac = $normMulti[$k]
        $nx=0.0; $ny=0.0; $nz=0.0
        if ($ac) { $ln=[Math]::Sqrt($ac[0]*$ac[0]+$ac[1]*$ac[1]+$ac[2]*$ac[2]); if($ln -gt 1e-6){$nx=$ac[0]/$ln;$ny=$ac[1]/$ln;$nz=$ac[2]/$ln} }
        $newVerts[$vi] = New-Object BrawlLib.Internal.Vector3(
            [single]($pt._x + $inflate * $nx),
            [single]($pt._y + $inflate * $ny),
            [single]($pt._z + $inflate * $nz))
    }
    $vNode = New-Object BrawlLib.SSBB.ResourceNodes.MDL0VertexNode
    $vNode.Name = "Verts_brdP_$on"; $vNode.ForceFloat = $true; $vNode.ForceRebuild = $true; $vNode.Vertices = $newVerts
    $vertsG.AddChild($vNode)
    $newObj = $srcObj.HardCopy(); $newObj.Name = "brdP_$on"; $objs2.AddChild($newObj)
    $fVtxNode.SetValue($newObj, $vNode)
    $objList = $fVtxObjs.GetValue($vNode)
    if ($objList -and -not $objList.Contains($newObj)) { $objList.Add($newObj) }
    $ea = [int16[]]($fElemIdx.GetValue($newObj).Clone()); $ea[0] = [int16]$vNode.Index; $fElemIdx.SetValue($newObj, $ea)
    $dcList = $fDCs.GetValue($newObj)
    while ($dcList.Count -gt 1) { $extra = $dcList[$dcList.Count - 1]; $extra.MaterialNode = $null; $dcList.RemoveAt($dcList.Count - 1) }
    $visBone = $srcObj.DrawCalls[0].VisibilityBoneNode
    $dc0 = $dcList[0]; $dc0.MaterialNode = $rimMat
    $dc0.DrawPass = [BrawlLib.SSBB.ResourceNodes.DrawCall+DrawPassType]::Opaque; $dc0.DrawPriority = [byte]11
    if ($visBone) { $dc0.VisibilityBoneNode = $visBone }
    $newObj.OnDrawCallsChanged(); $newObj.IsDirty = $true
}

$palPath = Join-Path $TexDir 'palette_256.txt'
$palLines = Get-Content $palPath | Where-Object { $_.Trim() -ne '' }
if ($palLines.Count -ne 256) { throw "Expected 256 palette entries in $palPath, got $($palLines.Count)" }
$palArr = New-Object 'BrawlLib.Imaging.RGBAPixel[]' 256
for ($pi = 0; $pi -lt 256; $pi++) {
    $parts = $palLines[$pi].Trim() -split '\s+'
    $palArr[$pi] = New-Object BrawlLib.Imaging.RGBAPixel([byte]$parts[0], [byte]$parts[1], [byte]$parts[2], [byte]$parts[3])
}
$asymCol = New-Object BrawlLib.SSBB.ResourceNodes.MDL0ColorNode
$asymCol.Name = 'Colors_RainbowPastel'
$asymCol.Colors = $palArr
$asymCol.IsDirty = $true
$colsG.AddChild($asymCol)

$colType  = [BrawlLib.SSBB.ResourceNodes.MDL0ColorNode]
$fClrSet  = $objType.GetField('_colorSet', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$fClrObjs = $colType.GetField('_objects', [Reflection.BindingFlags]'Public,NonPublic,Instance')
$asymList = $fClrObjs.GetValue($asymCol)
foreach ($on in $multiNames) {
    $ob = $objs2.FindChild($on, $false)
    $cs = $fClrSet.GetValue($ob)
    $cs[0] = $asymCol
    if ($asymList -and -not $asymList.Contains($ob)) { $asymList.Add($ob) }
    $ea = [int16[]]($fElemIdx.GetValue($ob).Clone())
    $ea[2] = [int16]$asymCol.Index
    $fElemIdx.SetValue($ob, $ea)
    $ob.IsDirty = $true
}

$s2.Compression = 'None'
$s2.Export($outUncomp)
$s2.Dispose()
Remove-Item $pass1Pac -Force -ErrorAction SilentlyContinue
Write-Output ("Pass 2 Rainbow GX uncomp exported: {0:N0} B" -f (Get-Item $outUncomp).Length)
