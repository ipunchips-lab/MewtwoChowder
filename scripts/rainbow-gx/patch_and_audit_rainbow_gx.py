"""Pure-Python GX Display List patcher & strict binary auditor for v9 Asymmetric Rainbow Rare Mewtwo GX.
  1. Patches TM2 = PosMtx on polygon0..5 (preserving TM1 = PosMtx + 0x1E for EnvCamera + Normals).
  2. Patches Color0 (0..255 into Colors_RainbowPastel) per corner from world_corners.txt (8,211 corners).
  3. Patches TM1 = PosMtx on brdP_polygon0..5 (BrdPrism_RGX RimRainbow EnvCamera + Geometry).
  4. Enables NumLightChannels = 1 on Body_RGX & Head_RGX and asserts LightChan0 == 0x00000601.
  5. Verifies 256/256 RGBA8 palette entries, 0 bone diffs vs vanilla base, 16 materials with *_ExtMtl pairs,
     TM3 == 0, left-vs-right arm asymmetry, finite rim vertices, and uncompressed budget <= 1.55 MB.
"""
import argparse
import math
import struct
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from pastel_v9_asym import build_palette_256, eval_asym_color_index


def decompress_lz11(data: bytes) -> bytes:
    if data[0] != 0x11:
        return data
    out_len = data[1] | (data[2] << 8) | (data[3] << 16)
    out = bytearray()
    i = 4
    while len(out) < out_len and i < len(data):
        flags = data[i]
        i += 1
        for bit in range(8):
            if len(out) >= out_len or i >= len(data):
                break
            if not (flags & (0x80 >> bit)):
                out.append(data[i])
                i += 1
            else:
                b0 = data[i]
                i += 1
                ind = b0 >> 4
                if ind == 0:
                    b1, b2 = data[i], data[i + 1]
                    i += 2
                    length = (((b0 & 0xF) << 4) | (b1 >> 4)) + 0x11
                    disp = (((b1 & 0xF) << 8) | b2) + 1
                elif ind == 1:
                    b1, b2, b3 = data[i], data[i + 1], data[i + 2]
                    i += 3
                    length = (((b0 & 0xF) << 12) | (b1 << 4) | (b2 >> 4)) + 0x111
                    disp = (((b2 & 0xF) << 8) | b3) + 1
                else:
                    b1 = data[i]
                    i += 1
                    length = ind + 1
                    disp = (((b0 & 0xF) << 8) | b1) + 1
                for _ in range(length):
                    out.append(out[-disp])
    return bytes(out)


def read_grp(buf, mdl_off, sec_off):
    if sec_off <= 0:
        return []
    base = mdl_off + sec_off
    cnt = struct.unpack_from('>I', buf, base + 4)[0]
    res = []
    for k in range(1, cnt + 1):
        eo = base + 8 + k * 16
        no, do = struct.unpack_from('>ii', buf, eo + 8)
        s = base + no
        e = buf.index(0, s)
        res.append((buf[s:e].decode('ascii', 'replace'), base + do))
    return res


def vcd_stride(lo, hi):
    sz = (1 if lo & 1 else 0) + sum(1 for t in range(8) if lo & (1 << (t + 1)))
    for sh in (9, 11, 13, 15):
        v = (lo >> sh) & 3
        sz += 1 if v == 2 else (2 if v == 3 else 0)
    for tc in range(8):
        v = (hi >> (tc * 2)) & 3
        sz += 1 if v == 2 else (2 if v == 3 else 0)
    return sz


def attr_offsets(lo):
    off = 0
    if lo & 1:
        off += 1
    for t in range(8):
        if lo & (1 << (t + 1)):
            off += 1
    pt = (lo >> 9) & 3
    po = off
    off += 1 if pt == 2 else (2 if pt == 3 else 0)
    nt = (lo >> 11) & 3
    no = off
    off += 1 if nt == 2 else (2 if nt == 3 else 0)
    ct = (lo >> 13) & 3
    co = off
    return pt, po, nt, no, ct, co


def parse_bones(raw):
    m = raw.find(b'MDL0')
    secs = struct.unpack_from('>11i', raw, m + 0x10)
    out = {}
    for nm, bo in read_grp(raw, m, secs[1]):
        out[nm] = raw[bo + 0x20 : bo + 0x44] + raw[bo + 0x70 : bo + 0xD0]
    return out


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument('--base-pac', type=Path, required=True, help='Vanilla FitMewtwo00.pac for bone diff check')
    ap.add_argument('--uncomp-pac', type=Path, required=True, help='Uncompressed Pass 2 FitMewtwoRGX_uncomp.pac')
    ap.add_argument('--corners', type=Path, required=True, help='8,211 bind-pose world corners table')
    args = ap.parse_args()

    by_poly = {}
    for line in args.corners.read_text(encoding='utf-8').splitlines():
        parts = line.split(' ', 7)
        if len(parts) == 8:
            by_poly.setdefault(parts[0], []).append(
                (int(parts[1]), int(parts[2]), float(parts[3]), float(parts[4]), float(parts[5]), int(parts[6]))
            )
    assert sum(len(v) for v in by_poly.values()) == 8211

    base_raw = decompress_lz11(args.base_pac.read_bytes())
    data = bytearray(args.uncomp_pac.read_bytes())
    assert data[:3] == b'ARC'
    m = data.find(b'MDL0')
    secs = struct.unpack_from('>11i', data, m + 0x10)
    vtxs = read_grp(data, m, secs[2])
    cols = read_grp(data, m, secs[4])
    mats = read_grp(data, m, secs[6])
    objs = read_grp(data, m, secs[8])

    col_map = dict(cols)
    assert 'Colors_RainbowPastel' in col_map
    co_off = col_map['Colors_RainbowPastel']
    c_doff = struct.unpack_from('>i', data, co_off + 0x08)[0]
    c_rgba = struct.unpack_from('>i', data, co_off + 0x14)[0]
    c_fmt = struct.unpack_from('>i', data, co_off + 0x18)[0]
    c_str = data[co_off + 0x1C]
    c_cnt = struct.unpack_from('>H', data, co_off + 0x1E)[0]
    assert c_cnt == 256 and c_rgba == 1 and c_fmt == 5 and c_str == 4
    for pi, expected in enumerate(build_palette_256()):
        assert struct.unpack_from('>4B', data, co_off + c_doff + pi * 4) == expected

    body_polys = {'polygon0', 'polygon1', 'polygon2', 'polygon3', 'polygon4', 'polygon5'}
    rim_polys = {'brdP_polygon0', 'brdP_polygon1', 'brdP_polygon2', 'brdP_polygon3', 'brdP_polygon4', 'brdP_polygon5'}
    tm2_patched = tm1_rim_patched = c0_patched = 0
    arm_right_hues, arm_left_hues = [], []

    for name, oo in objs:
        lo, hi = struct.unpack_from('>II', data, oo + 0x0C)
        assert (lo & 0x10) == 0, f'{name} has TextureMatrix3Enabled!'
        if name not in body_polys and name not in rim_polys:
            continue
        dl_sz, dl_rel = struct.unpack_from('>II', data, oo + 0x28)
        pt, po, _, _, ct, co = attr_offsets(lo)
        st = vcd_stride(lo, hi)
        assert bool(lo & 1)
        off = 1
        tm_offs = {}
        for t in range(8):
            if lo & (1 << (t + 1)):
                tm_offs[t] = off
                off += 1
        poly_ref = by_poly.get(name) if name in body_polys else None
        corner_i = 0
        q = oo + 0x20 + dl_rel
        end = q + dl_sz
        while q < end:
            op = data[q]
            if op == 0:
                q += 1
                continue
            if op in (0x20, 0x28, 0x30, 0x38):
                q += 5
                continue
            if (op & 0x87) == 0x80 and 0x80 <= op <= 0xB8:
                cnt = struct.unpack_from('>H', data, q + 1)[0]
                q += 3
                for _ in range(cnt):
                    pm = data[q]
                    if name in body_polys:
                        if data[q + tm_offs[2]] != pm:
                            data[q + tm_offs[2]] = pm
                            tm2_patched += 1
                        vi = data[q + po] if pt == 2 else struct.unpack_from('>H', data, q + po)[0]
                        c_idx, c_vi, wx, wy, wz, _ = poly_ref[corner_i]
                        assert c_idx == corner_i and c_vi == vi
                        ci = eval_asym_color_index(name, wx, wy, wz)
                        data[q + co] = ci
                        c0_patched += 1
                        if name == 'polygon2':
                            if wx < -4.0:
                                arm_right_hues.append(ci % 64)
                            elif wx > 4.0:
                                arm_left_hues.append(ci % 64)
                        corner_i += 1
                    elif name in rim_polys:
                        if data[q + tm_offs[1]] != pm:
                            data[q + tm_offs[1]] = pm
                            tm1_rim_patched += 1
                    q += st
            else:
                raise RuntimeError(f'Bad DL opcode 0x{op:02X} in {name}')
        if poly_ref is not None:
            assert corner_i == len(poly_ref)

    mat_map = dict(mats)
    for mn in ('Body_RGX', 'Head_RGX'):
        mo = mat_map[mn]
        data[mo + 0x1C] = 1
        assert data[mo + 0x1D] == 255
        cc, ac = struct.unpack_from('>II', data, mo + 0x3F8)
        assert cc == 0x00000601 and ac == 0x00000601

    assert abs((sum(arm_left_hues) / len(arm_left_hues)) - (sum(arm_right_hues) / len(arm_right_hues))) > 20.0
    args.uncomp_pac.write_bytes(data)

    bb = parse_bones(base_raw)
    nb = parse_bones(bytes(data))
    assert len(bb) == len(nb) and all(bb[k] == nb[k] for k in bb)
    mat_names = [nm for nm, _ in mats]
    assert len(mats) == 16
    for base_m in ('Body_RGX', 'Head_RGX', 'BrdPrism_RGX', 'EyeL', 'EyeR', 'EyeYellowL', 'EyeYellowR', 'HurtEyes'):
        assert base_m in mat_names and f'{base_m}_ExtMtl' in mat_names

    rim_v_checked = 0
    for vnm, vo in vtxs:
        if not vnm.startswith('Verts_brdP_'):
            continue
        doff = struct.unpack_from('>i', data, vo + 0x08)[0]
        vtype = struct.unpack_from('>i', data, vo + 0x18)[0]
        cnt = struct.unpack_from('>H', data, vo + 0x1E)[0]
        assert vtype == 4 and cnt > 0
        floats = struct.unpack_from(f'>{cnt * 3}f', data, vo + doff)
        assert all(math.isfinite(x) and abs(x) < 100.0 for x in floats)
        rim_v_checked += cnt

    assert len(data) <= 1_550_000
    print(f'PASS v9 ASYMMETRIC RAINBOW GX: {len(data):,} B, TM2={tm2_patched}, Color0={c0_patched}, rimTM1={tm1_rim_patched}, rimVerts={rim_v_checked}')


if __name__ == '__main__':
    main()
