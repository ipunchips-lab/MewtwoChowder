"""Shared 100% Left-Right ASYMMETRIC Pokemon TCG Mewtwo GX (76/73) 256-entry Vertex Color (Color0) Palette & 3D Mapper.
Used identically by:
  - build_mewtwo_rainbow_gx.ps1 (builds 256-entry MDL0ColorNode 'Colors_RainbowPastel' from palette_256.txt)
  - patch_and_audit_rainbow_gx.py (writes exact 1-byte Color0 index 0..255 per corner from world_corners.txt)
Coordinate system (Brawl bind-pose world):
  wx < 0 : Mewtwo's RIGHT side (viewer's LEFT on Mewtwo GX 76/73 -> Warm Coral-Orange/Gold arm & ear)
  wx > 0 : Mewtwo's LEFT  side (viewer's RIGHT on Mewtwo GX 76/73 -> Cool Ice-Cyan/Sky/Lilac arm)
  wy     : Height 0.0 (feet) .. 16.5 (ears)
  wz     : Front (+2.5) .. Back/Tail tip (-20.75)
"""
import argparse
import math
from pathlib import Path

CARD_PASTEL = [
    (0.00, (1.00, 0.54, 0.54)),  # Warm Pastel Coral-Red
    (0.14, (1.00, 0.72, 0.44)),  # Warm Pastel Peach-Orange
    (0.28, (0.99, 0.94, 0.52)),  # Sunny Pastel Lemon
    (0.44, (0.60, 0.94, 0.70)),  # Fresh Pastel Baby-Mint
    (0.60, (0.60, 0.87, 1.00)),  # Airy Pastel Ice-Cyan / Sky
    (0.76, (0.72, 0.76, 1.00)),  # Soft Pastel Periwinkle
    (0.90, (0.86, 0.70, 0.99)),  # Soft Pastel Orchid-Lilac
    (1.00, (1.00, 0.54, 0.54)),
]

PEARL_TIERS = (0.00, 0.24, 0.48, 0.72)
PEARL_WHITE = (0.97, 0.97, 0.99)


def smooth01(u: float) -> float:
    u = max(0.0, min(1.0, u))
    return u * u * (3.0 - 2.0 * u)


def eval_pastel_rgb(t: float) -> tuple[float, float, float]:
    t = t % 1.0
    for i in range(len(CARD_PASTEL) - 1):
        p0, c0 = CARD_PASTEL[i]
        p1, c1 = CARD_PASTEL[i + 1]
        if p0 <= t <= p1:
            u = 0.5 - 0.5 * math.cos(((t - p0) / max(p1 - p0, 1e-6)) * math.pi)
            return (
                c0[0] + (c1[0] - c0[0]) * u,
                c0[1] + (c1[1] - c0[1]) * u,
                c0[2] + (c1[2] - c0[2]) * u,
            )
    return CARD_PASTEL[0][1]


def build_palette_256() -> list[tuple[int, int, int, int]]:
    """Return 256 unique (R, G, B, A) uint8 tuples (A = 0..255 prevents BrawlLib deduplication)."""
    pal = []
    for tier in range(4):
        pw = PEARL_TIERS[tier]
        for h in range(64):
            idx = tier * 64 + h
            r, g, b = eval_pastel_rgb(h / 64.0)
            r = r * (1.0 - pw) + PEARL_WHITE[0] * pw
            g = g * (1.0 - pw) + PEARL_WHITE[1] * pw
            b = b * (1.0 - pw) + PEARL_WHITE[2] * pw
            pal.append((
                max(0, min(255, int(round(r * 255.0)))),
                max(0, min(255, int(round(g * 255.0)))),
                max(0, min(255, int(round(b * 255.0)))),
                idx,
            ))
    return pal


def eval_asym_color_index(poly_name: str, wx: float, wy: float, wz: float) -> int:
    """Compute asymmetric Pokemon TCG Mewtwo GX (76/73) palette index (0..255) from bind-pose (wx, wy, wz)."""
    if poly_name in ('polygon1', 'polygon4') and wy > 12.2:
        t = (0.38 + 0.135 * wx - 0.038 * (wy - 12.5)) % 1.0
    else:
        t = (0.45 + 0.054 * wx - 0.036 * (wy - 11.0)) % 1.0

    if poly_name == 'polygon3' and wz < -2.2:
        u_tail = smooth01((-2.2 - wz) / 17.5)
        t_tail = (0.68 - 0.62 * u_tail) % 1.0
        w_tail = smooth01((-2.2 - wz) / 3.5)
        dt = ((t_tail - t + 0.5) % 1.0) - 0.5
        t = (t + dt * w_tail) % 1.0

    front_core = math.exp(-((wx / 2.2) ** 2 + ((wz - 0.6) / 1.8) ** 2))
    chest_face = smooth01((wy - 5.0) / 3.5) * (1.0 - smooth01((wy - 13.8) / 1.8))
    if poly_name == 'polygon3':
        pearl_f = 0.14 * front_core * smooth01((wz + 2.0) / 2.5)
    elif poly_name == 'polygon2':
        pearl_f = 0.28 * (1.0 - smooth01((abs(wx) - 1.5) / 2.5))
    else:
        pearl_f = 0.62 * front_core * chest_face
        if poly_name == 'polygon1':
            forehead = math.exp(-((wx / 1.1) ** 2 + ((wy - 14.0) / 1.2) ** 2)) * smooth01((wz - 0.6) / 1.2)
            pearl_f = max(pearl_f, 0.72 * forehead)

    tier = max(0, min(3, int(round(pearl_f * 3.0))))
    h_idx = int(round((t % 1.0) * 64.0)) % 64
    return tier * 64 + h_idx


def write_palette_file(out_path: Path) -> None:
    pal = build_palette_256()
    out_path.write_text('\n'.join(f'{r} {g} {b} {a}' for (r, g, b, a) in pal) + '\n', encoding='utf-8')
    print(f'Wrote 256-entry asymmetric pastel palette -> {out_path}')


if __name__ == '__main__':
    repo_root = Path(__file__).resolve().parent.parent.parent
    ap = argparse.ArgumentParser()
    ap.add_argument('--out', type=Path, default=repo_root / 'assets/textures/rainbow-gx/palette_256.txt')
    args = ap.parse_args()
    write_palette_file(args.out)
