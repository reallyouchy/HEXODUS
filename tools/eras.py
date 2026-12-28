"""Public buildings, works of the land and yards in the dress of later ages. Run: python tools/eras.py [--list]. Writes art/eras.glb.

<building>_a, _c, _d and _e take the place of <building> in the ages that src/townscape.gd dress() gives them: _a the first
four ages, _c Late Middle and Early Modern, _d Industrial and Information, _e all that follows. tools/ages.py holds a few more.
Yard_<age> is what stands about a public building, and Gear_<age> what stands about a work of the land, one for every age.
Floors lie at height zero and fronts face +z, as in tools/civic.py.
"""
import sys, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
S = []
OAK, BARK, DARK, STEEL, WHITE = '7a5a3c', '4b3626', '2a211c', '8d979e', 'eef2f1'
GLOWS = '58d8e8'
class Era:
    """The way an age builds: walls, trim, roofs and lights."""
    def __init__(e, key): e.k = key
C, D, E = Era('c'), Era('d'), Era('e')
def new(name): s = Shape(name, len(S) * 7 + 501); S.append(s); return s

# Parts ----------------------------------------------------------------------------------------
def paving(s, e, w, d):
    c = {'c': 'b9ab92', 'd': '9a9c98', 'e': 'd9dfde'}[e.k]
    s.box(0, -.022, 0, w, .0226, d, c, STONE if e.k == 'c' else PLASTER)
    if e.k == 'e':
        for q in (-1, 1): s.box(0, .0004, q * d * .475, w * .9, .0006, .0008, GLOWS, GLOW)
def shell(s, x, z, w, h, d, c=WHITE, glow=GLOWS, y=0):
    """A smooth white hall of the coming ages, with a band of light at its foot and glass at its brow."""
    n = 32; prof = [(1, 0), (1.02, h * .1), (1, h * .55), (.9, h * .8), (.62, h * .95), (.001, h)]; v = []; f = []
    for r, yy in prof:
        for i in range(n):
            a = tau * i / n; q = (abs(sin(a)) ** 3.4 + abs(cos(a)) ** 3.4) ** (-1 / 3.4); v.append((sin(a) * q * r * w / 2, yy, cos(a) * q * r * d / 2))
    for q in range(len(prof) - 1):
        for i in range(n): j = (i + 1) % n; f.append((q * n + i, q * n + j, q * n + n + j, q * n + n + i))
    with s.push(x, y, z): s.add(v, f + [tuple(range(n))[::-1]], c, PLASTER, True, jitter=0)
    for yy, hh, k, cc, code in ((h * .06, .0011, 1.035, glow, GLOW), (h * .3, h * .17, 1.022, '4f8fa4', GLASS)):
        v = [(sin(tau * i / n) * ((abs(sin(tau * i / n)) ** 3.4 + abs(cos(tau * i / n)) ** 3.4) ** (-1 / 3.4)) * k * w / 2, b, cos(tau * i / n) * ((abs(sin(tau * i / n)) ** 3.4 + abs(cos(tau * i / n)) ** 3.4) ** (-1 / 3.4)) * k * d / 2) for b in (0, hh) for i in range(n)]
        with s.push(x, y + yy, z): s.add(v, [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)] + [tuple(range(n, 2 * n))], cc, code, jitter=0)
def hall(s, e, x, z, w, h, d, c=None, roof=None, y=0):
    """The body of a building: brick and slate, then concrete and ribbons of glass, then a shell."""
    if e.k == 'c':
        c = c or 'b9694c'; s.box(x, y - .012, z, w * 1.03, .0145, d * 1.03, 'cbbfa6', STONE); s.box(x, y, z, w, h, d, c, FACADE); s.box(x, y + h - .001, z, w * 1.05, .0018, d * 1.05, 'eadfc8', STONE)
        for a in (-1, 1):
            for b in (-1, 1): s.box(x + a * w * .49, y, z + b * d * .49, .0024, h, .0024, 'eadfc8', STONE)
        if roof != 'none': s.hip(x, y + h + .0008, z, w, min(w, d) * .3, d, roof or '555c66', TILE, over=.04, ridge=.55)
    elif e.k == 'd':
        n = max(1, round(h / .0095)); hh = h / n
        for i in range(n): s.box(x, y + hh * i, z, w * .965, hh, d * .965, '4d6c7c', GLASS); s.box(x, y + hh * i - (.012 if i == 0 and y == 0 else 0), z, w, hh * .42 + (.012 if i == 0 and y == 0 else 0), d, c or 'd3d0c6', PLASTER)
        s.box(x, y + h, z, w * 1.01, .0016, d * 1.01, c or 'd3d0c6', PLASTER)
        if roof != 'none': s.box(x - w * .22, y + h + .0016, z - d * .15, w * .2, .0034, d * .22, 'a5aaa8', METAL); s.box(x + w * .2, y + h + .0016, z + d * .1, w * .12, .0026, d * .16, '8f9694', METAL)
    else: shell(s, x, z, w, h * 1.12, d, c or WHITE, roof or GLOWS, y)
def door(s, e, x, y, z, w=.006, h=.0095):
    if e.k == 'c': s.box(x, y, z, w, h, .0012, '4a2f22', WOOD); s.box(x, y + h, z + .0004, w + .003, .0014, .002, 'eadfc8', STONE)
    elif e.k == 'd': s.box(x, y, z, w * 1.7, h, .0012, '3a5562', GLASS); s.box(x, y + h, z + .002, w * 2.3, .001, .0055, 'e8e6de', METAL)
    else: s.box(x, y, z, w, h, .0016, 'bdf4ff', GLOW)
def lamp(s, e, x, z, h=.012):
    s.rod((x, -.004, z), (x, h, z), .0005, {'c': '2f3a38', 'd': '9aa2a4', 'e': 'dfe6e6'}[e.k], METAL, n=5); s.blob(x, h + .0008, z, .0011, 'ffe2a0' if e.k != 'e' else 'bff4ff', GLOW, 1, 6)
def pillars(s, x, y, z, w, h, n, c='f0e8d8', r=.0014): [s.column(x - w / 2 + w * i / (n - 1), y, z, r, h, c, 9) for i in range(n)]
def porch(s, e, x, z, w, h, n=6, y=0, c='f0e8d8'):
    """A front that says the building belongs to everyone."""
    if e.k == 'c':
        for i in range(3): s.box(x, y - .012, z + .006 - i * .0014, w + .004 - i * .001, .012 + .0011 * (i + 1), .012, 'd8cdb8', STONE)
        pillars(s, x, y + .003, z + .006, w * .92, h, n, c); s.box(x, y + h + .003, z + .0035, w, .0026, .0092, c, STONE); s.gable(x, y + h + .0062, z + .0035, w, w * .16, .009, c, STONE, over=.04)
    elif e.k == 'd':
        [s.box(x - w / 2 + w * i / (n - 1), y, z + .007, .0016, h, .0022, 'ece9df', PLASTER) for i in range(n)]; s.box(x, y + h, z + .0045, w + .003, .0024, .0105, 'ece9df', PLASTER)
    else:
        [s.loft([(x - w / 2 + w * i / (n - 1), y, z + .0085), (x - w / 2 + w * i / (n - 1), y + h * .7, z + .006), (x - w / 2 + w * i / (n - 1), y + h, z)], [.0011, .0009, .0006], 'dfe7e8', METAL, 6, fine=2) for i in range(n)]
def turret(s, e, x, z, w, h, clock=True, y=0):
    if e.k == 'c':
        s.box(x, y, z, w, h, w, 'c9b896', STONE); s.box(x, y + h, z, w * 1.14, .0016, w * 1.14, 'eadfc8', STONE); s.lathe(x, y + h + .0016, z, [(w * .62, 0), (w * .5, w * .4), (w * .2, w * .8), (.0003, w * 1.7)], '5f8f7c', METAL, 8)
    elif e.k == 'd': s.box(x, y, z, w * .8, h * 1.1, w * .8, 'd9d5c9', PLASTER); s.box(x, y, z + w * .41, w * .3, h * 1.08, .0006, '4d6c7c', GLASS)
    else: s.lathe(x, y, z, [(w * .5, 0), (w * .28, h * .4), (w * .2, h * .9), (.0003, h * 1.25)], WHITE, PLASTER, 14); s.cyl(x, y + h * .9, z, w * .5, .0008, GLOWS, GLOW, 18)
    if clock and e.k != 'e':
        for a in range(4):
            with s.push(x, y + h * .82, z, a * pi / 2): s.push(0, 0, w * (.5 if e.k == 'c' else .4) + .0003, 0, 1, pi / 2); s.cyl(0, 0, 0, w * .32, .0006, 'f8f3e4', PLASTER, 14); s.stack.pop(); s.box(0, 0, w * (.5 if e.k == 'c' else .4) + .001, .0004, w * .24, .0003, DARK, PLAIN)
def flag(s, x, y, z, h, c='b5392f'): s.rod((x, y, z), (x, y + h, z), .0005, STEEL, METAL, n=5); s.box(x + .0036, y + h - .0046, z, .0068, .0042, .0004, c, THATCH)
def stack(s, e, x, z, h, r=.0026, y=0):
    if e.k == 'c': s.cyl(x, y - .01, z, r * 1.2, h + .01, 'a45a42', STONE, 12, r * .8); s.cyl(x, y + h, z, r, .0016, 'd9ccb0', STONE, 12)
    elif e.k == 'd': s.cyl(x, y - .01, z, r, h + .01, 'cfd3d2', METAL, 14, r * .85); [s.cyl(x, y + h * q, z, r * 1.02, .002, 'c2503c', METAL, 14, r) for q in (.78, .92)]
    else: s.lathe(x, y - .01, z, [(r * 1.5, 0), (r * .7, h * .6), (r * 1.1, h)], WHITE, PLASTER, 14); s.cyl(x, y + h - .01, z, r * .9, .0006, GLOWS, GLOW, 14)
def tank(s, x, z, r, h, c='d3d5d0'): s.cyl(x, -.012, z, r, h + .012, c, METAL, 18); s.lathe(x, h, z, [(r, 0), (r * .5, r * .22), (.0003, r * .28)], c, METAL, 18)
def arch_roof(s, x, y, z, w, h, d, c, code=GLASS, ribs='3d5a52', yaw=0, n=12):
    with s.push(x, y, z, yaw):
        v = [(-cos(pi * i / n) * w / 2, sin(pi * i / n) * h, q * d / 2) for q in (-1, 1) for i in range(n + 1)]
        s.add(v, [(i, i + 1, i + n + 2, i + n + 1) for i in range(n)], c, code, smooth=True, sheet=True); s.add(v, [(i + n + 1, i + n + 2, i + 1, i) for i in range(n)], c, code, smooth=True, sheet=True)
        for q in (-1, 1): s.sheet([(-cos(pi * i / n) * w / 2, sin(pi * i / n) * h, q * d / 2) for i in range(n + 1)], [tuple(range(n + 1))], c, code, (0, 0, q))
        m = max(3, int(d / .009))
        for i in range(m + 1): s.loft([(-cos(pi * k / n) * w * .507, sin(pi * k / n) * h * 1.014, -d / 2 + d * i / m) for k in range(n + 1)], [.0006] * (n + 1), ribs, METAL, 4)
def halo(s, x, y, z, r, c=GLOWS, t=.0008): s.loft([(x + cos(tau * i / 30) * r, y, z + sin(tau * i / 30) * r) for i in range(31)], [t] * 31, c, GLOW, 5)
def green(s, x, z, r=.004): s.tree(x, 0, z, r * 3.2)
def disc(s, x, y, z, r, c, code=PLAIN, t=.0007): s.push(x, y, z, 0, 1, pi / 2); s.cyl(0, 0, 0, r, t, c, code, 20); s.stack.pop()

# Public buildings ------------------------------------------------------------------------------
B = {}
def of(name, *eras):
    def wrap(f): B[name] = (f, eras); return f
    return wrap

@of("Temple", C, D, E)
def temple(s, e):
    paving(s, e, .06, .078)
    if e.k == 'c':  # a tall nave with buttresses, a rose window and a spire
        s.box(0, -.012, -.004, .026, .042, .054, 'cfc4ac', FACADE); s.gable(0, .03, -.004, .026, .02, .054, '55606b', TILE, over=.06)
        for z in range(6):
            for q in (-1, 1): s.box(q * .0175, -.012, -.026 + .0095 * z, .0032, .034, .0022, 'bcb097', STONE, top=.7); s.box(q * .0135, .006, -.0215 + .0095 * z, .0008, .017, .0036, '5a6fae', GLASS)
        s.box(0, -.012, .0255, .017, .066, .015, 'd6ccb6', STONE); s.lathe(0, .054, .0255, [(.0098, 0), (.0002, .042)], '5f8f7c', METAL, 8, False); disc(s, 0, .034, .033, .0052, '7a5ac0', GLASS); door(s, e, 0, 0, .0332, .007, .013)
        for q in (-1, 1): s.lathe(q * .0085, .054, .031, [(.0018, 0), (.0002, .01)], '5f8f7c', METAL, 6)
    elif e.k == 'd':  # folded planes of concrete about a wall of coloured glass
        for i in range(6): z = -.028 + .0095 * i; h = .03 + .0046 * i; s.add([(-.02, -.01, z), (.02, -.01, z), (0, h, z), (-.02, -.01, z + .008), (.02, -.01, z + .008), (0, h + .004, z + .008)], [(0, 1, 2), (3, 4, 5), (0, 3, 5, 2), (1, 4, 5, 2), (0, 1, 4, 3)], 'dcd9cf', PLASTER)
        s.sheet([(-.017, .0005, .0288), (.017, .0005, .0288), (0, .05, .0288)], [(0, 1, 2)], '5a78c8', GLASS, (0, 0, 1)); s.box(.026, -.01, .024, .004, .076, .004, 'dcd9cf', PLASTER); halo(s, .026, .072, .024, .0052, 'ffe2a0'); door(s, e, 0, 0, .0292)
    else:  # petals of light round an open floor
        s.cyl(0, 0, 0, .025, .0012, 'f2e6c4', GLOW, 30)
        for i in range(8):
            a = tau * i / 8; s.loft([(cos(a) * .024, 0, sin(a) * .024), (cos(a) * .029, .02, sin(a) * .029), (cos(a) * .017, .042, sin(a) * .017), (cos(a) * .003, .058, sin(a) * .003)], [(.0072, .0009), (.0086, .0009), (.005, .0007), (.0006, .0004)], WHITE, PLASTER, 8, fine=3)
        s.moving(BOB, .002, .9); s.blob(0, .027, 0, .0066, 'ffe9a8', GLOW, 1, 18); s.still()

@of("Theater", C, D, E)
def theater(s, e):
    paving(s, e, .078, .066); hall(s, e, 0, .004, .05, .024, .034, 'd8b27c' if e.k == 'c' else None); s.box(0, .012, -.012, .034, .03, .018, {'c': 'cfa56c', 'd': '9c4a44', 'e': 'd8e0e2'}[e.k], FACADE if e.k == 'c' else PLASTER)
    porch(s, e, 0, .0212, .034, .014, 6); door(s, e, 0, 0, .0215)
    if e.k == 'c': s.lathe(0, .042, -.012, [(.019, 0), (.017, .007), (.009, .013), (.0003, .016)], '5f8f7c', METAL, 20, sz=.6)
    elif e.k == 'd': s.box(0, .0165, .0335, .03, .0068, .0014, 'fff0c0', GLOW); [s.box(-.013 + .0052 * i, .0176, .0343, .0034, .0044, .0004, 'b0302c', PLAIN) for i in range(6)]; s.box(.0225, .008, .0295, .0028, .034, .0028, 'e8503c', GLOW)
    else: halo(s, 0, .046, -.004, .02, 'ff8ad8'); halo(s, 0, .051, -.004, .013, '8ad8ff')
    [lamp(s, e, q * .031, .028) for q in (-1, 1)]

@of("School", C, D, E)
def school(s, e):
    paving(s, e, .08, .056); hall(s, e, 0, -.006, .062, .019, .022); door(s, e, 0, 0, .0055 if e.k != 'e' else .0062)
    if e.k == 'c': turret(s, e, 0, -.002, .0088, .034); [s.rod((x, 0, .018), (x, .0055, .018), .0004, OAK, WOOD, n=4) for x in [-.034 + .0062 * i for i in range(12) if i not in (5, 6)]]; s.rod((-.034, .0045, .018), (-.006, .0045, .018), .0003, OAK, WOOD, n=4); s.rod((.0062, .0045, .018), (.034, .0045, .018), .0003, OAK, WOOD, n=4)
    elif e.k == 'd':
        s.box(.022, .0004, .0165, .026, .0006, .0145, '4a7a5a', PLASTER); [s.box(.022, .0011, .0165 + q * .007, .026, .0002, .0004, WHITE, PLAIN) for q in (-1, 0, 1)]; [s.rod((.022 + q * .0125, 0, .0165), (.022 + q * .0125, .0072, .0165), .0004, STEEL, METAL, n=4) for q in (-1, 1)]
        s.box(-.024, .0005, .0175, .0165, .0066, .0056, 'e0a82c', METAL); s.box(-.024, .003, .0175, .0168, .0018, .0058, '33464f', GLASS); flag(s, 0, 0, .017, .022, '3f6d9a')
    else: [shell(s, x, .016, .0125, .009, .0125, c) for x, c in ((-.022, 'f4d58a'), (-.005, 'a8dcc0'), (.013, 'f0a8a0'), (.028, 'a8c4f0'))]; s.moving(BOB, .0015, 1.4); s.blob(0, .034, -.004, .0042, '8ad8ff', GLASS, 1, 16); halo(s, 0, .034, -.004, .0068, 'ffe2a0', .0004); s.still()

@of("University", C, D, E)
def university(s, e):
    paving(s, e, .09, .078)
    for x, z, w, d in ((0, -.024, .068, .0165), (-.0265, .004, .015, .042), (.0265, .004, .015, .042)): hall(s, e, x, z, w, .021, d, 'c08a64' if e.k == 'c' else None)
    s.box(0, .0002, .006, .036, .0012, .036, '5f8a48', LEAF); [green(s, x, z, .0036) for x, z in ((-.012, .015), (.012, .015), (-.01, -.004), (.01, -.004))]
    turret(s, e, 0, -.017, .0115, .05 if e.k != 'd' else .058)
    if e.k == 'c': s.arch(0, 0, .027, .013, .0165, .005, 'd6ccb6', STONE); [s.box(q * .0128, 0, .027, .013, .0068, .002, 'b9694c', STONE) for q in (-1, 1)]
    elif e.k == 'd': s.box(.0265, .021, .016, .014, .016, .014, '4d6c7c', GLASS)
    else: halo(s, 0, .0265, .003, .029, GLOWS, .0011)

@of("Hospital", C, D, E)
def hospital(s, e):
    paving(s, e, .088, .066); w = 'efe6d6' if e.k == 'c' else ('f0f1ee' if e.k == 'd' else WHITE)
    hall(s, e, 0, -.008, .068, .026 if e.k != 'd' else .04, .024, w); [hall(s, e, q * .026, .013, .015, .019, .022, w) for q in (-1, 1)]; door(s, e, 0, 0, .0045 if e.k != 'e' else .0052)
    y = {'c': .015, 'd': .031, 'e': .03}[e.k]; z = .0046 if e.k != 'e' else -.002; s.box(0, y, z, .0022, .0074, .0012, 'd8392f', GLOW if e.k != 'c' else PLASTER); s.box(0, y + .0026, z, .0074, .0022, .0012, 'd8392f', GLOW if e.k != 'c' else PLASTER)
    if e.k == 'd': s.cyl(-.018, .042, -.008, .0092, .0008, '6d7470', PLASTER, 20); s.box(-.018, .0429, -.008, .0014, .0003, .0072, WHITE); s.box(-.0205, .0429, -.008, .0014, .0003, .0072, WHITE); s.box(.013, .0002, .024, .011, .0062, .0052, WHITE, METAL); s.box(.013, .0062, .024, .003, .0008, .003, 'e8503c', GLOW)
    if e.k == 'c': [s.box(q * .017, .026, -.008, .0032, .012, .0032, 'a45a42', STONE) for q in (-1, 1)]
    if e.k == 'e': halo(s, 0, .037, -.008, .017, '9affc0'); [lamp(s, e, q * .012, .024) for q in (-1, 1)]

@of("Courthouse", C, D, E)
def court(s, e):
    paving(s, e, .076, .07); hall(s, e, 0, -.006, .054, .024, .034, 'e2d8c2' if e.k == 'c' else None, 'none' if e.k != 'e' else None); porch(s, e, 0, .0105, .044, .0185, 8)
    if e.k == 'c': s.cyl(0, .0258, -.006, .0125, .01, 'e8dfca', STONE, 22); [s.column(cos(tau * i / 12) * .0138, .0258, -.006 + sin(tau * i / 12) * .0138, .0009, .009, 'f4ecdc', 7) for i in range(12)]; s.dome(0, .0358, -.006, .0135, .0125, '5f8f7c', METAL, 24, 7); s.person(0, .048, -.006, .008, 'e3b23c')
    else:
        y = .026 if e.k == 'd' else .032; s.rod((0, y, 0), (0, y + .017, 0), .0009, 'c9a24a', METAL, n=8); s.rod((-.0095, y + .015, 0), (.0095, y + .015, 0), .0006, 'c9a24a', METAL, n=6)
        for q in (-1, 1): s.rod((q * .0095, y + .015, 0), (q * .0095, y + .007, 0), .0002, 'c9a24a', METAL, n=3); s.lathe(q * .0095, y + .0055, 0, [(.0004, 0), (.0034, .0014), (.0038, .0018)], 'e3b23c', METAL if e.k == 'd' else GLOW, 12)

@of("Harbor", C, D, E)
def harbor(s, e):
    q = {'c': 'a89a80', 'd': 'a3a5a0', 'e': 'd5dcdc'}[e.k]
    s.box(0, -.03, -.016, .09, .0325, .026, q, STONE if e.k == 'c' else PLASTER); [s.box(x, -.03, .012, .008, .0325, .034, q, STONE if e.k == 'c' else PLASTER) for x in (-.034, .034)]
    if e.k == 'c':
        for x in (-.027, -.009, .009): s.box(x, .0025, -.02, .0165, .015, .0145, ['b9694c', 'a4583f', 'c27a58'][int(x * 100) % 3], FACADE); s.gable(x, .0175, -.02, .0165, .009, .0145, '4f4a4a', TILE, over=.05)
        s.lathe(.036, .0025, .025, [(.004, 0), (.0028, .024)], 'eee6d6', PLASTER, 14); s.cyl(.036, .0265, .025, .0024, .004, 'ffe2a0', GLOW, 10); s.lathe(.036, .0305, .025, [(.0034, 0), (.0003, .004)], 'b5392f', METAL, 10)
        s.rod((.022, .0025, -.012), (.022, .019, -.012), .0012, OAK, WOOD, n=6); s.rod((.022, .012, -.012), (.022, .024, .004), .0009, OAK, WOOD, n=6); s.rod((.022, .024, .004), (.022, .012, .004), .0002, DARK, n=3)
    elif e.k == 'd':
        r = s.rng
        for i in range(8):
            for k in range(r.randint(1, 3)): s.box(-.036 + .0104 * i, .0025 + .0046 * k, -.024, .0095, .0044, .0044, r.choice(['c2503c', '3f6d9a', '3f8a5a', 'd8a23c', '9aa2a4']), METAL)
        for x in (-.018, .014):  # tall cranes that reach over the water
            for a in (-1, 1): s.rod((x + a * .006, .0025, -.012), (x + a * .004, .036, -.008), .0009, 'e0702c', METAL, n=5); s.rod((x + a * .006, .0025, -.004), (x + a * .004, .036, -.008), .0009, 'e0702c', METAL, n=5)
            s.box(x, .036, .004, .005, .0024, .05, 'e0702c', METAL); s.rod((x, .05, -.008), (x, .038, .027), .0004, '4a4f55', METAL, n=4); s.rod((x, .036, -.008), (x, .05, -.008), .0009, 'e0702c', METAL, n=5); s.box(x, .015, .018, .004, .0044, .0095, '3f6d9a', METAL); s.rod((x, .036, .018), (x, .019, .018), .0002, DARK, n=3)
    else:
        shell(s, -.018, -.018, .034, .017, .019); shell(s, .022, -.018, .022, .012, .017, 'dbe6ea'); [halo(s, x, .004, .03, .0072) for x in (-.034, .034)]; s.moving(BOB, .0014, 1.1)
        for x in (-.012, .012): s.loft([(x, .012, .004), (x, .012, .014), (x, .013, .03)], [(.003, .0016), (.005, .0026), (.0006, .0006)], 'f4f7f6', METAL, 10, fine=2); s.box(x, .0098, .015, .0016, .0004, .018, GLOWS, GLOW)
        s.still()

@of("Bathhouse", C, D, E)
def bath(s, e):
    paving(s, e, .078, .064); hall(s, e, 0, -.014, .06, .018, .022, 'e0cfa8' if e.k == 'c' else None); door(s, e, 0, 0, -.0025 if e.k != 'e' else -.002)
    s.box(0, .0004, .0145, .05, .0022, .025, 'e8e2d2', STONE); s.box(0, .0026, .0145, .045, .0004, .02, '4fb6c8', WATER)
    if e.k == 'c': [s.dome(x, .019, -.014, .0078, .0068, '5f8f7c', METAL, 18, 5) for x in (-.02, 0, .02)]; [s.column(x, .0026, z, .0009, .011, 'f0e8d8', 8) for x in (-.025, -.0125, 0, .0125, .025) for z in (.0025, .0265)]; [s.box(0, .0136, z, .054, .0016, .003, 'f0e8d8', STONE) for z in (.0025, .0265)]
    elif e.k == 'd': arch_roof(s, 0, .0026, .0145, .026, .0155, .052, 'a8d4dc', ribs='e8e6de', yaw=pi / 2); s.loft([(.03, .016, 0), (.034, .012, .012), (.028, .006, .018), (.022, .0035, .014)], [.0014] * 4, 'e0a82c', METAL, 8, fine=3)
    else: s.lathe(0, .0028, .0145, [(.0225, 0), (.02, .009), (.012, .0155), (.0003, .0185)], 'b4e6ec', GLASS, 28, sz=.56); [s.blob(-.018 + .009 * i, .006 + .003 * (i % 2), .0145, .0014, 'e8fbff', GLOW, 1, 8) for i in range(5)]

@of("Observatory", C, D, E)
def observatory(s, e):
    paving(s, e, .06, .052); hall(s, e, 0, 0, .046, .014, .026, 'cfc4ac' if e.k == 'c' else None, 'none' if e.k != 'e' else None); door(s, e, 0, 0, .0136); y = .0156 if e.k != 'e' else .0135
    r = {'c': .0128, 'd': .016, 'e': .015}[e.k]; s.cyl(0, y, 0, r, .008, 'e2dac6' if e.k == 'c' else 'eceae2', STONE if e.k == 'c' else PLASTER, 26); s.dome(0, y + .008, 0, r * 1.03, r, {'c': '5f8f7c', 'd': 'dfe4e6', 'e': '3a4a78'}[e.k], METAL if e.k != 'e' else GLASS, 28, 8)
    s.box(0, y + .0095, r * .72, r * .34, r * .95, r * .7, '1c2430', PLAIN); s.rod((0, y + .012, r * .4), (0, y + .012 + r, r * 1.55), r * .13, 'c9a24a' if e.k == 'c' else 'dfe4e6', METAL, n=12)
    if e.k == 'd':
        for x in (-.0265, .0265): s.rod((x, -.01, 0), (x, .012, 0), .0012, 'c9cecd', METAL, n=6); s.push(x, .014, 0, 0, 1, .7); s.lathe(0, 0, 0, [(.0008, 0), (.006, .0016), (.0092, .0046), (.0088, .0046), (.0006, .0008)], 'f0f2f0', METAL, 20); s.stack.pop()
    if e.k == 'e': halo(s, 0, .034, 0, .024, 'a08aff'); s.moving(BOB, .0012, .8); [s.blob(cos(a) * .024, .034, sin(a) * .024, .0022, c, GLOW, 1, 16) for a, c in ((.4, 'ffd27a'), (2.6, '7ac8ff'), (4.6, 'ff8a7a'))]; s.still()

@of("Laboratory", D, E)
def lab(s, e):
    paving(s, e, .072, .056); hall(s, e, -.012, 0, .04, .03, .034); hall(s, e, .022, .004, .022, .0165, .03, 'c8d2d4' if e.k == 'd' else 'dbe6ea'); door(s, e, -.008, 0, .0176)
    if e.k == 'd': [stack(s, e, x, -.01, .012, .0011, .031) for x in (-.024, -.019, -.014)]; s.blob(.022, .0235, .004, .0062, 'dfe4e6', METAL, 1, 18); tank(s, .0305, -.018, .0036, .014)
    else: [s.loft([(.022 + cos(t * .8 + q) * .005, .016 + .0032 * t, .004 + sin(t * .8 + q) * .005) for t in range(9)], [.0008] * 9, c, GLOW, 6, fine=2) for q, c in ((0, '7affc0'), (pi, '7ac8ff'))]

@of("Research lab", D, E)
def research(s, e):
    paving(s, e, .076, .062); door(s, e, 0, 0, .0262 if e.k == 'd' else .025)
    if e.k == 'd':
        s.lathe(0, -.012, 0, [(.028, 0), (.028, .024), (.0275, .024)], '4d6c7c', GLASS, 32); [s.cyl(0, .0002 + .0062 * i, 0, .0288, .0018, 'ece9df', PLASTER, 32) for i in range(3)]; s.cyl(0, .012, 0, .0135, .0008, '5f8a48', LEAF, 20)
        for i in range(3): a = tau * i / 3 + .5; s.box(cos(a) * .019, .014, sin(a) * .019, .0085, .0042, .006, 'a5aaa8', METAL, yaw=-a)
        s.rod((0, .012, 0), (0, .04, 0), .0008, 'c9cecd', METAL, n=6); s.blob(0, .041, 0, .0012, 'ff5a4a', GLOW, 1, 6)
    else: shell(s, 0, 0, .05, .018, .05); [s.lathe(cos(a) * .0205, .008, sin(a) * .0205, [(.0034, 0), (.0034, .024), (.0003, .028)], 'b9e6f2', GLASS, 14) for a in [tau * i / 6 for i in range(6)]]; [s.cyl(cos(a) * .0205, .008, sin(a) * .0205, .0014, .022, ['ff9be0', '8affc8', '8ac8ff'][i % 3], GLOW, 10) for i, a in enumerate([tau * i / 6 for i in range(6)])]; s.blob(0, .029, 0, .0072, 'dff8ff', GLASS, 1, 18)

@of("Electronics plant", D, E)
def chips(s, e):
    paving(s, e, .09, .064); hall(s, e, -.008, 0, .066, .019, .04, 'e4e8e8' if e.k == 'd' else None); door(s, e, -.012, 0, .0208)
    if e.k == 'd': [s.box(-.032 + .0098 * i, .0205, -.004, .0062, .0042, .022, 'b4bcbc', METAL) for i in range(6)]; [tank(s, .034, -.018 + .011 * i, .0044, .018) for i in range(4)]; s.box(-.008, .012, .0203, .05, .0034, .0008, '3f8ad8', GLOW)
    else: s.box(-.008, .0215, 0, .026, .0024, .026, '1f3a4a', METAL); s.box(-.008, .024, 0, .014, .0012, .014, 'ffd27a', GLOW); [s.box(-.008 + a * .0165, .0205, b * .0095, .008, .0008, .0012, 'e3b23c', METAL) for a in (-1, 1) for b in (-1, -.33, .33, 1)]; shell(s, .034, 0, .014, .024, .034, 'dbe6ea')

@of("Quantum lab", E)
def quantum(s, e):
    paving(s, e, .068, .068); s.lathe(0, -.012, 0, [(.028, 0), (.0275, .014), (.022, .0175)], WHITE, PLASTER, 32); s.cyl(0, .0055, 0, .0222, .0005, '8a6aff', GLOW, 30); door(s, e, 0, 0, .0278)
    for i in range(4): s.cyl(0, .0095 + .0068 * i, 0, .0125 - .0024 * i, .001, 'e3b23c', METAL, 24)
    for i in range(6): a = tau * i / 6; s.rod((cos(a) * .0085, .006, sin(a) * .0085), (cos(a) * .0035, .036, sin(a) * .0035), .0005, 'e3b23c', METAL, n=5)
    s.lathe(0, .006, 0, [(.0195, 0), (.0195, .016), (.0145, .029), (.0003, .035)], 'c4b8f4', GLASS, 28); s.blob(0, .045, 0, .003, 'c8b0ff', GLOW, 1, 16)

@of("Antimatter reactor", E)
def anti(s, e):
    paving(s, e, .084, .084); s.cyl(0, -.012, 0, .037, .0155, '56606a', METAL, 34); s.cyl(0, .0035, 0, .0205, .0006, 'ff6ad8', GLOW, 30)
    for i in range(6):
        a = tau * i / 6
        with s.push(cos(a) * .029, .003, sin(a) * .029, -a): s.box(0, 0, 0, .012, .013, .011, '7a858e', METAL, top=.7); s.box(-.0045, .006, 0, .002, .0036, .007, 'ff6ad8', GLOW)
    s.loft([(cos(tau * i / 36) * .0205, .0245, sin(tau * i / 36) * .0205) for i in range(37)], [.0034] * 37, 'dfe6e8', METAL, 10); halo(s, 0, .0282, 0, .0205, 'ff6ad8', .0006); [s.rod((cos(a) * .026, .014, sin(a) * .026), (cos(a) * .0205, .022, sin(a) * .0205), .001, 'c9cecd', METAL, n=6) for a in [tau * i / 6 for i in range(6)]]
    s.moving(BOB, .0016, 2.2); s.blob(0, .0245, 0, .0074, '2a1238', PLAIN, 1, 20); halo(s, 0, .0245, 0, .0098, 'ffb0f0', .0005); s.still()

@of("Museum", D, E)
def museum(s, e):
    paving(s, e, .088, .066); hall(s, e, 0, -.01, .068, .02, .032, 'd9cdb4' if e.k == 'd' else None, 'none' if e.k == 'd' else None); porch(s, e, 0, .0065, .05, .017, 9)
    if e.k == 'd': s.add([(-.0115, .0003, .012), (.0115, .0003, .012), (.0115, .0003, .032), (-.0115, .0003, .032), (0, .0165, .022)], [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4), (0, 1, 2, 3)], '9fd0dc', GLASS); [s.box(q * .024, .0215, -.01, .016, .003, .02, '4d6c7c', GLASS) for q in (-1, 1)]; [s.box(q * .027, .0045, .0078, .0052, .0135, .0006, c, THATCH) for q, c in ((-1, 'b5392f'), (1, '2f5f8c'))]
    else:
        for i in range(5): s.loft([(-.034, .02 + .0052 * i, -.012 + .003 * i), (0, .034 + .0036 * i, -.01), (.034, .02 + .0052 * (4 - i), -.012 + .003 * i)], [(.0044, .0006)] * 3, WHITE, PLASTER, 8, fine=5)

@of("Bank", D, E)
def bank(s, e):
    paving(s, e, .06, .058); hall(s, e, 0, -.004, .036, .06 if e.k == 'd' else .046, .03, '8a7a5c' if e.k == 'd' else None); porch(s, e, 0, .0115, .034, .012, 6); door(s, e, 0, 0, .0118)
    y = .064 if e.k == 'd' else .053; s.push(0, y, -.004); s.moving(BOB, .001, .7) if e.k == 'e' else None; disc(s, 0, .0045, -.0004, .0058, 'e3b23c', METAL if e.k == 'd' else GLOW, .0014); s.still(); s.stack.pop()

@of("Stock exchange", D, E)
def exchange(s, e):
    paving(s, e, .066, .066); hall(s, e, 0, .004, .05, .017, .04, 'd9cdb4' if e.k == 'd' else None, 'none' if e.k == 'd' else None); porch(s, e, 0, .0245, .042, .0145, 8)
    if e.k == 'd':
        hall(s, e, 0, -.006, .026, .066, .024, '7f94a0', y=.017); s.box(0, .0096, .0246, .044, .0032, .0008, '1c1c1c', PLAIN); [s.box(-.02 + .0036 * i, .0102, .0251, .0024, .002, .0004, ['5aff8a', 'ff5a4a'][i % 3 == 1], GLOW) for i in range(12)]
    else: [s.box(-.018 + .009 * i, .021, -.004, .0062, [.014, .024, .018, .036, .046][i], .0062, ['8ac8ff', '8affc8'][i % 2], GLASS) for i in range(5)]; s.loft([(-.018, .038, -.004), (-.009, .048, -.004), (0, .042, -.004), (.009, .06, -.004), (.018, .072, -.004)], [.0008] * 5, '5aff8a', GLOW, 6)

@of("Park", D, E)
def park(s, e):
    s.box(0, -.02, 0, .078, .0206, .066, '6f9a4c', LEAF); [s.box(0, .0004, 0, a, .0006, b, 'd8cdb0' if e.k == 'd' else 'e6ecea', PLASTER, yaw=y) for a, b, y in ((.08, .0048, .5), (.08, .0048, -.5))]; s.cyl(0, 0, 0, .0125, .0014, 'e2dccc', STONE, 24); s.cyl(0, .0014, 0, .0112, .0003, '4fb6c8', WATER, 24)
    r = s.rng; [green(s, cos(a) * q, sin(a) * q * .8, .0044 + r.random() * .0015) for a, q in [(tau * i / 9 + .35, .027 + .006 * (i % 2)) for i in range(9)]]
    if e.k == 'd': s.lathe(0, .0014, 0, [(.0004, 0), (.0008, .012), (.0004, .014)], 'dff4f8', GLOW, 8); [s.box(x, .0002, z, .0058, .0022, .002, '8a5a3a', WOOD) for x, z in ((-.018, .004), (.018, -.004))]; s.rod((-.026, 0, .02), (-.022, .0095, .02), .0005, 'd8392f', METAL, n=5); s.rod((-.018, 0, .02), (-.022, .0095, .02), .0005, 'd8392f', METAL, n=5); s.rod((-.022, .009, .02), (-.013, .009, .02), .0005, 'd8392f', METAL, n=5); s.rod((-.013, .009, .02), (-.013, 0, .02), .0005, 'd8392f', METAL, n=5)
    else:
        for x, z, h in ((-.024, -.012, .03), (.022, .014, .036), (.026, -.016, .026)): s.lathe(x, 0, z, [(.0022, 0), (.0012, h * .5), (.0032, h * .8), (.0095, h)], WHITE, PLASTER, 16); s.lathe(x, h, z, [(.0094, 0), (.0062, .0032), (.0003, .0044)], '5fae4c', LEAF, 16)
        s.moving(BOB, .002, 1.2); s.blob(0, .013, 0, .0042, '9fe6f4', WATER, 1, 16); s.still()

@of("Garden", C, D, E)
def garden(s, e):
    s.box(0, -.02, 0, .066, .0206, .056, '7a9a50', LEAF); s.box(0, .0004, 0, .06, .0006, .004, 'd8cdb0', STONE); s.box(0, .0004, 0, .004, .0006, .05, 'd8cdb0', STONE)
    for a in (-1, 1):
        for b in (-1, 1): s.box(a * .016, .0002, b * .0135, .022, .0026, .0165, '3f6a34', LEAF); s.box(a * .016, .0006, b * .0135, .018, .0026, .0125, ['c8506a', 'e0b84a', '8c5ab0', 'e8e0f0'][(a + 1) + (b + 1) // 2], LEAF)
    if e.k == 'c': s.lathe(0, 0, 0, [(.0072, 0), (.0072, .002), (.0014, .0026), (.0012, .008), (.0036, .0092), (.0036, .01)], 'd9cdb4', STONE, 18); [s.lathe(x, 0, z, [(.0026, 0), (.0003, .013)], '2f5a2c', LEAF, 8) for x in (-.03, .03) for z in (-.024, 0, .024)]
    elif e.k == 'd': arch_roof(s, 0, .0005, -.0135, .0165, .015, .046, 'b4dce0', ribs='f0f2f0', yaw=pi / 2)
    else: s.dome(0, 0, 0, .026, .026, 'c4ecf0', GLASS, 28, 8); halo(s, 0, .001, 0, .0262); [s.lathe(x, .001, z, [(.0016, 0), (.001, .008), (.0042, .013), (.0003, .015)], c, LEAF, 9) for x, z, c in ((0, 0, '5fae4c'), (-.011, .006, '8ad05a'), (.01, -.007, '4c9a6a'))]

@of("Stable", C, D, E)
def stable(s, e):
    paving(s, e, .076, .058)
    if e.k == 'e':  # pods for craft that hover where horses stood
        shell(s, 0, -.012, .06, .014, .02); [s.box(-.021 + .014 * i, .002, -.0012, .0095, .008, .0014, GLOWS, GLOW) for i in range(4)]; s.moving(BOB, .0012, 1.3); [s.loft([(x, .005, .008), (x, .0055, .015), (x, .005, .024)], [(.0016, .001), (.0032, .002), (.0008, .0008)], c, METAL, 9, fine=2) for x, c in ((-.02, 'c2503c'), (0, '3f6d9a'), (.02, 'e0b84a'))]; s.still(); return
    if e.k == 'c': hall(s, e, 0, -.014, .062, .012, .017); [s.box(-.0255 + .0085 * i, 0, -.0052, .0056, .0088, .0008, '4f6a58', WOOD) for i in range(7)]; turret(s, e, 0, -.014, .007, .024); [s.rod((x, 0, .024), (x, .0056, .024), .0005, WHITE, WOOD, n=4) for x in [-.034 + .0068 * i for i in range(11)]]; [s.box(0, y, .024, .068, .0006, .0006, WHITE, WOOD) for y in (.0026, .005)]; s.box(-.02, .0002, .006, .01, .005, .0066, 'c2a262', THATCH)
    else: s.box(0, -.012, -.014, .064, .0245, .02, 'c4c8c4', PLASTER); s.box(0, .0125, -.014, .067, .0014, .023, '8f9694', METAL); [s.box(-.024 + .012 * i, 0, -.0038, .0095, .0092, .0008, 'd8a23c' if i % 2 else '9aa2a4', METAL) for i in range(5)]; [(s.box(x, .0009, .012, .0066, .0034, .012, c, METAL), s.box(x, .0043, .0105, .0056, .0026, .0062, '33464f', GLASS)) for x, c in ((-.024, '4a6a44'), (-.008, '4a6a44'), (.01, '8a8f6a'), (.024, 'b5392f'))]

@of("Watermill", C, D, E)
def mill(s, e):
    s.box(0, -.04, 0, .036, .0425, .042, 'a89a80' if e.k == 'c' else 'b9bcb8', STONE if e.k == 'c' else PLASTER); hall(s, e, 0, 0, .032, .026 if e.k == 'c' else .017, .036, y=.0025); door(s, e, 0, .0025, .0184)
    if e.k == 'c':
        with s.push(.021, .004, 0, pi / 2):
            s.moving(TURN, 0, .1); [s.loft([(cos(tau * i / 20) * .0165, sin(tau * i / 20) * .0165, z) for i in range(21)], [.0008] * 21, '3a4a48', METAL, 4) for z in (-.003, .003)]; [s.box(cos(a) * .0165, sin(a) * .0165 - .001, 0, .0008, .0036, .0068, OAK, WOOD) for a in [tau * i / 14 for i in range(14)]]; [s.rod((0, 0, 0), (cos(a) * .0165, sin(a) * .0165, 0), .0005, '3a4a48', METAL, n=4) for a in [tau * i / 7 for i in range(7)]]; s.still()
    elif e.k == 'd': s.loft([(.018, .004, 0), (.026, .002, 0), (.03, -.012, 0), (.03, -.03, 0)], [.0044] * 4, 'c9cecd', METAL, 12, fine=2); [s.rod((x, .02, -.012), (x, .03, -.012), .0008, 'a45a42', PLASTER, n=6) for x in (-.008, 0, .008)]
    else: s.lathe(.024, -.03, 0, [(.0075, 0), (.0075, .034), (.005, .038)], 'b4e6ec', GLASS, 18); s.cyl(.024, -.03, 0, .0032, .036, GLOWS, GLOW, 10); halo(s, .024, .009, 0, .008)

@of("Monument", C, D, E)
def monument(s, e):
    paving(s, e, .046, .046)
    if e.k == 'c': s.stairs(0, -.004, 0, .03, .03, .009, 4, 'cbbfa6'); s.cyl(0, .005, 0, .0036, .042, 'e4dac4', STONE, 16, .003); s.box(0, .047, 0, .0092, .0022, .0092, 'e4dac4', STONE); s.person(0, .049, 0, .015, '5f8f7c'); [s.lathe(x, .003, z, [(.0012, 0), (.0016, .002), (.0004, .0045)], '3a3a3a', METAL, 8) for x in (-.013, .013) for z in (-.013, .013)]
    elif e.k == 'd': s.box(0, 0, 0, .018, .004, .018, 'a3a5a0', PLASTER); [s.loft([(q * .0085, .004, 0), (q * .006, .03, 0), (q * .0015, .066, 0)], [(.0024, .0032), (.0018, .0024), (.0008, .001)], 'd3dadc', METAL, 6, False) for q in (-1, 1)]; s.blob(0, .046, 0, .003, 'ffb04a', GLOW, 1, 14); [flag(s, x, 0, .018, .016, c) for x, c in ((-.016, 'b5392f'), (-.0055, '2f5f8c'), (.005, 'e0b84a'), (.0155, '3f8a5a'))]
    else: s.lathe(0, 0, 0, [(.014, 0), (.011, .003), (.006, .004)], WHITE, PLASTER, 26); s.moving(BOB, .002, .8); s.lathe(0, .01, 0, [(.0002, 0), (.0075, .012), (.0048, .034), (.0002, .054)], '9fc8ff', GLASS, 6, False); halo(s, 0, .024, 0, .0135, 'ffe2a0'); halo(s, 0, .034, 0, .0105); s.still()

@of("Amphitheater", C, D, E)
def stadium(s, e):
    paving(s, e, .092, .08); n = 34; seats = {'c': 'cbb08a', 'd': '3f6d9a', 'e': 'e6ecea'}[e.k]
    s.cyl(0, 0, 0, .0205, .0008, '6fae4c', LEAF, 30, sz=.72) if e.k != 'c' else s.cyl(0, 0, 0, .0205, .0008, 'd8c08a', EARTH, 30, sz=.72)
    prof = [(.021, .0008), (.023, .004), (.027, .008), (.031, .013), (.035, .0185), (.037, .019), (.0375, -.012)]
    s.lathe(0, 0, 0, prof, seats, STONE if e.k == 'c' else PLASTER, n, sz=.8, smooth=False)
    if e.k == 'c': [s.box(cos(a) * .037, .0185, sin(a) * .0296, .0016, .0068, .0016, OAK, WOOD, yaw=-a) for a in [tau * i / 26 for i in range(26)]]; s.lathe(0, .025, 0, [(.0385, 0), (.0385, .001), (.0325, .0034), (.0325, .0026)], '8a3a2c', TILE, n, sz=.8)
    elif e.k == 'd': s.lathe(0, .024, 0, [(.0405, 0), (.036, .0044), (.026, .0036), (.026, .003), (.036, .0036)], WHITE, METAL, n, sz=.8); [s.rod((cos(a) * .039, -.004, sin(a) * .0312), (cos(a) * .0385, .0255, sin(a) * .031), .0008, 'dfe4e6', METAL, n=5) for a in [tau * i / 20 for i in range(20)]]; [(s.rod((x, 0, z), (x, .042, z), .0008, STEEL, METAL, n=5), s.box(x, .042, z, .0062, .0036, .0012, 'fff6d0', GLOW)) for x in (-.034, .034) for z in (-.031, .031)]; [s.box(0, .001, q, .028, .0002, .0004, WHITE) for q in (-.009, 0, .009)]
    else: [s.loft([(cos(a) * .0385, 0, sin(a) * .031), (cos(a) * .043, .018, sin(a) * .0345), (cos(a) * .028, .034, sin(a) * .0225)], [(.0036, .0006), (.0046, .0006), (.001, .0004)], WHITE, PLASTER, 6, fine=3) for a in [tau * i / 16 for i in range(16)]]; s.loft([(cos(tau * i / 34) * .028, .034, sin(tau * i / 34) * .0225) for i in range(35)], [.0009] * 35, GLOWS, GLOW, 6)

@of("Factory", D, E)
def factory(s, e):
    paving(s, e, .1, .074)
    if e.k == 'd':
        s.box(-.004, -.012, 0, .076, .03, .05, 'b4bcbc', METAL); [arch_roof(s, -.0325 + .019 * i, .018, 0, .019, .0052, .05, 'd8dcda', METAL, '9aa2a4') for i in range(4)]; [s.box(-.032 + .0142 * i, 0, .0253, .0105, .0105, .0008, 'd8a23c' if i % 2 else '5c6468', METAL) for i in range(5)]; hall(s, e, .0405, .012, .017, .028, .026)
        [stack(s, e, x, -.026, h) for x, h in ((-.03, .062), (-.021, .054))]; tank(s, .041, -.017, .0072, .022); s.box(-.018, .0003, .0325, .018, .0068, .0052, 'c2503c', METAL)
    else:
        shell(s, -.006, 0, .066, .024, .046); s.box(-.006, .0004, .031, .07, .0032, .006, '56606a', METAL); s.box(-.006, .0036, .031, .068, .0004, .0038, 'ffb04a', GLOW); [s.box(-.032 + .013 * i, .004, .031, .005, .004, .004, ['c9cecd', 'e3b23c'][i % 2], METAL) for i in range(5)]
        for x in (.036, .045): s.lathe(x, -.01, -.012, [(.0056, 0), (.0056, .044), (.0003, .05)], WHITE, PLASTER, 16); s.cyl(x, .012, -.012, .0058, .0012, GLOWS, GLOW, 16)

@of("Foundry", D, E)
def foundry(s, e):
    paving(s, e, .092, .07)
    if e.k == 'd':
        s.box(-.012, -.012, .004, .054, .036, .036, '7d6a5c', METAL); s.gable(-.012, .024, .004, .036, .009, .054, '5c5650', METAL, yaw=pi / 2, over=.04); s.box(-.012, 0, .0226, .02, .014, .0008, 'ff8a2c', GLOW)
        for z in (-.012, .014): s.lathe(.029, -.01, z, [(.0085, 0), (.0095, .016), (.0062, .036), (.0036, .046)], '6a6f72', METAL, 16); s.rod((.016, .012, z), (.028, .042, z), .0014, '4a5054', METAL, n=6); s.loft([(.029, .036, z), (.038, .048, z), (.038, .008, z)], [.0018] * 3, '8f9694', METAL, 8)
        [stack(s, e, x, -.022, h) for x, h in ((-.03, .06), (-.018, .07), (-.006, .056))]
    else: s.cyl(0, -.012, 0, .031, .02, '56606a', METAL, 8); [s.box(cos(a) * .0305, .001, sin(a) * .0305, .0012, .005, .014, 'ff8a2c', GLOW, yaw=-a) for a in [pi / 8 + tau * i / 8 for i in range(8)]]; s.lathe(0, .008, 0, [(.017, 0), (.0135, .012), (.0155, .026), (.0145, .026), (.0125, .012)], '7a858e', METAL, 24); s.moving(BOB, .0015, 1.5); s.blob(0, .031, 0, .0078, 'ffb04a', GLOW, 1, 18); s.still(); [s.loft([(cos(a) * .026, .008, sin(a) * .026), (cos(a) * .026, .034, sin(a) * .026), (cos(a) * .012, .046, sin(a) * .012)], [.0018, .0016, .0008], 'dfe6e8', METAL, 7, fine=3) for a in [tau * i / 4 + .4 for i in range(4)]]

@of("Refinery", E)
def refinery(s, e):
    paving(s, e, .084, .064); [(s.lathe(x, -.01, z, [(r, 0), (r, h), (.0003, h + r)], 'b9e6d0', GLASS, 18), s.cyl(x, 0, z, r * .62, h * .8, '6ad88a', GLOW, 14), s.cyl(x, h - .01, z, r * 1.08, .0014, WHITE, PLASTER, 18)) for x, z, r, h in ((-.026, -.01, .0085, .052), (-.006, -.014, .0085, .06), (.014, -.01, .0085, .046))]
    shell(s, .031, .008, .018, .02, .034); s.loft([(-.026, .02, 0), (-.01, .026, .01), (.012, .02, .006), (.026, .012, .008)], [.0014] * 4, 'dfe6e8', METAL, 8, fine=4); shell(s, -.012, .019, .042, .01, .013, 'dbe6ea')

@of("Train station", D, E)
def station(s, e):
    paving(s, e, .1, .068); [s.box(0, .0004, z, .1, .0007, .0009, '6a6f72', METAL) for z in (-.0195, -.0155, -.0085, -.0045)]
    if e.k == 'd': s.box(0, -.01, .017, .07, .0265, .02, 'd3d0c6', PLASTER); s.box(0, .004, .0272, .062, .009, .0008, '4d6c7c', GLASS); s.box(0, .0165, .0175, .076, .002, .026, 'ece9df', PLASTER); arch_roof(s, 0, .006, -.012, .03, .0175, .084, 'a9c4cc', ribs='9aa2a4', yaw=pi / 2); turret(s, e, -.028, .02, .0085, .034)
    else: s.loft([(-.046, .004, -.012), (-.02, .02, -.012), (.02, .02, -.012), (.046, .004, -.012)], [(.015, .0008), (.019, .0008), (.019, .0008), (.015, .0008)], WHITE, PLASTER, 10, fine=5); shell(s, 0, .018, .05, .016, .02)
    c = '3f6d9a' if e.k == 'd' else 'f4f7f6'
    s.loft([(-.036, .0052, -.0065), (.01, .0052, -.0065), (.024, .005, -.0065), (.034, .003, -.0065)], [(.0027, .0033), (.0027, .0033), (.0025, .003), (.0008, .0012)], c, METAL, 12, fine=2); s.box(-.012, .0058, -.0038, .044, .0014, .0004, '33464f' if e.k == 'd' else GLOWS, GLASS if e.k == 'd' else GLOW)

@of("Spaceport", E)
def spaceport(s, e):
    paving(s, e, .1, .086); shell(s, -.028, .014, .036, .02, .042); halo(s, .02, .001, -.006, .024, GLOWS, .0012); s.cyl(.02, 0, -.006, .0215, .001, '7a858e', METAL, 30)
    s.moving(BOB, .0014, .8); s.loft([(.02, .012, -.03), (.02, .013, -.014), (.02, .014, .004), (.02, .011, .022)], [(.004, .003), (.009, .0052), (.0075, .0046), (.0005, .0006)], WHITE, METAL, 14, fine=3); [s.add([(.02 + q * .007, .0125, -.02), (.02 + q * .022, .0115, -.026), (.02 + q * .021, .0115, -.018), (.02 + q * .007, .0125, -.004)], [(0, 1, 2, 3), (3, 2, 1, 0)], '9fb0ba', METAL, sheet=True) for q in (-1, 1)]; s.box(.02, .0165, .008, .0056, .0014, .0088, '33464f', GLASS); disc(s, .02, .0125, -.0308, .0026, 'ffb04a', GLOW); s.still()
    s.lathe(-.028, .014, .014, [(.0036, 0), (.0024, .03), (.0072, .036), (.0068, .041), (.0003, .044)], WHITE, PLASTER, 18); s.cyl(-.028, .0505, .014, .0071, .0024, '4f8fa4', GLASS, 18)

@of("Recycling center", E)
def recycle(s, e):
    paving(s, e, .078, .06); shell(s, -.012, 0, .042, .02, .036, 'dcebe0', '7affa0'); [s.box(.024, .0004, -.016 + .011 * i, .018, .008, .008, c, METAL) for i, c in enumerate(('3f8ad8', '5fae4c', 'e0b84a', 'c2503c'))]
    for i in range(3): a = tau * i / 3 + pi / 2; b = a + 1.6; s.loft([(-.012 + cos(a + (b - a) * t / 5) * .009, .034 + sin(a + (b - a) * t / 5) * .009, .004) for t in range(6)], [.0014, .0014, .0014, .0014, .0024, .0002], '5aff8a', GLOW, 6)

@of("Broadcast tower", E)
def broadcast(s, e):
    paving(s, e, .05, .05); s.lathe(0, 0, 0, [(.013, 0), (.0055, .012), (.0026, .05), (.0018, .09), (.0003, .116)], WHITE, PLASTER, 18); [halo(s, 0, y, 0, r, c, .0007) for y, r, c in ((.054, .0145, GLOWS), (.068, .011, '8a9aff'), (.081, .0075, 'ff9be0'))]; s.lathe(0, .036, 0, [(.003, 0), (.0115, .0035), (.0115, .0055), (.0026, .0095)], 'dbe6ea', PLASTER, 22); s.cyl(0, .0396, 0, .0117, .0016, '4f8fa4', GLASS, 22)

@of("Fusion plant", E)
def fusion(s, e):
    paving(s, e, .088, .08); s.cyl(0, -.012, 0, .035, .0175, 'dfe6e8', METAL, 36); s.loft([(cos(tau * i / 40) * .0215, .0135, sin(tau * i / 40) * .0215) for i in range(41)], [(.0085, .0088)] * 41, 'c4ced2', METAL, 14); [s.loft([(cos(a) * (.0215 + .0095 * cos(t)), .0135 + .0098 * sin(t), sin(a) * (.0215 + .0095 * cos(t))) for t in [tau * k / 14 for k in range(15)]], [.0011] * 15, 'c98a4c', METAL, 5) for a in [tau * i / 12 for i in range(12)]]
    s.cyl(0, .005, 0, .0095, .0155, '9fd8ff', GLASS, 20); s.cyl(0, .0055, 0, .0045, .02, 'ffb0e0', GLOW, 14); halo(s, 0, .0265, 0, .0125, 'ffb0e0'); [stack(s, e, x, z, .026, .003) for x, z in ((-.036, -.03), (.036, -.03))]


@of("Manor", None, C, D, E)
def manor(s, e):
    if e is None:  # a hall house: timbers, plaster and a deep roof of thatch, with its garden wall
        s.box(0, -.02, 0, .062, .0204, .054, '9d8f6a', EARTH); s.box(0, -.012, -.008, .044, .025, .022, 'ddcfb0', PLASTER); s.hip(0, .013, -.008, .044, .021, .022, 'a98f58', THATCH, over=.26, ridge=.85)
        for x in [-.0215 + .0061 * i for i in range(8)]: s.box(x, 0, .0034, .0012, .013, .0012, BARK, WOOD)
        s.box(0, .0062, .0035, .044, .001, .0012, BARK, WOOD); s.box(0, 0, .0038, .0058, .0098, .0012, OAK, WOOD); s.box(.014, .026, -.008, .0044, .0135, .0044, '8f8878', STONE); [s.box(q * .018, 0, .023, .022, .005, .0022, '9b9078', STONE) for q in (-1, 1)]; [green(s, q * .021, .012, .003) for q in (-1, 1)]; return
    paving(s, e, .07, .062); hall(s, e, 0, -.008, .044, .023, .022, 'c89a74' if e.k == 'c' else ('e6e0d2' if e.k == 'd' else None)); [hall(s, e, q * .025, .001, .012, .016, .03, 'c89a74' if e.k == 'c' else ('e6e0d2' if e.k == 'd' else None)) for q in (-1, 1)]; porch(s, e, 0, .0035, .014, .012, 4); door(s, e, 0, 0, .0036 if e.k != 'e' else .0042)
    s.box(0, .0004, .0205, .036, .0008, .018, '6f9a4c', LEAF); [s.lathe(x, .0006, z, [(.002, 0), (.0003, .0085)], '2f5a2c', LEAF, 8) for x in (-.014, .014) for z in (.015, .026)]
    if e.k == 'd': s.box(0, .0012, .0205, .014, .0006, .0075, '4fb6c8', WATER)
    if e.k == 'e': halo(s, 0, .034, -.008, .014)
    if e.k == 'c': [s.box(x, .025, -.008, .0036, .0115, .0036, 'a45a42', STONE) for x in (-.013, .013)]

@of("Guild hall", None, C, D, E)
def guild(s, e):
    if e is None:  # stepped gables over an open undercroft
        s.box(0, -.02, 0, .06, .0204, .046, 'a59a80', STONE); s.box(0, 0, 0, .046, .009, .026, '3a2f28', PLAIN); [s.box(-.021 + .0084 * i, 0, z, .0022, .009, .0022, 'd8ccb2', STONE) for i in range(6) for z in (-.013, .013)]; s.box(0, .009, 0, .05, .0145, .03, 'd9c49c', FACADE); s.gable(0, .0235, 0, .03, .017, .05, '8a3a2c', TILE, yaw=pi / 2, over=.05)
        for q in (-1, 1): [s.box(q * .0245, .0235 + .0042 * i, 0, .0016, .0044, .03 - .0068 * i, 'd9c49c', STONE) for i in range(4)]
        [s.box(-.016 + .016 * i, .0125, .0153, .0052, .0068, .0008, c, THATCH) for i, c in enumerate(('b5392f', '2f5f8c', 'e0b84a'))]; return
    paving(s, e, .07, .056); hall(s, e, 0, 0, .05, .03 if e.k == 'c' else .036, .03, 'a4583f' if e.k == 'c' else ('b9694c' if e.k == 'd' else None)); door(s, e, 0, 0, .0156 if e.k != 'e' else .0156); turret(s, e, .02, 0, .009, .046)
    z = .016; [s.box(-.018 + .009 * i, .014, z, .0046, .009, .0008, c, THATCH if e.k != 'e' else GLOW) for i, c in enumerate(('b5392f', '2f5f8c', 'e0b84a', '3f8a5a'))]

@of("Sawmill", C, D, E)
def sawmill(s, e):
    paving(s, e, .078, .058)
    if e.k == 'c': s.box(-.01, -.012, 0, .046, .0245, .03, '9a7a54', WOOD); s.gable(-.01, .0125, 0, .03, .012, .046, '5a5048', TILE, yaw=pi / 2, over=.12); stack(s, e, -.028, -.012, .044); s.box(-.004, 0, .0154, .018, .0095, .0008, '3a2f28', PLAIN)
    elif e.k == 'd': s.box(-.01, -.012, 0, .048, .0275, .034, '5f7a5a', METAL); s.gable(-.01, .0155, 0, .034, .006, .048, 'c4c8c4', METAL, yaw=pi / 2, over=.04); s.rod((.012, .012, .008), (.03, .003, .008), .0016, 'd8a23c', METAL, n=6); s.rock(.032, -.002, .008, .016, .009, .016, 'c9a468', EARTH)
    else: shell(s, -.01, 0, .046, .018, .032); s.box(.008, .008, .0165, .012, .0008, .0008, 'ff5a4a', GLOW)
    for z in (-.018, -.008): [s.rod((.018, .002 + .0034 * k, z + .0036 * (j - (2 - k) / 2)), (.036, .002 + .0034 * k, z + .0036 * (j - (2 - k) / 2)), .0018, '7a5b3a', WOOD, n=7) for k in range(3) for j in range(3 - k)]

# Works of the land -----------------------------------------------------------------------------
@of("Barn", C, D, E)
def barn(s, e):
    if e.k == 'c': s.box(0, -.014, 0, .034, .03, .046, '8a3a2f', WOOD); s.hip(0, .016, 0, .034, .017, .046, '4f4a4a', TILE, over=.1, ridge=1); s.box(0, 0, .0233, .011, .012, .0008, 'eee6d6', WOOD); s.box(0, 0, .0237, .0095, .0108, .0008, '5a2a22', WOOD); s.cyl(.024, -.014, -.01, .006, .04, 'b9a88a', WOOD, 14); s.dome(.024, .026, -.01, .0063, .005, '55606b', METAL, 14, 4)
    elif e.k == 'd': s.box(0, -.014, 0, .038, .022, .056, 'c4c8c4', METAL); arch_roof(s, 0, .008, 0, .038, .0125, .056, '9fb0b4', METAL, '7a858e'); s.box(0, 0, .0286, .018, .012, .0008, '3f7a4c', METAL); [tank(s, .03, z, .0072, .034) for z in (-.016, .002)]; s.box(-.032, .0025, .016, .009, .0055, .013, '3f8a3a', METAL); s.box(-.032, .008, .0125, .0066, .0055, .006, '33464f', GLASS); [disc(s, -.032 + q * .0052, .0036, z, .0042, '1c1c1c', PLAIN) for q in (-1, 1) for z in (.011,)]
    else: shell(s, 0, 0, .034, .019, .05, 'e6f0e6', '7affa0'); s.moving(BOB, .0022, 1.4); [(s.box(x, .034, z, .0085, .0014, .0085, 'dfe6e8', METAL), [s.cyl(x + a * .0052, .035, z + b * .0052, .0026, .0004, 'bff4ff', GLOW, 10) for a in (-1, 1) for b in (-1, 1)]) for x, z in ((-.014, .012), (.016, -.008))]; s.still()
@of("Ranch", C, D, E)
def ranch(s, e):
    if e.k == 'c': s.box(0, -.014, 0, .034, .025, .044, 'eee6d6', WOOD); s.gable(0, .011, 0, .034, .014, .046, '7a4636', TILE, over=.2); s.box(0, 0, .0226, .0085, .0095, .0008, '7a3a2c', WOOD); s.box(.024, .009, 0, .016, .001, .044, '7a4636', WOOD); [s.rod((.031, -.006, z), (.031, .009, z), .0008, WHITE, WOOD, n=5) for z in (-.02, 0, .02)]
    elif e.k == 'd': [s.box(x, -.014, 0, .015, .0225, .062, 'd8dcda', METAL) or s.gable(x, .0085, 0, .015, .0042, .062, '8f9694', METAL, over=.06) for x in (-.012, .012)]; [s.cyl(x, .0125, z, .0013, .0024, '9aa2a4', METAL, 8) for x in (-.012, .012) for z in (-.02, 0, .02)]; tank(s, .03, -.018, .0056, .02, 'e4e8e8')
    else: shell(s, 0, 0, .034, .014, .054, 'e6f0e6', '7affa0'); [lamp(s, e, x, z, .017) for x in (-.024, .024) for z in (-.024, .024)]
@of("Lodge cabin", None, C, D, E)
def lodge(s, e):
    if e is None:  # poles and hides, a drying rack and a fire
        v = [(sin(tau * i / 10) * .019, -.002, cos(tau * i / 10) * .019) for i in range(10)] + [(0, .03, 0)]; s.add(v, [(i, (i + 1) % 10, 10) for i in range(10)], 'a88460', THATCH, jitter=.14); [s.rod((cos(a) * .018, 0, sin(a) * .018), (-cos(a) * .004, .0365, -sin(a) * .004), .0007, BARK, WOOD, n=4) for a in [tau * i / 6 for i in range(6)]]; s.box(0, 0, .0165, .0075, .0115, .0032, DARK, PLAIN)
        [s.rod((x, -.004, .024), (x, .0145, .024), .0008, OAK, WOOD, n=4) for x in (-.03, -.012)]; s.rod((-.031, .014, .024), (-.011, .014, .024), .0006, OAK, WOOD, n=4); [s.box(-.027 + .006 * i, .005, .024, .0048, .009, .0005, c, FUR) for i, c in enumerate(('9a6a44', 'c4a070', '7a5236'))]; return
    if e.k == 'c': [s.rod((-.022, .002 + .0034 * i, z), (.022, .002 + .0034 * i, z), .0018, '7a5b3a', WOOD, n=6) for i in range(5) for z in (-.0145, .0145)]; s.box(0, -.01, 0, .04, .0265, .028, '6b4f35', WOOD); s.gable(0, .0165, 0, .032, .0145, .046, '4f4a44', WOOD, yaw=pi / 2, over=.2); s.box(.018, -.008, -.004, .0072, .044, .0085, '8f8878', STONE); s.box(-.004, 0, .0162, .0062, .0098, .001, DARK, WOOD); s.box(.008, .005, .0162, .0052, .0046, .0008, 'ffcf80', GLOW)
    elif e.k == 'd': s.box(0, -.012, 0, .042, .024, .026, '8a6a48', WOOD); s.add([(-.0245, .0095, -.016), (.0245, .0095, -.016), (.0245, .0205, .017), (-.0245, .0205, .017), (-.0245, .0115, -.016), (.0245, .0115, -.016), (.0245, .0225, .017), (-.0245, .0225, .017)], [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], '4a5054', METAL); s.box(0, .001, .0134, .036, .0125, .0008, '4d6c7c', GLASS); s.box(-.032, .0015, .01, .0085, .0046, .015, '4a6a44', METAL); s.box(-.032, .006, .008, .0075, .0036, .0075, '33464f', GLASS); s.rod((.026, 0, -.01), (.026, .034, -.01), .0006, STEEL, METAL, n=5)
    else: s.dome(0, 0, 0, .018, .016, 'dfe8e0', PLASTER, 26, 7); s.dome(0, .0002, .003, .0166, .0148, '6fa8b4', GLASS, 26, 7); halo(s, 0, .001, 0, .0188, '7affa0'); [lamp(s, e, cos(a) * .029, sin(a) * .029, .02) for a in (.5, 2.4, 4.4)]
@of("Sawmill shed", None, C, D, E)
def shed(s, e):
    if e is None: [s.rod((x, -.008, z), (x, .0175 if z > 0 else .012, z), .0011, BARK, WOOD, n=5) for x in (-.02, 0, .02) for z in (-.018, .018)]; s.add([(-.025, .0115, -.023), (.025, .0115, -.023), (.025, .0195, .023), (-.025, .0195, .023)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'a08a50', THATCH, sheet=True); s.rod((-.018, .006, .004), (.02, .006, .004), .0036, '7a5b3a', WOOD, n=8); [s.rod((x, -.004, .004), (x, .004, .004), .0018, BARK, WOOD, n=5) for x in (-.012, .012)]; return
    sawmill(s, e)
@of("Adit", None, C, D, E)
def adit(s, e):
    s.rock(0, -.02, -.016, .07, .054, .05, '857a69', n=10, rows=5); s.rock(-.03, -.02, -.012, .04, .034, .045, '7a6f60'); s.rock(.032, -.02, -.014, .038, .038, .04, '8c8070')
    if e is None: s.rock(0, -.004, .0065, .0165, .0165, .008, '14100e', PLAIN, 8); [s.rod((q * .0085, -.004, .012), (q * .0065, .0155, .011), .0013, BARK, WOOD, n=5) for q in (-1, 1)]; s.rod((-.0095, .0155, .011), (.0095, .0155, .011), .0014, BARK, WOOD, n=5); return
    if e.k == 'c': s.arch(0, -.004, .012, .026, .026, .006, 'a89a80', STONE, hole=.62); s.box(0, -.004, .0095, .0155, .0185, .002, '100d0c', PLAIN)
    elif e.k == 'd': s.box(0, -.006, .01, .032, .03, .012, 'b9bcb8', PLASTER); s.box(0, -.004, .0162, .019, .0195, .001, '14100e', PLAIN); [s.box(-.009 + .0045 * i, .0158, .0166, .0024, .0022, .0006, ['e0b84a', '1c1c1c'][i % 2], PLAIN) for i in range(5)]; [s.blob(q * .0125, .017, .0165, .0011, 'fff0b0', GLOW, 1, 6) for q in (-1, 1)]
    else: s.push(0, .008, .012, 0, 1, pi / 2); s.lathe(0, -.004, 0, [(.0165, 0), (.0165, .008), (.0122, .008), (.0122, 0)], 'dfe6e8', METAL, 24); s.cyl(0, .001, 0, .0122, .0006, '14100e', PLAIN, 24); s.stack.pop(); s.push(0, .008, .0201, 0, 1, pi / 2); s.loft([(cos(tau * i / 24) * .0142, 0, sin(tau * i / 24) * .0142) for i in range(25)], [.0007] * 25, 'ffb04a', GLOW, 5); s.stack.pop()
    if e.k != 'e': [s.box(q * .0032, -.0035, .026, .0008, .0008, .028, '6a6f72', METAL) for q in (-1, 1)]; s.box(0, -.0022, .03, .0085, .006, .0105, {'c': '6b4f35', 'd': '8f9694'}[e.k], WOOD if e.k == 'c' else METAL)
@of("Headframe", None, C, D, E)
def headframe(s, e):
    if e is None: s.cyl(0, -.008, 0, .0062, .009, '8f8878', STONE, 10); [s.rod((q * .009, -.006, 0), (q * .007, .02, 0), .0011, BARK, WOOD, n=5) for q in (-1, 1)]; s.rod((-.0105, .0185, 0), (.0105, .0185, 0), .0015, OAK, WOOD, n=7); s.rod((0, .0185, 0), (0, .004, 0), .0003, 'c2a262', THATCH, n=3); s.lathe(0, .002, 0, [(.0016, 0), (.0022, .003)], 'a5803f', THATCH, 8); return
    if e.k == 'c': s.box(-.016, -.012, 0, .017, .03, .02, 'a4583f', FACADE); s.gable(-.016, .018, 0, .017, .008, .02, '4f4a4a', TILE); stack(s, e, -.022, -.013, .044, .002)
    if e.k == 'd': s.box(-.018, -.012, 0, .02, .024, .022, 'c4c8c4', METAL)
    if e.k != 'e':
        c, code = (OAK, WOOD) if e.k == 'c' else ('c2503c', METAL)
        [s.rod((.006 + a * .008, -.008, b * .008), (.006 + a * .003, .046, b * .003), .0011, c, code, n=5) for a in (-1, 1) for b in (-1, 1)]; [s.box(.006, y, 0, .0145 - y * .16, .0009, .0145 - y * .16, c, code) for y in (.01, .024, .038)]; s.rod((-.008, .018, 0), (.004, .046, 0), .0011, c, code, n=5)
        s.push(.006, .048, 0); s.moving(TURN, .048, .4); s.loft([(cos(tau * i / 18) * .0072, sin(tau * i / 18) * .0072, 0) for i in range(19)], [.0007] * 19, '3a3f42', METAL, 5); [s.rod((0, 0, 0), (cos(a) * .0072, sin(a) * .0072, 0), .0004, '3a3f42', METAL, n=3) for a in [tau * i / 6 for i in range(6)]]; s.still(); s.stack.pop()
    else: s.cyl(0, -.01, 0, .014, .0125, '56606a', METAL, 22); s.cyl(0, .0025, 0, .009, .0006, 'ffb04a', GLOW, 20); [s.loft([(cos(a) * .014, 0, sin(a) * .014), (cos(a) * .0125, .028, sin(a) * .0125), (cos(a) * .003, .046, sin(a) * .003)], [.0016, .0013, .0007], 'dfe6e8', METAL, 6, fine=3) for a in [tau * i / 3 for i in range(3)]]; s.cyl(0, .003, 0, .0013, .042, 'ff8a2c', GLOW, 9)
@of("Quarry pit", C, D, E)
def pit(s, e):
    r = s.rng
    if e.k == 'c':  # a steam crane over cut blocks
        s.box(0, -.002, 0, .014, .007, .012, '4a3f38', METAL); s.cyl(-.0035, .005, 0, .0036, .0125, '5a5048', METAL, 12); s.cyl(-.0035, .0175, 0, .0012, .006, '3a3432', METAL, 8); s.rod((.004, .004, 0), (.024, .036, 0), .0012, OAK, WOOD, n=6); s.rod((-.003, .017, 0), (.024, .036, 0), .0003, DARK, n=3); s.rod((.024, .036, 0), (.024, .0125, 0), .0003, DARK, n=3); s.box(.024, .0065, 0, .0085, .0062, .0066, 'd6cfc0', STONE)
    elif e.k == 'd':  # an excavator and a hauler
        s.box(0, 0, .0045, .015, .0036, .0036, '2a2a2a', PLAIN); s.box(0, 0, -.0045, .015, .0036, .0036, '2a2a2a', PLAIN); s.box(-.001, .0038, 0, .0135, .0062, .0095, 'e0a82c', METAL); s.box(.0035, .0062, .003, .0052, .0068, .0042, '33464f', GLASS); s.rod((.005, .0085, -.001), (.017, .022, -.001), .0014, 'e0a82c', METAL, n=6); s.rod((.017, .022, -.001), (.026, .009, -.001), .0011, 'e0a82c', METAL, n=6); s.box(.0265, .0045, -.001, .0058, .0052, .0066, '5c6468', METAL)
        s.box(-.004, .003, .03, .02, .0036, .0105, 'e0a82c', METAL); s.box(-.0065, .0066, .03, .0145, .0062, .0112, 'c9942a', METAL, top=1.12); s.rock(-.0065, .0115, .03, .0135, .005, .01, 'b9ae98'); s.box(.0068, .0066, .03, .0036, .005, .0095, '33464f', GLASS); [disc(s, x, .003, .03 + q * .0056, .0034, '1c1c1c') for x in (-.0105, -.002, .0055) for q in (-1.2, 1)]
    else:  # a cutting beam that floats over the stone
        s.moving(BOB, .0018, .9); s.lathe(0, .03, 0, [(.0004, 0), (.0085, .0022), (.0105, .004), (.006, .0066), (.0003, .0076)], 'dfe6e8', METAL, 22); halo(s, 0, .034, 0, .0108); s.still(); s.cyl(0, .004, 0, .0007, .027, 'ff5a4a', GLOW, 7); s.box(0, -.002, 0, .015, .0075, .012, 'd6cfc0', STONE); s.box(0, .0056, 0, .0154, .0003, .0008, 'ffb04a', GLOW); [s.box(.024, -.002 + .0062 * i, 0, .0095, .006, .0095, 'd6cfc0', STONE) for i in range(3)]
@of("Windmill", D, E)
def windmill(s, e):
    if e.k == 'd': [s.rod((a * .0095, -.008, b * .0095), (a * .0022, .062, b * .0022), .0009, 'c9cecd', METAL, n=5) for a in (-1, 1) for b in (-1, 1)]; [s.box(0, y, 0, .019 - y * .24, .0007, .019 - y * .24, 'c9cecd', METAL) for y in (.014, .03, .046)]; s.box(0, .063, -.004, .0034, .0034, .014, 'b5392f', METAL); s.box(0, .06, -.017, .0006, .0095, .0095, 'b5392f', METAL); s.moving(TURN, .0647, .9); [s.add([(cos(a) * .003, .0647 + sin(a) * .003, .005), (cos(a - .1) * .0175, .0647 + sin(a - .1) * .0175, .0044), (cos(a + .1) * .0175, .0647 + sin(a + .1) * .0175, .0058)], [(0, 1, 2), (2, 1, 0)], 'e4e8e8', METAL, sheet=True) for a in [tau * i / 14 for i in range(14)]]; s.still(); tank(s, .022, 0, .0075, .008, 'a9b0b0'); s.box(-.022, -.012, .002, .018, .022, .022, 'c4c8c4', METAL); s.gable(-.022, .01, .002, .018, .006, .022, '5f7a5a', METAL)
    else: s.cyl(0, -.012, 0, .013, .0145, WHITE, PLASTER, 24); [s.loft([(cos(a + t * .28) * (.004 + .0125 * sin(pi * t / 8)), .004 + .0088 * t, sin(a + t * .28) * (.004 + .0125 * sin(pi * t / 8))) for t in range(9)], [(.0036, .0005)] * 9, 'f4f7f6', METAL, 6, fine=2) for a in [tau * i / 3 for i in range(3)]]; s.cyl(0, 0, 0, .0011, .078, 'c9cecd', METAL, 8); halo(s, 0, .003, 0, .0134, '7affa0'); shell(s, .026, 0, .018, .012, .024, 'e6f0e6', '7affa0')
@of("Skiff", None)
def raft(s, e): [s.rod((x, .0012, -.013), (x, .0012, .013), .0016, '8a7048', WOOD, n=6) for x in (-.0048, -.0016, .0016, .0048)]; [s.rod((-.0062, .003, z), (.0062, .003, z), .0005, 'c2a262', THATCH, n=4) for z in (-.008, .008)]; s.person(0, .0028, -.002, .0095, 'a88460'); s.rod((.0025, .009, -.002), (.0085, .0125, .012), .0003, OAK, WOOD, n=3)
@of("Trawler", C, D, E)
def trawler(s, e):
    if e.k == 'e': s.loft([(0, .004, -.022), (0, .0042, -.006), (0, .0045, .01), (0, .005, .024)], [(.005, .0026), (.0082, .0036), (.0068, .0032), (.0005, .0008)], WHITE, METAL, 12, fine=3); s.box(0, .0072, -.004, .0072, .0036, .012, '33464f', GLASS, top=.7); [s.box(q * .0095, .0012, -.002, .0014, .0014, .026, GLOWS, GLOW) for q in (-1, 1)]; [s.rod((q * .0095, .002, z), (q * .004, .005, z), .0005, 'dfe6e8', METAL, n=4) for q in (-1, 1) for z in (-.01, .006)]; return
    s.loft([(0, .003, -.021), (0, .0025, -.008), (0, .003, .01), (0, .0065, .024)], [(.0062, .0055), (.008, .0062), (.0072, .0062), (.0006, .004)], {'c': '2f2a28', 'd': 'c2503c'}[e.k], WOOD if e.k == 'c' else METAL, 12, fine=2); s.box(0, .0068, -.001, .0128, .0011, .031, 'b48e62', WOOD, top=.94)
    if e.k == 'c':
        for z, h in ((-.006, .024), (.009, .028)): s.rod((0, .007, z), (0, .007 + h, z), .0006, OAK, WOOD, n=5); s.add([(0, .007 + h * .95, z), (0, .01, z), (.0035, .011, z - .011), (.0025, .007 + h * .8, z - .008)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'a4583f', THATCH, sheet=True)
    else: s.box(0, .0078, .006, .0088, .0092, .0085, WHITE, METAL); s.box(0, .0128, .0104, .008, .003, .0005, '33464f', GLASS); s.rod((0, .0078, -.012), (0, .026, -.012), .0008, 'e0a82c', METAL, n=5); s.rod((0, .024, -.012), (0, .015, -.026), .0006, 'e0a82c', METAL, n=5); s.rod((0, .017, .006), (0, .027, .006), .0004, STEEL, METAL, n=4)
@of("Pumpjack", E)
def pump(s, e): s.cyl(0, -.01, 0, .0095, .0125, '56606a', METAL, 20); s.lathe(0, .0025, 0, [(.0045, 0), (.0045, .024), (.0003, .029)], '9fd8c4', GLASS, 16); s.cyl(0, .003, 0, .0022, .021, '2a211c', GLOW, 10); halo(s, 0, .0045, 0, .0085, 'ffb04a')
@of("Derrick", E)
def derrick(s, e): s.cyl(0, -.012, 0, .02, .0145, 'dfe6e8', METAL, 26); [s.loft([(cos(a) * .017, .002, sin(a) * .017), (cos(a) * .0085, .034, sin(a) * .0085), (cos(a) * .0035, .062, sin(a) * .0035)], [.0018, .0014, .0008], WHITE, METAL, 7, fine=3) for a in [tau * i / 4 + pi / 4 for i in range(4)]]; [halo(s, 0, y, 0, r, 'ffb04a', .0006) for y, r in ((.022, .0125), (.042, .0072))]; s.cyl(0, .003, 0, .0016, .058, '8d979e', METAL, 9)
@of("Coal plant", E)
def coalplant(s, e): paving(s, e, .1, .07); shell(s, -.012, 0, .064, .026, .04); [stack(s, e, x, -.016, .06, .0052) for x in (.03, .042)]; [s.lathe(.036, -.01, .018, [(.009, 0), (.009, .03), (.0003, .037)], 'b9e6d0', GLASS, 18), s.cyl(.036, 0, .018, .006, .024, '5fae4c', LEAF, 14)]
@of("Oil plant", E)
def oilplant(s, e): paving(s, e, .1, .064); shell(s, 0, 0, .07, .024, .036); [tank(s, x, .024, .0068, .012, 'dfe6e8') for x in (-.024, -.006, .012)]; stack(s, e, .042, -.01, .05, .0048); halo(s, 0, .03, 0, .015, 'ffb04a')
@of("Nuclear plant", E)
def nuke(s, e):
    paving(s, e, .11, .09); [(s.lathe(x, -.012, z, [(.019, 0), (.0195, .016), (.0135, .03), (.0003, .034)], WHITE, PLASTER, 26), halo(s, x, .006, z, .0202, '7aff9a'), s.lathe(x, .0205, z, [(.0045, 0), (.0045, .006), (.0003, .0085)], '7aff9a', GLOW, 14)) for x, z in ((-.026, -.012), (.022, -.018), (.002, .024))]; shell(s, .036, .024, .026, .015, .024)
@of("Geothermal plant", E)
def geo(s, e): paving(s, e, .08, .06); shell(s, -.012, 0, .044, .018, .034, WHITE, 'ff8a5a'); [s.loft([(.018 + .009 * i, -.01, -.014), (.018 + .009 * i, .02, -.014), (.018 + .009 * i, .024, 0), (.018 + .009 * i, -.01, .012)], [.0024] * 4, 'dfe6e8', METAL, 9, fine=3) for i in range(3)]; [s.cyl(.018 + .009 * i, .006, -.014, .0027, .002, 'ff8a5a', GLOW, 10) for i in range(3)]
@of("Turbine", E)
def turbine(s, e):
    s.lathe(0, -.014, 0, [(.0042, 0), (.003, .02), (.0015, .124)], WHITE, METAL, 12); halo(s, 0, .003, 0, .0046, '7affa0', .0005); s.push(0, .112, .004, 0, 1, pi / 2); s.loft([(cos(tau * i / 30) * .034, 0, sin(tau * i / 30) * .034) for i in range(31)], [(.0014, .0036)] * 31, 'dfe6e8', METAL, 7); s.stack.pop(); s.blob(0, .112, .004, .0036, WHITE, METAL, 1, 16); s.moving(TURN, .112, .7)
    [s.loft([(cos(a) * .003, .112 + sin(a) * .003, .0055), (cos(a) * .017, .112 + sin(a) * .017, .005), (cos(a) * .0325, .112 + sin(a) * .0325, .0045)], [(.0026, .0006), (.0022, .0005), (.0012, .0003)], WHITE, METAL, 6, up=(0, 0, 1)) for a in [tau * i / 5 for i in range(5)]]; s.still()
@of("Missile silo", E)
def silo(s, e): s.cyl(0, -.016, 0, .034, .012, '56606a', METAL, 8); [s.box(cos(a) * .026, -.004, sin(a) * .026, .006, .0036, .012, '7a858e', METAL, yaw=-a) for a in [tau * i / 6 for i in range(6)]]; s.cyl(0, -.0042, 0, .0165, .0008, 'ff5a4a', GLOW, 26); s.cyl(0, -.0036, 0, .0145, .0008, '1c2024', METAL, 26); s.lathe(0, -.004, 0, [(.0085, 0), (.0085, .02), (.0055, .03), (.0002, .038)], 'dfe6e8', METAL, 18); s.cyl(0, .008, 0, .0088, .0012, 'ff5a4a', GLOW, 18)
@of("Kiosk", D, E)
def kiosk(s, e): hall(s, e, 0, 0, .02, .011, .016); s.box(0, .0082, .0105, .023, .0008, .007, 'b5392f' if e.k == 'd' else GLOWS, THATCH if e.k == 'd' else GLOW)
@of("Silo", E)
def farmsilo(s, e): s.cyl(0, -.014, 0, .0095, .05, 'c4ecd4', GLASS, 18); [s.cyl(0, .003 + .0075 * i, 0, .0088, .0014, '5fae4c', LEAF, 18) for i in range(4)]; s.lathe(0, .036, 0, [(.0102, 0), (.0003, .006)], WHITE, PLASTER, 18); halo(s, 0, .001, 0, .0102, '7affa0', .0005)

# Yards and gear, one for every age ---------------------------------------------------------------
def fire(s, x, z, k=1): [s.rock(x + cos(a) * .0036 * k, -.001, z + sin(a) * .0036 * k, .0024 * k, .0022 * k, .0024 * k, '8f8878') for a in [tau * i / 6 for i in range(6)]]; s.lathe(x, .0002, z, [(.002 * k, 0), (.0014 * k, .0026 * k), (.0002, .0056 * k)], 'ff9a3c', GLOW, 7)
def basket(s, x, z, c='c8a45c'): s.lathe(x, -.001, z, [(.0018, 0), (.0026, .0024), (.0021, .0036)], 'a5803f', THATCH, 9); s.blob(x, .0028, z, .002, c, PLAIN, .6, 7)
def jar(s, x, z, h=.006, c='a8623c'): s.lathe(x, -.001, z, [(h * .22, 0), (h * .42, h * .45), (h * .2, h * .85), (h * .28, h)], c, PLAIN, 9)
def cart(s, x, z, yaw, c=OAK, cover=None, r=.0036):
    with s.push(x, 0, z, yaw):
        s.box(0, r, 0, .008, .0026, .013, c, WOOD); [s.push(q * .0052, r, zz, pi / 2, 1, pi / 2) and [s.cyl(0, -.0004, 0, r, .0008, BARK, WOOD, 12), s.stack.pop()] for q in (-1, 1) for zz in ((0,) if not cover else (-.0044, .0044))]; s.rod((0, r, .0065), (0, .002, .0145), .0005, c, WOOD, n=4)
        if cover: arch_roof(s, 0, r + .0026, 0, .0085, .0058, .013, cover, THATCH, BARK)
def machine(s, x, z, yaw, c, l=.013, big=False):
    with s.push(x, 0, z, yaw): s.box(0, .0022, 0, .0066, .0032, l, c, METAL); s.box(0, .0054, -l * .12, .0056, .003, l * .46, '33464f', GLASS); [disc(s, q * .0031, .0019, zz * l * .3, .0019, '2c2c2c') for q in (-1.12, 1) for zz in (-1, 1)]
def drone(s, x, y, z, c=WHITE, g=GLOWS): s.moving(BOB, .0015, 1.6); s.box(x, y, z, .0048, .0014, .0048, c, METAL); [s.cyl(x + a * .0036, y + .001, z + b * .0036, .0018, .0004, g, GLOW, 9) for a in (-1, 1) for b in (-1, 1)]; s.still()
def post(s, x, z, h, c, light, code=METAL): s.rod((x, -.004, z), (x, h, z), .0006, c, code, n=5); s.blob(x, h + .001, z, .0013, light, GLOW, 1, 7)
def robot(s, x, z, c=WHITE): s.lathe(x, .0006, z, [(.0012, 0), (.0022, .0024), (.0018, .0052)], c, METAL, 10); s.blob(x, .0068, z, .0015, c, METAL, 1, 12); s.box(x, .0066, z + .0012, .002, .0006, .0006, GLOWS, GLOW)
def yard(n, s):
    if n == 0: fire(s, 0, 0, 1.2); [s.rod((x, -.004, -.009), (x, .009, -.009), .0006, BARK, WOOD, n=4) for x in (-.006, .006)]; s.rod((-.007, .0088, -.009), (.007, .0088, -.009), .0005, BARK, WOOD, n=4); s.box(0, .0015, -.009, .008, .0072, .0005, 'a88460', FUR)
    if n == 1: fire(s, 0, .002); [basket(s, x, z, c) for x, z, c in ((-.008, -.004, 'b5484a'), (-.004, -.009, '8a9a4c'), (.007, -.006, 'c8a45c'))]; s.rod((.01, -.002, .004), (.004, .0095, -.002), .0005, OAK, WOOD, n=4)
    if n == 2: [jar(s, x, z, h) for x, z, h in ((-.007, -.003, .0075), (-.003, -.008, .006), (.003, -.0075, .0082))]; s.rock(.006, -.001, .004, .008, .0036, .0062, '9b9078'); s.rod((.004, .0036, .004), (.008, .0036, .004), .001, 'b9ae98', STONE, n=6); basket(s, -.006, .006)
    if n == 3: s.lathe(0, -.001, -.004, [(.0062, 0), (.0058, .0046), (.0022, .008)], 'b5764a', PLASTER, 12); s.box(0, 0, .0018, .0032, .0034, .0014, 'ff8a2c', GLOW); [s.box(.0095, .0014 * i, .003, .0044, .0013, .0022, 'c07a4a', METAL) for i in range(3)]; jar(s, -.0095, .002)
    if n == 4: cart(s, 0, 0, .5); [jar(s, x, z, .0072, 'b5623c') for x, z in ((-.0095, -.006), (-.0095, .001), (-.0115, -.002))]; post(s, .011, -.006, .0095, BARK, 'ffb04a', WOOD)
    if n == 5: s.lathe(0, 0, 0, [(.0072, 0), (.0072, .0034), (.0056, .0034), (.0056, .001)], 'cbbfa6', STONE, 8, False); s.cyl(0, .001, 0, .0056, .0016, '4fa0b4', WATER, 8); [s.rod((q * .0066, 0, 0), (q * .0066, .0115, 0), .0007, OAK, WOOD, n=4) for q in (-1, 1)]; s.gable(0, .0115, 0, .0165, .004, .0072, '9a4a34', TILE); [jar(s, .012, z, .0068) for z in (-.005, .001)]
    if n == 6: cart(s, -.002, 0, .4, '8a6a44', 'e4dac4'); [s.lathe(.0105, 0, z, [(.0019, 0), (.0025, .0026), (.0019, .005)], '7c5634', WOOD, 9) for z in (-.006, 0, .006)]
    if n == 7: [s.rod((q * .0085, -.002, z), (q * .0085, .01, z), .0006, OAK, WOOD, n=4) for q in (-1, 1) for z in (-.004, .005)]; s.add([(-.01, .0115, -.0052), (.01, .0115, -.0052), (.01, .009, .0072), (-.01, .009, .0072)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'b5392f', THATCH, sheet=True); s.box(0, 0, 0, .0155, .0042, .0052, OAK, WOOD); [s.blob(-.0055 + .0037 * i, .0052, 0, .0016, c, PLAIN, .8, 6) for i, c in enumerate(('c8502c', 'e0b84a', '7f9d3c', '8c4a7a'))]
    if n == 8: post(s, -.009, 0, .0135, '2f3a38', 'ffe2a0'); s.lathe(.001, 0, 0, [(.0058, 0), (.0058, .002), (.0012, .0026), (.001, .007), (.003, .008)], 'd9cdb4', STONE, 14); s.box(.0115, 0, 0, .0022, .0024, .0072, '6b4a32', WOOD)
    if n == 9: post(s, -.0085, .004, .0145, '2f3a38', 'ffe2a0'); cart(s, .003, -.001, .3, '8a3f34', 'b9a27c', .0038); s.box(-.0085, 0, -.006, .0036, .0062, .0036, '3f6a4c', METAL)
    if n == 10: post(s, -.009, .005, .016, '4a5054', 'fff0c0'); machine(s, .003, -.001, .4, '2a2a2a'); s.rod((.0115, -.004, .006), (.0115, .02, .006), .0008, '6b4a32', WOOD, n=5); s.box(.0115, .0175, .006, .0085, .0007, .0007, '6b4a32', WOOD)
    if n == 11: post(s, -.0095, .005, .0175, '9aa2a4', 'fff6dc'); machine(s, .002, .001, .3, 'b5392f'); machine(s, -.004, -.0085, 1.3, '3f6d9a'); s.box(.0125, 0, 0, .0036, .0085, .0024, '3f8ad8', GLOW)
    if n == 12: post(s, -.01, .005, .0165, WHITE, 'bff4ff'); s.moving(BOB, .0008, 1.2); s.loft([(.002, .0034, -.0075), (.002, .004, 0), (.002, .0034, .0085)], [(.0022, .0016), (.0036, .0026), (.0008, .0008)], 'dfe6e8', METAL, 10, fine=2); s.still(); robot(s, .0105, .004); s.box(-.006, 0, -.0085, .0085, .0004, .0062, '2f4a78', GLASS)
    if n == 13: robot(s, -.0085, .003, 'e3b23c'); robot(s, -.004, .008); drone(s, .004, .013, -.002, WHITE, 'ffb0e0'); s.lathe(.0105, 0, 0, [(.0032, 0), (.0012, .004), (.0012, .0125), (.0036, .0145)], WHITE, PLASTER, 14); s.cyl(.0105, .0146, 0, .0032, .0004, 'ffb0e0', GLOW, 14)
    if n == 14: s.lathe(0, 0, 0, [(.0062, 0), (.0042, .0016), (.0003, .002)], 'cfc6ea', METAL, 18); s.moving(BOB, .002, .9); s.lathe(0, .0055, 0, [(.0002, 0), (.0032, .0052), (.0002, .0125)], 'b0a0ff', GLOW, 6, False); s.still(); [halo(s, 0, y, 0, r, 'e8d8ff', .0004) for y, r in ((.0075, .0062), (.0125, .0048))]; [robot(s, x, z, 'cfc6ea') for x, z in ((-.0115, .003), (.011, .004))]
def gear(n, s):
    if n == 0: [s.rock(x, -.001, z, .0052, .0042, .0046, '8f8878') for x, z in ((0, 0), (.0055, .002))]; [s.rod((-.006, 0, z), (-.0105, .0105, z - .002), .0005, OAK, WOOD, n=4) for z in (-.003, 0, .003)]; s.blob(-.0062, .001, .008, .0026, 'a88460', FUR, .6, 7)
    if n == 1: [basket(s, x, z, c) for x, z, c in ((0, 0, '9a8a70'), (.006, .003, 'c8a45c'), (-.006, .002, '7a6a50'))]; s.box(0, .0002, -.0085, .013, .0016, .0052, BARK, WOOD); s.blob(0, .003, -.0085, .003, '9a8a70', PLAIN, .6, 7)
    if n == 2: [s.rod((x, 0, -.0075), (x + .001, .012, -.009), .0006, OAK, WOOD, n=4) for x in (-.005, 0, .005)]; [s.rock(x + .001, .0105, -.0085, .0036, .0024, .0018, '6a6f6a') for x in (-.005, 0, .005)]; [jar(s, x, .003) for x in (-.005, .002)]; basket(s, .0085, .002)
    if n == 3: s.lathe(0, -.001, 0, [(.0058, 0), (.0046, .0066), (.0032, .0115)], 'a8623c', PLASTER, 12); s.cyl(0, .0105, 0, .003, .0006, 'ff9a3c', GLOW, 10); [s.box(.0095 + .0002 * i, .0013 * i, -.002, .0046, .0012, .0024, 'c07a4a', METAL) for i in range(3)]; basket(s, -.0095, .003, '3f8f78')
    if n == 4: cart(s, 0, 0, .8); s.loft([(.002, .0062, .018), (.0055, .0066, .0135), (.0085, .0068, .0095)], [.0022, .0032, .0026], '8a5a3a', FUR, 8); [s.rod((x, 0, z), (x, .0045, z), .0006, '6a4228', FUR, n=4) for x, z in ((.002, .0165), (.0036, .0175), (.0078, .0105), (.0092, .0112))]; [s.box(-.0105, .0013 * i, 0, .0046, .0012, .0022, 'c98a3c', METAL) for i in range(3)]
    if n == 5: [s.rod((q * .006, -.002, -.002), (0, .0175, 0), .0007, OAK, WOOD, n=4) for q in (-1, 1)]; s.rod((0, -.002, .0075), (0, .0175, 0), .0007, OAK, WOOD, n=4); s.rod((0, .0165, 0), (0, .0062, 0), .0003, 'c2a262', THATCH, n=3); s.box(0, .002, 0, .0046, .0042, .0046, 'cbbfa6', STONE); s.box(.0115, 0, 0, .0042, .0042, .0042, 'a07c50', WOOD)
    if n == 6: s.push(0, .0095, 0); s.moving(TURN, .0095, .05); s.loft([(cos(tau * i / 16) * .0082, sin(tau * i / 16) * .0082, 0) for i in range(17)], [.0009] * 17, OAK, WOOD, 5); [s.rod((0, 0, 0), (cos(a) * .0082, sin(a) * .0082, 0), .0005, OAK, WOOD, n=4) for a in [tau * i / 6 for i in range(6)]]; s.still(); s.stack.pop(); [s.rod((0, -.002, q * .0036), (0, .0105, q * .0022), .0008, BARK, WOOD, n=4) for q in (-1, 1)]; [s.lathe(.0125, 0, z, [(.0019, 0), (.0025, .0026), (.0019, .005)], '7c5634', WOOD, 9) for z in (-.003, .003)]
    if n == 7: cart(s, 0, 0, .3, '8a6a44', None, .0042); [s.blob(x, .0088, z, .0024, 'cdb98f', THATCH, .8, 6) for x, z in ((-.0015, -.002), (.002, .001), (-.0005, .003))]; s.box(-.0125, 0, 0, .0058, .0062, .0058, 'a07c50', WOOD); s.box(-.0125, .0062, .001, .0042, .0042, .0042, 'a07c50', WOOD)
    if n == 8: [s.box(q * .002, .0002, 0, .0006, .0006, .026, '6b4f35', WOOD) for q in (-1, 1)]; s.box(0, .0022, .002, .0066, .0046, .009, '6b4f35', WOOD, top=1.12); s.rock(0, .006, .002, .006, .0032, .008, '6a6560'); post(s, .0095, -.004, .011, BARK, 'ffe2a0', WOOD)
    if n == 9: s.cyl(-.002, .001, 0, .0042, .0105, '3a3432', METAL, 12); s.cyl(-.002, .0115, 0, .0014, .0085, '3a3432', METAL, 8); s.box(.0065, 0, 0, .0085, .0052, .0062, '7a3a2c', METAL); s.push(.0125, .0052, 0, pi / 2); s.moving(TURN, 0, .8); s.loft([(cos(tau * i / 16) * .0052, sin(tau * i / 16) * .0052, 0) for i in range(17)], [.0007] * 17, 'c9a24a', METAL, 5); s.still(); s.stack.pop(); s.rock(-.0115, -.001, 0, .0085, .0042, .0085, '2b2826', EARTH)
    if n == 10:
        with s.push(0, 0, 0, .4): s.box(0, .0036, .002, .0056, .0046, .0105, '3f7a4c', METAL); s.box(0, .0082, -.003, .0056, .0052, .005, '3f7a4c', METAL); s.rod((.0014, .008, .005), (.0014, .0125, .005), .0006, '3a3432', METAL, n=5); [disc(s, q * .0036, .0044, -.003, .0044, '1c1c1c') for q in (-1.2, 1)]; [disc(s, q * .0032, .0024, .006, .0024, '1c1c1c') for q in (-1.2, 1)]
        [s.lathe(.0125, 0, z, [(.002, 0), (.002, .0054)], '9a4a34', METAL, 9) for z in (-.005, 0, .005)]
    if n == 11: machine(s, 0, 0, .3, 'e0a82c', .015); s.box(0, .0054, -.004, .0062, .0044, .0075, 'c9942a', METAL); s.box(-.012, 0, 0, .006, .0058, .013, '3f6d9a', METAL); post(s, .0115, -.004, .0165, '9aa2a4', 'fff6dc')
    if n == 12: drone(s, 0, .0145, 0, 'e0a82c'); s.box(0, .0006, 0, .009, .004, .009, '56606a', METAL); s.box(0, .0046, 0, .0072, .0004, .0072, GLOWS, GLOW); robot(s, .0105, .004); s.box(-.0115, .003, 0, .0085, .0005, .013, '2f4a78', GLASS); s.rod((-.0115, 0, 0), (-.0115, .003, 0), .0006, STEEL, METAL, n=4)
    if n == 13: [drone(s, x, y, z, WHITE, 'ffb04a') for x, y, z in ((-.006, .016, .003), (.007, .012, -.003))]; [robot(s, x, z, 'e3b23c') for x, z in ((-.0095, -.004), (0, .006), (.0095, .004))]; s.cyl(0, 0, -.006, .0052, .0032, '56606a', METAL, 8); s.cyl(0, .0033, -.006, .0036, .0004, 'ffb04a', GLOW, 12)
    if n == 14: s.loft([(cos(tau * i / 24) * .0098, .0105 + sin(tau * i / 24) * .0098, 0) for i in range(25)], [.0011] * 25, 'cfc6ea', METAL, 7); s.sheet([(cos(tau * i / 24) * .0088, .0105 + sin(tau * i / 24) * .0088, 0) for i in range(24)], [tuple(range(24))], '8a7aff', GLOW, (0, 0, 1)); s.sheet([(cos(tau * i / 24) * .0088, .0105 + sin(tau * i / 24) * .0088, -.0005) for i in range(24)], [tuple(range(24))], '8a7aff', GLOW, (0, 0, -1)); robot(s, -.0125, .004, 'cfc6ea'); s.moving(BOB, .0015, 1.1); [s.box(.0125, .002 + .0052 * i, .002, .004, .004, .004, 'b0a0ff', GLASS) for i in range(2)]; s.still()

# Precious stones, each with a colour and a cut of its own ------------------------------------------
def gem(name, rock, c, c2, kind):
    s = new(name); r = s.rng
    for i in range(6):
        a = tau * i / 6 + r.random() * .6; q = 0 if i == 0 else r.uniform(.018, .034); w = r.uniform(.02, .036) * (1.3 if i == 0 else .8); x, z = cos(a) * q, sin(a) * q; h = w * r.uniform(.55, .85)
        s.rock(x, -.008, z, w, h, w * .9, mix(rock, '6b655c', r.random() * .4), n=8)
        for j in range(4):
            b = r.random() * tau; k = r.uniform(.8, 1.35) * (1.25 if i == 0 else 1); px, pz = x + cos(b) * w * .33, z + sin(b) * w * .3; y = h * .52 - .004; col = c if j % 3 else c2
            with s.push(px, y, pz, b, k, r.uniform(-.45, .45), r.uniform(-.45, .45)):
                if kind == 'prism': s.lathe(0, -.002, 0, [(.0022, 0), (.0022, .0105), (.0016, .0118)], col, GLASS, 6, False)      # emerald: flat-topped columns
                elif kind == 'boulder': s.rock(0, -.002, 0, .0098, .0075, .0085, col, PLASTER, 9, .1, smooth=True)                # jade: smooth water-worn stones
                elif kind == 'barrel': s.lathe(0, -.002, 0, [(.0009, 0), (.0029, .0052), (.0024, .0082), (.0004, .0118)], col, GLASS, 6, False)  # sapphire: double cones
                elif kind == 'tablet': s.lathe(0, -.001, 0, [(.0034, 0), (.0046, .0018), (.0042, .0042), (.0022, .0052)], col, GLASS, 6, False)  # ruby: short thick plates
                elif kind == 'octa': s.lathe(0, -.001, 0, [(.0002, 0), (.0042, .0046), (.0002, .0092)], col, GLASS, 4, False)                     # diamond
                else:                                                                                                          # opal: milky seams full of colour
                    s.rock(0, -.002, 0, .0095, .0062, .0072, 'e6eef0', PLASTER, 8, .15, smooth=True); [s.blob(cos(t) * .0036, .003, sin(t) * .003, .0012, ['ff9a8a', '8affd0', '8ab8ff', 'ffe28a'][t % 4], GLOW, .7, 6) for t in range(4)]
def stones():
    gem("Emeralds", '5f5a50', '1f9a5a', '4fd08a', 'prism'); gem("Jade", '7a766a', '5fa878', 'a8d8b4', 'boulder'); gem("Sapphires", '8a8478', '2a4fc0', '6a8af0', 'barrel')
    gem("Rubies", 'cfc6ba', 'c01f3c', 'f05a70', 'tablet'); gem("Opals", '9a5a40', 'e6eef0', 'e6eef0', 'opal'); gem("Diamonds", '4a5054', 'dff4ff', 'ffffff', 'octa')
    s = new("Timber"); [s.rod((-.022, .003 + .0052 * k, .006 * (j - (3 - k) / 2)), (.022, .003 + .0052 * k, .006 * (j - (3 - k) / 2)), .003, ['7a5b3a', '8a6a44', '6b4f35'][(j + k) % 3], WOOD, n=8) for k in range(4) for j in range(4 - k)]; [s.rod((q * .015, -.004, z), (q * .015, .014, z * 1.1), .0009, BARK, WOOD, n=5) for q in (-1, 1) for z in (-.0125, .0125)]

for name, (f, eras) in B.items():
    for e in eras:
        # A row that begins with None has a first form of its own: for the earliest ages, or where no plain model exists.
        s = new(name + ('_' + e.k if e else ('' if name in ("Manor", "Guild hall") else '_a')))
        f(s, e)
FIRST = {"Research lab": "_d", "Electronics plant": "_d", "Quantum lab": "_e", "Antimatter reactor": "_e"}
for k, q in FIRST.items(): next(s for s in S if s.name == k + q).name = k   # nothing comes before these
for n in range(15): yard(n, new("Yard_%d" % n)); gear(n, new("Gear_%d" % n))
stones()

if __name__ == "__main__":
    print(len(S), "models", sum(s.tris() for s in S), "triangles")
    if '--list' in sys.argv: print({s.name: s.tris() for s in S})
    bake(S, 12)
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/eras.glb"), S)
