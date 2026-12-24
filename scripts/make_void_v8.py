"""Genere la texture sans couture 'vide cosmique abyssal + etoiles' (256x256, RGBA8 en jeu).

Utilisation :
    python scripts/make_void_v8.py
Sorties :
    assets/textures/dark_star_void_v8_256.png
    assets/previews/dark_star_void_v8_preview.png
"""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
TEX_DIR = ROOT / "assets" / "textures"
PRV_DIR = ROOT / "assets" / "previews"
TEX_DIR.mkdir(parents=True, exist_ok=True)
PRV_DIR.mkdir(parents=True, exist_ok=True)

W, H = 256, 256
rng = np.random.default_rng(2026)


def seamless_fbm(w, h, seed=0, octaves=((1, 0.45), (2, 0.35), (4, 0.20)), num_waves=10):
    """Bruit fBM periodique exact via somme d'ondes a frequences entieres (0 couture)."""
    r = np.random.default_rng(seed)
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    u = xx / w * 2.0 * np.pi
    v = yy / h * 2.0 * np.pi
    acc = np.zeros((h, w), dtype=np.float32)
    for freq, amp in octaves:
        layer = np.zeros((h, w), dtype=np.float32)
        for _ in range(num_waves):
            ang = r.uniform(0, 2 * np.pi)
            kx = int(np.round(np.cos(ang) * freq))
            ky = int(np.round(np.sin(ang) * freq))
            if kx == 0 and ky == 0:
                kx = freq
            layer += np.sin(kx * u + ky * v + r.uniform(0, 2 * np.pi))
        acc += amp * (layer / np.sqrt(num_waves))
    return (acc - acc.min()) / (acc.max() - acc.min() + 1e-6)


# Brume cosmique isotrope ultra-subtile (aucune bande directionnelle => 0 rayure sur la queue/chevilles)
n_mist = seamless_fbm(W, H, seed=17, octaves=((1, 0.45), (2, 0.35), (3, 0.20)), num_waves=12)
n_blue = seamless_fbm(W, H, seed=41, octaves=((2, 0.50), (3, 0.30), (5, 0.20)), num_waves=12)

img = np.zeros((H, W, 3), dtype=np.float32)
img += np.array([2.0, 1.0, 9.0])  # base noir-indigo abyssal (#020109)

mist_m = np.clip((n_mist - 0.30) / 0.68, 0.0, 1.0) ** 1.6
blue_m = np.clip((n_blue - 0.48) / 0.50, 0.0, 1.0) ** 2.0
img += mist_m[..., None] * np.array([15.0, 8.0, 44.0])
img += blue_m[..., None] * np.array([6.0, 22.0, 56.0])


def stamp_glow(buf, cx, cy, radius, color, strength=1.0):
    r_int = int(np.ceil(radius * 3.0))
    for dy in range(-r_int, r_int + 1):
        for dx in range(-r_int, r_int + 1):
            d2 = (dx * dx + dy * dy) / (radius * radius)
            if d2 > 9.0:
                continue
            buf[(cy + dy) % H, (cx + dx) % W] += color * (np.exp(-d2 * 1.55) * strength)


def stamp_sparkle(buf, cx, cy, arm_len, color, strength=1.0):
    stamp_glow(buf, cx, cy, 1.05, color, strength * 1.15)
    for d in range(1, arm_len + 1):
        fall = ((1.0 - d / (arm_len + 1.0)) ** 1.7) * 0.92 * strength
        buf[cy, (cx + d) % W] += color * fall
        buf[cy, (cx - d) % W] += color * fall
        buf[(cy + d) % H, cx] += color * fall
        buf[(cy - d) % H, cx] += color * fall
    for d in range(1, max(2, arm_len // 2) + 1):
        fall = ((1.0 - d / (arm_len // 2 + 1.5)) ** 2.0) * 0.28 * strength
        buf[(cy + d) % H, (cx + d) % W] += color * fall
        buf[(cy + d) % H, (cx - d) % W] += color * fall
        buf[(cy - d) % H, (cx + d) % W] += color * fall
        buf[(cy - d) % H, (cx - d) % W] += color * fall


star_pal = [
    np.array([255.0, 255.0, 255.0]),
    np.array([195.0, 232.0, 255.0]),
    np.array([140.0, 215.0, 255.0]),
    np.array([220.0, 205.0, 255.0]),
    np.array([255.0, 240.0, 205.0]),
]
probs = [0.52, 0.24, 0.11, 0.09, 0.04]

# Grille stratifiee 4x4 => repartition homogene dans tous les quadrants (0 flash au bouclage)
for gy in range(4):
    for gx in range(4):
        for _ in range(32):
            x = int(rng.integers(gx * (W // 4), (gx + 1) * (W // 4)))
            y = int(rng.integers(gy * (H // 4), (gy + 1) * (H // 4)))
            col = star_pal[rng.choice(len(star_pal), p=probs)]
            img[y, x] += col * rng.uniform(0.45, 0.95)
            if rng.random() < 0.22:
                stamp_glow(img, x, y, rng.uniform(0.65, 0.95), col, rng.uniform(0.30, 0.55))

for gy in range(4):
    for gx in range(4):
        for _ in range(3):
            x = int(rng.integers(gx * (W // 4), (gx + 1) * (W // 4)))
            y = int(rng.integers(gy * (H // 4), (gy + 1) * (H // 4)))
            col = star_pal[rng.choice(len(star_pal), p=probs)]
            stamp_glow(img, x, y, rng.uniform(0.95, 1.45), col, rng.uniform(0.75, 1.15))

for gy in range(4):
    for gx in range(4):
        x = int(rng.integers(gx * (W // 4), (gx + 1) * (W // 4)))
        y = int(rng.integers(gy * (H // 4), (gy + 1) * (H // 4)))
        col = star_pal[rng.choice(len(star_pal), p=[0.55, 0.25, 0.12, 0.08, 0.0])]
        stamp_sparkle(img, x, y, int(rng.integers(4, 8)), col, rng.uniform(0.85, 1.15))

arr = np.clip(img, 0, 255).astype(np.uint8)
out_img = Image.fromarray(arr, mode="RGB")
out_img.save(TEX_DIR / "dark_star_void_v8_256.png")

tiled = Image.new("RGB", (W * 2, H * 2))
for ty in range(2):
    for tx in range(2):
        tiled.paste(out_img, (tx * W, ty * H))
sheet = Image.new("RGB", (W * 2, H))
sheet.paste(out_img, (0, 0))
sheet.paste(tiled.resize((W, H), Image.LANCZOS), (W, 0))
sheet.save(PRV_DIR / "dark_star_void_v8_preview.png")

lum = arr.mean(axis=2)
q = [round(float(lum[y:y + H // 2, x:x + W // 2].mean()), 1) for y in (0, H // 2) for x in (0, W // 2)]
print(f"void_v8: mean={lum.mean():.1f} std={lum.std():.1f} dark(<15)={(lum < 15).mean() * 100:.1f}% quadrants={q}")
