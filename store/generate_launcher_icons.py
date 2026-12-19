"""Generate Noor launcher icons (legacy + adaptive + monochrome) from the store-icon design."""
# Usage: python3 store/generate_launcher_icons.py android/app/src/main/res
import math, os, sys
from PIL import Image, ImageDraw

RES = sys.argv[1]
TOP, BOT = (0, 107, 60), (0, 77, 45)
SHADE = (0, 77, 45)
WHITE = (255, 255, 255)
SS = 4  # supersampling

def gradient(n):
    im = Image.new('RGBA', (n, n))
    d = ImageDraw.Draw(im)
    for y in range(n):
        t = y / (n - 1)
        d.line([(0, y), (n, y)], fill=tuple(round(a + (b - a) * t) for a, b in zip(TOP, BOT)) + (255,))
    return im

def star_pts(cx, cy, R, r):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rad = R if i % 2 == 0 else r
        pts.append((cx + rad * math.cos(a), cy + rad * math.sin(a)))
    return pts

def emblem(n, k, ring=True, mono=False):
    """Draw emblem on transparent canvas n px; k = px per design unit (design: 512 grid, center 256)."""
    im = Image.new('RGBA', (n, n), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = n / 2
    P = lambda u: c + (u - 256) * k
    def circ(cx, cy, r, **kw):
        d.ellipse([P(cx) - r * k, P(cy) - r * k, P(cx) + r * k, P(cy) + r * k], **kw)
    if ring:
        circ(256, 256, 205, outline=WHITE, width=max(1, round(6 * k)))
    circ(256, 256, 128, fill=WHITE)
    if mono:
        circ(300.5, 256.5, 96.5, fill=(0, 0, 0, 0))
    else:
        circ(300.5, 256.5, 96.5, fill=SHADE + (255,))
    d.polygon([(P(x), P(y)) for x, y in star_pts(327, 186, 27, 11)], fill=WHITE)
    return im

def down(im, n):
    return im.resize((n, n), Image.LANCZOS)

dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
for name, f in dens.items():
    out = os.path.join(RES, f'mipmap-{name}')
    os.makedirs(out, exist_ok=True)
    # legacy 48dp: full design, rounded square / circle
    L = round(48 * f); B = L * SS
    full = gradient(B); full.alpha_composite(emblem(B, B / 512))
    m = Image.new('L', (B, B), 0); ImageDraw.Draw(m).rounded_rectangle([0, 0, B - 1, B - 1], radius=B * 0.18, fill=255)
    sq = full.copy(); sq.putalpha(m); down(sq, L).save(os.path.join(out, 'ic_launcher.png'), optimize=True)
    m = Image.new('L', (B, B), 0); ImageDraw.Draw(m).ellipse([0, 0, B - 1, B - 1], fill=255)
    rd = full.copy(); rd.putalpha(m); down(rd, L).save(os.path.join(out, 'ic_launcher_round.png'), optimize=True)
    # adaptive 108dp layers; ring radius 205 units -> 31dp (inside 33dp safe zone)
    A = round(108 * f); B = A * SS
    k = (31 * f * SS) / 205
    down(emblem(B, k), A).save(os.path.join(out, 'ic_launcher_foreground.png'), optimize=True)
    down(gradient(B), A).save(os.path.join(out, 'ic_launcher_background.png'), optimize=True)
    down(emblem(B, k, mono=True), A).save(os.path.join(out, 'ic_launcher_monochrome.png'), optimize=True)

# preview (written next to this script)
B = 512 * SS
full = gradient(B); full.alpha_composite(emblem(B, B / 512))
down(full, 512).save(os.path.join(os.path.dirname(__file__), 'launcher_preview_512.png'))
print('ok')
