"""The companies of the three space ages, one of every fighting line for each. Run: python tools/future.py. Writes art/future.glb.

A model is named after the order that raises it, so src/troops.gd finds it without a table of its own. Each age has one look:
the planetary age white shells and blue light, the stellar age dark steel, brass and amber light, the galactic age black glass
and violet light with parts that float free of each other. Lengths are in metres, noses point towards +z.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from troops import *
F = []
def new(name): s = Shape(name, len(F) + 71); F.append(s); return s
# shell, dark parts, trim, light
AGE = [('d3d8dc', '2f3a46', '8c98a3', '6fe0ff'), ('5b6b7c', '232a33', 'c79a4a', 'ffc25a'), ('3a3358', '17142a', '8d7fc4', 'b98aff')]

def ring(s, x, y, z, r, t, c, n=18, flat=1, tip=0, a0=0, a1=1, code=GLOW):
    s.loft([(x + r * sin(tau * (a0 + (a1 - a0) * j / n)), y + r * flat * cos(tau * (a0 + (a1 - a0) * j / n)), z + tip * sin(tau * j / n)) for j in range(n + 1)], [t] * (n + 1), c, code, 5)
def flatring(s, x, y, z, r, t, c, n=18, code=GLOW): s.loft([(x + r * sin(tau * j / n), y, z + r * cos(tau * j / n)) for j in range(n + 1)], [t] * (n + 1), c, code, 5)
def jet(s, x, y, z, r, c):
    with s.push(x, y, z, 0, 1, -pi / 2): s.lathe(0, -.02, 0, [(r, -.12), (r * 1.08, 0), (r * .9, .06)], '20262d', METAL, 12); s.lathe(0, .04, 0, [(r * .84, 0), (.001, r * .7)], c, GLOW, 12)
def pane(s, x, y, z, w, h, d, c): s.box(x, y, z, w, h, d, c, GLASS, top=.85)

def suit(s, a, right=(-.02, -.42, .3), left=(-.06, -.36, .46), x=0, z=0, seat=False, crest=0, bulk=1.0, y=0, cape=False):
    """A soldier in the armour of age a. Plates overlap at every joint, with light in the seams."""
    P, D, T, G = AGE[a]; b = bulk; hip = y + (.55 if seat else 1.0); start(s); root = (x, hip, z); m_ = {'root': root, 'flag': 2 if seat else 0, 'hip': hip, 'x': x, 'z': z, 'hy': hip + .85, 'style': FREE, 'carry': 0., 'arms': [], 'from': len(s.v)}; s.men.append(m_); s.solo = not seat
    tie = lambda i, part, w=0., hand=(0, 0, 0): mark(s, i, part, (0, 0), hand, w, root, m_['flag'])
    for q in (-1, 1):
        i_ = len(s.v)
        if seat:
            s.loft([(x + q * .12, hip, z), (x + q * .26, hip + .02, z + .3), (x + q * .27, hip - .42, z + .3), (x + q * .27, hip - .5, z + .46)], [.13, .12, .1, (.08, .06)], P, METAL, 8, cols=[D, P, P, D]); tie(i_, PELVIS); continue
        s.loft([(x + q * .13 * b, hip + .03, z), (x + q * .16 * b, y + .56, z + .05), (x + q * .16 * b, y + .5, z + .05)], [(.12 * b, .14 * b), (.105 * b, .12 * b), (.08 * b, .09 * b)], D, METAL, 9)
        s.loft([(x + q * .14 * b, hip - .06, z + .025), (x + q * .165 * b, y + .6, z + .07)], [(.125 * b, .14 * b), (.112 * b, .12 * b)], P, METAL, 9)
        s.loft([(x + q * .165 * b, y + .5, z + .03), (x + q * .17 * b, y + .3, z - .01), (x + q * .17 * b, y + .1, z)], [(.1 * b, .115 * b), (.125 * b, .15 * b), (.09 * b, .1 * b)], P, METAL, 9)
        s.box(x + q * .17 * b, y, z + .05, .19 * b, .12, .36, D, METAL, top=.82); s.blob(x + q * .165 * b, y + .55, z + .14, .075 * b, T, METAL, 1.1, 7)
        s.box(x + q * .17 * b, y + .24, z + .145 * b, .03, .16, .02, G, GLOW); tie(i_, LEG_R if q < 0 else LEG_L, along([(x + q * .13 * b, hip, z), (x + q * .16 * b, y + .55, z + .03), (x + q * .17 * b, y + .14, z), (x + q * .17 * b, y, z + .06)]))
    i_ = len(s.v)
    s.loft([(x, hip - .06, z), (x, hip + .1, z), (x, hip + .24, z)], [(.2 * b, .15 * b), (.21 * b, .16 * b), (.17 * b, .13 * b)], D, METAL, 10)
    s.loft([(x, hip + .2, z), (x, hip + .42, z + .02), (x, hip + .62, z + .02), (x, hip + .74, z)], [(.19 * b, .15 * b), (.27 * b, .2 * b), (.31 * b, .22 * b), (.16 * b, .14 * b)], P, METAL, 12, fine=2)
    s.box(x, hip + .36, z + .19 * b, .26 * b, .22, .07, D, METAL, top=.8); s.lathe(x, hip + .47, z + .24 * b, [(.05, -.02), (.05, .02)], G, GLOW, 10)
    for q in (-1, 1): s.box(x + q * .12 * b, hip + .1, z + .14 * b, .09, .12, .05, T, METAL, top=.8)
    tie(i_, TORSO); hy = hip + .9; i_ = len(s.v)
    s.loft([(x, hip + .7, z), (x, hy - .05, z)], [.08, .075], D, METAL, 8); s.blob(x, hy, z + .01, .145, P, METAL, 1.12, 11)
    if a == 0: s.loft([(x - .1, hy, z + .1), (x, hy, z + .155), (x + .1, hy, z + .1)], [(.02, .045)] * 3, G, GLOW, 6)
    elif a == 1:
        s.loft([(x - .1, hy + .01, z + .1), (x, hy + .01, z + .155), (x + .1, hy + .01, z + .1)], [(.02, .02)] * 3, G, GLOW, 6); s.loft([(x, hy - .1, z + .1), (x, hy - .05, z + .17)], [(.08, .05), (.05, .03)], T, METAL, 7)
    else: s.blob(x, hy, z + .05, .118, G, GLOW, 1.05, 9); ring(s, x, hy + .02, z - .06, .23, .012, G, 16)
    if crest: s.loft([(x, hy + .1, z + .1), (x, hy + .24, z), (x, hy + .1, z - .2)], [(.02, .03), (.025, .05), (.015, .02)], T, METAL, 6, fine=2)
    tie(i_, HEADP); i_ = len(s.v)
    s.box(x, hip + .28, z - .26 * b, .4 * b, .42, .18, D, METAL, top=.85)
    for q in (-1, 1): s.cyl(x + q * .12 * b, hip + .2, z - .3 * b, .07, .46, T, METAL, 9); s.box(x + q * .12 * b, hip + .1, z - .3 * b, .07, .08, .07, G, GLOW)
    tie(i_, TORSO); sh = hip + .6
    for q, h in ((-1, right), (1, left)):
        p = (x + q * .33 * b, sh, z); e = (p[0] + h[0], p[1] + h[1], p[2] + h[2]); m = ((p[0] + e[0]) / 2 + q * .1, (p[1] + e[1]) / 2 - .1, (p[2] + e[2]) / 2 - .06)
        i_ = len(s.v); s.loft([p, m, e], [.095 * b, .085 * b, .06 * b], D, METAL, 8); s.loft([tuple(i + (j - i) * .25 for i, j in zip(m, e)), tuple(i + (j - i) * .85 for i, j in zip(m, e))], [.098 * b, .075 * b], P, METAL, 8); s.blob(*e, .065, D, METAL, 1, 7); al = along([p, m, e]); m_['arms'].append((e, h)); tie(i_, ARM_R if q < 0 else ARM_L, lambda v, al=al: al(v) * .5, tuple(e[i] - root[i] for i in range(3))); i_ = len(s.v)
        s.blob(p[0] + q * .03, sh + .05, z, .16 * b, P, METAL, .85, 10); s.loft([(p[0] + q * .06, sh - .06, z - .12), (p[0] + q * .12, sh - .07, z), (p[0] + q * .06, sh - .06, z + .12)], [.018] * 3, G if a else T, GLOW if a else METAL, 5)
        if a == 2: s.loft([(p[0] + q * .02, sh + .2, z - .1), (p[0] + q * .2, sh + .34, z - .16)], [(.05, .1), (.004, .02)], P, METAL, 6)
        tie(i_, TORSO)
    m_['to'] = len(s.v); return hip, sh, hy
def hands(sh, h, q, b=1.0): return (q * .33 * b + h[0], sh + h[1], h[2])
def rifle(s, a, x, y, z, L=1.0, fat=1.0):
    P, D, T, G = AGE[a]; a_ = start(s); s.box(x, y - .07, z, .09 * fat, .15 * fat, L * .5, D, METAL, top=.9); s.rod((x, y + .01, z + L * .2), (x, y + .01, z + L * .8), .032 * fat, T, METAL, n=8); s.box(x, y + .085 * fat, z - .02, .04, .06, .22, P, METAL)
    s.box(x, y - .02, z + .05, .1 * fat, .03, L * .3, G, GLOW); s.lathe(x, y + .01, z + L * .8, [(.045 * fat, -.03), (.045 * fat, .03)], G, GLOW, 8); s.box(x, y - .2, z - .1, .05, .16, .09, D, METAL)
    if s.solo: held(s, a_, 'R' if abs(s.men[-1]['arms'][1][0][0] - x) > .5 else 'B', GUN, 0)
def lance(s, a, x, y, z, L=2.6):
    P, D, T, G = AGE[a]; a_ = start(s); s.rod((x, y - L * .3, z - L * .22), (x, y + L * .45, z + L * .33), .026, D, METAL, n=8)
    p = (x, y + L * .45, z + L * .33); d = (0, .806, .592); at = lambda k: tuple(i + j * k for i, j in zip(p, d))
    s.loft([at(-.12), at(0)], [.055, .05], T, METAL, 8)
    if a == 0: s.loft([at(0), at(.2), at(.62)], [(.05, .05), (.06, .06), (.005, .005)], G, GLOW, 8)
    elif a == 1:
        for q in (-1, 1): s.loft([at(0), (p[0] + q * .13, at(.25)[1], at(.25)[2]), (p[0] + q * .05, at(.6)[1], at(.6)[2])], [(.025, .04), (.03, .05), (.004, .01)], P, METAL, 6)
        s.blob(*at(.3), .075, G, GLOW, 1, 9)
    else:
        s.blob(*at(.3), .1, '07060f', PLAIN, 1, 10); ring(s, *at(.3), .2, .016, G, 16, tip=.1); ring(s, *at(.3), .15, .012, G, 14, tip=-.12); s.loft([at(.45), at(.85)], [(.03, .05), (.003, .003)], G, GLOW, 6)
    if s.solo: held(s, a_, 'R', POLE)
def shield(s, a, x, y, z):
    P, D, T, G = AGE[a]; s.loft([(x - .24, y, z - .08), (x, y, z), (x + .24, y, z - .08)], [(.5, .02)] * 3, G if a == 2 else P, GLASS if a == 2 else METAL, 6, up=(0, 0, 1)); s.box(x, y - .22, z + .015, .1, .44, .03, G, GLOW)
def limb(s, a, pts, r, foot=.42, ph=0, hip=2.0):
    P, D, T, G = AGE[a]; i_ = start(s)
    for p, q in zip(pts, pts[1:]): s.loft([p, q], [r, r * .72], P, METAL, 8); s.blob(*q, r * .8, D, METAL, 1, 8)
    s.box(pts[-1][0], 0, pts[-1][2] + .06, foot, .16, foot * 1.35, D, METAL, top=.75); leg(s, i_, pts[-3], pts[-2], pts[-1], ph * .5 + (pts[0][2] < 0) * .4 if len(pts) > 3 else ph, .3)

R, LH = (-.02, -.42, .3), (-.06, -.36, .46)
# ---- Foot. Every age has the same four companies, each with its own weapon in the hand.
for a, name in enumerate(["Powered infantry", "Star marines", "Void legion"]):
    s = new(name); h, sh, hy = suit(s, a, R, (.1, -.3, .34) if a else LH, crest=a > 0, bulk=1 + a * .06); rifle(s, a, -.35 - a * .02, sh - .4, .34, 1.0 + a * .1, 1.15)
    if a: shield(s, a, .42, sh - .28, .5)
for a, name in enumerate(["Plasma lancers", "Graviton lancers", "Singularity lancers"]):
    s = new(name); h, sh, hy = suit(s, a, (-.02, -.16, .3), (-.34, -.42, .34), crest=a == 1, bulk=1.05); lance(s, a, -.36, sh - .16, .32, 2.5 + a * .15)
for a, name in enumerate(["Railgun team", "Photon riflemen", "Quasar gunners"]):
    s = new(name); P, D, T, G = AGE[a]; h, sh, hy = suit(s, a, (-.02, -.3, .28), (-.3, -.24, .56), bulk=.97); y = sh - .22
    s.box(-.35, y - .1, .22, .13, .2, .5, D, METAL, top=.9)
    if a == 0: [s.box(-.35 + q * .055, y - .04, .95, .035, .1, 1.1, T, METAL) for q in (-1, 1)]; [s.box(-.35, y - .055, .6 + i * .28, .17, .13, .06, P, METAL) for i in range(4)]; s.box(-.35, y - .01, .95, .03, .03, 1.0, G, GLOW)
    elif a == 1: s.rod((-.35, y, .4), (-.35, y, 1.55), .05, T, METAL, n=10); [s.lathe(-.35, y - .02, .62 + i * .22, [(.1, 0), (.1, .04)], G, GLOW, 10) for i in range(4)]; s.blob(-.35, y, 1.58, .085, G, GLOW, 1, 9)
    else:
        for i in range(3): t = tau * i / 3; s.loft([(-.35 + .06 * sin(t), y + .06 * cos(t), .45), (-.35 + .17 * sin(t), y + .17 * cos(t), .95), (-.35 + .06 * sin(t), y + .06 * cos(t), 1.6)], [.035, .045, .012], T, METAL, 7, fine=3)
        s.blob(-.35, y, .95, .1, G, GLOW, 1, 10); s.loft([(-.35, y, 1.0), (-.35, y, 1.75)], [.03, .006], G, GLOW, 7)
    s.box(-.35, y + .1, .25, .06, .09, .26, P, METAL)
for a, name in enumerate(["Orbital rangers", "Star rangers", "Quantum scouts"]):
    s = new(name); P, D, T, G = AGE[a]; h, sh, hy = suit(s, a, R, (.04, -.12, .4), bulk=.86); rifle(s, a, -.31, sh - .4, .3, .8, .8)
    s.box(.3, sh - .1, .42, .22, .16, .03, G, GLOW)
    for q in (-1, 1): s.loft([(q * .14, hy - .35, -.3), (q * .3, hy - .9, -.42), (q * .36, hy - 1.7, -.6)], [(.12, .015), (.16, .012), (.2, .008)], mix(P, D, .5), PLAIN, 6)
    # The machine that flies ahead of them.
    s.blob(.55, 2.35, .3, .15, P, METAL, .8, 10); s.lathe(.55, 2.31, .3, [(.27, 0), (.29, .025), (.27, .05)], D, METAL, 14); s.blob(.55, 2.34, .43, .055, G, GLOW, 1, 7)
    for i in range(3 if a else 2): t = tau * i / 3; s.rod((.55 + .27 * sin(t), 2.34, .3 + .27 * cos(t)), (.55 + .42 * sin(t), 2.42, .3 + .42 * cos(t)), .018, T, METAL)

# ---- Riders over any ground.
s = engine(new("Hoverbikes"), AIR); a = 0; P, D, T, G = AGE[0]; s.loft([(0, .75, -1.5), (0, .82, -.7), (0, .8, .4), (0, .72, 1.5), (0, .66, 2.0)], [(.2, .16), (.3, .26), (.28, .24), (.2, .16), (.03, .03)], P, METAL, 11, fine=2); s.box(0, 1.0, -.4, .34, .12, .9, D, PLAIN, top=.85)
for z in (-1.15, 1.25):
    for q in (-1, 1): s.lathe(q * .52, .58, z, [(.36, 0), (.4, .06), (.36, .16)], D, METAL, 14); s.lathe(q * .52, .56, z, [(.3, 0), (.3, .03)], G, GLOW, 14); s.rod((0, .74, z), (q * .4, .68, z), .06, T, METAL, n=7)
s.rod((-.42, 1.28, .5), (.42, 1.28, .5), .03, D, METAL); s.rod((0, .9, .75), (0, 1.28, .5), .05, D, METAL); s.box(0, .92, 1.0, .3, .3, .05, 'a9e8ff', GLASS, top=.7); jet(s, 0, .82, -1.55, .15, G); suit(s, 0, (-.05, -.28, .56), (.05, -.28, .56), z=-.35, seat=True, bulk=.86, y=.55); [s.rod((q * .24, .72, .7), (q * .24, .7, 1.95), .03, D, METAL) for q in (-1, 1)]
s = engine(new("Grav skimmers"), AIR); P, D, T, G = AGE[1]; s.loft([(0, .7, -1.7), (0, .85, -.6), (0, .8, .7), (0, .62, 2.3)], [(.36, .1), (.56, .24), (.42, .2), (.04, .04)], P, METAL, 12, fine=3); flatring(s, 0, .5, -.1, 1.05, .07, T, 24, METAL); flatring(s, 0, .46, -.1, 1.05, .035, G, 24)
for q in (-1, 1): s.loft([(q * .3, .8, .2), (q * 1.0, .72, -.5), (q * 1.45, .95, -1.6)], [(.3, .05), (.26, .05), (.06, .02)], P, METAL, 8, fine=3); s.rod((q * .95, .72, -.3), (q * .95, .7, 1.3), .05, D, METAL, n=8); s.blob(q * .95, .7, 1.32, .06, G, GLOW, 1, 7); jet(s, q * .3, .78, -1.7, .14, G); s.rod((q * .1, .95, .6), (q * .4, 1.3, .42), .03, D, METAL)
suit(s, 1, (-.05, -.28, .56), (.05, -.28, .56), z=-.35, seat=True, bulk=.86, y=.55, crest=1)
s = engine(new("Phase riders"), AIR); P, D, T, G = AGE[2]; s.loft([(0, .7, -1.3), (0, .82, -.4), (0, .84, .6), (0, .98, 1.4), (0, 1.35, 1.9), (0, 1.3, 2.3)], [(.05, .05), (.24, .22), (.24, .26), (.14, .18), (.12, .13), (.03, .03)], P, METAL, 11, fine=3); s.blob(0, 1.38, 2.0, .07, G, GLOW, 1, 7)
for q in (-1, 1):
    for z in (-.8, .9): s.loft([(q * .3, .8, z), (q * .66, .62, z - .1), (q * .6, .2, z + .22)], [(.1, .13), (.07, .09), (.01, .01)], P, METAL, 7, fine=3); s.blob(q * .62, .42, z + .05, .07, G, GLOW, 1.4, 6)
    s.loft([(q * .2, 1.0, -.9), (q * .5, 1.5, -1.6), (q * .3, 1.9, -2.3)], [(.16, .03), (.1, .025), (.005, .005)], G, GLASS, 6, fine=3)
ring(s, 0, .85, -1.0, .62, .025, G, 22); ring(s, 0, .85, -1.35, .44, .02, G, 20); suit(s, 2, (-.05, -.1, .5), (.05, -.28, .56), z=-.25, seat=True, bulk=.86, y=.62); lance(s, 2, -.34, 1.75, .3, 1.7)

# ---- Armor.
def treads(s, W, L, a, y=.5):
    P, D, T, G = AGE[a]
    tracks(s, W, L, y * 1.5, T, n=5, wide=.56); [s.box(q * W, y * 1.5 + .03, 0, .7, .12, L * .86, P, METAL, top=.95) for q in (-1, 1)]
s = new("Nanite tank"); P, D, T, G = AGE[0]; treads(s, 1.1, 4.6, 0); s.loft([(0, .75, -2.2), (0, .85, -.8), (0, .85, 1.0), (0, .62, 2.4)], [(.8, .36), (.95, .42), (.9, .4), (.6, .12)], P, METAL, 8, fine=2)
s.loft([(0, 1.35, -1.3), (0, 1.42, -.3), (0, 1.38, .8)], [(.55, .22), (.75, .32), (.4, .18)], P, METAL, 10, fine=2)
for q in (-1, 1): s.loft([(q * .17, 1.42, .6), (q * .17, 1.42, 2.7)], [.075, .055], D, METAL, 9); s.lathe(q * .17, 1.42, 2.7, [(.075, -.06), (.075, .05)], G, GLOW, 9); s.box(q * .8, .95, -1.0, .05, .1, 1.4, G, GLOW)
for i in range(14): t = i * 2.4; s.blob(.75 * sin(t) * (1 + .3 * sin(i)), 1.05 + .1 * (i % 4), -.4 + 1.1 * cos(t), .06, '9fb4c4', METAL, 1, 5)
s.cyl(-.3, 1.66, -.5, .16, .12, D, METAL, 10); jet(s, .4, .85, -2.25, .16, G); jet(s, -.4, .85, -2.25, .16, G)
def walker(name, a, H, W, tall):
    s = engine(new(name), BEAST); P, D, T, G = AGE[a]; k = H / 2.2
    for q, z, ph in ((-1, .9, 0), (1, .9, pi), (-1, -.9, pi), (1, -.9, 0)) if not tall else ((-1, 0, 0), (1, 0, pi)):
        x = q * W; limb(s, a, [(x * .6, H, z * .6), (x * 1.25, H * 1.02, z * 1.15), (x * 1.3, H * .42, z * 1.45 + .15), (x * 1.3, .16, z * 1.3)] if not tall else [(x * .5, H, 0), (x * .62, H * .55, .28), (x * .62, .2, -.05)], .2 * k, .5 * k, ph, H)
    return s, P, D, T, G
s, P, D, T, G = walker("Fusion walker", 1, 1.75, 1.0, False)
s.loft([(0, 1.7, -1.9), (0, 1.9, -.8), (0, 1.9, .7), (0, 1.75, 1.7)], [(.5, .3), (.85, .5), (.8, .46), (.35, .22)], P, METAL, 10, fine=2); s.box(0, 1.98, 1.25, .5, .16, .4, 'ffdc9a', GLASS, top=.8)
s.loft([(0, 2.5, -.7), (0, 2.62, 0), (0, 2.55, .7)], [(.42, .2), (.55, .3), (.32, .18)], P, METAL, 10); s.loft([(0, 2.6, .5), (0, 2.6, 2.9)], [.15, .1], D, METAL, 10); [s.lathe(0, 2.6, .95 + i * .5, [(.19, -.05), (.19, .05)], T, METAL, 10) for i in range(4)]; s.blob(0, 2.6, 2.95, .11, G, GLOW, 1, 8)
s.blob(0, 2.35, -1.3, .42, G, GLOW, .9, 12); [ring(s, 0, 2.35, -1.3, .46, .05, T, 16, code=METAL, tip=t) for t in (-.2, .2)]
for q in (-1, 1): s.box(q * .92, 2.1, .1, .3, .36, .9, D, METAL, top=.9); [s.lathe(q * .92 + (i % 2 - .5) * .13, 2.18 + .15 * (i // 2), .57, [(.05, -.02), (.05, .03)], G, GLOW, 7) for i in range(4)]
s, P, D, T, G = walker("Titan", 2, 2.6, .9, True); s.loft([(0, 2.45, 0), (0, 2.75, 0), (0, 3.2, .05), (0, 3.95, .1), (0, 4.35, 0)], [(.42, .32), (.36, .28), (.62, .42), (.88, .55), (.4, .32)], P, METAL, 12, fine=2)
s.blob(0, 3.6, .5, .24, G, GLOW, 1, 12); ring(s, 0, 3.6, .52, .36, .04, T, 18, code=METAL); s.blob(0, 4.62, .12, .26, P, METAL, 1.1, 10); s.box(0, 4.6, .33, .3, .08, .06, G, GLOW)
for q in (-1, 1):
    s.blob(q * 1.15, 4.1, 0, .42, P, METAL, .85, 11); s.loft([(q * 1.2, 3.95, 0), (q * 1.4, 3.2, -.05), (q * 1.25, 2.75, .55)], [.2, .19, .15], D, METAL, 8); s.loft([(q * 1.38, 3.25, 0), (q * 1.27, 2.8, .5)], [.24, .2], P, METAL, 9)
    s.loft([(q * .5, 4.2, -.4), (q * 1.1, 5.0, -.9), (q * 1.5, 5.3, -1.1)], [(.2, .05), (.14, .04), (.01, .01)], P, METAL, 7, fine=3); s.loft([(q * .55, 4.25, -.36), (q * 1.1, 5.04, -.84)], [.03, .02], G, GLOW, 5)
s.loft([(-1.25, 2.75, .5), (-1.25, 2.78, 2.6)], [.16, .1], D, METAL, 9); s.blob(-1.25, 2.78, 2.65, .13, G, GLOW, 1, 9); s.loft([(1.25, 2.4, .55), (1.25, 3.3, 1.6), (1.25, 4.6, 2.3)], [(.05, .16), (.05, .2), (.004, .01)], G, GLOW, 6, fine=3); ring(s, 0, 4.7, -.35, .75, .035, G, 24)

# ---- Siege.
s = new("Plasma artillery"); P, D, T, G = AGE[0]; treads(s, .95, 3.4, 0, .42); s.box(0, .55, -.2, 1.5, .4, 2.8, P, METAL, top=.9); s.cyl(0, .95, -.3, .5, .25, D, METAL, 14)
with s.push(0, 1.45, -.3, 0, 1, -.42):
    s.box(0, -.25, -.5, .8, .55, 1.2, P, METAL, top=.85); a_ = start(s); s.loft([(0, 0, .1), (0, 0, 2.6)], [.17, .14], D, METAL, 12); s.blob(0, .05, -.55, .33, G, GLOW, 1, 12)
    for i in range(5): s.loft([(0, 0, .42 + i * .45), (0, 0, .5 + i * .45)], [.24, .24], [P, G][i % 2], [METAL, GLOW][i % 2], 12)
    s.loft([(0, 0, 2.55), (0, 0, 2.75)], [.21, .24], P, METAL, 12); s.blob(0, 0, 2.76, .13, G, GLOW, 1, 8); recoil(s, a_, (0, 0, .4))
for q in (-1, 1): s.rod((q * .6, .6, -1.5), (q * 1.1, .04, -2.3), .07, T, METAL, n=7)
s = new("Antimatter mortar"); P, D, T, G = AGE[1]
for i in range(4): t = tau * (i + .5) / 4; s.loft([(.6 * sin(t), .9, .6 * cos(t)), (1.4 * sin(t), .75, 1.4 * cos(t)), (1.7 * sin(t), .12, 1.7 * cos(t))], [.15, .13, .09], P, METAL, 8); s.cyl(1.7 * sin(t), 0, 1.7 * cos(t), .3, .12, D, METAL, 10)
s.lathe(0, .7, 0, [(.7, 0), (.95, .2), (.95, .42), (.6, .6)], P, METAL, 16)
with s.push(0, 1.3, 0, 0, 1, .5):
    s.lathe(0, 0, 0, [(.5, -.1), (.62, .3), (.55, .7), (.42, 1.1), (.52, 1.75), (.6, 1.8)], D, METAL, 16); s.lathe(0, 1.78, 0, [(.46, 0), (.001, .03)], G, GLOW, 14)
    for y in (.3, .75, 1.3): s.lathe(0, y, 0, [(.6, 0), (.66, .05), (.6, .1)], T, METAL, 16)
    for i in range(3): t = tau * i / 3; s.loft([(.62 * sin(t), .1, .62 * cos(t)), (.8 * sin(t), .8, .8 * cos(t)), (.6 * sin(t), 1.5, .6 * cos(t))], [.06, .08, .05], T, METAL, 7, fine=2)
for q in (-1, 1): s.blob(q * 1.05, 1.15, -.55, .24, G, GLOW, 1, 10); ring(s, q * 1.05, 1.15, -.55, .29, .035, D, 14, code=METAL)
s = new("Worldbreaker"); P, D, T, G = AGE[2]
for q in (-1, 1): s.loft([(q * .95, .55, -2.2), (q * 1.15, .6, 0), (q * .95, .6, 2.4)], [(.18, .3), (.24, .36), (.06, .12)], P, METAL, 9, fine=2); s.loft([(q * .95, .22, -1.9), (q * 1.1, .2, 1.9)], [.05, .05], G, GLOW, 6); s.loft([(q * .8, .9, -.6), (q * .5, 1.5, -.2)], [.12, .09], T, METAL, 7)
s.loft([(0, 1.5, -1.9), (0, 1.65, -1.0), (0, 1.6, -.4)], [(.3, .3), (.5, .5), (.3, .3)], P, METAL, 12, fine=2)
for i in range(4): z = -.1 + i * .75; ring(s, 0, 1.65 + i * .07, z, .62 - i * .06, .085, P, 20, code=METAL); ring(s, 0, 1.65 + i * .07, z + .1, .52 - i * .06, .03, G, 20)
s.blob(0, 1.72, 1.0, .27, '06050d', PLAIN, 1, 14); ring(s, 0, 1.72, 1.0, .4, .025, G, 20, tip=.25); ring(s, 0, 1.72, 1.0, .36, .02, G, 20, tip=-.28); s.loft([(0, 1.9, 2.5), (0, 2.05, 4.0)], [.09, .008], G, GLOW, 8)

# ---- Ships.
s = engine(new("Hunter submersible"), SEA); P, D, T, G = AGE[0]; s.loft([(0, .1, -4.6), (0, .12, -3.2), (0, .15, 0), (0, .12, 3.0), (0, .06, 4.6)], [(.1, .1), (.6, .5), (.95, .7), (.8, .55), (.05, .05)], '55636f', METAL, 14, fine=2); s.loft([(0, .8, -.9), (0, 1.15, .1), (0, .75, 1.2)], [(.14, .1), (.26, .42), (.1, .1)], P, METAL, 9, fine=2)
for q in (-1, 1): s.loft([(q * .7, .15, .6), (q * 2.2, .1, -.7), (q * 2.5, .1, -1.4)], [(.5, .07), (.3, .05), (.05, .02)], P, METAL, 8, fine=2); s.loft([(q * .82, .35, -2.4), (q * .82, .4, 2.2)], [.035, .035], G, GLOW, 6); jet(s, q * .45, .1, -4.0, .22, G)
s.loft([(0, .5, 2.5), (0, .46, 3.5)], [(.3, .1), (.1, .05)], G, GLASS, 7)
s = engine(new("Grav cutter"), SEA); P, D, T, G = AGE[1]; s.loft([(0, .9, -3.6), (0, 1.05, -1.5), (0, 1.0, 1.5), (0, 1.15, 4.4)], [(.8, .34), (1.0, .46), (.8, .4), (.05, .06)], P, METAL, 10, fine=3); s.loft([(0, 1.45, -1.8), (0, 1.75, -.6), (0, 1.4, .9)], [(.4, .2), (.5, .32), (.2, .1)], D, METAL, 9, fine=2); s.box(0, 1.72, -.05, .55, .13, .3, G, GLASS)
for q in (-1, 1):
    s.loft([(q * .8, .95, -1.0), (q * 1.7, .5, -.9), (q * 1.9, .1, -.9)], [(.4, .07), (.32, .07), (.3, .1)], P, METAL, 8, fine=2); s.loft([(q * 1.9, .08, -3.0), (q * 1.9, .1, -.6), (q * 1.9, .12, 1.9)], [(.16, .12), (.24, .16), (.03, .03)], T, METAL, 9, fine=2); s.loft([(q * 1.9, -.02, -2.6), (q * 1.9, -.02, 1.2)], [.05, .05], G, GLOW, 6); jet(s, q * .5, .95, -3.65, .26, G); s.rod((q * .45, 1.4, 1.2), (q * .45, 1.45, 2.6), .05, D, METAL, n=8)
s.cyl(0, 1.32, 1.6, .28, .2, D, METAL, 12)
s = engine(new("Phase submersible"), SEA); P, D, T, G = AGE[2]; s.loft([(0, .1, -4.8), (0, .3, -3), (0, .25, 0), (0, .2, 2.8), (0, .1, 4.4)], [(.04, .05), (.3, .24), (.8, .5), (.95, .42), (.1, .08)], P, METAL, 12, fine=3)
for q in (-1, 1): s.loft([(q * .6, .3, 1.8), (q * 2.2, .5, .4), (q * 3.1, .2, -1.4), (q * 3.0, .0, -2.6)], [(.9, .1), (.7, .09), (.3, .05), (.01, .01)], P, METAL, 9, fine=3); s.loft([(q * .7, .42, 1.9), (q * 2.2, .6, .7), (q * 3.05, .28, -1.2)], [.035] * 3, G, GLOW, 5, fine=3); s.blob(q * .45, .5, 3.2, .11, G, GLOW, .7, 8)
ring(s, 0, .3, -2.4, .85, .04, G, 22); ring(s, 0, .3, -3.2, .6, .035, G, 20); s.loft([(0, .6, -.8), (0, 1.0, .1), (0, .6, 1.1)], [(.1, .1), (.18, .3), (.05, .05)], T, METAL, 8, fine=2)
def capital(name, a, L, W):
    s = engine(new(name), SEA); P, D, T, G = AGE[a]; s.loft([(0, .35, -L / 2), (0, .5, -L * .3), (0, .5, L * .15), (0, .75, L / 2)], [(W * .42, .6), (W * .5, .75), (W * .46, .72), (.06, .2)], P, METAL, 8, fine=3); s.box(0, 1.05, -L * .1, W * .7, .14, L * .66, D, METAL, top=.96); return s, P, D, T, G
s, P, D, T, G = capital("Arsenal ship", 0, 13, 2.7); s.box(0, 1.15, -3.4, 1.7, 1.0, 2.0, P, METAL, top=.72); s.box(0, 2.1, -3.4, 1.0, .7, 1.1, P, METAL, top=.7); s.box(0, 1.75, -2.52, 1.2, .16, .06, G, GLOW); s.rod((0, 2.7, -3.5), (0, 3.7, -3.6), .05, D, METAL)
for i in range(6):
    for q in (-1, 0, 1): s.box(q * .52, 1.16, -1.5 + i * .82, .4, .1, .62, P, METAL); s.box(q * .52, 1.25, -1.5 + i * .82, .26, .03, .44, ['c23b2a', D][i % 2], METAL)
s.cyl(0, 1.16, 3.9, .4, .3, P, METAL, 12); [s.rod((q * .12, 1.36, 4.0), (q * .12, 1.5, 5.3), .05, D, METAL, n=8) for q in (-1, 1)]; [s.box(q * 1.2, .62, -.8, .04, .08, 5, G, GLOW) for q in (-1, 1)]
s, P, D, T, G = capital("Fusion dreadnought", 1, 14, 3.1); s.box(0, 1.15, -1.8, 1.9, .9, 3.4, P, METAL, top=.8); s.box(0, 2.0, -1.5, 1.2, 1.0, 1.6, P, METAL, top=.72); s.box(0, 2.45, -.7, .9, .18, .08, G, GLOW)
s.blob(0, 2.2, -3.4, .62, G, GLOW, .9, 14); [ring(s, 0, 2.2, -3.4, .68, .07, T, 18, code=METAL, tip=t) for t in (-.3, .3)]
for z, y in ((4.0, 1.15), (2.2, 1.6), (-5.2, 1.15)):
    s.cyl(0, 1.12, z, .5, y - 1.0, D, METAL, 14); s.loft([(0, y + .3, z - .7), (0, y + .34, z + .1), (0, y + .3, z + .7)], [(.6, .22), (.74, .3), (.5, .2)], P, METAL, 9); k = 1 if z > 0 else -1
    for q in (-.3, 0, .3): s.rod((q, y + .34, z + .5 * k), (q, y + .55, z + 2.2 * k), .075, T, METAL, n=8); s.blob(q, y + .55, z + 2.22 * k, .085, G, GLOW, 1, 6)
for q in (-1, 1): [s.blob(q * 1.52, .72, -4.5 + i * 1.3, .13, G, GLOW, 1, 7) for i in range(7)]; s.loft([(q * 1.5, 1.0, -5.0), (q * 1.55, 1.05, 3.2)], [.07, .05], T, METAL, 7)
s = engine(new("Leviathan"), SEA); P, D, T, G = AGE[2]; s.loft([(0, .5, -6.8), (0, .8, -4.5), (0, 1.0, -1), (0, .9, 2.8), (0, .5, 6.4)], [(.08, .1), (.8, .5), (1.5, .95), (1.35, .8), (.12, .12)], P, METAL, 14, fine=3)
for i in range(6): z = -4.2 + i * 1.5; w = 1.55 - abs(i - 2.6) * .16; s.loft([(-w, .7, z), (-w * .7, 1.65, z - .1), (0, 2.05, z - .15), (w * .7, 1.65, z - .1), (w, .7, z)], [(.24, .09)] * 5, T, METAL, 7, fine=2, up=(0, 0, 1)); s.loft([(0, 2.0, z), (0, 2.9 - abs(i - 2) * .25, z - .7)], [(.05, .3), (.005, .02)], P, METAL, 6)
for q in (-1, 1): s.loft([(q * 1.2, .8, 2.2), (q * 2.6, .7, .8), (q * 3.4, .3, -1.2)], [(.7, .1), (.5, .08), (.02, .02)], P, METAL, 8, fine=3); s.loft([(q * 1.25, .95, 3.4), (q * 1.55, .95, 0), (q * 1.1, .85, -3.6)], [.05] * 3, G, GLOW, 6, fine=3); s.blob(q * .62, 1.15, 4.4, .17, G, GLOW, .8, 9)
s.blob(0, 2.75, 1.1, .33, '06050d', PLAIN, 1, 14); ring(s, 0, 2.75, 1.1, .5, .035, G, 22, tip=.3); ring(s, 0, 2.75, 1.1, .46, .03, G, 22, tip=-.34); ring(s, 0, .9, -5.2, 1.0, .05, G, 24)

# ---- Aircraft.
def plate(s, q, pts, c, t=.07, code=METAL):
    """A flat wing given by its outline seen from above, on the side q."""
    n = len(pts); v = [(q * x, y + t, z) for x, y, z in pts] + [(q * x, y - t, z) for x, y, z in pts]
    s.add(v, [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(i, (i + 1) % n, (i + 1) % n + n, i + n) for i in range(n)], c, code)
s = engine(new("Swarm fighter"), AIR); P, D, T, G = AGE[0]; s.loft([(0, 0, -1.7), (0, .05, -.6), (0, .03, .9), (0, 0, 2.3)], [(.3, .16), (.44, .28), (.26, .18), (.02, .02)], P, METAL, 10, fine=2); s.blob(0, .13, .95, .12, G, GLOW, .8, 8); jet(s, 0, 0, -1.75, .2, G)
for q in (-1, 1): plate(s, q, [(.25, 0, .7), (1.7, -.12, -.5), (2.2, -.16, -1.6), (1.5, -.1, -1.3), (.3, 0, -1.3)], P); plate(s, q, [(.2, .1, -1.0), (.62, .75, -1.7), (.62, .75, -2.0), (.2, .1, -1.7)], T, .03); s.rod((q * 1.3, -.2, -.7), (q * 1.3, -.2, .5), .05, D, METAL, n=7); s.box(q * 1.15, .0, -.75, .7, .02, .06, G, GLOW)
s = engine(new("Star fighter"), AIR); P, D, T, G = AGE[1]; s.loft([(0, 0, -2.0), (0, .1, -.8), (0, .08, 1.2), (0, 0, 3.6)], [(.4, .3), (.55, .42), (.36, .3), (.03, .03)], P, METAL, 11, fine=3); s.loft([(0, .32, .1), (0, .52, .8), (0, .24, 1.9)], [.1, .22, .05], 'ffd890', GLASS, 9, fine=2)
for q in (-1, 1):
    for y, d in ((.12, .75), (-.12, -.75)): plate(s, q, [(.4, y, .5), (2.7, y + d, -1.2), (2.7, y + d, -1.9), (.4, y, -1.6)], P, .05); s.rod((q * 2.7, y + d, -1.9), (q * 2.7, y + d, .7), .05, T, METAL, n=8); s.blob(q * 2.7, y + d, .72, .06, G, GLOW, 1, 6)
    s.loft([(q * .62, 0, -2.2), (q * .66, 0, .1)], [.26, .2], D, METAL, 11); jet(s, q * .62, 0, -2.25, .23, G); s.loft([(q * .4, .28, -1.8), (q * .4, .3, .6)], [.03, .03], G, GLOW, 5)
s = engine(new("Phase fighter"), AIR); P, D, T, G = AGE[2]; s.loft([(0, 0, -1.2), (0, .06, .2), (0, 0, 3.4)], [(.1, .08), (.42, .24), (.015, .015)], P, METAL, 10, fine=3); s.blob(0, .12, .2, .24, G, GLOW, .7, 11)
for q in (-1, 1): s.loft([(q * .5, .05, 1.6), (q * 1.5, .15, .2), (q * 2.1, .1, -1.4), (q * 1.5, 0, -2.9)], [(.03, .02), (.34, .06), (.3, .05), (.01, .01)], P, METAL, 8, fine=3, up=(0, 1, 0)); s.loft([(q * .5, .12, 1.5), (q * 1.5, .23, .2), (q * 2.1, .17, -1.4)], [.03] * 3, G, GLOW, 5, fine=3); s.loft([(q * .3, .04, .2), (q * 1.4, .13, .1)], [.03, .03], G, GLOW, 5)
ring(s, 0, .05, -1.1, .5, .03, G, 20); ring(s, 0, .05, -1.7, .32, .025, G, 18)
s = engine(new("Stratospheric bomber"), AIR); P, D, T, G = AGE[0]; s.loft([(0, 0, -3.2), (0, .12, -1), (0, .12, 1.6), (0, 0, 4.2)], [(1.0, .2), (1.1, .46), (.75, .4), (.03, .03)], P, METAL, 10, fine=3); s.loft([(0, .42, 1.4), (0, .46, 2.1), (0, .22, 3.0)], [(.3, .06), (.3, .1), (.08, .04)], G, GLASS, 8)
for q in (-1, 1): plate(s, q, [(.7, .08, 2.0), (6.0, .3, -2.4), (6.2, .3, -3.2), (3.2, .2, -2.2), (2.1, .12, -3.4), (.7, .08, -2.7)], P, .09); plate(s, q, [(.8, .18, 1.7), (5.9, .41, -2.45), (5.9, .41, -2.6), (.8, .18, 1.4)], T, .02); jet(s, q * .55, .05, -3.2, .26, G); jet(s, q * 1.4, .1, -3.0, .2, G); s.box(q * 5.9, .42, -2.8, .2, .06, .5, 'ff5a3a', GLOW)
s.box(0, -.42, -.4, .9, .12, 2.6, D, METAL)
s = engine(new("Antimatter bomber"), AIR); P, D, T, G = AGE[1]; s.loft([(0, 0, -4.4), (0, .15, -2), (0, .15, 1.8), (0, 0, 4.6)], [(.55, .5), (.85, .7), (.7, .6), (.12, .1)], P, METAL, 12, fine=2); s.box(0, .6, 2.2, .7, .26, .9, 'ffd890', GLASS, top=.7)
for q in (-1, 1):
    plate(s, q, [(.6, .2, 1.5), (5.2, .35, .2), (5.2, .35, -1.0), (.6, .2, -2.0)], P, .12); plate(s, q, [(.4, .3, -3.2), (1.6, 1.6, -4.4), (1.6, 1.6, -5.0), (.4, .3, -4.4)], P, .06)
    for x in (2.0, 3.8): s.loft([(q * x, -.1, -2.0), (q * x, -.1, 1.7)], [.36, .3], D, METAL, 12); jet(s, q * x, -.1, -2.05, .32, G); s.loft([(q * x, -.1, 1.65), (q * x, -.1, 1.8)], [.32, .2], T, METAL, 12)
    s.blob(q * 1.0, -.45, -.3, .32, G, GLOW, 1, 11); ring(s, q * 1.0, -.45, -.3, .37, .05, T, 16, code=METAL)
s = engine(new("Eclipse bomber"), AIR); P, D, T, G = AGE[2]; s.loft([(0, 0, 3.6), (0, .16, 1.8), (0, .16, 0), (0, 0, -1.4)], [(.04, .04), (.8, .34), (.9, .4), (.2, .15)], P, METAL, 12, fine=3)
for q in (-1, 1): s.loft([(q * .4, .1, 1.5), (q * 2.6, .25, .9), (q * 4.6, .2, -1.0), (q * 5.0, .05, -3.6)], [(1.1, .13), (.9, .11), (.6, .08), (.01, .01)], P, METAL, 10, fine=3); s.loft([(q * .6, .22, 2.0), (q * 2.6, .38, 1.5), (q * 4.8, .28, -.8)], [.04] * 3, G, GLOW, 5, fine=3); [s.blob(q * (1.3 + i * 1.1), .12, -.6 - i * .5, .16, G, GLOW, .6, 8) for i in range(3)]
s.blob(0, .1, -2.0, .55, '06050d', PLAIN, 1, 16); ring(s, 0, .1, -2.0, .74, .05, G, 26); flatring(s, 0, .1, -2.0, .82, .035, G, 26)

if __name__ == "__main__":
    finish(F, ao=.24, low=.86, high=.2)
    print({s.name: s.tris() for s in F}, len(F), sum(s.tris() for s in F))
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/future.glb"), F)
