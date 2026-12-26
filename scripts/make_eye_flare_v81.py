import numpy as np
from PIL import Image

N = 128
yy, xx = np.mgrid[0:N, 0:N].astype(np.float32)
u = (xx + 0.5) / N
v = (yy + 0.5) / N
dx = u - 0.50
dy = v - 0.50

edge = np.clip(np.minimum(np.minimum(u, 1.0 - u), np.minimum(v, 1.0 - v)) / 0.14, 0.0, 1.0)
edge = edge * edge * (3.0 - 2.0 * edge)

# Outer rich cobalt-indigo psychic aura (sampled from Mewtwo Strikes Back: #6571D6 / #8AA1F0)
r_out = np.sqrt((dx / 0.37) ** 2 + (dy / 0.30) ** 2)
aura_out = np.exp(-(r_out ** 2.0) * 1.4) * 0.92

# Mid vibrant electric sapphire-periwinkle ring around the eye (hollow center keeps crisp white almond readable!)
r_mid = np.sqrt((dx / 0.27) ** 2 + (dy / 0.21) ** 2)
aura_ring = np.exp(-((r_mid - 0.72) / 0.34) ** 2) * 0.85

# Crisp glowing iris halo in deep violet-indigo (#5A52FF)
r_iris = np.sqrt((dx / 0.17) ** 2 + (dy / 0.16) ** 2)
iris_ring = np.exp(-((r_iris - 0.78) / 0.22) ** 2) * 0.60

# Very subtle cool blue tint in center (don't blow out eye into a white egg!)
center_soft = np.exp(-((dx / 0.14) ** 2 + (dy / 0.11) ** 2) * 1.6) * 0.22

rgb = np.zeros((N, N, 3), dtype=np.float32)
rgb += aura_out[..., None]    * np.array([ 62.0,  94.0, 255.0])
rgb += aura_ring[..., None]   * np.array([ 96.0, 148.0, 255.0])
rgb += iris_ring[..., None]   * np.array([104.0,  76.0, 255.0])
rgb += center_soft[..., None] * np.array([130.0, 185.0, 255.0])

# Slight darkening at exact eye center so the almond eye silhouette + blue iris shine cleanly
rgb *= edge[..., None]
rgb[:4, :, :] = 0; rgb[-4:, :, :] = 0; rgb[:, :4, :] = 0; rgb[:, -4:, :] = 0
out_arr = np.clip(rgb, 0, 255).astype(np.uint8)
out_p = r'.\eye_flare_v81_128.png'
Image.fromarray(out_arr, 'RGB').save(out_p)
print('Saved', out_p, 'mean=', out_arr.mean(axis=(0,1)).round(1), 'max=', out_arr.max(axis=(0,1)))

prev = np.full((N, N, 3), (12, 8, 28), dtype=np.float32)
eye_mock = np.exp(-(((dx + dy*0.18) / 0.18) ** 2 + ((dy - dx*0.25) / 0.09) ** 2) ** 1.8 * 2.5)
prev = prev * (1.0 - eye_mock[..., None]) + np.array([248.0, 250.0, 255.0]) * eye_mock[..., None]
comp = np.clip(prev + out_arr.astype(np.float32), 0, 255).astype(np.uint8)

side = Image.new('RGB', (N*3 + 12, N), (0,0,0))
side.paste(Image.fromarray(np.clip(prev,0,255).astype(np.uint8)), (0, 0))
side.paste(Image.fromarray(out_arr), (N + 6, 0))
side.paste(Image.fromarray(comp), (N*2 + 12, 0))
sp = r'work\eye_flare_v81_preview.png'
side.save(sp)
