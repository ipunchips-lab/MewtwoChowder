import struct

import sys
p = sys.argv[1]
data = open(p, 'rb').read()
mdl = data.find(b'MDL0')
secs = struct.unpack_from('>11i', data, mdl + 0x10)
def read_grp(base, off):
    cnt = struct.unpack_from('>II', data, base + off)[1]
    out = {}
    for i in range(1, cnt + 1):
        eo = base + off + 8 + i * 16
        no, do = struct.unpack_from('>ii', data, eo + 8)
        np_ = base + off + no
        nl = struct.unpack_from('>I', data, np_ - 4)[0]
        out[data[np_:np_ + nl].decode('ascii', errors='ignore')] = off + do
    return out
mats = read_grp(mdl, secs[6])
shs = read_grp(mdl, secs[7])
objs = read_grp(mdl, secs[8])

for mn in ('Body_DS', 'Head_DS'):
    assert data[mdl+mats[mn]+0x16] == 10, f'{mn} numTevStages={data[mdl+mats[mn]+0x16]} != 10'
so1 = mdl + shs['Body_DS']
assert data[so1+0x0C] == 10
sb1 = data[so1:so1+0x220]
bp1 = {}
for k in range(len(sb1)-5):
    if sb1[k] == 0x61:
        r = sb1[k+1]; v = (sb1[k+2]<<16)|(sb1[k+3]<<8)|sb1[k+4]
        if r in (0xCA, 0xCC, 0xCE, 0xD0, 0xD2, 0xF8, 0xFA): bp1[hex(r)] = hex(v)
print('v100 Shader1 BP:', bp1)
kc5 = (int(bp1['0xf8'],16)>>14)&0x1F
kc8 = (int(bp1['0xfa'],16)>>4)&0x1F
kc9 = (int(bp1['0xfa'],16)>>14)&0x1F
print(f'  Stage5 kc={kc5}(K2=14, sub={bp1["0xca"]}) Stage6/7=ears+bulb Stage8 kc={kc8}(K3=15) Stage9 kc={kc9}(K3=15)')
assert bp1['0xca'] == '0xcf0e0' and bp1['0xd0'] == '0x8f0e0' and bp1['0xd2'] == '0x8f0e0'
assert kc5 == 14 and kc8 == 15 and kc9 == 15

mb = data[mdl+mats['Body_DS']:mdl+mats['Body_DS']+0x640]
for nm, r0, r1 in (('KColor2', 0xE4, 0xE5), ('KColor3', 0xE6, 0xE7)):
    ks = []
    for k in range(len(mb)-5):
        if mb[k] == 0x61 and mb[k+1] in (r0, r1):
            v = (mb[k+2]<<16)|(mb[k+3]<<8)|mb[k+4]
            if v & 0x800000: ks.append((hex(mb[k+1]), (v>>12)&0x7FF, v&0x7FF))
    print(f'  Body_DS {nm}: {ks[:2]}')
    assert ks[:2] == [(hex(r0), 0, 0), (hex(r1), 0, 0)]

assert 'EyeFlare_DS' in mats and 'eyeF_polygon8' in objs and 'eyeF_polygon9' in objs
print('ALL v100 STAGE9 (K2 SUBTRACT VOID) + K3 + EYEFLARE CHECKS PASSED!')


# Verify Shader 9 (LHandFlare_DS / RFootFlare_DS): 1 stage, RasterColor * KColor3 (kc0=15), Blend One/One, K3=0!
for mn in ('LHandFlare_DS', 'RFootFlare_DS', 'TailFlare_DS', 'RHandFlare_DS', 'EarsFlare_DS', 'FingFlare_DS'):
    assert mn in mats, f'{mn} missing'
    assert data[mdl+mats[mn]+0x16] == 1, f'{mn} numTevStages != 1'
    mb9 = data[mdl+mats[mn]:mdl+mats[mn]+0x640]
    ks = []
    for k in range(len(mb9)-5):
        if mb9[k] == 0x61 and mb9[k+1] in (0xE6, 0xE7):
            v = (mb9[k+2]<<16)|(mb9[k+3]<<8)|mb9[k+4]
            if v & 0x800000: ks.append((hex(mb9[k+1]), (v>>12)&0x7FF, v&0x7FF))
    print(f'  {mn} KColor3: {ks[:2]}')
    assert ks[:2] == [('0xe6', 0, 0), ('0xe7', 0, 0)], f'{mn} KColor3 != 0!'
so9 = mdl + shs['LHandFlare_DS']
assert data[so9+0x0C] == 1
sb9 = data[so9:so9+0x120]
bp9 = {}
for k in range(len(sb9)-5):
    if sb9[k] == 0x61:
        r = sb9[k+1]; v = (sb9[k+2]<<16)|(sb9[k+3]<<8)|sb9[k+4]
        if r in (0xC0, 0xF6): bp9[hex(r)] = hex(v)
print('v100 Shader9 BP:', bp9)
kc0_9 = (int(bp9['0xf6'], 16) >> 4) & 0x1F
print(f'  Stage0 kc={kc0_9} (expect 15=KColor3)')
assert kc0_9 == 15
# Check Color0 TEV combiners: C0=0xC0 -> A=Zero(0xF), B=RasColor(0xA), C=Konst(0xE), D=Zero(0xF) -> 0x0FEAF0? Wait check actual!
c0_9 = int(bp9['0xc0'], 16)
a, b_, c, d = (c0_9>>12)&0xF, (c0_9>>8)&0xF, (c0_9>>4)&0xF, c0_9&0xF
print(f'  Stage0 TEV args: A={a}(F=0) B={b_}(A=RasC) C={c}(E=K) D={d}(F=0)')
assert (a, b_, c, d) == (0xF, 0xA, 0xE, 0xF), f'Bad TEV args: {a},{b_},{c},{d}'
assert 'lhandF_polygon2' in objs and 'rfootF_polygon0' in objs and 'tailF_polygon3' in objs and 'rhandF_polygon2' in objs and 'earsF_polygon1' in objs and 'fingF_polygon2' in objs
print('ALL v100 SHADER9 (FAIR LHAND / DAIR RFOOT FLARE) CHECKS PASSED!')

cols = read_grp(mdl, secs[4])
for cn in ('Colors_LHandFlare', 'Colors_RFootFlare', 'Colors_TailFlare', 'Colors_RHandFlare', 'Colors_EarsFlare'):
    co = mdl + cols[cn]
    do = struct.unpack_from('>i', data, co + 0x08)[0]
    c0 = data[co + do : co + do + 4]
    c100 = data[co + do + 400 : co + do + 404]
    assert c0 == b'\x00\x00\x00\x00', f'{cn} c0={c0.hex()}'
    assert c100 == bytes([245, 52, 126, 255]), f'{cn} c100={list(c100)}'
    c1 = data[co + do + 4 : co + do + 8]
    n_ent = struct.unpack_from('>H', data, co + 0x1E)[0]
    assert n_ent == 101, f'{cn} numEntries={n_ent} != 101'
    assert c1[0] == 0 and c1[1] == 0 and c1[2] == 0, f'{cn} c1 cliff={list(c1)}!'
print('ALL 5 UNIFIED WINE-CRIMSON/RUBY COLOR RAMPS VERIFIED (c0=0, c1=0 NO CLIFF, c100=(245,52,126,255))!')

co = mdl + cols['Colors_EarsFlare']
do = struct.unpack_from('>i', data, co + 0x08)[0]
print('Colors_EarsFlare smooth gradient:')
for idx in (0, 1, 10, 30, 50, 70, 85, 100):
    px = list(data[co + do + idx*4 : co + do + idx*4 + 4])
    print(f'  i={idx:3d}: RGB=({px[0]:3d},{px[1]:3d},{px[2]:3d}) A={px[3]}')

# Also inspect rest tailCol entry count (read-only audit)
tco = mdl + cols['newertail3_polygon3__01 - Default']
tdo = struct.unpack_from('>i', data, tco + 0x08)[0]
tn = struct.unpack_from('>H', data, tco + 0x1E)[0]
print(f'Rest tailCol numEntries={tn} c[0]={list(data[tco+tdo:tco+tdo+4])} c[100]={list(data[tco+tdo+400:tco+tdo+404])}')
