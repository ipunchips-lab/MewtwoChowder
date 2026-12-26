#!/usr/bin/env python3
"""Build Deep Space (slot 06, *_DP) from an uncompressed Event Horizon .pac.

Performs:
1. Constant-length rename of the 10 *_EH material/shader names -> *_DP.
2. Full rebuild & ResDic::Find verification of MDL0 sec6/sec7 Patricia trees.
3. Strips BrdGlow_DP (+0.28 outer halo) from DrawOpa for a razor-crisp silhouette
   and sets BrdAmber_DP / BrdCore_DP (+ *_ExtMtl) Color0 to jet-black #000000 (A=255).
"""
import argparse
import re
import struct
from pathlib import Path

RENAMES = [
    ('Body_EH', 'Body_DP'), ('Body_EH_ExtMtl', 'Body_DP_ExtMtl'),
    ('BrdAmber_EH', 'BrdAmber_DP'), ('BrdAmber_EH_ExtMtl', 'BrdAmber_DP_ExtMtl'),
    ('BrdCore_EH', 'BrdCore_DP'), ('BrdCore_EH_ExtMtl', 'BrdCore_DP_ExtMtl'),
    ('BrdGlow_EH', 'BrdGlow_DP'), ('BrdGlow_EH_ExtMtl', 'BrdGlow_DP_ExtMtl'),
    ('Head_EH', 'Head_DP'), ('Head_EH_ExtMtl', 'Head_DP_ExtMtl'),
]


def parse_index_group(data: bytes, base: int):
    total_len, num_entries = struct.unpack('>II', data[base:base + 8])
    entries = []
    for i in range(num_entries + 1):
        off = base + 8 + i * 16
        eid, unk, left, right, name_off, data_off = struct.unpack('>HHhhII', data[off:off + 16])
        if i == 0:
            name = '<ROOT>'
        else:
            no = base + name_off
            end = data.find(b'\x00', no)
            name = data[no:end].decode('ascii', errors='replace')
        entries.append((i, eid, unk, left, right, name, name_off, data_off))
    return total_len, num_entries, entries


def build_patricia_tree(names: list[str]):
    nodes = [{'id': 0xFFFF, 'left': 0, 'right': 0, 'name': b''}]
    for i, s in enumerate(names, start=1):
        sb = s.encode('ascii')
        cur = {'id': 0, 'left': i, 'right': i, 'name': sb}
        p_idx, prev_id = nodes[0]['left'], nodes[0]['id']
        while True:
            p = nodes[p_idx]
            if prev_id <= p['id']:
                break
            prev_id = p['id']
            bid = p['id']
            val = ((sb[bid >> 3] >> (bid & 7)) & 1) if (bid >> 3) < len(sb) else 0
            p_idx = p['right'] if val else p['left']
        p = nodes[p_idx]
        cur_id = (max(len(sb), len(p['name'])) << 3) - 1
        while cur_id >= 0:
            ba = (sb[cur_id >> 3] >> (cur_id & 7)) & 1 if (cur_id >> 3) < len(sb) else 0
            bb = (p['name'][cur_id >> 3] >> (cur_id & 7)) & 1 if (cur_id >> 3) < len(p['name']) else 0
            if ba != bb:
                break
            cur_id -= 1
        cur['id'] = max(cur_id, 0)
        bit = ((sb[cur['id'] >> 3] >> (cur['id'] & 7)) & 1) if (cur['id'] >> 3) < len(sb) else 0
        cur['left'], cur['right'] = (p_idx, i) if bit else (i, p_idx)
        nodes.append(cur)
        parent = nodes[0]
        next_idx = parent['left']
        while nodes[next_idx]['id'] > cur['id'] and nodes[next_idx]['id'] < parent['id']:
            parent = nodes[next_idx]
            bid = parent['id']
            val = ((sb[bid >> 3] >> (bid & 7)) & 1) if (bid >> 3) < len(sb) else 0
            next_idx = parent['right'] if val else parent['left']
        bid = parent['id']
        if bid == 0xFFFF:
            parent['left'] = i
        else:
            val = ((sb[bid >> 3] >> (bid & 7)) & 1) if (bid >> 3) < len(sb) else 0
            parent['right' if val else 'left'] = i
    return nodes


def patricia_lookup(nodes, target: str) -> int:
    sb = target.encode('ascii')
    c_idx, x_idx = 0, nodes[0]['left']
    while nodes[x_idx]['id'] < nodes[c_idx]['id']:
        c_idx = x_idx
        bid = nodes[c_idx]['id']
        val = ((sb[bid >> 3] >> (bid & 7)) & 1) if (bid >> 3) < len(sb) else 0
        x_idx = nodes[c_idx]['right'] if val else nodes[c_idx]['left']
    return x_idx if nodes[x_idx]['name'] == sb else -1


def rg_list(buf: bytes, mdl: int, off: int):
    cnt = struct.unpack_from('>II', buf, mdl + off)[1]
    out = []
    for i in range(1, cnt + 1):
        eo = mdl + off + 8 + i * 16
        no, do = struct.unpack_from('>ii', buf, eo + 8)
        np_ = mdl + off + no
        nl = struct.unpack_from('>I', buf, np_ - 4)[0]
        out.append((buf[np_:np_ + nl].decode('ascii', errors='ignore'), off + do))
    return out


def convert(src_uncomp: Path, dst_uncomp: Path) -> None:
    dec = bytearray(src_uncomp.read_bytes())
    assert dec[:4] == b'ARC\x00'
    mdl = dec.find(b'MDL0')
    assert mdl >= 0

    for old, new in RENAMES:
        assert len(old) == len(new)
        old_b = b'\x00' + bytes([len(old)]) + old.encode('ascii') + b'\x00'
        new_b = b'\x00' + bytes([len(new)]) + new.encode('ascii') + b'\x00'
        assert dec.count(old_b) == 1
        pos = dec.find(old_b)
        dec[pos:pos + len(old_b)] = new_b
    assert not re.findall(rb'[A-Za-z0-9_]*_(?:EH|DS)[A-Za-z0-9_]*', dec)

    for s in (6, 7):
        sec_off = struct.unpack_from('>i', dec, mdl + 0x10 + s * 4)[0]
        base = mdl + sec_off
        _, _, entries = parse_index_group(dec, base)
        names = [e[5] for e in entries[1:]]
        rebuilt = build_patricia_tree(names)
        for idx, r in enumerate(rebuilt):
            off = base + 8 + idx * 16
            struct.pack_into('>H', dec, off, r['id'])
            struct.pack_into('>hh', dec, off + 4, r['left'], r['right'])
        for expected_idx, nm in enumerate(names, start=1):
            assert patricia_lookup(rebuilt, nm) == expected_idx
        for old, _ in RENAMES:
            assert patricia_lookup(rebuilt, old) == -1

    secs = struct.unpack_from('>11i', dec, mdl + 0x10)
    mats_l = rg_list(dec, mdl, secs[6])
    m_names = [x[0] for x in mats_l]
    dg = dict(rg_list(dec, mdl, secs[0]))['DrawOpa']
    p_start = p = mdl + dg
    kept = bytearray()
    glow_removed = 0
    while dec[p] != 1 and p < p_start + 1200:
        assert dec[p] == 4
        mi = struct.unpack_from('>H', dec, p + 1)[0]
        if m_names[mi] == 'BrdGlow_DP':
            glow_removed += 1
        else:
            kept.extend(dec[p:p + 8])
        p += 8
    assert glow_removed == 8
    end_pos = p + 1
    dec[p_start:end_pos] = bytes(kept) + b'\x01' + b'\x00' * (end_pos - p_start - len(kept) - 1)

    mats = dict(mats_l)
    rim_cfg = {
        'BrdGlow_DP': (0x000000, 0x000000),
        'BrdAmber_DP': (0x0FF000, 0x000000),
        'BrdCore_DP': (0x0FF000, 0x000000),
    }
    for base_nm, (e2_val, e3_val) in rim_cfg.items():
        for mn in (base_nm, f'{base_nm}_ExtMtl'):
            mo = mdl + mats[mn]
            assert struct.unpack_from('>I', dec, mo + 0x18)[0] == 1
            dl_off = mo + struct.unpack_from('>i', dec, mo + 0x38)[0]
            q = dl_off
            while q < dl_off + 0x120:
                if dec[q] == 0:
                    q += 1
                elif dec[q] == 0x61:
                    r = dec[q + 1]
                    cur = (dec[q + 2] << 16) | (dec[q + 3] << 8) | dec[q + 4]
                    if (cur & 0x800000) == 0:
                        if r == 0xE2:
                            dec[q + 2:q + 5] = e2_val.to_bytes(3, 'big')
                        elif r == 0xE3:
                            dec[q + 2:q + 5] = e3_val.to_bytes(3, 'big')
                    q += 5
                else:
                    break

    dst_uncomp.write_bytes(dec)
    print(f'Wrote {dst_uncomp} ({len(dec):,} B, stripped {glow_removed} BrdGlow, black BrdAmber/Core)')


if __name__ == '__main__':
    ap = argparse.ArgumentParser()
    ap.add_argument('src_uncomp', type=Path)
    ap.add_argument('dst_uncomp', type=Path)
    args = ap.parse_args()
    convert(args.src_uncomp, args.dst_uncomp)
