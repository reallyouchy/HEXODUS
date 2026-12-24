"""Twenty artifacts, each modelled on the real one."""
from kit import *
def canvas(w, h, bg): im = Image.new('RGB', (w, h), bg); return im, ImageDraw.Draw(im)
def wear(im, amt=.1, seed=1, blots=30):
    r = np.random.default_rng(seed); a = np.asarray(im, np.float32); h, w = a.shape[:2]; m = ndimage.gaussian_filter(r.standard_normal((h, w)), blots) * blots * 3.2 * .5 + r.standard_normal((h, w)) * .35; return Image.fromarray(np.clip(a * (1 + amt * m[..., None]), 0, 255).astype('u1'))

@piece
def venus_of_willendorf():
    s = Piece((-.62, -.02, -.5), (.62, 2.1, .62), .0125); C = 'c99a68'
    s.ball((0, 1.02, 0), (.4, .42, .32), C); s.ball((0, .86, .14), (.36, .32, .33), C, .08); s.ball((0, .84, -.12), (.42, .27, .27), C, .1)      # belly and hips
    s.ball((0, .74, .455), .032, '7c5634', cut=True)
    for q in (-1, 1):
        s.ball((q * .17, 1.24, .22), (.2, .25, .2), C, .025, turn=(0, 0, q * 12)); s.tube(curve([(q * .36, 1.44, -.02), (q * .43, 1.3, .06), (q * .37, 1.3, .24)]), [.095, .075, .05], C, .04); s.tube([(q * .37, 1.3, .24), (q * .2, 1.42, .33), (q * .1, 1.43, .36)], [.045, .036, .03], C, .015)
        for i in range(3): s.rod((q * (.1 + i * .008), 1.45 - i * .02, .37), (q * (.05 + i * .008), 1.435 - i * .02, .385), .01, C, .006)
        s.tube([(q * .2, .7, .04), (q * .165, .45, .05), (q * .13, .32, .03)], [.24, .165, .13], C, .06); s.tube([(q * .13, .3, .02), (q * .12, .14, .01), (q * .115, .04, .02)], [.13, .095, .055], C, .03); s.ball((q * .14, .37, .15), (.09, .07, .05), C, .04)
        s.ball((q * .2, .72, -.3), (.2, .19, .15), C, .04)
    s.ball((0, 1.5, 0), (.31, .16, .22), C, .08); s.ball((0, 1.79, .03), (.225, .25, .235), C, .05)
    for j in range(7):                                                                        # seven bands of plaits, no face
        y = 1.63 + j * .057; w = np.sqrt(max(0, 1 - ((y - 1.79) / .25) ** 2)); n = max(6, int(26 * w))
        for i in range(n): a = (i + .5 * (j % 2)) * TAU / n; s.ball((.228 * w * np.cos(a), y, .03 + .238 * w * np.sin(a)), (.03, .026, .03), C, .008)
    s.rod((0, .62, .42), (0, .5, .22), .018, '8a5f3a', cut=True); s.rough(.012, 7); s.rough(.004, 26, 5); s.patina(.4, 5, 3, '8c3f22', .8); return s, 26000

@piece
def standard_of_ur():
    # Shell people on lapis: the war side, chariots below, soldiers between, the king above.
    s = Piece((-1.35, -.02, -.36), (1.35, 1.2, .36), .014)
    s.put(lambda x, y, z: np.maximum(np.maximum(np.abs(x) - 1.25 + .035 * y, np.abs(y - .59) - .57), (np.abs(z) - .27 + .16 * y) * .98), (-1.3, 0, -.3), (1.3, 1.2, .3), 'f2f0ee satin'); s.picture = ((-1.25, .02, 1.25, 1.16), war()); s.both = True; return s, 6000
def war():
    r = np.random.default_rng(7); W, H = 1500, 684; im, d = canvas(W, H, (28, 58, 118))
    for _ in range(5200): x, y = r.integers(0, W), r.integers(0, H); a = r.integers(8, 22); v = r.uniform(.7, 1.35); d.polygon([(x, y), (x + a, y + r.integers(-6, 6)), (x + a - 3, y + a), (x - 4, y + a - 4)], fill=(int(30 * v), int(60 * v), int(122 * v)), outline=(18, 34, 70))
    S_, R, K = (238, 226, 196), (160, 62, 44), (40, 30, 26)
    def band(y):
        d.rectangle([0, y, W, y + 26], fill=S_)
        for i in range(0, W, 30): d.polygon([(i + 3, y + 13), (i + 14, y + 3), (i + 26, y + 13), (i + 14, y + 23)], fill=R if (i // 30) % 2 else (28, 58, 118))
    for y in (0, 214, 434, 656): band(y)
    for x in (0, W - 26): d.rectangle([x, 0, x + 26, H], fill=S_); [d.rectangle([x + 6, y, x + 20, y + 14], fill=R) for y in range(8, H, 28)]
    def man(x, y, h, cloak=0, spear=0, bare=0, back=0):
        u = h / 100; f = -1 if back else 1; P = lambda *p: [(x + f * a * u, y - b * u) for a, b in p]
        d.polygon(P((-9, 0), (-1, 0), (0, 3), (-3, 5), (-2, 34), (-12, 34), (-9, 5)), fill=S_); d.polygon(P((8, 0), (17, 0), (18, 3), (13, 5), (11, 34), (1, 34), (7, 5)), fill=S_)
        d.polygon(P((-15, 60), (13, 60), (17, 26), (-18, 26)) if not cloak else P((-13, 80), (12, 80), (20, 24), (-20, 24)), fill=S_, outline=K); [d.line(P((-15 + i * 5, 26), (-13 + i * 4.4, 40)), fill=K, width=2) for i in range(7)]
        if cloak: [d.ellipse([x + f * a * u - 3, y - b * u - 3, x + f * a * u + 3, y - b * u + 3], outline=R, width=2) for a, b in ((-8, 70), (4, 70), (-9, 56), (5, 56), (-2, 63), (-10, 44), (6, 44), (-2, 50))]
        else: d.polygon(P((-13, 82), (12, 82), (11, 58), (-12, 58)), fill=S_, outline=K); d.line(P((8, 78), (20, 64), (30, 70)), fill=S_, width=max(3, int(6 * u)))
        d.ellipse([x - 9 * u, y - 101 * u, x + 9 * u, y - 81 * u], fill=S_, outline=K); d.polygon(P((8, 92), (13, 89), (8, 87)), fill=S_); d.ellipse([x + f * 4 * u - 2, y - 93 * u - 2, x + f * 4 * u + 3, y - 93 * u + 3], fill=K)
        if not bare: d.pieslice([x - 10 * u, y - 104 * u, x + 10 * u, y - 82 * u], 180, 360, fill=(196, 180, 146), outline=K)
        if spear: d.line(P((26, 20), (26, 108)), fill=R, width=4); d.polygon(P((26, 120), (30, 106), (22, 106)), fill=S_)
    man(752, 214, 184, 0, 1, 1)
    for x in (560, 480, 400): man(x, 214, 142, 0, 1)
    d.rectangle([90, 120, 250, 170], fill=S_, outline=K); d.ellipse([110, 150, 168, 208], fill=R, outline=S_, width=5); d.ellipse([190, 150, 248, 208], fill=R, outline=S_, width=5); man(320, 214, 120, 0, 0)
    for i, x in enumerate((880, 960, 1050, 1130, 1230, 1310, 1400)): man(x, 214, 142, 0, i % 2 == 0, i % 2, i % 2)
    for i in range(8): man(80 + i * 78, 434, 158, 1, 1)
    for i in range(8): man(745 + i * 90, 434, 150, 0, i % 3 == 0, i % 2, i % 2)
    for i in range(4):
        x = 60 + i * 356; y = 652; d.polygon([(x, y - 60), (x + 14, y - 112), (x + 34, y - 112), (x + 40, y - 66), (x + 96, y - 66), (x + 104, y - 120), (x + 116, y - 118), (x + 118, y - 40), (x, y - 40)], fill=S_, outline=K)
        for wx in (x + 22, x + 92): d.ellipse([wx - 27, y - 52, wx + 27, y + 2], fill=S_, outline=K, width=3); d.line([(wx, y - 50), (wx, y)], fill=K, width=2); d.ellipse([wx - 6, y - 31, wx + 6, y - 19], fill=R)
        man(x + 56, y - 60, 96, 0, 0); man(x + 14, y - 60, 88, 0, 1); g = (i > 0) * 12
        for o in (18, 0):                                                                         # four onagers, faster and faster
            q = x + 160 + o; d.polygon([(q, y - 86 - g), (q + 84, y - 92 - g), (q + 112, y - 138 - g), (q + 122, y - 152 - g), (q + 128, y - 136 - g), (q + 152, y - 116 - g), (q + 146, y - 106 - g), (q + 124, y - 112 - g), (q + 100, y - 52 - g), (q + 6, y - 50 - g)], fill=S_ if o else (250, 240, 214), outline=K)
            for a, b in ((8, -8), (22, 10), (84, 8 + g), (98, 24 + g)): d.line([(q + a, y - 54 - g), (q + a + b, y - 26), (q + a + b * 1.6, y - 2)], fill=S_, width=9)
            d.line([(q + 2, y - 84 - g), (q - 12, y - 40)], fill=S_, width=5)
        if i > 1: d.polygon([(x + 190, y - 14), (x + 250, y - 22), (x + 300, y - 12), (x + 250, y - 4)], fill=S_, outline=R)
    return wear(im, .09, 3, 14)

@piece
def marble_harp_player():
    s = Piece((-.75, -.02, -.65), (.8, 2.05, .65), .012); M = 'e2d8c4 satin'
    for x in (-.5, -.02):
        for z in (-.24, .24): s.tube([(x, .72, z), (x, .35, z * 1.05), (x - .02, .02, z * 1.1)], [.05, .045, .05], M)
    s.box((-.26, .75, 0), (.3, .045, .29), M, r=.03)                                               # a chair with a rounded back
    s.tube(curve([(-.52, .75, -.25), (-.58, 1.2, -.24), (-.6, 1.42, 0), (-.58, 1.2, .24), (-.52, .75, .25)]), .045, M, .01); s.tube([(-.55, .98, -.24), (-.57, .98, 0), (-.55, .98, .24)], .03, M, .01)
    s.tube([(-.24, .88, 0), (-.27, 1.12, 0), (-.24, 1.38, 0)], [.17, .15, .19], M, .05); s.box((-.24, 1.38, 0), (.1, .1, .24), M, .05, .08)
    s.tube([(-.2, 1.5, 0), (-.13, 1.68, 0)], [.085, .08], M, .03); s.ball((-.12, 1.82, 0), (.13, .21, .12), M, .03, turn=(0, 0, 24)); s.ball((0, 1.8, 0), (.05, .07, .025), M, .02, turn=(0, 0, 30)); [s.ball((-.15, 1.8, q * .12), (.03, .045, .02), M, .01) for q in (-1, 1)]
    for q in (-1, 1): s.tube([(-.2, .87, q * .14), (.2, .85, q * .16), (.22, .84, q * .16)], [.12, .1, .095], M, .03); s.tube([(.22, .84, q * .16), (.21, .45, q * .16), (.2, .1, q * .16)], [.09, .075, .05], M, .02); s.tube([(.19, .06, q * .16), (.36, .04, q * .18)], [.05, .035], M, .02)
    s.tube(curve([(.12, .86, .3), (.2, 1.3, .3), (.27, 1.72, .28), (.18, 1.96, .24), (.0, 1.98, .2)]), [.05, .05, .045, .04, .035], M, .01); s.tube([(.12, .9, .3), (.5, .95, .3), (.62, 1.05, .3)], [.05, .045, .05], M, .02); s.tube(curve([(.62, 1.05, .3), (.56, 1.45, .3), (.38, 1.75, .29), (.27, 1.78, .28)]), .04, M, .015)     # the harp with its duck's bill
    s.tube([(-.2, 1.4, .24), (.0, 1.17, .34), (.2, 1.28, .33)], [.075, .055, .035], M, .02); s.tube([(-.2, 1.4, -.22), (.05, 1.1, -.12), (.36, 1.2, .2)], [.075, .055, .035], M, .02); s.tube([(.36, 1.2, .2), (.44, 1.27, .28)], .022, M, .01)
    s.rough(.008, 6); s.patina(.2, 4, 3, 'a1835a', .55); return s, 20000

@piece
def william_the_hippopotamus():
    s = Piece((-1.0, -.02, -.5), (1.12, 1.15, .5), .0115); B = '2f9fae gloss'
    s.tube(curve([(-.62, .62, 0), (-.25, .68, 0), (.2, .66, 0), (.45, .66, 0)]), [.33, .4, .385, .33], B); s.ball((-.05, .5, 0), (.62, .28, .36), B, .08)
    s.tube([(.45, .7, 0), (.72, .64, 0), (.9, .52, 0)], [.29, .235, .2], B, .06); s.ball((.93, .45, 0), (.15, .15, .25), B, .05)
    for q in (-1, 1):
        for x in (-.58, .36): s.tube([(x, .4, q * .2), (x + .01, .18, q * .21), (x + .02, .05, q * .21)], [.18, .145, .15], B, .05); [s.ball((x + .13, .04, q * .21 + e), (.05, .04, .038), B, .012) for e in (-.08, 0, .08)]
        s.ball((.55, .97, q * .17), (.05, .07, .04), B, .015); s.ball((.565, .975, q * .185), (.02, .04, .03), '10303a gloss', cut=True); s.ball((.72, .82, q * .17), (.06, .055, .05), B, .015); s.ball((.735, .83, q * .212), (.03, .026, .016), '0d1a20 gloss'); s.ball((1.03, .57, q * .11), (.04, .035, .04), B, .012); s.ball((1.07, .575, q * .115), .016, '0d1a20 gloss')
    s.tube([(-.95, .72, 0), (-1.0, .55, 0)], [.03, .04], B, .02); s.tube(curve([(.97, .38, .25), (1.09, .4, 0), (.97, .38, -.25)]), .008, '123440 gloss')
    t = Sheet(-1.0, 0, 1.12, 1.15, 340)                                                          # the river plants painted on its glaze
    def lotus(x, y, z, a, open_):
        P = lambda u, v: (x + z * (u * np.cos(a) - v * np.sin(a)), y + z * (u * np.sin(a) + v * np.cos(a))); t.bend([P(0, -1.6), P(.1, -.8), P(0, 0)], .011)
        for k in ((-.75, -.38, 0, .38, .75) if open_ else (-.2, 0, .2)): t.bend([P(0, 0), P(k * .7 - .12, .5), P(k, 1)], .009); t.bend([P(0, 0), P(k * .7 + .12, .5), P(k, 1)], .009)
        t.bend([P(-.7, .95), P(0, .25), P(.7, .95)], .008)
    lotus(-.5, .66, .24, .15, 1); lotus(.0, .72, .22, -.2, 0); lotus(.28, .55, .2, .1, 1); lotus(-.2, .45, .15, .3, 0)
    for y in (.62, .5): t.bend([(-.85, y - .1), (-.7, y), (-.62, y + .16)], .009)
    t.hoop((.74, .82), .075, .01); t.bend([(.62, .6), (.75, .56), (.86, .6)], .009); t.bend([(.6, .5), (.74, .47), (.86, .5)], .009)
    for x in (-.58, .36): [t.line([(x - .13, y), (x + .16, y)], .008) for y in (.2, .24)]
    s.coat(lambda x, y, z, n, c, ao: c + (tint('0f2a38 gloss') - c) * (t.at(x, y) * (np.abs(z) > .05))[:, None]); s.patina(.3, 5, 8, '0f5566', .5); s.fine = True; return s, 20000

@piece
def complaint_tablet_to_ea_nasir():
    s = Piece((-.62, -.02, -.24), (.62, 1.75, .24), .0125); sh = Sheet(-.62, -.02, .62, 1.75); sh.blob([(-.5, .06), (0, .0), (.5, .07), (.55, .85), (.5, 1.66), (0, 1.72), (-.5, 1.67), (-.55, .85)])
    s.plate(sh, 0, .06, 'f6efe4', puff=.12, soft=.03); s.rough(.012, 4); s.ball((.52, 1.62, .1), (.1, .09, .1), 'dccbb2', .02, cut=True); s.picture = ((-.55, 0, .55, 1.72), wedges(24, 880, 1376, (164, 118, 78), 31)); s.both = True; return s, 9000
def wedges(rows, W, H, clay, seed, rule=True):
    r = np.random.default_rng(seed); im, d = canvas(W, H, clay); dark = tuple(int(v * .42) for v in clay); lite = tuple(min(255, int(v * 1.22)) for v in clay); g = H / (rows + 1.5)
    def nail(x, y, a, l):
        c, s_ = np.cos(a), np.sin(a); w = g * .17; T = lambda u, v: (x + u * c - v * s_, y + u * s_ + v * c); d.polygon([T(0, -w), T(w * 1.1, 0), T(l, 0), T(w * 1.1, .6), T(0, w)], fill=dark); d.line([T(0, w), T(w * 1.2, w * .35), T(l, 1.5)], fill=lite, width=2)
    for k in range(rows):
        y = g * (k + 1); x = W * .07
        if rule: d.line([(W * .04, y + g * .56), (W * .96, y + g * .56)], fill=tuple(int(v * .78) for v in clay), width=2)
        while x < W * .92:
            for _ in range(r.integers(2, 6)):
                t = r.integers(0, 4); a = (0, np.pi / 2, .7, 0)[t]; nail(x + r.uniform(0, g * .5), y + (r.uniform(-.32, .32) * g if t != 1 else -.4 * g), a, g * r.uniform(.4, .75))
            x += g * r.uniform(.7, 1.05)
    return wear(im, .1, seed, 26)

@piece
def stele_of_hammurabi():
    s = Piece((-.55, -.02, -.4), (.55, 2.6, .4), .0135); B = 'f2f0ee satin'; sh = Sheet(-.55, -.02, .55, 2.6); sh.poly([(-.45, 0), (.47, 0), (.44, .8), (.4, 1.9), (.34, 2.3), (.2, 2.48), (0, 2.54), (-.2, 2.49), (-.34, 2.32), (-.4, 1.9), (-.45, .8)])
    s.plate(sh, 0, .12, B, puff=.14, soft=.03); s.rough(.012, 2.5)
    with s.at((0, 1.8, .2)):
        s.box((0, .28, .05), (.32, .3, .06), None, cut=True); s.rod((-.36, -.03, .0), (.36, -.03, .0), .02, B, .01)
        s.tube([(-.18, .47, .02), (-.18, .3, .03), (-.17, .0, .03)], [.045, .055, .07], B, .015, flat=.8); s.ball((-.17, .53, .03), (.04, .05, .04), B, .01); s.ball((-.18, .57, .03), (.055, .03, .045), B, .005); s.tube([(-.17, .43, .05), (-.08, .4, .06), (-.09, .5, .06)], .018, B, .01); s.tube([(-.14, .5, .05), (-.13, .42, .05)], [.022, .014], B, .005)      # the king, hand at his lips
        s.box((.2, .1, .02), (.11, .12, .04), B, r=.01); s.tube([(.2, .46, .03), (.2, .24, .04)], [.055, .06], B, .01); s.tube([(.19, .22, .05), (.04, .2, .06), (.03, .0, .05)], [.055, .05, .055], B, .015); s.ball((.18, .53, .04), (.042, .05, .04), B, .01); s.tube([(.15, .5, .06), (.14, .4, .06)], [.028, .016], B, .005)      # Shamash on his throne
        for i in range(4): s.ring((.18, .58 + i * .025, .035), .048 - i * .009, .01, B, turn=(90, 0, 0))
        s.tube([(.17, .42, .06), (.06, .36, .08), (-.01, .38, .08)], .018, B, .01); s.rod((-.01, .46, .08), (-.01, .3, .08), .01, B); s.ring((-.02, .47, .08), .025, .007, B)
        for q in (-1, 1): [s.rod((.2 + q * .05, .42, .02), (.2 + q * (.12 + i * .02), .52 - i * .05, .015), .009, B, .004) for i in range(3)]
    im = wedges(44, 760, 1480, (48, 47, 49), 5, False); d = ImageDraw.Draw(im); [d.line([(0, y), (760, y)], fill=(40, 38, 40), width=3) for y in range(0, 1480, 92)]; full = Image.new('RGB', (900, 2080), (46, 45, 47)); full = wear(full, .09, 3); full.paste(im, (70, 600)); s.picture = ((-.45, 0, .45, 2.54), full); s.both = True; s.patina(.12, 5, 3, '151416', .5); return s, 24000

@piece
def nebra_sky_disc():
    s = Piece((-1.05, -.02, -.16), (1.05, 2.05, .16), .0095); G = 'e3b14a gold'; V = '2f6e5c'
    with s.at((0, 1.0, 0)):
        s.disc((0, 0, 0), .98, .022, V, soft=.02); s.disc((-.27, .1, .026), .235, .008, G, soft=.004)
        m = Sheet(-1, -1, 1, 1, 300); m.dot((.36, .1), .31).dot((.22, .19), .29, 0); s.plate(m, .026, .008, G)
        a = Sheet(-1, -1, 1, 1, 300)
        for q in (0,): [a.d.arc([*a.q((-.95, .95)), *a.q((.95, -.95))], 180 - 41 if e else -41, 180 + 41 if e else 41, fill=255, width=int(.075 * 300)) for e in (0,)]
        a.d.arc([*a.q((-.42, -.06)), *a.q((.42, -.84))], 25, 155, fill=255, width=int(.085 * 300)); s.plate(a, .026, .008, G)
        arc = [(.31 * np.cos(t), -.81 - .2 + .24 + .24 * -np.sin(t)) for t in np.linspace(.45, np.pi - .45, 20)]
        stars = [(-.62, .55), (-.4, .72), (-.12, .82), (.18, .8), (.45, .7), (.62, .5), (.05, .6), (-.2, .5), (.3, .56), (-.7, .28), (-.78, -.05), (-.7, -.35), (-.52, -.58), (-.3, -.35), (-.45, -.2), (-.05, -.3), (.18, -.42), (.42, -.4), (.62, -.25), (.7, -.02), (.02, -.12), (.52, -.6), (.02, .28), (.1, -.62), (-.18, -.62)]
        stars += [(.0 + .068 * np.cos(i * TAU / 6 + .3), .4 + .068 * np.sin(i * TAU / 6 + .3)) for i in range(6)] + [(.0, .4)]                 # thirty-two, with the Pleiades
        for x, y in stars: s.disc((x, y, .026), .025, .008, G, soft=.004)
        for i in range(39): t = i * TAU / 39; s.disc((.955 * np.cos(t), .955 * np.sin(t), 0), .011, .06, None, cut=True)
        s.ball((-.74, .76, 0), (.09, .06, .1), None, .01, cut=True)
    s.rough(.004, 6); s.rod((0, .0, -.05), (0, .3, -.06), .03, '26282c metal'); s.patina(.5, 3.5, 5, '6fae8c', .25); return s, 40000

@piece
def mask_of_agamemnon():
    # Beaten from one sheet of gold: closed lids, long nose, curled moustache, beard scratched line by line.
    s = Piece((-1.1, -.02, -.12), (1.1, 2.15, .6), .0115); G = 'e2ad42 gold'; sh = Sheet(-1.1, -.02, 1.1, 2.15)
    sh.blob([(0, .04), (.42, .16), (.66, .5), (.76, .95), (.78, 1.35), (.7, 1.78), (.42, 2.03), (0, 2.1), (-.42, 2.03), (-.7, 1.78), (-.78, 1.35), (-.76, .95), (-.66, .5), (-.42, .16)]); s.plate(sh, 0, .02, G, puff=.24, soft=.012)
    for q in (-1, 1):
        s.ball((q * .84, 1.2, .03), (.13, .25, .035), G, .02); s.ring((q * .86, 1.2, .05), .1, .018, G, .01, sq=(.8, 1.9)); s.ball((q * .3, 1.32, .23), (.2, .1, .07), G, .03)
        s.rod((q * .12, 1.31, .305), (q * .48, 1.32, .27), .012, '7d5210 gold', cut=True); s.tube(curve([(q * .11, 1.38, .27), (q * .3, 1.43, .29), (q * .49, 1.36, .24)]), .014, G, .008); s.tube(curve([(q * .11, 1.27, .27), (q * .3, 1.21, .29), (q * .49, 1.29, .24)]), .014, G, .008)
        s.tube(curve([(q * .07, 1.52, .27), (q * .3, 1.62, .27), (q * .6, 1.5, .19)]), [.03, .04, .02], G, .02); [s.rod((q * (.1 + i * .035), 1.55 + .05 * np.sin(i * .25), .3), (q * (.12 + i * .036), 1.63 + .04 * np.sin(i * .25), .28), .006, '8f5e14 gold', cut=True) for i in range(14)]
        s.tube(curve([(q * .02, .87, .345), (q * .2, .84, .325), (q * .36, .79, .27), (q * .45, .82, .215), (q * .47, .87, .2)]), [.045, .045, .03, .012], G, .015); s.ball((q * .42, 1.02, .16), (.18, .16, .1), G, .08)
    s.tube([(0, 1.52, .27), (0, 1.3, .33), (0, 1.02, .38)], [.045, .05, .075], G, .035); s.ball((0, .99, .35), (.11, .06, .07), G, .02); s.tube(curve([(-.17, .69, .29), (0, .7, .315), (.17, .69, .29)]), .028, G, .012); s.rod((-.21, .74, .3), (.21, .74, .3), .012, '7d5210 gold', cut=True)
    b = Sheet(-1.1, -.02, 1.1, 2.15, 400)
    for i in range(41): t = (i - 20) / 20; b.bend([(t * .2 + .3 * t ** 3, .62 - .02 * abs(t)), (t * .4, .4), (t * .5 + .02 * np.sin(i), .14 + .3 * t * t)], .011)
    for i in range(9): [b.bend([(q * (.5 + i * .02), .62 + i * .055), (q * (.6 + i * .012), .57 + i * .055), (q * (.7 + i * .005), .6 + i * .06)], .01) for q in (-1, 1)]
    s.press(b, .014, 'a87420 gold', .01); s.rough(.02, 3, 4); s.rough(.006, 12, 8); s.patina(.2, 5, 3, '5a3508', .7); return s, 34000

@piece
def bust_of_nefertiti():
    s = Piece((-.72, -.02, -.95), (.72, 2.55, .62), .0125); K = 'b9794f satin'; B = '2f5b86 satin'; r = np.random.default_rng(1)
    s.put(lambda x, y, z: np.maximum(np.sqrt((x / .62) ** 2 + ((z + .08 - .1 * y) / .36) ** 2) * .4 - .4 + .16 * smooth(.2, .62, y), np.maximum(-y, y - .62)) * .9, (-.65, 0, -.5), (.65, .62, .4), K)
    s.tube(curve([(0, .42, -.12), (0, .72, .0), (0, .98, .07), (0, 1.16, .08)]), [.27, .165, .15, .16], K, .1)
    s.ball((0, 1.42, .06), (.225, .3, .27), K, .03); s.ball((0, 1.19, .2), (.1, .08, .1), K, .07); s.ball((0, 1.28, .14), (.155, .14, .15), K, .06)                   # the long jaw
    s.tube([(0, 1.53, .3), (0, 1.41, .365), (0, 1.37, .375)], [.022, .028, .034], K, .03); [s.ball((q * .032, 1.36, .345), (.026, .02, .03), K, .012) for q in (-1, 1)]
    s.ball((0, 1.275, .31), (.068, .02, .03), 'a2402f satin', .008); s.ball((0, 1.245, .3), (.055, .022, .03), 'a2402f satin', .01); s.rod((-.065, 1.262, .32), (.065, 1.262, .32), .005, '6b2a1f')
    for q in (-1, 1):
        s.ball((q * .115, 1.28 + .13, .22), (.08, .06, .06), K, .04); s.ball((q * .092, 1.475, .262), (.056, .03, .032), 'f1ece0 gloss', .004)
        if q < 0: s.ball((q * .09, 1.476, .285), (.024, .026, .012), '1b1512 gloss')                    # only her right eye was ever set
        s.tube(curve([(q * .035, 1.468, .298), (q * .09, 1.51, .3), (q * .15, 1.485, .255), (q * .2, 1.475, .2)]), .009, '17120f'); s.tube(curve([(q * .035, 1.465, .298), (q * .09, 1.443, .295), (q * .15, 1.478, .252)]), .007, '17120f'); s.tube(curve([(q * .03, 1.56, .31), (q * .1, 1.592, .29), (q * .175, 1.55, .222)]), .013, '17120f')
        s.ball((q * .222, 1.42, .0), (.03, .085, .05), K, .015); s.ball((q * .238, 1.42, .005), (.02, .055, .03), '8f5a3a', cut=True)
    def crown(x, y, z): t = (y - 1.58) / .85; v = y + .32 * (z + .1); return np.maximum(np.sqrt((x / (.25 + .17 * t)) ** 2 + ((z + .1 + .26 * t) / (.3 + .13 * t)) ** 2) * .3 - .3, np.maximum(1.62 - v, v - 2.32)) * .75
    s.put(crown, (-.55, 1.35, -.95), (.55, 2.6, .45), B, .01)
    s.coat(band_of_nefertiti); s.ball((0, 1.73, .27), (.03, .06, .03), 'c99a3c gold', .01)
    s.rough(.004, 8); s.patina(.2, 6, 3, '6d4a30', .55); s.ball((.63, .3, 0), (.08, .1, .2), 'd9c8a4', .02, cut=True); s.fine = True; return s, 24000
def band_of_nefertiti(x, y, z, n, c, ao):
    v = y + .32 * (z + .1); t = (y - 1.58) / .85; m = (v > 1.98) & (v < 2.09) & (y > 1.7); k = ((np.arctan2(x, z + .1 + .26 * t) * 11) % 3).astype(int); col = np.stack([tint(q) for q in ('b8402c satin', '3f8f6a satin', 'd9ae52 gold')])[k]; c = np.where(m[:, None], col, c)
    c = np.where((((v > 1.95) & (v <= 1.98) | (v >= 2.09) & (v < 2.115)) & (y > 1.7))[:, None], tint('d9ae52 gold'), c); c = np.where(((v > 1.6) & (v < 1.68) & (y > 1.585) & (np.hypot(x, z) > .2))[:, None], tint('d9ae52 gold'), c)
    a = np.hypot(x, (z + .05) * 1.3); y0 = y + .55 * a; ring = np.floor((.92 - y0) / .05).astype(int); body = (y < .66) & (ring >= 0) & (ring < 6) & (y > .12); pal = np.stack([tint(q) for q in ('2f6f9a satin', 'd9ae52 satin', '3f8f6a satin', 'b8402c satin', 'd9ae52 satin', '2f6f9a satin')]); leaf = np.abs(((np.arctan2(x, z + .05) * 16) % 1) - .5) < .4
    return np.where((body & leaf)[:, None], pal[np.clip(ring, 0, 5)], c)

@piece
def mask_of_tutankhamun():
    s = Piece((-1.0, -.02, -.6), (1.0, 2.25, .72), .0125); G = 'e8b23e gold'; L = '23468f gloss'
    s.put(lambda x, y, z: np.maximum(np.sqrt((x / (.66 + .22 * smooth(1.5, .75, y) - .3 * smooth(1.75, 2.15, y))) ** 2 + ((z + .06) / (.5 - .22 * smooth(1.7, 2.15, y) )) ** 2) * .5 - .5, np.maximum(.72 - y, y - 2.1)) * .7, (-.95, .7, -.6), (.95, 2.12, .6), G)
    s.ball((0, 1.86, -.02), (.52, .3, .46), G, .06)
    for q in (-1, 1): s.box((q * .5, .56, .22), (.19, .5, .07), G, .03, .05, turn=(0, 0, q * 3))                      # the lappets
    s.put(lambda x, y, z: np.maximum(np.sqrt((x / .86) ** 2 + ((z + .05) / .42) ** 2) * .42 - .42 + .5 * smooth(.35, .95, y) * .4, np.maximum(-y, y - .8)) * .8, (-.9, 0, -.5), (.9, .8, .42), G)
    s.ball((0, 1.42, .28), (.345, .46, .34), G, .02); s.ball((0, 1.12, .42), (.17, .13, .17), G, .08)
    s.tube([(0, 1.6, .585), (0, 1.42, .665), (0, 1.38, .67)], [.032, .04, .048], G, .035); [s.ball((q * .045, 1.365, .635), (.036, .028, .04), G, .012) for q in (-1, 1)]
    s.ball((0, 1.245, .6), (.115, .026, .045), 'dca234 gold', .012); s.ball((0, 1.2, .59), (.09, .03, .045), 'dca234 gold', .012); s.rod((-.1, 1.224, .625), (.1, 1.224, .625), .006, '7a4c0c gold', cut=True)
    for q in (-1, 1):
        s.ball((q * .15, 1.52, .535), (.095, .05, .05), 'f3efe6 gloss', .004); s.ball((q * .145, 1.52, .572), (.042, .044, .022), '14100e gloss')
        s.tube(curve([(q * .05, 1.51, .6), (q * .15, 1.58, .585), (q * .25, 1.525, .5), (q * .36, 1.52, .38)]), .016, L); s.tube(curve([(q * .05, 1.51, .6), (q * .15, 1.465, .58), (q * .25, 1.52, .5)]), .013, L); s.tube(curve([(q * .05, 1.63, .605), (q * .16, 1.68, .575), (q * .3, 1.63, .46), (q * .36, 1.6, .38)]), .02, L)
        s.ball((q * .37, 1.45, .17), (.05, .13, .08), G, .02); s.ring((q * .385, 1.47, .19), .07, .014, G, .006, turn=(0, 90, 0), sq=(.8, 1.4)); s.disc((q * .82, .74, .1), .1, .05, 'c78b2c gold', soft=.02)
    s.tube([(0, 1.06, .56), (0, .7, .6), (0, .45, .64), (0, .38, .68)], [.06, .07, .085, .06], L, .01); [s.tube([(-.07, .5 + i * .055, .66), (0, .47 + i * .055, .695), (.07, .5 + i * .055, .66)], .008, G) for i in range(10)]
    s.tube(curve([(-.05, 1.82, .5), (-.05, 1.98, .62), (-.04, 2.1, .56), (-.05, 2.18, .62)]), [.04, .055, .035, .02], G, .01); s.ball((-.05, 2.06, .63), (.055, .085, .03), L, .008)          # cobra
    s.tube(curve([(.06, 1.82, .5), (.07, 1.98, .56), (.06, 2.08, .58), (.07, 2.08, .68)]), [.045, .04, .045, .012], G, .01)                                           # vulture
    s.ring((0, 1.72, .0), .48, .025, 'd49b2c gold', turn=(78, 0, 0), sq=(1.02, 1.08)); s.coat(nemes); s.patina(.08, 6, 3, '5a3508', .35); s.fine = True; return s, 26000
def nemes(x, y, z, n, c, ao):
    face = (np.abs(x) < .37) & (z > .28) & (y > 1.0) & (y < 1.76) & (((x / .36) ** 2 + ((y - 1.42) / .45) ** 2) < 1.15); a = np.arctan2(x, y - 1.05); stripe = np.where(y > 1.05, (np.hypot(x, (y - .95) * .9) * 13.5 - z * 3) % 1, (y * 13) % 1) < .42
    cloth = (y > .74) & (np.abs(c[:, 3] - 1) < .05) & ~face & ~((np.abs(x) < .1) & (z > .45)); lap = (np.abs(np.abs(x) - .5) < .2) & (z > .2) & (y < 1.06) & (y > .08); c = np.where(((cloth & stripe) | (lap & ((y * 15) % 1 < .45)))[:, None], tint('23468f gloss'), c)
    d = np.hypot(x, (y - 1.05) * 1.05); k = np.floor((d - .3) / .062).astype(int); col = (np.abs(x) < .84) & (y < .74) & ~lap & (z > .0) & (k >= 0); pal = np.stack([tint(q) for q in ('23468f gloss', 'e8b23e gold', 'a83a28 gloss', '2f8f86 gloss', 'e8b23e gold')]); seg = np.abs((np.arctan2(x, 1.05 - y) * 22) % 1 - .5) < .42
    return np.where((col & seg & (((d - .3) / .062) % 1 > .12))[:, None], pal[np.clip(k, 0, 99) % 5], c)

@piece
def houmuwu_ding():
    s = Piece((-1.1, -.02, -.85), (1.1, 1.95, .85), .013); B = '5c7a62 metal'; D = '3d5a4b metal'
    s.box((0, 1.05, 0), (.92, .44, .66), B, r=.02); s.box((0, 1.2, 0), (.8, .42, .54), D, cut=True)
    for q in (-1, 1):
        for z in (-1, 1): s.lathe([(.15, 0), (.13, .08), (.115, .35), (.14, .52), (.155, .66)], B, .02, p=(q * .74, 0, z * .48)); [s.ring((q * .74, y, z * .48), .125, .016, D, .006, turn=(90, 0, 0)) for y in (.3, .36)]; s.ball((q * .74, .52, z * .6), (.09, .08, .05), B, .02)
        s.tube([(q * .86, 1.46, -.26), (q * .86, 1.8, -.24), (q * .86, 1.86, 0), (q * .86, 1.8, .24), (q * .86, 1.46, .26)], .062, B, .01); [s.tube(curve([(q * .93, 1.55, e * .24), (q * .945, 1.74, e * .2), (q * .94, 1.8, e * .05)]), [.03, .035, .02], D, .008) for e in (-1, 1)]       # tigers on the handles
    f = Sheet(-.95, .58, .95, 1.52, 420)
    for y in (1.36, .72):                                                                      # masks and dragons in the border, the middle left bare
        for x0 in (-.46, .46):
            f.hoop((x0 - .1, y), .042, .013).hoop((x0 + .1, y), .042, .013).dot((x0 - .1, y), .016).dot((x0 + .1, y), .016); f.line([(x0, y + .1), (x0, y - .1)], .02)
            for e in (-1, 1): f.bend([(x0 + e * .04, y + .08), (x0 + e * .2, y + .1), (x0 + e * .3, y + .06), (x0 + e * .24, y + .02)], .016); f.bend([(x0 + e * .05, y - .08), (x0 + e * .16, y - .09), (x0 + e * .3, y - .06), (x0 + e * .33, y), (x0 + e * .27, y - .01)], .016)
    for x0 in (-.84, .84): [f.bend([(x0 - .05, y), (x0 + .05, y + .02), (x0 + .04, y + .08), (x0 - .03, y + .07)], .015) for y in np.linspace(.8, 1.24, 5)]
    for a, b, c_, d_ in ((-.92, 1.25, .92, 1.265), (-.92, .84, .92, .855), (-.76, .84, -.745, 1.26), (.745, .84, .76, 1.26)): f.rect(a, b, c_, d_)
    s.press(f, -.016, '6f8f74 metal', .5); s.press(f, -.016, '6f8f74 metal', -9, -.5); s.press(Sheet(-.95, .58, .95, 1.52, 10), 0, None)
    for q in (-1, 1): [s.box((q * .925, y, 0), (.012, .07, .5), '6f8f74 metal', r=.008) for y in (1.36, .72)]; [s.box((q * .92, 1.05, z), (.025, .43, .02), D, r=.01) for z in (-.64, 0, .64)]
    s.rough(.007, 5); s.patina(.5, 4, 6, '8fb79a', .3); return s, 36000

@piece
def monteleone_chariot():
    # Etruscan bronze over wood: Thetis hands Achilles his arms on the front panel, a boar's head at the pole.
    s = Piece((-1.0, -.02, -1.75), (1.0, 1.75, 1.0), .0145); B = '8f6e35 metal'; D = '5e4a28 metal'; V = '6a7f5e metal'
    for q in (-1, 1):
        with s.at((q * .82, .48, -.1), (0, 90, 0)):
            s.ring((0, 0, 0), .44, .035, D, tall=1.2); s.rod((0, 0, -.1), (0, 0, .1), .085, B, .01)
            for i in range(9): a = i * TAU / 9; s.rod((0, 0, 0), (.43 * np.cos(a), .43 * np.sin(a), 0), .024, B, .01, .017)
    s.rod((-.85, .48, -.1), (.85, .48, -.1), .035, D); s.box((0, .55, -.15), (.55, .035, .45), '4c3824')
    def shell(w, h, p, turn, seed):
        with s.at(p, turn):
            sh = Sheet(-w - .05, -.05, w + .05, h + .05); sh.blob([(-w * .8, 0), (w * .8, 0), (w, h * .5), (w * .75, h * .93), (0, h), (-w * .75, h * .93), (-w, h * .5)]); s.put(lambda x, y, z: np.maximum(sh.edge(x, y), np.abs(z + .7 * x * x) - .018) * .8, (-w - .05, -.05, -.4), (w + .05, h + .05, .05), B)
            rim = curve([(-w * .8, 0, -.45 * w * w), (-w, h * .5, -.7 * w * w), (-w * .75, h * .93, -.4 * w * w), (0, h, 0), (w * .75, h * .93, -.4 * w * w), (w, h * .5, -.7 * w * w), (w * .8, 0, -.45 * w * w)]); s.tube(rim, .026, V)
            yield
    for _ in shell(.44, 1.05, (0, .58, .42), (0, 0, 0), 1):
        for q in (-1, 1): s.tube([(q * .26, .72, .0), (q * .25, .48, .01), (q * .24, .12, .0)], [.05, .06, .075], 'a98444 metal', .015, flat=.8); s.ball((q * .25, .83, .01), (.05, .065, .045), 'b38f4e metal', .01); s.tube([(q * .22, .68, .03), (q * .1, .62, .06), (q * .07, .74, .05)], .02, 'a98444 metal', .01)
        s.ball((0, .45, .03), (.13, .21, .06), 'a98444 metal', .01); s.ball((0, .55, .08), (.05, .05, .03), V, .01); s.ball((0, .36, .08), (.045, .045, .03), V, .01)        # the figure-eight shield
        s.ball((0, .8, .03), (.075, .085, .06), 'b38f4e metal', .01); s.tube(curve([(-.09, .88, .02), (0, .96, .04), (.09, .88, .02)]), .018, V); s.tube([(0, .1, .02), (.12, .06, .04), (.2, .12, .03)], [.05, .045, .02], 'a98444 metal', .01)
    for q in (-1, 1):
        for _ in shell(.34, .72, (q * .56, .58, -.05), (0, q * 82, 0), 2): s.tube([(-.1, .5, .02), (-.08, .3, .02), (-.13, .08, .0)], [.035, .045, .035], 'a98444 metal', .01); s.tube([(.1, .5, .02), (.09, .3, .02), (.13, .08, .0)], [.035, .045, .035], 'a98444 metal', .01); s.ball((-.1, .57, .03), .036, 'b38f4e metal', .008); s.ball((.1, .57, .03), .036, 'b38f4e metal', .008); s.rod((-.16, .4, .03), (.16, .46, .03), .01, V)
    s.tube(curve([(0, .5, .3), (0, .42, .5), (0, .5, .62)]), .05, D); s.tube([(0, .5, .5), (0, .62, .72), (0, .7, .86)], [.05, .05, .045], D); s.ball((0, .56, .56), (.09, .08, .12), B, .03); s.tube([(0, .55, .62), (0, .53, .74)], [.06, .04], B, .02); [s.tube([(q * .035, .53, .68), (q * .06, .6, .71)], [.014, .004], 'ead9b0 satin') for q in (-1, 1)]
    s.rough(.005, 7); s.patina(.5, 5, 6, '4f7a63', .45); return s, 44000

@piece
def panathenaic_amphora():
    prof = [(.2, 0), (.215, .03), (.2, .07), (.13, .11), (.16, .22), (.3, .5), (.47, .85), (.56, 1.15), (.555, 1.35), (.46, 1.55), (.3, 1.67), (.215, 1.74), (.2, 1.84), (.2, 1.95), (.27, 2.03), (.29, 2.08), (.28, 2.12)]
    s = Piece((-.62, -.02, -.62), (.62, 2.15, .62), .0105); s.lathe(prof, 'f4f2f0 gloss'); s.lathe([(.2, 2.0), (.24, 2.13)], '141010 gloss', cut=True)
    for q in (-1, 1): s.tube(curve([(q * .2, 1.94, 0), (q * .36, 1.95, 0), (q * .44, 1.82, 0), (q * .42, 1.6, 0), (q * .4, 1.55, 0)]), .042, '1a1512 gloss', .01)
    s.picture = ((-.58, 0, .58, 2.13), runners()); s.both = True; return s, 26000
def runners():
    W, H = 1000, 1836; K, O, P = (30, 24, 22), (214, 122, 58), (122, 34, 40); im, d = canvas(W, H, K); Y = lambda y: int((2.13 - y) / 2.13 * H); d.rectangle([0, Y(1.52), W, Y(.82)], fill=O)
    for x in range(0, W, 34): d.polygon([(x, Y(.18)), (x + 17, Y(.44)), (x + 34, Y(.18))], fill=O)                  # rays, tongues, and a chain of lotus on the neck
    d.rectangle([0, Y(.8), W, Y(.785)], fill=P); d.rectangle([0, Y(.76), W, Y(.75)], fill=O); d.rectangle([0, Y(1.62), W, Y(1.52)], fill=O); [d.rectangle([x, Y(1.61), x + 13, Y(1.53)], fill=K if (x // 20) % 2 else P) for x in range(0, W, 20)]
    d.rectangle([0, Y(1.95), W, Y(1.76)], fill=O)
    for x in range(300, 720, 44):
        for a in (-14, -7, 0, 7, 14): d.line([(x + 22, Y(1.86)), (x + 22 + a, Y(1.93))], fill=K, width=6); d.line([(x + 22, Y(1.85)), (x + 22 + a, Y(1.78))], fill=P if a else K, width=5)
        d.ellipse([x + 14, Y(1.875), x + 30, Y(1.835)], fill=K)
    def run(x, u, w):
        q = lambda *p: [(x + a * u, Y(.84) - b * u) for a, b in p]; L = lambda p, w_: (d.line(q(*p), fill=K, width=int(w_ * u), joint='curve'), [d.ellipse([a - w_ * u / 2, b - w_ * u / 2, a + w_ * u / 2, b + w_ * u / 2], fill=K) for a, b in q(*p)])
        L([(0, 50), (24, 44), (34, 60)][:2] + [(20, 22), (30, 4)], 10); L([(-2, 50), (-14, 30), (-38, 34), (-46, 26)], 9); L([(30, 3), (40, 5)], 6); d.polygon(q((-9, 50), (9, 48), (14, 80), (-2, 86), (-10, 78)), fill=K); L([(8, 80), (28, 72), (34, 92)], 7); L([(-4, 80), (-24, 74), (-30, 56)], 7); L([(5, 84), (8, 92)], 8)
        d.ellipse([x + 1 * u, Y(.84) - 107 * u, x + 17 * u, Y(.84) - 89 * u], fill=K); d.polygon(q((15, 100), (20, 96), (14, 92)), fill=K); d.polygon(q((8, 91), (15, 91), (13, 84)), fill=P); d.line(q((2, 100), (15, 102)), fill=P, width=3); d.line(q((-4, 74), (8, 70)), fill=O, width=2); d.line(q((-6, 60), (9, 58)), fill=O, width=2); d.arc([x - 2 * u, Y(.84) - 82 * u, x + 10 * u, Y(.84) - 68 * u], 0, 160, fill=O, width=2); d.line(q((4, 48), (20, 43)), fill=O, width=2)
    for i in range(5): run(120 + i * 182, 4.9, 0)
    return wear(im, .06, 6, 20)

@piece
def terracotta_army():
    # Three men of the First Emperor's guard: an officer, an archer on one knee, and a soldier of the line behind.
    s = Piece((-1.25, -.02, -.8), (1.25, 2.25, .75), .0125); C = 'a3866a'; r = np.random.default_rng(4)
    def head(p, z, knot, beard, cap=False):
        with s.at(p, (0, 0, 0), z):
            s.rod((0, -.16, -.01), (0, 0, 0), .062, C, .02); s.ball((0, .06, 0), (.1, .135, .115), C, .02); s.ball((0, -.02, .04), (.075, .07, .07), C, .03); s.tube([(0, .1, .1), (0, .04, .13)], [.012, .02], C, .012); s.ball((0, -.005, .11), (.032, .008, .012), '7d604a')
            for q in (-1, 1): s.ball((q * .04, .085, .1), (.02, .009, .012), '6b5140', .003); s.tube([(q * .015, .115, .11), (q * .065, .12, .09)], .007, C, .004); s.ball((q * .102, .05, -.005), (.014, .035, .02), C, .006); s.tube(curve([(q * .005, .015, .122), (q * .035, .012, .115), (q * .06, .025, .1)]), .007, '86694f', .003)
            if beard: s.tube([(0, -.05, .1), (0, -.09, .1)], [.02, .008], '86694f', .008)
            if cap: s.box((0, .19, -.03), (.09, .035, .12), '8a6f56', .01, .015); [s.ball((q * .05, .235, -.1), (.045, .05, .03), '8a6f56', .008) for q in (-1, 1)]; [s.rod((q * .1, .16, 0), (q * .03, -.08, .08), .007, '6b5140') for q in (-1, 1)]
            else: s.ball((0, .11, -.02), (.106, .1, .11), '8a6f56', .008); s.ball((knot, .24, -.02), (.05, .055, .05), '8a6f56', .012); s.ring((knot, .195, -.02), .035, .012, '7a3a2c', turn=(90, 0, 0))
    def scales(cx, y0, y1, w, d_, zc, k):
        for j in range(k):
            y = y1 + (y0 - y1) * j / k; n = 11
            for i in range(n): a = (i - (n - 1) / 2) * .27; s.box((cx + w * np.sin(a), y, zc + d_ * np.cos(a)), (.037, .042, .012), 'ad9074', r=.006, turn=(-6, np.degrees(a), 0)); s.ball((cx + (w + .012) * np.sin(a), y + .015, zc + (d_ + .012) * np.cos(a)), .008, '8a3d2c')
    # officer
    x = -.55; s.box((x, .03, .05), (.24, .03, .24), '8f745b', r=.01)
    for q in (-1, 1): s.tube([(x + q * .1, .55, .02), (x + q * .1, .12, .02)], [.1, .075], C, .02); s.box((x + q * .1, .09, .09), (.055, .035, .13), '6f5743', .01, .03)
    s.put(lambda a, y, z: np.maximum(np.sqrt(((a - x) / (.2 + .1 * (1.4 - y))) ** 2 + ((z - .02) / (.14 + .1 * (1.4 - y))) ** 2) * .2 - .2 + .006 * np.sin(np.arctan2(z, a - x) * 14) * (y < .8), np.maximum(.5 - y, y - 1.4)) * .8, (x - .4, .5, -.35), (x + .4, 1.4, .4), C, .02); s.box((x, 1.4, .0), (.23, .1, .11), C, .06, .08); scales(x, .85, 1.42, .235, .175, .02, 8)
    for q in (-1, 1): s.tube([(x + q * .27, 1.42, 0), (x + q * .31, 1.12, .04), (x + q * .06, .95, .27)], [.085, .075, .05], C, .03); s.ball((x + q * .03, .93, .3), (.05, .05, .045), C, .015)
    s.rod((x, .9, .31), (x, .28, .34), .018, '5c5040 metal'); head((x, 1.72, .02), 1.12, 0, True, True)
    # kneeling archer
    x = .38; s.box((x, .03, .2), (.32, .03, .36), '8f745b', r=.01); s.tube([(x - .12, .5, .1), (x - .14, .5, .46)], [.12, .09], C, .03); s.tube([(x - .14, .5, .46), (x - .14, .12, .44)], [.085, .065], C, .02); s.box((x - .14, .09, .5), (.055, .035, .12), '6f5743', .01, .03); s.tube([(x + .13, .48, .08), (x + .15, .13, .32)], [.12, .09], C, .03); s.tube([(x + .15, .12, .32), (x + .15, .12, -.12)], [.08, .06], C, .02); s.box((x + .15, .12, -.16), (.05, .07, .03), '6f5743', .01, .02)
    s.put(lambda a, y, z: np.maximum(np.sqrt(((a - x) / (.21 + .08 * (1.0 - y))) ** 2 + ((z - .04) / (.15 + .1 * (1.0 - y))) ** 2) * .2 - .2, np.maximum(.42 - y, y - 1.02)) * .8, (x - .4, .4, -.3), (x + .4, 1.02, .4), C, .04); s.box((x, 1.02, .02), (.22, .09, .11), C, .06, .08); scales(x, .55, 1.04, .235, .18, .04, 7)
    s.tube([(x + .26, 1.04, .02), (x + .33, .78, .02), (x + .2, .68, .24)], [.08, .07, .045], C, .03); s.tube([(x - .26, 1.04, .02), (x - .3, .82, .1), (x + .02, .76, .29)], [.08, .07, .045], C, .03); s.ball((x + .17, .68, .27), .045, C, .015); s.ball((x + .05, .76, .31), .045, C, .015); head((x, 1.33, .05), 1.12, .06, False)
    # soldier of the line
    x = .85; z0 = -.42; s.box((x, .03, z0), (.24, .03, .22), '8f745b', r=.01)
    for q in (-1, 1): s.tube([(x + q * .1, .6, z0), (x + q * .1, .12, z0)], [.1, .07], '997d63', .02); s.box((x + q * .1, .09, z0 + .07), (.05, .035, .12), '6f5743', .01, .03)
    s.put(lambda a, y, z: np.maximum(np.sqrt(((a - x) / (.2 + .1 * (1.4 - y))) ** 2 + ((z - z0) / (.14 + .1 * (1.4 - y))) ** 2) * .2 - .2, np.maximum(.55 - y, y - 1.4)) * .8, (x - .4, .5, -.8), (x + .4, 1.4, 0), '997d63', .02); s.box((x, 1.4, z0), (.23, .1, .11), '997d63', .06, .08)
    for q in (-1, 1): s.tube([(x + q * .27, 1.42, z0), (x + q * .33, 1.15, z0 + .02), (x + q * .32, .95, z0 + .14)], [.085, .07, .045], '997d63', .03); s.ball((x + q * .32, .92, z0 + .16), .048, '997d63', .015)
    s.tube([(x - .1, 1.42, z0 + .11), (x + .12, 1.1, z0 + .19)], .014, '86694f', .01); s.rod((x + .32, .06, z0 + .19), (x + .32, 2.02, z0 + .19), .017, '5a4632'); s.tube([(x + .32, 2.0, z0 + .19), (x + .32, 2.2, z0 + .19)], [.03, .004], '6f6a55 metal'); head((x, 1.71, z0), 1.08, -.05, True)
    s.rough(.006, 8); s.patina(.35, 4, 6, '5d3d2a', .7); return s, 40000

@piece
def rosetta_stone():
    s = Piece((-.95, -.02, -.3), (.95, 2.1, .3), .0135); sh = Sheet(-.95, -.02, .95, 2.1); sh.poly([(-.78, .02), (.52, .0), (.68, .14), (.74, .4), (.76, 1.2), (.72, 1.52), (.6, 1.6), (.5, 1.82), (.3, 1.88), (.05, 2.0), (-.2, 2.05), (-.45, 1.92), (-.62, 1.74), (-.8, 1.68), (-.82, .9)])
    s.plate(sh, 0, .15, 'ebe9ea satin', puff=.03, soft=.02); s.rough(.012, 4, 2, 3, lambda x, y, z: (z < .1) * 1.8 + .25); s.picture = ((-.85, 0, .8, 2.06), scripts()); s.patina(.12, 4, 4, '3d3a40', .4); return s, 16000
def scripts():
    W, H = 1320, 1648; r = np.random.default_rng(196); im, d = canvas(W, H, (58, 55, 60)); im = wear(im, .1, 9, 40); d = ImageDraw.Draw(im); ink = (176, 168, 160); y = 60
    def glyph(x, y, h, k):
        a = h * .8; box = [x, y - a, x + a * .8, y]; w = 3
        [lambda: d.ellipse(box, outline=ink, width=w), lambda: d.arc(box, 180, 360, fill=ink, width=w), lambda: (d.line([(x, y), (x + a * .3, y - a), (x + a * .7, y - a * .7)], fill=ink, width=w), d.line([(x + a * .3, y - a), (x + a * .45, y)], fill=ink, width=w)), lambda: d.line([(x + i * a * .16, y - a * .3 * (i % 2) - a * .3) for i in range(6)], fill=ink, width=w), lambda: (d.ellipse([x + a * .2, y - a, x + a * .5, y - a * .68], outline=ink, width=w), d.polygon([(x, y), (x + a * .35, y - a * .66), (x + a * .7, y)], outline=ink)), lambda: d.rectangle([x, y - a * .5, x + a * .7, y - a * .1], outline=ink, width=w), lambda: (d.polygon([(x, y - a * .4), (x + a * .3, y - a * .8), (x + a * .5, y - a * .5), (x + a, y - a * .2), (x + a * .3, y - a * .2)], outline=ink), d.line([(x + a * .4, y - a * .2), (x + a * .4, y)], fill=ink, width=w)), lambda: d.line([(x + a * .3, y - a), (x + a * .3, y)], fill=ink, width=w + 1), lambda: d.polygon([(x, y), (x + a * .2, y - a), (x + a * .4, y)], outline=ink), lambda: (d.line([(x + a * .3, y), (x + a * .3, y - a * .5)], fill=ink, width=w), d.ellipse([x + a * .12, y - a, x + a * .48, y - a * .5], outline=ink, width=w))][k]()
    for l in range(14):
        x = 40; y = 96 + l * 34
        while x < W - 60:
            glyph(x, y, 27, int(r.integers(0, 10))); x += r.choice([19, 24, 29])
            if r.random() < .02: d.rounded_rectangle([x, y - 25, x + 120, y + 3], 13, outline=ink, width=3); [glyph(x + 8 + i * 22, y - 3, 20, int(r.integers(0, 10))) for i in range(5)]; x += 128
    for l in range(20):
        x = 46; y = 592 + l * 22
        while x < W - 60: w = r.integers(8, 26); d.line([(x, y - r.integers(0, 6)), (x + w * .5, y - r.integers(4, 14)), (x + w, y - r.integers(0, 6))], fill=ink, width=2, joint='curve'); [d.line([(x + 4, y - 12), (x, y + 2)], fill=ink, width=2)] if r.random() < .4 else 0; x += w + r.integers(3, 9)
    f = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 13); G = 'ΒΑΣΙΛΕΥΟΝΤΟΣΤΟΥΝΕΟΥΚΑΙΠΑΡΑΛΑΒΟΝΤΟΣΤΗΝΒΑΣΙΛΕΙΑΝΠΑΡΑΤΟΥΠΑΤΡΟΣΚΥΡΙΟΥΒΑΣΙΛΕΙΩΝΜΕΓΑΛΟΔΟΞΟΥΤΟΥΤΗΝΑΙΓΥΠΤΟΝΚΑΤΑΣΤΗΣΑΜΕΝΟΥΚΑΙΤΑΠΡΟΣΤΟΥΣΘΕΟΥΣΕΥΣΕΒΟΥΣΑΝΤΙΠΑΛΩΝΥΠΕΡΤΕΡΟΥΤΟΥΤΟΝΒΙΟΝΤΩΝΑΝΘΡΩΠΩΝΕΠΑΝΟΡΘΩΣΑΝΤΟΣ'
    for l in range(36): o = l * 37 % len(G); d.text((46, 1050 + l * 15.6), (G + G)[o:o + 118], font=f, fill=ink)
    return im

@piece
def antikythera_mechanism():
    # The great four-spoked wheel in its lump of corroded bronze, with two smaller fragments.
    s = Piece((-1.1, -.02, -.32), (1.2, 1.85, .34), .0115); V = '4f8a78'; D = '3a6358'; T = '6fa08a'
    sh = Sheet(-1.1, -.02, 1.2, 1.85); sh.blob([(-.75, .12), (-.2, .02), (.3, .06), (.62, .3), (.72, .8), (.66, 1.3), (.4, 1.68), (-.1, 1.8), (-.55, 1.62), (-.86, 1.2), (-.92, .6)]); s.plate(sh, -.06, .05, D, puff=.05, soft=.02); s.rough(.045, 4, 2, 3)
    def gear(x, y, z, R, teeth, spokes, col, w=.12, t=.022):
        def f(a, b, c): r = np.hypot(a, b); u = np.arctan2(b, a); e = np.maximum(r - R - .016 * np.sign(np.sin(u * teeth)) * np.abs(np.sin(u * teeth)) ** .5, R * (1 - w) - r); bar = np.min([np.maximum(np.abs(a * np.sin(q) - b * np.cos(q)) - R * .085, r - R * .95) for q in np.arange(spokes) * np.pi / spokes], 0) if spokes else 9; return np.maximum(np.minimum(np.minimum(e, bar), r - R * .2), np.abs(c) - t) * .8
        with s.at((x, y, z)): s.put(f, (-R - .03, -R - .03, -t), (R + .03, R + .03, t), col)
    gear(-.1, .95, .07, .62, 112, 2, T, .17, .028); gear(-.1, .95, .13, .2, 36, 0, V, .5); gear(.28, 1.32, .115, .2, 32, 2, T, .25); gear(.36, .62, .11, .16, 26, 0, V, .6); gear(-.42, .42, .1, .17, 28, 2, T, .3); gear(-.38, 1.4, .1, .13, 22, 0, V, .5)
    s.rod((-.1, .95, 0), (-.1, .95, .2), .045, T); s.box((-.1, .95, .17), (.035, .035, .05), D); s.box((.1, .16, .06), (.42, .04, .03), V, .01, .01, turn=(0, 0, 4))
    with s.at((.92, .36, .02), (0, -14, 0)): q = Sheet(-.25, -.36, .25, .36); q.blob([(-.2, -.3), (.12, -.34), (.2, 0), (.14, .3), (-.12, .33), (-.22, .05)]); s.plate(q, 0, .03, V, puff=.03); [s.ring((-.25, -.2, .05), .16 + i * .06, .01, T, .004) for i in range(4)]
    with s.at((-.92, .18, .12), (0, 20, 0)): s.ball((0, 0, 0), (.14, .19, .05), D, .01); [s.box((0, .1 - i * .05, .045), (.09, .008, .008), T) for i in range(5)]
    s.rough(.012, 9, 7); s.patina(.8, 3.5, 6, '8a6a44', .5); s.patina(.3, 8, 11, 'b9d3bd', .1); return s, 36000

@piece
def mask_of_pakal():
    # Two hundred plaques of jade, eyes of shell and obsidian, a T-shaped tooth for the wind.
    s = Piece((-1.05, -.02, -.3), (1.05, 2.05, .75), .0125); J = '3f8f5f gloss'
    s.ball((0, 1.08, .0), (.62, .88, .5), J); s.ball((0, .5, .2), (.36, .28, .26), J, .1); s.ball((0, 1.0, .0), (3, 3, .27), None, cut=True) if False else None
    for q in (-1, 1): s.ball((q * .36, .92, .28), (.2, .19, .15), J, .08)
    s.tube([(0, 1.72, .4), (0, 1.4, .52), (0, 1.05, .66), (0, 1.0, .64)], [.055, .06, .09, .1], J, .04); [s.ball((q * .1, .97, .56), (.075, .06, .08), J, .02) for q in (-1, 1)]
    for q in (-1, 1):
        s.ball((q * .27, 1.24, .37), (.165, .08, .1), 'efe8d6 satin', .004); s.ball((q * .26, 1.24, .455), (.062, .066, .03), '1c1614 gloss'); s.tube(curve([(q * .1, 1.23, .47), (q * .26, 1.34, .46), (q * .44, 1.23, .34)]), .026, J, .008); s.tube(curve([(q * .1, 1.22, .47), (q * .26, 1.15, .46), (q * .44, 1.22, .34)]), .022, J, .008)
        s.box((q * .84, 1.1, .05), (.13, .17, .03), J, r=.02); s.box((q * .84, 1.1, .07), (.07, .1, .03), '2d6f49 gloss', r=.015); s.ball((q * .84, 1.1, .11), (.045, .06, .04), 'efe8d6 satin'); s.rod((q * .86, .92, .06), (q * .88, .66, .06), .045, J, 0, .03); s.rod((q * .5, 1.1, 0), (q * .8, 1.1, .02), .05, '2d6f49 gloss'); s.ball((q * .3, 1.38, .36), (.2, .05, .1), J, .06); s.ball((q * .2, .6, .32), (.14, .12, .12), J, .08)
    s.ball((0, .74, .43), (.2, .085, .12), '241612'); s.tube(curve([(-.21, .75, .42), (-.1, .83, .5), (0, .81, .52), (.1, .83, .5), (.21, .75, .42)]), .034, J, .008); s.tube(curve([(-.21, .73, .42), (0, .64, .5), (.21, .73, .42)]), .036, J, .008); s.box((0, .755, .5), (.07, .018, .03), 'c4d8bc gloss'); s.box((0, .725, .5), (.022, .04, .03), 'c4d8bc gloss')
    s.box((0, .3, .42), (.05, .1, .03), J, .01, .02); s.coat(mosaic); s.patina(.12, 6, 3, '16301f', .5); s.fine = True; return s, 24000
def mosaic(x, y, z, n, c, ao):
    r = np.random.default_rng(683); p = np.stack([x, y], 1); pts = np.stack([r.uniform(-1, 1, 260), r.uniform(0, 2, 260)], 1)
    from scipy.spatial import cKDTree
    d, i = cKDTree(pts).query(p, 2); g = np.abs(c[:, 1] - tint('3f8f5f')[1]) < .12; v = r.uniform(.8, 1.32, 260)[i[:, 0]]; t = r.uniform(-.05, .07, 260)[i[:, 0]]; q = c.copy(); q[:, :3] = c[:, :3] * v[:, None]; q[:, 0] += t; q[:, 2] -= t * .5; seam = (d[:, 1] - d[:, 0]) < .009; q[seam, :3] = [.09, .13, .09]; return np.where(g[:, None], q, c)

@piece
def astrolabe_of_umar_ibn_yusuf():
    s = Piece((-1.0, -.02, -.2), (1.0, 2.6, .24), .0105); B = 'c8a04c gold'; D = '8d6a2a metal'
    with s.at((0, .98, 0)):
        s.disc((0, 0, 0), .96, .055, B, soft=.02); s.disc((0, 0, .05), .8, .03, D, cut=True); s.ring((0, 0, .055), .955, .012, D); s.ring((0, 0, .055), .81, .012, D)
        f = Sheet(-1, -1, 1, 1, 420)
        for i in range(120): a = i * TAU / 120; f.line([(.83 * np.cos(a), .83 * np.sin(a)), ((.92 if i % 5 == 0 else .87) * np.cos(a), (.92 if i % 5 == 0 else .87) * np.sin(a))], .007)
        s.press(f, .008, '4a340f metal', .02)
        g = Sheet(-1, -1, 1, 1, 420); [g.hoop((0, y), R, .008) for y, R in ((0, .72), (0, .5), (0, .33), (-.1, .62), (.12, .4), (.2, .28), (.3, .18), (.36, .09))]; g.line([(-.78, 0), (.78, 0)], .008).line([(0, -.78), (0, .78)], .008); s.press(g, .006, '4a340f metal', -.02, .035)
        k = Sheet(-1, -1, 1, 1, 420); k.hoop((0, 0), .79, .045).hoop((0, .2), .5, .06); k.line([(-.77, 0), (.77, 0)], .035).line([(0, -.77), (0, -.3)], .035)       # the rete: a cut-out sky whose pointers are stars
        for a, l in ((.5, .3), (1.2, .22), (2.0, .25), (2.7, .3), (3.5, .32), (4.2, .3), (5.0, .28), (5.7, .33)): x, y = .76 * np.cos(a), .76 * np.sin(a); k.bend([(x, y), (x * (1 - l * .5) - .06 * np.sin(a), y * (1 - l * .5) + .06 * np.cos(a)), (x * (1 - l), y * (1 - l))], .024); k.dot((x * (1 - l * .55), y * (1 - l * .55)), .03)
        s.plate(k, .045, .012, 'e0ba62 gold')
        with s.at((0, 0, .075), (0, 0, 38)): s.box((0, 0, 0), (.8, .04, .012), B, r=.006); s.box((.5, 0, .03), (.012, .04, .03), B); s.box((-.5, 0, .03), (.012, .04, .03), B)
        s.rod((0, 0, 0), (0, 0, .13), .045, D); s.box((.03, 0, .115), (.07, .014, .014), B)
    t = Sheet(-.5, 1.8, .5, 2.5, 420); t.blob([(-.42, 1.86), (-.3, 2.02), (-.2, 2.05), (-.14, 2.2), (0, 2.34), (.14, 2.2), (.2, 2.05), (.3, 2.02), (.42, 1.86), (0, 1.9)]); [t.dot(p, .034, 0) for p in ((-.2, 1.96), (.2, 1.96), (0, 1.99), (-.08, 2.09), (.08, 2.09), (0, 2.19), (-.1, 1.95), (.1, 1.95))]; s.plate(t, 0, .04, B, soft=.01)
    s.ring((0, 2.36, 0), .055, .016, D, turn=(0, 90, 0)); s.ring((0, 2.47, 0), .085, .018, D); s.patina(.22, 5, 3, '3d2a0c', .7); s.fine = True; return s, 26000

@piece
def mask_of_queen_idia():
    s = Piece((-.72, -.02, -.25), (.72, 2.3, .62), .0105); I = 'dcc094 satin'; D = 'b08d5c satin'; K = '3a2417 satin'
    s.ball((0, 1.12, .05), (.41, .66, .38), I); s.ball((0, .68, .2), (.24, .22, .21), I, .08); s.box((0, 1.1, -.25), (.8, 1, .22), None, cut=True)
    s.tube([(0, 1.34, .4), (0, 1.1, .5)], [.035, .055], I, .03); [s.ball((q * .065, 1.06, .46), (.052, .042, .05), I, .015) for q in (-1, 1)]
    s.ball((0, .86, .405), (.15, .036, .06), I, .01); s.ball((0, .79, .395), (.125, .042, .06), I, .01); s.rod((-.13, .826, .44), (.13, .826, .44), .008, K, cut=True)
    for q in (-1, 1):
        s.ball((q * .165, 1.24, .345), (.105, .062, .055), I, .008); s.ball((q * .165, 1.232, .39), (.042, .036, .016), K); s.tube(curve([(q * .06, 1.235, .4), (q * .165, 1.3, .405), (q * .275, 1.23, .32)]), .014, D, .005); s.tube(curve([(q * .06, 1.225, .4), (q * .165, 1.17, .4), (q * .275, 1.225, .32)]), .012, D, .005)
        s.box((q * .045, 1.5, .395), (.018, .1, .02), K, r=.006, turn=(-14, 0, 0)); [s.ball((q * (.13 + i * .055), 1.43 + .01 * i, .385 - i * .03), (.01, .04, .012), D, .003) for i in range(3)]      # iron let into the brow
        s.ball((q * .415, 1.1, .06), (.04, .1, .07), I, .01); s.tube([(q * .42, 1.4, .02), (q * .45, 1.1, .0), (q * .4, .8, .02)], [.05, .06, .05], I, .01)
        for i in range(9): s.ring((q * .435, 1.42 - i * .075, .03), .045, .012, D, .004, turn=(90, 0, 0))
        s.ring((q * .52, 1.46, .03), .06, .018, D, .006); s.ring((q * .5, .78, .03), .06, .018, D, .006)
    for j in range(5):                                                                        # hair of small tight beads
        y = 1.56 + j * .05; w = np.sqrt(max(.05, 1 - ((y - 1.12) / .7) ** 2)); n = 19 - j
        for i in range(n): a = np.pi * (i + .5 + .5 * (j % 2)) / (n + .5); s.ball((.42 * w * np.cos(a), y, .05 + .39 * w * np.sin(a)), .026, D if (i + j) % 2 else I, .004)
    for i in range(11):                                                                       # Portuguese heads and mudfish by turns
        a = np.pi * i / 10; x, y = .43 * np.cos(a), 1.5 + .32 * np.sin(a)
        with s.at((x, y, .08), (0, 0, np.degrees(a) - 90)):
            if i % 2 == 0: s.ball((0, .07, .04), (.05, .068, .05), I, .006); s.ball((0, .13, .03), (.065, .028, .05), D, .005); s.ball((0, .16, .03), (.04, .03, .035), D, .005); s.tube([(0, .05, .085), (0, -.02, .075)], [.026, .01], D, .005); s.rod((0, .085, .085), (0, .06, .1), .008, I); [s.ball((q * .02, .088, .085), .007, K) for q in (-1, 1)]
            else: s.tube(curve([(0, -.02, .04), (0, .07, .05), (0, .13, .04)]), [.04, .045, .03], D, .006); [s.tube(curve([(q * .02, .12, .04), (q * .07, .13, .04), (q * .075, .06, .04)]), .012, D, .004) for q in (-1, 1)]
    s.tube([(.42 * np.cos(a), 1.48 + .33 * np.sin(a), .06) for a in np.linspace(0, np.pi, 24)], .03, I, .01)
    for i in range(15):
        a = np.pi + np.pi * i / 14; x, y = .45 * np.cos(a), .82 + .38 * np.sin(a)
        with s.at((x, y, .08), (0, 0, np.degrees(a) + 90)): s.ring((0, -.06, .03), .038, .013, I, .005); s.ball((0, -.06, .03), (.02, .03, .02), D); s.ball((0, -.12, .03), (.03, .03, .025), I, .006)
    for r_ in (.36, .4, .44): s.tube([(r_ * np.cos(a), .84 + r_ * .9 * np.sin(a), .08) for a in np.linspace(np.pi, TAU, 26)], .018, D if r_ == .4 else I, .004)
    s.rough(.004, 9); s.patina(.3, 5, 3, '5d3617', .85); return s, 40000

@piece
def moctezumas_headdress():
    # A fan of quetzal plumes, longest at the crown, over bands of cotinga blue and gold.
    s = Piece((-1.65, -.02, -.22), (1.65, 1.95, .25), .0135); r = np.random.default_rng(5); P = lambda a, R: (R * np.sin(a), .22 + R * np.cos(a) * .98)
    for layer, z in ((0, -.03), (1, .015)):
        for i in range(58):
            a = (i + .5 * layer - 28.5) / 28.5 * 1.42; L = (1.25 + .32 * np.exp(-(a / .3) ** 2) - .1 * abs(a)) * r.uniform(.95, 1.02); x0, y0 = P(a, .5); x1, y1 = P(a, .95); x2, y2 = P(a + r.uniform(-.02, .02), L); c = ('1f7a4a satin', '2c9a5c satin', '15603f satin', '3aa86a gloss')[r.integers(0, 4)]
            s.tube(curve([(x0, y0, z), (x1, y1, z + .03), (x2, y2, z - .02 + r.uniform(-.02, .02))], 5), [.026, .036, .03, .008], c, flat=.55); s.tube([(x0, y0, z + .02), (x1, y1, z + .052), (x2 * .97, y2 * .97, z + .015)], .005, 'b9d8a0')
    def bow(R0, R1, z, col, t=.02): s.put(lambda x, y, q: np.maximum(np.maximum(np.abs(np.hypot(x, (y - .22) / .98) - (R0 + R1) / 2) - (R1 - R0) / 2, np.abs(q - z) - t), .1 - y + .1 * np.abs(x)) * .9, (-R1, -.0, z - t), (R1, .3 + R1, z + t), col)
    bow(.64, .7, .045, '7a3b20'); bow(.5, .635, .05, '2f7fb8 satin'); bow(.36, .495, .055, '8c2a22 satin'); bow(.24, .355, .06, '2f7fb8 satin'); bow(.0, .235, .05, '5c3a20')
    for R, n, w in ((.665, 41, .021), (.505, 33, .017), (.36, 25, .017), (.245, 17, .016)):
        for i in range(n): a = (i - (n - 1) / 2) / ((n - 1) / 2) * 1.45; x, y = P(a, R); s.disc((x, y, .085), w, .008, 'e6b445 gold', soft=.004)
    for R, n in ((.565, 23), (.3, 13)):
        for i in range(n): a = (i - (n - 1) / 2) / ((n - 1) / 2) * 1.4; x, y = P(a, R); s.ball((x, y, .08), (.02, .03, .012), 'e6b445 gold')
    for i in range(27): a = (i - 13) / 13 * 1.42; x, y = P(a, .76); s.tube([P(a, .69) + (.05,), P(a, .82) + (.06,)], [.022, .006], 'c7b79a' if i % 2 else '7a3b20', flat=.6)
    s.rod((0, 0, 0), (0, .3, -.02), .03, '26282c metal'); s.box((0, .01, 0), (.35, .02, .16), '26282c metal', r=.01); s.patina(.3, 8, 3, '12301f', .5); return s, 40000
