"""The second gallery: thirty fossils and thirty relics, artifacts from the Copper Age to the space age, and the plain
finds that digs turn up. Each real piece follows its original."""
from kit import *
from fossils import along, beads as spine_of, slabstone
GOLD = 'd2a03c gold'; SILVER = 'b9bcc0 metal'; BRONZE = '7d6338 metal'; IRON = '54504c metal'
GEMS = ('8c1f2b gloss', '1f4f8c gloss', '1f7a4d gloss', 'e8e4da gloss')
def pol(r, a, z=None): return (r * np.cos(a), r * np.sin(a)) if z is None else (r * np.cos(a), r * np.sin(a), z)

# ---------------------------------------------------------------- fossils
def rock(col='b7a78a', seed=2, w=.95, h=1.75, z=-.1, deep=.35):
    r = np.random.default_rng(seed); s = Piece((-w - .2, -.05, -.32), (w + .2, h + .2, deep), .013)
    pts = [(np.sign(np.cos(a)) * abs(np.cos(a)) ** .55 * w * r.uniform(.9, 1.02), h / 2 + np.sign(np.sin(a)) * abs(np.sin(a)) ** .55 * h / 2 * r.uniform(.93, 1.02)) for a in np.linspace(0, TAU, 13)[:-1]]
    slabstone(s, pts, z, .1, col, .025, seed); return s
def done(s, n=22000, dirt='2f2119', amt=.35): s.patina(amt, 5, 3, dirt, .5); return s, n

@piece
def dickinsonia_of_ediacara():
    s = rock('a8623f', 3); C = 'b9714b'
    for i in range(26):
        t = i / 25; y = .3 + 1.15 * t; w = .5 * np.sin(np.pi * (t * .86 + .1)) ** .6; lean = (.5 - t) * .32
        for q in (-1, 1): s.tube(curve([(0, y, .03), (q * w * .55, y - lean * .5, .045), (q * w, y - lean, .0)]), [.02, .024, .014], C if i % 2 else 'a9633f', .008)
    s.rod((0, .3, .05), (0, 1.45, .05), .012, '8a4a30', .01); return done(s, amt=.25)
@piece
def charnia_of_charnwood():
    s = rock('6f7278', 5); C = '878b90'; s.disc((0, .22, .0), .1, .04, C, .02, .02); s.rod((0, .22, .02), (0, 1.55, .02), .014, C)
    for i in range(15):
        y = .42 + i * .075; w = .34 * np.sin(np.pi * (i + 2.5) / 18)
        for q in (-1, 1):
            a = np.array((0, y + .03 * (q > 0), .02)); b = a + (q * w, .17 + w * .25, .0); s.rod(a, b, .03, C, .01, .012)
            for k in range(1, 6): p = a + (b - a) * k / 6; s.rod(p + (0, .02, .02), p + (q * .028, .065, .015), .008, '9a9ea3')
    return done(s, amt=.2)
@piece
def anomalocaris():
    s = rock('5a5f66', 7); C = '2f2b2a satin'; s.tube(curve([(0, 1.2, .05), (0, .8, .05), (0, .3, .03)]), [.2, .23, .07], C, .02, flat=.4)
    for i in range(11):
        y = 1.12 - i * .078; w = .46 * np.sin(np.pi * (i + 3) / 15)
        for q in (-1, 1): s.tube([(q * .12, y, .08), (q * w * .7, y - .03, .07), (q * w, y - .1, .05)], [.035, .034, .012], '4b423d satin', .006, flat=.6)
    for q in (-1, 1):
        s.tube([(q * .16, 1.27, .02), (q * .3, 1.34, .04)], .02, C); s.ball((q * .32, 1.36, .04), (.06, .06, .04), '14100f gloss')
        c = curve([(q * .07, 1.36, .03), (q * .14, 1.54, .07), (q * .12, 1.66, .08), (q * .02, 1.62, .08), (q * .02, 1.52, .07)], 5); s.tube(c, np.linspace(.04, .012, len(c)), C, .004)
        for p in c[3::3]: s.rod(p, p + np.array((-q * .07, -.045, .01)), .011, C, rb=.003)
    s.ring((0, 1.14, .09), .075, .02, '4d4441'); return done(s, dirt='14110f')
@piece
def hallucigenia():
    s = rock('6a6660', 9, h=1.35); C = '27211f satin'; P = curve([(-.72, .78, .03), (-.3, .66, .04), (.2, .7, .04), (.55, .72, .04), (.74, .92, .04)], 12); s.tube(P, .045, C, .01); s.ball(P[-1], (.07, .06, .05), C, .02)
    for i in range(7):
        x = -.55 + i * .17; y = .69
        for e in (0, .03): s.rod((x + e, y, .03 + e), (x + e * 2 - .07, y + .47, .02), .018, '3c3330 satin', rb=.004)
        s.tube(curve([(x, y, .03), (x + .03, y - .22, .05), (x + .08, y - .42, .03)]), [.018, .014, .008], C)
    return done(s, 16000, '15110f')
@piece
def opabinia():
    s = rock('5d6064', 11, h=1.4); C = '2c2523 satin'; s.tube(curve([(-.72, .62, .0), (-.2, .66, .03), (.35, .7, .03)]), [.05, .15, .14], C, .02, flat=.45)
    for i in range(14):
        x = .32 - i * .072; w = .27 * np.sin(np.pi * (i + 4) / 20)
        for q in (-1, 1): s.tube([(x, .68 - .004 * i, .04), (x - .05, .68 + q * w, .02)], [.026, .018], '3d3431 satin', .004, flat=.6)
    for q in (-1, 0, 1): s.tube([(-.68, .62, .02), (-.86, .62 + q * .15, .02)], [.05, .02], C, .01, flat=.4)
    for i in range(5): s.ball((.42 + .035 * (i % 2), .59 + i * .055, .09), .036, '0f0c0b gloss')
    c = curve([(.46, .64, .04), (.68, .5, .06), (.86, .62, .07), (.8, .86, .07), (.68, .98, .07)], 6); s.tube(c, .026, C)
    for q in (-1, 1): s.tube(curve([(.68, .98, .07), (.66 + q * .07, 1.05, .08), (.64 + q * .02, 1.15, .08)]), [.024, .02, .006], C)
    return done(s, dirt='15110f')
@piece
def trident_trilobite():
    s = rock('a99a80', 13, h=1.9); C = '3a2c24 satin'; s.ball((0, .78, .05), (.3, .5, .14), C)
    for i in range(12):
        y = .42 + i * .055
        for q in (-1, 1): s.tube(curve([(0, y, .2), (q * .16, y, .17), (q * .32, y - .04, .05), (q * .44, y - .14, .03)]), [.024, .022, .018, .006], '4a392e satin', .004)
        s.rod((0, y, .2), (0, y + .02, .32), .01, C, rb=.003)
    s.ball((0, 1.16, .13), (.17, .15, .12), C, .03); s.tube(curve([(-.42, .8, .05), (-.36, 1.12, .06), (0, 1.3, .07), (.36, 1.12, .06), (.42, .8, .05)]), .035, C, .02)
    for q in (-1, 1): s.ball((q * .2, 1.14, .2), (.05, .06, .07), '1a1310 gloss')
    s.tube([(0, 1.28, .08), (0, 1.52, .16)], [.04, .028], C, .01)
    for q in (-1, 0, 1): s.tube(curve([(0, 1.5, .16), (q * .15, 1.6, .18), (q * .19, 1.84, .22)]), [.026, .024, .008], C)
    return done(s)
@piece
def eurypterus():
    s = rock('8f8468', 15, h=1.95); C = '3f3125 satin'; s.box((0, 1.5, .02), (.2, .16, .05), C, .02, .05)
    for i in range(12): w = np.interp(i, [0, 3, 6, 11], [.23, .25, .16, .05]); s.box((0, 1.3 - i * .072, .02), (w, .032, .045), C if i % 2 else '4d3d2e satin', .008, .02)
    s.tube([(0, .46, .02), (0, .16, .01)], [.035, .006], C)
    for q in (-1, 1):
        s.ball((q * .1, 1.54, .08), (.045, .06, .03), '1b1410 gloss')
        for i in range(4): s.tube(curve([(q * .17, 1.52 - i * .06, .02), (q * (.33 + .05 * i), 1.62 - i * .1, .04), (q * (.42 + .06 * i), 1.52 - i * .14, .02)]), [.02, .016, .005], C)
        s.tube([(q * .2, 1.33, .02), (q * .46, 1.12, .03), (q * .6, .98, .03)], [.035, .03, .05], C, .01); s.ball((q * .66, .9, .03), (.08, .13, .025), C, .02, turn=(0, 0, q * 30))
    return done(s)
@piece
def cooksonia():
    s = rock('8b8f8a', 17); C = '2b2622'
    def fork(p, a, l, d):
        q = (p[0] + l * np.sin(a), p[1] + l * np.cos(a), .02); s.tube([(*p, .02), q], [.012 + .004 * d, .011 + .003 * d], C, .004)
        if d: fork(q[:2], a - .36, l * .74, d - 1); fork(q[:2], a + .33, l * .7, d - 1)
        else: s.ball((q[0], q[1] + .03, .025), (.055, .042, .03), '1b1613', .006)
    for x, a, l, d in ((-.35, -.12, .5, 3), (.12, .05, .56, 3), (.5, .16, .36, 2)): fork((x, .2), a, l, d)
    return done(s, amt=.25)
@piece
def dunkleosteus():
    s = Piece((-1.1, -.02, -.8), (1.1, 1.7, .9), .014); C = '6e5b45 satin'; s.ball((-.15, .95, 0), (.8, .62, .6), C); s.ball((.45, .92, 0), (.45, .45, .46), C, .1)
    s.box((.72, .35, 0), (.75, .38, .8), C, .03, cut=True, turn=(0, 0, 12)); s.ball((-.35, .6, 0), (.7, .5, .5), C, .05, cut=True)
    s.tube(curve([(-.55, .55, .4), (.1, .22, .36), (.62, .3, .16)]), [.12, .11, .09], C, .03); s.tube(curve([(-.55, .55, -.4), (.1, .22, -.36), (.62, .3, -.16)]), [.12, .11, .09], C, .03)
    for q in (-1, 1):
        s.ring((.4, 1.05, q * .39), .13, .045, C, .02, turn=(0, 20 * q, 0)); s.ball((.4, 1.05, q * .42), .1, '241a13', cut=True)
        s.rod((.66, .7, q * .17), (.72, .4, q * .15), .085, 'cbb893 satin', .02, .012); s.rod((.6, .33, q * .17), (.6, .66, q * .13), .08, 'cbb893 satin', .02, .012); s.tube([(.55, .66, q * .25), (.1, .62, q * .4)], [.05, .04], 'b7a37f satin', .02)
        for a, b in (((-.75, 1.0, q * .45), (.15, 1.35, q * .32)), ((-.1, .62, q * .6), (.0, 1.3, q * .4)), ((.2, 1.35, q * .1), (.75, 1.15, q * .15))): s.rod(a, b, .02, '3f3224', cut=True)
    s.rough(.012, 6, 4); return done(s, 26000)
@piece
def gilboa_tree_stump():
    s = Piece((-1, -.02, -1), (1, 1.7, 1), .016); s.lathe([(.85, 0), (.62, .18), (.45, .5), (.38, 1.0), (.36, 1.5)], '6d675c', wave=lambda a, y: .03 * np.sin(a * 9 + y * 3) + .015 * np.sin(a * 23)); s.ball((0, 1.62, 0), (.34, .2, .34), '4c473e', .03, cut=True)
    for i in range(15): a = i * TAU / 15; s.tube(curve([(.45 * np.cos(a), .32, .45 * np.sin(a)), (.68 * np.cos(a), .12, .68 * np.sin(a)), (.93 * np.cos(a + .1), .03, .93 * np.sin(a + .1))]), [.07, .05, .02], '625c51', .04)
    s.rough(.02, 6, 3, 3); return done(s, 24000, '2a2822')
@piece
def meganeura():
    s = rock('77736b', 19, h=1.6, w=1.0); C = '2b2523 satin'; s.tube([(0, 1.12, .03), (0, .86, .04), (0, .22, .0)], [.075, .06, .022], C, .01); s.ball((0, 1.22, .05), (.08, .07, .05), C)
    for q in (-1, 1):
        s.ball((q * .06, 1.25, .07), .04, '120e0c gloss')
        for y, dy, l in ((1.08, .16, .92), (.95, -.12, .86)):
            sh = Sheet(-1.05, .5, 1.05, 1.6, 300); sh.blob([(0, y), (q * l * .5, y + dy * .6 + .07), (q * l, y + dy), (q * l * .85, y + dy - .1), (q * l * .4, y - .1)]); s.plate(sh, .04, .02, 'a89f8c', .004)
            for k in range(7): s.rod((0, y - .01 * k, .06), (q * l * (.98 - .07 * k), y + dy + .02 - k * .035, .06), .006, C)
            for k in range(12): x = l * (.15 + .065 * k); s.rod((q * x, y + dy * x / l + .04, .062), (q * x, y + dy * x / l - .08, .062), .0045, C)
    return done(s, 26000, '15110f')
@piece
def crinoids_of_crawfordsville():
    s = rock('a39a86', 21, h=1.95); C = 'd3c7aa'
    for x0, x1, y, z in ((-.4, -.45, 1.1, .7), (.05, .0, 1.35, 1.), (.5, .5, .95, .8)):
        spine_of(s, [(x0 * .5, .15, .02), (x0, .5, .03), (x1, y, .04)], 34, [.02 * z, .024 * z], C); s.ball((x1, y + .04, .05), (.07 * z, .08 * z, .06), C, .01)
        for i in range(9): a = (i - 4) * .17; s.tube(curve([(x1, y + .08, .06), (x1 + .3 * z * np.sin(a), y + .24 * z, .06), (x1 + .34 * z * np.sin(a * 1.1), y + .5 * z, .03)]), [.018, .014, .005], C if i % 2 else 'c0b392', .003)
    return done(s, 28000)
def skeleton(s, spine, n, r, h, col, ribs, legs, skull, side=1.):
    """A beast lying on its side: spine from neck to tail, ribs (first, last, length), legs as lists of points, skull as (points, radii)."""
    P, T = spine_of(s, spine, n, r, col, (0, 1, 0), h)
    a, b, l = ribs
    for i in range(a, b): p = P[i]; m = l * np.sin(np.pi * (i - a + 1.5) / (b - a + 2)); s.tube(curve([p, p + (.03, -m * .55, .08), p + (.07, -m, .05)]), [.012, .012, .006], col)
    for q in legs:
        c = [np.array(v) for v in q]
        for u, v, w in zip(c[:-1], c[1:], (.034, .028, .02, .014)): s.tube([u, (u + v) / 2, v], [w * 1.35, w, w * 1.25], col, .004)
        for k in (-1, 0, 1): s.rod(c[-1], c[-1] + (.07 + .02 * k, .035 * k - .02, 0), .011, col, rb=.004)
    s.tube(curve(skull[0]), skull[1], col, .01, flat=.6); return P
B = 'd9c9a3 satin'
@piece
def dimetrodon():
    s = rock('8a4f3a', 23, w=1.1, h=1.7); P = skeleton(s, [(.62, .86, .05), (.3, .74, .05), (-.25, .72, .05), (-.7, .42, .03), (-1.0, .3, .02)], 40, [.032, .036, .03, .01], [.03, .03, .02], B, (5, 21, .34), [[(.38, .66, .07), (.44, .42, .09), (.34, .24, .08)], [(-.3, .62, .07), (-.16, .4, .09), (-.3, .24, .08)]], ([(.62, .9, .06), (.76, .94, .07), (1.0, .84, .06)], [.09, .1, .045]))
    for i in range(2, 23): m = .72 * np.sin(np.pi * (i + 1) / 25) ** .7; s.rod(P[i], P[i] + (.10 * (11 - i) / 11, m, -.01), .011, B, rb=.005)
    s.ball((.74, .97, .12), .03, '3a2018', cut=True); return done(s, 28000)
@piece
def helicoprion():
    s = rock('6f6a63', 25, h=1.8); a = np.linspace(0, 2.9 * TAU, 150); r = .1 + .55 * (a / a[-1]) ** 1.15; s.tube([(q * np.cos(-t), .92 + q * np.sin(-t), .03) for q, t in zip(r, a)], np.linspace(.03, .085, 150), '4d443b satin', .01)
    for i, (q, t) in enumerate(zip(r[::2], a[::2])):
        z = .035 + .11 * i / 75; c = np.array((q * np.cos(-t), .92 + q * np.sin(-t), .06)); u = np.array((np.cos(-t), np.sin(-t), 0)); s.tube([c, c + u * z * 1.25], [z * .42, .005], 'c9b892 gloss', flat=.45)
    return done(s, 30000)
@piece
def coelophysis_of_ghost_ranch():
    s = rock('9a5540', 27, w=1.1, h=1.7); skeleton(s, [(.12, 1.42, .05), (.42, 1.34, .05), (.5, 1.05, .05), (.2, .86, .05), (-.3, .84, .05), (-.72, 1.1, .04), (-.86, 1.45, .03)], 58, [.02, .024, .028, .024, .007], [.02, .025, .015], B, (18, 32, .24), [[(.24, .78, .07), (.4, .6, .08), (.5, .68, .08)], [(-.12, .8, .07), (.12, .56, .09), (-.14, .36, .08), (.02, .22, .06)], [(-.16, .8, .02), (-.34, .54, .04), (-.12, .4, .03)]], ([(.14, 1.44, .06), (-.02, 1.42, .06), (-.24, 1.32, .06)], [.055, .06, .025])); s.ball((-.01, 1.45, .11), .022, '3a1c14', cut=True); return done(s, 28000)
@piece
def petrified_log():
    s = Piece((-1.05, -.02, -.62), (1.05, 1.2, .62), .014); s.lathe([(.5, -.9), (.54, -.3), (.52, .3), (.55, .9)], '6b4632', p=(0, .56, 0), turn=(0, 0, 90), wave=lambda a, y: .03 * np.sin(a * 5) + .012 * np.sin(a * 17 + y * 4)); s.box((1.0, .56, 0), (.12, .7, .7), None, cut=True, turn=(0, 0, 4))
    ink = [tint(c)[:3] for c in ('d9a441', 'b23a2a', 'e8dcc4', '7c4a78', '3f5f78', 'c8622f')]
    def f(x, y, z, n, c, ao):
        r = np.hypot(y - .56, z) + .04 * noise(x, y, z, 3, 2); k = (r * 16 + 2 * noise(x, y, z, 2, 5)).astype(int) % 6; m = np.clip(n[:, 0] * 3 - 1.4, 0, 1)[:, None]; c[:, :3] += (np.array(ink)[k] - c[:, :3]) * m; c[:, 3] = np.maximum(c[:, 3], m[:, 0] * .45); return c
    s.coat(f); s.rough(.012, 7, 3); return done(s, 24000)
@piece
def sophie_the_stegosaurus():
    s = Piece((-1.5, -.02, -.35), (1.4, 1.5, .4), .014); s.box((0, .03, 0), (1.35, .03, .3), '3a342e', r=.01)
    P = skeleton(s, [(1.0, .5, 0), (.7, .68, 0), (.2, .98, 0), (-.25, .98, 0), (-.8, .66, 0), (-1.35, .66, 0)], 50, [.026, .036, .042, .03, .012], [.04, .06, .03], B, (10, 26, .4), [[(.5, .74, .14), (.56, .42, .16), (.5, .1, .14)], [(-.2, .92, .13), (-.1, .5, .15), (-.2, .1, .13)], [(.5, .74, -.14), (.44, .42, -.16), (.52, .1, -.14)], [(-.2, .92, -.13), (-.24, .5, -.15), (-.14, .1, -.13)]], ([(1.0, .5, 0), (1.14, .46, 0), (1.32, .38, 0)], [.05, .055, .025]))
    for i in range(17):
        p = P[2 + i * 2]; m = .09 + .2 * np.sin(np.pi * (i + 1) / 18) ** 1.4; z = .05 * (-1) ** i; sh = Sheet(p[0] - .3, p[1], p[0] + .3, p[1] + .7, 200); sh.blob([(p[0] - m * .3, p[1] + .05), (p[0] - m * .72, p[1] + m * .9), (p[0] - m * .1, p[1] + m * 1.75), (p[0] + m * .62, p[1] + m * .9), (p[0] + m * .3, p[1] + .05)]); s.plate(sh, z, .012, 'c7b48a satin', .01)
    for x in (-1.12, -1.27):
        for q in (-1, 1): s.rod((x, .68, 0), (x - .1, .92, q * .24), .024, B, .01, .004)
    return done(s, 34000)
@piece
def pterodactylus():
    s = rock('d3c099', 29, h=1.75); C = '7a4d2c satin'; skeleton(s, [(.1, 1.2, .04), (.02, 1.02, .04), (.05, .8, .04), (.0, .5, .03)], 26, [.02, .024, .02, .007], [.01, .01], C, (8, 18, .12), [[(.02, .56, .05), (.16, .4, .05), (.06, .22, .04)], [(.02, .56, .05), (-.16, .42, .05), (-.08, .22, .04)]], ([(.1, 1.24, .05), (-.02, 1.3, .06), (-.46, 1.22, .05)], [.05, .055, .012]))
    for q in (-1, 1):
        s.tube([(.04, .98, .04), (q * .3, .84, .05), (q * .5, 1.12, .05)], [.026, .024, .02], C); c = curve([(q * .5, 1.12, .05), (q * .66, 1.42, .05), (q * .8, 1.05, .04), (q * .84, .5, .03)], 6); s.tube(c, np.linspace(.02, .006, len(c)), C)
        for k in range(3): s.rod((q * .5, 1.12, .05), (q * (.44 - .04 * k), 1.24 + .02 * k, .05), .008, C, rb=.003)
    return done(s, 26000, '5a3a20', .25)
@piece
def mesolimulus_and_its_last_walk():
    s = rock('d2c29c', 31, h=1.95, w=.8); C = '6e4a2e satin'; s.ball((.12, 1.5, .03), (.26, .22, .09), C); s.ball((.1, 1.27, .03), (.19, .17, .07), '7c5636 satin', .01); s.rod((.09, 1.14, .04), (.02, .86, .02), .018, C, rb=.004); s.tube(curve([(-.1, 1.5, .05), (.12, 1.62, .13), (.34, 1.5, .05)]), .014, '8a6442 satin')
    for i in range(14):
        y = .12 + i * .06; x = -.2 + .26 * (i / 14) ** 1.5
        for q in (-1, 1): s.tube([(x + q * .13, y, .0), (x + q * .2, y + .03, .0)], .013, '9c8560', .004, cut=True)
        s.ball((x, y, .0), (.012, .04, .02), '9c8560', cut=True)
    return done(s, amt=.2)
@piece
def plesiosaur_of_lyme_regis():
    s = rock('6c6f72', 33, w=1.1, h=1.75); C = '2f2a27 satin'; P, T = spine_of(s, [(.62, 1.52, .04), (.8, 1.2, .05), (.5, .95, .05), (.1, .84, .05), (-.4, .72, .05), (-.92, .5, .02)], 62, [.016, .024, .034, .036, .01], C, (0, 1, 0), [.01, .02, .03, .02])
    for i in range(30, 46):
        for q in (-1, 1): m = .24 * np.sin(np.pi * (i - 28) / 19); s.tube(curve([P[i], P[i] + (.0, q * m * .7, .05), P[i] + (.03, q * m, .02)]), [.013, .012, .006], C)
    for x, y, q, a in ((.3, .9, 1, .5), (.24, .84, -1, .4), (-.42, .76, 1, -.4), (-.46, .68, -1, -.5)):
        d = np.array((np.sin(a), q * np.cos(a), 0)); w = np.array((d[1], -d[0], 0)); o = np.array((x, y, .05)) + d * .12; s.tube([o, o + d * .15], [.05, .06], C, .01)
        for j in range(8):
            for k in range(-2, 3):
                if abs(k) * 2 + j < 11: s.ball(o + d * (.2 + j * .042) + w * k * .032 * (1 - j * .07), (.018, .018, .014), C)
    s.tube([(.62, 1.54, .05), (.54, 1.6, .06), (.4, 1.6, .05)], [.05, .055, .025], C, .01, flat=.6); return done(s, 34000, '121110')
@piece
def claw_of_baryonyx():
    s = Piece((-.8, -.02, -.3), (.8, 1.9, .3), .012); c = curve([(-.42, .3, 0), (-.34, .8, 0), (-.02, 1.35, 0), (.5, 1.72, 0)]); s.tube(c, curve([.25, .25, .17, .01], 8), '4a3626 satin', flat=.55); s.ball((-.48, .22, 0), (.26, .24, .15), '5e4733', .08); s.ball((-.7, .1, 0), (.18, .2, .3), None, cut=True)
    for q in (-1, 1): s.tube(c[3:-4] + np.array((0, 0, q * .13)) * np.linspace(1, .3, len(c) - 7)[:, None], .014, '2b1e14', .01, cut=True)
    s.rough(.006, 8, 3); return done(s, 14000)
@piece
def archaefructus():
    s = rock('cdb98d', 37); C = '5c4326'
    for x, a in ((0, 0), (-.05, -.42), (.05, .45)):
        p = np.array((x, .5, .02)); d = np.array((np.sin(a), np.cos(a), 0)); e = p + d * (1.05 if a == 0 else .85); s.tube([(0, .15, .02), p, e], [.016, .013, .006], C)
        for k in range(12):
            q = p + d * (.42 + k * .045); w = np.array((d[1], -d[0], 0)) * (-1) ** k; s.tube([q, q + w * .06 + d * .05], [.007, .018], '71552f', .004)
        for k in range(5):
            q = p + d * (.02 + k * .08); w = np.array((d[1], -d[0], 0)) * (-1) ** k
            for m in range(-2, 3): s.tube([q, q + w * .14 + d * (.02 + m * .045)], [.009, .004], C)
    return done(s, 22000, '6a4f2a', .25)
def fish(s, p, l, col, turn=0, big=False, k=.045):
    with s.at(p, (0, 0, turn), l):
        P, _ = spine_of(s, [(.36, .02, .02), (0, .02, .025), (-.4, 0, .02)], 30, [.014, .013, .008], col, (0, 1, 0)); s.tube(curve([(.34, .02, .02), (.42, .0, .025), (.52, -.015, .02)]), [.1, .085, .03], col, .01, flat=.4); s.ball((.44, .03, .05), .02, '1b120c', cut=True)
        for i in range(1, 28): m = .15 * np.sin(np.pi * (i + 4) / 34); s.rod(P[i], P[i] + (-.035, m, -.005), .005, col, rb=.0025); s.rod(P[i], P[i] + (-.045, -m, -.005), .005, col, rb=.0025)
        for q in (-1, 1): [s.rod((-.4, 0, .02), (-.56, q * (.05 + j * .032), .01), .006, col, rb=.003) for j in range(5)]
        for j in range(6): s.rod((-.02 - j * .025, .13, .015), (-.08 - j * .02, .2 - .012 * j, .01), .005, col, rb=.002); s.rod((.27, -.1, .02), (.16 - .01 * j, -.17 + .012 * j, .015), .005, col, rb=.002)
@piece
def fish_within_a_fish():
    s = rock('c4ad7c', 39, w=1.35, h=1.35); fish(s, (.05, .7, 0), 2.1, '6b4526 satin'); fish(s, (.1, .62, .035), .95, '3f2716 satin', 184); return done(s, 40000, '4a3018', .25)
@piece
def shoal_of_green_river():
    s = rock('d9c69a', 41, w=1.05, h=1.6)
    for x, y, t, l in ((-.4, 1.25, 8, .75), (.4, 1.2, -6, .7), (-.05, .92, 4, .8), (-.5, .62, -10, .68), (.45, .7, 12, .72), (.05, .36, -3, .75)): fish(s, (x, y, .03), l, '5a3a1e satin', t)
    return done(s, 44000, '6a4a28', .2)
@piece
def mosquito_in_baltic_amber():
    s = Piece((-.85, -.02, -.4), (.85, 1.5, .45), .012); s.ball((0, .75, 0), (.72, .68, .24), 'd98a1f gloss'); s.rough(.05, 1.6, 6, 2); C = '2a1608 gloss'; s.put(lambda x, y, z: np.sqrt((x / .56) ** 2 + ((y - .75) / .52) ** 2) - 1 + (z < .16) * 9, (-.56, .23, .16), (.56, 1.27, .4), 'e9a63a gloss', .01, cut=True); z = .19
    s.tube(curve([(.02, .82, z), (-.1, .72, z), (-.3, .58, z)]), [.05, .045, .015], C); s.ball((.08, .88, z), (.07, .06, .05), C); s.ball((.17, .93, z), .04, C); s.rod((.19, .92, z), (.36, .8, z), .008, C)
    for q in (0, 1): s.tube(curve([(.05, .9, z), (-.18, 1.0 + .06 * q, z), (-.42, .92 + .13 * q, z)]), [.012, .035, .01], 'b8741c gloss', flat=.3); s.rod((.18, .95, z), (.34, 1.02 + .06 * q, z), .005, C)
    for i in range(6): x = .06 - i * .03; s.tube([(x, .84, z), (x + .14 - .07 * i, .66 - .02 * (i % 2), z), (x + .18 - .1 * i, .4, z)], .008, C)
    return s, 20000
@piece
def megalodon_tooth():
    s = Piece((-.85, -.02, -.3), (.85, 1.75, .3), .012); sh = Sheet(-.8, 0, .8, 1.7, 300); sh.blob([(0, .04), (.26, .45), (.52, .98), (.6, 1.12), (0, 1.02), (-.6, 1.12), (-.52, .98), (-.26, .45)]); s.plate(sh, 0, .02, '5b5f63 gloss', puff=.13)
    ro = Sheet(-.8, .8, .8, 1.7, 300); ro.blob([(-.68, 1.1), (-.62, 1.5), (-.3, 1.52), (0, 1.38), (.3, 1.52), (.62, 1.5), (.68, 1.1), (.3, 1.05), (0, .93), (-.3, 1.05)]); s.plate(ro, 0, .05, '8c7a60', .02, puff=.12)
    for i in range(44):
        t = i / 43
        for q in (-1, 1): s.ball((q * np.interp(t, [0, .4, 1], [.03, .27, .59]), .08 + t * 1.0, 0), .014, '6b6f73 gloss')
    return done(s, 16000, '2c2a28')
@piece
def smilodon_of_la_brea():
    s = Piece((-.9, -.02, -.55), (.95, 1.5, .6), .013); C = '5a3a20 satin'; s.ball((-.2, .95, 0), (.52, .36, .3), C); s.ball((.4, .88, 0), (.4, .27, .22), C, .12); s.tube(curve([(-.7, 1.05, 0), (-.3, 1.32, 0), (.2, 1.18, 0)]), .03, C, .06)
    for q in (-1, 1):
        s.ball((.2, 1.0, q * .24), (.14, .13, .12), '1f120a', .03, cut=True); s.tube(curve([(.5, .74, q * .19), (.12, .72, q * .4), (-.38, .82, q * .34)]), [.05, .05, .04], C, .03)
        s.tube(curve([(.6, .78, q * .13), (.66, .48, q * .13), (.56, .12, q * .12)]), curve([.075, .06, .008], 8), 'c9a56c gloss', .01, flat=.6); s.tube(curve([(-.4, .7, q * .3), (.0, .36, q * .24), (.56, .36, q * .1)]), [.06, .08, .06], C, .03)
        s.rod((-.38, .68, q * .3), (-.36, .9, q * .32), .05, C, .03); [s.rod((.1 + k * .11, .42, q * (.21 - .03 * k)), (.12 + k * .11, .54, q * (.2 - .03 * k)), .035, 'c9a56c gloss', .01, .01) for k in range(3)]
    s.ball((.78, .92, 0), (.09, .1, .11), '1f120a', .02, cut=True); [s.rod((.76, .68, z), (.77, .56, z), .022, 'c9a56c gloss', rb=.008) for z in (-.06, -.02, .02, .06)]; s.rough(.008, 7); return done(s, 26000, '170d06')
@piece
def taung_child():
    s = Piece((-.75, -.02, -.7), (.75, 1.5, .8), .013); C = 'b59468 satin'; s.ball((0, 1.0, -.12), (.44, .42, .5), 'a08058'); s.ball((0, .72, .2), (.34, .42, .34), C, .08); s.ball((0, .48, .42), (.24, .2, .22), C, .06)
    for q in (-1, 1): s.ball((q * .15, .86, .48), (.105, .1, .16), '35230f', .02, cut=True); s.ball((q * .28, .68, .34), (.1, .08, .1), C, .05); s.tube(curve([(q * .28, .62, .1), (q * .27, .3, .16), (0, .2, .48)]), [.06, .075, .08], C, .03)
    s.ball((0, .66, .58), (.055, .07, .1), '35230f', .015, cut=True); s.tube(curve([(-.2, .36, .42), (0, .36, .63), (.2, .36, .42)]), .012, '3f2a14', cut=True)
    for i in range(9): a = (i - 4) * .3; s.ball((.2 * np.sin(a), .4, .4 + .22 * np.cos(a)), (.026, .04, .025), 'e6d6b0 gloss'); s.ball((.2 * np.sin(a), .32, .4 + .21 * np.cos(a)), (.026, .035, .025), 'e6d6b0 gloss')
    s.rough(.008, 7); return done(s, 22000, '3c2812')
@piece
def vertebra_of_titanoboa():
    s = Piece((-.95, -.02, -.6), (.95, 1.55, .65), .013); C = '6a5844 satin'; s.ball((0, .5, 0), (.42, .4, .45), C); s.ball((0, .5, .5), (.3, .28, .16), '35281c', .03, cut=True); s.tube([(-.75, .82, 0), (0, .9, .02), (.75, .82, 0)], [.13, .2, .13], C, .1); s.ball((0, .86, .1), (.13, .11, .7), '241a11', .02, cut=True)
    s.box((0, 1.2, -.08), (.06, .26, .24), C, .08, .04)
    for q in (-1, 1): s.ball((q * .66, .82, .18), (.18, .1, .16), C, .04); s.ball((q * .52, .48, .06), (.13, .15, .15), C, .06); s.rod((q * .3, 1.0, .1), (q * .6, .92, -.3), .06, C, .05)
    s.rough(.012, 6); return done(s, 18000)
@piece
def laetoli_footprints():
    s = Piece((-1, -.05, -.32), (1, 2.05, .3), .013); slabstone(s, [(-.8, .02), (.8, .0), (.86, 1.0), (.8, 1.95), (-.82, 1.98), (-.87, .9)], -.08, .14, '9c948a', .012, 43, .01)
    for i in range(7):
        for x, z in ((-.3, .8), (.28, 1.)):
            q = -1 if i % 2 else 1; X = x + q * .1 * z; y = .22 + i * .255; s.ball((X, y - .06 * z, .1), (.045 * z, .055 * z, .07), '7d756b', .015, cut=True); s.ball((X + q * .008, y + .05 * z, .1), (.055 * z, .06 * z, .055), '7d756b', .02, cut=True); [s.ball((X + (k - 2) * .024 * z, y + (.125 - .012 * abs(k - 2 + q)) * z, .1), .017 * z, '7d756b', cut=True) for k in range(5)]
    return done(s, 24000, '4c463e', .2)

# ---------------------------------------------------------------- relics
def gems(s, pts, z, r=.035, seed=0, setting=GOLD):
    for i, p in enumerate(pts): s.ring((*p, z), r * 1.15, r * .28, setting); s.ball((*p, z), (r, r, r * .7), GEMS[(i + seed) % 4])
def cup(s, prof, col, knop, wall=.03): s.lathe(prof, col, wall=0); y = max(p[1] for p in prof); r = prof[-1][0]; s.ball((0, y + .02, 0), (r - wall, y - knop, r - wall), '5b4420 metal', cut=True); s.ring((0, y - .01, 0), r - wall * .4, wall * .7, GOLD, turn=(90, 0, 0))
def aged(s, n, dirt='2d2114', amt=.3): s.rough(.004, 9); s.patina(amt, 6, 4, dirt, .6); return s, n
def book(s, board, page, spine='4a2c1a', gap=.0):
    """An open book leaning back, for drawing on: returns the place of the two pages."""
    s.box((0, .8, -.09), (.98, .72, .03), board, r=.02); s.rod((0, .1, -.08), (0, 1.5, -.08), .05, spine, .02)
    for q in (-1, 1): s.put(lambda x, y, z: np.maximum(np.maximum(np.abs(y - .8) - .67, np.abs(x - q * .47) - .465), np.maximum(-z - .06, z - (.03 + .11 * np.exp(-((np.abs(x) - .2) / .26) ** 2) * smooth(0, .12, np.abs(x))))) * .8, (-.95, .12, -.07), (.95, 1.48, .16), page)
def write(sh, cols, lines, y0, y1, r, w=.012, v=255):
    for x0, x1 in cols:
        for i in range(lines):
            y = y1 - (y1 - y0) * i / (lines - 1); x = x0
            while x < x1 - .02: d = r.uniform(.03, .1); sh.line([(x, y), (min(x1, x + d), y)], w, v); x += d + .022
@piece
def ketef_hinnom_scrolls():
    s = Piece((-1.05, -.02, -.4), (1.05, 1.15, .45), .012); C = 'a8a59c metal'; sh = Sheet(-.95, .05, .25, 1.1, 300); r = np.random.default_rng(4); write(sh, [(-.82, .12)], 13, .22, .95, r, .01)
    s.put(lambda x, y, z: np.maximum(np.maximum(np.abs(z - .03 * np.sin(x * 9) - .015 * np.sin(y * 13)) - .014, np.abs(x + .35) - .53 - .03 * np.sin(y * 21)), np.abs(y - .58) - .47 - .02 * np.sin(x * 17)) * .8, (-.95, .05, -.1), (.25, 1.12, .1), C); s.press(sh, .006, '4c4a45', -.1)
    a = np.linspace(0, 5 * TAU, 90)
    s.put(lambda x, y, z: np.maximum(np.abs((np.hypot(x - .65, z) - .04 - .028 * (np.arctan2(z, x - .65) / TAU + .5)) % .028 - .014) - .009 + 9 * (np.hypot(x - .65, z) > .19), np.abs(y - .5) - .42), (.45, .08, -.2), (.86, .92, .2), C); return aged(s, 22000, '3a372f', .4)
@piece
def ankh_of_thutmose_iv():
    s = Piece((-.6, -.02, -.2), (.6, 2.05, .2), .011); C = '2e93a8 gloss'; s.box((0, .5, 0), (.09, .5, .06), C, r=.03); s.box((0, .5, 0), (.12, .48, .04), C, .03, .03); s.box((0, 1.06, 0), (.46, .1, .06), C, .02, .03); s.ring((0, 1.52, 0), .3, .085, C, .03, sq=(1, 1.35))
    sh = Sheet(-.5, 0, .5, 1.2, 400); [sh.rect(-.05, .12, .05, .9), sh.rect(-.4, 1.02, .4, 1.1)]; g = Sheet(-.5, 0, .5, 1.2, 400)
    for i in range(6): y = .82 - i * .13; g.hoop((0, y), .025, .009); g.line([(-.03, y - .05), (.03, y - .05)], .009); g.line([(0, y - .05), (.0, y - .085)], .009)
    g.line([(-.38, 1.06), (.38, 1.06)], .01); s.press(g, .012, '123c4a', .02); return aged(s, 14000, '15404a', .3)
@piece
def piprahwa_urn():
    s = Piece((-.75, -.02, -.75), (.75, 1.85, .75), .014); C = 'a39a82 satin'; s.lathe([(.3, 0), (.34, .05), (.55, .25), (.64, .5), (.62, .8), (.5, 1.0)], C); s.lathe([(.53, 1.0), (.56, 1.03), (.55, 1.08), (.36, 1.22), (.12, 1.3), (.07, 1.4), (.13, 1.46), (.15, 1.55), (.06, 1.64), (.02, 1.74)], '968d75 satin')
    for y, r in ((.3, .575), (.8, .625), (1.055, .56)): s.ring((0, y, 0), r, .01, '5e5644', turn=(90, 0, 0), cut=True)
    sh = Sheet(-.6, .8, .6, 1.02, 400); write(sh, [(-.45, .45)], 2, .87, .94, np.random.default_rng(3), .016); s.press(sh, .012, '4b4433', .2); return aged(s, 12000, '4b4433')
@piece
def gundestrup_cauldron():
    s = Piece((-1.05, -.02, -1.05), (1.05, 1.15, 1.05), .015); C = 'b0a994 metal'; s.lathe([(.25, 0), (.6, .1), (.85, .3), (.94, .5), (.95, 1.0)], C, wall=.05); s.ring((0, 1.0, 0), .93, .045, 'c4b88f metal', turn=(90, 0, 0)); s.ring((0, .48, 0), .935, .03, 'c4b88f metal', turn=(90, 0, 0))
    for i in range(8):
        a = i * TAU / 8 + .2
        with s.at((0, 0, 0), (0, np.degrees(a), 0)):
            s.ball((0, .8, .94), (.075, .1, .07), C, .02); s.ball((0, .64, .95), (.12, .09, .05), C, .03); [s.tube(curve([(q * .08, .66, .97), (q * .2, .62, .95), (q * .22, .84, .93)]), [.03, .026, .03], C, .01) for q in (-1, 1)]; [s.ball((q * .028, .82, 1.0), .012, '2a2418') for q in (-1, 1)]; s.ball((0, .88, .95), (.085, .04, .06), 'c9a24b gold', .01); s.rod((.37, .52, .87), (.37, .97, .87), .022, 'c4b88f metal')
    return aged(s, 30000, '4a4130', .35)
@piece
def magdala_stone():
    s = Piece((-1, -.02, -.75), (1, 1.05, .8), .013); C = 'c7b592'; s.box((0, .5, 0), (.85, .38, .6), C, r=.03); [s.box((x, .1, z), (.14, .1, .12), C, .02, .02) for x in (-.68, .68) for z in (-.45, .45)]; sh = Sheet(-.85, .12, .85, .88, 400)
    for q in (-1, 1): sh.rect(q * .68 - .05, .2, q * .68 + .05, .76); sh.rect(q * .68 - .09, .74, q * .68 + .09, .8); sh.bend([(q * .42, .22), (q * .5, .36), (q * .4, .5), (q * .44, .6)], .05); sh.dot((q * .42, .34), .09, ry=.12)
    sh.line([(0, .22), (0, .72)], .035); [(sh.bend([(-d, .72), (-d * .8, .52), (0, .4), (d * .8, .52), (d, .72)], .028)) for d in (.1, .19, .28)]; sh.line([(-.3, .73), (.3, .73)], .03); sh.poly([(-.12, .2), (.12, .2), (0, .32)]); s.press(sh, -.035, 'd6c6a4', .3)
    top = Sheet(-.8, -.55, .8, .55, 300); [top.hoop((0, 0), r, .03) for r in (.36, .2)]; [top.dot(pol(.28, i * TAU / 6), .06) for i in range(6)]; top.dot((0, 0), .07); w, P = s.slab((-.8, .8, -.55), (.8, .95, .55), 0); s.d[w] -= (top.at(P[0], P[2]) * .02 * (np.abs(s.d[w]) < .08)).astype(np.float32); return aged(s, 26000, '6d5a3b')
@piece
def holy_chalice_of_valencia():
    s = Piece((-.75, -.02, -.6), (.75, 1.8, .6), .013); s.lathe([(.5, 0), (.5, .05), (.36, .22), (.14, .32)], '6b2d1c gloss'); s.lathe([(.14, .3), (.08, .4), (.075, .62), (.15, .7), (.15, .78), (.075, .86), (.09, 1.05)], GOLD); s.lathe([(.1, 1.03), (.28, 1.1), (.41, 1.28), (.45, 1.62)], '8a3a22 gloss', wall=.035)
    [s.tube(curve([(q * .08, .95, 0), (q * .42, .92, 0), (q * .5, 1.2, 0), (q * .4, 1.42, 0)]), .025, GOLD) for q in (-1, 1)]
    for i in range(4):
        with s.at((0, 0, 0), (0, i * 90, 0)): s.tube(curve([(0, .32, .15), (0, .2, .4), (0, .03, .52)]), .025, GOLD); [s.ball((0, y, z), .022, 'f0ece0 gloss') for y, z in ((.28, .27), (.19, .43), (.08, .53))]; s.ball((0, .14, .485), .035, GEMS[i % 3])
    s.ring((0, .03, 0), .5, .03, GOLD, turn=(90, 0, 0)); s.patina(.4, 7, 4, '2b0f0a', .3); return s, 20000
def seated(s, col, robe, y=0., z=1., halo=None):
    """A figure in the lotus seat."""
    with s.at((0, y, 0), z=z):
        s.tube(curve([(-.5, .12, .05), (-.25, .1, .3), (.1, .14, .34), (.42, .12, .2)]), [.12, .13, .11, .1], col, .05); s.tube(curve([(.5, .12, .05), (.25, .1, .28), (-.1, .16, .3)]), [.12, .13, .1], col, .05); s.ball((0, .16, 0), (.42, .16, .26), col, .06); s.tube(curve([(0, .15, 0), (0, .5, 0), (0, .8, 0)]), [.2, .19, .22], robe, .06, flat=.75); s.tube([(-.25, .84, 0), (.25, .84, 0)], .09, robe, .06)
        for q in (-1, 1): s.tube(curve([(q * .28, .82, 0), (q * .4, .5, .06), (q * .2, .3, .24), (0, .27, .3)]), [.085, .07, .055, .05], col, .02)
        s.rod((0, .85, 0), (0, 1.0, .01), .07, col, .03); s.ball((0, 1.12, .02), (.13, .165, .14), col, .02); s.ball((0, 1.28, 0), (.07, .07, .07), robe, .02); [s.ball((q * .13, 1.07, 0), (.025, .08, .03), col, .01) for q in (-1, 1)]; [s.box((q * .05, 1.13, .15), (.03, .006, .02), '2a2018') for q in (-1, 1)]; s.ball((0, 1.09, .16), (.018, .04, .02), col, .01); s.box((0, 1.04, .15), (.03, .006, .015), '4a2a20')
def lotus(s, y, r, h, col, n=16):
    s.lathe([(r * .86, y), (r * .8, y + h)], col)
    for i in range(n): a = i * TAU / n; s.ball((r * .84 * np.cos(a), y + h * .5, r * .84 * np.sin(a)), (.06, h * .5, .1), col, .01, turn=(0, -np.degrees(a), 0))
@piece
def kanishka_casket():
    s = Piece((-.75, -.02, -.75), (.75, 2.0, .75), .013); C = '7e6a40 metal'; s.lathe([(.55, 0), (.57, .04), (.54, .1), (.54, .72), (.58, .76)], C); s.lathe([(.6, .76), (.6, .84), (.5, .9), (.2, .94)], '8c7748 metal'); lotus(s, .92, .4, .06, C)
    for i in range(10): a = i * TAU / 10; s.ball((.55 * np.cos(a), .42, .55 * np.sin(a)), (.05, .13, .05), C, .02); s.ball((.57 * np.cos(a), .58, .57 * np.sin(a)), .045, C, .01); b = a + TAU / 20; s.tube(curve([(.55 * np.cos(a), .24, .55 * np.sin(a)), (.58 * np.cos(b), .36, .58 * np.sin(b)), (.55 * np.cos(a + TAU / 10), .24, .55 * np.sin(a + TAU / 10))]), .024, 'a08a54 metal', .01)
    seated(s, C, '8c7748 metal', .96, .62); s.disc((0, 1.67, -.06), .17, .015, 'a08a54 metal')
    for q in (-1, 1): s.tube([(q * .42, .95, 0), (q * .4, 1.2, 0), (q * .4, 1.38, 0)], [.09, .06, .07], C, .02); s.ball((q * .4, 1.48, 0), .065, C, .01); s.tube([(q * .36, 1.34, .02), (q * .28, 1.24, .1), (q * .24, 1.34, .12)], .025, C, .01)
    return aged(s, 30000, '22331f', .45)
@piece
def codex_sinaiticus():
    s = Piece((-1.1, -.02, -.2), (1.1, 1.65, .3), .013); s.fine = True; book(s, '6a4a30', 'e2d2ab'); r = np.random.default_rng(8); sh = Sheet(-.95, .1, .95, 1.5, 420); write(sh, [(q * .47 + .215 * k - .41, q * .47 + .215 * k - .235) for q in (-1, 1) for k in range(4)], 34, .24, 1.38, r, .011); s.press(sh, .001, '5a3a22', 0); s.patina(.3, 3, 4, '8a6a3a', .3); return s, 9000
@piece
def seven_branched_sword():
    s = Piece((-.45, -.02, -.12), (.45, 2.1, .12), .009); C = '4f4a44 metal'; s.box((0, 1.05, 0), (.055, .8, .022), C, r=.015); s.rod((0, 1.84, 0), (0, 2.04, 0), .05, C, .01, .004); s.box((0, .16, 0), (.035, .15, .02), '3a3029')
    for i in range(3):
        for q in (-1, 1): y = .55 + i * .38 + (.16 if q > 0 else 0); s.tube(curve([(q * .03, y, 0), (q * .2, y + .04, 0), (q * .24, y + .16, 0), (q * .23, y + .34, 0)]), [.035, .038, .034, .006], C, .01, flat=.5)
    sh = Sheet(-.1, .3, .1, 1.8, 500); r = np.random.default_rng(2)
    for i in range(20): y = .42 + i * .066; [sh.line([(r.uniform(-.026, 0), y + r.uniform(-.02, .02)), (r.uniform(0, .026), y + r.uniform(-.02, .02))], .006) for _ in range(4)]
    s.press(sh, .004, 'e0b040 gold', 0); return aged(s, 14000, '6a3a20', .5)
def cross(s, w, arm, up, down, col, flare=0., y=1.2, half=.045):
    """A cross about (0, y), its arms widening toward their ends."""
    sh = Sheet(-arm - .1, y - down - .1, arm + .1, y + up + .1, 300); a, b = w, w + flare
    sh.poly([(-a, 0 + y), (-b, y + up), (b, y + up), (a, y)]); sh.poly([(-a, y), (-b, y - down), (b, y - down), (a, y)]); [sh.poly([(0, y - a), (q * arm, y - b), (q * arm, y + b), (0, y + a)]) for q in (-1, 1)]; s.plate(sh, 0, half, col, soft=.015); return sh
def foot(s, col=GOLD, y=.0, h=.36): s.lathe([(.36, y), (.35, y + .04), (.16, y + .12), (.06, y + h * .55), (.05, y + h)], col); s.ball((0, y + h * .7, 0), (.09, .06, .09), col, .01)
def spots(arm, up, down, y, n=4):
    out = [(q * arm * (k + .6) / n, y) for q in (-1, 1) for k in range(n)] + [(0, y + up * (k + .6) / n) for k in range(n)]; m = int(n * down / up); return out + [(0, y - down * (k + .6) / m) for k in range(m)]
@piece
def cross_of_justin_ii():
    s = Piece((-.8, -.02, -.4), (.8, 2.0, .4), .012); foot(s); cross(s, .075, .55, .55, .85, 'c9ab6a gold', .09, 1.3); pts = spots(.55, .55, .85, 1.3, 5); gems(s, pts, .05, .032); s.disc((0, 1.3, .04), .13, .03, SILVER, soft=.02); s.disc((0, 1.3, .07), .09, .02, 'd7b661 gold')
    for x in (-.38, -.2, .2, .38): s.rod((x, 1.17, 0), (x, 1.06, 0), .006, GOLD); s.ball((x, 1.0, 0), (.03, .055, .03), GEMS[2])
    for a, b in (((-.62, 1.3), 0), ((.62, 1.3), 0), ((0, 1.9), 0)): s.ball((*a, 0), .04, GOLD)
    return aged(s, 24000)
@piece
def bell_of_saint_patrick():
    s = Piece((-.65, -.02, -.5), (.65, 1.6, .5), .013); C = '6b5a45 metal'; f = lambda g: (lambda x, y, z: np.maximum(np.maximum(np.maximum(np.abs(x) - (.42 - .1 * y / 1.25) + g, np.abs(z) - (.33 - .13 * y / 1.25) + g), y - 1.25 + g), -y - (.1 if g else 0)) * .95)
    s.put(f(0), (-.45, 0, -.35), (.45, 1.25, .35), C); s.put(f(.05), (-.45, -.1, -.35), (.45, 1.25, .35), '3a2f24', cut=True); s.tube(curve([(-.2, 1.22, 0), (-.17, 1.42, 0), (.17, 1.42, 0), (.2, 1.22, 0)]), .04, C, .02); s.box((-.12, .6, .33), (.012, .7, .03), '40352a', cut=True)
    for y in (.15, .4, .65, .9, 1.1): s.ball((-.06, y, .33 - .1 * y), (.03, .03, .02), '8a744f metal'); s.ball((.36 - .05 * y, y, .2), .025, '8a744f metal')
    s.rough(.018, 4, 5, 3); s.patina(.7, 4, 3, '4a2c18', .5); return s, 16000
def insular(sh, q, r):
    """A carpet page: frame, knots and a ringed cross."""
    x = q * .47; sh.rect(x - .38, .2, x + .38, 1.4); sh.rect(x - .33, .25, x + .33, 1.35, 0)
    for i in range(6):
        for j in range(10): c = (x - .275 + i * .11, .305 + j * .11); sh.hoop(c, .06, .013, 150)
    sh.rect(x - .06, .34, x + .06, 1.26, 255); sh.rect(x - .24, .86, x + .24, .98, 255); sh.dot((x, .92), .15, 255); sh.dot((x, .92), .09, 90)
def gospel(ink, bright, frame, seed):
    s = Piece((-1.1, -.02, -.2), (1.1, 1.65, .3), .013); s.fine = True; book(s, '5a3420', 'e4d5b0'); r = np.random.default_rng(seed); sh = Sheet(-.95, .1, .95, 1.5, 420); insular(sh, -1, r); g = np.asarray(sh.im)
    for lo, hi, col in ((200, 256, frame), (120, 200, bright), (60, 120, ink)): m = Sheet(-.95, .1, .95, 1.5, 420); m.im = Image.fromarray(((g >= lo) & (g < hi)).astype('u1') * 255); s.press(m, .001, col, 0)
    t = Sheet(-.95, .1, .95, 1.5, 420); write(t, [(.3, .82)], 20, .26, 1.3, r, .02); s.press(t, .001, '3a2416', 0); i = Sheet(-.95, .1, .95, 1.5, 420); i.bend([(.16, 1.36), (.12, .9), (.2, .4), (.26, .3)], .05); i.hoop((.19, 1.24), .08, .03); i.hoop((.17, .5), .05, .022); s.press(i, .001, bright, 0); s.patina(.25, 3, 4, '8a6a3a', .3); return s, 9000
@piece
def lindisfarne_gospels(): return gospel('2f6a5a', 'b5472f', '2c4f86', 3)
@piece
def book_of_kells(): return gospel('6a3a78', '2f7f6a', 'c98a22', 5)
@piece
def aleppo_codex():
    s = Piece((-1.1, -.02, -.2), (1.1, 1.65, .3), .013); s.fine = True; book(s, '3f2a1c', 'cdb283'); r = np.random.default_rng(9); sh = Sheet(-.95, .1, .95, 1.5, 420); write(sh, [(q * .47 + .28 * k - .4, q * .47 + .28 * k - .17) for q in (-1, 1) for k in range(3)], 24, .3, 1.36, r, .018); write(sh, [(q * .47 - .4, q * .47 + .4) for q in (-1, 1)], 2, .2, .23, r, .006); s.press(sh, .001, '2f1c10', 0)
    s.ball((.93, .16, .03), (.16, .3, .3), None, cut=True); s.coat(lambda x, y, z, n, c, ao: np.c_[c[:, :3] * (1 - .55 * smooth(.25, 0, np.abs(x - .95) + np.abs(y - .3) * .4))[:, None], c[:, 3]]); s.patina(.4, 3, 4, '5a3a1a', .4); return s, 9000
@piece
def st_cuthbert_gospel():
    s = Piece((-.75, -.02, -.25), (.75, 1.85, .3), .011); C = '6e1f1c satin'; s.box((.0, .9, 0), (.6, .82, .1), 'd9c9a0', r=.01); [s.box((0, .9, z), (.64, .86, .03), C, r=.025) for z in (-.11, .11)]; s.box((-.64, .9, 0), (.04, .86, .13), C, .02, .03); sh = Sheet(-.65, .05, .65, 1.75, 400)
    [sh.line(p, .014) for p in ([(-.52, .18), (.52, .18), (.52, 1.62), (-.52, 1.62), (-.52, .18)], [(-.44, .26), (.44, .26), (.44, 1.54), (-.44, 1.54), (-.44, .26)])]; sh.line([(0, .62), (0, .36)], .03); sh.bend([(0, .62), (0, .9), (0, 1.2)], .03); [sh.bend([(0, .7), (q * .26, .82), (q * .26, 1.05), (q * .08, 1.12), (q * .1, .98)], .03) for q in (-1, 1)]; [sh.dot((q * .13, .95), .045) for q in (-1, 1)]; sh.dot((0, 1.24), .05); [(sh.hoop((-.33 + .11 * k, y), .05, .013)) for y in (.38, 1.42) for k in range(7)]; s.press(sh, -.012, '8a3028 satin', .08); return aged(s, 14000, '260a08', .3)
@piece
def ardagh_chalice():
    s = Piece((-.85, -.02, -.8), (.85, 1.45, .8), .013); cup(s, [(.5, 0), (.5, .06), (.3, .16), (.15, .3), (.14, .44), (.34, .54), (.58, .8), (.64, 1.08), (.66, 1.3)], SILVER, .62); s.ring((0, 1.05, 0), .64, .035, GOLD, turn=(90, 0, 0)); s.ring((0, .37, 0), .15, .035, GOLD, turn=(90, 0, 0)); s.ring((0, .05, 0), .49, .035, GOLD, turn=(90, 0, 0))
    for q in (-1, 1): s.ring((q * .72, .92, 0), .1, .03, SILVER)
    for i in range(12): a = i * TAU / 12; s.ball((.68 * np.cos(a), 1.05, .68 * np.sin(a)), .035, GEMS[i % 2])
    s.disc((0, .84, .6), .11, .03, GOLD, turn=(-24, 0, 0)); s.ball((0, .84, .62), .035, GEMS[1]); return aged(s, 20000)
@piece
def monymusk_reliquary():
    s = Piece((-.95, -.02, -.45), (.95, 1.25, .5), .012); s.box((0, .34, 0), (.72, .3, .3), SILVER, r=.02); s.put(lambda x, y, z: np.maximum(np.maximum(np.abs(z) - (.33 - (y - .66) * .62), np.abs(x) - (.76 - (y - .66) * .3)), np.maximum(.64 - y, y - 1.08)) * .8, (-.8, .64, -.35), (.8, 1.08, .35), SILVER, .01); s.rod((-.6, 1.08, 0), (.6, 1.08, 0), .05, BRONZE, .01); [s.ball((x, 1.1, 0), (.09, .08, .07), BRONZE, .01) for x in (-.6, 0, .6)]
    for x, y, z, t in ((-.42, .34, .31, 0), (.42, .34, .31, 0), (0, .84, .25, -32)): s.box((x, y, z), (.12, .1, .02), GOLD, r=.01, turn=(t, 0, 0)); s.ball((x, y, z + .02), .035, GEMS[0])
    for x, y, z, t in ((0, .34, .31, 0), (-.4, .82, .26, -32), (.4, .82, .26, -32)): s.disc((x, y, z), .12, .02, GOLD, turn=(t, 0, 0)); s.ball((x, y, z + .02), .04, GEMS[1])
    [s.ring((q * .8, .6, 0), .07, .022, BRONZE) for q in (-1, 1)]; return aged(s, 18000)
@piece
def bell_of_king_seongdeok():
    s = Piece((-.8, -.02, -.8), (.8, 2.05, .8), .014); C = '5c6a55 metal'; s.lathe([(.62, 0), (.64, .1), (.66, .5), (.62, 1.0), (.5, 1.4), (.36, 1.52), (.1, 1.55)], C, wall=.07); [s.ring((0, y, 0), r, .03, '76856a metal', turn=(90, 0, 0)) for y, r in ((.08, .64), (1.35, .52))]
    for i in range(4):
        with s.at((0, 0, 0), (0, i * 90, 0)):
            s.box((0, 1.17, .56), (.19, .15, .025), '76856a metal', r=.01, turn=(-20, 0, 0)); [s.ball((x, y, .6 - (y - 1.1) * .35), .026, C) for x in (-.11, 0, .11) for y in (1.08, 1.17, 1.26)]
        with s.at((0, 0, 0), (0, i * 90 + 45, 0)): s.ball((0, .62, .65), (.1, .14, .03), '76856a metal', .01); s.ball((0, .8, .64), .045, '76856a metal', .01); s.tube(curve([(.08, .6, .65), (.2, .8, .63), (.12, 1.0, .61)]), [.02, .03, .006], '76856a metal')
    s.tube(curve([(-.28, 1.52, 0), (-.22, 1.78, 0), (.05, 1.88, 0), (.25, 1.72, 0), (.28, 1.54, 0)]), [.05, .06, .07, .06, .08], C, .02); s.rod((.0, 1.52, -.1), (0, 1.95, -.1), .06, C, .02); return aged(s, 24000, '23302a', .4)
@piece
def tassilo_chalice():
    s = Piece((-.6, -.02, -.6), (.6, 1.9, .6), .012); C = 'b98a3c gold'; cup(s, [(.38, 0), (.38, .05), (.2, .3), (.1, .5), (.16, .58), (.16, .68), (.1, .76), (.34, .96), (.46, 1.25), (.47, 1.75)], C, 1.0)
    for i in range(5):
        with s.at((0, 0, 0), (0, i * 72, 0)): s.ring((0, 1.38, .455), .17, .018, SILVER, sq=(.85, 1.2)); s.ball((0, 1.46, .455), (.05, .065, .035), SILVER, .01); s.ball((0, 1.3, .455), (.09, .09, .03), SILVER, .02); s.ring((0, .22, .25), .09, .012, SILVER, turn=(-30, 0, 0))
    for y, r in ((1.68, .47), (1.02, .37), (.05, .385)): s.ring((0, y, 0), r, .02, SILVER, turn=(90, 0, 0))
    return aged(s, 22000)
@piece
def derrynaflan_paten():
    s = Piece((-1.0, -.02, -.4), (1.0, 2.0, .4), .013)
    with s.at((0, .98, 0), (-10, 0, 0)):
        s.disc((0, 0, 0), .9, .04, SILVER, soft=.03); s.disc((0, 0, .08), .68, .07, 'a9acb0 metal', cut=True, soft=.03); s.ring((0, 0, .04), .8, .02, GOLD); s.ring((0, 0, .04), .7, .025, GOLD); s.ring((0, 0, .03), .9, .03, BRONZE)
        gems(s, [pol(.8, i * TAU / 24) for i in range(24)], .05, .04)
        for i in range(24): a = (i + .5) * TAU / 24; s.disc(pol(.8, a, .045), .045, .012, 'c9a040 gold')
    s.box((0, .06, -.1), (.35, .05, .2), '3a2a1c', r=.02); return aged(s, 24000)
@piece
def victory_cross():
    s = Piece((-.85, -.02, -.4), (.85, 2.05, .4), .012); foot(s); cross(s, .07, .62, .62, .8, GOLD, .05, 1.3)
    for a in ((-.64, 1.3), (.64, 1.3), (0, 1.94), (0, .48)): [s.disc((a[0] + .07 * np.cos(t) * 1.1, a[1] + .07 * np.sin(t) * 1.1, 0), .06, .045, GOLD, .01, .01) for t in (0, TAU / 3, TAU * 2 / 3)] if a[1] > .5 else None
    gems(s, spots(.6, .6, .75, 1.3, 5), .05, .036, 1); s.disc((0, 1.3, .04), .17, .03, 'b98a3c gold', soft=.02); s.ball((0, 1.3, .06), (.06, .06, .04), 'e8e4da gloss')
    for q in (-1, 1): s.rod((q * .4, 1.23, 0), (q * .4, 1.05, 0), .008, GOLD); s.tube([(q * .4 - .05, .92, 0), (q * .4, 1.04, 0), (q * .4 + .05, .92, 0)], .016, GOLD)
    return aged(s, 24000)
@piece
def holy_lance():
    s = Piece((-.4, -.02, -.2), (.4, 2.1, .2), .009); sh = Sheet(-.3, .4, .3, 2.1, 400); sh.blob([(0, 2.05), (.1, 1.75), (.13, 1.3), (.12, .95), (.05, .75), (-.05, .75), (-.12, .95), (-.13, 1.3), (-.1, 1.75)]); s.plate(sh, 0, .015, '6a6865 metal', puff=.03); s.box((0, 1.38, 0), (.02, .32, .1), None, cut=True); s.rod((0, 1.08, 0), (0, 1.7, 0), .012, '2c2a28 metal'); [s.ball((0, y, .02), .018, 'c9a24b gold') for y in (1.2, 1.38, 1.56)]
    s.box((0, 1.2, 0), (.145, .17, .045), GOLD, r=.03); s.tube([(0, .05, 0), (0, .8, 0)], [.085, .055], '6a6865 metal', .02); [s.tube(curve([(q * .1, .92, 0), (q * .17, .84, 0), (q * .1, .72, 0)]), [.03, .035, .015], '6a6865 metal', .01) for q in (-1, 1)]
    for y in np.arange(.2, .7, .035): s.ring((0, y, 0), .075 - .02 * (y - .2), .007, SILVER, turn=(90, 0, 0))
    t = Sheet(-.14, 1.02, .14, 1.38, 600); [t.line([(-.11, y), (.11, y)], .006) for y in (1.07, 1.33)]; t.text((0, 1.24), 'LANCEA', .045); t.text((0, 1.16), 'DOMINI', .045); s.press(t, .004, '6b4712', 0); return aged(s, 16000)
@piece
def cross_of_lothair():
    s = Piece((-.8, -.02, -.4), (.8, 2.05, .4), .012); foot(s); cross(s, .13, .55, .58, .82, GOLD, .0, 1.35); [s.box((x, y, 0), (.17 if x == 0 else .03, .03 if x == 0 else .17, .05), GOLD, .01) for x, y in ((0, 1.92), (0, .55), (-.55, 1.35), (.55, 1.35))]
    r = np.random.default_rng(3); pts = [(x + o, y) if x == 0 else (x, y + o) for x, y in spots(.52, .55, .8, 1.35, 5) for o in (-.075, .075)] + spots(.52, .55, .8, 1.35, 4)[1:]; gems(s, pts, .05, .026, 2)
    s.ball((0, 1.35, .05), (.13, .16, .04), 'd9c3a0 gloss'); s.ring((0, 1.35, .06), .14, .018, GOLD, sq=(1, 1.2)); s.ball((.01, 1.38, .085), (.05, .065, .02), '6a3f28 gloss'); s.ball((0, 1.27, .085), (.08, .05, .02), '6a3f28 gloss', .01); s.ball((0, .85, .055), (.06, .08, .03), '4f9a72 gloss'); return aged(s, 28000)
@piece
def hammer_of_skne():
    s = Piece((-.8, -.02, -.25), (.8, 1.95, .3), .011); C = 'c3c4c2 metal'; sh = Sheet(-.75, 0, .75, 1.6, 400); sh.poly([(-.66, .5), (0, .1), (.66, .5), (.6, .72), (.17, .8), (.14, 1.35), (-.14, 1.35), (-.17, .8), (-.6, .72)]); s.plate(sh, 0, .05, C, puff=.03, soft=.02); s.tube([(0, 1.35, 0), (0, 1.5, 0)], [.13, .1], C, .03); s.ball((0, 1.52, .05), (.17, .13, .13), C, .04); [s.ball((q * .075, 1.58, .15), .042, '2a2a2a gloss') for q in (-1, 1)]; [s.ring((q * .075, 1.58, .14), .05, .012, C) for q in (-1, 1)]; s.rod((0, 1.48, .15), (0, 1.36, .2), .035, C, .01, .015); s.ring((0, 1.76, 0), .11, .025, SILVER, turn=(0, 90, 0))
    g = Sheet(-.7, .1, .7, 1.4, 400); [g.hoop((q * (.12 + .15 * k), .5 + .03 * k), .055, .014) for q in (-1, 1) for k in range(4)]; g.hoop((0, .42), .09, .016); [g.hoop((0, .82 + .12 * k), .05, .014) for k in range(5)]; g.line([(-.56, .56), (0, .2), (.56, .56)], .014); s.press(g, -.014, 'dcdcd8 metal', 0); return aged(s, 18000, '2b2b2b', .35)
@piece
def chola_nataraja():
    s = Piece((-1.02, -.02, -.4), (1.02, 2.1, .4), .012); C = '5d6a48 metal'; lotus(s, 0, .5, .16, C, 18); s.ring((0, 1.12, -.04), .86, .03, C)
    for i in range(27): a = -np.pi / 2 + .32 + i * (TAU - .64) / 26; [s.tube([np.array(pol(.86, a, -.04)) + (0, 1.12, 0), np.array(pol(1.0, a + e, -.04)) + (0, 1.12, 0)], [.022, .007], C, .006) for e in (-.05, 0, .05)]
    s.tube(curve([(.05, .28, .02), (.12, .55, .06), (0, .84, 0)]), [.05, .07, .08], C, .02); s.tube([(.0, .84, 0), (.22, .86, .16), (-.06, .8, .22), (-.36, .92, .2)], [.085, .075, .055, .035], C, .02)
    s.tube(curve([(0, .82, 0), (.03, 1.0, 0), (0, 1.22, 0)]), [.1, .075, .13], C, .03, flat=.8); s.tube([(-.16, 1.27, 0), (.16, 1.27, 0)], .055, C, .03); s.rod((0, 1.27, 0), (0, 1.4, 0), .042, C, .01); s.ball((0, 1.5, .02), (.08, .105, .085), C, .01); s.lathe([(.085, 1.56), (.07, 1.68), (.02, 1.78)], C, .01)
    for q in (-1, 1): s.tube(curve([(q * .17, 1.27, 0), (q * .42, 1.22, .0), (q * .56, 1.44, .02)]), [.045, .036, .03], C, .01); s.tube(curve([(q * .15, 1.25, .03), (q * .34, 1.05, .1), (q * (.1 if q < 0 else .28), 1.18 if q > 0 else 1.02, .22), (q * (-.18 if q < 0 else .28), 1.34 if q > 0 else .98, .24)]), [.045, .036, .03, .026], C, .01); [s.tube(curve([(q * .06, 1.52, -.03), (q * .4, 1.52 + .07 * k, -.04), (q * .72, 1.44 + .1 * k, -.04)]), [.012, .01, .005], C) for k in range(-1, 4)]
    s.lathe([(.05, 0), (.02, .05), (.05, .1)], C, p=(.58, 1.46, .02)); [s.tube([(-.58, 1.46, .02), (-.58 + e, 1.6, .02)], [.025, .004], 'a08a3c gold') for e in (-.04, 0, .04)]; s.tube(curve([(-.3, .2, .05), (0, .24, .1), (.3, .2, .05)]), [.05, .08, .06], C, .01); s.ball((.36, .24, .07), .065, C, .01); return aged(s, 34000, '1f2a1c', .4)
@piece
def crosier_of_clonmacnoise():
    s = Piece((-.5, -.02, -.2), (.55, 2.1, .2), .01); C = '9c9a90 metal'; s.rod((0, 0, 0), (0, 1.5, 0), .055, '6a4d30 satin'); s.tube(curve([(0, 1.45, 0), (.0, 1.75, 0), (.16, 1.98, 0), (.36, 1.86, 0), (.38, 1.62, 0)]), [.065, .075, .08, .08, .065], C, .01, flat=.8); s.box((.38, 1.55, 0), (.075, .07, .065), GOLD, r=.02)
    c = curve([(0, 1.5, 0), (.0, 1.75, 0), (.16, 1.98, 0), (.36, 1.86, 0)], 12)
    for q in (-1, 1): s.tube([(p[0] + .035 * np.sin(i * .8), p[1] + .03 * np.cos(i * .8), q * .062) for i, p in enumerate(c)], .014, '2f2f2c metal')
    for y in (.08, .5, .95, 1.38): s.lathe([(.06, -.08), (.1, -.04), (.11, 0), (.1, .04), (.06, .08)], C, p=(0, y, 0)); s.ring((0, y, 0), .11, .014, GOLD, turn=(90, 0, 0)); [s.ball((.11 * np.cos(a), y, .11 * np.sin(a)), .02, GEMS[1]) for a in np.arange(0, TAU, TAU / 6)]
    s.rod((0, 0, 0), (0, -.01, 0), .06, BRONZE); return aged(s, 20000)
@piece
def cross_of_cong():
    s = Piece((-.8, -.02, -.4), (.8, 2.1, .4), .012); sh = Sheet(-.7, .5, .7, 2.05, 300); y = 1.35; sh.blob([(0, 2.0), (.13, 1.98), (.1, 1.75), (.12, 1.47), (.3, 1.44), (.54, 1.5), (.58, 1.35), (.54, 1.2), (.3, 1.26), (.12, 1.23), (.1, .9), (.13, .6), (0, .55), (-.13, .6), (-.1, .9), (-.12, 1.23), (-.3, 1.26), (-.54, 1.2), (-.58, 1.35), (-.54, 1.5), (-.3, 1.44), (-.12, 1.47), (-.1, 1.75), (-.13, 1.98)]); s.plate(sh, 0, .04, 'c9ab6a gold', soft=.015)
    k = Sheet(-.7, .5, .7, 2.05, 400); [k.hoop((x, z), .045, .011) for x, z in [(.2 + .08 * i, y + .035 * j) for i in range(5) for j in (-1, 1)] + [(-.2 - .08 * i, y + .035 * j) for i in range(5) for j in (-1, 1)] + [(.035 * j, y + .2 + .08 * i) for i in range(6) for j in (-1, 1)] + [(.035 * j, y - .2 - .08 * i) for i in range(8) for j in (-1, 1)]]; s.press(k, .01, '6a5426 metal', 0)
    s.ball((0, y, .05), (.1, .1, .08), 'dfe6ea gloss'); s.ring((0, y, .05), .11, .022, SILVER); gems(s, [(q * .56, y + o) for q in (-1, 1) for o in (-.1, 0, .1)] + [(o, 1.97) for o in (-.08, 0, .08)], .045, .022); s.lathe([(.05, 0), (.06, .2), (.11, .3), (.12, .36), (.05, .44), (.07, .58)], BRONZE); s.lathe([(.26, 0), (.24, .05), (.06, .1)], BRONZE); [s.ball((q * .07, .4, .06), .03, GEMS[1]) for q in (-1, 1)]; return aged(s, 28000)
@piece
def emerald_buddha():
    s = Piece((-.8, -.02, -.6), (.8, 2.1, .6), .013); J = '2f7d52 gloss'; lotus(s, 0, .66, .13, GOLD, 22); s.lathe([(.55, .12), (.5, .2), (.52, .25)], GOLD); lotus(s, .23, .56, .1, 'b98a3c gold', 20); seated(s, J, J, .33, 1.02)
    s.tube(curve([(-.24, 1.22, .12), (0, .98, .2), (.18, .7, .2)]), .05, GOLD, .01, flat=.5); s.tube(curve([(-.2, 1.24, .1), (0, 1.12, .21), (.2, 1.24, .1)]), .028, GOLD); s.lathe([(.13, 1.55), (.15, 1.58), (.1, 1.68), (.06, 1.78), (.03, 1.9), (.004, 2.05)], GOLD); [s.ring((0, y, 0), r, .012, GOLD, turn=(90, 0, 0)) for y, r in ((1.62, .125), (1.7, .09), (1.78, .06))]; [s.ring((q * .34, .92, .05), .075, .02, GOLD, turn=(80, 0, 0)) for q in (-1, 1)]; s.patina(.3, 5, 4, '0f3a26', .5); return s, 30000
@piece
def double_headed_serpent():
    s = Piece((-1.35, -.02, -.2), (1.35, 1.3, .25), .012); T = '2f9c98 gloss'; c = curve([(-1.02, .85, 0), (-.98, .4, 0), (-.75, .16, 0), (-.5, .4, 0), (-.42, .8, 0), (-.2, 1.0, 0), (0, .75, 0), (.2, 1.0, 0), (.42, .8, 0), (.5, .4, 0), (.75, .16, 0), (.98, .4, 0), (1.02, .85, 0)], 10); s.tube(c, .1, T, flat=.6)
    for q in (-1, 1):
        s.ball((q * 1.06, .98, 0), (.17, .15, .1), T, .03); s.tube(curve([(q * 1.04, 1.02, 0), (q * 1.2, 1.12, 0), (q * 1.28, 1.02, 0)]), [.06, .05, .02], T, .01); s.tube(curve([(q * 1.02, .86, 0), (q * 1.18, .8, 0), (q * 1.28, .86, 0)]), [.05, .045, .02], T, .01); s.ball((q * 1.2, .94, 0), (.1, .06, .12), 'c23a26 satin', .01, cut=True); s.ball((q * 1.05, 1.03, .08), .035, 'e8e0cc gloss'); s.ball((q * 1.05, 1.03, .105), .016, '1a1a1a gloss')
        for k in range(4): s.rod((q * (1.13 + k * .035), 1.02, .05), (q * (1.13 + k * .035), .95, .055), .013, 'f0ead8 gloss', rb=.003); s.rod((q * (1.13 + k * .035), .85, .05), (q * (1.13 + k * .035), .91, .055), .012, 'f0ead8 gloss', rb=.003)
    def tiles(x, y, z, n, col, ao): v = noise(x * 1.7, y * 1.7, z, 16, 3); w = noise(x, y, z, 9, 7); col[:, :3] *= (1 + .9 * v)[:, None]; col[:, :3] *= (1 - .55 * (np.abs(w) < .035))[:, None]; return col
    s.coat(tiles); return s, 26000
@piece
def golden_stool_of_asante():
    s = Piece((-1.05, -.02, -.6), (1.05, 1.4, .6), .014); s.box((0, .05, 0), (.72, .05, .4), GOLD, r=.02); s.put(lambda x, y, z: np.maximum(np.maximum(np.abs(y - (.98 + .34 * (x / .95) ** 2)) - .055, np.abs(x) - .95), np.abs(z) - .42) * .8, (-.95, .9, -.42), (.95, 1.4, .42), GOLD, .01); s.lathe([(.2, .1), (.16, .3), (.16, .75), (.24, .95)], 'b98a3c gold')
    for x in (-.5, .5):
        for z in (-.27, .27): s.box((x, .52, z), (.07, .45, .06), GOLD, .02, .02)
    for y in (.32, .52, .72): [s.disc((0, y, q * .17), .11, .015, 'e0b24a gold') for q in (-1, 1)]
    for q in (-1, 1): s.tube([(q * .85, 1.2, 0), (q * .9, .95, 0)], .012, GOLD); s.lathe([(.09, 0), (.08, .1), (.03, .2)], 'b98a3c gold', p=(q * .9, .76, 0)); s.lathe([(.06, 0), (.05, .08), (.02, .14)], 'b98a3c gold', p=(q * .78, .84, .3)); s.rod((q * .78, .97, .3), (q * .78, 1.18, .3), .009, GOLD)
    return aged(s, 20000, '4a3008', .3)

# ---------------------------------------------------------------- artifacts
@piece
def crown_of_nahal_mishmar():
    s = Piece((-.85, -.02, -.85), (.85, 1.35, .85), .013); C = '8a6a3e metal'; s.lathe([(.66, 0), (.6, .3), (.6, .55), (.66, .82)], C, wall=.05); [s.ring((0, y, 0), r, .035, C, turn=(90, 0, 0)) for y, r in ((.03, .65), (.42, .6), (.8, .655))]
    for i in range(6):
        with s.at((0, 0, 0), (0, i * 60 + 20, 0)):
            if i % 3 == 0: [s.box((q * .1, .98, .63), (.03, .18, .03), C, .01) for q in (-1, 1)]; s.box((0, 1.15, .63), (.18, .035, .04), C, .01); s.box((0, 1.0, .63), (.1, .02, .03), C, .01)
            elif i % 3 == 1: s.tube(curve([(0, .8, .63), (0, 1.0, .63), (0, 1.12, .72)]), [.05, .035, .03], C, .01); s.tube([(0, 1.12, .7), (0, 1.09, .82)], [.04, .01], C, .01); [s.tube(curve([(0, .98, .63), (q * .1, 1.03, .6), (q * .2, .94, .56)]), [.035, .03, .01], C, .01) for q in (-1, 1)]
            else: s.rod((0, .8, .63), (0, 1.12, .63), .035, C, .01); s.ball((0, 1.14, .63), .06, C, .01)
    k = Sheet(-.7, .05, .7, .8, 300); [k.line([(-.6 + .1 * i, .12), (-.55 + .1 * i, .36), (-.5 + .1 * i, .12)], .012) for i in range(12)]; [k.line([(-.6 + .1 * i, .5), (-.55 + .1 * i, .74), (-.5 + .1 * i, .5)], .012) for i in range(12)]; s.press(k, .012, '4a3820', .2); return aged(s, 24000, '2c5a48', .5)
@piece
def axe_of_tzi():
    s = Piece((-.75, -.02, -.2), (.75, 2.05, .2), .011); W = '6e4c2c'; s.tube(curve([(.1, .02, 0), (.04, .6, 0), (.0, 1.2, 0), (-.02, 1.72, 0)]), [.055, .05, .055, .08], W); s.tube([(-.04, 1.72, 0), (.24, 1.7, 0), (.42, 1.64, 0)], [.085, .075, .06], W, .03, flat=.8); sh = Sheet(.2, 1.35, .75, 1.95, 400); sh.poly([(.3, 1.71), (.56, 1.76), (.62, 1.8), (.66, 1.62), (.62, 1.45), (.55, 1.5), (.3, 1.58)]); s.plate(sh, 0, .025, 'a8703a metal', soft=.02)
    for i in range(9): x = .2 + i * .03; s.ring((x, 1.67, 0), .085 - .001 * i, .013, 'b09a6c', turn=(0, 90, 0), sq=(1, 1))
    s.ball((.47, 1.66, 0), (.05, .07, .05), '1d1610 satin', .02); s.rough(.006, 8); return aged(s, 14000, '2a1a0e', .4)
@piece
def sutton_hoo_helmet():
    s = Piece((-.7, -.02, -.75), (.7, 1.75, .75), .013); C = '77787a metal'; s.ball((0, 1.05, -.05), (.52, .6, .62), C); s.ball((0, 1.0, -.05), (.47, .55, .57), '2a2826', cut=True); s.box((0, .2, 0), (.8, .42, .9), None, cut=True)
    s.put(lambda x, y, z: np.maximum(np.abs(np.sqrt((x / .4) ** 2 + ((z + .1) / .66) ** 2) - 1) * .4 - .025, np.maximum(np.abs(y - .62) - .42, .16 - z)), (-.45, .2, .1), (.45, 1.05, .62), C, .02); [s.box((q * .5, .5, .02), (.03, .34, .18), C, .02, .02) for q in (-1, 1)]; s.box((0, .55, -.6), (.3, .25, .03), C, .02, .02, turn=(-12, 0, 0)); [s.ball((q * .17, .88, .56), (.12, .07, .2), '1c1a18', .01, cut=True) for q in (-1, 1)]
    for q in (-1, 1): s.tube(curve([(q * .03, 1.0, .62), (q * .17, 1.06, .57), (q * .34, .98, .42)]), [.035, .04, .028], 'b98a3c gold'); s.ball((q * .36, .97, .42), .04, GOLD); s.tube(curve([(q * .02, .6, .59), (q * .12, .57, .56), (q * .2, .6, .5)]), [.035, .03, .012], 'b98a3c gold')
    s.tube([(0, .98, .61), (0, .68, .63)], [.032, .055], 'b98a3c gold', .01); s.box((0, .5, .57), (.09, .012, .04), '2a1a14'); s.tube(curve([(0, 1.08, .6), (0, 1.55, .32), (0, 1.68, -.1), (0, 1.4, -.55), (0, 1.0, -.7)]), .04, 'a9a498 metal'); s.ball((0, 1.1, .62), (.05, .05, .05), GOLD)
    k = Sheet(-.6, .2, .6, 1.7, 300); [k.line([(-.6, y), (.6, y)], .012) for y in np.arange(.3, 1.7, .16)]; [k.line([(x, .2), (x, 1.7)], .012) for x in np.arange(-.48, .6, .16)]; s.press(k, .008, '3e3b36 metal', .0); return aged(s, 28000, '3a2414', .45)
@piece
def lewis_chessmen():
    s = Piece((-1.15, -.02, -.4), (1.15, 1.6, .45), .012); C = 'd9c79c satin'
    for x, k in ((-.72, 0), (0, 1), (.72, 2)):
        with s.at((x, 0, 0)):
            if k < 2:
                s.box((0, .38, -.08), (.27, .38, .2), C, r=.03); s.tube([(0, .4, .05), (0, .95, 0)], [.2, .17], C, .05); s.tube([(-.16, .9, .02), (.16, .9, .02)], .075, C, .04); [s.tube([(q * .1, .5, .2), (q * .11, .05, .22)], [.09, .07], C, .02) for q in (-1, 1)]; s.ball((0, 1.14, .04), (.125, .16, .13), C, .02); s.lathe([(.13, 1.24), (.145, 1.4)], C, .01); [s.rod((.13 * np.cos(a), 1.36, .13 * np.sin(a)), (.14 * np.cos(a), 1.48, .14 * np.sin(a)), .03, C, .01) for a in np.arange(0, TAU, TAU / 4)]
                if k == 0: s.box((0, .55, .27), (.3, .03, .035), C, .01); [s.tube(curve([(q * .2, .88, .02), (q * .27, .66, .12), (q * .14, .58, .26)]), .055, C, .02) for q in (-1, 1)]; s.ball((0, 1.0, .12), (.08, .1, .06), C, .02)
                else: s.tube(curve([(.2, .88, .02), (.27, .72, .14), (.12, 1.02, .19)]), .052, C, .02); s.tube(curve([(-.2, .88, .02), (-.27, .64, .12), (.0, .62, .24), (.2, .7, .18)]), .052, C, .02)
            else:
                s.lathe([(.25, 0), (.24, .08), (.19, .3), (.17, .9), (.1, 1.0)], C); s.ball((0, 1.1, .02), (.12, .15, .12), C, .02); s.lathe([(.14, 1.16), (.1, 1.3), (.01, 1.42)], C, .01); sh = Sheet(-.3, .2, .3, 1.1, 300); sh.blob([(0, .22), (.17, .6), (.2, .92), (0, 1.02), (-.2, .92), (-.17, .6)]); s.plate(sh, .2, .02, 'e3d3ac satin', soft=.01); s.box((0, .66, .225), (.012, .34, .012), 'a08a5c'); s.box((0, .78, .225), (.16, .012, .012), 'a08a5c'); s.rod((.24, .5, .12), (.24, 1.2, .1), .025, C, .01)
            [s.ball((q * .045, 1.17 if k < 2 else 1.12, .15 if k < 2 else .125), (.026, .022, .02), '3f2f1c') for q in (-1, 1)]; s.tube([(0, 1.15, .16), (0, 1.09, .185)] if k < 2 else [(0, 1.1, .13), (0, 1.06, .15)], [.015, .025], C, .01)
    return aged(s, 30000, '5f4724', .3)
@piece
def david_vases():
    s = Piece((-1.0, -.02, -.4), (1.0, 2.05, .4), .013); W = 'e6eaec gloss'
    for x in (-.52, .52):
        s.lathe([(.2, 0), (.22, .1), (.17, .3), (.18, .4), (.3, .75), (.33, .95), (.25, 1.12), (.14, 1.22), (.12, 1.45), (.15, 1.75), (.24, 1.98)], W, p=(x, 0, 0)); s.ball((x, 2.0, 0), (.2, .1, .2), W, cut=True); [s.tube(curve([(x + q * .12, 1.62, 0), (x + q * .24, 1.66, 0), (x + q * .22, 1.42, 0), (x + q * .12, 1.4, 0)]), .025, W, .01) for q in (-1, 1)]
    k = Sheet(-.95, .05, .95, 2.0, 400)
    for x in (-.52, .52): [k.line([(x - .4, y), (x + .4, y)], .012) for y in (.12, .3, .42, .58, 1.1, 1.24, 1.5, 1.72, 1.9)]; k.bend([(x - .3, .9), (x - .16, 1.02), (x - .02, .84), (x + .12, 1.0), (x + .28, .86)], .06); [k.line([(x - .24 + .09 * i, .93 + .06 * (-1) ** i), (x - .2 + .09 * i, .82 + .06 * (-1) ** i)], .014) for i in range(6)]; [k.bend([(x - .28 + .07 * i, .44), (x - .25 + .07 * i, .55), (x - .22 + .07 * i, .44)], .014) for i in range(8)]; [k.bend([(x - .12 + .06 * i, 1.75), (x - .09 + .06 * i, 1.88), (x - .06 + .06 * i, 1.75)], .012) for i in range(4)]; [k.dot((x + dx, y), .03) for dx, y in ((-.06, 1.6), (.06, 1.36), (-.1, .2), (.08, .21), (0, 1.32))]
    s.press(k, .001, '1f3f8f gloss', 0); return s, 22000
@piece
def galileos_telescope():
    s = Piece((-1.35, -.02, -.4), (1.35, 1.5, .4), .013); a = np.array((-1.2, .62, 0)); b = np.array((1.2, 1.18, 0)); d = (b - a) / np.linalg.norm(b - a); s.rod(a, b, .075, '7a4a2c satin'); s.rod(a - d * .06, a + d * .18, .06, '4a2c1a satin'); s.rod(b - d * .18, b + d * .05, .1, '5a2f1c satin')
    for t in (.09, .3, .5, .7, .9): p = a + (b - a) * t; s.rod(p - d * .02, p + d * .02, .085, GOLD)
    s.rod(b + d * .04, b + d * .12, .07, '1c1c1e gloss', cut=True); s.rod((0, .1, 0), (0, .83, 0), .035, '3a2a1c satin'); s.box((0, .05, 0), (.36, .05, .26), '3a2a1c satin', r=.02); s.box((0, .84, 0), (.09, .06, .11), BRONZE, r=.02, turn=(0, 0, 13)); return aged(s, 14000)
@piece
def harrisons_h4():
    s = Piece((-.85, -.02, -.3), (.85, 2.15, .3), .011); s.fine = True; s.disc((0, .88, 0), .85, .13, SILVER, soft=.08); s.disc((0, .88, .12), .74, .03, 'f0efe6 gloss', soft=.01); s.ring((0, .88, .13), .78, .025, SILVER); s.rod((0, 1.7, 0), (0, 1.86, 0), .06, SILVER, .02); s.ring((0, 1.98, 0), .13, .025, SILVER); k = Sheet(-.8, .1, .8, 1.7, 500); c = (0, .88)
    for i in range(60): a = i * TAU / 60; r0 = .66 if i % 5 else .63; k.line([(r0 * np.cos(a), .88 + r0 * np.sin(a)), (.69 * np.cos(a), .88 + .69 * np.sin(a))], .008)
    for i, t in enumerate(('XII', 'I', 'II', 'III', 'IIII', 'V', 'VI', 'VII', 'VIII', 'IX', 'X', 'XI')): a = np.pi / 2 - i * TAU / 12; k.text((.52 * np.cos(a), .88 + .52 * np.sin(a)), t, .12)
    [k.hoop(c, r, .006) for r in (.7, .61, .42)]; [k.bend([pol(.3, a) if 0 else (.2 * np.cos(a), .88 + .2 * np.sin(a)), (.32 * np.cos(a + .2), .88 + .32 * np.sin(a + .2)), (.38 * np.cos(a - .1), .88 + .38 * np.sin(a - .1))], .02) for a in np.arange(0, TAU, TAU / 12)]; s.press(k, .001, '1a1a1c', 0)
    s.rod((0, .88, .165), (.2, 1.16, .165), .016, '26324a metal'); s.rod((0, .88, .175), (-.36, 1.3, .175), .012, '26324a metal'); s.ball((0, .88, .17), .03, GOLD); s.patina(.2, 5, 3, '5a4a30', .4); return s, 14000
@piece
def stephensons_rocket():
    s = Piece((-1.3, -.02, -.5), (1.25, 1.9, .5), .013); Y = 'd9a528 satin'; s.rod((-.55, .82, 0), (.55, .82, 0), .29, Y); [s.ring((x, .82, 0), .29, .014, BRONZE, turn=(0, 90, 0)) for x in (-.5, -.17, .17, .5)]; s.box((-.76, .72, 0), (.22, .34, .3), 'b98028 metal', r=.03)
    s.tube([(.68, .82, 0), (.72, 1.1, 0), (.72, 1.72, 0)], [.13, .085, .085], 'e6e2d6 satin', .03); s.lathe([(.09, 1.7), (.14, 1.76), (.13, 1.84)], 'e6e2d6 satin', p=(.72, 0, 0)); [s.rod((.72 + .13 * np.cos(a), 1.82, .13 * np.sin(a)), (.72 + .16 * np.cos(a), 1.89, .16 * np.sin(a)), .015, 'e6e2d6 satin') for a in np.arange(0, TAU, TAU / 8)]
    s.box((-.05, .46, 0), (1.0, .035, .25), '2a2622 satin', r=.01); s.lathe([(.07, 0), (.07, .13), (.02, .19)], GOLD, p=(-.1, 1.08, 0)); s.box((.0, .05, 0), (1.15, .025, .42), '4a3a2a'); [s.box((0, .09, z), (1.15, .02, .02), IRON) for z in (-.33, .33)]
    for z in (-.33, .33):
        for x, r, n in ((.52, .36, 12), (-.72, .2, 10)): s.ring((x, .11 + r, z), r, .024, Y); s.ball((x, .11 + r, z), .05, Y); [s.rod((x, .11 + r, z), (x + r * np.cos(a), .11 + r + r * np.sin(a), z), .012, Y) for a in np.arange(0, TAU, TAU / n)]
        s.rod((-.5, 1.0, z * .98), (-.12, .8, z * .98), .07, '2a2622 metal'); s.rod((-.12, .8, z * 1.06), (.6, .6, z * 1.06), .016, SILVER)
    return aged(s, 34000, '241a10', .25)
@piece
def edisons_light_bulb():
    s = Piece((-.6, -.02, -.6), (.6, 2.0, .6), .012); s.lathe([(.5, 0), (.5, .1), (.42, .16)], '4a2e1c satin'); s.lathe([(.2, .15), (.2, .42), (.17, .46)], BRONZE); [s.ring((0, y, 0), .2, .014, GOLD, turn=(90, 0, 0)) for y in (.22, .3, .38)]; G = 'cfdde0 gloss'
    prof = curve([(.15, .46), (.2, .7), (.4, 1.05), (.42, 1.35), (.25, 1.65), (.07, 1.76), (.03, 1.86)], 8)
    for i in range(12): a = i * TAU / 12; s.tube([(r * np.cos(a), y, r * np.sin(a)) for r, y in prof], .0085, G)                          # glass, told by its highlights
    [s.ring((0, y, 0), r, .008, G, turn=(90, 0, 0)) for r, y in prof[::6]]; s.ball((0, 1.84, 0), (.03, .06, .03), G); s.lathe([(.1, .45), (.05, .6), (.04, .8), (.07, .9)], G); [s.rod((q * .035, .85, 0), (q * .08, 1.02, 0), .012, SILVER) for q in (-1, 1)]; s.tube(curve([(-.08, 1.02, 0), (-.2, 1.3, 0), (0, 1.52, 0), (.2, 1.3, 0), (.08, 1.02, 0)], 12), .016, 'ffb648 gloss'); return s, 26000
@piece
def enigma_machine():
    s = Piece((-1.0, -.02, -1.0), (1.0, 1.5, .95), .014); W = '6a4326 satin'; K = '1f1f20 satin'; s.box((0, .22, .05), (.8, .22, .8), W, r=.03); s.box((0, .44, .05), (.73, .03, .74), K, r=.01); s.box((0, .95, -.78), (.8, .55, .06), W, r=.03, turn=(-12, 0, 0)); s.box((0, .95, -.7), (.66, .42, .03), '2a2622', turn=(-12, 0, 0))
    for r, n in ((0, 9), (1, 8), (2, 9)):
        for i in range(n): x = (i - (n - 1) / 2) * .15; s.rod((x, .46, .3 + r * .15), (x, .53, .3 + r * .15), .045, SILVER); s.rod((x, .53, .3 + r * .15), (x, .545, .3 + r * .15), .037, '141414 gloss'); s.rod((x, .46, -.18 + r * .13), (x, .485, -.18 + r * .13), .045, 'e9dfae gloss')
    s.box((0, .5, -.45), (.68, .05, .16), K, r=.02); [s.disc((x, .53, -.45), .11, .035, SILVER, turn=(0, 90, 0)) for x in (-.26, -.02, .22)]; [s.ball((x + e, .64 - .0, -.45), .012, K) for x in (-.26, -.02, .22) for e in (-.03, .03)]
    for r in range(2): [s.ball((x, .3 - r * .14, .85), .024, '0f0f0f gloss') for x in np.linspace(-.62, .62, 11)]
    s.tube(curve([(-.5, .3, .86), (-.3, .1, .92), (.0, .16, .87)]), .016, '3a1a14'); s.tube(curve([(.12, .3, .86), (.3, .12, .92), (.5, .16, .87)]), .016, '3a1a14'); return aged(s, 34000, '120c08', .25)
@piece
def sputnik_1():
    s = Piece((-1.35, -.02, -1.3), (1.35, 1.6, .75), .016); s.ball((.45, .95, .2), .42, 'd6dadd metal'); s.ring((.45, .95, .2), .423, .012, '9a9ea2 metal', turn=(0, 60, 0)); s.box((.45, .05, .1), (.3, .05, .3), '2a2a2c', r=.02); s.rod((.45, .08, .15), (.45, .56, .18), .03, '2a2a2c metal')
    for y, z in ((.32, .16), (-.12, .3), (.3, -.2), (-.16, -.12)): a = np.array((.45, .95, .2)) + np.array((-.12, y, z)) * 1.1; e = a + np.array((-1.45, y * .7, z * 1.1 - .55)); s.tube([a, a + (e - a) * .12, e], [.035, .018, .009], SILVER)
    for i in range(18): a = i * TAU / 18; v = np.array((0, np.cos(a), np.sin(a))); v = rot(0, -30, 0) @ v; s.ball(np.array((.45, .95, .2)) + v * .425, .013, '7c8084 metal')
    return s, 18000
@piece
def apple_i():
    s = Piece((-1.05, -.02, -.65), (1.05, 1.75, .3), .012)
    with s.at((0, .85, 0), (-18, 0, 0)):
        s.box((0, 0, 0), (.98, .72, .02), '1f6b3f satin', r=.01); r = np.random.default_rng(6)
        for i in range(10):
            for j in range(4): s.box((-.86 + i * .15, -.12 + j * .19, .045), (.05, .028 if (i + j) % 3 else .05, .025), '1a1a1b satin', r=.006); [s.box((-.86 + i * .15 + e, -.12 + j * .19, .03), (.006, .05, .008), SILVER) for e in (-.035, 0, .035)]
        s.box((.0, -.42, .05), (.2, .06, .03), 'e8e4d8 gloss', r=.01); s.box((0, -.42, .08), (.05, .04, .01), GOLD); [s.rod((x, -.5, .02), (x, -.5, .22), .075, '2f5f8f satin') for x in (.55, .78)]; s.rod((.35, -.5, .02), (.35, -.5, .16), .055, '2f5f8f satin'); s.box((.86, .2, .1), (.05, .22, .09), '2a2a2c metal', r=.01); [s.box((-.5 + i * .035, -.62, .03), (.01, .06, .012), GOLD) for i in range(18)]
        k = Sheet(-.95, -.7, .95, .7, 400)
        for _ in range(70): x, y = r.uniform(-.9, .85), r.uniform(-.65, .6); d = r.uniform(.05, .3); k.line([(x, y), (x + d, y), (x + d + .04, y + .04)], .006)
        s.press(k, .0, '4f9a5f satin', -1.)
    s.box((0, .06, -.18), (.7, .06, .3), '5a3a22 satin', r=.02); [s.box((q * .5, .35, -.22), (.05, .3, .04), '5a3a22 satin', r=.01, turn=(-18, 0, 0)) for q in (-1, 1)]; return s, 36000
@piece
def apollo_11_command_module():
    s = Piece((-1.1, -.02, -1.1), (1.1, 1.85, 1.1), .016); s.lathe([(.7, .0), (.98, .14), (1.0, .24), (.62, 1.05), (.34, 1.5), (.3, 1.62)], '8f7f6c metal'); s.lathe([(.28, 1.6), (.26, 1.76), (.2, 1.78)], '5c564e metal'); s.ring((0, .24, 0), .985, .03, '4a3c30', turn=(90, 0, 0)); L = np.degrees(np.arctan2(.38, .81))
    s.box((0, .72, .8), (.25, .28, .03), '6d6154 metal', r=.03, turn=(-L, 0, 0)); s.disc((0, .82, .77), .08, .025, '15181c gloss', turn=(-L, 0, 0))
    for q in (-1, 1): 
        with s.at((0, 0, 0), (0, q * 42, 0)): s.box((0, .85, .73), (.1, .1, .03), '15181c gloss', r=.03, turn=(-L, 0, 0)); s.ring((0, .85, .75), .12, .014, SILVER, turn=(-L, 0, 0))
        with s.at((0, 0, 0), (0, q * 95, 0)): [s.disc((x, .42, .92), .05, .03, '2a2420', turn=(-L, 0, 0)) for x in (-.08, .08)]
    for i in range(12):
        with s.at((0, 0, 0), (0, i * 30 + 15, 0)): s.rod((0, .3, .985), (0, 1.45, .39), .008, '4a4036')
    s.coat(lambda x, y, z, n, c, ao: np.c_[c[:, :3] * (1 + .9 * noise(x * 3, y * .5, z * 3, 3, 4, 3) - .45 * smooth(.6, .1, y))[:, None], c[:, 3]]); s.rough(.006, 8); s.patina(.4, 4, 3, '2a1a10', .5); return s, 26000
@piece
def voyager_golden_record():
    s = Piece((-1.0, -.02, -.25), (1.0, 2.05, .25), .012); s.fine = True; s.disc((0, 1.02, 0), .95, .03, GOLD, soft=.01); k = Sheet(-.98, .05, .98, 2.0, 460); C = lambda x, y: (x, 1.02 + y)
    k.hoop(C(-.45, .38), .3, .01); k.hoop(C(-.45, .38), .06, .01); k.line([C(-.75, .7), C(-.4, .62), C(-.33, .5)], .012); k.line([C(-.75, .05), C(-.15, .05)], .008); [k.line([C(-.72 + .035 * i, .0), C(-.72 + .035 * i, -.04 - .02 * (i % 3))], .007) for i in range(17)]
    [k.line([C(-.42, -.4), C(-.42 + d * np.cos(a), -.4 + d * np.sin(a))], .007) for a, d in zip(np.linspace(0, TAU, 15)[:-1] + .2, (.32, .2, .3, .24, .33, .16, .28, .3, .22, .31, .18, .3, .26, .2))]
    k.line([C(.15, .62), C(.75, .62)], .008); k.bend([C(.15 + .03 * i, .5 + .06 * np.sin(i * 1.3)) for i in range(20)], .009); [k.line(p, .008) for p in ([C(.2, .1), C(.72, .1), C(.72, .36), C(.2, .36), C(.2, .1)], [C(.2, -.3), C(.72, -.3), C(.72, -.02), C(.2, -.02), C(.2, -.3)])]; [k.line([C(.24 + .03 * i, .13), C(.24 + .03 * i, .33)], .006) for i in range(16)]; k.hoop(C(.46, -.16), .1, .01); [k.hoop(C(x, -.55), .08, .009) for x in (.3, .62)]; k.line([C(.38, -.55), C(.54, -.55)], .008); k.hoop(C(0, 0), .92, .006)
    s.press(k, .008, '7a5210 gold', 0); s.box((0, .05, -.05), (.3, .05, .16), '2a2a2c', r=.02); return s, 12000

# ---------------------------------------------------------------- plain finds, for whatever a dig brings up
def find(f): ALL['find_' + f.__name__] = f; return f
def worn(s, n, dirt='33261a', amt=.45): s.rough(.012, 5, 7, 3); s.patina(amt, 5, 3, dirt, .7); return s, n
@find
def needle(): s = Piece((-.3, -.02, -.2), (.3, 2.05, .2), .01); s.tube(curve([(-.08, .02, 0), (.0, .7, 0), (.03, 1.4, 0), (.0, 1.95, 0)]), [.012, .06, .08, .06], 'cdb98d satin', flat=.7); s.ball((.0, 1.78, 0), (.028, .08, .2), None, cut=True); [s.box((.02, .7 + .07 * i, .07), (.06, .008, .03), '6a5432', cut=True) for i in range(9)]; return worn(s, 8000)
@find
def bowl(): s = Piece((-1, -.02, -1), (1, 1.05, 1), .014); s.lathe([(.35, 0), (.4, .06), (.7, .35), (.85, .7), (.88, .95)], 'b4683f', wall=.06); [s.ring((0, y, 0), r, .02, '3a2018', turn=(90, 0, 0)) for y, r in ((.88, .87), (.5, .78))]; k = Sheet(-.9, .5, .9, .9, 300); [k.line([(-.85 + .14 * i, .56), (-.78 + .14 * i, .8), (-.71 + .14 * i, .56)], .03) for i in range(13)]; s.press(k, .004, '3a2018', 0); s.ball((.72, .98, .42), (.22, .2, .24), None, cut=True); return worn(s, 14000)
@find
def jar(): s = Piece((-.75, -.02, -.75), (.75, 1.9, .75), .014); s.lathe([(.25, 0), (.3, .06), (.55, .5), (.62, .9), (.45, 1.3), (.22, 1.5), (.2, 1.7), (.27, 1.8)], 'a98b64', wall=.06); [s.tube(curve([(q * .24, 1.68, 0), (q * .55, 1.6, 0), (q * .55, 1.18, 0)]), .05, 'a98b64', .02) for q in (-1, 1)]; [s.ring((0, y, 0), r, .012, '6a5236', turn=(90, 0, 0)) for y, r in ((1.0, .6), (1.08, .57))]; s.tube([(.1, 1.5, .3), (.2, 1.1, .56), (.05, .7, .6)], .008, '3a2a1a', cut=True); return worn(s, 14000)
@find
def slab(): s = Piece((-.75, -.02, -.25), (.75, 1.95, .25), .012); s.box((0, .95, 0), (.62, .88, .09), '8e8676 satin', r=.06); k = Sheet(-.6, .1, .6, 1.8, 400); write(k, [(-.46, .46)], 13, .32, 1.6, np.random.default_rng(5), .028); s.press(k, .02, '3c362c', 0); s.ball((.62, 1.8, 0), (.24, .26, .3), None, cut=True); s.tube([(-.6, .7, .1), (-.2, .62, .1), (.1, .4, .1)], .008, '2c261e', cut=True); return worn(s, 12000)
@find
def crystal():
    s = Piece((-.75, -.02, -.6), (.75, 2.0, .6), .013); s.ball((0, .1, 0), (.6, .16, .45), '5a5560')
    for x, z, h, r, a in ((0, 0, 1.75, .2, 0), (-.28, .1, 1.1, .14, 14), (.3, .05, 1.25, .15, -13), (.12, .25, .8, .11, -5), (-.12, -.2, .9, .12, 8)):
        with s.at((x, .05, z), (0, 30, a)): s.put(lambda X, Y, Z, r=r, h=h: np.maximum(np.maximum(np.maximum(np.abs(X), np.abs(X * .5 + Z * .866)), np.abs(X * .5 - Z * .866)) - r * np.clip((h - Y) / (h * .22), 0, 1), np.maximum(-Y, Y - h)) * .8, (-r * 1.2, 0, -r * 1.2), (r * 1.2, h, r * 1.2), '6fd0e0 gloss')
    s.patina(.35, 4, 3, '2a5a8a', .4); return s, 9000
@find
def sickle(): s = Piece((-.9, -.02, -.2), (.9, 2.0, .2), .011); c = curve([(-.35, .75, 0), (-.5, 1.3, 0), (-.1, 1.8, 0), (.45, 1.6, 0), (.68, 1.15, 0)]); s.tube(c, curve([.08, .11, .12, .09, .006], 8), '5f7a5a metal', flat=.22); s.tube([(-.35, .8, 0), (-.28, .4, 0), (-.3, .05, 0)], [.06, .085, .075], '5a4028', .02); return worn(s, 9000, '2f5a45')
@find
def blade(): s = Piece((-.45, -.02, -.2), (.45, 2.0, .2), .011); k = Sheet(-.42, .4, .42, 2.0, 300); k.blob([(0, 1.96), (.2, 1.5), (.3, 1.0), (.2, .72), (.07, .6), (-.07, .6), (-.2, .72), (-.3, 1.0), (-.2, 1.5)]); s.plate(k, 0, .012, '67705a metal', puff=.05); s.rod((0, .55, 0), (0, 1.8, 0), .035, '67705a metal', .03, .01); s.tube([(0, .02, 0), (0, .7, 0)], [.085, .065], '67705a metal', .03); s.rod((0, .3, -.2), (0, .3, .2), .025, None, cut=True); s.ball((.3, 1.3, 0), (.07, .1, .2), None, cut=True); return worn(s, 9000, '3a5a44')
@find
def sword(): s = Piece((-.45, -.02, -.2), (.45, 2.0, .2), .011); s.box((0, 1.15, 0), (.1, .72, .025), '6a5a4c metal', r=.02); s.box((0, 1.9, 0), (.2, .12, .2), None, cut=True, turn=(0, 0, 28)); s.rod((0, .5, .03), (0, 1.8, .03), .018, '4a3c30 metal', cut=True); s.box((0, .42, 0), (.32, .05, .06), 'a8803c metal', r=.02); s.rod((0, .12, 0), (0, .42, 0), .05, '3f2c1c'); s.ball((0, .1, 0), (.1, .09, .07), 'a8803c metal'); return worn(s, 9000, '6a3a1c', .6)
@find
def hammer(): s = Piece((-.6, -.02, -.3), (.6, 1.95, .3), .012); s.tube([(0, .02, 0), (.02, .8, 0), (0, 1.75, 0)], [.075, .06, .065], '6a4a2c'); s.box((-.08, 1.55, 0), (.36, .15, .15), '55504a metal', .01, .04); s.tube([(.25, 1.55, 0), (.5, 1.5, 0)], [.13, .03], '55504a metal', .02); return worn(s, 9000, '6a3a1c')
@find
def gear():
    s = Piece((-1, -.02, -.25), (1, 2.05, .25), .013); C = '7a5c3a metal'; s.disc((0, 1, 0), .74, .09, C, soft=.02); [s.box((*pol(.82, a), 0) + np.array((0, 1, 0)), (.12, .075, .085), C, .01, .02, turn=(0, 0, np.degrees(a))) for a in np.arange(0, TAU - .5, TAU / 16)]; s.ring((0, 1, 0), .16, .07, C, .02)
    for i in range(5): a = i * TAU / 5; s.disc((.42 * np.cos(a), 1 + .42 * np.sin(a), 0), .16, .3, '3f2c1a', cut=True)
    s.disc((0, 1, 0), .09, .3, None, cut=True); return worn(s, 14000, '3f6a52')
@find
def lamp(): s = Piece((-.8, -.02, -.6), (.95, 1.6, .6), .013); C = '8f7440 metal'; s.lathe([(.3, 0), (.28, .05), (.1, .14), (.1, .3), (.42, .46), (.5, .66), (.36, .82), (.16, .88)], C); s.tube([(.38, .66, 0), (.7, .74, 0), (.86, .82, 0)], [.14, .1, .08], C, .04); s.ball((.86, .88, 0), (.05, .05, .05), '1f1810', cut=True); s.tube(curve([(-.4, .72, 0), (-.7, .9, 0), (-.62, 1.15, 0), (-.4, 1.0, 0)]), .035, C, .01); s.lathe([(.15, .88), (.1, .96), (.03, 1.04), (.05, 1.1), (.01, 1.16)], C); s.ball((.87, .98, 0), (.05, .13, .05), 'ffb648 gloss'); return worn(s, 12000, '3a5a40')
@find
def coin(): s = Piece((-1, -.02, -.2), (1, 2.0, .2), .012); C = '9a8a5a metal'; s.disc((0, 1, 0), .93, .07, C, soft=.03); k = Sheet(-.95, .05, .95, 1.95, 400); k.blob([(-.1, .45), (.3, .5), (.22, .72), (.36, .85), (.34, 1.02), (.44, 1.1), (.32, 1.3), (.2, 1.52), (-.12, 1.6), (-.4, 1.42), (-.42, 1.08), (-.24, .8)]); [k.dot((.82 * np.cos(a), 1 + .82 * np.sin(a)), .022) for a in np.arange(0, TAU, TAU / 40)]; k.line([(-.38, 1.32), (.24, 1.42)], .05, 90); k.dot((.16, 1.14), .03, 60); k.blur(.012); s.press(k, -.045, 'b8a670 metal', 0); s.ball((-.85, 1.6, 0), (.2, .16, .3), None, cut=True); return worn(s, 14000, '3a5a44')
@find
def idol():
    s = Piece((-.6, -.02, -.4), (.6, 1.95, .45), .013); C = 'a0896a satin'; s.tube(curve([(0, .1, 0), (0, .55, 0), (0, .95, 0), (0, 1.25, 0)]), [.3, .34, .24, .26], C, flat=.75); s.ball((0, 1.55, 0), (.24, .3, .22), C, .03); s.box((0, .06, 0), (.36, .06, .24), C, .02, .02)
    for q in (-1, 1): s.tube(curve([(q * .27, 1.18, .02), (q * .4, .9, .08), (q * .1, .78, .24)]), .06, C, .02); s.ball((q * .09, 1.6, .2), (.055, .035, .03), '2f2416', .01, cut=True)
    s.tube([(0, 1.62, .2), (0, 1.48, .25)], [.025, .04], C, .01); s.box((0, 1.38, .19), (.07, .014, .05), '2f2416', cut=True); [s.box((0, .3 + .07 * i, .24), (.26, .01, .05), '5a4a32', cut=True) for i in range(4)]; return worn(s, 12000)
@find
def bell(): s = Piece((-.75, -.02, -.75), (.75, 1.75, .75), .013); C = '6a7658 metal'; s.lathe([(.68, 0), (.62, .12), (.48, .45), (.42, .9), (.3, 1.15), (.08, 1.22)], C, wall=.06); [s.ring((0, y, 0), r, .022, C, turn=(90, 0, 0)) for y, r in ((.14, .615), (.2, .59), (.9, .42))]; s.ring((0, 1.36, 0), .15, .045, C, .01); s.rod((0, 1.0, 0), (.06, .06, 0), .03, '3a332a'); s.ball((.06, .06, .0), .09, '3a332a'); return worn(s, 12000, '2f5a48')
@find
def beads():
    s = Piece((-.9, -.02, -.4), (.9, 1.85, .4), .012); cols = ('d8c7a0 gloss', 'b0563a gloss', '3f8a8a gloss', 'e6dcc4 gloss')
    for i in range(30): a = np.pi / 2 + (i + .5) * TAU / 30; r = .05 + .035 * (1 - np.sin(a)) ; s.ball((.68 * np.cos(a), .98 + .72 * np.sin(a), .02 * (-1) ** i), (r, r, r * .8), cols[(i * 7) % 4])
    s.tube(curve([(0, .3, .02), (.02, .14, .05), (0, .0, .02)]), [.06, .1, .01], 'e6dcc4 gloss'); s.patina(.4, 5, 3, '4a3620', .6); return s, 14000
@find
def stone(): s = Piece((-.85, -.02, -.65), (.85, 1.35, .65), .013); s.ball((0, .65, 0), (.66, .6, .45), '6d675c satin'); r = np.random.default_rng(4); [s.ball(np.array(v) * (1.0, .95, .8) + (0, .65, 0), q, '8d8576 satin', .01, cut=True) for v, q in [((.95 * np.cos(a) * np.cos(b), .95 * np.sin(b), .95 * np.sin(a) * np.cos(b)), r.uniform(.34, .48)) for a, b in zip(r.uniform(0, TAU, 14), r.uniform(-.7, 1.2, 14))]]; return worn(s, 9000, '2c2820', .3)
@find
def sphere():
    s = Piece((-1, -.02, -1), (1, 2.0, 1), .015); s.ball((0, 1.02, 0), .78, '2a3440 metal'); [s.ring((0, 1.02, 0), .785, .02, '58e0d0 gloss', turn=t) for t in ((90, 0, 0), (40, 30, 0), (-35, 60, 0))]; [s.ball((.79 * np.cos(a) * .7, 1.02 + .79 * .714 * q, .79 * np.sin(a) * .7), .07, '9ff5ea gloss') for a in np.arange(0, TAU, TAU / 6) for q in (-1, 1)]; s.lathe([(.4, 0), (.36, .08), (.22, .16), (.26, .3)], '3a3f46 metal'); s.patina(.3, 5, 3, '10161c', .5); return s, 16000
@find
def fossil():
    s = rock('8a7f8c', 45, h=1.7); a = np.linspace(0, 3.1 * TAU, 160); r = .06 + .5 * (a / a[-1]) ** 1.3; P = [(q * np.cos(t), .85 + q * np.sin(t), .05) for q, t in zip(r, a)]; s.tube(P, np.linspace(.02, .1, 160), '4f7f86 satin', .006)
    for q, t in zip(r[20::4], a[20::4]): s.rod((q * .93 * np.cos(t), .85 + q * .93 * np.sin(t), .12), (q * 1.14 * np.cos(t), .85 + q * 1.14 * np.sin(t), .1), .012, 'a9d0c8 satin')
    e = np.array(P[-1]); [s.tube(curve([e, e + (.12, .12 + .06 * k, .02), e + (.16 + .07 * k, .34 - .05 * k, .0)]), [.03, .018, .006], '4f7f86 satin', .01) for k in range(5)]; return done(s, 26000, '2a2430')

# ---------------------------------------------------------------- the ages among the stars, with fossils and relics to match
@piece
def pioneer_plaque():
    s = Piece((-1.2, -.02, -.25), (1.2, 1.75, .25), .011); s.fine = True; s.box((0, .9, 0), (1.12, .74, .025), 'c79a3e gold', r=.02); s.box((0, .08, -.05), (.4, .07, .16), '2a2a2c', r=.02); k = Sheet(-1.12, .16, 1.12, 1.64, 460); c = (-.35, .92)
    for a, d in zip(np.linspace(0, TAU, 15)[:-1] + .15, (.4, .28, .5, .33, .46, .24, .42, .5, .3, .44, .26, .48, .36, .3)): k.line([c, (c[0] + d * np.cos(a), c[1] + d * np.sin(a))], .008)
    k.line([c, (.35, .92)], .007); [k.hoop((x, 1.48), .07, .009) for x in (-.9, -.6)]; k.line([(-.83, 1.48), (-.67, 1.48)], .008); [k.dot((-.95 + .17 * i, .3), r) for i, r in enumerate((.055, .014, .018, .02, .016, .04, .034, .026, .026, .012))]; k.bend([(-.44, .33), (-.2, .4), (.25, .42), (.6, .5)], .007)
    for x, h, q in ((.58, .92, 1), (.86, .84, 0)):
        k.hoop((x, .5 + h - .06), .055, .009); k.bend([(x - .1, .5 + h - .2), (x - .08, .95), (x - .09, .5)], .01); k.bend([(x + .1, .5 + h - .2), (x + .08, .95), (x + .09, .5)], .01); k.line([(x, .92), (x, .5)], .008); k.line([(x - .1, .5 + h - .2), (x + .1, .5 + h - .2)], .01)
        k.line([(x + .1, .5 + h - .2), (x + .15, .95)], .01); k.line([(x - .1, .5 + h - .2), (x - .19, 1.18), (x - .2, 1.36)] if q else [(x - .1, .5 + h - .2), (x - .14, .95)], .01)
    s.press(k, .008, '4a3210', 0); return s, 12000
@piece
def wow_signal_printout():
    s = Piece((-.95, -.02, -.3), (.95, 1.95, .35), .011); s.fine = True; f = lambda y: .05 * np.sin(y * 4.2) - .02
    s.put(lambda x, y, z: np.maximum(np.maximum(np.abs(z - f(y)) - .014, np.abs(x) - .82), np.abs(y - .98) - .92) * .8, (-.85, .04, -.12), (.85, 1.92, .12), 'e9ead8'); s.box((0, .05, -.04), (.5, .05, .2), '3a2a1c', r=.02)
    b = Sheet(-.82, .06, .82, 1.9, 460); [b.rect(-.82, y, .82, y + .07) for y in np.arange(.1, 1.9, .14)]; s.press(b, .001, 'c4dcc0', -.2); k = Sheet(-.82, .06, .82, 1.9, 460); r = np.random.default_rng(77)
    for i, y in enumerate(np.arange(.16, 1.86, .07)): [k.text((x, y), r.choice(list('1112  3 ')), .055) for x in np.arange(-.62, .7, .09)]
    for i, t in enumerate('6EQUJ5'): k.rect(-.4, 1.32 - i * .07, -.31, 1.39 - i * .07, 0); k.text((-.355, 1.35 - i * .07), t, .062)
    [k.dot((q * .77, y), .018) for q in (-1, 1) for y in np.arange(.14, 1.9, .1)]; s.press(k, .001, '2a2c30', -.2); w = Sheet(-.82, .06, .82, 1.9, 460); w.hoop((-.355, 1.17), .13, .016, ry=.27) if 'ry' in Sheet.hoop.__code__.co_varnames else w.bend([(-.355, 1.44), (-.22, 1.17), (-.355, .9), (-.49, 1.17), (-.355, 1.44)], .016)
    w.bend([(-.74, 1.62), (-.7, 1.48), (-.66, 1.58), (-.61, 1.48), (-.56, 1.64)], .018); w.hoop((-.49, 1.55), .045, .016); w.bend([(-.42, 1.62), (-.38, 1.48), (-.34, 1.58), (-.29, 1.48), (-.24, 1.64)], .018); w.line([(-.18, 1.68), (-.19, 1.54)], .018); w.dot((-.19, 1.49), .014); s.press(w, .001, 'c0281e', -.2); return s, 14000
@piece
def stardust_collector():
    s = Piece((-1.05, -.02, -.4), (1.05, 2.05, .4), .013)
    with s.at((0, 1.05, 0), (-8, 0, 0)):
        s.disc((0, 0, -.02), .92, .06, 'c9ccd0 metal', soft=.01)
        for i in range(-4, 5):
            for j in range(-4, 5):
                if np.hypot(i, j) < 4.3: s.box((i * .19, j * .19, .06), (.08, .08, .05), 'a9d4ee gloss', r=.012)
        r = np.random.default_rng(3); [s.rod((x, y, .12), (x + .03, y + .02, .05), .012, '3a3028', rb=.003) for x, y in r.uniform(-.55, .55, (14, 2))]; s.ring((0, 0, .03), .92, .03, SILVER)
    s.rod((0, .02, -.08), (0, .2, -.06), .07, '2a2a2c metal'); s.box((0, .04, -.08), (.35, .04, .2), '2a2a2c', r=.02); return s, 30000
@piece
def hubbles_var_plate():
    s = Piece((-.95, -.02, -.3), (.95, 2.0, .3), .011); s.fine = True; s.box((0, 1.05, 0), (.78, .9, .02), 'cfcdc4 gloss', r=.01); s.box((0, .08, 0), (.6, .08, .14), '4a2e1c satin', r=.02); k = Sheet(-.78, .15, .78, 1.95, 460); r = np.random.default_rng(23)
    for d, v in ((.3, 60), (.22, 100), (.14, 150), (.07, 230)): k.poly([(d * 1.6 * np.cos(a) * .8 - d * np.sin(a) * .3, 1.0 + d * 1.6 * np.cos(a) * .8 + d * np.sin(a) * .5) for a in np.linspace(0, TAU, 40)], v)
    k.blur(.03); [k.dot((x, y), q) for x, y, q in zip(r.uniform(-.7, .7, 150), r.uniform(.24, 1.86, 150), r.uniform(.004, .013, 150))]; s.press(k, .001, '2c2b2a', 0)
    w = Sheet(-.78, .15, .78, 1.95, 460); w.text((.42, 1.52), 'VAR!', .17); w.line([(.2, 1.36), (.2, 1.28)], .012); w.line([(.2, 1.2), (.2, 1.12)], .012); s.press(w, .001, 'b02a22', 0); n = Sheet(-.78, .15, .78, 1.95, 460); [n.line([(.02 + e, y - .035), (.02 + e, y + .035)], .01) for e, y in ((0, 1.2), (-.5, .7), (.45, .75))]; [n.text((.09 + e, y), 'N', .07) for e, y in ((0, 1.2), (-.5, .7), (.45, .75))]; s.press(n, .001, '1a2a5a', 0); return s, 12000
@piece
def holmdel_horn_antenna():
    s = Piece((-1.35, -.02, -.65), (1.3, 1.95, .65), .015); C = 'c6c4bb metal'
    horn = lambda g: (lambda x, y, z: np.maximum(np.maximum(np.maximum(np.abs(y - (.85 + .12 * (x + .7))) - (.07 + .27 * (x + .7)) + g, np.abs(z) - (.06 + .27 * (x + .7)) + g), -.75 - x + g), x - 1.0 + g) * .8)
    s.put(horn(0), (-.8, .2, -.6), (1.05, 1.75, .6), C, .01); s.box((.62, 1.3, 0), (.2, .5, .38), '3a3a38', cut=True); s.tube(curve([(.98, .55, 0), (1.1, .95, 0), (1.02, 1.35, 0), (.8, 1.62, 0)]), .04, C); [s.box((x, .87 + .12 * (x + .7), 0), (.018, .1 + .27 * (x + .7), .09 + .27 * (x + .7)), '9a988f metal') for x in (-.4, -.1, .2)]
    s.box((-.95, .85, 0), (.24, .22, .22), 'a89c86', r=.02); s.box((-.95, .9, .22), (.08, .07, .01), '2a3a44 gloss'); s.ring((-.55, .87, 0), .3, .03, '6a3a2a metal', turn=(0, 90, 0)); s.box((0, .06, 0), (1.15, .04, .42), '6a3a2a metal', r=.01)
    for x in (-.95, -.3, .5):
        for q in (-1, 1): s.rod((x, .08, q * .34), (x + .12, .62, q * .12), .025, '6a3a2a metal'); s.rod((x + .3, .08, q * .34), (x + .12, .62, q * .12), .025, '6a3a2a metal')
    return aged(s, 24000, '3a2c1c', .3)
@piece
def event_horizon_drives():
    s = Piece((-1.05, -.02, -.5), (1.05, 1.95, .5), .012); r = np.random.default_rng(87)
    for row, (n, y) in enumerate(((3, 0), (3, .36), (2, .72))):
        for i in range(n): x = (i - (n - 1) / 2) * .64 + r.uniform(-.03, .03); s.box((x, y + .17, 0), (.3, .16, .4), 'b6babd metal' if (i + row) % 2 else '8e9397 metal', r=.02); [s.box((x - .22 + k * .063, y + .17, .4), (.022, .12, .02), '1c1d20 satin', r=.004) for k in range(8)]; s.box((x, y + .31, .41), (.12, .02, .012), 'd8a030')
    s.disc((0, 1.5, 0), .4, .03, '0c0a0a gloss', soft=.01); s.box((0, 1.1, 0), (.14, .03, .12), '2a2a2c'); k = Sheet(-.42, 1.08, .42, 1.92, 400); [k.dot((.015 * np.cos(a) + .17 * np.cos(a), 1.48 + .17 * np.sin(a)), .05 + .03 * max(0, -np.sin(a)), int(110 + 130 * max(0, -np.sin(a + .2)))) for a in np.arange(0, TAU, .05)]; k.dot((0, 1.5), .11, 0); k.blur(.016); s.press(k, .001, 'ff8a1e gloss', 0); return s, 30000
@piece
def strelley_pool_stromatolite():
    s = rock('8f4a34', 47, h=1.6);
    for i in range(9):
        y = .2 + i * .135; pts = [(x, y + .1 * np.abs(np.sin(x * 5.2 + .4)) ** .7 * (1 + .04 * i) + .015 * np.sin(x * 23 + i), .02) for x in np.linspace(-.8 + .02 * abs(i - 4), .8 - .03 * abs(i - 4) ** 1.3, 50)]; s.tube(pts, .036, ('d8b48a', '5e2c20', 'b9785a')[i % 3], .02, flat=.8)
    return done(s, 26000, '2a1510', .3)
@piece
def allan_hills_meteorite():
    s = Piece((-1, -.02, -.7), (1, 1.5, .75), .014); s.ball((0, .7, 0), (.8, .58, .5), '6b675c satin'); s.ball((-.35, .55, .1), (.5, .42, .42), '6b675c satin', .1); s.box((.62, 1.05, .3), (.4, .5, .5), 'a9a698', .02, cut=True, turn=(20, 35, 25)); s.rough(.05, 2.4, 6, 3); r = np.random.default_rng(84)
    for a, b in zip(r.uniform(0, TAU, 16), r.uniform(-.4, .9, 16)): s.ball((.78 * np.cos(a) * np.cos(b), .7 + .56 * np.sin(b), .48 * np.sin(a) * np.cos(b)), r.uniform(.03, .06), 'd08a3c satin', .01)
    s.tube([(-.6, .85, .4), (-.2, .7, .5), (.2, .75, .48)], .012, '1c1a18', cut=True); s.rough(.012, 9); return done(s, 18000, '14120f', .5)
@piece
def pikaia():
    s = rock('595c60', 51, h=1.3); C = '2a2422 satin'; P = curve([(-.74, .5, .03), (-.35, .74, .04), (.1, .6, .04), (.5, .74, .04), (.76, .62, .03)], 14); s.tube(P, np.interp(np.linspace(0, 1, len(P)), [0, .15, .5, .85, 1], [.02, .1, .15, .1, .03]), C, .01, flat=.5)
    for i in range(4, len(P) - 4, 2): m = .1 + .03 * np.sin(i * np.pi / len(P)); s.tube([P[i] + (-.03, m, .05), P[i] + (.03, 0, .1), P[i] + (-.03, -m, .05)], .009, '6a5d55 satin')
    s.tube([p + (0, .045, .085) for p in P[3:-3]], .012, '8a7a6c satin'); [s.tube(curve([P[-1], P[-1] + (.07, q * .06, .02), P[-1] + (.13, q * .08, .02)]), [.012, .008, .004], C) for q in (-1, 1)]; return done(s, 20000, '121010')
@piece
def tully_monster():
    s = rock('9a6a44', 53, h=1.4); C = '3c2a20 satin'; s.tube(curve([(-.5, .7, .03), (-.1, .72, .05), (.3, .68, .04), (.55, .66, .03)]), [.09, .16, .13, .06], C, .01, flat=.5); [s.tube([(.5, .66, .03), (.8, .66 + q * .2, .02)], [.05, .025], C, .03, flat=.5) for q in (-1, 1)]
    s.rod((-.28, .42, .07), (-.28, 1.0, .07), .018, C); [s.ball((-.28, y, .08), .055, '120c0a gloss') for y in (.4, 1.02)]; c = curve([(-.48, .7, .04), (-.66, .84, .06), (-.76, 1.02, .06), (-.6, 1.12, .06)], 6); s.tube(c, .024, C); [s.tube(curve([(-.6, 1.12, .06), (-.5, 1.12 + q * .07, .07), (-.36, 1.12 + q * .03, .07)]), [.026, .024, .006], C, .01) for q in (-1, 1)]; [s.rod((-.12 + .09 * i, .57, .115), (-.12 + .09 * i, .85, .115), .007, '7a5c46') for i in range(6)]; return done(s, 20000, '241610')
@piece
def nipponites():
    s = Piece((-.95, -.02, -.8), (.95, 1.8, .8), .013); t = np.linspace(0, 1, 230); a = t * TAU * 1.5; r = .18 + .42 * t; P = np.c_[r * np.cos(a) + .14 * np.sin(a * 4), .92 + .42 * np.sin(a * 4 + .6) * (.35 + .65 * t), r * np.sin(a) * .85 + .1 * np.cos(a * 4)]; w = .05 + .1 * t; s.tube(P, w, 'b08a62 satin', .004)
    for i in range(8, 228, 4): d = P[i + 1] - P[i - 1]; d /= np.linalg.norm(d); s.rod(P[i] - d * .008, P[i] + d * .008, w[i] + .012, '8a6846 satin', .008)
    d = P[-1] - P[-3]; d /= np.linalg.norm(d); s.ball(P[-1] + d * .04, .11, '2a1c12', cut=True); s.rod((0, .02, 0), (0, .45, 0), .03, '2a2a2c metal'); s.lathe([(.3, 0), (.28, .05), (.04, .08)], '2a2a2c metal'); return done(s, 34000, '33210f', .4)
@piece
def patagotitan_thigh_bone():
    s = Piece((-.6, -.02, -.4), (.65, 2.1, .4), .013); C = '7d6248 satin'; s.tube(curve([(-.02, .22, 0), (0, .6, 0), (.02, 1.1, 0), (0, 1.75, 0)]), [.25, .17, .17, .24], C, .03, flat=.7); [s.ball((q * .17, .22, .02), (.19, .2, .2), C, .06) for q in (-1, 1)]; s.ball((.3, 1.82, 0), (.2, .19, .18), C, .08); s.ball((-.14, 1.76, 0), (.17, .17, .14), C, .08); s.ball((-.13, 1.05, .1), (.06, .16, .06), C, .05); s.ball((0, .12, .2), (.05, .14, .09), '4a3826', .03, cut=True); [s.tube([(x, y, .13), (x + .05, y + .25, .13)], .008, '3a2a1a', cut=True) for x, y in ((-.08, .6), (.06, .95), (-.03, 1.3))]
    s.box((0, .03, 0), (.4, .03, .28), '2a2a2c', r=.01); s.rough(.014, 6, 4, 2); return done(s, 18000, '2a1a0e')
@piece
def sarira_casket_of_gameunsa():
    s = Piece((-.8, -.02, -.8), (.8, 2.0, .8), .012); G = 'c09a48 gold'; s.box((0, .14, 0), (.62, .14, .62), G, r=.02); s.box((0, .3, 0), (.68, .025, .68), G, r=.01); s.box((0, .33, 0), (.5, .02, .5), 'a07a34 gold')
    for q in range(4):
        with s.at((0, 0, 0), (0, q * 90, 0)): [s.ball((x, .15, .62), (.07, .09, .03), 'e0c070 gold', .01) for x in (-.35, 0, .35)]; s.rod((.5, .3, .5), (.5, 1.25, .5), .035, G); s.ball((.0, .55, .42), (.06, .13, .05), G, .02); s.ball((0, .74, .42), .05, G, .01); [s.rod((x, .33, .58), (x, .47, .58), .012, G) for x in np.arange(-.55, .56, .11)]; s.rod((-.58, .47, .58), (.58, .47, .58), .014, G); [s.ball((x, 1.2, .56), (.02, .05, .02), 'e0c070 gold') for x in np.arange(-.5, .51, .14)]
    s.lathe([(.16, .36), (.2, .5), (.17, .72), (.06, .82), (.05, .9), (.02, .98)], 'cfe6ea gloss'); s.put(lambda x, y, z: np.maximum(np.maximum(np.abs(x), np.abs(z)) - (.68 - 1.1 * (y - 1.27)), np.maximum(1.27 - y, y - 1.55)) * .65, (-.72, 1.27, -.72), (.72, 1.55, .72), G, .01); s.lathe([(.12, 1.52), (.06, 1.62), (.09, 1.7), (.03, 1.8), (.004, 1.95)], G); return aged(s, 34000, '3a4a34', .35)
@piece
def samarkand_kufic_quran():
    s = Piece((-1.1, -.02, -.2), (1.1, 1.65, .3), .013); s.fine = True; book(s, '3a2418', 'd9c397'); r = np.random.default_rng(11); k = Sheet(-.95, .1, .95, 1.5, 420)
    for q in (-1, 1):
        for i in range(7):
            y = .3 + i * .16; x = q * .47 - .36
            while x < q * .47 + .28:
                d = r.uniform(.07, .2); k.line([(x, y), (x + d, y)], .026); t = r.integers(4)
                if t < 2: k.line([(x + d * .3, y), (x + d * .3, y + .1)], .022)
                elif t == 2: k.hoop((x + d * .5, y + .02), .03, .018)
                else: k.bend([(x + d, y), (x + d + .02, y - .04), (x + d - .06, y - .05)], .02)
                x += d + .045
    s.press(k, .001, '2c1a0f', 0); g = Sheet(-.95, .1, .95, 1.5, 420); [g.dot((x, y), .02) for x, y in ((-.1, .46), (.84, .94), (.12, 1.26), (-.84, .78))]; s.press(g, .001, 'b07a2a', 0); s.patina(.4, 3, 4, '7a5228', .4); return s, 9000
@piece
def kongo_crucifix():
    s = Piece((-.85, -.02, -.3), (.85, 2.1, .3), .011); C = '8a6430 metal'; cross(s, .1, .68, .55, 1.0, C, .03, 1.42, .035); [s.box((x, y, 0), a, C, .01, .01) for x, y, a in ((0, 1.98, (.15, .03, .05)), (-.7, 1.42, (.03, .15, .05)), (.7, 1.42, (.03, .15, .05)), (0, .42, (.16, .03, .06)))]
    B_ = 'a87c40 metal'; s.ball((0, 1.62, .1), (.08, .11, .08), B_, .01); s.tube([(0, 1.5, .08), (0, 1.25, .1), (0, 1.05, .08)], [.05, .085, .06], B_, .02); s.ball((0, 1.02, .09), (.1, .08, .06), 'c09450 metal', .01); [s.tube([(q * .06, 1.45, .08), (q * .32, 1.5, .07), (q * .58, 1.46, .06)], [.035, .028, .04], B_, .01) for q in (-1, 1)]; [s.tube([(q * .045, 1.0, .08), (q * .05, .78, .11), (q * .02, .56, .08)], [.045, .036, .035], B_, .01) for q in (-1, 1)]; [s.ball((q * .03, 1.64, .17), (.016, .012, .012), '2a1c0c') for q in (-1, 1)]
    for x, y in ((0, .5), (0, 1.88)): s.ball((x, y - .02, .07), (.05, .08, .035), B_, .01); s.ball((x, y + .085, .075), .038, B_, .01)
    s.lathe([(.25, 0), (.22, .06), (.08, .12), (.06, .42)], '3a2a1c satin'); return aged(s, 22000, '2a3a2a', .4)
@piece
def kartarpur_bir():
    s = Piece((-1.1, -.02, -.2), (1.1, 1.65, .3), .013); s.fine = True; book(s, '7a1f2a', 'eadcb6'); r = np.random.default_rng(16); k = Sheet(-.95, .1, .95, 1.5, 420)
    for q in (-1, 1):
        for i in range(12): y = .34 + i * .082; k.line([(q * .47 - .3, y), (q * .47 + .3, y)], .009); [k.line([(x, y), (x + r.uniform(-.012, .012), y - .042)], .011) for x in np.arange(q * .47 - .29, q * .47 + .3, .034)]
    s.press(k, .001, '2a1a12', 0); o = Sheet(-.95, .1, .95, 1.5, 420)
    for q in (-1, 1):
        x = q * .47; [o.line([(x - a, .24), (x + a, .24), (x + a, 1.38), (x - a, 1.38), (x - a, .24)], .012) for a in (.35, .39)]; [o.dot((x + e, y), .02) for e in (-.37, .37) for y in np.arange(.3, 1.36, .11)]
    s.press(o, .001, 'c8871f', 0); s.patina(.25, 3, 4, '8a6a3a', .3); return s, 9000
@piece
def communion_chalice_of_apollo_11():
    s = Piece((-.6, -.02, -.6), (.6, 1.75, .6), .012); C = 'd4d8dc metal'; cup(s, [(.36, 0), (.35, .04), (.12, .12), (.055, .24), (.05, .5), (.09, .58), (.05, .66), (.07, .78), (.27, .95), (.35, 1.25), (.36, 1.6)], C, .98, .03); s.lathe([(.3, 1.3), (.3, 1.32)], '5a0f1c gloss'); s.ring((0, .03, 0), .35, .02, C, turn=(90, 0, 0)); s.patina(.15, 5, 3, '4a4a4a', .4); return s, 14000
@piece
def lunar_bible():
    s = Piece((-1, -.02, -.25), (1, 2.0, .25), .011); s.fine = True; s.box((0, 1.02, 0), (.9, .9, .05), GOLD, r=.04); s.box((0, 1.02, .05), (.76, .76, .03), None, cut=True, r=.02); s.box((0, 1.02, .02), (.75, .75, .02), '23262c gloss'); s.box((0, .06, -.02), (.45, .06, .16), '2a2a2c', r=.02); gems(s, [(q * .83, 1.02 + p * .83) for q in (-1, 1) for p in (-1, 1)], .045, .035)
    k = Sheet(-.76, .26, .76, 1.78, 460); [k.rect(x, y, x + .034, y + .046) for x in np.arange(-.68, .66, .045) for y in np.arange(.36, 1.5, .058)]; k.text((0, 1.62), 'THE HOLY BIBLE', .11); s.press(k, .001, 'cfd6de gloss', 0); return s, 12000

@piece
def vulture_stone():
    # Pillar 43 of Göbekli Tepe: a T of limestone, a vulture with a disc on its wing, a scorpion below and a row of bags along the top.
    C = 'cdb892'; s = Piece((-.85, -.02, -.3), (.85, 2.5, .34), .0125); sh = Sheet(-.85, -.02, .85, 2.5)
    sh.poly([(-.46, 0), (.42, 0), (.44, 1.2), (.46, 1.5), (.76, 1.56), (.78, 2.3), (.7, 2.4), (-.68, 2.42), (-.76, 2.3), (-.74, 1.58), (-.48, 1.5), (-.47, .8)])
    s.plate(sh, 0, .14, C, puff=.05, soft=.03); s.rough(.014, 4); D = 'dac8a4'; z = .19
    for i in range(5): x = -.5 + i * .25; s.box((x, 2.12, z), (.075, .06, .03), D, .008, r=.015); s.tube(curve([(x - .055, 2.18, z), (x, 2.27, z), (x + .055, 2.18, z)]), .014, D, .004)
    s.ball((.02, 1.72, z), (.16, .2, .045), D, .015, turn=(0, 0, -18)); s.tube(curve([(.1, 1.86, z), (.17, 1.97, z), (.1, 2.03, z)]), [.04, .03, .035], D, .01); s.rod((.09, 2.03, z), (-.03, 1.98, z), .022, D, .006, rb=.008)
    for i in range(5): s.tube(curve([(-.08, 1.76 - i * .02, z), (-.3, 1.86 - i * .07, z), (-.52, 1.84 - i * .1, z)]), [.035, .028, .014], D, .006)
    for i in range(4): s.tube(curve([(.14, 1.72 - i * .02, z), (.34, 1.76 - i * .07, z), (.5, 1.7 - i * .09, z)]), [.032, .026, .014], D, .006)
    for q in (-.04, .08): s.rod((q, 1.56, z), (q - .02, 1.43, z), .018, D, .005)
    s.ball((-.3, 2.0, z), (.085, .085, .04), D, .008)
    s.ball((0, .95, z - .02), (.13, .17, .05), D, .012); s.tube(curve([(0, .8, z - .02), (.02, .6, z - .02), (.12, .46, z), (.24, .5, z)]), [.06, .045, .035, .015], D, .01)
    for q in (-1, 1):
        s.tube(curve([(q * .1, 1.05, z - .02), (q * .24, 1.15, z - .02), (q * .16, 1.28, z)]), [.03, .028, .035], D, .008)
        for i in range(3): s.tube(curve([(q * .1, .98 - i * .07, z - .02), (q * .24, .99 - i * .09, z - .02), (q * .3, .88 - i * .1, z - .03)]), .014, D, .004)
    s.ball((-.22, .3, z - .03), (.13, .08, .04), D, .01); s.rough(.006, 20, 3); s.patina(.3, 5, 3, '8a7350', .6); return s, 16000
