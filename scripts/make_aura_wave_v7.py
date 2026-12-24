"""Genere la texture de vague plasma montante pour le Hover (128x128, RGB565 en jeu).

Utilisation :
    python scripts/make_aura_wave_v7.py
Sorties :
    assets/textures/aura_wave_v7_128.png
    assets/previews/aura_wave_v7_preview.png
"""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
TEX_DIR = ROOT / "assets" / "textures"
PRV_DIR = ROOT / "assets" / "previews"
TEX_DIR.mkdir(parents=True, exist_ok=True)
PRV_DIR.mkdir(parents=True, exist_ok=True)

W, H = 128, 128


def seamless_fbm(w, h, seed=0, octaves=((2, 0.50), (4, 0.30), (7, 0.20)), num_waves=8):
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


yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
u = xx / W * 2.0 * np.pi
v = yy / H * 2.0 * np.pi

n1 = seamless_fbm(W, H, seed=5, octaves=((2, 0.55), (4, 0.30), (7, 0.15)))
n2 = seamless_fbm(W, H, seed=19, octaves=((3, 0.50), (5, 0.32), (9, 0.18)))

warp = (n1 - 0.5) * 1.15 + (n2 - 0.5) * 0.45 + 0.25 * np.sin(2 * u + 0.4) + 0.12 * np.sin(3 * u - 1.1)
phase = 2.0 * v + warp * 1.8

# Crestes plasma nervurees centrees sur le sommet (+pi/2) pour eviter tout liseret jaune
wave_main = (np.sin(phase) * 0.5 + 0.5) ** 4.0
ridge_src = np.abs(np.sin(phase - np.pi * 0.5 + (n2 - 0.5) * 0.7))
vein = np.clip(1.0 - ridge_src * 3.2, 0.0, 1.0) ** 2.2 * np.clip(wave_main * 3.0, 0.0, 1.0)

crest = np.clip(wave_main * 0.90 + vein * 0.75, 0.0, 1.0)
body = np.clip(wave_main * 1.15 + (n2 ** 2.6) * 0.18, 0.0, 1.0)

r_ch = 90.0 + 165.0 * np.clip(body * 1.25 + crest * 0.3, 0.0, 1.0)
g_ch = 5.0 + 26.0 * (body ** 1.6) + 205.0 * (crest ** 2.2)
b_ch = 65.0 + 145.0 * (body ** 0.95) + 45.0 * (crest ** 1.2)

arr = np.clip(np.stack([r_ch, g_ch, b_ch], axis=-1), 0, 255).astype(np.uint8)
img = Image.fromarray(arr, mode="RGB")
img.save(TEX_DIR / "aura_wave_v7_128.png")

tiled = Image.new("RGB", (W * 2, H * 2))
for ty in range(2):
    for tx in range(2):
        tiled.paste(img, (tx * W, ty * H))

edge_path = TEX_DIR / "edge_dark_star_rim_v5_128.png"
if edge_path.exists():
    edge = np.asarray(Image.open(edge_path).convert("RGB"), dtype=np.float32) / 255.0
    sim = np.clip(edge * (arr.astype(np.float32) / 255.0) * 255.0, 0, 255).astype(np.uint8)
    sheet = Image.new("RGB", (W * 3, H))
    sheet.paste(img, (0, 0))
    sheet.paste(tiled.resize((W, H), Image.LANCZOS), (W, 0))
    sheet.paste(Image.fromarray(sim, mode="RGB"), (W * 2, 0))
    sheet.save(PRV_DIR / "aura_wave_v7_preview.png")

print(f"aura_wave_v7: minRGB={arr.min(axis=(0, 1))} maxRGB={arr.max(axis=(0, 1))} meanRGB={arr.mean(axis=(0, 1)).round(1)}")
