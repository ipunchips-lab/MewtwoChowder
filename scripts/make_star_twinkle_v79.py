import numpy as np
from PIL import Image

N = 128
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)

def add_star(buf, cx, cy, arm_len, arm_w, core_r, amp=1.0):
    dx = np.abs(xx - cx); dx = np.minimum(dx, N - dx)
    dy = np.abs(yy - cy); dy = np.minimum(dy, N - dy)
    h = np.exp(-(dy / arm_w) ** 1.45) * np.exp(-(dx / arm_len) ** 1.75)
    v = np.exp(-(dx / arm_w) ** 1.45) * np.exp(-(dy / arm_len) ** 1.75)
    c = np.exp(-((dx * dx + dy * dy) / (core_r * core_r)))
    buf += amp * np.clip(h * 0.90 + v * 0.90 + c * 1.15, 0.0, 1.0)

def add_dot(buf, cx, cy, r, amp=0.95):
    dx = np.abs(xx - cx); dx = np.minimum(dx, N - dx)
    dy = np.abs(yy - cy); dy = np.minimum(dy, N - dy)
    buf += amp * np.exp(-((dx * dx + dy * dy) / (r * r)))

out = np.zeros((N, N, 3), dtype=np.float32)

# Channel 0 (R -> Swap1/Color1): 2 sleek crosses + 5 tiny pinpoints
add_star(out[..., 0],  26,  34, arm_len=11.0, arm_w=1.25, core_r=2.1, amp=1.0)
add_star(out[..., 0],  92,  88, arm_len= 9.0, arm_w=1.15, core_r=1.8, amp=0.92)
for cx, cy, r in [(62, 16, 1.5), (112, 32, 1.3), (18, 96, 1.4), (58, 108, 1.5), (72, 58, 1.2)]:
    add_dot(out[..., 0], cx, cy, r, 0.88)

# Channel 1 (G -> Swap2/Color0): 2 sleek crosses + 5 tiny pinpoints
add_star(out[..., 1],  78,  28, arm_len=10.5, arm_w=1.20, core_r=2.0, amp=1.0)
add_star(out[..., 1],  32,  92, arm_len= 8.5, arm_w=1.15, core_r=1.8, amp=0.90)
for cx, cy, r in [(14, 18, 1.3), (114, 62, 1.4), (60, 74, 1.2), (104, 114, 1.5), (42, 54, 1.3)]:
    add_dot(out[..., 1], cx, cy, r, 0.88)

# Channel 2 (B -> Swap3/Color2): 3 sleek crosses (1 smaller) + 4 tiny pinpoints
add_star(out[..., 2],  48,  62, arm_len= 9.5, arm_w=1.20, core_r=1.9, amp=0.96)
add_star(out[..., 2], 108,  18, arm_len= 8.0, arm_w=1.10, core_r=1.7, amp=0.88)
add_star(out[..., 2],  84, 112, arm_len= 7.0, arm_w=1.05, core_r=1.5, amp=0.82)
for cx, cy, r in [(20, 62, 1.4), (96, 52, 1.3), (12, 120, 1.2), (64, 34, 1.2)]:
    add_dot(out[..., 2], cx, cy, r, 0.85)

arr = np.clip(out * 255.0, 0, 255).astype(np.uint8)
out_p = r'.\star_twinkle_v79_128.png'
Image.fromarray(arr, 'RGB').save(out_p)
v33 = np.array(Image.open(r'.\star_twinkle_v33_128.png').convert('RGB'))
print('v33 nonzero px:', (v33.max(axis=2) > 20).sum(), 'mean:', v33.mean(axis=(0,1)).round(1))
print('v79 nonzero px:', (arr.max(axis=2) > 20).sum(), 'mean:', arr.mean(axis=(0,1)).round(1))

# Side-by-side preview
cmp = Image.new('RGB', (N*2 + 8, N), (40,40,48))
cmp.paste(Image.fromarray(v33), (0, 0))
cmp.paste(Image.fromarray(arr), (N + 8, 0))
cp = r'work\twinkle_v33_vs_v79.png'
cmp.save(cp)
print('saved', cp)
