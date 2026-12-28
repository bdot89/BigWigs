# Draws the textures of the /pull medallion (Plugins/PullMedallion.lua):
#   Textures/PullMedallion.tga        the medallion, its ring dark (512 px)
#   Textures/PullMedallionRing.tga    the gold ring cut into 60 sectors (8 x 8 cells of 64 px)
#   Textures/PullMedallionDigits1.tga 5 4 3 2 (2 x 2 cells of 256 px)
#   Textures/PullMedallionDigits2.tga 1, the swords, the glow, the whole gold ring (the same cells)
#   Textures/PullMedallion...Small.tga  each of them at half its size, for a small medallion
# No side above 512 px: the client without ClassicAPI refuses the file (tools/tests/test_textures.lua).
# And prints the RING table of PullMedallion.lua (top left corner of each sector).
#
#   py tools/pull_medallion_textures.py <YesevaOne-Regular.ttf> <output folder>
#
# Needs Pillow and numpy. The digits are drawn from Yeseva One (SIL Open Font License,
# https://github.com/google/fonts/tree/main/ofl/yesevaone); the rest is drawn here. No image comes from a game.
import math, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

FONT, DEST = sys.argv[1], sys.argv[2]
CELL = 512
GOLD = [(0, (255, 246, 170)), (0.45, (255, 205, 50)), (1, (206, 108, 6))]

def blur(a, r):
    im = Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
    return np.asarray(im.filter(ImageFilter.GaussianBlur(r)), dtype=np.float32) / 255

def text_mask(text, f, cell=(CELL, CELL), target_h=300, max_w=None):
    big = Image.new('L', (2400, 900), 0)
    ImageDraw.Draw(big).text((200, 100), text, font=f, fill=255)
    box = big.getbbox()
    g = big.crop(box)
    s = target_h / g.size[1]
    if max_w and g.size[0] * s > max_w: s = max_w / g.size[0]
    g = g.resize((max(1, round(g.size[0] * s)), max(1, round(g.size[1] * s))), Image.LANCZOS)
    m = Image.new('L', cell, 0)
    m.paste(g, ((cell[0] - g.size[0]) // 2, (cell[1] - g.size[1]) // 2))
    return np.asarray(m, dtype=np.float32) / 255

def dilate(m, w):
    d = blur(m, w / 1.5)
    return np.clip((d - 0.04) / 0.06, 0, 1)

def gradient(m, stops):
    ys = np.where(m.max(axis=1) > 0.5)[0]
    y0, y1 = (ys[0], ys[-1]) if len(ys) else (0, m.shape[0] - 1)
    t = np.clip((np.arange(m.shape[0]) - y0) / max(1, y1 - y0), 0, 1)
    pos = [p for p, _ in stops]
    out = np.zeros((m.shape[0], 1, 3), dtype=np.float32)
    for c in range(3):
        out[:, 0, c] = np.interp(t, pos, [col[c] / 255 for _, col in stops])
    return np.repeat(out, m.shape[1], axis=1)

def over(dst, col, a):
    """dst RGBA float (premultiplied not used), col RGB, a alpha map."""
    a = a[..., None]
    da = dst[..., 3:4]
    oa = a + da * (1 - a)
    rgb = np.where(oa > 1e-6, (col * a + dst[..., :3] * da * (1 - a)) / np.maximum(oa, 1e-6), 0)
    return np.concatenate([rgb, oa], axis=2)

def shade(m, stops, bevel_r=7, hi=0.9, sh=0.6, outline=9, ocol=(40, 18, 0), shadow=10,
          rim=0, rimcol=(255, 240, 170), base=None):
    """Gradient face + bevel lit from the top left + dark outline + shadow."""
    H, W = m.shape
    img = base if base is not None else np.zeros((H, W, 4), dtype=np.float32)
    om = dilate(m, outline) if outline else m
    if shadow:
        s = np.roll(np.roll(blur(om, shadow), shadow // 2, axis=0), shadow // 3, axis=1)
        s[:shadow, :] = 0; s[:, :shadow] = 0      # np.roll wraps around: nothing comes back from the top
        img = over(img, np.zeros(3, dtype=np.float32), s * 0.75)
    if outline:
        img = over(img, np.array(ocol, dtype=np.float32) / 255, om)
    face = gradient(m, stops)
    if bevel_r:
        h = blur(m, bevel_r)
        gy, gx = np.gradient(h)
        s = np.clip((gx * 0.6 + gy) * bevel_r * 1.6, -1, 1)[..., None]
        face = face + np.maximum(s, 0) * (1 - face) * hi - np.maximum(-s, 0) * face * sh
    if rim:
        inner = np.clip(m - np.clip((blur(m, rim) - 0.75) / 0.2, 0, 1), 0, 1)[..., None]
        face = face + inner * (np.array(rimcol, dtype=np.float32) / 255 - face) * 0.55
    return over(img, np.clip(face, 0, 1), m)

def sword_mask(angle, size=CELL):
    S = 2
    im = Image.new('L', (size * S, size * S), 0)
    d = ImageDraw.Draw(im)
    cx = size * S // 2
    def P(pts): d.polygon([(cx + x * S, y * S) for x, y in pts], fill=255)
    P([(0, 40), (15, 78), (13, 330), (-13, 330), (-15, 78)])          # blade
    P([(-62, 326), (-70, 340), (-58, 356), (58, 356), (70, 340), (62, 326)])  # guard
    P([(-9, 356), (9, 356), (8, 430), (-8, 430)])                      # grip
    d.ellipse([cx - 19 * S, 424 * S, cx + 19 * S, 462 * S], fill=255)  # pommel
    im = im.rotate(angle, resample=Image.BICUBIC, center=(cx, 256 * S))
    return np.asarray(im.resize((size, size), Image.LANCZOS), dtype=np.float32) / 255

S = 512; C = S / 2
y, x = np.mgrid[0:S, 0:S].astype(np.float32)
dist = np.hypot(x - C + 0.5, y - C + 0.5)
ang = (np.degrees(np.arctan2(x - C + 0.5, -(y - C + 0.5))) + 360) % 360   # 0 at the top, clockwise
aa = lambda v: np.clip(v, 0, 1).astype(np.float32)
col = lambda c: np.array(c, dtype=np.float32) / 255

R_OUT, R_IN = 234.0, 200.0
ring = aa(R_OUT - dist + 0.5) * aa(dist - R_IN + 0.5)
thin = aa(187 - dist + 0.5) * aa(dist - 180 + 0.5)
notch = aa(1 - np.abs(((ang / 15.0) % 1) - 0.5) * 9) * aa(229 - dist) * aa(dist - 205)
DARK = [(0, (96, 78, 50)), (0.45, (64, 48, 26)), (1, (34, 22, 10))]

def bleed(img, rounds=(2, 4, 8, 16, 32)):
    """Transparent pixels take the colour of their opaque neighbours (no dark fringe when the client filters)."""
    a = img[..., 3]
    rgb = img[..., :3].copy()
    known = (a > 0.02).astype(np.float32)
    for r in rounds:
        w = blur(known, r)
        for c in range(3):
            b = blur(rgb[..., c] * known, r)
            rgb[..., c] = np.where(known > 0.5, rgb[..., c], np.where(w > 0.004, b / np.maximum(w, 0.004), rgb[..., c]))
        known = np.maximum(known, (w > 0.004).astype(np.float32))
    out = img.copy(); out[..., :3] = np.clip(rgb, 0, 1)
    return out

def save(img, name):
    # further than 3 px from the drawing, no colour: RLE packs it, the filtering never reads it
    near = blur((img[..., 3] > 0).astype(np.float32), 2) > 0.002
    img = img.copy(); img[..., :3] = np.where(near[..., None], img[..., :3], 0)
    im = Image.fromarray((np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA')
    im.save(DEST + '/' + name + '.tga', compression='tga_rle')
    half(np.asarray(im, dtype=np.float32) / 255).save(DEST + '/' + name + 'Small.tga', compression='tga_rle')
    return im

def half(img):
    """Each pixel is the mean of 2 x 2, weighted by their opacity (where all are transparent: of those that have a colour)."""
    h, w = img.shape[:2]
    mean = lambda v: v.reshape(h // 2, 2, w // 2, 2, -1).mean(axis=(1, 3))
    rgb, a = img[..., :3], img[..., 3:4]
    alpha, has = mean(a), (rgb.max(axis=2, keepdims=True) > 0).astype(np.float32)
    rgb = np.where(alpha > 1e-3, mean(rgb * a) / np.maximum(alpha, 1e-3), mean(rgb * has) / np.maximum(mean(has), 1e-6))
    return Image.fromarray((np.clip(np.concatenate([rgb, alpha], axis=2), 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA')

# ---- the medallion: shadow, dark edge, field, dark ring, thin gold ring
base = np.zeros((S, S, 4), dtype=np.float32)
edge = aa(239 - dist + 0.5)
sh = np.roll(blur(edge, 5), 4, axis=0)
base = over(base, np.zeros(3, dtype=np.float32), sh * 0.7)
base = over(base, col((26, 12, 2)), edge)
t = np.clip(dist / 200, 0, 1)[..., None]
field = col((104, 36, 22)) * (1 - t) + col((36, 10, 8)) * t
base = over(base, field, aa(200 - dist + 0.5))
base = shade(ring, DARK, bevel_r=7, hi=0.35, sh=0.6, outline=0, shadow=0, base=base)
base = over(base, col((14, 8, 2)), notch * 0.85)
base = shade(thin, GOLD, bevel_r=3, outline=0, shadow=0, base=base)
save(bleed(base), 'PullMedallion')

# ---- the gold ring, cut into 60 sectors (each a little wider than its 6 degrees, so that no line shows)
lit = np.zeros((S, S, 4), dtype=np.float32)
lit = shade(ring, GOLD, bevel_r=7, outline=0, shadow=0, base=lit)
lit = over(lit, col((92, 44, 0)), notch * 0.85 * ring)
lit = bleed(lit)
N = 60; SECTOR = 64; RM = (R_OUT + R_IN) / 2
atlas = np.zeros((S, S, 4), dtype=np.float32)
pos = []
for i in range(N):
    a0, a1 = i * 360.0 / N, (i + 1) * 360.0 / N
    mid = (a0 + a1) / 2; reach = (a1 - a0) / 2 + 0.75
    da = np.abs(((ang - mid + 180) % 360) - 180)
    m = aa((reach - da) * dist * math.pi / 180 + 0.5) * ring
    cx = C + RM * math.sin(math.radians(mid)); cy = C - RM * math.cos(math.radians(mid))
    x0 = int(round(cx)) - SECTOR // 2; y0 = int(round(cy)) - SECTOR // 2
    ys, xs = np.where(m > 0.003)
    assert xs.min() >= x0 + 2 and xs.max() <= x0 + SECTOR - 3 and ys.min() >= y0 + 2 and ys.max() <= y0 + SECTOR - 3, (i, xs.min() - x0, xs.max() - x0, ys.min() - y0, ys.max() - y0)
    cell = lit[y0:y0 + SECTOR, x0:x0 + SECTOR].copy()
    cell[..., 3] = m[y0:y0 + SECTOR, x0:x0 + SECTOR]
    ax, ay = (i % 8) * SECTOR, (i // 8) * SECTOR
    atlas[ay:ay + SECTOR, ax:ax + SECTOR] = cell
    pos.append((x0, y0))
save(atlas, 'PullMedallionRing')
print(
    'local RING = {\n' + '\n'.join('\t' + ' '.join('%d,%d,' % p for p in pos[r:r + 10]) for r in range(0, N, 10)) + '\n}\n')

# ---- digits, swords and glow
D = 256
sheets = [np.zeros((512, 512, 4), dtype=np.float32) for _ in range(2)]
f = ImageFont.truetype(FONT, 400)
def put(img, idx):
    sx, sy = (idx % 2) * D, (idx % 4 // 2) * D
    sheets[idx // 4][sy:sy + D, sx:sx + D] = img
for idx, d in enumerate('54321'):
    m = text_mask(d, f, cell=(D, D), target_h=214)
    put(bleed(shade(m, GOLD, bevel_r=7, outline=8, ocol=(34, 14, 0), shadow=6, rim=4), rounds=(2, 4, 8)), idx)
sw = np.zeros((D, D, 4), dtype=np.float32)
both = Image.fromarray((np.maximum(sword_mask(42), sword_mask(-42)) * 255).astype(np.uint8))
bx = both.getbbox(); side = max(bx[2] - bx[0], bx[3] - bx[1])
bcx, bcy = (bx[0] + bx[2]) // 2, (bx[1] + bx[3]) // 2
box = (bcx - side // 2, bcy - side // 2, bcx - side // 2 + side, bcy - side // 2 + side)
for a in (42, -42):
    big = Image.fromarray((sword_mask(a) * 255).astype(np.uint8)).crop(box).resize((226, 226), Image.LANCZOS)
    c = Image.new('L', (D, D), 0); c.paste(big, (15, 13))
    sw = shade(np.asarray(c, dtype=np.float32) / 255, [(0, (255, 255, 244)), (0.5, (232, 226, 210)), (1, (150, 140, 120))],
               bevel_r=3, outline=5, ocol=(20, 12, 6), shadow=5, base=sw)
put(bleed(sw, rounds=(2, 4, 8)), 5)
yy, xx = np.mgrid[0:D, 0:D].astype(np.float32)
dd = np.hypot(xx - D / 2 + 0.5, yy - D / 2 + 0.5)
g = 0.95 * np.exp(-((dd - 87) / 15.0) ** 2) + 0.22 * np.exp(-(dd / 70.0) ** 2)
g *= np.clip((D / 2 - dd) / 16.0, 0, 1)
glow = np.zeros((D, D, 4), dtype=np.float32); glow[..., :3] = col((255, 208, 120)); glow[..., 3] = np.clip(g, 0, 1)
put(glow, 6)
# the whole gold ring, small: only for the fade at the end (the sectors overlap, they would show
# their joints when they turn transparent)
small = Image.fromarray((np.clip(lit, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA').resize((D, D), Image.LANCZOS)
put(np.asarray(small, dtype=np.float32) / 255, 7)
for i, sheet in enumerate(sheets):
    save(sheet, 'PullMedallionDigits%d' % (i + 1))
