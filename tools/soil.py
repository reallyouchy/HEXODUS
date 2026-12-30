"""Paints the eight grounds of the land into art/ground_albedo.webp and art/ground_normal.webp.
Four across, two down: turf, forest floor, beach sand, dune sand, granite, sandstone, scree, snow. Every one repeats
without a seam. The second picture holds the slope in red and green and the height in blue.
Run: python3 tools/soil.py [folder for a contact sheet]. Needs numpy, scipy, opencv-python-headless and pillow."""
import pathlib, sys
import cv2, numpy as np
from PIL import Image
from scipy.spatial import cKDTree
N = 1024
ART = pathlib.Path(__file__).resolve().parent.parent / "art"
rng = np.random.default_rng(20261229)
FX, FY = np.meshgrid(np.fft.fftfreq(N) * N, np.fft.fftfreq(N) * N)
F = np.hypot(FX, FY)
F[0, 0] = 1
def even(a):
    """Spread evenly between 0 and 1, whatever the shape of the noise."""
    a = a - a.mean()
    return np.clip(.5 + a / (a.std() * 5), 0, 1)
def shaped(power): return even(np.fft.ifft2(np.fft.fft2(rng.standard_normal((N, N))) * power).real)
def cloud(low, high=400, slope=1.6): return shaped(np.where((F >= low) & (F <= high), F ** -slope, 0))
def soft(a, s): return cv2.GaussianBlur(np.pad(a, [(64, 64), (64, 64)] + [(0, 0)] * (a.ndim - 2), "wrap").astype(np.float32), (0, 0), s)[64:-64, 64:-64]
def step(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)
def mix(a, b, t):
    a, b = np.asarray(a, np.float32), np.asarray(b, np.float32)
    return a + (b - a) * (t[..., None] if np.ndim(t) == 2 else t)
def ramp(t, *cols):
    t = np.clip(t, 0, 1) * (len(cols) - 1)
    out = np.zeros(t.shape + (3,), np.float32)
    for k in range(3): out[..., k] = np.interp(t, range(len(cols)), [c[k] for c in cols])
    return out
def stones(n, spread=.5, warp=0):
    """The nearest and next nearest of n points, on a square that repeats: distances, number and way to it."""
    side = int(np.sqrt(n))
    g = np.stack(np.meshgrid(np.arange(side), np.arange(side)), -1).reshape(-1, 2) + .5
    p = ((g + rng.uniform(-spread, spread, g.shape)) / side * N) % N
    q = np.stack(np.meshgrid(np.arange(N), np.arange(N)), -1).reshape(-1, 2) + .5
    if warp: q = (q + warp * (np.stack([cloud(3, 60), cloud(3, 60)], -1).reshape(-1, 2) - .5)) % N
    d, i = cKDTree(p, boxsize=N).query(q, k=2)
    # How far it is to the line halfway between the two, which is where a joint runs.
    apart = (p[i[:, 0]] - p[i[:, 1]] + N / 2) % N - N / 2
    d[:, 1] = d[:, 0] + (d[:, 1] ** 2 - d[:, 0] ** 2) / (2 * np.hypot(*apart.T))
    way = (q - p[i[:, 0]] + N / 2) % N - N / 2
    return d[:, 0].reshape(N, N), d[:, 1].reshape(N, N), i[:, 0].reshape(N, N), way.reshape(N, N, 2), len(p)
class Canvas:
    """Paint and height laid down together, one stroke over another, carried round the edges."""
    def __init__(self, col, h): self.col, self.h = col.astype(np.float32).copy(), h.astype(np.float32).copy()
    def each(self, x, y, r):
        for ox in ([0] + [N] * int(x < r) + [-N] * int(x > N - r)):
            for oy in ([0] + [N] * int(y < r) + [-N] * int(y > N - r)): yield x + ox, y + oy
    def blade(self, x, y, ang, long, wide, root, tip, h):
        dx, dy = np.cos(ang) * long, np.sin(ang) * long
        bend = rng.uniform(-.35, .35)
        for px, py in self.each(x, y, long + 3):
            m = (px + dx * .5 - dy * bend * .3, py + dy * .5 + dx * bend * .3)
            a, b, c = [(int(q[0] * 16), int(q[1] * 16)) for q in ((px, py), m, (px + dx, py + dy))]
            cv2.line(self.col, a, b, [float(v) for v in root], wide, cv2.LINE_AA, 4)
            cv2.line(self.col, b, c, [float(v) for v in tip], 1, cv2.LINE_AA, 4)
            cv2.line(self.h, a, b, float(h * .8), wide, cv2.LINE_AA, 4)
            cv2.line(self.h, b, c, float(h), 1, cv2.LINE_AA, 4)
    def leaf(self, x, y, ang, long, wide, col, h):
        for px, py in self.each(x, y, long + 3):
            at = (int(px * 16), int(py * 16))
            cv2.ellipse(self.col, at, (int(long * 8), int(wide * 8)), np.degrees(ang), 0, 360, [float(v) for v in col], -1, cv2.LINE_AA, 4)
            cv2.ellipse(self.h, at, (int(long * 8), int(wide * 8)), np.degrees(ang), 0, 360, float(h), -1, cv2.LINE_AA, 4)
def at(a, x, y): return a[int(y) % N, int(x) % N]
def tufts(c, count, thick, hue, dark, light, long=(8, 19), sway=None):
    for n in range(count):
        x, y = rng.uniform(0, N, 2)
        if rng.random() > at(thick, x, y): continue
        up = n / count
        t = at(hue, x, y) + rng.normal(0, .1)
        lo, hi = dark(t), light(t)
        turn = rng.uniform(0, 6.28)
        for b in range(rng.integers(5, 11)):
            a = turn + b * .75 + rng.normal(0, .3)
            if sway is not None: a += .55 * np.sin(at(sway, x, y) * 9 - a)
            k = .72 + .4 * up + rng.normal(0, .07)
            c.blade(x + rng.normal(0, 1.8), y + rng.normal(0, 1.8), a, rng.uniform(*long), 2, lo * k, hi * k, .35 + .5 * up + rng.normal(0, .06))
def pick(*cols):
    cols = np.array(cols, np.float32)
    def f(t):
        t = min(max(t, 0), .999) * (len(cols) - 1)
        return cols[int(t)] * (1 - t % 1) + cols[int(t) + 1] * (t % 1)
    return f
def turf():
    big, mid, fine = cloud(2, 24), cloud(6, 90), cloud(30, 500, .7)
    c = Canvas(ramp(mid * .6 + fine * .4, (.20, .17, .09), (.30, .27, .13), (.38, .33, .18)), .1 + .22 * fine)
    thick = step(.18, .5, mid) * .9 + .1
    tufts(c, 15000, thick, big * .6 + mid * .4, pick((.22, .27, .10), (.27, .29, .12), (.36, .31, .15)), pick((.40, .50, .20), (.52, .54, .24), (.70, .62, .34)), sway=big)
    # A few low broad leaves between the blades.
    for n in range(2600):
        x, y = rng.uniform(0, N, 2)
        if at(big, x, y) > .47: continue
        turn = rng.uniform(0, 6.28)
        for k in range(3): c.leaf(x + 3 * np.cos(turn + k * 2.1), y + 3 * np.sin(turn + k * 2.1), turn + k * 2.1, rng.uniform(4, 7), rng.uniform(3, 4.5), np.array((.35, .46, .20)) * rng.uniform(.75, 1.2), rng.uniform(.5, .8))
    return c.col, soft(c.h, .7)
def forest_floor():
    big, mid, fine = cloud(2, 20), cloud(6, 90), cloud(30, 500, .7)
    c = Canvas(ramp(mid * .5 + fine * .5, (.22, .13, .07), (.36, .22, .12), (.47, .31, .18)), .1 + .3 * fine)
    paint = pick((.38, .22, .10), (.56, .34, .15), (.68, .48, .23), (.44, .40, .17))
    for n in range(9000):
        x, y = rng.uniform(0, N, 2)
        k = .7 + .4 * n / 9000
        c.leaf(x, y, rng.uniform(0, 6.28), rng.uniform(6, 13), rng.uniform(3, 6), paint(rng.random()) * k * rng.uniform(.85, 1.12), .3 + .4 * n / 9000)
    tufts(c, 4500, step(.42, .62, big), mid, pick((.18, .25, .08), (.26, .28, .10)), pick((.34, .47, .16), (.50, .52, .22)), long=(7, 16))
    return c.col, soft(c.h, .8)
def ripples(count, turn, spread, wide):
    """Wind ripples that fork and die out, as they do: noise of one length and nearly one direction."""
    ang = (np.arctan2(FY, FX) - turn + np.pi / 2) % np.pi - np.pi / 2
    return shaped(np.exp(-((F - count) / wide) ** 2 - (ang / spread) ** 2))
def beach():
    big, fine, wave = cloud(2, 14, 1.3), cloud(60, 512, .3), ripples(26, 1.35, .3, 8)
    h = .5 + .5 * (wave - .5) * step(.3, .7, big) + .28 * (fine - .5) + .3 * (big - .5)
    col = ramp(.55 * big + .3 * fine + .15 * wave, (.74, .64, .47), (.85, .76, .59), (.93, .87, .73))
    c = Canvas(col, h)
    for n in range(420):
        x, y = rng.uniform(0, N, 2)
        c.leaf(x, y, rng.uniform(0, 6.28), rng.uniform(3, 6), rng.uniform(2, 4), pick((.62, .54, .44), (.95, .92, .84), (.80, .62, .50))(rng.random()), .85)
    return c.col, soft(c.h, .6)
def dune():
    big, fine = cloud(2, 12, 1.3), cloud(80, 512, .2)
    a, b = ripples(30, 1.42, .17, 5), ripples(66, 1.3, .3, 12)
    # The lee of every ripple is short and steep, the face to the wind long and easy.
    a = np.clip((a - .5) * 1.25 + .5, 0, 1)
    lee = np.roll(a, 4, 0)
    part = .35 + .65 * step(.25, .75, big)
    h = .5 + .62 * (.62 * a + .38 * lee - .5) * part + .16 * (b - .5) + .10 * (fine - .5) + .16 * (big - .5)
    light = np.clip(.5 + 1.5 * (a - np.roll(a, 5, 0)) * part, 0, 1)
    col = ramp(.42 * soft(light, 1.2) + .22 * big + .18 * fine + .18 * a, (.72, .50, .28), (.84, .63, .37), (.92, .75, .49), (.97, .85, .62))
    return col, h
def rock(joints, cols, tilt, beds):
    big, mid, fine = cloud(2, 24), cloud(8, 128, 1.2), cloud(50, 512, .5)
    h = .28 * (big - .5) + .3 * (mid - .5)
    face = np.zeros((N, N))
    crack = np.zeros((N, N))
    for n, weight in joints:
        d1, d2, i, way, many = stones(n, .5, 70)
        lean = rng.normal(0, 1, (many, 2))[i]
        plane = (lean * way).sum(-1) / (N / np.sqrt(n))
        face += weight * (.35 * plane + .5 * (rng.random(many)[i] - .5))
        crack = np.maximum(crack, weight * 1.5 * (1 - step(0, 4.5, d2 - d1 + 4 * (mid - .5))) * step(.3, .62, soft(fine * .3 + mid * .7, 6)))
    if beds:
        lay = (np.arange(N)[:, None] / N + .07 * (big - .5) + .012 * (mid - .5)) * beds
        course = rng.random(beds)[np.floor(lay).astype(int) % beds]
        face = .45 * face + .55 * (course - .5)
        crack = np.maximum(.5 * crack, .55 * (1 - step(0, .16, lay % 1)))
    h = .5 + h + .55 * face - .4 * crack + .12 * (fine - .5)
    tone = .5 + .42 * face + .5 * (mid - .5) + .25 * (big - .5) + .25 * (fine - .5)
    col = ramp(tone, *cols) * (1 - .42 * soft(crack, .8))[..., None]
    return mix(col, tilt, .3 * step(.55, .8, big)), soft(h, .8)
def granite(): return rock([(42, .5), (260, .32), (1500, .18)], [(.30, .30, .32), (.46, .46, .46), (.60, .58, .54), (.72, .70, .64)], (.47, .47, .34), 0)
def sandstone(): return rock([(36, .5), (300, .3)], [(.46, .23, .13), (.62, .34, .19), (.76, .48, .29), (.88, .66, .45)], (.62, .40, .27), 13)
def scree():
    big, mid, fine = cloud(2, 24), cloud(6, 90), cloud(30, 500, .7)
    c = Canvas(ramp(mid * .6 + fine * .4, (.24, .21, .15), (.36, .31, .22), (.46, .40, .29)), .12 + .2 * fine)
    tufts(c, 4200, step(.45, .7, mid), big, pick((.24, .26, .11), (.34, .31, .15)), pick((.44, .47, .21), (.62, .57, .30)), long=(7, 15))
    col, h = c.col, c.h
    # Stones of three sizes lie on the soil in drifts, rounded, lit from one side and dark where they touch it.
    for n, chance, drift in ((9000, .5, mid), (3000, .36, big), (900, .16, mid)):
        d1, d2, i, way, many = stones(n, .42, 1400 / np.sqrt(n))
        size = N / np.sqrt(n)
        there = rng.random(many)[i] < chance * (.3 + 1.4 * soft(drift, 14))
        body = np.clip(1 - (d1 / (size * (.30 + .16 * rng.random(many)[i]))) ** 2 + .22 * (soft(fine, 1.5) - .5), 0, 1) * there
        on = step(.02, .16, body)
        under = step(.0, .05, soft(np.roll(on, (3, 3), (0, 1)), 2.5)) * (1 - on)
        paint = ramp(rng.random(many)[i] * .7 + .3 * fine, (.34, .32, .30), (.45, .42, .37), (.56, .52, .45))
        sun = .72 + .45 * np.clip(.5 - (way[..., 0] + way[..., 1]) / size * 1.1, 0, 1)
        col = mix(col * (1 - .35 * under)[..., None], paint * sun[..., None], on)
        h = np.where(on > 0, h * (1 - on) + on * (.45 + .5 * np.sqrt(body)), h)
    return col, soft(h, .8)
def snow():
    big, mid, fine = cloud(2, 10, 1.6), cloud(6, 60, 1.5), cloud(80, 512, .3)
    drift = ripples(9, .5, .5, 5)
    h = .5 + .5 * (drift - .5) + .4 * (big - .5) + .12 * (mid - .5) + .06 * (fine - .5)
    col = ramp(soft(h, 2) * .8 + .2 * fine, (.72, .81, .92), (.86, .91, .97), (.96, .97, .99))
    return col, h
# The mean colour of each ground, which the shader divides by: art/terrain.gdshader keeps the same list.
MEAN = [(.350, .335, .190), (.470, .345, .205), (.888, .817, .659), (.854, .650, .386), (.496, .500, .487), (.663, .372, .251), (.551, .504, .436), (.816, .880, .923)]
def main():
    tone, slope = np.zeros((2 * N, 4 * N, 3), np.float32), np.zeros((2 * N, 4 * N, 3), np.float32)
    for k, f in enumerate((turf, forest_floor, beach, dune, granite, sandstone, scree, snow)):
        col, h = f()
        col = np.clip(col, 0, 1) * (np.array(MEAN[k]) / np.clip(col, 0, 1).mean((0, 1)))
        h = np.clip(.5 + (h - h.mean()) / h.std() * [.16, .15, .10, .13, .16, .16, .16, .12][k], 0, 1)
        steep = [2.6, 2.6, 2.2, 2.6, 2.6, 2.6, 2.6, 1.8][k]
        gx, gy = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * steep, (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * steep
        box = np.s_[k // 4 * N:(k // 4 + 1) * N, k % 4 * N:(k % 4 + 1) * N]
        tone[box] = col
        slope[box] = np.stack([.5 - gx * .5, .5 - gy * .5, h], -1)
        print(f.__name__, col.mean((0, 1)).round(3), "slope", np.abs(gx).mean().round(3))
    pics = [Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)) for a in (tone, slope)]
    pics[0].save(ART / "ground_albedo.webp", quality=90, method=6)
    pics[1].save(ART / "ground_normal.webp", quality=90, method=6)
    if len(sys.argv) > 1:
        for name, p in zip(("tone", "slope"), pics):
            sheet = Image.new("RGB", (2048, 1024))
            for k in range(8): sheet.paste(p.crop((k % 4 * N + 256, k // 4 * N + 256, k % 4 * N + 768, k // 4 * N + 768)), (k % 4 * 512, k // 4 * 512))
            sheet.save(pathlib.Path(sys.argv[1]) / f"{name}.png")
if __name__ == "__main__": main()
