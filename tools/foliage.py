"""Leaves for the woods: sprays, boughs, fronds, strands and grass drawn as pictures with see-through ground.
Run: python3.11 tools/foliage.py. Writes art/foliage.png, ten cells of 256 in three columns and four rows, grey for light and
shade; the colour comes from the plant. art/woodland.gdshader cuts them out wherever a corner carries a place in UV2.

0 broad leaves   1 needled bough, root below   2 hanging strands, root above
3 frond, root below   4 tuft of grass, root below   5 fine leaves
6 long narrow leaves on a twig, root below   7 palm frond with parted leaflets, root below   8 fan of a palm, root below
9 bare twigs, which stand in for leaves in winter
"""
import os, math, random
from PIL import Image, ImageDraw, ImageFilter
from math import sin, cos, pi, tau
N, Q = 256, 4
R = random.Random(9)
def sheet(): return Image.new('LA', (N * Q, N * Q), (150, 0))
def leaf(d, x, y, a, l, w, g, rib=True, blunt=.45):
    """One leaf from its stalk at x, y toward angle a (0 up), in parts of a cell."""
    l *= N * Q; w *= N * Q; x *= N * Q; y *= N * Q; dx, dy = sin(a), -cos(a); px, py = -dy, dx; left = []; right = []
    for i in range(9):
        t = i / 8; k = w * sin(pi * t ** blunt * .5) * (1 - t) ** .6 * 1.5 if 0 < t < 1 else 0
        cx, cy = x + dx * l * t, y + dy * l * t; left.append((cx + px * k, cy + py * k)); right.append((cx - px * k, cy - py * k))
    c = [(x + dx * l * i / 8, y + dy * l * i / 8) for i in range(9)]
    d.polygon(left + right[::-1], fill=(int(min(255, g * 1.08)), 255)); d.polygon(c + right[::-1], fill=(int(g * .84), 255))
    if rib: d.line(c, fill=(int(min(255, g * 1.25)), 255), width=max(1, int(w * .1)))
def broad(count, l, w, reach):
    im = sheet(); d = ImageDraw.Draw(im)
    spots = sorted([(R.random() ** .75 * reach, R.random() * tau) for _ in range(count)], key=lambda q: -q[0])
    for r, a in spots: x, y = .5 + r * sin(a) * .8, .5 - r * cos(a) * .8; leaf(d, x, y, a + R.uniform(-.7, .7), l * R.uniform(.75, 1.15), w * R.uniform(.8, 1.1), 130 + 105 * (1 - r / reach) * R.uniform(.6, 1.) + R.uniform(-12, 18))
    return im
def bough():
    im = sheet(); d = ImageDraw.Draw(im)
    for i in range(30):
        t = .02 + .93 * i / 29; y = .985 - t * .95; reach = .47 * (1 - t) ** .62 * (.55 + .45 * min(1, t * 5))
        for s in (-1, 1):
            l = reach * R.uniform(.8, 1.08); a = s * (1.12 - .35 * t) + R.uniform(-.08, .08); n = max(3, int(l * 46)); x0, y0 = .5, y
            for j in range(n):
                u = j / n; x, yy = x0 + sin(a) * l * u, y0 - cos(a) * l * u + .035 * u * u
                for e in (-1, 1): b = a + e * R.uniform(.45, .8); m = .052 * (1 - .4 * u) * N * Q; X, Y = x * N * Q, yy * N * Q; d.line([(X, Y), (X + sin(b) * m, Y - cos(b) * m)], fill=(int(118 + 95 * u + R.uniform(-16, 22)), 255), width=9)
    d.line([(.5 * N * Q, N * Q * .99), (.5 * N * Q, .06 * N * Q)], fill=(95, 255), width=10); return im
def strands():
    im = sheet(); d = ImageDraw.Draw(im)
    for i in range(9):
        x = .1 + .8 * i / 8 + R.uniform(-.03, .03); l = R.uniform(.7, .98); sway = R.uniform(-.05, .05)
        for j in range(24):
            t = j / 24 * l; X = x + sway * sin(t * 3); s = 1 if j % 2 else -1; leaf(d, X, t + .01, pi - s * R.uniform(.25, .6), .105, .013, 125 + 85 * t + R.uniform(-15, 20), False)
    return im
def frond():
    im = sheet(); d = ImageDraw.Draw(im)
    for i in range(19):
        t = i / 18; y = .985 - .93 * t; l = .47 * (sin(pi * min(1, t * .86 + .13)) ** .7)
        for s in (-1, 1): leaf(d, .5, y, s * (1.28 - .75 * t), l * R.uniform(.92, 1.05), .019, 135 + 80 * t + R.uniform(-14, 18), False, .3)
    d.line([(.5 * N * Q, N * Q * .99), (.5 * N * Q, .06 * N * Q)], fill=(205, 255), width=11); return im
def grass():
    im = sheet(); d = ImageDraw.Draw(im)
    for i in range(46):
        x = R.uniform(.2, .8); lean = (x - .5) * 1.1 + R.uniform(-.28, .28); h = R.uniform(.45, .97) * (1 - abs(x - .5) * .55); w = R.uniform(.011, .019); left = []; right = []; g = R.uniform(120, 215)
        for j in range(9): t = j / 8; X = x + lean * .3 * t * t; Y = 1 - h * t; k = w * (1 - t ** 1.6); left.append(((X - k) * N * Q, Y * N * Q)); right.append(((X + k) * N * Q, Y * N * Q))
        d.polygon(left + right[::-1], fill=(int(g), 255))
    return im
def lances():
    im = sheet(); d = ImageDraw.Draw(im)
    d.line([(.5 * N * Q, N * Q * .99), (.5 * N * Q, .3 * N * Q)], fill=(120, 255), width=8)
    for i in range(15): t = i / 14; s = 1 if i % 2 else -1; leaf(d, .5, .93 - .62 * t, s * R.uniform(.5, 1.25) * (1 - .55 * t), R.uniform(.3, .44), .017, 125 + 95 * t + R.uniform(-18, 22), True, .5)
    return im
def palm():
    im = sheet(); d = ImageDraw.Draw(im)
    for i in range(15):
        t = i / 14; y = .97 - .8 * t; l = .5 * (sin(pi * min(1, t * .8 + .16)) ** .6)
        for s in (-1, 1): leaf(d, .5, y + R.uniform(-.006, .006), s * (1.02 - .62 * t) + R.uniform(-.07, .07), l * R.uniform(.88, 1.06), .0125, 130 + 85 * t + R.uniform(-20, 24), False, .22)
    d.line([(.5 * N * Q, N * Q * .99), (.5 * N * Q, .1 * N * Q)], fill=(225, 255), width=9); return im
def fan():
    im = sheet(); d = ImageDraw.Draw(im)
    for i in range(23): a = -1.75 + 3.5 * i / 22; leaf(d, .5, .62, a, .5 * R.uniform(.9, 1.05), .021, 150 + 60 * (i % 2) + R.uniform(-12, 12), True, .35)
    d.line([(.5 * N * Q, N * Q * .99), (.5 * N * Q, .62 * N * Q)], fill=(170, 255), width=12); return im
def twigs():
    im = sheet(); d = ImageDraw.Draw(im)
    def grow(x, y, a, l, w, n):
        x2, y2 = x + sin(a) * l, y - cos(a) * l; d.line([(x * N * Q, y * N * Q), (x2 * N * Q, y2 * N * Q)], fill=(int(R.uniform(120, 185)), 255), width=max(5, int(w)))
        if n: [grow(x + (x2 - x) * t, y + (y2 - y) * t, a + s * R.uniform(.35, .85), l * R.uniform(.55, .8), w * .68, n - 1) for t, s in ((1, -1), (1, 1), (.55, R.choice((-1, 1))))]
    for i in range(7): grow(.5, .5, tau * i / 7 + R.uniform(-.2, .2), .17, 15, 3)
    return im
if __name__ == "__main__":
    out = Image.new('LA', (N * 3, N * 4), (150, 0))
    for i, im in enumerate([broad(52, .24, .064, .4), bough(), strands(), frond(), grass(), broad(190, .12, .026, .45), lances(), palm(), fan(), twigs()]):
        # Grey runs on under the clear parts, so that no pale rim shows from afar.
        g, a = im.split(); spread = Image.composite(g, Image.new('L', g.size, 150), a).filter(ImageFilter.GaussianBlur(10)); g = Image.composite(g, spread, a); im = Image.merge('LA', (g, a)).resize((N, N), Image.LANCZOS); out.paste(im, (N * (i % 3), N * (i // 3)))
    p = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/foliage.png"); out.save(p, optimize=True); print(os.path.getsize(p))
