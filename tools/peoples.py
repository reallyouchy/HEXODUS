"""More of the peoples who live among the stars. Run: python tools/peoples.py. Writes art/peoples.glb.

The same kit and the same three stand-in colours as tools/aliens.py. Every figure is about one unit tall and faces +z.
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from aliens import *
S.clear(); pace(1)
def out(k, n, f=0.): a = tau * (k + f) / n; return np.array((sin(a), 0, cos(a)))

s = make("Folk Radial")  # Five of everything round a crown of eyes. It has no front, and turns to nobody.
for k in range(5):
    o = out(k, 5); w = np.array((o[2], 0, -o[0]))
    s.loft([o * .05 + (0, .46, 0), o * .19 + (0, .5, 0), o * .25 + (0, .24, 0), o * .3 + (0, .02, 0), o * .37 + (0, .0, 0)], [.06, .046, .033, .03, .008], A, PLAIN, 10, fine=4, cols=[A, AB, A, AD, C])
    u = out(k, 5, .5); s.loft([u * .06 + (0, .66, 0), u * .2 + (0, .74, 0), u * .27 + (0, .62, 0), u * .22 + (0, .5, 0)], [.036, .026, .018, .012], A, PLAIN, 9, fine=4, cols=[A, A, AB, B])
    for t in (-1, 0, 1): s.loft([u * .22 + (0, .5, 0), u * .2 + w * t * .03 + (0, .45, 0)], [.009, .002], C, PLAIN, 5)
    s.blob(*(o * .085 + (0, .82, 0)), .026, INK, METAL, 1, 9); s.blob(*(o * .1 + (0, .822, 0)), .018, B, GLOW, 1, 8)
    s.loft([o * .04 + (0, .86, 0), o * .08 + (0, .96, 0), o * .17 + (0, 1.0, 0)], [(.02, .008), (.03, .006), (.004, .002)], B, PLAIN, 7, fine=3)
i = len(s.v); s.lathe(0, 0, 0, [(.001, .38), (.08, .4), (.125, .48), (.115, .6), (.07, .7), (.08, .78), (.1, .83), (.07, .88), (.001, .9)], A, PLAIN, 30); paint(s, i, coat('spots', 32, .5, .7))
s.lathe(0, 0, 0, [(.165, .33), (.135, .42), (.122, .5)], B, PLASTER, 30); collar(s, .7, .075, .04, 1, 9)

s = make("Folk Myriapod")  # A long back that rears up, with a row of small hands down it.
p = [(0, .05, -.5), (0, .075, -.32), (0, .08, -.14), (0, .16, .0), (0, .36, .03), (0, .58, -.02), (0, .78, .0), (0, .88, .05)]
i = len(s.v); s.loft(p, [(.015, .015), (.06, .045), (.075, .055), (.08, .065), (.08, .062), (.078, .06), (.06, .052), (.05, .045)], A, METAL, 16, fine=5); paint(s, i, coat('bands', 44, 0, .9))
for k in range(15):
    f = k / 14 * 6.6; a, b = np.array(p[int(f)]), np.array(p[int(f) + 1]); c = a + (b - a) * (f % 1); d = (b - a) / np.linalg.norm(b - a); n = np.array((0, d[2], -d[1]))
    s.loft([c - d * .024 - n * -.0, c + n * .052 * (1 if k > 1 else .6), c + d * .03 + n * .05], [(.05, .012), (.075, .014), (.03, .004)], AB if k % 2 else B, METAL, 9, fine=2, up=tuple(n))
    if k < 7:
        for q in (-1, 1): s.loft([c + (q * .05, 0, 0), c + (q * .13, .05, .02), c + (q * .17, -c[1] + .0, .03 + .02 * (k % 2))], [.014, .011, .003], C, METAL, 6, fine=3)
    elif k < 13:
        for q in (-1, 1): e = c + (q * (.17 - .008 * (k - 7)), -.02, .11); s.loft([c + (q * .06, 0, 0), c + (q * .15, -.03, .03), e], [.014, .011, .007], A, METAL, 6, fine=3, cols=[A, AB, C]); s.dot(*(e + (0, 0, .012)), .012, C, METAL)
s.loft([(0, .84, .0), (0, .92, .03), (0, .93, .09), (0, .87, .14)], [(.05, .04), (.085, .05), (.075, .045), (.02, .015)], A, METAL, 16, fine=4)
for q in (-1, 1):
    for j in range(3): s.blob(q * (.05 + .014 * j), .945 - .012 * j, .1 - .035 * j, .017 - .003 * j, B, GLOW, 1, 8)
    s.loft([(q * .03, .95, .1), (q * .1, 1.03, .16), (q * .2, 1.02, .2)], [.007, .005, .001], C, PLAIN, 6, fine=4); s.loft([(q * .035, .87, .12), (q * .05, .83, .16), (q * .012, .82, .175)], [.012, .01, .002], C, METAL, 6, fine=3)
collar(s, .8, .06, .045, .9, 9)

s = make("Folk Floater")  # A bladder of light gas, with a skirt of threads that do the work of hands.
i = len(s.v); s.lathe(0, 0, 0, [(.02, .5), (.1, .52), (.19, .6), (.235, .72), (.225, .84), (.16, .94), (.07, .99), (.001, 1.0)], A, PLAIN, 36); paint(s, i, coat('net', 20, .56, .7))
for k in range(12):
    o = out(k, 12); s.loft([o * .1 + (0, .53, 0), o * .2 + (0, .6, 0), o * .245 + (0, .73, 0), o * .225 + (0, .86, 0), o * .1 + (0, .985, 0)], [(.004, .006), (.012, .012), (.014, .014), (.01, .012), .003], B, PLAIN, 6, fine=4)
    w = np.array((o[2], 0, -o[0])) * (.05 if k % 2 else -.05); low = .02 + .06 * (k % 3); s.loft([o * .09 + (0, .53, 0), o * .13 + w + (0, .38, 0), o * .1 - w + (0, .22, 0), o * .16 + w + (0, low, 0)], [.018, .012, .009, .002], A, PLAIN, 7, fine=5, cols=[A, AB, B, C])
    if k % 2 == 0: s.blob(*(o * .16 + w + (0, low + .01, 0)), .012, B, GLOW, 1, 6)
for q in (-1, 1): arm(s, q, [(.06, .52, .06), (.13, .42, .13), (.07, .36, .2)], .017, 3)
s.lathe(0, 0, 0, [(.095, .44), (.1, .49), (.085, .535), (.06, .53)], AC, PLAIN, 24); collar(s, .53, .085, .035, 1, 9)
for x, y, r in ((-.075, .7, .028), (.075, .7, .028), (0, .755, .02), (0, .655, .014)): eye(s, x, y, .205 - abs(x) * .25, r)

s = make("Folk Swarm")  # Nobody in particular: four hundred small bodies that agree to stand like a person.
r = np.random.default_rng(4)
def cloud(c, size, n, w=.014):
    for k in range(n):
        d = r.normal(size=3); d /= np.linalg.norm(d); q = np.array(c) + d * np.array(size) * (.72 + .36 * r.random()); s.loft([q - (0, 0, w), q, q + (0, 0, w * 1.4)], [(w * .2, w * .2), (w, w * .55), (w * .15, w * .1)], [A, AB, B, A, C][k % 5], GLOW if k % 13 == 0 else METAL, 5)
cloud((0, .86, 0), (.085, .1, .085), 60); cloud((0, .58, 0), (.13, .17, .09), 110, .016)
for q in (-1, 1): cloud((q * .19, .56, .03), (.045, .15, .045), 38, .013); cloud((q * .08, .22, 0), (.055, .2, .055), 54, .014)
for k in range(26): a = k * .7; s.dot(sin(a) * (.2 + .006 * k), .1 + .034 * k, cos(a) * (.2 + .004 * k), .008, B, GLOW)
s.blob(0, .58, 0, .07, B, GLOW, 1.5, 12)
for q in (-1, 1): s.blob(q * .034, .88, .088, .016, SHINE, GLOW, 1, 8)
for f in (0, .33, .66):
    for k in range(18): o = out(k, 18, f); s.dot(*(o * (.25 + .05 * f) + (0, .46 + .1 * f, 0)), .006, C, METAL)

s = make("Folk Machine")  # Made by someone who is gone. It keeps its plates polished.
for q in (-1, 1):
    s.rod((q * .07, .44, 0), (q * .09, .25, .02), .02, AD, METAL, .017, 10); s.blob(q * .09, .245, .02, .032, C, METAL, 1, 10); s.rod((q * .09, .24, .02), (q * .09, .06, -.01), .017, AD, METAL, .015, 10)
    s.loft([(q * .085, .4, .02), (q * .1, .32, .04), (q * .1, .26, .045)], [(.04, .028), (.045, .03), (.03, .02)], A, METAL, 10, fine=3); s.loft([(q * .09, .2, .02), (q * .095, .12, .01), (q * .09, .05, -.0)], [(.03, .026), (.036, .03), (.026, .02)], A, METAL, 10, fine=3)
    s.loft([(q * .09, .03, -.05), (q * .09, .028, .02), (q * .095, .015, .1)], [(.03, .02), (.036, .024), (.03, .01)], A, METAL, 10, fine=2)
    s.blob(q * .165, .7, 0, .05, A, METAL, .95, 14); s.rod((q * .18, .68, 0), (q * .21, .52, .01), .017, AD, METAL, .015, 9); s.blob(q * .21, .515, .01, .024, C, METAL, 1, 9); s.rod((q * .21, .51, .01), (q * .19, .39, .1), .015, AD, METAL, .012, 9)
    s.loft([(q * .208, .49, .03), (q * .2, .44, .07), (q * .19, .395, .105)], [(.026, .022), (.03, .026), (.02, .016)], A, METAL, 9, fine=2); hand(s, np.array((q * .19, .385, .11)), .014, 4, d=np.array((0, -.03, .03)))
s.loft([(0, .4, 0), (0, .46, 0), (0, .5, 0)], [(.09, .06), (.075, .05), (.045, .04)], AD, METAL, 16, fine=2); s.rod((0, .46, 0), (0, .58, 0), .034, C, METAL, .034, 12)
s.loft([(0, .55, 0), (0, .62, .012), (0, .7, .015), (0, .76, 0)], [(.075, .055), (.13, .085), (.15, .085), (.07, .05)], A, METAL, 20, fine=4); s.blob(0, .655, .095, .034, B, GLOW, 1, 14); s.lathe(0, 0, 0, [(.001, 0)] * 2, C, METAL, 6)
for k in range(6): s.loft([(-.1 + .04 * k, .735, .05), (-.1 + .04 * k, .72, .085)], [.006, .004], B, GLOW, 5)
s.rod((0, .75, 0), (0, .83, .0), .024, AD, METAL, .022, 10)
s.loft([(0, .81, -.0), (0, .86, .0), (0, .92, -.005), (0, .97, -.02)], [(.045, .05), (.066, .075), (.066, .075), (.03, .035)], A, METAL, 20, fine=4); s.loft([(-.055, .885, .055), (0, .885, .082), (.055, .885, .055)], [(.008, .012)] * 3, B, GLOW, 8, fine=3)
s.loft([(0, .96, .02), (0, 1.03, -.03), (0, 1.0, -.12)], [(.006, .02), (.006, .03), (.002, .004)], C, METAL, 6, fine=4); s.loft([(-.07, .74, -.07), (-.1, .5, -.12), (-.11, .2, -.17)], [(.05, .004), (.08, .004), (.09, .003)], B, PLAIN, 8, fine=4); s.loft([(.07, .74, -.07), (.1, .5, -.12), (.11, .2, -.17)], [(.05, .004), (.08, .004), (.09, .003)], B, PLAIN, 8, fine=4)

s = make("Folk Rooted")  # Slow wood. It walks a little every year.
for k in range(7):
    o = out(k, 7, .2); s.loft([(0, .3, 0), o * .07 + (0, .2, 0), o * .15 + (0, .06, 0), o * (.26 + .04 * (k % 3)) + (0, .0, 0)], [.06, .045, .028, .006], C, WOOD, 9, fine=4)
s.loft([(0, .16, 0), (.012, .32, 0), (-.01, .5, .01), (.01, .66, 0), (0, .76, .01)], [(.1, .09), (.085, .08), (.095, .085), (.11, .09), (.06, .06)], C, WOOD, 16, fine=5)
for k in range(5): a = 1.3 * k; s.loft([(sin(a) * .08, .2, cos(a) * .08), (sin(a + .9) * .1, .42, cos(a + .9) * .09), (sin(a + 1.8) * .1, .66, cos(a + 1.8) * .09)], [.012, .014, .004], AB, WOOD, 6, fine=5)
for q in (-1, 1):
    s.loft([(q * .08, .68, 0), (q * .2, .66, .02), (q * .24, .48, .05), (q * .18, .38, .13)], [.038, .03, .022, .013], C, WOOD, 9, fine=4)
    for t in (-1, 0, 1): s.loft([(q * .18, .38, .13), (q * .175 + t * .022, .33, .16), (q * .17 + t * .035, .3, .15)], [.01, .007, .002], C, WOOD, 5, fine=2)
    s.blob(q * .042, .76, .062, .018, INK, PLAIN, 1.2, 9); s.blob(q * .042, .762, .072, .012, B, GLOW, 1.2, 8)
    for j in range(4): e = np.array((q * (.13 + .03 * j), .69 - .03 * j, -.01)); s.loft([e, e + (q * .02, .05, -.03), e + (q * .05, .07, -.09)], [(.01, .003), (.026, .004), (.003, .001)], A, LEAF, 6, fine=3)
s.loft([(0, .72, .01), (0, .79, .015), (0, .86, 0)], [(.06, .055), (.072, .065), (.04, .04)], C, WOOD, 14, fine=3); s.loft([(-.03, .715, .07), (0, .705, .078), (.03, .715, .07)], [.005] * 3, INK, PLAIN, 5)
for k in range(34):
    a = k * 2.4; f = (k + .5) / 34; o = np.array((sin(a), 0, cos(a))); y = .84 + .1 * (1 - f); d = .05 + .15 * f; s.loft([o * .02 + (0, y, 0), o * d * .7 + (0, y + .1, 0), o * d * 1.35 + (0, y + .09 - .16 * f, 0)], [(.01, .003), (.03, .005), (.003, .001)], [A, AB, A, AD][k % 4], LEAF, 6, fine=3)
    if k % 5 == 0: s.blob(*(o * d * 1.1 + (0, y + .1, 0)), .018, B, GLOW if k % 2 else LEAF, 1, 7)
collar(s, .665, .1, .035, .85, 7)

s = make("Folk Shelled")  # Carries its house, and its house carries its history.
i = len(s.v); s.loft([(0, .045, -.42), (0, .06, -.2), (0, .075, .02), (0, .07, .17), (0, .03, .27)], [(.02, .015), (.11, .05), (.135, .065), (.12, .055), (.05, .015)], A, PLAIN, 18, fine=5); paint(s, i, coat('spots', 30, .04, .6))
turns = 46
for k in range(turns):
    f = k / (turns - 1); a = -.6 + f * 4.6 * pi; q = .25 * (1 - f) ** .8 + .012; x = .1 * f; c = np.array((0, .4 + sin(a) * q * .86, -.12 - cos(a) * q * .86)); r0 = .125 * (1 - f) ** .85 + .008
    if k: 
        for g in (-1, 1): s.loft([last + (g * lx, 0, 0), c + (g * x, 0, 0)], [(lr, lr), (r0, r0)], [B, AB, B, C][k % 4], METAL, 12)
    last, lx, lr = c, x, r0
for k in range(9): a = -.4 + k * .42; s.loft([(0, .4 + sin(a) * .31, -.12 - cos(a) * .31), (0, .4 + sin(a) * .4, -.12 - cos(a) * .4)], [(.02, .014), .002], C, METAL, 6)
i = len(s.v); s.loft([(0, .08, .06), (0, .28, .12), (0, .48, .15), (0, .64, .13), (0, .74, .15)], [(.11, .09), (.1, .085), (.09, .08), (.07, .065), (.06, .055)], A, PLAIN, 18, fine=5); paint(s, i, coat('back', 5, .1, .6))
s.loft([(0, .71, .11), (0, .78, .15), (0, .78, .22), (0, .73, .27)], [(.055, .04), (.08, .055), (.07, .045), (.02, .015)], A, PLAIN, 16, fine=4)
for q in (-1, 1):
    s.loft([(q * .04, .8, .17), (q * .06, .9, .17), (q * .075, .97, .2)], [.016, .012, .012], A, PLAIN, 8, fine=4); eye(s, q * .075, .985, .2, .026); arm(s, q, [(.08, .52, .15), (.17, .42, .19), (.1, .36, .28)], .022, 3)
    s.loft([(q * .02, .735, .25), (q * .035, .69, .28), (q * .03, .66, .27)], [.01, .008, .002], AC, PLAIN, 6, fine=3)
s.lathe(0, 0, .13, [(.12, .24), (.108, .36), (.098, .44)], B, PLASTER, 22); s.lathe(0, 0, .14, [(.1, .425), (.11, .44), (.1, .46)], C, METAL, 22)

s = make("Folk Serpent")  # Coils under it, a hood behind the head.
p = [(sin(a) * d, .06 + .05 * (k // 9), cos(a) * d) for k, (a, d) in enumerate((k * .62, .27 - .0085 * k) for k in range(20))] + [(.02, .24, .02), (0, .42, .05), (0, .6, .0), (0, .76, .0), (0, .87, .04)]
i = len(s.v); s.loft(p[::1], [.004 + .0032 * min(k, 18) for k in range(20)] + [.066, .07, .066, .055, .046], A, PLAIN, 14, fine=3); paint(s, i, coat('bands', 26, 0, .8))
s.loft([(0, .56, -.03), (0, .7, -.045), (0, .84, -.03), (0, .93, -.01)], [(.06, .012), (.15, .014), (.15, .012), (.05, .008)], B, PLAIN, 16, fine=5)
for q in (-1, 1):
    s.blob(q * .085, .78, -.03, .03, C, METAL, 1.1, 12); s.blob(q * .085, .78, -.012, .017, B, GLOW, 1.1, 9); arm(s, q, [(.06, .56, .03), (.16, .48, .07), (.12, .4, .17)], .021, 4)
i = len(s.v); s.loft([(0, .85, .0), (0, .91, .04), (0, .9, .11), (0, .87, .17)], [(.045, .04), (.07, .05), (.055, .035), (.018, .012)], A, PLAIN, 16, fine=4); paint(s, i, coat('back', 5, 0, .6))
for q in (-1, 1): eye(s, q * .048, .925, .085, .017); s.loft([(q * .035, .95, .03), (q * .05, 1.0, -.02), (q * .04, 1.0, -.08)], [.011, .008, .002], C, METAL, 6, fine=3); s.loft([(0, .865, .17), (q * .012, .855, .21)], [.004, .001], B, PLAIN, 4)
collar(s, .7, .065, .05, .9, 9); s.lathe(0, 0, .02, [(.085, .42), (.092, .45), (.085, .48)], C, METAL, 20)

if __name__ == '__main__':
    S = list(S)
    if '--fast' not in sys.argv: shade(os.path.abspath(__file__), S)
    for s in S:
        s.v = [np.array(p) * .06 for p in s.v]; s.u2 = [(a * .06, b * .06 if u[1] == HEAD else b) for (a, b), u in zip(s.u2, s.u)]
    print({s.name: s.tris() for s in S})
    write(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../art/peoples.glb"), S)
