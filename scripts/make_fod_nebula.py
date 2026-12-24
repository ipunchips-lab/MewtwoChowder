from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ASSETS = Path(__file__).resolve().parent.parent / 'assets' / 'textures'
N = 256
rng = np.random.default_rng(6301)

v9_raw = Image.open(ASSETS / 'dark_star_void_v9_256.png').convert('RGB').resize((N, N), Image.LANCZOS)
v9_neb = v9_raw.filter(ImageFilter.MedianFilter(size=5)).filter(ImageFilter.GaussianBlur(radius=1.6))
rgb = np.clip((np.array(v9_neb, dtype=np.float32) - 4.0) * 1.12, 0.0, 255.0)

yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
fod_palette = [
    np.array([255, 255, 255], np.float32),
    np.array([150, 225, 255], np.float32),
    np.array([110, 255, 195], np.float32),
    np.array([255, 220,  95], np.float32),
    np.array([255, 125, 220], np.float32),
    np.array([165, 130, 255], np.float32),
    np.array([255, 145, 125], np.float32),
]
fod_weights = [0.24, 0.16, 0.14, 0.14, 0.12, 0.12, 0.08]

def add_star(buf, cx, cy, sigma, col, intensity, halo_mul=0.14):
    dx = np.minimum(np.abs(xx - cx), N - np.abs(xx - cx))
    dy = np.minimum(np.abs(yy - cy), N - np.abs(yy - cy))
    d2 = dx * dx + dy * dy
    core = np.exp(-d2 / (2.0 * sigma * sigma))
    halo = np.exp(-d2 / (2.0 * (sigma * 2.8) ** 2)) * halo_mul
    buf += (core[..., None] * np.array([255, 255, 255], np.float32) * 0.45
            + core[..., None] * col[None, None, :] * 0.70
            + halo[..., None] * col[None, None, :]) * intensity

def add_glint(buf, cx, cy, arm_len, col, intensity):
    dx = np.minimum(np.abs(xx - cx), N - np.abs(xx - cx))
    dy = np.minimum(np.abs(yy - cy), N - np.abs(yy - cy))
    d2 = dx * dx + dy * dy
    core = np.exp(-d2 / (2.0 * 0.85 ** 2))
    cross_h = np.exp(-(dy * dy) / (2.0 * 0.40 ** 2)) * np.exp(-(dx / arm_len) ** 1.65) * 0.90
    cross_v = np.exp(-(dx * dx) / (2.0 * 0.40 ** 2)) * np.exp(-(dy / arm_len) ** 1.65) * 0.90
    halo = np.exp(-d2 / (2.0 * 3.0 ** 2)) * 0.28
    spark = np.clip(core + np.maximum(cross_h, cross_v), 0.0, 1.35)
    buf += (spark[..., None] * (0.40 * np.array([255, 255, 255]) + 0.60 * col)
            + halo[..., None] * col) * intensity

for _ in range(145):
    cx, cy = float(rng.uniform(0, N)), float(rng.uniform(0, N))
    col = fod_palette[int(rng.choice(len(fod_palette), p=fod_weights))]
    add_star(rgb, cx, cy, float(rng.uniform(0.36, 0.56)), col, float(rng.uniform(0.45, 0.92)), 0.14)

placed = []
for _ in range(400):
    if len(placed) >= 36:
        break
    cx, cy = float(rng.uniform(0, N)), float(rng.uniform(0, N))
    if any(min(abs(cx - px), N - abs(cx - px)) ** 2 + min(abs(cy - py), N - abs(cy - py)) ** 2 < 17.5 ** 2 for px, py in placed):
        continue
    placed.append((cx, cy))
    col = fod_palette[int(rng.choice(len(fod_palette), p=fod_weights))]
    add_star(rgb, cx, cy, float(rng.uniform(0.56, 0.82)), col, float(rng.uniform(0.85, 1.15)), 0.20)

glints = []
for _ in range(400):
    if len(glints) >= 12:
        break
    cx, cy = float(rng.uniform(0, N)), float(rng.uniform(0, N))
    if any(min(abs(cx - px), N - abs(cx - px)) ** 2 + min(abs(cy - py), N - abs(cy - py)) ** 2 < 40.0 ** 2 for px, py in glints):
        continue
    glints.append((cx, cy))
    col = fod_palette[int(rng.choice(len(fod_palette), p=[0.20, 0.16, 0.16, 0.18, 0.14, 0.10, 0.06]))]
    add_glint(rgb, cx, cy, float(rng.uniform(3.4, 5.4)), col, float(rng.uniform(0.88, 1.12)))

out_p = ASSETS / 'fod_nebula_v63_256.png'
Image.fromarray(np.clip(np.round(rgb), 0, 255).astype(np.uint8), 'RGB').save(out_p)
print(f'Saved {out_p}')
