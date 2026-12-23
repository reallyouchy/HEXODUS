"""Great paintings, painted again stroke by stroke for the museum. Writes art/works/<slug>.webp in the shape of the original.
python3 tools/paint.py <folder of studies> [name ...]
A study tells the painter where colours and edges lie. Everything seen on the canvas is laid down here: a toned ground, broad washes, then
ever finer strokes that follow the forms, each with the thickness of its paint. Four pictures are composed from nothing: zhang(), hokusai(), klimt(), kahlo()."""
import sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage
Image.MAX_IMAGE_PIXELS = None
SRGB = lambda im: np.asarray(im.convert('RGB'), np.float32) / 255
def brush(kind, L, w, rng):
    """One loaded brush: how much paint each point of the stroke leaves, and how high it stands."""
    n, m = max(4, int(L)), max(3, int(w)); u = np.linspace(-1, 1, n)[None]; v = np.linspace(-1, 1, m)[:, None]
    hair = ndimage.gaussian_filter1d(rng.random((m, 1)), .6, axis=0); hair = (hair - hair.min()) / (np.ptp(hair) + 1e-6); dry = 1 - np.clip((u * .5 + .5 - .55) * 1.8, 0, 1) * (hair < .55)
    a = np.clip((1 - np.abs(v) ** 4) * 1.6, 0, 1) * np.clip((1 - np.abs(u) ** 6) * 1.5, 0, 1) * (.55 + .45 * dry); return a, a * (.35 + .65 * hair)
class Brushes:
    """A jar of cut brushes for one width: a few lengths and hairs, each ready at every angle."""
    def __init__(s, w, long_, rng):
        s.set = []
        for v in range(5):
            a, h = brush('oil', w * long_ * rng.uniform(.7, 1.25), w * rng.uniform(.85, 1.15), rng); s.set.append([(np.clip(ndimage.rotate(a, -d, order=1), 0, 1).astype(np.float32)[..., None], np.clip(ndimage.rotate(h, -d, order=1), 0, 1).astype(np.float32)) for d in range(0, 360, 10)])
    def lay(s, canvas, relief, x, y, ang, col, pick):
        A, H = s.set[pick][int(round(np.degrees(ang) / 10)) % 36]; m, n = H.shape; y0, x0 = int(y - m / 2), int(x - n / 2); Y, X = relief.shape; a0, b0, a1, b1 = max(0, y0), max(0, x0), min(Y, y0 + m), min(X, x0 + n)
        if a1 <= a0 or b1 <= b0: return
        w = (slice(a0 - y0, a1 - y0), slice(b0 - x0, b1 - x0)); A = A[w] * .92; c = canvas[a0:a1, b0:b1]; c += (col - c) * A; q = relief[a0:a1, b0:b1]; q += H[w] * .65 - q * A[..., 0] * .7
STYLE = {   # ground, brush widths, how long a stroke is for its width, liveliness of colour, thickness of paint
 'oil': ((.36, .27, .19), (44, 22, 11, 6, 3.4), 3.2, .035, .16), 'thick': ((.5, .44, .3), (30, 16, 9, 6), 4.2, .07, .5), 'light': ((.62, .6, .58), (32, 17, 9, 5.5), 3., .06, .36),
 'tempera': ((.7, .64, .5), (36, 18, 8, 4.4, 2.7), 4., .02, .05), 'fresco': ((.72, .67, .58), (40, 20, 9, 5, 3), 3., .03, .07), 'silk': ((.62, .5, .33), (26, 12, 6, 3.4, 2.3), 4., .015, .02)}
def paint(study, size, style, seed=1):
    ground, widths, long_, lively, thick = STYLE[style]; rng = np.random.default_rng(seed); W, H = size; ref = SRGB(study.resize(size, Image.LANCZOS)); Z = (W * H / 1e6) ** .5
    canvas = np.ones((H, W, 3), np.float32) * np.array(ground, np.float32) * (1 + .1 * ndimage.gaussian_filter(rng.standard_normal((H, W, 1)), (6, 6, 0)) * 6); relief = np.zeros((H, W), np.float32)
    for k, w in enumerate(widths):
        w = w * Z; soft = np.stack([ndimage.gaussian_filter(ref[..., i], w * .3) for i in range(3)], -1); g = soft.mean(-1); gx, gy = ndimage.sobel(g, 1), ndimage.sobel(g, 0); s_ = w * .8 + 1
        jxx, jyy, jxy = [ndimage.gaussian_filter(q, s_) for q in (gx * gx, gy * gy, gx * gy)]; ang = .5 * np.arctan2(2 * jxy, jxx - jyy) + np.pi / 2                         # strokes run along the forms
        step = w * .62; ys, xs = np.mgrid[step / 2:H:step, step / 2:W:step]; P = np.stack([xs.ravel(), ys.ravel()], 1) + rng.uniform(-.45, .45, (xs.size, 2)) * step; rng.shuffle(P); P = np.clip(P, 0, [W - 1, H - 1]); todo = np.abs(canvas - soft).sum(-1); todo = ndimage.uniform_filter(todo, max(3, int(w)))
        jar = Brushes(w, long_, rng); gate = (.0, .05, .07, .075, .08)[min(k, 4)]
        for x, y in P:
            i, j = int(y), int(x)
            if k and todo[i, j] < gate: continue
            c = soft[i, j] * (1 + rng.normal(0, lively)) + rng.normal(0, lively * .5, 3); jar.lay(canvas, relief, x, y, ang[i, j] + rng.normal(0, .12), np.clip(c, 0, 1).astype(np.float32), rng.integers(0, 5))
    weave = .5 + .25 * np.sin(np.arange(W) * 2.1)[None] + .25 * np.sin(np.arange(H) * 2.1)[:, None]; r = ndimage.gaussian_filter(relief, .5) + weave * .05; light = ndimage.sobel(r, 1) * .7 + ndimage.sobel(r, 0) * .7; out = canvas * (1 + thick * np.clip(light, -.9, .9) * .5)[..., None]
    return Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8))

# ---- composed without a study
def ground(w, h, c, seed, grain=.05, streak=0):
    r = np.random.default_rng(seed); n = ndimage.gaussian_filter(r.standard_normal((h, w)), (1.2, 1.2 + streak)) * (2 + streak * .6) + ndimage.gaussian_filter(r.standard_normal((h, w)), 40) * 40; return Image.fromarray(np.clip(np.array(c, float)[None, None] * (1 + grain * n[..., None]), 0, 255).astype(np.uint8))
def soft(im, mask, col): im.paste(Image.new('RGB', im.size, col), (0, 0), mask); return im
def wash(w, h, f): return Image.fromarray(np.clip(f(*np.meshgrid(np.linspace(0, 1, w), np.linspace(0, 1, h))) * 255, 0, 255).astype(np.uint8))
def curve(p, n=16):
    p = np.array(p, float); o = []
    for i in range(len(p) - 1):
        a, b, c, e = p[max(0, i - 1)], p[i], p[i + 1], p[min(len(p) - 1, i + 2)]
        for t in np.linspace(0, 1, n, endpoint=False): o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3))
    return [tuple(q) for q in o] + [tuple(p[-1])]
def hokusai():
    """Fine Wind, Clear Morning: the red mountain, the blue wind, the tide of trees."""
    W, H = 1140, 780; r = np.random.default_rng(3); im = ground(W, H, (228, 214, 180), 5, .03); soft(im, wash(W, H, lambda x, y: np.clip(1 - y * 9, 0, 1) * .95), (20, 58, 112)); soft(im, wash(W, H, lambda x, y: np.clip(.92 - y * 1.05, 0, 1) * .8), (62, 116, 160)); d = ImageDraw.Draw(im)
    for _ in range(46):                                                                     # mackerel clouds in long torn bands
        y = r.uniform(70, 470); x = r.uniform(-60, 900 if y < 250 else 560); L = r.uniform(120, 420); top = [(x + L * t, y + r.uniform(-7, 5) - 13 * np.sin(np.pi * t)) for t in np.linspace(0, 1, 14)]; bot = [(x + L * t, y + 9 * np.sin(np.pi * t) + r.uniform(-3, 5)) for t in np.linspace(1, 0, 14)]; d.polygon(curve(top + bot, 5), fill=(236, 229, 208))
    ridge = [(-10, 712), (120, 664), (280, 590), (430, 486), (560, 372), (664, 254), (724, 176), (748, 158), (770, 164), (790, 156), (812, 172), (866, 246), (950, 360), (1040, 452), (1150, 530)]; line = curve(ridge); m = Image.new('L', (W, H)); ImageDraw.Draw(m).polygon(line + [(W, H), (0, H)], fill=255); a = np.asarray(m) / 255.
    body = ground(W, H, (178, 78, 46), 9, .05, 5); soft(body, wash(W, H, lambda x, y: np.clip(1.15 - (y - .2) * 5.2, 0, 1) * .92), (70, 38, 34)); soft(body, wash(W, H, lambda x, y: np.clip((y - .63) * 3.4, 0, 1)), (92, 118, 72)); im.paste(body, (0, 0), m); d = ImageDraw.Draw(im)
    for q, y0, L in ((742, 178, 92), (752, 172, 150), (764, 176, 118), (776, 172, 190), (788, 172, 130), (800, 180, 165), (812, 190, 90), (730, 196, 70), (824, 208, 100), (716, 214, 56)): s = (q - 768) * .75; d.polygon(curve([(q - 5, y0), (q + s * .3 - 4, y0 + L * .5), (q + s * .9, y0 + L), (q + s * .35 + 4, y0 + L * .5), (q + 5, y0)], 8), fill=(240, 234, 216))     # snow left in the gullies
    for _ in range(5200):                                                                   # the forest, a dab at a time
        x = r.uniform(0, W); base = np.interp(x, [p[0] for p in ridge], [p[1] for p in ridge]); lim = max(base + 26, 596 + 26 * np.sin(x * .012) + 20 * np.sin(x * .05)); y = lim + (H - lim) * r.random() ** .75; s = 3 + 5 * (y - lim) / (H - lim + 1)
        if y < H: d.polygon([(x - s, y + s), (x, y - s * 1.3), (x + s, y + s)], fill=tuple(int(v * r.uniform(.8, 1.2)) for v in ((38, 74, 62) if r.random() < .75 else (74, 104, 66))))
    d.line(line, fill=(60, 34, 34), width=4); d.rectangle([44, 52, 92, 226], outline=(70, 60, 52), width=2, fill=(226, 212, 180)); f = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 15)
    for x in (58, 78): [d.line([(x + r.uniform(-7, 0), y + r.uniform(-4, 4)), (x + r.uniform(0, 7), y + r.uniform(-4, 4))], fill=(50, 42, 38), width=2) for y in np.linspace(66, 214, 26 if x < 70 else 20) for _ in range(2)]
    return im
def zhang():
    """Along the River During the Qingming Festival: the whole five metres, fields to city gate, read from right to left."""
    Z = 2; W, H = 4096 * Z, 194 * Z; r = np.random.default_rng(1120); im = ground(W, H, (198, 170, 122), 9, .05, 4); d = ImageDraw.Draw(im); ink, pale, wash_ = (64, 46, 32), (118, 92, 62), (168, 142, 98); X = lambda t: W * (1 - t)
    def tree(x, y, h, willow):
        lean = r.uniform(-.25, .25); top = [(x, y), (x + lean * h * .5, y - h * .4), (x + lean * h * .3, y - h * .7)]; d.line(curve(top, 5), fill=ink, width=int(max(3, h * .07)))
        for _ in range(16):
            a = r.uniform(-1.4, 1.4); b = (x + lean * h * .3 + np.sin(a) * h * .4, y - h * .6 - np.cos(a) * h * .4); d.line([(x + lean * h * .3, y - h * .55), b], fill=ink, width=2)
            if willow: [d.line(curve([b, (b[0] + q * 5, b[1] + h * .2), (b[0] + q * 6, b[1] + h * r.uniform(.3, .55))], 4), fill=(96, 98, 58), width=1) for q in (-1, 0, 1)]
            else: [d.ellipse([b[0] + u - 3, b[1] + v - 2, b[0] + u + 3, b[1] + v + 2], fill=(84, 88, 56)) for u, v in r.normal(0, h * .08, (9, 2))]
    def person(x, y, h=17):
        c = ((190, 172, 138), (122, 96, 74), (150, 82, 58), (92, 100, 108), (214, 200, 168))[r.integers(0, 5)]; s_ = r.choice([-1, 1]); d.polygon([(x - h * .2, y - h * .72), (x + h * .2, y - h * .72), (x + h * .27, y - h * .2), (x - h * .27, y - h * .2)], fill=c, outline=ink); d.line([(x - 2, y - h * .2), (x - 3 * s_, y)], fill=ink, width=2); d.line([(x + 2, y - h * .2), (x + 4 * s_, y)], fill=ink, width=2); d.ellipse([x - h * .13, y - h, x + h * .13, y - h * .72], fill=(206, 164, 122), outline=ink); d.line([(x - h * .13, y - h * .96), (x + h * .13, y - h * .96)], fill=ink, width=3)
        if r.random() < .15: d.line([(x - h * .7, y - h * .66), (x + h * .7, y - h * .66)], fill=ink, width=2); [d.ellipse([x + q * h * .7 - 4, y - h * .5, x + q * h * .7 + 4, y - h * .2], outline=ink) for q in (-1, 1)]
    def house(x, y, w, h, tile=True, storeys=1):
        for k in range(storeys):
            yy = y - k * h * .95; d.rectangle([x, yy - h * .55, x + w, yy], fill=(206, 184, 142), outline=ink); [d.line([(q, yy - h * .55), (q, yy)], fill=ink, width=2) for q in np.linspace(x, x + w, max(3, int(w / 22)))]; roof = [(x - 13, yy - h * .5), (x + 10, yy - h), (x + w - 10, yy - h), (x + w + 13, yy - h * .5)]; d.polygon(roof, fill=(122, 112, 98) if tile else (170, 140, 92), outline=ink); [d.line([(x + 10 + (w - 20) * t, yy - h), (x - 13 + (w + 26) * t, yy - h * .5)], fill=(88, 78, 66) if tile else (134, 106, 66), width=1) for t in np.linspace(0, 1, int(w / 6))]; d.line([(x + 8, yy - h), (x + w - 8, yy - h)], fill=ink, width=4)
    def boat(x, y, L, sail=False):
        d.polygon(curve([(x, y - 14), (x + L * .2, y + 4), (x + L * .8, y + 4), (x + L, y - 18), (x + L * .8, y - 9), (x + L * .2, y - 8), (x, y - 14)], 6), fill=(142, 108, 70), outline=ink); q = [(x + L * .25, y - 9), (x + L * .27, y - 32), (x + L * .74, y - 32), (x + L * .77, y - 9)]; d.polygon(q, fill=(180, 152, 104), outline=ink); [d.line([(x + L * t, y - 32), (x + L * t, y - 9)], fill=pale, width=1) for t in np.linspace(.29, .73, 12)]; [person(x + L * t, y - 5, 15) for t in (.1, .87)]
        if sail: d.line([(x + L * .5, y - 32), (x + L * .5, y - 170)], fill=ink, width=4); [d.line([(x + L * .5, y - 168), (x + L * t, y - 12)], fill=pale, width=1) for t in (.05, .95)]
    for t in np.linspace(0, 1, 60): x = X(t); y = r.uniform(24, 60); d.line(curve([(x - 90, y + 20), (x - 30, y), (x + 50, y + 10), (x + 110, y + 24)], 6), fill=wash_, width=3)
    riv = lambda t: np.interp(t, [0, .16, .24, .4, .47, .56, .64, .7, 1], [470, 410, 300, 236, 226, 250, 330, 470, 480]); bank = [(X(t), riv(t)) for t in np.linspace(.12, .7, 70)]; d.polygon(bank + [(X(.7), H), (X(.12), H)], fill=(182, 160, 118)); d.line(bank, fill=ink, width=3)
    for _ in range(1500):
        t = r.uniform(.15, .68); y = riv(t) + 8 + (H - riv(t)) * r.random(); L = r.uniform(14, 60)
        if y < H: d.line(curve([(X(t), y), (X(t) + L * .5, y - 3), (X(t) + L, y)], 4), fill=(150, 128, 90), width=1)
    for t in np.r_[np.linspace(.01, .2, 26), np.linspace(.2, .66, 24), np.linspace(.67, .99, 20)]: y = min(riv(t) - 12, r.uniform(150, 330)) if t < .7 else r.uniform(120, 190); tree(X(t), y, r.uniform(80, 150), r.random() < .6)
    for t in (.05, .09, .13, .17): house(X(t), r.uniform(190, 260), r.uniform(80, 130), 62, False)
    for _ in range(9): x, y = X(r.uniform(.02, .11)), r.uniform(290, 370); [d.line([(x, y + i * 7), (x + 220, y + i * 7 - 12)], fill=wash_, width=2) for i in range(6)]
    for t in np.arange(.2, .66, .021): house(X(t) + r.uniform(-20, 20), min(riv(t) - 10, 232) - r.uniform(0, 26), r.uniform(88, 142), r.uniform(56, 72), r.random() < .7, 2 if r.random() < .22 else 1)
    for i, t in enumerate(np.linspace(.2, .67, 28)):
        if abs(t - .47) > .035 and riv(t) < H - 50: boat(X(t), r.uniform(min(riv(t) + 34, H - 22), H - 18), r.uniform(150, 250), i % 4 == 1)
    cx = X(.47); deck = lambda x: 196 - 78 * np.cos(np.clip((x - cx) / 330, -1, 1) * np.pi / 2) + 76                                          # the rainbow bridge, no pier in the water
    for off, w in ((62, 8), (46, 6), (0, 8)): d.line([(x, deck(x) + off) for x in np.linspace(cx - 330, cx + 330, 50)], fill=(120, 74, 48), width=w)
    d.polygon([(x, deck(x)) for x in np.linspace(cx - 330, cx + 330, 50)] + [(x, deck(x) + 40) for x in np.linspace(cx + 330, cx - 330, 50)], fill=(176, 128, 82), outline=ink); [d.line([(x, deck(x) + 40), (x + 14, deck(x + 14) + 62)], fill=ink, width=2) for x in np.linspace(cx - 320, cx + 300, 40)]; [d.line([(x, deck(x)), (x, deck(x) - 22)], fill=ink, width=2) for x in np.linspace(cx - 326, cx + 326, 44)]; d.line([(x, deck(x) - 22) for x in np.linspace(cx - 330, cx + 330, 50)], fill=ink, width=3)
    boat(cx - 130, 338, 270); d.line([(cx + 10, 304), (cx + 70, 262)], fill=ink, width=4)
    for _ in range(95): x = cx + r.uniform(-315, 315); person(x, deck(x) + r.uniform(0, 26), 19)
    gx = X(.765); d.polygon([(gx - 210, 356), (gx - 176, 196), (gx + 176, 196), (gx + 210, 356)], fill=(170, 146, 108), outline=ink); [d.line([(gx - 206 + k * .22 * 0, y), (gx + 206, y)], fill=pale, width=1) for k, y in enumerate(range(206, 356, 9))]; d.pieslice([gx - 46, 250, gx + 46, 356 + 106], 180, 360, fill=(70, 52, 38)); d.rectangle([gx - 46, 303, gx + 46, 356], fill=(70, 52, 38)); house(gx - 130, 196, 260, 104, True, 1); d.rectangle([gx - 150, 186, gx + 150, 198], outline=ink, width=2)          # the city gate
    for t in np.arange(.69, .99, .024):
        if abs(t - .765) > .035: house(X(t), r.uniform(188, 236), r.uniform(120, 180), r.uniform(66, 84), True, 2 if r.random() < .4 else 1)
    for t in np.arange(.7, .99, .034):
        if abs(t - .765) > .035: house(X(t), r.uniform(362, 384), r.uniform(110, 160), 58, r.random() < .7)
    d.line([(X(.8), 180), (X(.8), 84)], fill=ink, width=3); d.polygon([(X(.8), 84), (X(.8) + 46, 88), (X(.8) + 44, 122), (X(.8), 118)], fill=(150, 82, 58), outline=ink)
    for _ in range(620):
        t = r.choice([r.uniform(.02, .2), r.uniform(.2, .66), r.uniform(.68, .99), r.uniform(.68, .99)]); y = r.uniform(250, 380) if t < .15 else riv(t) - r.uniform(2, 14) if t < .67 else r.uniform(246, 322); person(X(t), y, 18)
    for t in (.03, .075, .72, .83, .88, .94):                                                      # camels, oxcarts and a string of donkeys
        for i in range(3): x, y = X(t) + i * 44, 300; d.ellipse([x, y - 24, x + 30, y - 8], fill=(136, 102, 68), outline=ink); d.line(curve([(x + 2, y - 18), (x - 9, y - 22), (x - 10, y - 34)], 4), fill=ink, width=5); [d.line([(x + q, y - 10), (x + q, y + 4)], fill=ink, width=3) for q in (5, 10, 21, 26)]; d.ellipse([x + 8, y - 32, x + 22, y - 18], fill=(150, 116, 78), outline=ink)
    for x0, c in ((60, 34), (150, 24), (W - 90, 30)): d.rectangle([x0, 40, x0 + c, 40 + c], outline=(178, 48, 38), width=4); d.line([(x0 + 6, 50), (x0 + c - 6, 50)], fill=(178, 48, 38), width=3); d.line([(x0 + c / 2, 46), (x0 + c / 2, 36 + c)], fill=(178, 48, 38), width=3)
    return im.resize((W // Z, H // Z), Image.LANCZOS)
def klimt():
    """The Kiss: two lovers in one cloak of gold on the edge of a meadow."""
    N = 1000; r = np.random.default_rng(8); im = ground(N, N, (146, 112, 50), 4, .12); d = ImageDraw.Draw(im)
    for _ in range(9000): x, y, s = r.uniform(0, N), r.uniform(0, N), r.uniform(.6, 2.6); d.ellipse([x - s, y - s, x + s, y + s], fill=tuple(int(v) for v in np.array([226, 180, 84]) * r.uniform(.6, 1.12)))
    G = (222, 172, 62)
    halo = curve([(420, 60), (560, 40), (690, 110), (740, 300), (760, 560), (740, 820), (650, 900), (470, 900), (330, 840), (280, 640), (300, 380), (340, 160), (420, 60)]); d.polygon(halo, fill=(206, 158, 60)); [d.arc([x - s, y - s, x + s, y + s], 0, 330, fill=(150, 104, 34), width=2) for x, y, s in ((r.uniform(330, 730), r.uniform(80, 860), r.uniform(6, 16)) for _ in range(150))]
    him = curve([(500, 168), (598, 150), (668, 215), (716, 400), (728, 640), (700, 838), (600, 868), (520, 800), (500, 560), (430, 420), (420, 280), (500, 168)]); her = curve([(420, 330), (365, 420), (318, 560), (322, 720), (380, 835), (470, 872), (560, 850), (540, 640), (510, 470), (470, 360), (420, 330)])
    d.polygon(him, fill=G); m = Image.new('L', (N, N)); ImageDraw.Draw(m).polygon(him, fill=255); a = np.asarray(m)
    for _ in range(420):                                                                    # his cloak: upright blocks of black, white and grey
        x, y = int(r.uniform(420, 730)), int(r.uniform(180, 860)); w, h = int(r.choice([12, 16, 22])), int(r.choice([22, 34, 48, 62]))
        if y + h < N and a[y, x] and a[y + h, min(N - 1, x + w)] and a[y + h, x] and a[y, x + w]: d.rectangle([x, y, x + w, y + h], fill=((26, 22, 20), (236, 228, 208), (150, 146, 138), (196, 146, 48), (232, 190, 88), (92, 78, 54))[r.integers(0, 6)], outline=(170, 120, 40))
    d.polygon(her, fill=(224, 180, 78)); m = Image.new('L', (N, N)); ImageDraw.Draw(m).polygon(her, fill=255); b = np.asarray(m)
    for _ in range(170):                                                                    # her dress: round flowers and running lines
        x, y, s = int(r.uniform(320, 560)), int(r.uniform(440, 860)), r.uniform(9, 24)
        if b[y, x]:
            c = ((196, 60, 52), (66, 88, 158), (232, 150, 150), (110, 60, 128), (236, 226, 196), (60, 130, 96))[r.integers(0, 6)]; d.ellipse([x - s, y - s, x + s, y + s], fill=c, outline=(240, 206, 110), width=2)
            for q in range(6): t = q * np.pi / 3; d.ellipse([x + s * .55 * np.cos(t) - 3, y + s * .55 * np.sin(t) - 3, x + s * .55 * np.cos(t) + 3, y + s * .55 * np.sin(t) + 3], fill=(246, 230, 180))
            d.ellipse([x - 4, y - 4, x + 4, y + 4], fill=(40, 30, 40))
    for i in range(9): d.line(curve([(436 + i * 7, 400 + i * 14), (420 + i * 14, 560), (440 + i * 14, 800 - i * 6)]), fill=(178, 120, 40), width=2)
    sk, sh, ln = (238, 210, 180), (214, 168, 140), (120, 74, 56)
    def flesh(p, c=sk, o=ln, w=2): q = curve(p); d.polygon(q, fill=c); d.line(q, fill=o, width=w)
    flesh([(520, 330), (480, 352), (452, 402), (470, 440), (520, 420), (556, 372), (520, 330)])                                                                            # her shoulder
    flesh([(420, 262), (430, 226), (466, 208), (502, 222), (512, 262), (494, 300), (456, 312), (428, 296), (420, 262)]); d.line(curve([(440, 262), (451, 267), (463, 262)]), fill=(70, 40, 34), width=3); d.line(curve([(478, 256), (488, 260), (498, 254)]), fill=(70, 40, 34), width=3); d.line(curve([(438, 249), (451, 244), (464, 249)]), fill=(96, 58, 40), width=2); d.line(curve([(470, 262), (474, 280), (468, 284)]), fill=ln, width=2); d.ellipse([460, 291, 480, 299], fill=(196, 74, 70)); d.ellipse([430, 272, 452, 288], fill=(240, 184, 160))       # her upturned face, eyes closed
    d.polygon(curve([(410, 280), (402, 224), (440, 182), (500, 184), (520, 212), (488, 212), (452, 210), (428, 236), (424, 288), (410, 280)]), fill=(128, 60, 30))
    for _ in range(26): t = r.uniform(0, 1); x, y = 408 + 104 * t + r.uniform(-6, 6), 238 - 52 * np.sin(np.pi * (t * .8 + .12)) + r.uniform(-8, 8); c = ((120, 150, 220), (244, 236, 220), (236, 190, 90))[r.integers(0, 3)]; [d.ellipse([x + 4 * np.cos(q) - 3, y + 4 * np.sin(q) - 3, x + 4 * np.cos(q) + 3, y + 4 * np.sin(q) + 3], fill=c) for q in np.arange(5) * 1.257]; d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(60, 40, 30))
    flesh([(500, 214), (520, 176), (566, 170), (590, 206), (570, 254), (530, 268), (506, 250), (500, 214)], (206, 158, 122)); d.polygon(curve([(506, 196), (516, 150), (566, 132), (612, 164), (618, 226), (588, 268), (580, 226), (560, 192), (530, 186), (506, 196)]), fill=(40, 28, 24)); d.line(curve([(506, 226), (498, 238), (508, 244)]), fill=ln, width=2)      # his bowed head
    for i in range(16): t = i / 15; x, y = 512 + 98 * t, 178 - 40 * np.sin(np.pi * t); d.polygon([(x - 7, y + 7), (x, y - 11), (x + 7, y + 7)], fill=(74, 116, 66))                                             # ivy
    flesh([(588, 262), (556, 250), (506, 268), (484, 300), (500, 312), (540, 296), (584, 300), (588, 262)], (208, 162, 128)); [d.line(curve([(498 + i * 11, 304 - i * 5), (512 + i * 11, 288 - i * 4), (530 + i * 9, 278 - i * 2)]), fill=ln, width=2) for i in range(4)]          # his hands about her cheek
    flesh([(560, 330), (600, 286), (640, 262), (660, 276), (636, 306), (596, 350), (560, 330)]); [d.line([(634 + i * 6, 268 + i * 8), (656 + i * 4, 262 + i * 9)], fill=ln, width=2) for i in range(4)]
    edge = curve([(0, 812), (160, 790), (330, 806), (520, 838), (680, 858), (760, 900), (780, 1000)]); d.polygon(edge + [(0, 1000)], fill=(70, 96, 48))
    ex, ey = np.array(edge).T
    for _ in range(5200):
        x = r.uniform(0, 780); y0 = np.interp(x, ex[:97], ey[:97]); y = y0 + (N - y0) * r.random()
        if x > 760: continue
        c = ((60, 104, 50), (96, 134, 58), (44, 80, 48), (232, 196, 84), (120, 92, 170), (226, 224, 214), (88, 118, 196), (214, 96, 90))[r.choice(8, p=[.24, .22, .2, .1, .08, .06, .06, .04])]; s = r.uniform(3, 7); d.ellipse([x - s, y - s, x + s, y + s], fill=c); d.point((x, y), fill=(250, 230, 140))
    flesh([(560, 846), (610, 850), (652, 868), (690, 902), (676, 912), (630, 890), (570, 874), (560, 846)]); flesh([(520, 856), (566, 868), (600, 892), (618, 922), (600, 926), (560, 898), (516, 880), (520, 856)])                # her feet at the brink
    for x in range(700, 780, 9): d.line([(x - 40, 872), (x - 30, 980 + r.uniform(-60, 10))], fill=(222, 172, 62), width=3)
    return im
def kahlo():
    """After The Two Fridas, which is still in copyright: our own figures, two women holding hands, their hearts joined by one vein."""
    N = 1000; r = np.random.default_rng(5); im = ground(N, N, (108, 120, 138), 6, .1); d = ImageDraw.Draw(im)
    for _ in range(420): x, y, s = r.uniform(-60, N), r.uniform(-20, 720), r.uniform(50, 190); c = tuple(int(v * r.uniform(.72, 1.25)) for v in ((120, 134, 152) if r.random() < .6 else (70, 82, 102))); d.polygon(curve([(x, y), (x + s * .4, y - 16), (x + s, y + r.uniform(-14, 14)), (x + s * .5, y + 16), (x, y)], 8), fill=c)
    d.rectangle([0, 760, N, N], fill=(150, 112, 72)); [d.line([(0, 770 + i * 14), (N, 776 + i * 14 + r.uniform(-5, 5))], fill=(134, 98, 62), width=3) for i in range(17)]; d.rectangle([130, 640, 880, 700], fill=(98, 122, 78)); [d.line([(x, 640), (x + 6, 700)], fill=(74, 98, 60), width=3) for x in range(130, 880, 13)]
    sk, sh, ln = (198, 140, 104), (164, 106, 78), (96, 54, 40)
    def dress(p, c, o): q = curve(p); d.polygon(q, fill=c); d.line(q, fill=o, width=3)
    dress([(236, 356), (170, 420), (118, 640), (60, 930), (250, 980), (470, 940), (430, 660), (404, 430), (346, 356), (236, 356)], (236, 230, 216), (170, 160, 144)); [d.line(curve([(200 + i * 25, 600), (150 + i * 36, 780), (96 + i * 46, 946)]), fill=(204, 196, 180), width=3) for i in range(9)]; [d.ellipse([70 + i * 21, 905 + 22 * np.sin(i * .17 + .4) - 9, 88 + i * 21, 905 + 22 * np.sin(i * .17 + .4) + 9], fill=(196, 60, 60) if i % 3 == 0 else (210, 204, 190)) for i in range(18)]
    dress([(654, 356), (590, 430), (576, 660), (536, 940), (760, 980), (948, 930), (880, 640), (830, 420), (766, 356), (654, 356)], (130, 142, 82), (84, 92, 52)); dress([(652, 356), (596, 430), (606, 620), (834, 620), (828, 430), (770, 356), (652, 356)], (52, 96, 156), (32, 62, 104)); [d.rectangle([704, 370 + i * 24, 722, 386 + i * 24], fill=(232, 186, 74)) for i in range(10)]; d.rectangle([600, 596, 838, 616], fill=(232, 186, 74)); [d.line(curve([(620 + i * 25, 630), (600 + i * 34, 790), (570 + i * 44, 946)]), fill=(104, 114, 62), width=3) for i in range(9)]
    d.rectangle([250, 330, 332, 392], fill=(236, 230, 216)); [d.line([(250 + i * 9, 332), (250 + i * 9, 392)], fill=(200, 190, 172), width=2) for i in range(10)]
    def head(x, y, turn, bloom):
        d.polygon(curve([(x - 26, y + 60), (x - 30, y + 122), (x + 30, y + 122), (x + 26, y + 60)]), fill=sh); d.polygon(curve([(x - 58, y - 8), (x - 54, y - 70), (x, y - 96), (x + 54, y - 70), (x + 58, y - 8), (x + 44, y + 20), (x - 44, y + 20), (x - 58, y - 8)]), fill=(28, 20, 22)); [d.ellipse([x + q * 34 - 26, y - 112, x + q * 34 + 26, y - 66], fill=(28, 20, 22)) for q in (-1, 0, 1)]
        q = curve([(x - 47, y - 14), (x - 40, y - 58), (x, y - 66), (x + 40, y - 58), (x + 47, y - 14), (x + 38, y + 38), (x + 12, y + 72), (x - 12, y + 72), (x - 38, y + 38), (x - 47, y - 14)]); d.polygon(q, fill=sk); d.line(q, fill=ln, width=2); d.polygon(curve([(x - turn * 46, y - 20), (x - turn * 28, y + 20), (x - turn * 14, y + 66), (x - turn * 40, y + 34), (x - turn * 46, y - 20)]), fill=sh)
        d.line(curve([(x - 36, y - 26), (x - 20, y - 35), (x - 3, y - 27), (x + 3, y - 27), (x + 20, y - 35), (x + 36, y - 26)]), fill=(26, 18, 18), width=6)
        for e in (-1, 1): d.ellipse([x + e * 19 - 11, y - 18, x + e * 19 + 11, y - 5], fill=(238, 230, 216), outline=(50, 30, 26)); d.ellipse([x + e * 19 - 6 + turn * 2, y - 18, x + e * 19 + 6 + turn * 2, y - 5], fill=(50, 28, 20)); d.arc([x + e * 19 - 13, y - 22, x + e * 19 + 13, y], 190, 350, fill=(26, 18, 18), width=3); d.ellipse([x + e * 48 - 5, y + 18, x + e * 48 + 5, y + 32], fill=bloom)
        d.line(curve([(x + turn * 2, y - 12), (x + turn * 8, y + 12), (x, y + 18)]), fill=ln, width=3); d.polygon(curve([(x - 16, y + 37), (x - 5, y + 32), (x, y + 34), (x + 5, y + 32), (x + 16, y + 37), (x, y + 45), (x - 16, y + 37)]), fill=(176, 50, 52)); d.line([(x - 15, y + 37), (x + 15, y + 37)], fill=(100, 24, 28), width=2); [d.point((x + r.uniform(-14, 14), y + r.uniform(25, 29)), fill=ln) for _ in range(20)]
        for i in range(5): a = -.9 + i * .45; fx, fy = x + 56 * np.sin(a), y - 34 - 62 * np.cos(a); [d.ellipse([fx + 8 * np.cos(k) - 8, fy + 8 * np.sin(k) - 8, fx + 8 * np.cos(k) + 8, fy + 8 * np.sin(k) + 8], fill=bloom) for k in np.arange(6) * 1.047]; d.ellipse([fx - 5, fy - 5, fx + 5, fy + 5], fill=(244, 206, 96))
    head(292, 236, 1, (204, 62, 74)); head(710, 236, -1, (228, 150, 58))
    def limb(p, w, c): q = curve(p); d.line(q, fill=ln, width=w + 4, joint='curve'); d.line(q, fill=c, width=w, joint='curve'); d.ellipse([q[-1][0] - w * .62, q[-1][1] - w * .5, q[-1][0] + w * .62, q[-1][1] + w * .5], fill=c, outline=ln, width=2)
    limb([(388, 430), (430, 560), (500, 628)], 40, (236, 230, 216)); limb([(600, 430), (566, 550), (506, 624)], 38, sk); [d.line([(484 + i * 11, 612), (490 + i * 10, 642)], fill=ln, width=3) for i in range(4)]; limb([(196, 440), (178, 580), (262, 690)], 38, (236, 230, 216)); limb([(824, 440), (846, 580), (762, 676)], 36, sk)
    def heart(x, y, cut):
        d.polygon(curve([(x, y - 22), (x + 26, y - 34), (x + 36, y - 6), (x + 14, y + 30), (x - 4, y + 42), (x - 28, y + 8), (x - 26, y - 24), (x, y - 22)]), fill=(178, 36, 42), outline=(90, 14, 20)); d.line(curve([(x - 6, y - 26), (x - 10, y - 46), (x + 10, y - 50)]), fill=(200, 60, 60), width=9); d.line(curve([(x - 14, y - 6), (x + 2, y + 8), (x + 2, y + 30)]), fill=(112, 18, 26), width=4)
        if cut: d.chord([x + 2, y - 26, x + 32, y + 18], 250, 80, fill=(226, 132, 122), outline=(110, 20, 28))
    heart(330, 440, True); heart(676, 440, False); d.line(curve([(340, 392), (430, 330), (520, 372), (600, 346), (684, 392)]), fill=(176, 30, 38), width=6); d.line(curve([(320, 480), (230, 520), (214, 610), (262, 690), (300, 800), (310, 880)]), fill=(176, 30, 38), width=5); d.line(curve([(700, 478), (790, 510), (800, 600), (766, 668)]), fill=(176, 30, 38), width=5)
    for _ in range(26): x, y = 306 + r.normal(0, 22), 850 + r.normal(0, 40); s = r.uniform(3, 11); d.ellipse([x - s, y - s, x + s, y + s], fill=(170, 28, 36))
    d.line([(262, 690), (300, 716)], fill=(190, 194, 200), width=7); d.line([(262, 690), (296, 702)], fill=(190, 194, 200), width=6); d.ellipse([744, 654, 778, 694], fill=(232, 186, 74), outline=(120, 80, 30), width=3); d.ellipse([751, 662, 771, 686], fill=(120, 92, 76))
    return paint(im, (N, N), 'oil', 4)

# name: study, style, size of the original in centimetres (width, height), crop of the study
WORKS = {'mona_lisa': ('mona_lisa', 'oil', 53, 77), 'the_birth_of_venus': ('the_birth_of_venus', 'tempera', 279, 173), 'the_creation_of_adam': ('the_creation_of_adam', 'fresco', 570, 280), 'judith_slaying_holofernes': ('judith_slaying_holofernes2', 'oil', 163, 200), 'the_night_watch': ('the_night_watch', 'oil', 437, 363),
 'aristotle_with_a_bust_of_homer': ('437394', 'oil', 137, 144), 'girl_with_a_pearl_earring': ('girl_with_a_pearl_earring', 'oil', 39, 44), 'young_woman_with_a_water_pitcher': ('437881', 'oil', 41, 46), 'the_great_wave': ('45434', 'silk', 38, 26), 'impression_sunrise': ('impression_sunrise', 'light', 63, 48), 'bridge_over_a_pond_of_water_lilies': ('437127', 'light', 74, 93),
 'the_starry_night': ('the_starry_night', 'thick', 92, 74), 'wheat_field_with_cypresses': ('436535', 'thick', 93, 73), 'sunflowers': ('sunflowers', 'thick', 73, 92)}
REMBRANDT = {'the_night_watch': 'rembrandt', 'aristotle_with_a_bust_of_homer': 'rembrandt'}
def one(a):
    folder, k = a; own = {'along_the_river_during_the_qingming_festival': zhang, 'fine_wind_clear_morning': hokusai, 'the_kiss': klimt, 'the_two_fridas': kahlo}
    if k in own: im = own[k]()
    else:
        f, style, w, h = WORKS[k]; st = Image.open(next(p for p in (os.path.join(folder, q, f + '.jpg') for q in ('wm', 'met')) if os.path.exists(p))).convert('RGB')
        if 'rembrandt' in REMBRANDT.get(k, ''): st = st.point([int(255 * (v / 255) ** .62) for v in range(256)] * 3)      # studies made in dim rooms
        if f.isdigit() or k == 'the_night_watch': x, y = st.size; st = st.crop((int(x * .022), int(y * .024), int(x * .978), int(y * .976)))
        x, y = st.size; r = w / h; q = (min(x, y * r), min(y, x / r)); st = st.crop((int((x - q[0]) / 2), int((y - q[1]) / 2), int((x + q[0]) / 2), int((y + q[1]) / 2))); A = 800000; H = int((A / r) ** .5); im = paint(st, (int(H * r), H), style, len(k))
    im.save('art/works/%s.webp' % k, quality=86, method=5); return k, im.size
if __name__ == '__main__':
    from concurrent.futures import ProcessPoolExecutor
    names = [k for k in list(WORKS) + ['along_the_river_during_the_qingming_festival', 'fine_wind_clear_morning', 'the_kiss', 'the_two_fridas'] if not sys.argv[2:] or k in sys.argv[2:]]
    with ProcessPoolExecutor(4) as ex: [print(*r, flush=True) for r in ex.map(one, [(sys.argv[1], k) for k in names])]
