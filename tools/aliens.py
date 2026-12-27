"""Life of other stars. Run: python tools/aliens.py. Writes art/aliens.glb.

Made with the same kit as the animals of the home world, so it takes the same light, fur, shade and gait. Nothing here is
an animal or a tree of Earth drawn out of shape. The colours are not colours yet: red stands for hide or leaf, green for
the second colour and blue for belly, horn or bark. src/aliens.gd turns them into the palette of the world they live on.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from living import *
S = []
def ch(a, b=0, c=0):
    """Shares of the three colours, as light."""
    x = np.array([a, b, c], float); return np.where(x <= .0031308, x * 12.92, 1.055 * np.maximum(x, 1e-9) ** (1 / 2.4) - .055)
A, B, C = ch(1), ch(0, 1), ch(0, 0, 1)
DARK, AD, BD, CD, INK, AC, AB, SHINE = ch(.16, 0, .05), ch(.5), ch(0, .5), ch(0, 0, .5), ch(.02, 0, .02), ch(.45, 0, .55), ch(.5, .5), ch(0, .2, 1)
def make(name, seed=1): s = Living(name, seed); S.append(s); return s

def paint(s, start, how):
    for i in range(start, len(s.v)): s.c[i] = np.clip(how(s.v[i], s.n[i], s.c[i]), 0, 1)
def coat(kind, k=9., y0=0., strength=1.):
    """A marking laid over whatever was modelled: pale below, with bands, spots, a net or a dark back."""
    def f(p, n, c):
        x, y, z = p; g = sin(x * 13 + z * 5) * sin(y * 11 + 1) * sin(z * 9 + 2)
        if kind == 'bands': m = sin(z * k + y * k * .35 + g)
        elif kind == 'spots': m = sin(x * k * 1.3 + g) * sin(y * k * 1.1 + 1) * sin(z * k) * 2.2 - .2
        elif kind == 'net': m = 1 - 5 * abs(sin(z * k + g) * sin((abs(x) + y) * k * .8))
        else: m = (n[1] - .35) * 3
        m = min(1, max(0, m * 1.35)) * strength * (1 if y > y0 else 0); low = min(1, max(0, -n[1] * 1.6 - .35)) * .8
        c = c * (1 - m) + BD * m; return c * (1 - low) + AC * low * .9
    return f
def eye(s, x, y, z, r, col=B, slit=True):
    """A wet ball, a lit iris, a slit and a lid of skin over the brow."""
    if not SPEED[0]: s.blob(x, y, z, r, INK, METAL, 1, 8); return
    side = .32 if x > 0 else -.32 if x < 0 else 0; big = r > .02
    s.blob(x, y, z, r, INK, METAL, 1, 12)
    s.blob(x + r * side, y + r * .1, z + r * .42, r * .72, col, GLOW, 1, 12)
    if slit: d = np.array((side, .1, .9)); d /= np.linalg.norm(d); o = np.array((x, y, z)) + d * r * 1.0; Shape.loft(s, [o - (0, r * .44, 0), o + d * r * .08, o + (0, r * .5, 0)], [r * .04, (r * .15, r * .13), r * .04], INK, METAL, 7, fine=3)
    if big: 
        with s.push(x - side * r * .1, y + r * .04, z - r * .1, side * .9, 1, -.5): Shape.lathe(s, 0, 0, 0, [(r * 1.24, r * .1), (r * 1.3, r * .22), (r * 1.2, r * .5), (r * .9, r * .9), (r * .45, r * 1.16), (.0001, r * 1.24)], AD, PLAIN, 16)
def legs(s, rows, y, reach, r, foot=A, knee=.55, up=.0, code=FUR, claws=3, back=0.):
    """Pairs of legs. rows: (z, x at the hip). The knee stands out by `reach`, higher than the hip when `up` is above 0."""
    for i, (z, x) in enumerate(rows):
        for q in (-1, 1):
            s.moving(LEG, y, pi * ((i + (q > 0)) % 2)); f = x + reach * .8
            s.loft([(q * x * .6, y, z), (q * (x + reach * .55), y * (knee + .3) + up, z - back), (q * (x + reach), y * knee + up, z + .02), (q * f, y * .16, z - .03 + back * .4), (q * f, 0, z + r)], [(r * 1.7, r * 2.1), (r * 1.35, r * 1.5), r * 1.12, r * .62, (r * 1.1, r * .8)], A, code, 9, fine=3, cols=[A, A, AB, AD, foot])
            for t in range(claws): a = (t - (claws - 1) / 2) * .6; s.loft([(q * f + sin(a) * r * .6, r * .5, z + r * 1.2), (q * f + sin(a) * r * 2, .0, z + r * 1.4 + cos(a) * r * 1.6)], [r * .42, r * .08], C, METAL, 5)
    s.still()
def tail(s, pts, radii, y, cols=None, code=FUR, n=10): s.moving(TAIL, y, 0); s.loft(pts, radii, A, code, n, fine=3, cols=cols); s.still()

# ---- beasts
pace(.35)

# A three-legged browser: no neck, a long trunk in its place, four eyes in a ring and fans that breathe along the back.
s = make("Stilt"); i = len(s.v)
s.loft([(0, 1.5, -.62), (0, 1.56, -.45), (0, 1.62, 0), (0, 1.72, .36), (0, 1.76, .58), (0, 1.7, .72)], [(.05, .06), (.22, .24), (.33, .36), (.3, .33), (.21, .22), (.08, .08)], A, FUR, 18, fine=4)
paint(s, i, coat('net', 8))
for x, z, ph in ((-.22, .25, 0), (.22, .25, 2.1), (0, -.42, 4.2)):
    s.moving(LEG, 1.55, ph); s.loft([(x * .7, 1.62, z), (x * 2.1, 1.16, z * 1.35), (x * 1.9, .72, z * 1.1), (x * 2.3, .1, z * 1.45), (x * 2.35, 0, z * 1.5 + .05)], [(.13, .17), (.1, .12), .07, .042, (.09, .06)], A, FUR, 10, fine=3, cols=[A, A, B, AD, C])
s.moving(HEAD, 1.7, .6)
s.loft([(0, 1.72, .58), (0, 1.62, .9), (0, 1.22, 1.08), (0, .82, 1.04), (0, .62, 1.16), (0, .66, 1.28)], [.17, .13, .09, .065, .05, .07], A, FUR, 11, fine=4, cols=[A, A, AB, A, AD, B])
for a in range(4): t = -.9 + a * .6; eye(s, sin(t) * .2, 1.86 + cos(t) * .05, .55 + .05 * cos(t), .045)
s.still()
for k in range(7):
    z = -.42 + k * .15; h = .34 - .055 * abs(k - 3); s.loft([(0, 1.86 - .03 * abs(k - 3), z), (0, 1.95 + h * .5, z - .04), (0, 1.95 + h, z - .13)], [(.018, .07), (.014, .085), (.004, .02)], B, PLAIN, 7, fine=3, cols=[A, AB, B])

# Six short legs under a long low body, a ribbed sail that takes the sun, a head like a shovel with side jaws.
s = make("Sailback"); i = len(s.v)
s.loft([(0, .5, -.95), (0, .52, -.7), (0, .56, -.2), (0, .56, .3), (0, .55, .66), (0, .54, .86)], [(.09, .1), (.2, .2), (.31, .27), (.29, .25), (.2, .18), (.14, .14)], A, PLAIN, 18, fine=4); paint(s, i, coat('bands', 11))
legs(s, [(.48, .2), (0, .24), (-.5, .2)], .5, .26, .055, code=PLAIN, up=.06)
for k in range(13):
    z = -.72 + k * .115; h = .72 * sin(pi * (k + 1.4) / 15) ** .8
    s.loft([(0, .72, z), (0, .78 + h * .6, z - .03), (0, .78 + h, z - .13)], [(.016, .03), (.012, .022), (.003, .006)], C, METAL, 6, fine=2)
    if k < 12: h2 = .72 * sin(pi * (k + 1.9) / 15) ** .8; s.loft([(0, .74, z + .055), (0, .78 + h2 * .5, z + .035), (0, .78 + h2 * .88, z - .05)], [(.006, .062), (.005, .064), (.002, .05)], B, PLAIN, 6, fine=2, cols=[AD, B, AB])
s.moving(HEAD, .56, .8); i = len(s.v); s.loft([(0, .56, .76), (0, .57, .98), (0, .52, 1.22), (0, .47, 1.36)], [(.15, .14), (.24, .13), (.3, .065), (.16, .025)], A, PLAIN, 14, fine=4); paint(s, i, coat('back', 5, 0, .8))
for q in (-1, 1): eye(s, q * .19, .68, 1.0, .05); eye(s, q * .23, .63, 1.1, .03); s.loft([(q * .22, .47, 1.12), (q * .3, .45, 1.32), (q * .12, .44, 1.46)], [.035, .026, .006], C, METAL, 7, fine=3)
s.still(); tail(s, [(0, .5, -.85), (0, .44, -1.15), (0, .3, -1.5), (0, .26, -1.8), (0, .32, -2.05)], [.11, .08, .05, .03, .008], .5, [A, B, A, B, A], PLAIN)

# A walking dome of plates over a ring of ten legs. Eyes on stalks look out from under the rim.
s = make("Domeback")
for q in range(5):
    r = .78 * cos(q / 5 * pi / 2 * .93); y = .5 + .52 * sin(q / 5 * pi / 2); n = [15, 13, 10, 7, 4][q]
    for k in range(n):
        a = tau * (k + .5 * (q % 2)) / n; w = r * 3.05 / n; o = np.array((sin(a), 0, cos(a))); p = o * r + (0, y, 0); lift = .12 + .05 * q
        s.loft([p + o * .07 - (0, .06, 0), p + (0, .02, 0), p - o * .17 + (0, lift, 0)], [(w * .72, .022), (w * .92, .045), (w * .4, .03)], A, METAL, 8, fine=2, up=o, cols=[B if q % 2 else AB, A, AD])
s.blob(0, .62, 0, .66, AD, PLAIN, .62, 18); s.loft([(0, 1.0, 0), (0, 1.12, 0), (0, 1.3, -.03)], [.13, .09, .006], C, METAL, 8, fine=2)
for k in range(10):
    a = tau * (k + .5) / 10; o = np.array((sin(a), 0, cos(a))); s.moving(LEG, .45, pi * (k % 2)); s.loft([o * .5 + (0, .45, 0), o * .74 + (0, .36, 0), o * .8 + (0, .14, 0), o * .84], [.085, .07, .045, .06], AC, PLAIN, 8, fine=2, cols=[AC, AC, A, C])
s.moving(HEAD, .55, .6)
for x, y, r in ((-.17, .68, .062), (.17, .68, .062), (0, .78, .075)): s.loft([(x * .5, .46, .62), (x, .52, .86), (x, y, .96)], [.05, .032, .036], AC, PLAIN, 7, fine=3); eye(s, x, y + .04, .98, r)
s.still()

# A bag of warm gas with a skirt, drifting a little above the ground on trailing arms.
s = make("Drifter"); s.moving(BOB, .07, .9); i = len(s.v)
s.lathe(0, 0, 0, [(.1, .98), (.36, .98), (.5, 1.08), (.56, 1.28), (.5, 1.5), (.34, 1.68), (.14, 1.77), (.001, 1.79)], A, PLAIN, 22, jitter=.02); paint(s, i, coat('spots', 10))
for k in range(12):
    a = tau * k / 12; o = np.array((sin(a), 0, cos(a))); s.loft([o * .4 + (0, 1.02, 0), o * .58 + (0, 1.1, 0), o * .53 + (0, 1.5, 0), o * .16 + (0, 1.78, 0)], [(.016, .014), (.03, .02), (.024, .016), (.008, .008)], B, PLAIN, 6, fine=4)
    s.loft([o * .42 + (0, 1.0, 0), o * .54 + (0, .9, 0), o * .5 + (0, .78, 0)], [(.115, .014), (.12, .01), (.03, .006)], AB, PLAIN, 6, fine=2, up=o)
for k in range(9):
    a = tau * k / 9 + .2; o = np.array((sin(a), 0, cos(a))); w = np.array((cos(a), 0, -sin(a))) * .07 * (-1) ** k; L = .62 + .2 * (k % 3)
    s.loft([o * .2 + (0, 1.0, 0), o * .25 + w + (0, 1 - L * .35, 0), o * .2 - w + (0, 1 - L * .7, 0), o * .27 + w + (0, 1 - L, 0)], [.036, .026, .017, .006], AC, PLAIN, 6, fine=4, cols=[AC, A, B, B]); s.blob(*(o * .27 + w + (0, 1 - L, 0)), .026, B, GLOW, 1, 6)
for q in (-1, 0, 1): eye(s, q * .24, 1.12, .52 - .07 * abs(q), .05)
s.still()

# Two great back-bent legs, a counterweight tail, folded gathering arms and a beakless head that is mostly crest.
s = make("Bounder"); i = len(s.v)
s.loft([(0, .92, -.5), (0, .98, -.3), (0, 1.06, 0), (0, 1.24, .26), (0, 1.36, .4)], [(.09, .1), (.2, .23), (.24, .29), (.16, .2), (.1, .11)], A, FUR, 16, fine=4); paint(s, i, coat('bands', 14))
for q in (-1, 1):
    s.moving(LEG, .98, 0 if q > 0 else pi); s.loft([(q * .13, 1.04, -.12), (q * .24, .72, .22), (q * .23, .42, -.24), (q * .22, .1, -.02), (q * .22, .02, .18)], [(.12, .2), (.09, .13), .05, .036, (.075, .03)], A, FUR, 10, fine=4, cols=[A, A, AB, AD, C])
    for t in (-1, 1): s.loft([(q * .22, .04, .12), (q * .22 + t * .08, .01, .34)], [.032, .006], C, METAL, 5)
    s.still(); s.loft([(q * .12, 1.2, .3), (q * .23, 1.0, .44), (q * .14, 1.06, .64), (q * .07, .92, .7)], [.05, .036, .024, .008], AD, FUR, 7, fine=3)
s.moving(HEAD, 1.3, .36); s.loft([(0, 1.3, .34), (0, 1.52, .44), (0, 1.68, .5)], [.11, .08, .08], A, FUR, 10, fine=3); i = len(s.v); s.loft([(0, 1.68, .38), (0, 1.72, .54), (0, 1.66, .74), (0, 1.6, .9)], [(.07, .08), (.11, .11), (.08, .07), (.03, .02)], A, FUR, 12, fine=4); paint(s, i, coat('back', 5, 0, .6))
for k in range(5): a = -.9 + k * .45; s.loft([(sin(a) * .05, 1.76, .46), (sin(a) * .16, 1.76 + cos(a) * .2, .32), (sin(a) * .22, 1.76 + cos(a) * .32, .1)], [(.012, .04), (.01, .06), (.002, .015)], B, PLAIN, 6, fine=3, cols=[A, B, B])
for q in (-1, 1): eye(s, q * .1, 1.74, .6, .042)
s.still(); tail(s, [(0, .94, -.44), (0, .9, -.8), (0, 1.02, -1.15), (0, 1.22, -1.4)], [.1, .07, .05, .1], .95, [A, A, AB, B], FUR)

# A hunter on four legs, with two folded blades held under its chest and no face but a row of eyes.
s = make("Reaper"); i = len(s.v)
s.loft([(0, .66, -1.0), (0, .7, -.8), (0, .72, -.5), (0, .72, -.24), (0, .76, 0), (0, .96, .24), (0, 1.2, .36)], [(.05, .05), (.17, .15), (.23, .2), (.13, .12), (.15, .15), (.15, .14), (.1, .1)], A, METAL, 16, fine=4); paint(s, i, coat('bands', 16))
for k in range(6): z = -.88 + k * .11; s.loft([(-.2, .74, z), (0, .92 - .03 * abs(k - 3), z - .02), (.2, .74, z)], [(.05, .02)] * 3, AD, METAL, 7, fine=3, up=(0, 0, 1))
legs(s, [(.08, .12), (-.2, .12)], .74, .46, .042, up=.42, code=METAL, claws=2)
for q in (-1, 1):
    s.loft([(q * .12, 1.06, .3), (q * .3, .86, .5), (q * .27, 1.2, .82)], [.055, .05, .036], A, METAL, 8, fine=3, cols=[A, AB, B]); s.loft([(q * .27, 1.2, .8), (q * .25, .98, .98), (q * .2, .66, 1.02)], [(.022, .05), (.016, .07), (.003, .008)], C, METAL, 6, fine=3)
s.moving(HEAD, 1.18, .34); s.loft([(0, 1.18, .32), (0, 1.36, .4), (0, 1.4, .54), (0, 1.3, .72)], [(.09, .09), (.15, .1), (.18, .085), (.05, .04)], A, METAL, 12, fine=4, cols=[A, A, AB, AD])
for k in range(5): a = -.8 + k * .4; eye(s, sin(a) * .16, 1.44, .46 + .13 * cos(a), .03)
for q in (-1, 1): s.loft([(q * .1, 1.44, .4), (q * .2, 1.72, .3), (q * .34, 1.86, .02)], [.018, .012, .003], B, PLAIN, 6, fine=3)
s.still()

# A giant that carries a garden: four pillar legs, a back like a tableland with things growing on it, tendrils for a mouth.
s = make("Bearer"); i = len(s.v)
s.loft([(0, 1.5, -1.3), (0, 1.56, -1.1), (0, 1.62, -.5), (0, 1.62, .4), (0, 1.58, .95), (0, 1.5, 1.2)], [(.2, .2), (.62, .46), (.82, .58), (.8, .56), (.55, .42), (.2, .2)], A, ROCK, 20, fine=4); paint(s, i, coat('net', 5))
for i, (x, z) in enumerate(((-1, .7), (1, .7), (-1, -.75), (1, -.75))):
    s.moving(LEG, 1.4, pi * ((i in (1, 2)))); s.loft([(x * .5, 1.6, z), (x * .74, .95, z), (x * .72, .3, z), (x * .74, 0, z)], [(.28, .34), .22, .19, .26], A, ROCK, 12, fine=3, cols=[A, A, AD, C])
s.still(); r = s.rng
for k in range(26):
    a = r.random() * tau; q = r.random() ** .5; x, z = sin(a) * .58 * q, cos(a) * .95 * q; y = 1.62 + .54 * sqrt(max(.05, 1 - q * q * .7)) if False else 1.62 + .54 * (max(.05, 1 - q * q * .72)) ** .5; h = r.uniform(.14, .42)
    if k % 3: s.blob(x, y, z, r.uniform(.07, .15), (AB, B, BD)[k % 3], LEAF, .8, 7)
    else: s.loft([(x, y - .05, z), (x + .04, y + h * .6, z), (x + .02, y + h, z + .03)], [.022, .016, .014], C, PLAIN, 6, fine=2); s.blob(x + .02, y + h, z + .03, .07, B, GLOW if k % 2 else LEAF, .7, 8)
s.moving(HEAD, 1.5, 1.1); s.loft([(0, 1.5, 1.0), (0, 1.42, 1.4), (0, 1.3, 1.72)], [(.42, .36), (.34, .28), (.2, .16)], A, ROCK, 14, fine=4, cols=[A, A, AB])
for k in range(6): a = tau * k / 6; s.loft([(cos(a) * .12, 1.28 + sin(a) * .08, 1.72), (cos(a) * .26, .98 + sin(a) * .06, 1.96), (cos(a) * .2, .55, 1.92 + .06 * sin(a)), (cos(a) * .26, .34, 2.02)], [.075, .055, .036, .012], AC, PLAIN, 7, fine=3, cols=[A, AC, AC, B])
for q in (-1, 1): eye(s, q * .33, 1.56, 1.44, .06); eye(s, q * .28, 1.5, 1.6, .038)
s.still(); tail(s, [(0, 1.5, -1.24), (0, 1.1, -1.55), (0, .6, -1.62)], [.16, .1, .05], 1.5, [A, A, B], ROCK)

# Five arms and no front: a star that walks on its tips, with one eye above and lights along each arm.
s = make("Starwalker")
for k in range(5):
    a = tau * k / 5; o = np.array((sin(a), 0, cos(a))); s.moving(LEG, .7, k * tau / 5); i = len(s.v)
    s.loft([o * .05 + (0, .74, 0), o * .34 + (0, .86, 0), o * .68 + (0, .66, 0), o * .92 + (0, .26, 0), o * 1.06], [(.21, .16), (.17, .13), (.115, .1), (.07, .065), .02], A, PLAIN, 12, fine=4); paint(s, i, coat('bands', 12))
    for j in range(6): t = .2 + j * .12; s.blob(*(o * t + (0, (.9, .985, .965, .885, .775, .6)[j], 0)), .042 - .004 * j, B, GLOW if j % 2 else PLAIN, .8, 7)
s.moving(HEAD, .8, 0); s.blob(0, .86, 0, .25, AD, PLAIN, .7, 16)
for k in range(10): a = tau * k / 10; s.loft([(sin(a) * .16, .98, cos(a) * .16), (sin(a) * .25, 1.13, cos(a) * .25), (sin(a) * .21, 1.26, cos(a) * .21)], [.026, .018, .004], B, PLAIN, 6, fine=2)
eye(s, 0, 1.06, .0, .11); s.still()

# A ribbon of a beast that goes on the wing: two broad vanes, a rudder and hanging feelers.
s = make("Vane"); s.moving(BOB, .1, 1.3); i = len(s.v)
s.loft([(0, 1.4, -.8), (0, 1.44, -.45), (0, 1.48, 0), (0, 1.47, .34), (0, 1.43, .56)], [(.025, .025), (.08, .07), (.15, .13), (.13, .11), (.05, .04)], A, PLAIN, 14, fine=4); paint(s, i, coat('back', 6))
for q in (-1, 1):
    i = len(s.v); s.loft([(q * .08, 1.48, .02), (q * .42, 1.62, .06), (q * .85, 1.66, -.06), (q * 1.25, 1.52, -.3)], [(.36, .035), (.34, .022), (.22, .014), (.02, .004)], A, PLAIN, 14, fine=4, up=(0, 1, 0)); paint(s, i, coat('bands', 15, 0, .85))
    s.loft([(q * .06, 1.5, .3), (q * .42, 1.65, .36), (q * .88, 1.68, .16), (q * 1.27, 1.52, -.28)], [.03, .024, .016, .004], C, METAL, 6, fine=4); eye(s, q * .09, 1.52, .46, .04)
    s.loft([(q * .05, 1.38, .4), (q * .09, 1.12, .5), (q * .05, .92, .38)], [.018, .01, .003], B, PLAIN, 6, fine=3)
s.loft([(0, 1.42, -.66), (0, 1.6, -.95), (0, 1.76, -1.1)], [(.012, .06), (.01, .12), (.003, .02)], B, PLAIN, 6, fine=3); s.loft([(0, 1.4, -.78), (0, 1.32, -1.25), (0, 1.42, -1.7)], [.026, .014, .003], AB, PLAIN, 6, fine=4); s.still()

# Woolly and round, with six feet, no neck and a comb of soft feelers where a face should be.
s = make("Tuft"); r = s.rng; s.blob(0, .52, 0, .36, A, FUR, .9, 16)
for k in range(150):
    y = 1 - 2 * (k + .5) / 150; a = k * 2.39996; o = np.array((cos(a) * (1 - y * y) ** .5, y, sin(a) * (1 - y * y) ** .5))
    if o[2] > .8 or y < -.75: continue
    p = o * (.35, .31, .37) + (0, .52, 0); d = o + np.array((0, -.55, -.35)); d /= np.linalg.norm(d); L = r.uniform(.11, .2); s.loft([p, p + o * .05 + d * L * .5, p + o * .03 + d * L], [(.055, .036), (.042, .026), (.004, .004)], A, FUR, 5, cols=[AD, A, AB if k % 4 else B])
legs(s, [(.18, .1), (0, .14), (-.18, .1)], .34, .1, .04, code=PLAIN, claws=2)
s.moving(HEAD, .5, .2)
for q in (-1, 1): eye(s, q * .11, .62, .36, .05)
for k in range(7): a = -1.1 + k * .366; s.loft([(sin(a) * .12, .47, .36), (sin(a) * .2, .38, .5), (sin(a) * .22, .22 + .03 * (k % 2), .52)], [.022, .016, .006], AC, PLAIN, 6, fine=3, cols=[A, AC, B])
s.still()

# Long and many-jointed, half reared, with a fan of gills that glows after dark.
s = make("Ribbonworm"); r = s.rng; path = [(sin(k * .75) * .3, .15 + (0 if k < 9 else (k - 8) ** 1.5 * .135), -1.25 + k * .2) for k in range(13)]
for k in range(12):
    p, q = np.array(path[k]), np.array(path[k + 1]); m = (p + q) / 2; w = .06 + .115 * sin(pi * min(1, (k + 1.5) / 12)); s.loft([p, m, q], [w * .8, w, w * .78], A, METAL, 12, fine=2, cols=[AD, A if k % 2 else B, AD])
    if k < 9:
        for e in (-1, 1): s.moving(LEG, .15, k * .8 + (e > 0) * pi); s.loft([m + (e * w * .8, 0, 0), m + (e * (w + .1), .05, .02), m + (e * (w + .15), -.15, .03)], [.022, .017, .005], C, METAL, 5, fine=2)
        s.still()
        for e in (-1, 1): s.loft([m + (e * w * .4, w * .85, 0), m + (e * w * .8, w + .1, -.06)], [.014, .002], B, PLAIN, 5)
h = np.array(path[-1]); s.blob(*h, .14, A, METAL, .95, 14)
for k in range(9): a = -1.6 + k * .4; o = np.array((sin(a), cos(a), 0)); s.loft([h + o * .1 - (0, 0, .03), h + o * .3 + (0, 0, .02), h + o * .46 - (0, 0, .08)], [(.02, .03), (.014, .045), (.003, .01)], B, GLOW if k % 2 else PLAIN, 6, fine=3)
for k in range(3): eye(s, (k - 1) * .09, h[1] + .04, h[2] + .11, .036)
for q in (-1, 1): s.loft([h + (q * .08, -.07, .08), h + (q * .12, -.13, .2), h + (q * .02, -.17, .26)], [.024, .018, .003], C, METAL, 6, fine=3)

# Tall and slow, a column of a neck on a broad skirted foot, like nothing with legs at all.
s = make("Glider"); i = len(s.v); s.lathe(0, 0, 0, [(.52, 0), (.5, .06), (.4, .2), (.3, .42), (.24, .62)], A, PLAIN, 24, sz=1.35, jitter=.02); paint(s, i, coat('bands', 12))
for k in range(18): a = tau * k / 18; o = np.array((sin(a), 0, cos(a) * 1.35)); s.loft([o * .4 + (0, .18, 0), o * .52 + (0, .1, 0), o * (.58 + .03 * (k % 2)) + (0, .0, 0)], [(.06, .02), (.075, .016), (.02, .006)], B if k % 2 else AB, PLAIN, 6, fine=2, up=o)
s.moving(HEAD, .6, 0); i = len(s.v); s.loft([(0, .56, -.02), (0, .9, -.1), (0, 1.28, -.02), (0, 1.56, .14), (0, 1.66, .34)], [.24, .17, .125, .12, .1], A, PLAIN, 16, fine=4); paint(s, i, coat('spots', 13))
s.loft([(0, 1.66, .24), (0, 1.67, .42), (0, 1.62, .58)], [(.12, .1), (.13, .1), (.05, .04)], A, PLAIN, 12, fine=3)
for q in (-1, 1): s.loft([(q * .06, 1.72, .36), (q * .16, 1.9, .42), (q * .2, 2.02, .5)], [.026, .018, .02], AC, PLAIN, 6, fine=3); eye(s, q * .2, 2.04, .51, .045)
for k in range(9): f = k / 8; y = .74 + f * .82; z = -.26 + .3 * f * f; s.loft([(0, y, z + .06), (0, y + .06, z - .1), (0, y + .02, z - .24 + .05 * f)], [(.014, .06), (.012, .07), (.003, .015)], B, PLAIN, 6, fine=2, cols=[AB, B, B])
s.still()
beasts = len(S); pace(1)

# ---- peoples, each about one unit tall. Red is skin, green what they wear, blue bone, horn and metal.
def hand(s, p, r, n=3, col=A, d=(0, -1, .3)):
    d = np.array(d, float); d /= np.linalg.norm(d)
    for k in range(n): x = (k - (n - 1) / 2) * r * .8; s.loft([p, p + d * r * 1.3 + (x, 0, r * .3), p + d * r * 2.5 + (x * 1.1, 0, r * .1)], [r * .42, r * .3, r * .12], col, PLAIN, 5, fine=2)
def arm(s, q, p, r, n=3, cols=None, code=PLAIN):
    v = [np.array((q * a, b, c)) for a, b, c in p]; s.loft(v, [r * (1.25 - .55 * i / (len(v) - 1)) for i in range(len(v))], A, code, 9, fine=3, cols=cols); hand(s, v[-1], r * .8, n, d=v[-1] - v[-2] + np.array((0, -.02, .02)))
def robe(s, prof, col=B, folds=11, sz=.8, trim=True, n=33):
    """Cloth that hangs in folds."""
    i = len(s.v); s.lathe(0, 0, 0, prof, col, PLASTER, n, sz=sz, jitter=.01); top = max(h for _, h in prof); low = min(h for _, h in prof)
    for j in range(i, len(s.v)):
        p = s.v[j]; a = np.arctan2(p[0], p[2]); k = (top - p[1]) / (top - low); w = sin(a * folds) * k; s.v[j] = p * (1 + .055 * w, 1, 1 + .055 * w); s.c[j] = s.c[j] * (1 - .16 * max(0, -w) * 1.6)
    if trim: r = prof[0][0] if prof[0][1] == low else prof[-1][0]; s.lathe(0, 0, 0, [(r * 1.0, low), (r * 1.05, low + .012), (r * .99, low + .03)], C, METAL, n, sz=sz)
def collar(s, y, r, w=.05, sz=.8, studs=9):
    s.lathe(0, 0, 0, [(r * .55, y + .028), (r * .8, y + .02), (r + w, y - .035), (r + w * .9, y - .05), (r * .7, y - .01)], C, METAL, 22, sz=sz)
    for k in range(studs): a = -1.4 + 2.8 * k / (studs - 1); s.blob(sin(a) * (r + w * .7), y - .024, cos(a) * (r + w * .7) * sz, .011, B, GLOW if k == studs // 2 else METAL, 1, 6)

s = make("Folk Strider"); q0 = len(s.v)
for q in (-1, 1): s.loft([(q * .05, .46, 0), (q * .07, .26, .05), (q * .065, .1, -.03), (q * .07, .015, 0), (q * .075, .008, .08)], [.045, .034, .022, .02, (.028, .012)], A, PLAIN, 10, fine=3, cols=[A, A, AD, A, AD])
robe(s, [(.135, .3), (.115, .42), (.085, .54), (.1, .64), (.105, .7), (.06, .745)]); collar(s, .74, .075)
for q in (-1, 1): arm(s, q, [(.09, .7, 0), (.17, .58, -.01), (.16, .45, .07), (.1, .4, .15)], .024, 4)
s.loft([(0, .72, 0), (0, .8, .0), (0, .86, .02)], [.036, .03, .034], A, PLAIN, 10, fine=3); i = len(s.v); s.loft([(0, .8, .07), (0, .85, .085), (0, .91, .04), (0, .97, -.04), (0, .99, -.12)], [(.022, .02), (.05, .045), (.062, .058), (.05, .045), (.012, .012)], A, PLAIN, 16, fine=4); paint(s, i, coat('back', 5, 0, .5))
for q in (-1, 1): eye(s, q * .042, .885, .075, .021); s.loft([(q * .045, .93, -.01), (q * .08, .98, -.06), (q * .07, 1.0, -.13)], [.01, .007, .002], C, PLAIN, 6, fine=3)
s.rod((0, .845, .118), (0, .843, .124), .012, INK, PLAIN)

s = make("Folk Winged")
for q in (-1, 1):
    s.loft([(q * .045, .42, 0), (q * .06, .3, .06), (q * .055, .14, -.04), (q * .055, .015, .0)], [.04, .028, .014, .014], A, FUR, 8, fine=3, cols=[A, A, C, C])
    for t in (-1, 0, 1): s.loft([(q * .055, .02, 0), (q * .055 + t * .03, .004, .07)], [.01, .003], C, METAL, 5)
    s.loft([(q * .055, .02, 0), (q * .055, .004, -.045)], [.01, .003], C, METAL, 5)
    s.loft([(q * .07, .68, -.04), (q * .2, .84, -.1), (q * .3, .74, -.13)], [.024, .02, .012], A, FUR, 8, fine=3)
    for k in range(11): f = k / 10; b = np.array((q * (.1 + .2 * f), .72 + .1 * sin(f * 2.6), -.08 - .05 * f)); e = np.array((q * (.13 + .22 * f), .2 + .14 * f, -.15 - .02 * f)); s.loft([b, (b + e) / 2 + (q * .02, 0, -.03), e], [(.014, .005), (.026, .005), (.006, .002)], A, FUR, 6, fine=2, up=(0, 0, 1), cols=[A, AB if k % 2 else A, B])
i = len(s.v); s.loft([(0, .38, -.03), (0, .46, 0), (0, .58, .025), (0, .69, .0), (0, .78, .0)], [(.05, .05), (.08, .075), (.09, .09), (.06, .06), (.032, .034)], A, FUR, 16, fine=4); paint(s, i, coat('spots', 40, .5, .5))
s.lathe(0, 0, 0, [(.1, .35), (.092, .44), (.083, .5)], B, PLASTER, 20, sz=.95); collar(s, .725, .058, .04, 1)
for q in (-1, 1): arm(s, q, [(.075, .66, .03), (.12, .55, .08), (.06, .5, .16)], .016, 3)
s.loft([(0, .8, -.05), (0, .84, .0), (0, .84, .05), (0, .815, .09), (0, .77, .155)], [(.03, .03), (.055, .055), (.05, .045), (.022, .024), (.004, .005)], A, FUR, 14, fine=4, cols=[A, A, A, C, C])
for q in (-1, 1): eye(s, q * .046, .855, .045, .019)
for k in range(5): a = -.7 + k * .35; s.loft([(sin(a) * .02, .885, .0), (sin(a) * .06, .885 + .06 * cos(a), -.05), (sin(a) * .1, .885 + .1 * cos(a), -.12)], [(.006, .004), (.013, .004), (.003, .002)], B, FUR, 6, fine=3)

s = make("Folk Cephalid")
for k in range(8):
    a = tau * (k + .5) / 8; o = np.array((sin(a), 0, cos(a))); w = np.array((cos(a), 0, -sin(a))) * .05 * (-1) ** k
    s.loft([o * .05 + (0, .4, 0), o * .13 + (0, .27, 0), o * .16 + w + (0, .1, 0), o * .24 + w * 2 + (0, .025, 0), o * .32 + w + (0, .02, 0), o * .33 - w * .5 + (0, .045, 0)], [.055, .044, .032, .022, .013, .004], A, PLAIN, 10, fine=4, cols=[A, A, AB, A, AB, B])
    for j in range(5): f = j / 4; s.blob(*(o * (.17 + .13 * f) + w * (1 + f * .6) + (0, .075 - .05 * f, 0) + o * .024), .009 - .001 * j, C, PLAIN, .6, 6)
s.lathe(0, 0, 0, [(.13, .3), (.115, .4), (.09, .5), (.075, .56)], B, PLASTER, 24, sz=.95); collar(s, .56, .07, .04, 1)
i = len(s.v); s.loft([(0, .52, .02), (0, .6, .035), (0, .7, .02), (0, .82, -.04), (0, .93, -.12), (0, .97, -.2)], [(.07, .06), (.1, .085), (.115, .1), (.12, .115), (.08, .08), (.01, .01)], A, PLAIN, 20, fine=4); paint(s, i, coat('spots', 34, .6))
for q in (-1, 1):
    eye(s, q * .088, .68, .075, .032); s.loft([(q * .1, .8, -.05), (q * .19, .84, -.1), (q * .23, .8, -.17)], [(.04, .008), (.05, .006), (.01, .002)], B, PLAIN, 8, fine=3); arm(s, q, [(.08, .5, .03), (.19, .46, .07), (.2, .38, .16), (.14, .4, .22)], .018, 2)
for k in range(5): x = (k - 2) * .024; s.loft([(x, .6, .105), (x * 1.5, .53, .14), (x * 1.3, .45, .13), (x * 1.7, .41, .15)], [.013, .011, .008, .003], AC, PLAIN, 6, fine=3)

s = make("Folk Mantid"); i = len(s.v)
s.loft([(0, .3, -.42), (0, .35, -.32), (0, .4, -.18), (0, .42, -.06), (0, .46, 0)], [(.02, .02), (.08, .07), (.105, .09), (.06, .055), (.05, .05)], A, METAL, 16, fine=4); paint(s, i, coat('bands', 38)); s.loft([(0, .42, -.02), (0, .55, .02), (0, .68, .015), (0, .78, .03)], [(.05, .05), (.06, .055), (.085, .06), (.03, .03)], A, METAL, 14, fine=4)
for q in (-1, 1):
    for z in (-.03, -.12): s.loft([(q * .05, .42, z), (q * .2, .54, z * 1.6 + .02), (q * .24, .24, z * 2.2 + .03), (q * .27, .005, z * 2.6 + .05)], [.024, .018, .013, .008], A, METAL, 8, fine=3, cols=[A, AB, A, C])
    s.loft([(q * .075, .7, .02), (q * .16, .54, .1), (q * .14, .7, .19)], [.022, .024, .016], A, METAL, 8, fine=3); s.loft([(q * .14, .7, .185), (q * .11, .6, .235), (q * .08, .48, .23)], [(.008, .02), (.007, .026), (.002, .004)], C, METAL, 6, fine=3)
    arm(s, q, [(.05, .6, .05), (.1, .5, .12), (.05, .46, .18)], .012, 2, code=METAL); s.loft([(q * .03, .7, -.04), (q * .1, .56, -.16), (q * .1, .38, -.38)], [(.045, .006), (.07, .005), (.01, .002)], B, PLAIN, 8, fine=3)
    s.loft([(q * .08, .72, .0), (q * .12, .73, .0), (q * .15, .69, .0)], [(.05, .012), (.05, .012), (.02, .006)], B, METAL, 8, fine=2)
collar(s, .74, .04, .035, 1, 7); s.loft([(0, .8, .02), (0, .85, .035), (0, .84, .07), (0, .78, .11)], [(.05, .03), (.085, .04), (.07, .04), (.012, .012)], A, METAL, 14, fine=4)
for q in (-1, 1): s.blob(q * .078, .865, .055, .036, B, GLOW, 1.15, 14); s.loft([(q * .025, .885, .06), (q * .06, .98, .1), (q * .13, 1.03, .06)], [.007, .005, .002], C, PLAIN, 6, fine=3); s.loft([(q * .03, .79, .1), (q * .035, .755, .12), (q * .01, .74, .125)], [.009, .007, .002], C, METAL, 6, fine=2)
s.dot(0, .875, .075, .01, INK)

s = make("Folk Saurian")
for q in (-1, 1):
    s.loft([(q * .06, .46, -.01), (q * .1, .3, .06), (q * .09, .13, -.05), (q * .095, .02, .0), (q * .1, .012, .07)], [(.07, .09), .055, .034, .032, (.042, .018)], A, PLAIN, 11, fine=3, cols=[A, A, A, AD, AD])
    for t in (-1, 0, 1): s.loft([(q * .1 + t * .024, .018, .08), (q * .1 + t * .036, .004, .125)], [.012, .002], C, METAL, 5)
i = len(s.v); s.loft([(0, .48, -.06), (0, .34, -.18), (0, .16, -.3), (0, .06, -.44), (0, .05, -.58)], [.085, .065, .045, .028, .006], A, PLAIN, 14, fine=4); s.loft([(0, .4, -.02), (0, .5, 0), (0, .62, .01), (0, .72, .0), (0, .8, .03)], [(.09, .08), (.115, .1), (.125, .1), (.09, .08), (.055, .055)], A, PLAIN, 18, fine=4); paint(s, i, coat('bands', 30))
for k in range(12): f = k / 11; p = [(0, .8, -.035), (0, .7, -.085), (0, .58, -.1), (0, .47, -.13), (0, .34, -.235), (0, .2, -.32), (0, .1, -.42)]; t = f * 5.99; a, b = np.array(p[int(t)]), np.array(p[int(t) + 1]); c = a + (b - a) * (t % 1); h = .05 * sin(pi * (k + 2) / 14); s.loft([c, c + (0, h * .5, -h)], [(.007, .02), .002], B, METAL, 5)
s.lathe(0, 0, 0, [(.15, .28), (.135, .4), (.125, .5)], B, PLASTER, 24, sz=.85); s.lathe(0, 0, 0, [(.13, .475), (.136, .49), (.13, .51)], C, METAL, 24, sz=.86); s.loft([(-.1, .73, .05), (0, .6, .115), (.11, .5, .07)], [(.022, .006)] * 3, B, PLAIN, 6, fine=3); collar(s, .755, .085, .04, .9, 7)
for q in (-1, 1): arm(s, q, [(.11, .7, 0), (.19, .56, .0), (.17, .45, .11)], .034, 3)
i = len(s.v); s.loft([(0, .84, -.06), (0, .88, .0), (0, .865, .08), (0, .835, .15), (0, .82, .185)], [(.04, .035), (.075, .06), (.055, .045), (.04, .03), (.015, .012)], A, PLAIN, 16, fine=4); paint(s, i, coat('back', 5, 0, .7)); s.loft([(0, .81, .02), (0, .8, .1), (0, .805, .17)], [(.05, .02), (.04, .016), (.018, .008)], AC, PLAIN, 10, fine=3)
for q in (-1, 1): eye(s, q * .06, .895, .045, .018); s.loft([(q * .045, .925, .0), (q * .075, .965, -.05), (q * .07, .97, -.11)], [.016, .011, .002], C, METAL, 7, fine=3)

s = make("Folk Fungal"); r = s.rng; i = len(s.v); s.loft([(0, 0, 0), (0, .05, 0), (0, .25, .0), (0, .45, .01), (0, .62, .0), (0, .7, 0)], [.15, .115, .085, .08, .07, .05], AC, PLAIN, 18, fine=4); paint(s, i, coat('net', 24, .1, .4))
for k in range(9): a = tau * k / 9 + .2; o = np.array((sin(a), 0, cos(a))); s.loft([o * .09 + (0, .07, 0), o * .16 + (0, .025, 0), o * (.22 + .03 * (k % 3)) + (0, .0, 0)], [.03, .02, .004], AC, PLAIN, 7, fine=3)
s.lathe(0, 0, 0, [(.02, .66), (.12, .665), (.235, .69), (.255, .71), (.235, .77), (.17, .84), (.08, .885), (.001, .895)], A, PLAIN, 30, jitter=.02)
for k in range(30): a = tau * k / 30; o = np.array((sin(a), 0, cos(a))); s.loft([o * .07 + (0, .655, 0), o * .15 + (0, .662, 0), o * .235 + (0, .69, 0)], [(.003, .02), (.003, .022), (.002, .006)], C, PLAIN, 5, fine=2)
for k in range(22): a = k * 2.4; f = ((k + .5) / 22) ** .5; q = .215 * f; s.blob(sin(a) * q, .705 + .185 * (1 - f ** 2.6), cos(a) * q, .012 + .016 * r.random(), B, GLOW if k % 4 == 0 else PLAIN, .55, 8)
for y, q, a in ((.24, .15, 1.9), (.33, .13, -1.7), (.14, .16, 3.3)): s.lathe(sin(a) * .07, y, cos(a) * .07, [(.01, -.01), (q * .6, 0), (q * .55, .02), (.001, .04)], AB, PLAIN, 14)
s.lathe(0, 0, 0, [(.115, .3), (.1, .4), (.088, .5)], B, PLASTER, 22); collar(s, .55, .078, .035, 1, 9)
for q in (-1, 1): arm(s, q, [(.07, .47, .02), (.17, .4, .05), (.18, .28, .13)], .022, 4); eye(s, q * .036, .605, .068, .017)
eye(s, 0, .642, .062, .012); s.rod((-.018, .565, .078), (.018, .565, .078), .005, INK, PLAIN)

s = make("Folk Crystalline"); r = s.rng; s.hard = True
def shard(p, d, L, w, col, code=METAL):
    p, d = np.array(p, float), np.array(d, float); d /= np.linalg.norm(d); s.loft([p, p + d * L * .1, p + d * L * .78, p + d * L], [w * .7, w, w * .82, w * .04], A, code, 6, smooth=False, cols=[AD, A, col, C], jitter=.12)
for k in range(8): a = tau * k / 8; shard((sin(a) * .05, .0, cos(a) * .05), (sin(a) * .9, 1.0, cos(a) * .9), r.uniform(.18, .27), .034, AB)
shard((0, .02, 0), (0, 1, 0), .6, .078, AB)
for k in range(7): a = tau * k / 7 + .3; shard((sin(a) * .045, .3, cos(a) * .04), (sin(a) * .42, 1, cos(a) * .42), r.uniform(.28, .36), .035, B if k % 2 else AB)
for q in (-1, 1):
    shard((q * .08, .58, .0), (q * .9, .5, -.1), .2, .036, B); shard((q * .11, .56, .02), (q * .7, -1, .25), .19, .03, AB); shard((q * .17, .39, .07), (-q * .25, -.4, 1), .17, .024, B)
    for t in (-1, 0, 1): shard((q * .145, .345, .2), (t * .4 - q * .1, -.2, 1), .07, .009, C)
shard((0, .64, .01), (0, 1, .08), .26, .062, B)
for k in range(5): a = -1 + k * .5; shard((sin(a) * .04, .79, -.03), (sin(a), 1.0, -.45), .2 - .04 * abs(k - 2), .021, B if k % 2 else AB)
s.blob(0, .53, .085, .032, B, GLOW, 1, 10); s.lathe(0, 0, 0, [(.115, .43), (.122, .445), (.115, .46)], C, METAL, 20)
for q in (-1, 0, 1): s.blob(q * .03, .765 + .024 * (q == 0), .073 - .012 * abs(q), .0135, SHINE, GLOW, 1.4, 8)

s = make("Folk Colossus")
for q in (-1, 1): s.loft([(q * .09, .42, 0), (q * .125, .24, .02), (q * .125, .08, 0), (q * .13, .0, .02)], [.095, .078, .066, (.085, .09)], A, ROCK, 13, fine=3, cols=[A, A, AD, AD])
i = len(s.v); s.loft([(0, .34, 0), (0, .46, 0), (0, .6, .0), (0, .73, -.02), (0, .82, .0)], [(.14, .12), (.17, .145), (.215, .155), (.2, .13), (.09, .08)], A, ROCK, 20, fine=4); paint(s, i, coat('net', 22, .5, .6))
for q in (-1, 1):
    arm(s, q, [(.19, .74, -.01), (.3, .56, .0), (.27, .36, .1)], .058, 3, code=ROCK)
    for k in range(4): s.loft([(q * (.12 + .035 * k), .8 - .012 * k, -.03), (q * (.19 + .04 * k), .86 - .035 * k, -.04)], [(.045, .02), (.012, .004)], C, METAL, 7, up=(0, 0, 1))
    arm(s, q, [(.15, .56, .08), (.18, .45, .17), (.09, .42, .23)], .03, 3, code=ROCK)
s.lathe(0, 0, 0, [(.2, .2), (.19, .34), (.172, .47)], B, PLASTER, 28, sz=.88); s.lathe(0, 0, 0, [(.178, .45), (.186, .475), (.178, .5)], C, METAL, 28, sz=.88); s.blob(0, .475, .165, .032, B, GLOW, 1, 10); s.loft([(-.17, .78, .03), (-.02, .63, .15), (.16, .5, .12)], [(.034, .008)] * 3, B, PLAIN, 6, fine=3)
i = len(s.v); s.loft([(0, .8, .02), (0, .86, .045), (0, .91, .03), (0, .945, -.01)], [(.06, .06), (.082, .078), (.075, .072), (.02, .02)], A, ROCK, 16, fine=4); s.loft([(-.07, .895, .085), (0, .915, .108), (.07, .895, .085)], [.017, .021, .017], AD, ROCK, 8, fine=2); s.loft([(-.05, .835, .1), (0, .825, .125), (.05, .835, .1)], [.018, .022, .018], A, ROCK, 8, fine=2)
for q in (-1, 1): eye(s, q * .036, .876, .106, .015); s.loft([(q * .035, .83, .115), (q * .045, .87, .15)], [.011, .002], C, METAL, 6); s.loft([(q * .07, .9, .0), (q * .13, .93, .02), (q * .15, 1.0, .05)], [.024, .018, .003], C, METAL, 8, fine=3)
folk = len(S); pace(0)

# ---- plants. Red is leaf, green blossom or fruit, blue bark.
def trunk(s, p, r, n=7, cols=None): s.loft(p, r, C, WOOD, n, fine=2, cols=cols)
def ring(n, f=0): return [(tau * (k + f) / n, np.array((sin(tau * (k + f) / n), 0, cos(tau * (k + f) / n)))) for k in range(n)]

s = make("Xeno 0")  # Parasols, one above another, with ribs and a drooping lip.
trunk(s, [(0, 0, 0), (.05, .35, 0), (-.02, .75, .03), (.02, 1.15, 0)], [.075, .05, .042, .02])
for x, y, z, q in ((.01, 1.1, .0, .42), (.22, .78, .1, .27), (-.2, .62, -.1, .24)):
    if q < .4: trunk(s, [(0, y - .28, 0), (x * .6, y - .16, z * .6), (x, y, z)], [.03, .022, .016], 5)
    s.lathe(x, y, z, [(.02, -.03), (q * .55, -.015), (q * .97, -.1), (q, -.085), (q * .86, .02), (q * .45, .085), (.001, .11)], A, LEAF, 14, jitter=.1)
    for a, o in ring(7): s.loft([np.array((x, y - .11, z)) + o * q * .98, np.array((x, y - .11 - q * .3, z)) + o * q * 1.0], [.012, .003], B, LEAF, 4)
s = make("Xeno 1")  # A stem wound like a spring, with paddles all the way up.
p = [(.17 * (1 - k / 26) * sin(k * .62), k * .05, .17 * (1 - k / 26) * cos(k * .62)) for k in range(25)]; s.loft(p, [.06 - .0018 * k for k in range(25)], C, WOOD, 6)
for k in range(3, 25, 1): a = k * .62; o = np.array((sin(a), .25, cos(a))); L = .2 + .13 * sin(pi * k / 25); b = np.array(p[k]); s.loft([b, b + o * L * .6 + (0, .02, 0), b + o * L + (0, -.03, 0)], [(.014, .008), (.062, .01), (.012, .004)], A, LEAF, 5, cols=[AD, A, AB if k % 3 else B])
s = make("Xeno 2")  # Bladders on stalks, ripe ones flushed.
for k in range(7): a = k * 2.4; q = .03 + .034 * k; h = 1.2 - .1 * k; x, z = sin(a), cos(a); trunk(s, [(x * .03, 0, z * .03), (x * q * .6, h * .5, z * q * .6), (x * q * 1.5, h * .8, z * q * 1.5)], [.032, .02, .014], 5); s.lathe(x * q * 1.5, h * .78, z * q * 1.5, [(.012, 0), (.07, .035), (.115, .12), (.1, .2), (.05, .26), (.012, .3)], A, LEAF, 9, cols=None, jitter=.1); s.lathe(x * q * 1.5, h * .78 + .27, z * q * 1.5, [(.03, 0), (.05, .035), (.001, .05)], B, LEAF, 6)
s = make("Xeno 3")  # A fountain of long fronds from a swollen foot.
s.lathe(0, 0, 0, [(.11, 0), (.15, .08), (.13, .2), (.06, .32), (.04, .4)], C, WOOD, 10)
for k in range(15): a = k * 2.4; f = k / 15; o = np.array((sin(a), 0, cos(a))); h = 1.25 - .6 * f; d = .24 + .34 * f; s.loft([(0, .34, 0), o * d * .4 + (0, .34 + h * .55, 0), o * d * .95 + (0, .3 + h * .74, 0), o * d * 1.5 + (0, .25 + h * .4, 0)], [(.018, .01), (.04, .012), (.05, .01), (.005, .003)], A, LEAF, 5, fine=2, cols=[C, AD, A, B if k % 3 == 0 else A])
s = make("Xeno 4")  # Bent boughs hung with lamps.
trunk(s, [(0, 0, 0), (.02, .4, .02), (0, .8, 0), (0, 1.0, 0)], [.07, .05, .036, .02])
for k in range(8): a = k * 2.4; o = np.array((sin(a), 0, cos(a))); y = .5 + .065 * k; d = .38 - .02 * k; trunk(s, [(0, y, 0), o * d * .55 + (0, y + .22, 0), o * d + (0, y + .1, 0)], [.024, .016, .007], 5); s.lathe(*(o * d + (0, y - .1, 0)), [(.001, 0), (.055, .05), (.062, .11), (.03, .17), (.001, .2)], B if k % 2 else AB, LEAF, 8); s.loft([o * d * .5 + (0, y + .2, 0), o * d * .72 + (0, y + .3, 0), o * d * 1.05 + (0, y + .25, 0)], [(.03, .008), (.12, .014), (.02, .004)], A, LEAF, 7)
s = make("Xeno 5")  # Jointed columns with whorls of quills.
for x, z, h in ((0, 0, 1.35), (.2, .08, .95), (-.12, .17, .75)):
    trunk(s, [(x, 0, z), (x, h * .5, z), (x, h, z)], [.04, .032, .012], 6)
    for j in range(int(h * 5.2)):
        y = .14 + j * .19; L = (.27 - .1 * y / h) * (.6 + .4 * h)
        for a, o in ring(7, j * .5): b = np.array((x, y, z)); s.loft([b, b + o * L * .7 + (0, L * .25, 0), b + o * L + (0, L * .75, 0)], [.014, .012, .002], A, LEAF, 4, cols=[C, A, B if j % 2 else A])
s = make("Xeno 6")  # Folded heads like brain coral on a forked trunk.
trunk(s, [(0, 0, 0), (.02, .3, 0), (0, .5, 0)], [.1, .07, .06], 8); r = s.rng
for x, y, z, q in ((.2, .82, .06, .24), (-.18, .92, .1, .22), (0, 1.12, -.12, .25), (.02, .72, -.24, .16)):
    trunk(s, [(0, .46, 0), (x * .7, y * .8, z * .7), (x, y, z)], [.05, .036, .03], 5); i = len(s.v); s.lathe(x, y, z, [(.02, -q * .5)] + [(q * cos(t), q * .8 * sin(t)) for t in np.linspace(-.5, 1.35, 7)] + [(.001, q * .82)], A, LEAF, 14, jitter=.04)
    for j in range(i, len(s.v)): v = np.array(s.v[j]) - (x, y, z); a = np.arctan2(v[0], v[2]); w = sin(a * 7 + 9 * v[1] / q * .5); s.v[j] = np.array((x, y, z)) + v * (1 + .09 * w); s.c[j] = s.c[j] * (.72 + .28 * w) + BD * max(0, -w) * .35
s = make("Xeno 7")  # Flat fans standing at all angles.
trunk(s, [(0, 0, 0), (0, .3, 0), (.02, .55, 0)], [.07, .05, .04])
for k in range(5):
    a = k * 1.26; u = np.array((cos(a), 0, -sin(a))); w = np.array((sin(a), 0, cos(a))) * .14; b = np.array((0, .28 + .09 * k, 0)); q = .52 - .04 * k
    for j in range(6): t = -1.05 + j * .42; d = u * sin(t) + np.array((0, cos(t), 0)); s.loft([b, b + d * q * .55 + w * .7, b + d * q + w], [(.012, .006), (.052, .008), (.07, .006)], A, LEAF, 5, up=w, cols=[C, A, AB if (j + k) % 3 else B])
s = make("Xeno 8")  # Organ pipes, open at the top.
for k in range(11): a = k * 2.4; q = .075 * k ** .5; h = 1.25 * (1 - k * .068); x, z = sin(a) * q, cos(a) * q; w = .058 - .002 * k; s.lathe(x, 0, z, [(w * .8, 0), (w, h * .3), (w * .85, h * .7), (w * 1.3, h * .95), (w * 1.75, h), (w * 1.3, h * .97), (w * .5, h * .85)], A, LEAF, 8, jitter=.08); s.lathe(x, h * .9, z, [(w * .7, 0), (w * .5, .12), (.001, .16)], B, LEAF, 6)
s = make("Xeno 9")  # Curled croziers, like the heads of ferns the size of trees.
for k in range(7):
    a = k * 2.4; o = np.array((sin(a), 0, cos(a))); h = 1.15 - .1 * k; d = .05 + .035 * k; pts = [o * d * .3, o * d + (0, h * .5, 0), o * d * 1.6 + (0, h * .85, 0)]; c = o * (d * 1.6 + .11) + (0, h * .85, 0)
    pts += [c + (o * -cos(t) + np.array((0, sin(t), 0))) * .11 * (1 - t / 9) for t in np.linspace(.5, 7, 11)]; s.loft(pts, [.04, .032, .028] + [.028 - .0018 * j for j in range(11)], A, LEAF, 5, cols=[C, AD, A] + [A] * 6 + [AB] * 3 + [B] * 2)
    for j in range(4): b = o * d * (.7 + .25 * j) + np.array((0, h * (.35 + .15 * j), 0)); u = np.array((cos(a), .3, -sin(a))); [s.loft([b, b + u * (e, 1, e) * .15], [(.034, .007), (.005, .003)], A, LEAF, 5) for e in (-1, 1)]
s = make("Xeno 10")  # Globes of needles on bare stems.
for x, z, h, q in ((0, 0, 1.0, .3), (.24, .1, .66, .2), (-.16, .2, .5, .17)):
    trunk(s, [(x * .3, 0, z * .3), (x * .8, h * .5, z * .8), (x, h, z)], [.04, .026, .02], 6); s.blob(x, h, z, q * .42, AD, LEAF, 1, 9); n = int(130 * q)
    for k in range(n): y = 1 - 2 * (k + .5) / n; a = k * 2.39996; o = np.array((cos(a) * (1 - y * y) ** .5, y, sin(a) * (1 - y * y) ** .5)); c = np.array((x, h, z)); s.loft([c + o * q * .35, c + o * q * .7, c + o * q], [.024, .017, .003], A, LEAF, 4, cols=[AD, A, B if k % 3 == 0 else A])
s = make("Xeno 11")  # Arches rooted at both ends, hung with curtains.
for k in range(3):
    a = k * 1.05 + .2; u = np.array((sin(a), 0, cos(a))); h = 1.2 - .2 * k; w = .34 + .06 * k; pts = [u * w * cos(t) + (0, h * sin(t) ** .8, 0) for t in np.linspace(.0001, pi - .0001, 11)]; s.loft(pts, [.05, .044, .036, .032, .03, .028, .03, .032, .036, .044, .05], C, WOOD, 6)
    for j in range(1, 10): b = pts[j]; L = (.22 + .1 * (j % 3)) * min(1, b[1]); s.loft([b, b - (0, L * .5, 0) + u * .02, b - (0, L, 0)], [(.045, .01), (.05, .008), (.008, .004)], A, LEAF, 5, cols=[AD, A, B if j % 2 else AB])

s = make("Bloom 0")  # A star flower with a lit heart.
s.loft([(0, 0, 0), (.02, .4, 0), (0, .8, .02)], [.03, .024, .03], A, LEAF, 6, fine=2)
for a, o in ring(7): s.loft([(0, .8, .02), o * .24 + (0, .92, 0), o * .42 + (0, .8, 0)], [(.03, .012), (.085, .012), (.008, .004)], B, LEAF, 6, fine=2, cols=[C, B, B])
for a, o in ring(5, .3): s.loft([(0, .05, 0), o * .22 + (0, .24, 0), o * .4 + (0, .08, 0)], [(.02, .01), (.06, .01), (.006, .004)], A, LEAF, 5)
s.blob(0, .86, .02, .07, SHINE, GLOW, .8, 9)
s = make("Bloom 1")  # Pitchers with lids.
for x, z, h in ((0, 0, .8), (.2, .1, .55), (-.17, .14, .6), (.02, -.2, .45)): s.lathe(x, 0, z, [(.02, 0), (.06, h * .2), (.1, h * .5), (.075, h * .8), (.13, h), (.1, h * .96), (.05, h * .7)], A, LEAF, 10); s.lathe(x, h, z, [(.13, -.005), (.142, .008), (.125, .012)], B, LEAF, 10); s.loft([(x, h, z - .11), (x, h + .14, z - .07), (x, h + .15, z + .1)], [(.03, .01), (.1, .012), (.02, .006)], B, LEAF, 6, fine=2)
s = make("Bloom 2")  # Waving arms with bright tips.
s.lathe(0, 0, 0, [(.2, 0), (.17, .12), (.2, .24), (.05, .25)], AD, LEAF, 12)
for k in range(19): a = k * 2.4; o = np.array((sin(a), 0, cos(a))); d = .045 * k ** .5; s.loft([o * d + (0, .22, 0), o * d * 1.8 + (0, .5, 0), o * d * 2.5 + (0, .78 - .02 * k, 0)], [.026, .021, .024], A, LEAF, 5, fine=2, cols=[AD, A, B])
s = make("Bloom 3")  # A bush of beads.
for k in range(17): a = k * 2.4; q = .085 * k ** .5; h = .62 - .02 * k; x, z = sin(a) * q, cos(a) * q; s.blob(x, h * .6, z, .1, A if k % 3 else AD, LEAF, 1, 7); s.blob(x * 1.1, h * .6 + .1, z * 1.1, .038, B, LEAF, 1, 6)

K = {}
if __name__ == '__main__':
    if '--fast' not in sys.argv: shade(os.path.abspath(__file__), S[:folk]); bake(S[folk:], 10)
    for i, s in enumerate(S):
        v = np.array(s.v); h = v[:, 1].max()
        # Beasts and peoples shrink to the size of a map figure, so that fur and grain keep the scale they have at home.
        k = 1.0 if i >= folk else (.06 if i >= beasts else .06 * {"Bearer": 1.5, "Tuft": .8}.get(s.name, 1) / max(h, 1.))
        s.v = [p * k for p in v]; s.u2 = [(a * k, b * k if u[1] == HEAD else b) for (a, b), u in zip(s.u2, s.u)]
    print({s.name: s.tris() for s in S}, sum(s.tris() for s in S))
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/aliens.glb"), S)
