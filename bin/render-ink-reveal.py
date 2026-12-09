#!/usr/bin/env python3
# Sumi (墨) — renderiza la animación de la imagen "dibujándose" desde la esquina
# inferior izquierda con un frente de tinta irregular (como pincel sobre papel).
# Salida: frames PNG -> (ffmpeg) mp4 + still final. La zona no revelada queda en
# blanco papel, así la tinta aparece progresivamente sobre el papel.
import sys, os, numpy as np
from PIL import Image, ImageFilter

SRC  = sys.argv[1] if len(sys.argv) > 1 else os.path.expanduser("~/sumi/assets/sumi-sakura-src.png")
OUT  = sys.argv[2] if len(sys.argv) > 2 else "/tmp/claude-1000/s/521395517135/scratchpad/ink_frames"
W, H = 1920, 1080
FRAMES = 110          # ~3.6s a 30fps
FEATHER = 0.055       # suavidad del borde (fracción del eje)
NOISE_AMP = 0.26      # cuánto se deforma el frente (tendones de tinta)
os.makedirs(OUT, exist_ok=True)

# ── imagen base, escalada para cubrir 1920x1080 sobre papel blanco ──
img = Image.open(SRC).convert("RGB")
iw, ih = img.size
scale = max(W / iw, H / ih)
img = img.resize((round(iw * scale), round(ih * scale)), Image.LANCZOS)
# recorte centrado
left = (img.width - W) // 2
top  = (img.height - H) // 2
img = img.crop((left, top, left + W, top + H))
arr = np.asarray(img, dtype=np.float32)            # (H,W,3)
paper = np.full_like(arr, 255.0)                    # blanco papel

# ── eje diagonal: 0 en esquina inf-izq, 1 en sup-der ──
xs = np.linspace(0.0, 1.0, W, dtype=np.float32)[None, :]      # x_norm (0..1)
ys = np.linspace(0.0, 1.0, H, dtype=np.float32)[:, None]      # y_norm (0 arriba,1 abajo)
axis = (xs + (1.0 - ys)) * 0.5                                # 0 inf-izq .. 1 sup-der

# ── campo de ruido orgánico para que el frente no sea una línea recta ──
rng = np.random.default_rng(7)
def noise_field(cells_x, cells_y, blur):
    low = rng.random((cells_y, cells_x)).astype(np.float32)
    nim = Image.fromarray((low * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
    nim = nim.filter(ImageFilter.GaussianBlur(blur))
    n = np.asarray(nim, dtype=np.float32) / 255.0
    return (n - n.mean()) / (n.std() + 1e-6)        # normalizado ~N(0,1)

n_coarse = noise_field(14, 8, 6)    # ondas grandes del pincel
n_fine   = noise_field(90, 52, 2)   # salpicadura fina del borde
noise = n_coarse * 0.8 + n_fine * 0.35
axis_n = np.clip(axis + noise * NOISE_AMP, -0.2, 1.3)

def smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0 + 1e-6), 0.0, 1.0)
    return t * t * (3 - 2 * t)

print(f"Renderizando {FRAMES} frames {W}x{H} -> {OUT}")
for i in range(FRAMES):
    p = i / (FRAMES - 1)
    # ease-out: empieza rápido, asienta al final; sobrepasa 1 para revelar todo
    t = (1.0 - (1.0 - p) ** 2) * (1.0 + 2 * FEATHER + NOISE_AMP * 0.5)
    # mask=1 donde ya está pintado (axis pequeño), 0 donde aún es papel
    mask = 1.0 - smoothstep(t - FEATHER, t + FEATHER, axis_n)
    m = mask[:, :, None]
    frame = (arr * m + paper * (1.0 - m)).astype(np.uint8)
    Image.fromarray(frame).save(f"{OUT}/f{i:04d}.png")

# still final = último frame (imagen completa sobre papel)
Image.fromarray(arr.astype(np.uint8)).save(f"{OUT}/final.png")
print("OK frames + final.png")
