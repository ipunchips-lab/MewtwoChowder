"""Patch Brawl Online's native MenSelchrFaceB270.brres and StockFaceTex.brres in-place
with custom Mewtwo portraits/stock icons (Event Horizon .275, Pink Stardust .276,
Deep Space .274, Rainbow Rare GX .278 / .1358), strictly preserving NW4R v1 headers
(0x08 = version=1, 0x0C = signed bresOffset back to 0x0) and isolating every sibling texture.
"""
import argparse
import struct
from pathlib import Path
import numpy as np
from PIL import Image


def rgb5a3_encode(r: int, g: int, b: int, a: int) -> int:
    if a >= 0xE0:
        return 0x8000 | (((r >> 3) & 0x1F) << 10) | (((g >> 3) & 0x1F) << 5) | ((b >> 3) & 0x1F)
    return (((a >> 5) & 0x7) << 12) | (((r >> 4) & 0xF) << 8) | (((g >> 4) & 0xF) << 4) | ((b >> 4) & 0xF)


def encode_ci8_rgb5a3(png_path: Path, expected_size: tuple[int, int]) -> tuple[bytes, bytes, bytes]:
    im = Image.open(png_path).convert('RGBA')
    w, h = im.size
    assert (w, h) == expected_size, f"{png_path}: expected {expected_size}, got {(w, h)}"
    rgba = np.array(im, dtype=np.uint8)
    op_mask = rgba[:, :, 3] >= 16
    q_im = im.quantize(colors=255, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
    q_arr = np.array(q_im, dtype=np.uint8)
    raw_pal = q_im.getpalette('RGBA')
    pal_entries = [(0, 0, 0, 0)]
    idx_map = {}
    out_idx = np.zeros((h, w), dtype=np.uint8)
    for y in range(h):
        for x in range(w):
            if not op_mask[y, x]:
                out_idx[y, x] = 0
            else:
                qi = int(q_arr[y, x])
                if qi not in idx_map:
                    r, g, b, a = raw_pal[qi * 4 : qi * 4 + 4]
                    idx_map[qi] = len(pal_entries)
                    pal_entries.append((r, g, b, int(rgba[y, x, 3]) if a == 255 else a))
                out_idx[y, x] = idx_map[qi]
    while len(pal_entries) < 256:
        pal_entries.append((0, 0, 0, 0))
    pal_bytes = b''.join(struct.pack('>H', rgb5a3_encode(*c)) for c in pal_entries[:256])
    pix = bytearray()
    for by in range(0, h, 4):
        for bx in range(0, w, 8):
            for ty in range(4):
                pix.extend(out_idx[by + ty, bx : bx + 8].tobytes())
    assert len(pix) == w * h and len(pal_bytes) == 512
    return bytes(pix), pal_bytes, struct.pack('>I', 2)


def parse_groups(buf: bytes | bytearray) -> tuple[dict[str, int], dict[str, dict[str, tuple[int, int]]]]:
    assert buf[:4] == b'bres', f"Invalid BRRES magic: {buf[:4]!r}"
    root_grp = struct.unpack_from('>H', buf, 0x0C)[0] + 8
    root_n = struct.unpack_from('>I', buf, root_grp + 4)[0]
    groups: dict[str, int] = {}
    entries: dict[str, dict[str, tuple[int, int]]] = {}
    for i in range(1, root_n + 1):
        eo = root_grp + 8 + i * 16
        no, do = struct.unpack_from('>ii', buf, eo + 8)
        np_ = root_grp + no
        nl = struct.unpack_from('>I', buf, np_ - 4)[0]
        gname = buf[np_ : np_ + nl].decode('ascii')
        grp = root_grp + do
        groups[gname] = grp
        gn = struct.unpack_from('>I', buf, grp + 4)[0]
        emap: dict[str, tuple[int, int]] = {}
        for j in range(1, gn + 1):
            ee = grp + 8 + j * 16
            eno, edo = struct.unpack_from('>ii', buf, ee + 8)
            enp = grp + eno
            enl = struct.unpack_from('>I', buf, enp - 4)[0]
            emap[buf[enp : enp + enl].decode('ascii')] = (ee, grp + edo)
        entries[gname] = emap
    return groups, entries


def verify_strict_nw4r(buf: bytes | bytearray, label: str) -> int:
    assert buf[:4] == b'bres', f"{label}: bad magic"
    assert struct.unpack_from('>I', buf, 0x08)[0] == len(buf), f"{label}: bad bres size"
    _, entries = parse_groups(buf)
    count = 0
    for gname, emap in entries.items():
        for name, (_, ao) in emap.items():
            sz, ver, boff, doff, soff = struct.unpack_from('>IIiIi', buf, ao + 4)
            assert ver == 1, f"{label} {gname}/{name}: bad version={ver:#x}"
            assert ao + boff == 0, f"{label} {gname}/{name}: bad bresOff={boff:#x}"
            sabs = ao + soff
            slen = struct.unpack_from('>I', buf, sabs - 4)[0]
            sname = buf[sabs : sabs + slen].decode('ascii')
            assert sname == name, f"{label} {gname}/{name}: strOff -> {sname!r}"
            assert ao + sz <= len(buf), f"{label} {gname}/{name}: OOB"
            if buf[ao : ao + 4] == b'PLT0':
                _, ncols = struct.unpack_from('>IH', buf, ao + 0x18)
                assert doff + ncols * 2 <= sz, f"{label} {gname}/{name}: PLT0 too small"
            count += 1
    return count


def _append_detached_entry(
    out: bytearray,
    bk: bytearray,
    entry_off: int,
    old_abs: int,
    grp_off: int,
    payload: bytes,
    total_size: int,
    pfmt: bytes | None = None,
    ncols: int | None = None,
) -> None:
    pad = (0x40 - (len(out) % 0x40)) % 0x40
    new_abs = len(out) + pad
    hdr = bytearray(bk[old_abs : old_abs + 0x40])
    bres_abs = old_abs + struct.unpack_from('>i', hdr, 0x0C)[0]
    str_abs = old_abs + struct.unpack_from('>i', hdr, 0x14)[0]
    assert struct.unpack_from('>I', hdr, 0x08)[0] == 1 and bres_abs == 0
    struct.pack_into('>I', hdr, 0x04, total_size)
    struct.pack_into('>i', hdr, 0x0C, bres_abs - new_abs)
    struct.pack_into('>I', hdr, 0x10, 0x40)
    struct.pack_into('>i', hdr, 0x14, str_abs - new_abs)
    if pfmt is not None:
        hdr[0x18 : 0x1C] = pfmt
    if ncols is not None:
        struct.pack_into('>H', hdr, 0x1C, ncols)
    out += bytearray(pad) + hdr + payload
    struct.pack_into('>i', out, entry_off + 12, new_abs - grp_off)


def patch_csp_brres(
    in_path: Path,
    out_path: Path,
    repo_root: Path,
    include_dp: bool,
    include_rgx: bool = False,
    only_rgx: bool = False,
) -> None:
    bk = bytearray(in_path.read_bytes())
    groups, entries = parse_groups(bk)
    tex_grp = groups['Textures(NW4R)']
    pal_grp = groups['Palettes(NW4R)']
    tex_e = entries['Textures(NW4R)']
    pal_e = entries['Palettes(NW4R)']

    csp_sources: dict[int, Path] = {}
    if not only_rgx:
        csp_sources[275] = repo_root / 'dist/EventHorizon/Minimal/csp.png'
        csp_sources[276] = repo_root / 'dist/PinkStardust/Minimal/csp.png'
        if include_dp:
            csp_sources[274] = repo_root / 'dist/DeepSpace/Minimal/csp.png'
    if include_rgx or only_rgx:
        if 'MenSelchrFaceB.278' in tex_e and 'MenSelchrFaceB.278' in pal_e:
            csp_sources[278] = repo_root / 'dist/RainbowGX/Minimal/csp.png'

    encoded = {num: encode_ci8_rgb5a3(p, (128, 160)) for num, p in csp_sources.items()}
    out = bytearray(bk)

    # Detach shared .271..276 group only when modifying slots inside .271..276
    if any(num in range(271, 277) for num in encoded):
        _, t276 = tex_e['MenSelchrFaceB.276']
        t276_do = struct.unpack_from('>i', bk, t276 + 0x10)[0]
        orig_pix = bytes(bk[t276 + t276_do : t276 + t276_do + 20480])
        for num in range(271, 277):
            eo, old_abs = tex_e[f'MenSelchrFaceB.{num}']
            pix = encoded[num][0] if num in encoded else orig_pix
            _append_detached_entry(out, bk, eo, old_abs, tex_grp, pix, 0x5040)
        for num in (274, 275, 276):
            if num in encoded:
                _, pal, pfmt = encoded[num]
                _, p_abs = pal_e[f'MenSelchrFaceB.{num}']
                out[p_abs + 0x18 : p_abs + 0x1C] = pfmt
                out[p_abs + 0x40 : p_abs + 0x40 + 512] = pal

    # Surgically append detached standalone TEX0 + PLT0 for .278 (Rainbow Rare GX)
    if 278 in encoded:
        pix, pal, pfmt = encoded[278]
        eo_t, old_t = tex_e['MenSelchrFaceB.278']
        eo_p, old_p = pal_e['MenSelchrFaceB.278']
        _append_detached_entry(out, bk, eo_t, old_t, tex_grp, pix, 0x5040)
        _append_detached_entry(out, bk, eo_p, old_p, pal_grp, pal, 0x240, pfmt=pfmt, ncols=256)

    struct.pack_into('>I', out, 0x08, len(out))
    n = verify_strict_nw4r(out, out_path.name)
    out_path.write_bytes(out)
    print(f"CSP OK: {out_path.name} ({len(out):,} B, {n}/{n} NW4R valid, slots={sorted(encoded.keys())})")


def patch_stock_brres(
    in_path: Path,
    out_path: Path,
    repo_root: Path,
    include_dp: bool,
    include_rgx: bool = False,
    only_rgx: bool = False,
) -> None:
    bk = bytearray(in_path.read_bytes())
    groups, entries = parse_groups(bk)
    tex_grp = groups['Textures(NW4R)']
    pal_grp = groups['Palettes(NW4R)']
    tex_e = entries['Textures(NW4R)']
    pal_e = entries['Palettes(NW4R)']

    stc_sources: dict[int, Path] = {}
    if not only_rgx:
        stc_sources[1355] = repo_root / 'dist/EventHorizon/Minimal/stc.png'
        stc_sources[1356] = repo_root / 'dist/PinkStardust/Minimal/stc.png'
        if include_dp:
            stc_sources[1354] = repo_root / 'dist/DeepSpace/Minimal/stc.png'
    if include_rgx or only_rgx:
        if 'InfStc.1358' in tex_e and 'InfStc.1358' in pal_e:
            stc_sources[1358] = repo_root / 'dist/RainbowGX/Minimal/stc.png'

    encoded = {num: encode_ci8_rgb5a3(p, (32, 32)) for num, p in stc_sources.items()}
    out = bytearray(bk)

    # Detach shared .1351..1356 group only when modifying slots inside .1351..1356
    if any(num in range(1351, 1357) for num in encoded):
        _, t1356 = tex_e['InfStc.1356']
        t1356_do = struct.unpack_from('>i', bk, t1356 + 0x10)[0]
        orig_pix = bytes(bk[t1356 + t1356_do : t1356 + t1356_do + 1024])
        for num in range(1351, 1357):
            nm = f'InfStc.{num}'
            eo_t, old_t = tex_e[nm]
            if num in encoded:
                pix, pal, pfmt = encoded[num]
                _append_detached_entry(out, bk, eo_t, old_t, tex_grp, pix, 0x440)
                eo_p, old_p = pal_e[nm]
                _append_detached_entry(out, bk, eo_p, old_p, pal_grp, pal, 0x240, pfmt=pfmt, ncols=256)
            else:
                _append_detached_entry(out, bk, eo_t, old_t, tex_grp, orig_pix, 0x440)

    # Surgically append detached standalone TEX0 + PLT0 for InfStc.1358 (Rainbow Rare GX)
    if 1358 in encoded:
        pix, pal, pfmt = encoded[1358]
        eo_t, old_t = tex_e['InfStc.1358']
        eo_p, old_p = pal_e['InfStc.1358']
        _append_detached_entry(out, bk, eo_t, old_t, tex_grp, pix, 0x440)
        _append_detached_entry(out, bk, eo_p, old_p, pal_grp, pal, 0x240, pfmt=pfmt, ncols=256)

    struct.pack_into('>I', out, 0x08, len(out))
    n = verify_strict_nw4r(out, out_path.name)
    out_path.write_bytes(out)
    print(f"STOCK OK: {out_path.name} ({len(out):,} B, {n}/{n} NW4R valid, icons={sorted(encoded.keys())})")


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument('--csp-in', type=Path, required=True)
    ap.add_argument('--csp-out', type=Path, required=True)
    ap.add_argument('--stock-in', type=Path, required=True)
    ap.add_argument('--stock-out', type=Path, required=True)
    ap.add_argument('--include-dp', action='store_true')
    ap.add_argument('--include-rgx', action='store_true')
    ap.add_argument('--only-rgx', action='store_true')
    ap.add_argument('--repo-root', type=Path, default=Path(__file__).resolve().parent.parent)
    args = ap.parse_args()

    patch_csp_brres(args.csp_in, args.csp_out, args.repo_root, args.include_dp, args.include_rgx, args.only_rgx)
    patch_stock_brres(args.stock_in, args.stock_out, args.repo_root, args.include_dp, args.include_rgx, args.only_rgx)


if __name__ == '__main__':
    main()
