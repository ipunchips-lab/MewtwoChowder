from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

ASSETS = Path(__file__).resolve().parent.parent / 'assets' / 'textures'
N = 256
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32) / float(N)

def seamless_fbm(seed, octaves=5):
    rng = np.random.default_rng(seed)
    acc = np.zeros((N, N), dtype=np.float32)
    amp = 0.5
    for k in range(octaves):
        freq = 2 ** (k + 1)
        grid = rng.standard_normal((freq, freq)).astype(np.float32)
        pad = np.pad(grid, 1, mode='wrap')
        im = Image.fromarray(pad, mode='F').resize((N + 2 * N // freq, N + 2 * N // freq), Image.BICUBIC)
        arr = np.array(im, dtype=np.float32)
        off = N // freq
        acc += amp * arr[off:off + N, off:off + N]
        amp *= 0.52
    return (acc - acc.min()) / max(1e-5, acc.max() - acc.min())

n1 = seamless_fbm(5401, 5)
n2 = seamless_fbm(5402, 5)
u = (xx + 0.16 * (n1 - 0.5)) % 1.0
v = (yy + 0.16 * (n2 - 0.5)) % 1.0
wisp = seamless_fbm(5403, 5)
wisp_s = np.array(
    Image.fromarray((np.clip(wisp, 0, 1) * 255).astype(np.uint8), 'L').filter(ImageFilter.GaussianBlur(radius=5.0)),
    dtype=np.float32
) / 255.0
band = 0.5 + 0.5 * np.sin(2.0 * np.pi * (u + v + 0.50 * n1))
plasma = np.clip(0.60 * wisp_s + 0.40 * band, 0.0, 1.0)

c_deep    = np.array([ 16,   4,  28], dtype=np.float32)
c_wine    = np.array([ 48,   7,  46], dtype=np.float32)
c_crimson = np.array([ 92,  12,  36], dtype=np.float32)
c_ember   = np.array([130,  26,  32], dtype=np.float32)

rgb = c_deep.copy() * np.ones((N, N, 3), dtype=np.float32)
for lo, hi, col in [(0.10, 0.38, c_wine), (0.36, 0.70, c_crimson), (0.68, 0.96, c_ember)]:
    t = np.clip((plasma - lo) / (hi - lo), 0.0, 1.0)
    t = (t * t * (3.0 - 2.0 * t))[..., None]
    rgb = rgb * (1.0 - t) + col * t

rng = np.random.default_rng(5499)
yy_p, xx_p = np.mgrid[0:N, 0:N].astype(np.float32)
stars = np.zeros((N, N), dtype=np.float32)
for _ in range(60):
    cx, cy = float(rng.uniform(0, N)), float(rng.uniform(0, N))
    rc = float(rng.uniform(0.45, 0.85))
    dx = np.minimum(np.abs(xx_p - cx), N - np.abs(xx_p - cx))
    dy = np.minimum(np.abs(yy_p - cy), N - np.abs(yy_p - cy))
    stars = np.maximum(stars, np.exp(-(dx * dx + dy * dy) / (2.0 * rc ** 2)) * float(rng.uniform(0.45, 0.85)))
rgb = np.clip(rgb + stars[..., None] * np.array([235, 200, 198], dtype=np.float32), 0, 255).astype(np.uint8)

out_p = ASSETS / 'tail_bulb_v54_128.png'
Image.fromarray(rgb, 'RGB').resize((128, 128), Image.LANCZOS).save(out_p)
print(f'Saved {out_p}')
