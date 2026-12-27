"""The pieces that life among the stars is put together from. Run: python tools/alien_parts.py. Writes art/alien_parts.glb.

src/kindred.gd joins them into beasts and plants, a few thousand kinds of each, so that a world need not borrow its
animals from the next one. Red is hide or leaf, green the second colour, blue horn, belly or bark, as in tools/aliens.py.
Bodies lie along z round the origin. Heads and tails start at the origin and lead away from it, forward and back. A limb
stands from its hip at (0, 1, 0) to the ground. What sits on a back covers z from -.5 to .5. Stems are one unit tall and
crowns are about one unit wide. The sockets are listed in src/kindred.gd and have to agree with the shapes here.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from living import *
pace(.35)
S = []
def ch(a, b=0, c=0):
    x = np.array([a, b, c], float); return np.where(x <= .0031308, x * 12.92, 1.055 * np.maximum(x, 1e-9) ** (1 / 2.4) - .055)
A, B, C = ch(1), ch(0, 1), ch(0, 0, 1)
AD, BD, CD, INK, AC, AB, BC = ch(.5), ch(0, .5), ch(0, 0, .5), ch(.02, 0, .02), ch(.45, 0, .55), ch(.5, .5), ch(0, .5, .5)
def make(name, seed=1): s = Living(name, seed); S.append(s); return s
def V(*p): return np.array(p, float)
def ring(n, f=0): return [(tau * (k + f) / n, V(sin(tau * (k + f) / n), 0, cos(tau * (k + f) / n))) for k in range(n)]
def ball(n):
    for k in range(n): y = 1 - 2 * (k + .5) / n; a = k * 2.39996; yield k, V(cos(a) * (1 - y * y) ** .5, y, sin(a) * (1 - y * y) ** .5)
def eye(s, x, y, z, r, col=B):
    s.blob(x, y, z, r, INK, METAL, 1, 8); s.blob(x + (r * .32 if x > 0 else -r * .32 if x < 0 else 0), y + r * .1, z + r * .42, r * .72, col, GLOW, 1, 7)
def coat(s, start, kind, k=9.):
    """Bands, spots, a net or a dark back over a pale belly."""
    for i in range(start, len(s.v)):
        x, y, z = s.v[i]; n = s.n[i]; g = sin(x * 13 + z * 5) * sin(y * 11 + 1) * sin(z * 9 + 2)
        m = {'bands': sin(z * k + y * k * .35 + g), 'spots': sin(x * k * 1.3 + g) * sin(y * k * 1.1 + 1) * sin(z * k) * 2.2 - .2, 'net': 1 - 5 * abs(sin(z * k + g) * sin((abs(x) + y) * k * .8)), 'back': (n[1] - .35) * 3}[kind]
        m = min(1, max(0, m * 2.2)); low = min(1, max(0, -n[1] * 1.6 - .35)) * .8; c = s.c[i] * (1 - m) + BD * m; s.c[i] = np.clip(c * (1 - low) + AC * low * .9, 0, 1)
def trunk(s, pts, radii, code=FUR, n=14, kind='back', k=9): i = len(s.v); s.loft(pts, radii, A, code, n, fine=4); coat(s, i, kind, k)

# ---- bodies
s = make("Body 0"); trunk(s, [(0, 0, -.74), (0, .04, -.6), (0, .02, -.1), (0, .03, .35), (0, .08, .6), (0, .1, .74)], [(.06, .06), (.24, .24), (.35, .33), (.31, .3), (.2, .2), (.08, .08)], FUR, 18, 'net', 8)
s = make("Body 1"); trunk(s, [(0, .02, -1.12), (0, 0, -.8), (0, 0, -.2), (0, .02, .4), (0, .05, .85), (0, .08, 1.12)], [(.05, .05), (.17, .16), (.24, .21), (.25, .22), (.17, .16), (.06, .06)], PLAIN, 16, 'bands', 11)
s = make("Body 2"); s.lathe(0, 0, 0, [(.02, -.16), (.42, -.13), (.6, -.03), (.64, .03), (.5, .13), (.26, .2), (.001, .22)], A, PLAIN, 24, jitter=.02); coat(s, 0, 'spots', 9)
for a, o in ring(16): s.loft([o * .56, o * .7 + V(0, -.02, 0), o * .76 + V(0, -.09, 0)], [(.1, .02), (.09, .016), (.02, .006)], B if int(a * 9) % 2 else AB, PLAIN, 6, fine=2, up=o)
s = make("Body 3"); trunk(s, [(0, -.1, -.72), (0, .02, -.56), (0, .2, -.14), (0, .16, .24), (0, .0, .52), (0, -.06, .66)], [(.06, .06), (.25, .25), (.36, .42), (.33, .37), (.2, .21), (.08, .08)], FUR, 18, 'spots', 10)
s = make("Body 4"); trunk(s, [(0, .02, -.95), (0, .04, -.7), (0, .03, -.42), (0, 0, -.14), (0, .02, .12), (0, .06, .42), (0, .08, .62)], [(.03, .03), (.21, .19), (.26, .23), (.08, .08), (.18, .17), (.2, .19), (.07, .07)], METAL, 16, 'bands', 15)
s = make("Body 5"); trunk(s, [(0, -.42, -.3), (0, -.3, -.16), (0, .0, -.04), (0, .36, .04), (0, .62, .1), (0, .76, .12)], [(.06, .06), (.26, .26), (.29, .28), (.2, .2), (.13, .13), (.06, .06)], FUR, 18, 'spots', 11)
s = make("Body 6")
for k in range(6): z = -.8 + k * .32; w = .15 + .12 * sin(pi * (k + 1) / 7); i = len(s.v); s.loft([(0, 0, z - .2), (0, .02, z - .06), (0, .02, z + .08), (0, 0, z + .2)], [(w * .55, w * .5), (w * 1.05, w), (w * .95, w * .92), (w * .5, w * .45)], A if k % 2 else AB, METAL, 14, fine=2); coat(s, i, 'back')
s = make("Body 7"); s.blob(0, -.02, 0, .5, AD, PLAIN, .5, 18)
for q in range(5):
    r = .62 * cos(q / 5 * pi / 2 * .93); y = -.04 + .42 * sin(q / 5 * pi / 2); n = [13, 11, 9, 6, 3][q]
    for a, o in ring(n, .5 * (q % 2)): p = o * r + V(0, y, 0); w = r * 3.0 / n; s.loft([p + o * .06 - V(0, .05, 0), p + V(0, .02, 0), p - o * .15 + V(0, .1 + .04 * q, 0)], [(w * .72, .02), (w * .92, .04), (w * .4, .025)], A, METAL, 8, fine=2, up=o, cols=[B if q % 2 else AB, A, AD])
s = make("Body 8")  # A cluster of gas bags in a net of cords.
for x, y, z, r in ((0, .1, 0, .4), (.24, -.05, .3, .24), (-.25, -.04, .24, .22), (.2, -.06, -.32, .23), (-.2, -.03, -.34, .25)): i = len(s.v); s.blob(x, y, z, r, A, PLAIN, .95, 18); coat(s, i, 'spots', 13)
for a, o in ring(8): s.loft([o * .3 + V(0, -.26, 0), o * .5 + V(0, .0, 0), o * .32 + V(0, .4, 0), V(0, .5, 0)], [.014, .02, .016, .01], C, PLAIN, 6, fine=3)
s = make("Body 9")  # A wedge of a body on a keel, broad in front.
trunk(s, [(0, .1, -.9), (0, .06, -.6), (0, .0, -.1), (0, -.02, .34), (0, .04, .6), (0, .08, .7)], [(.03, .05), (.11, .17), (.27, .25), (.42, .26), (.3, .19), (.1, .08)], ROCK, 16, 'net', 7)
for q in (-1, 1): s.loft([(q * .3, .1, .5), (q * .46, .16, .2), (q * .34, .16, -.3), (q * .1, .16, -.74)], [(.05, .03), (.07, .04), (.05, .03), (.01, .01)], C, METAL, 8, fine=3)

# ---- heads
s = make("Head 0"); s.loft([(0, 0, -.1), (0, .02, .1), (0, -.06, .3), (0, -.34, .42), (0, -.6, .38), (0, -.7, .5)], [.17, .19, .14, .08, .05, .06], A, FUR, 12, fine=4, cols=[A, A, AB, A, AD, B])
for a in range(4): t = -.9 + a * .6; eye(s, sin(t) * .19, .14 + cos(t) * .05, .12 + .05 * cos(t), .045)
s = make("Head 1"); s.loft([(0, 0, -.1), (0, .02, .1), (0, -.03, .34), (0, -.08, .5)], [(.15, .14), (.24, .13), (.32, .065), (.17, .025)], A, PLAIN, 14, fine=4, cols=[A, A, AB, AD])
for q in (-1, 1): eye(s, q * .19, .12, .14, .05); eye(s, q * .24, .07, .24, .03); s.loft([(q * .22, -.09, .26), (q * .32, -.11, .46), (q * .12, -.12, .6)], [.035, .026, .006], C, METAL, 7, fine=3)
s = make("Head 2"); s.loft([(0, -.04, -.1), (0, .18, .06), (0, .3, .14)], [.13, .1, .1], A, FUR, 10, fine=3); s.loft([(0, .3, .02), (0, .34, .18), (0, .28, .38), (0, .2, .56)], [(.09, .1), (.14, .13), (.1, .08), (.03, .02)], A, FUR, 12, fine=4, cols=[A, A, AC, C])
for k in range(7): a = -1.1 + k * .366; s.loft([(sin(a) * .06, .42, .08), (sin(a) * .2, .42 + cos(a) * .24, -.08), (sin(a) * .28, .42 + cos(a) * .38, -.32)], [(.014, .05), (.012, .075), (.002, .018)], B, PLAIN, 6, fine=3, cols=[A, B, AB])
for q in (-1, 1): eye(s, q * .12, .37, .24, .045)
s = make("Head 3")  # Four jaws that open like a flower.
s.loft([(0, 0, -.1), (0, .02, .08), (0, .02, .22)], [.15, .18, .14], A, PLAIN, 12, fine=3)
for a, o in ring(4, .5): u = V(o[0], o[2], 0); s.loft([V(0, .02, .18) + u * .08, V(0, .02, .36) + u * .24, V(0, .02, .56) + u * .22], [(.11, .035), (.1, .03), (.012, .008)], A, PLAIN, 8, fine=3, up=u, cols=[A, AB, C]); [s.loft([V(0, .02, .3 + .08 * j) + u * (.17 + .02 * j), V(0, .02, .34 + .08 * j) + u * (.1 + .02 * j)], [.014, .003], C, METAL, 5) for j in range(3)]
s.blob(0, .02, .26, .075, B, GLOW, 1, 9)
for a, o in ring(6): eye(s, o[0] * .18, .02 + o[2] * .18, .1, .028)
s = make("Head 4"); s.loft([(0, 0, -.1), (0, .0, .1), (0, -.04, .28)], [(.18, .15), (.17, .13), (.08, .05)], AC, PLAIN, 12, fine=3)
for x, h in ((-.2, .34), (-.07, .46), (.07, .46), (.2, .34)): s.loft([(x * .5, .06, .08), (x, h * .6, .12), (x * 1.2, h, .24)], [.045, .028, .034], AC, PLAIN, 7, fine=3, cols=[A, AC, A]); eye(s, x * 1.2, h + .02, .27, .055)
for q in (-1, 1): s.loft([(q * .06, -.06, .24), (q * .1, -.18, .36), (q * .02, -.24, .4)], [.03, .02, .004], C, METAL, 6, fine=2)
s = make("Head 5")  # A helm of bone with a slit of eyes.
s.loft([(0, -.02, -.12), (0, .1, .02), (0, .1, .2), (0, -.02, .38), (0, -.14, .42)], [(.14, .14), (.24, .22), (.23, .2), (.15, .13), (.05, .05)], C, METAL, 12, fine=3, cols=[A, C, C, BC, C])
for k in range(5): a = -.8 + k * .4; eye(s, sin(a) * .2, .06, .2 + .17 * cos(a), .032)
for q in (-1, 1): s.loft([(q * .16, .22, .06), (q * .36, .4, -.04), (q * .4, .66, .1), (q * .3, .78, .26)], [.06, .046, .028, .005], C, METAL, 8, fine=4)
s = make("Head 6"); s.loft([(0, 0, -.1), (0, .14, .02), (0, .16, .16), (0, .02, .36)], [(.09, .09), (.19, .1), (.23, .09), (.05, .04)], A, METAL, 12, fine=4, cols=[A, A, AB, AD])
for q in (-1, 1): s.blob(q * .2, .2, .12, .09, B, GLOW, 1.2, 12); s.loft([(q * .08, .22, .06), (q * .2, .52, -.02), (q * .36, .66, -.26)], [.018, .012, .003], B, PLAIN, 6, fine=3); s.loft([(q * .05, .02, .3), (q * .12, -.1, .4), (q * .02, -.16, .46)], [.026, .018, .003], C, METAL, 6, fine=3)
s = make("Head 7")  # A dark face under a lure of its own light.
s.loft([(0, 0, -.12), (0, .02, .08), (0, -.02, .28), (0, -.06, .4)], [(.18, .17), (.25, .21), (.22, .15), (.1, .05)], A, PLAIN, 14, fine=3, cols=[A, AD, A, AD]); s.loft([(0, .18, .02), (0, .46, .14), (0, .5, .38), (0, .38, .54)], [.03, .018, .013, .012], C, PLAIN, 6, fine=4); s.blob(0, .34, .56, .075, B, GLOW, 1, 10)
for k in range(8): a = -1 + k * .286; s.loft([(sin(a) * .19, -.06, .16 + .18 * cos(a)), (sin(a) * .22, -.18 + .03 * (k % 2), .18 + .22 * cos(a))], [.02, .003], C, METAL, 5)
for q in (-1, 1): eye(s, q * .16, .1, .24, .036)
s = make("Head 8"); s.blob(0, .04, .08, .2, A, FUR, .95, 16)
for k in range(11): a = -1.5 + k * .3; s.loft([(sin(a) * .1, -.02 + .04 * cos(k), .22), (sin(a) * .26, -.1, .36), (sin(a) * .32, -.26 + .05 * (k % 2), .38)], [.026, .018, .007], AC, PLAIN, 6, fine=3, cols=[A, AC, B])
for q in (-1, 0, 1): eye(s, q * .11, .15 + .04 * (q == 0), .2, .045)
s = make("Head 9")  # A long neck and very little at the end of it.
s.loft([(0, -.06, -.1), (0, .22, .08), (0, .58, .16), (0, .92, .18), (0, 1.08, .3)], [.15, .11, .08, .07, .09], A, FUR, 11, fine=4, cols=[A, A, AB, A, A]); s.loft([(0, 1.08, .2), (0, 1.09, .36), (0, 1.02, .54)], [(.08, .08), (.1, .085), (.045, .035)], A, FUR, 11, fine=3, cols=[A, AB, C])
for k in range(8): f = k / 7; s.loft([(0, .1 + f * .92, .0 + .15 * f), (0, .2 + f * .92, -.16 + .16 * f)], [(.012, .055), (.003, .012)], B, PLAIN, 6)
for q in (-1, 1): eye(s, q * .09, 1.13, .38, .034); s.loft([(q * .05, 1.15, .26), (q * .1, 1.32, .2)], [.018, .022], B, PLAIN, 6)
s = make("Head 10")  # Two heads on one yoke.
for q in (-1, 1): s.loft([(0, 0, -.1), (q * .12, .12, .06), (q * .24, .24, .2)], [.13, .095, .08], A, PLAIN, 10, fine=3); s.loft([(q * .24, .24, .12), (q * .27, .26, .28), (q * .28, .19, .48)], [(.08, .08), (.11, .09), (.04, .03)], A, PLAIN, 11, fine=3, cols=[A, AB, C]); eye(s, q * .34, .31, .3, .036); eye(s, q * .2, .31, .32, .036); s.loft([(q * .25, .32, .2), (q * .32, .48, .06), (q * .46, .52, -.08)], [.026, .018, .004], C, METAL, 6, fine=3)
s = make("Head 11"); s.loft([(0, 0, -.1), (0, .06, .1), (0, .06, .2)], [.15, .12, .1], A, PLAIN, 10, fine=2); s.loft([(-.48, .08, .16), (-.3, .1, .22), (0, .08, .24), (.3, .1, .22), (.48, .08, .16)], [(.05, .05), (.09, .06), (.1, .07), (.09, .06), (.05, .05)], A, PLAIN, 12, fine=3, up=(0, 1, 0), cols=[B, AB, A, AB, B])
for q in (-1, 1): eye(s, q * .49, .1, .17, .055); eye(s, q * .26, .15, .26, .026)

# ---- limbs, from (0, 1, 0) to the ground, standing out toward +x
s = make("Limb 0"); s.loft([(-.06, 1.1, 0), (.1, .62, 0), (.08, .2, 0), (.1, 0, .02)], [(.2, .24), .16, .13, .19], A, ROCK, 12, fine=3, cols=[A, A, AD, C])
s = make("Limb 1"); s.loft([(-.03, 1.06, 0), (.12, .7, -.06), (.08, .36, .04), (.14, .04, -.02), (.14, 0, .1)], [(.11, .14), (.08, .1), .055, .035, (.07, .03)], A, FUR, 10, fine=3, cols=[A, A, AB, AD, C])
s = make("Limb 2"); s.loft([(-.04, 1, 0), (.34, 1.22, -.03), (.62, .84, .02), (.7, .3, -.02), (.74, 0, .06)], [(.085, .1), .075, .058, .034, .012], A, METAL, 9, fine=3, cols=[A, AB, A, A, C])
s = make("Limb 3"); s.loft([(-.02, 1.08, -.06), (.1, .74, .28), (.09, .42, -.24), (.09, .1, .0), (.09, .02, .2)], [(.12, .2), (.09, .13), .05, .036, (.075, .03)], A, FUR, 10, fine=4, cols=[A, A, AB, AD, C])
for t in (-1, 0, 1): s.loft([(.09, .04, .14), (.09 + t * .09, .01, .36)], [.03, .006], C, METAL, 5)
s = make("Limb 4"); s.loft([(-.05, 1.05, 0), (.22, .8, .04), (.26, .36, -.08), (.44, .06, .02), (.66, .03, .14), (.76, .1, .1)], [.14, .11, .08, .055, .032, .01], A, PLAIN, 10, fine=4, cols=[A, A, AB, A, AB, B])
for j in range(5): f = j / 4; s.blob(.3 + .4 * f, .16 * (1 - f) + .02, .0 + .12 * f, .026 - .003 * j, C, PLAIN, .6, 6)
s = make("Limb 5"); s.loft([(-.04, 1.0, 0), (.24, .62, .0), (.4, .22, .02), (.62, .02, .04)], [(.1, .12), (.08, .16), (.05, .22), (.02, .16)], A, PLAIN, 10, fine=3, up=(1, 0, 0), cols=[A, A, AB, B])
s = make("Limb 6"); s.loft([(-.03, 1.02, 0), (.3, 1.06, .04), (.42, .56, .1), (.3, .0, .0)], [.1, .1, (.12, .1), .012], A, METAL, 9, fine=3, cols=[A, B, C, C]); s.loft([(.4, .7, .08), (.56, .46, .16), (.5, .26, .1)], [.05, .04, .006], C, METAL, 7, fine=2)
s = make("Limb 7"); s.loft([(-.05, 1.06, 0), (.08, .56, .02), (.08, .18, 0), (.1, 0, .06)], [(.16, .2), (.11, .13), (.1, .11), (.13, .1)], A, FUR, 10, fine=3)
for k in range(16): a = k * 2.4; y = .42 - .02 * k; o = V(sin(a), 0, cos(a)); s.loft([V(.08, y, 0) + o * .09, V(.08, y - .12, 0) + o * .15, V(.08, max(.0, y - .24), 0) + o * .17], [(.05, .02), (.045, .016), (.006, .004)], AB if k % 3 else B, FUR, 5, up=o)

# ---- tails, leading back from the origin
s = make("Tail 0"); s.loft([(0, 0, .08), (0, -.06, -.24), (0, -.2, -.6), (0, -.24, -.95), (0, -.14, -1.25)], [.12, .08, .05, .03, .008], A, PLAIN, 10, fine=3, cols=[A, B, A, B, A])
s = make("Tail 1"); s.loft([(0, 0, .08), (0, .02, -.3), (0, .08, -.6)], [.12, .075, .06], A, PLAIN, 10, fine=3); s.blob(0, .1, -.72, .16, C, METAL, .85, 9); [s.loft([V(0, .1, -.72) + o * .12, V(0, .1, -.72) + o * .27], [.045, .005], C, METAL, 5) for k, o in ball(11)]
s = make("Tail 2"); s.loft([(0, 0, .08), (0, .1, -.2)], [.11, .07], A, FUR, 10)
for k in range(9): a = -1.3 + k * .325; s.loft([(0, .08, -.16), (sin(a) * .3, .16 + cos(a) * .34, -.4), (sin(a) * .52, .12 + cos(a) * .66, -.62)], [(.02, .012), (.085, .012), (.06, .006)], B, PLAIN, 6, fine=3, up=(0, 0, 1), cols=[A, AB, B]); s.blob(sin(a) * .47, .13 + cos(a) * .6, -.565, .035, C, GLOW if k % 2 else PLAIN, 1, 6)
s = make("Tail 3"); s.loft([(0, 0, .08), (0, .02, -.36), (0, .1, -.7)], [.1, .06, .04], A, PLAIN, 9, fine=3); s.loft([(0, .06, -.56), (0, .3, -.86), (0, .52, -1.0)], [(.012, .09), (.012, .16), (.003, .02)], B, PLAIN, 6, fine=3, cols=[A, B, AB]); s.loft([(0, .06, -.56), (0, -.12, -.84), (0, -.24, -.96)], [(.012, .08), (.012, .12), (.003, .02)], B, PLAIN, 6, fine=3, cols=[A, B, AB])
s = make("Tail 4"); [s.loft([(0, 0, .06), (q * .1, .02, -.3), (q * .26, .18, -.66), (q * .16, .42, -.9)], [.08, .06, .034, .006], A, FUR, 9, fine=4, cols=[A, AB, A, B]) for q in (-1, 1)]
s = make("Tail 5"); p = [(0, 0, .08), (0, .06, -.3), (0, .36, -.56), (0, .72, -.5), (0, .86, -.24)]; s.loft(p, [.1, .08, .068, .056, .06], A, METAL, 10, fine=3, cols=[A, AB, A, AB, A]); s.loft([(0, .86, -.28), (0, .84, -.08), (0, .66, .06)], [.07, .045, .004], C, METAL, 8, fine=3)
s = make("Tail 6"); s.loft([(0, 0, .08), (0, .06, -.4), (0, .3, -.74), (0, .56, -.8)], [.09, .05, .028, .02], A, PLAIN, 8, fine=3, cols=[A, A, B, B]); s.lathe(0, .5, -.8, [(.02, 0), (.08, .05), (.1, .14), (.05, .24), (.001, .28)], B, GLOW, 9)

# ---- what a back carries
s = make("Back 0")
for k in range(11):
    z = -.5 + k * .1; h = .6 * sin(pi * (k + 1.4) / 13) ** .8; s.loft([(0, -.08, z), (0, h * .6, z - .03), (0, h, z - .1)], [(.018, .028), (.013, .02), (.003, .006)], C, METAL, 6, fine=2)
    if k < 10: s.loft([(0, -.06, z + .05), (0, h * .5, z + .03), (0, h * .86, z - .04)], [(.007, .055), (.005, .056), (.002, .04)], B, PLAIN, 6, fine=2, cols=[AD, B, AB])
s = make("Back 1")
for k in range(9):
    z = -.48 + k * .12
    for q in ((0,) if k % 2 else (-1, 1)): h = .34 - .05 * abs(k - 4); s.loft([(q * .1, -.06, z), (q * .15, h * .5, z - .03), (q * .16, h, z - .14)], [.05, .03, .004], C, METAL, 7, fine=2, cols=[A, C, C])
s = make("Back 2")
for k in range(8):
    z = -.45 + k * .13; h = .38 - .05 * abs(k - 3.5)
    for q in (-1, 1): s.loft([(q * .06, -.06, z), (q * .13, h * .6, z - .02), (q * .13, h, z - .06)], [(.018, .06), (.016, .1), (.004, .03)], B, METAL, 7, fine=3, cols=[A, B, AB])
s = make("Back 3"); r = s.rng
for k in range(30):
    a = r.random() * tau; q = r.random() ** .5; x, z = sin(a) * .26 * q, cos(a) * .5 * q; h = r.uniform(.12, .4); y = -.02 - .1 * q
    if k % 3: s.blob(x, y, z, r.uniform(.05, .1), (AB, B, BD)[k % 3], LEAF, .8, 7)
    else: s.loft([(x, y - .05, z), (x + .03, y + h * .6, z), (x + .02, y + h, z + .02)], [.02, .014, .012], C, PLAIN, 6, fine=2); s.lathe(x + .02, y + h - .02, z + .02, [(.01, 0), (.08, .005), (.06, .04), (.001, .055)], B, GLOW if k % 2 else LEAF, 9)
s = make("Back 4")  # Rows of soft fans that breathe.
for k in range(6):
    z = -.44 + k * .17
    for q in (-1, 1): s.loft([(q * .1, -.04, z), (q * .3, .22, z - .05), (q * .44, .34, z - .16)], [(.03, .012), (.09, .01), (.012, .004)], B, PLAIN, 8, fine=3, up=(0, 0, 1), cols=[A, B, AB])
s = make("Back 5")  # Sacs of gas that swell and shine.
for x, y, z, q in ((0, .16, -.1, .24), (.13, .08, .24, .16), (-.14, .08, .22, .15), (.12, .06, -.38, .14), (-.13, .07, -.36, .15)): s.blob(x, y, z, q, AB, PLAIN, 1, 16); s.blob(x, y + q * .8, z, q * .34, B, GLOW, .5, 8)
s = make("Back 6")
for k in range(7):
    z = -.46 + k * .15
    for q in (-1, 1): s.loft([(q * .1, -.05, z), (q * .15, .12, z - .02), (q * .17, .24 + .05 * (k % 2), z - .05)], [.022, .013, .012], A, PLAIN, 6, fine=2); s.blob(q * .17, .27 + .05 * (k % 2), z - .05, .045, B, GLOW, 1, 8)
s = make("Back 7")  # Broad vanes, for gliding or for show.
for q in (-1, 1):
    s.loft([(q * .1, .0, .0), (q * .5, .24, .04), (q * .95, .26, -.1), (q * 1.35, .04, -.36)], [(.34, .03), (.34, .02), (.22, .012), (.02, .004)], A, PLAIN, 14, fine=4, up=(0, 1, 0), cols=[A, AB, B, B])
    for j in range(4): t = j / 3; s.loft([(q * .1, .03, .2 - .36 * t), (q * .55, .27, .28 - .46 * t), (q * (1.3 - .12 * j), .06 + .06 * t, -.3 - .1 * t)], [.03, .02, .004], C, METAL, 6, fine=4)
s = make("Back 8"); r = s.rng
for k in range(13):
    a = k * 2.4; q = .055 * k ** .5; x, z = sin(a) * q, cos(a) * q * 2.3; h = r.uniform(.2, .5) * (1 - .4 * q / .2); d = V(sin(a) * .3, 1, cos(a) * .35); d /= np.linalg.norm(d); p = V(x, -.08, z); w = r.uniform(.035, .06)
    s.loft([p, p + d * h * .75, p + d * h], [w * .8, w, w * .05], A, METAL, 6, smooth=False, cols=[AD, B, C], jitter=.12)
s = make("Back 9")  # A trailing frill down both flanks.
for q in (-1, 1):
    for k in range(12): z = -.52 + k * .095; s.loft([(q * .14, .0, z), (q * .34, -.02 + .04 * sin(k * 1.7), z - .02), (q * .46, -.2 + .05 * sin(k * 1.7), z - .06)], [(.06, .012), (.066, .01), (.02, .004)], B if k % 2 else AB, PLAIN, 6, fine=2, up=(0, 1, 0))

# ---- stems, one unit tall
pace(0)
s = make("Stem 0"); s.loft([(0, 0, 0), (.02, .3, .01), (-.02, .7, 0), (0, 1, 0)], [.085, .055, .042, .03], C, WOOD, 8, fine=3)
for a, o in ring(5): s.loft([V(0, .1, 0), o * .1 + V(0, .03, 0), o * .2], [.04, .03, .006], C, WOOD, 6)
s = make("Stem 1"); s.loft([(0, 0, 0), (.16, .26, .02), (.17, .6, .0), (.05, .86, 0), (0, 1, 0)], [.09, .065, .046, .036, .03], C, WOOD, 8, fine=3)
s = make("Stem 2"); s.loft([(.13 * (1 - k / 18) * sin(k * .8), k / 17, .13 * (1 - k / 18) * cos(k * .8)) for k in range(18)], [.06 - .0018 * k for k in range(18)], C, WOOD, 7)
s = make("Stem 3")
for k in range(6): y = k / 6; s.loft([(0, y, 0), (0, y + .02, 0), (0, y + .13, 0), (0, y + 1 / 6, 0)], [.05 - .004 * k, .066 - .005 * k, .046 - .004 * k, .05 - .004 * k], C, WOOD, 8, cols=[CD, C, AC, C]); [s.loft([V(0, y + .03, 0), V(0, y + .06, 0) + o * .13], [.012, .003], A, LEAF, 4) for a, o in ring(5, k * .5)]
s = make("Stem 4"); s.lathe(0, 0, 0, [(.12, 0), (.18, .1), (.19, .22), (.13, .38), (.07, .52), (.05, .75), (.035, 1)], C, WOOD, 12); [s.blob(sin(k * 2.4) * .17, .08 + k * .03, cos(k * 2.4) * .17, .03, B, GLOW, .7, 6) for k in range(8)]
s = make("Stem 5"); [s.loft([o * .02, o * .05 + V(0, .4, 0), o * .16 + V(0, .72, 0), o * .06 + V(0, 1, 0)], [.05, .042, .032, .024], C, WOOD, 7, fine=3) for a, o in ring(3)]
s = make("Stem 6")
for j in range(3): s.loft([(.055 * sin(k * .55 + j * 2.094) * (1 - k * .03), k / 14, .055 * cos(k * .55 + j * 2.094) * (1 - k * .03)) for k in range(15)], [.045 - .0014 * k for k in range(15)], C, WOOD, 6, cols=[(C, AC, BC)[j]] * 15)
s = make("Stem 7"); s.loft([(0, .3, 0), (.01, .6, 0), (0, 1, 0)], [.07, .05, .032], C, WOOD, 8, fine=2)
for a, o in ring(7): s.loft([V(0, .46, 0), o * .14 + V(0, .34, 0), o * .26 + V(0, .1, 0), o * .29], [.04, .03, .022, .014], C, WOOD, 6, fine=2)

# ---- crowns
s = make("Crown 0"); s.lathe(0, 0, 0, [(.02, -.04), (.26, -.02), (.48, -.12), (.5, -.1), (.43, .03), (.22, .1), (.001, .13)], A, LEAF, 18, jitter=.08)
for a, o in ring(9): s.loft([o * .49 - V(0, .11, 0), o * .5 - V(0, .28, 0)], [.014, .004], B, LEAF, 5)
for k in range(12): a = k * 2.4; q = .12 * k ** .5; s.blob(sin(a) * q, .11 - q * q * .5, cos(a) * q, .034, B, LEAF, .5, 6)
s = make("Crown 1")
for k in range(13): a = k * 2.4; f = k / 13; o = V(sin(a), 0, cos(a)); s.loft([V(0, -.03, 0), o * .2 + V(0, .32 - .2 * f, 0), o * .42 + V(0, .3 - .3 * f, 0), o * .58 + V(0, .02 - .3 * f, 0)], [(.02, .012), (.055, .012), (.05, .01), (.005, .003)], A, LEAF, 6, fine=2, cols=[C, A, A, B])
s = make("Crown 2"); s.blob(0, 0, 0, .17, AD, LEAF, 1, 9)
for k, o in ball(56): s.loft([o * .14, o * .32, o * .48], [.026, .019, .003], A, LEAF, 4, cols=[AD, A, B if k % 3 == 0 else A])
s = make("Crown 3"); s.lathe(0, 0, 0, [(.04, -.24)] + [(.4 * cos(t), .34 * sin(t)) for t in np.linspace(-.6, 1.4, 9)] + [(.001, .345)], A, LEAF, 26, jitter=.04)
for j in range(len(s.v)): v = s.v[j]; a = np.arctan2(v[0], v[2]); w = sin(a * 7 + 11 * v[1]); s.v[j] = v * (1 + .09 * w); s.c[j] = s.c[j] * (.72 + .28 * w) + BD * max(0, -w) * .4
s = make("Crown 4")
for k in range(5):
    a = k * 1.26; u = V(cos(a), 0, -sin(a)); w = V(sin(a), 0, cos(a)) * .12; q = .5 - .03 * k
    for j in range(7): t = -1.15 + j * .383; d = u * sin(t) + V(0, cos(t), 0); s.loft([V(0, 0, 0), d * q * .55 + w * .7, d * q + w], [(.012, .006), (.046, .008), (.062, .006)], A, LEAF, 5, up=w, cols=[C, A, AB if (j + k) % 3 else B])
s = make("Crown 5")
for k in range(9): a = k * 2.4; o = V(sin(a), 0, cos(a)); d = .16 + .036 * k; s.loft([V(0, 0, 0), o * d * .6 + V(0, .18, 0), o * d + V(0, .06, 0)], [.022, .015, .007], C, WOOD, 5, fine=2); s.lathe(*(o * d + V(0, -.16, 0)), [(.001, .02), (.075, .0), (.062, .1), (.03, .19), (.001, .22)], B if k % 2 else AB, LEAF, 9); s.blob(*(o * d + V(0, -.15, 0)), .026, B, GLOW, 1, 6)
s = make("Crown 6")
for k in range(7): a = k * 2.4; o = V(sin(a), 0, cos(a)); d = .1 + .03 * k; c = o * (d + .12) + V(0, .28 - .03 * k, 0); s.loft([V(0, 0, 0), o * d * .5 + V(0, .16, 0), o * d + V(0, .26 - .03 * k, 0)] + [c + (o * -cos(t) + V(0, sin(t), 0)) * .12 * (1 - t / 9) for t in np.linspace(.4, 7, 11)], [.03, .028, .028] + [.028 - .0018 * j for j in range(11)], A, LEAF, 6, cols=[C, AD, A] + [A] * 6 + [AB] * 3 + [B] * 2)
s = make("Crown 7")
for k in range(5): q = .48 - .085 * k; y = -.16 + k * .12; s.lathe(.03 * sin(k * 2), y, .03 * cos(k * 2), [(.02, -.02), (q * .9, .0), (q, .018), (q * .8, .036), (.001, .045)], A if k % 2 else AB, LEAF, 14, jitter=.1); [s.blob(sin(a) * q * .97, y + .015, cos(a) * q * .97, .02, B, LEAF, 1, 5) for a, o in ring(9, k * .5)]
s = make("Crown 8")
for k in range(16): a = k * 2.4; f = k / 15; o = V(sin(a), 0, cos(a)); L = .3 + .2 * sin(pi * f); y = -.3 + .5 * f; s.loft([V(0, y, 0), V(0, y + .06, 0) + o * L * .6, V(0, y, 0) + o * L], [(.014, .01), (.085, .012), (.02, .005)], A, LEAF, 7, fine=2, cols=[AD, A, AB if k % 3 else B])
s = make("Crown 9"); r = s.rng
for k, o in ball(26):
    if o[1] < -.45: continue
    L = r.uniform(.24, .5); w = r.uniform(.035, .06); s.loft([o * .02, o * L * .8, o * L], [w * .6, w, w * .06], A, METAL, 6, smooth=False, cols=[AD, A, B], jitter=.12)
s = make("Crown 10")
for k in range(10): a = k * 2.4; q = .075 * k ** .5; h = .5 * (1 - k * .06); x, z = sin(a) * q, cos(a) * q; w = .06 - .002 * k; s.lathe(x, -.06, z, [(w * .7, 0), (w, h * .4), (w * .85, h * .75), (w * 1.7, h), (w * 1.25, h * .97), (w * .5, h * .8)], A, LEAF, 9, jitter=.08); s.lathe(x, h * .8 - .06, z, [(w * .7, 0), (.001, .01)], B, GLOW, 7)
s = make("Crown 11")
for a, o in ring(8): s.loft([V(0, 0, 0), o * .26 + V(0, .12, 0), o * .46 + V(0, .02, 0)], [.028, .018, .01], C, WOOD, 5, fine=2); [s.loft([o * d + V(0, .08, 0), o * d + V(0, -.2 - .1 * j, 0), o * d + V(0, -.36 - .14 * j, 0)], [(.045, .008), (.05, .007), (.008, .003)], A, LEAF, 5, up=o, cols=[AD, A, B if j else AB]) for j, d in enumerate((.24, .42))]
s = make("Crown 12")  # A shell of leaves, each larger than the last.
for k in range(20): a = k * .55; f = k / 19; o = V(sin(a), 0, cos(a)); w = V(cos(a), 0, -sin(a)); c = o * (.05 + .22 * f) + V(0, .34 - .5 * f, 0); s.loft([c, c + o * (.1 + .12 * f) + V(0, .05, 0), c + o * (.14 + .2 * f) - V(0, .03, 0)], [(.03 + .03 * f, .012), (.06 + .07 * f, .012), (.02, .005)], A, LEAF, 7, fine=2, up=(0, 1, 0), cols=[AD, A, B if k % 2 else AB])
s = make("Crown 13")
for k in range(6):
    a = k * 1.047; o = V(sin(a), 0, cos(a)); w = V(cos(a), 0, -sin(a)); p = [V(0, 0, 0), o * .14 + V(0, .34, 0), o * .34 + V(0, .5, 0), o * .54 + V(0, .36, 0)]; s.loft(p, [.02, .014, .01, .004], C, WOOD, 5, fine=2)
    for j in range(9): f = (j + 1) / 9.5 * 2.99; i = int(f); b = p[i] + (p[i + 1] - p[i]) * (f - i); [s.loft([b, b + w * e * .1 + V(0, .03, 0), b + w * e * .17 - V(0, .03, 0)], [(.016, .006), (.022, .006), (.004, .003)], A, LEAF, 4, cols=[AD, A, B if j > 5 else AB]) for e in (-1, 1)]

# ---- the first things that lived: low, soft and rooted in wet ground
s = make("Dawn 0"); [s.lathe(x, 0, z, [(q, 0), (q * 1.12, h * .4), (q * .9, h * .8), (.001, h)], AC if k % 2 else A, ROCK, 11, jitter=.14) for k, (x, z, q, h) in enumerate(((0, 0, .24, .42), (.32, .1, .17, .28), (-.26, .2, .2, .34), (.06, -.34, .15, .24), (-.3, -.2, .13, .2), (.24, .36, .12, .17)))]
s = make("Dawn 1"); [s.lathe(sin(k * 2.4) * .13 * k ** .5, 0, cos(k * 2.4) * .13 * k ** .5, [(.16, 0), (.15, .025), (.1, .04), (.05, .03), (.001, .032)], (A, AB, B)[k % 3], LEAF, 12) for k in range(13)]
s = make("Dawn 2")
for k in range(14): a = k * 2.4; q = .07 * k ** .5; h = .7 - .035 * k; x, z = sin(a) * q, cos(a) * q; s.loft([(x, 0, z), (x * 1.3, h * .6, z * 1.3), (x * 1.6, h, z * 1.6)], [.045, .036, .05], C, PLAIN, 7, fine=2, cols=[CD, AC, A]); [s.loft([(x * 1.6, h, z * 1.6), V(x * 1.6, h + .1, z * 1.6) + o * .1], [.012, .004], B, PLAIN, 4) for b, o in ring(5)]
s = make("Dawn 3")  # Quilted fronds, all of one piece.
for j in range(4):
    a = j * 1.57 + .3; u = V(cos(a), 0, -sin(a)); b = V(sin(a) * .16, 0, cos(a) * .16); h = .85 - .13 * j; s.loft([b, b + V(0, h, 0)], [.03, .012], C, PLAIN, 6)
    for k in range(9): f = k / 9; L = .2 * sin(pi * (f * .85 + .12)); [s.loft([b + V(0, h * (.12 + .84 * f), 0), b + V(0, h * (.17 + .84 * f), 0) + u * e * L * .6, b + V(0, h * (.24 + .8 * f), 0) + u * e * L], [(.02, .022), (.024, .03), (.01, .01)], A, PLAIN, 6, cols=[AD, A, AB if k % 2 else B]) for e in (-1, 1)]
s = make("Dawn 4"); [(s.lathe(x, 0, z, [(.04, 0), (.05, h * .2), (q, h * .6), (q * 1.25, h), (q, h * .98), (q * .5, h * .5)], AB if k % 2 else A, ROCK, 11, jitter=.1), s.lathe(x, h * .72, z, [(q * .8, 0), (.001, .01)], B, GLOW, 8)) for k, (x, z, q, h) in enumerate(((0, 0, .15, .6), (.28, .08, .11, .42), (-.22, .2, .12, .46), (.05, -.28, .1, .34)))]
s = make("Dawn 5"); [s.blob(sin(k * 2.4) * .11 * k ** .5, .06 + .02 * (k % 3), cos(k * 2.4) * .11 * k ** .5, .13 - .005 * k, (A, AB, B)[k % 3], PLAIN, .8, 9) for k in range(12)]
parts = len(S)

# ---- wonders of nature, one tile wide. Red is the rock of that world, green its glow or blossom, blue its bark and bone.
def rocky(s, x, y, z, w, h, col=A, n=9, rows=5): s.rock(x, y, z, w, h, w, col, ROCK, n, .16, s.rng.random() * 6, rows=rows, cols=None)
s = make("Marvel 0"); r = s.rng  # Singing Spires
for k in range(34): a = k * 2.4; q = .068 * k ** .5; h = (.62 - 1.1 * q) * r.uniform(.6, 1.15) + .06; w = .03 * r.uniform(.7, 1.3); x, z = sin(a) * q, cos(a) * q; d = V(sin(a) * .1 * r.random(), 1, cos(a) * .1 * r.random()); p = V(x, -.04, z); s.loft([p, p + d * h * .2, p + d * h * .82, p + d * h], [w * 1.1, w, w * .6, w * .03], A, METAL, 6, smooth=False, cols=[A, A, AB, B], jitter=.12)
s = make("Marvel 1"); r = s.rng  # Hanging Isles
for x, y, z, q in ((0, .42, 0, .2), (.27, .3, .13, .12), (-.25, .34, .16, .11), (.12, .55, -.24, .1), (-.2, .56, -.17, .085), (.33, .5, -.12, .06)):
    s.moving(BOB, .012, .5 + q); s.lathe(x, y, z, [(.004, -q * 1.5), (q * .3, -q * .9), (q * .62, -q * .45), (q * .95, -q * .1), (q, .0), (q * .7, q * .1), (.001, q * .14)], A, ROCK, 11, smooth=False, jitter=.14)
    s.lathe(x, y + .002, z, [(q * .97, -.004), (q * .74, q * .13), (.001, q * .19)], B, LEAF, 12, jitter=.1)
    for k in range(7): a = k * 2.4; o = V(sin(a), 0, cos(a)); b = V(x, y, z) + o * q * .8; s.loft([b, b + o * q * .16 - V(0, q * .5, 0), b + o * q * .1 - V(0, q * r.uniform(1, 2.2), 0)], [q * .04, q * .03, q * .006], C, LEAF, 4)
    s.loft([V(x + q * .6, y + q * .06, z + q * .6), V(x + q * .78, y - q * .3, z + q * .78), V(x + q * .8, y - q * 2.2, z + q * .8)], [(q * .14, q * .03), (q * .12, q * .025), (q * .02, q * .01)], BC, GLASS, 6, fine=2)
s.still(); [rocky(s, sin(k * 1.9) * .3, -.03, cos(k * 1.9) * .3, .13, .08) for k in range(5)]
s = make("Marvel 2")  # The World Tree
for a, o in ring(9): s.loft([o * .42 - V(0, .05, 0), o * .24 + V(0, .05, 0), o * .11 + V(0, .2, 0), o * .05 + V(0, .52, 0)], [.02, .05, .05, .045], C, WOOD, 8, fine=3)
s.loft([(0, -.02, 0), (0, .3, 0), (0, .62, 0), (0, .86, 0)], [.13, .09, .075, .04], C, WOOD, 12, fine=3)
for k in range(15): a = k * 2.4; f = k / 14; o = V(sin(a), 0, cos(a)); d = .42 - .26 * f; y = .5 + .34 * f; s.loft([V(0, y - .06, 0), o * d * .55 + V(0, y + .06, 0), o * d + V(0, y + .05, 0)], [.03, .018, .01], C, WOOD, 6, fine=2); q = .16 - .05 * f; s.lathe(*(o * d + V(0, y + .05, 0)), [(.01, -.03), (q * .8, -.035), (q, -.01), (q * .7, .045), (.001, .07)], A if k % 3 else AB, LEAF, 12, jitter=.1); [s.loft([o * d + V(0, y + .03, 0) + u * q * .8, o * d + V(0, y - .1, 0) + u * q * .84], [.005, .002], B, GLOW, 4) for b, u in ring(6)]
s = make("Marvel 3")  # Lantern Caldera: only the light in it, for the ground makes the bowl.
s.lathe(0, 0, 0, [(.2, 0), (.14, .006), (.001, .008)], B, GLOW, 30); [s.lathe(sin(k * 2.4) * .05 * k ** .5, .008, cos(k * 2.4) * .05 * k ** .5, [(.024, 0), (.018, .012), (.001, .016)], A, ROCK, 7) for k in range(14)]
for a, o in ring(13): s.loft([o * .3 + V(0, -.02, 0), o * .27 + V(0, .08, 0), o * .2 + V(0, .13 + .03 * sin(a * 5), 0)], [.035, .024, .004], A, ROCK, 6, smooth=False, cols=[A, A, AB])
s = make("Marvel 4")  # Bone Arches
for k in range(10): z = -.44 + k * .095; h = .36 * sin(pi * (k + 1.5) / 12.5); w = .23 * sin(pi * (k + 2) / 13); [s.loft([(q * .015, h, z), (q * w, h * .86, z + .01), (q * w * 1.25, h * .4, z + .03), (q * w * .95, -.03, z + .05)], [.026, .022, .018, .012], C, METAL, 8, fine=4) for q in (-1, 1)]; s.blob(0, h, z, .04, C, METAL, .9, 8)
s.loft([(0, .1, .5), (0, .15, .58), (0, .08, .72), (0, .0, .8)], [(.07, .06), (.11, .09), (.08, .05), (.02, .015)], C, METAL, 12, fine=3)
for q in (-1, 1): s.blob(q * .075, .16, .62, .026, INK, PLAIN, 1, 8); s.loft([(q * .07, .2, .54), (q * .2, .3, .46), (q * .27, .24, .3)], [.024, .018, .003], C, METAL, 7, fine=3)
s = make("Marvel 5"); r = s.rng  # The Giant's Stair
for i in range(-6, 7):
    for j in range(-6, 7):
        x = .066 * (i + j * .5); z = .0572 * j; d = (x * x + z * z) ** .5
        if d > .4: continue
        h = max(.02, .36 * (1 - d / .42) ** 1.3 * (1 + .5 * sin(i * 1.3 + j)) + .03 * r.random()); h = round(h * 24) / 24 + .012; s.lathe(x, -.05, z, [(.0375, 0), (.0375, 0), (.0375, h + .05), (.0375, h + .05), (.001, h + .05)], A, ROCK, 6, smooth=False, jitter=.16)
        if (i * 5 + j * 3) % 11 == 0: s.lathe(x, h + .001, z, [(.03, 0), (.001, .003)], B, GLOW, 6)
s = make("Marvel 6")  # Mirror Terraces
for k in range(17):
    a = k * .62; f = k / 16; q = .06 + .3 * f; y = .3 * (1 - f) ** 1.2; w = .1 + .03 * sin(k * 2.); x, z = sin(a) * q, cos(a) * q; s.lathe(x, y - .12, z, [(w * 1.1, 0), (w * 1.12, .08), (w, .118), (w * .98, .126), (w * .9, .124), (w * .88, .108), (.001, .108)], C, ROCK, 15, jitter=.05); s.lathe(x, y - .004, z, [(w * .93, 0), (.001, .002)], B, GLASS if k % 3 else GLOW, 15)
s = make("Marvel 7"); r = s.rng  # The Great Geode
for k in range(9):
    a = tau * k / 9; o = V(sin(a), 0, cos(a)); h = .2 + .24 * max(0, -cos(a)) + .05 * r.random(); w = V(cos(a), 0, -sin(a)); s.loft([o * .3 - V(0, .05, 0), o * .37 + V(0, h * .5, 0), o * .27 + V(0, h, 0)], [(.13, .06), (.13, .055), (.04, .02)], A, ROCK, 8, smooth=False, fine=2, up=o)
    for j in range(7): p = o * r.uniform(.12, .3) + w * r.uniform(-.1, .1) + V(0, r.uniform(0, h * .6), 0); d = V(0, .24, 0) - p; d /= np.linalg.norm(d); L = r.uniform(.07, .17); s.loft([p, p + d * L * .75, p + d * L], [.02, .024, .002], B, METAL, 6, smooth=False, cols=[AB, B, BC], jitter=.15)
s.lathe(0, 0, 0, [(.22, 0), (.001, .012)], B, GLOW, 14)
s = make("Marvel 8")  # The Petrified Wave
for j in range(3):
    for k in range(13): x = -.42 + k * .07; e = 1 - abs(k - 6) / 8; z = -.22 + .22 * j + .03 * sin(k * .8); h = (.34 - .07 * j) * e; s.loft([(x, -.04, z - .1), (x, h * .55, z - .06), (x, h * .95, z), (x, h * .92, z + .09), (x, h * .66, z + .12), (x, h * .6, z + .08)], [(.05, .08), (.056, .05), (.058, .036), (.056, .024), (.05, .015), (.024, .004)], A, ROCK, 8, fine=3, up=(1, 0, 0), cols=[C, A, AB, A, C, C])
s = make("Marvel 9")  # The Storm Crown
for a, o in ring(9): h = .5 + .1 * sin(a * 3); s.loft([o * .34 - V(0, .04, 0), o * .36 + V(0, h * .4, 0), o * .25 + V(0, h * .85, 0), o * .16 + V(0, h, 0)], [.05, .036, .022, .003], C, METAL, 7, fine=3, cols=[A, A, C, B]); s.loft([o * .16 + V(0, h, 0), o * .1 + V(.02, h - .05, .01), o * .06 + V(-.02, .52, 0), V(0, .44, 0)], [.004, .006, .004, .006], B, GLOW, 4)
s.moving(BOB, .015, 2.); s.blob(0, .44, 0, .085, B, GLOW, 1, 16); s.still(); s.lathe(0, 0, 0, [(.2, 0), (.001, .02)], AD, ROCK, 14)
s = make("Marvel 10")  # The Eye of the World
for k, (q, h) in enumerate(((.42, .05), (.34, .035), (.26, .022), (.18, .012))): n = 26 - 4 * k; [rocky(s, sin(a) * q, -.02, cos(a) * q, .075, h * (1.2 + .8 * sin(a * 5 + k)) + .03, (A, AB, C, A)[k], 7, 3) for a, o in ring(n, k * .5)]
s.lathe(0, 0, 0, [(.16, .004), (.12, .012), (.001, .02)], B, GLASS, 26); s.lathe(0, .01, 0, [(.05, .008), (.001, .014)], B, GLOW, 16)
s = make("Marvel 11"); r = s.rng  # The Coral Cathedral
for k in range(7):
    a = k * .45; u = V(cos(a), 0, -sin(a)); h = .54 - .055 * k; w = .3 + .012 * k; pts = [u * w * cos(t) + V(0, h * sin(t) ** .75, 0) + V(sin(a), 0, cos(a)) * .04 for t in np.linspace(.0001, pi - .0001, 13)]; s.loft(pts, [.032 - .001 * abs(6 - i) for i in range(13)], A if k % 2 else AB, ROCK, 8)
    for i in range(1, 12): p = pts[i]; o = p / max(.01, np.linalg.norm(p)); [s.loft([p, p + o * .05 + V(r.uniform(-.04, .04), .03, r.uniform(-.04, .04))], [.012, .017], B, LEAF, 5) for _ in range(2)]
s.lathe(0, 0, 0, [(.13, 0), (.09, .02), (.001, .03)], B, GLOW, 14)

if __name__ == '__main__':
    if '--fast' not in sys.argv: shade(os.path.abspath(__file__), S)
    # Beasts are the size of map figures, as in tools/aliens.py. Plants keep one unit, and wonders are measured in tiles.
    for s in S:
        if s.name.split()[0] in ("Body", "Head", "Limb", "Tail", "Back"): s.v = [np.array(p) * .06 for p in s.v]
    print({s.name: s.tris() for s in S}, sum(s.tris() for s in S))
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/alien_parts.glb"), S)
