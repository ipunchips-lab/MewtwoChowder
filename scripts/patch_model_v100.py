import struct

import argparse
_ap = argparse.ArgumentParser()
_ap.add_argument('pac_path')
_ap.add_argument('corners_path')
_args = _ap.parse_args()
pac_p = _args.pac_path
corners_p = _args.corners_path

# Load exact bind-pose world corners grouped per polygon
by_poly = {}
for line in open(corners_p, 'r'):
    parts = line.split(' ', 7)
    if len(parts) == 8:
        on = parts[0]
        by_poly.setdefault(on, []).append((int(parts[1]), int(parts[2]), float(parts[3]), float(parts[4]), float(parts[5]), int(parts[6])))
assert sum(len(v) for v in by_poly.values()) == 8211

def smooth01(u):
    u = max(0.0, min(1.0, u))
    return u * u * (3.0 - 2.0 * u)

def compute_t(on, wx, wy, wz):
    if on == 'lhandF_polygon2':
        return smooth01((wx - 4.00) / 3.10)
    elif on == 'fingF_polygon2':
        return smooth01((abs(wx) - 6.60) / 0.85)
    elif on == 'rhandF_polygon2':
        return smooth01((-4.00 - wx) / 3.10)
    elif on == 'earsF_polygon1':
        return smooth01((wy - 14.95) / 1.25) * smooth01((abs(wx) - 0.60) / 0.55)
    elif on == 'tailF_polygon3':
        return smooth01((-10.5 - wz) / 8.0)
    elif on == 'rfootF_polygon0':
        return smooth01((3.95 - wy) / 3.00) if wx < -0.5 else 0.0
    return _orig_compute_t(on, wx, wy, wz)

def _orig_compute_t(on, wx, wy, wz):
    if on == 'polygon3':    # Tail bulb (incl. TailJ5 & ALL 96 TailJ6 tip corners!)
        return smooth01((-10.5 - wz) / 8.0)
    elif on == 'polygon1':  # Ear tips ONLY (protect forehead crown!)
        return smooth01((wy - 14.95) / 1.25) * smooth01((abs(wx) - 0.60) / 0.55)
    return 0.0

data = bytearray(open(pac_p, 'rb').read())
assert data[:3] == b'ARC'
mdl_off = data.find(b'MDL0')
secs = struct.unpack_from('>11i', data, mdl_off + 0x10)
def read_grp(base, off):
    cnt = struct.unpack_from('>II', data, base + off)[1]
    out = []
    for i in range(1, cnt + 1):
        eo = base + off + 8 + i * 16
        no, do = struct.unpack_from('>ii', data, eo + 8)
        np_ = base + off + no
        nl = struct.unpack_from('>I', data, np_ - 4)[0]
        out.append((data[np_:np_ + nl].decode('ascii', errors='ignore'), off + do))
    return out

mats = read_grp(mdl_off, secs[6])
objs = read_grp(mdl_off, secs[8])
assert len(mats) == 34 and len(objs) == 36

def vcd_stride(lo, hi):
    sz = (1 if lo & 1 else 0) + sum(1 for t in range(8) if lo & (1 << (t + 1)))
    for sh in (9, 11, 13, 15):
        v = (lo >> sh) & 3; sz += 1 if v == 2 else (2 if v == 3 else 0)
    for tc in range(8):
        v = (hi >> (tc * 2)) & 3; sz += 1 if v == 2 else (2 if v == 3 else 0)
    return sz

def attr_offsets(lo):
    off = 0
    if lo & 1: off += 1
    for t in range(8):
        if lo & (1 << (t + 1)): off += 1
    pt = (lo >> 9) & 3; po = off; off += 1 if pt == 2 else (2 if pt == 3 else 0)
    nt = (lo >> 11) & 3; no = off; off += 1 if nt == 2 else (2 if nt == 3 else 0)
    ct = (lo >> 13) & 3; co = off
    return pt, po, nt, no, ct, co

tm_patched = 0
stats = {}
for name, o_rel in objs:
    if name not in ('polygon0','polygon1','polygon2','polygon3','polygon4','polygon5','polygon6','polygon7','lhandF_polygon2','rfootF_polygon0','tailF_polygon3','rhandF_polygon2','earsF_polygon1','fingF_polygon2'):
        continue
    oo = mdl_off + o_rel
    lo, hi = struct.unpack_from('>II', data, oo + 0x0C)
    dlSz, dlRel = struct.unpack_from('>II', data, oo + 0x28)
    pt, po, nt, no, ct, co = attr_offsets(lo)
    st = vcd_stride(lo, hi)
    q = oo + 0x20 + dlRel; end = q + dlSz
    has_tm0 = bool(lo & 2); has_tm1 = bool(lo & 4); has_tm2 = bool(lo & 8)
    corner_i = 0; nz = 0; cmin = 999; cmax = -1; tailj6 = []
    poly_ref = by_poly.get('polygon2' if name == 'lhandF_polygon2' else ('polygon0' if name == 'rfootF_polygon0' else ('polygon3' if name == 'tailF_polygon3' else ('polygon2' if name == 'rhandF_polygon2' else ('polygon1' if name == 'earsF_polygon1' else ('polygon2' if name == 'fingF_polygon2' else name))))))
    while q < end:
        op = data[q]
        if op == 0: q += 1; continue
        if op in (0x20, 0x28, 0x30, 0x38): q += 5; continue
        if (op & 0x87) == 0x80:
            cnt = struct.unpack_from('>H', data, q + 1)[0]; q += 3
            for _ in range(cnt):
                pm = data[q]
                if has_tm0 and data[q+1] != pm: data[q+1] = pm; tm_patched += 1
                if has_tm1 and data[q+2] != pm: data[q+2] = pm; tm_patched += 1
                if has_tm2 and data[q+3] != pm: data[q+3] = pm; tm_patched += 1
                if poly_ref is not None and ct == 2:
                    vi = data[q+po] if pt == 2 else struct.unpack_from('>H', data, q+po)[0]
                    c_idx, c_vi, wx, wy, wz, nid = poly_ref[corner_i]
                    assert c_idx == corner_i and c_vi == vi, f'{name} corner mismatch at {corner_i}: {vi} != {c_vi}'
                    t = compute_t(name, wx, wy, wz)
                    ci = int(round(t * 100.0))
                    data[q+co] = ci
                    if ci > 0: nz += 1
                    cmin = min(cmin, ci); cmax = max(cmax, ci)
                    if name == 'polygon3' and nid == 32: tailj6.append(ci)
                    corner_i += 1
                elif ct == 2:
                    data[q+co] = 0
                q += st
        else: break
    if poly_ref is not None:
        assert corner_i == len(poly_ref), f'{name} {corner_i} != {len(poly_ref)}'
        stats[name] = (corner_i, nz, cmin, cmax)
        if name == 'polygon3':
            assert len(tailj6) == 96 and min(tailj6) == 100 and max(tailj6) == 100

print(f'Patched TM0/1/2={tm_patched}')
for k in sorted(stats):
    n, nz, mn, mx = stats[k]
    print(f'  {k}: corners={n:4d} nonZero={nz:3d} ci=[{mn:3d}..{mx:3d}]')
assert stats['polygon0'][1] == 0
assert stats['polygon1'][1] > 250 and stats['polygon1'][3] == 100
assert stats['polygon2'][1] == 0
assert stats['polygon3'][1] == 338 and stats['polygon3'][3] == 100
assert stats['polygon4'][1] == 0 and stats['polygon5'][1] == 0
assert stats['lhandF_polygon2'][1] > 150 and stats['lhandF_polygon2'][3] == 100, stats['lhandF_polygon2']
assert stats['rfootF_polygon0'][1] > 200 and stats['rfootF_polygon0'][3] == 100, stats['rfootF_polygon0']
assert stats['tailF_polygon3'][1] == 338 and stats['tailF_polygon3'][3] == 100, stats['tailF_polygon3']
assert stats['rhandF_polygon2'][1] > 150 and stats['rhandF_polygon2'][3] == 100, stats['rhandF_polygon2']
assert stats['earsF_polygon1'][1] == 343 and stats['earsF_polygon1'][3] == 100, stats['earsF_polygon1']
assert 500 < stats['fingF_polygon2'][1] < 800 and stats['fingF_polygon2'][3] == 100, stats['fingF_polygon2']

for i in (1, 2):
    mo = mdl_off + mats[i][1]
    data[mo + 0x1C] = 1
    cc, ac = struct.unpack_from('>II', data, mo + 0x3F8)
    assert cc == 0x00000601 and ac == 0x00000601
mm = {n: off for n, off in mats}
for mn, want_c, want_ls in [
    ('Body_DS', 1, 255), ('Head_DS', 1, 255),
    ('BrdGlow_DS', 1, 20), ('BrdAmber_DS', 1, 20), ('BrdCore_DS', 1, 20),
    ('BrdGlow_DS_ExtMtl', 0, 255), ('BrdAmber_DS_ExtMtl', 0, 255), ('BrdCore_DS_ExtMtl', 0, 255), ('EyeFlare_DS', 1, 255), ('EyeFlare_DS_ExtMtl', 0, 255), ('LHandFlare_DS', 1, 255), ('RFootFlare_DS', 1, 255), ('LHandFlare_DS_ExtMtl', 0, 255), ('RFootFlare_DS_ExtMtl', 0, 255), ('TailFlare_DS', 1, 255), ('TailFlare_DS_ExtMtl', 0, 255), ('RHandFlare_DS', 1, 255), ('RHandFlare_DS_ExtMtl', 0, 255), ('EarsFlare_DS', 1, 255), ('EarsFlare_DS_ExtMtl', 0, 255), ('FingFlare_DS', 1, 255), ('FingFlare_DS_ExtMtl', 0, 255),
]:
    mo = mdl_off + mm[mn]
    if False:
        assert data[mo+0x1D] == 255, f'{mn} LS={data[mo+0x1D]}'
    else:
        assert data[mo+0x1C] == want_c and data[mo+0x1D] == want_ls, f'{mn} got {data[mo+0x1C]}/{data[mo+0x1D]}'

open(pac_p, 'wb').write(data)
print('ALL v100 EXTREMITIES + FAIR/DAIR FLARE PATCH & CHECKS PASSED!')

