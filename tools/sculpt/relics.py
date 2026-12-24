"""Twelve relics, each modelled on the real one."""
from kit import *

@piece
def trundholm_sun_chariot():
    # A bronze mare on a wheeled frame draws the disc of the sun: gilded on its day side, spirals all over.
    s = Piece((-1.55, -.02, -.5), (1.5, 1.35, .5), .0115); B = '6b5a36 metal'; D = '4c4630 metal'
    for x in (-1.15, -.55, .35, 1.1) :
        for z in (-.3, .3):
            s.ring((x, .24, z), .21, .018, B, tall=1.3); s.ball((x, .24, z), .035, B)
            for a in range(4): t = a * np.pi / 2 + .4; s.rod((x, .24, z), (x + .2 * np.cos(t), .24 + .2 * np.sin(t), z), .009, D)
        s.rod((x, .24, -.33), (x, .24, .33), .017, B)
    for z in (-.05, .05): s.rod((-1.2, .27, z), (1.15, .27, z), .016, B)
    s.rod((-.85, .27, 0), (-.85, .4, 0), .02, B)
    face = Sheet(-.44, -.44, .44, .44, 500)
    for r, w in ((.42, .012), (.35, .008), (.24, .008), (.13, .008), (.05, .01)): face.hoop((0, 0), r, w)
    for r, n, q in ((.295, 16, .036), (.185, 9, .04), (.09, 5, .026)):
        for i in range(n):
            a = i * TAU / n; c = (r * np.cos(a), r * np.sin(a)); face.hoop(c, q, .007); face.hoop(c, q * .5, .007); b = a + TAU / n; face.line([(c[0], c[1]), (r * np.cos(b), r * np.sin(b))], .005)
    with s.at((-.85, .8, 0)):
        s.disc((0, 0, 0), .45, .035, 'd9a637 gold', soft=.03); s.press(face, .012, '8a5f1c gold', 0)
        s.ring((0, 0, 0), .45, .02, B)
    # The mare: long neck, small head, straight legs and a banded mane.
    H = '5e5233 metal'; s.tube(curve([(.2, .82, 0), (.45, .8, 0), (.75, .8, 0), (.92, .84, 0)]), [.13, .15, .135, .15, .13], H)
    s.tube(curve([(.9, .86, 0), (1.04, 1.02, 0), (1.13, 1.17, 0)]), [.12, .085, .075], H, .05); s.tube([(1.13, 1.19, 0), (1.25, 1.13, 0), (1.34, 1.05, 0)], [.075, .055, .04], H, .03); s.ball((1.345, 1.045, 0), .042, H, .02)
    for z in (-.045, .045): s.rod((1.1, 1.24, z), (1.09, 1.31, z * 1.3), .022, H, .01, .006); s.ball((1.2, 1.19, z * 1.35), .014, 'e0b24a gold')
    s.tube(curve([(.92, 1.02, 0), (1.0, 1.15, 0), (1.08, 1.27, 0)]), .02, D, .01, flat=1.3)
    for x, z in ((.3, -.07), (.3, .07), (.86, -.07), (.86, .07)): s.tube([(x, .76, z), (x + .02, .52, z), (x, .29, z)], [.075, .04, .034], H, .04)
    s.tube(curve([(.2, .86, 0), (.08, .82, 0), (.05, .66, 0), (.06, .5, 0)]), [.03, .03, .022, .016], H, .02); s.rod((-.42, .8, 0), (.16, .84, 0), .008, D)
    for i in range(5): s.ring((.96 + i * .035, .92 + i * .055, 0), .1 - i * .006, .006, D, .005, turn=(0, 90, -48))
    s.rough(.004, 9); s.patina(.4, 6, 4, '2f4a3c', .5); return s, 30000

@piece
def dead_sea_scrolls():
    # The clay jar of Qumran with its bowl lid, and a parchment roll open beside it.
    s = Piece((-1.25, -.02, -.65), (1.25, 1.95, .75), .0125); C = 'b98d5f'
    s.lathe([(.27, 0), (.31, .06), (.33, .3), (.345, .8), (.34, 1.2), (.3, 1.32), (.23, 1.38), (.225, 1.5), (.245, 1.53)], C, p=(-.72, 0, -.1), wave=lambda a, y: .004 * np.sin(y * 70))
    s.lathe([(.29, 1.53), (.28, 1.6), (.2, 1.7), (.1, 1.75), (.085, 1.82), (.1, 1.86)], 'a97e54', p=(-.72, 0, -.1)); s.rod((-1.05, .95, .06), (-.8, 1.1, .27), .012, '7e5836', cut=True)
    P = 'd9bd86'
    with s.at((.42, .5, .1), (-24, 0, 0)):
        def leaf(x, y, z): w = .055 * np.sin(x * 5.2) - .1 * smooth(.45, .62, np.abs(x)) ; return np.maximum(np.maximum(np.abs(z - w) - .014, np.abs(y + .012 * np.sin(x * 23)) - .44 + .012 * np.sin(x * 61)), np.abs(x) - .66) * .75
        s.put(leaf, (-.7, -.48, -.2), (.7, .48, .1), P)
        for q in (-1, 1):
            def roll(x, y, z, q=q): a = np.sqrt((x - q * .68) ** 2 + (z + .02) ** 2); t = np.arctan2(z + .02, x - q * .68); return np.maximum(np.abs((a - .035 - .0045 * t + .014) % .028 - .014) - .0085, np.maximum(a - .125, np.abs(y) - .455 + .01 * np.sin(t * 5))) * .8
            s.put(roll, (q * .68 - .14, -.48, -.17), (q * .68 + .14, .48, .13), 'cda870')
    s.picture = ((-.16, .1, 1.0, .9), hebrew())
    s.rough(.006, 7); s.patina(.3, 4, 7, '6e4a2a', .5); return s, 20000

def hebrew():
    r = np.random.default_rng(4); im = Image.new('RGB', (1160, 800), (255, 250, 238)); d = ImageDraw.Draw(im); ink = (52, 32, 20)
    for c in range(3):
        for l in range(17):
            x, y = 1060 - c * 352, 52 + l * 42; end = x - 300 + r.random() * 40
            while x > end:
                w = int(r.choice([9, 14, 19, 22])); k = r.integers(0, 6)
                if k != 1: d.line([(x, y), (x - w, y)], fill=ink, width=5)
                d.line([(x - 1, y), (x - 2 - (k == 3) * 5, y + 20)], fill=ink, width=4)
                if k in (0, 4): d.line([(x - w + 2, y + (4 if k else 0)), (x - w, y + 20)], fill=ink, width=4)
                if k in (2, 4): d.line([(x, y + 20), (x - w, y + 20)], fill=ink, width=4)
                if k == 5: d.line([(x - w / 2, y), (x - w / 2 - 3, y + 14)], fill=ink, width=3)
                x -= w + (7 if r.random() < .8 else 20)
    return im

@piece
def crown_of_thorns():
    # A plaited ring of rushes in its crystal and gold hoop, as it is shown in Paris.
    s = Piece((-1.05, -.4, -1.05), (1.05, .45, 1.05), .013); r = np.random.default_rng(8); G = 'dcae48 gold'
    for j in range(9):
        o = r.random() * TAU; f = 7 + j % 3; pts = []
        for i in range(97): a = i * TAU / 96; q = .055 + .012 * (j % 3); pts.append(((.78 + q * np.cos(f * a + o)) * np.cos(a), q * np.sin(f * a + o) + .012 * np.sin(3 * a + j), (.78 + q * np.cos(f * a + o)) * np.sin(a)))
        s.tube(pts, .02 + .004 * (j % 2), ('a98a52', 'c0a368', '8f7340')[j % 3])
    for i in range(46):
        a = r.random() * TAU; b = np.array([np.cos(a), 0, np.sin(a)]); p = b * (.78 + r.uniform(-.05, .06)) + [0, r.uniform(-.05, .05), 0]; q = p + b * r.uniform(-.13, .17) + [0, r.uniform(-.13, .2), 0] + np.array([-b[2], 0, b[0]]) * r.uniform(-.1, .1)
        s.rod(p, q, .016, '7d6233', .012, .002)
    for i in range(16):
        a = i * TAU / 16
        for t in range(3): u = t * .035 - .035; s.ring(((.78) * np.cos(a + u), 0, .78 * np.sin(a + u)), .098, .008, G, turn=(0, -np.degrees(a + u), 0))
    for i in range(3):
        a = i * TAU / 3 + .5
        with s.at((.9 * np.cos(a), 0, .9 * np.sin(a)), (0, 90 - np.degrees(a), 0)):
            s.box((0, 0, 0), (.09, .13, .022), G, r=.02); s.ring((0, 0, .015), .062, .01, G); s.ball((0, 0, .02), (.045, .06, .025), 'a81f2c gloss')
            for q in (-1, 1): s.ball((q * .06, .1, .02), .016, G); s.ball((q * .06, -.1, .02), .016, '2c5a9c gloss')
    s.patina(.3, 8, 5, '3f2a12', .45); return s, 20000

@piece
def bimaran_casket():
    # A gold drum of arches with the Buddha between Brahma and Indra, and rows of garnets above and below.
    s = Piece((-.78, -.02, -.78), (.78, 1.5, .78), .0095); G = 'd8a23a gold'; D = 'a9761f gold'
    s.lathe([(.66, 0), (.7, .03), (.7, 1.42), (.66, 1.45)], G, wall=.06)
    for y in (.05, .27, 1.18, 1.4): s.ring((0, y, 0), .7, .018, D, turn=(90, 0, 0))
    for i in range(18):
        a = i * TAU / 18
        for y in (.16, 1.29):
            with s.at((.69 * np.sin(a), y, .69 * np.cos(a)), (0, np.degrees(a), 0)): s.ball((0, 0, .012), (.05, .062, .03), '8e1420 gloss'); s.ring((0, 0, .008), .06, .009, D, sq=(1, 1.15)); [s.ball((.118, q * .05, .01), .014, D) for q in (-1, 0, 1)]
    for i in range(8):
        a = i * TAU / 8
        with s.at((.7 * np.sin(a), 0, .7 * np.cos(a)), (0, np.degrees(a), 0)):
            s.tube(curve([(-.2, .78, -.01), (-.17, .98, .005), (0, 1.12, .012), (.17, .98, .005), (.2, .78, -.01)], 6), .02, D, .008)     # the pointed arch
            s.ball((0, 1.13, .01), .024, D)
        b = a + TAU / 16
        with s.at((.7 * np.sin(b), 0, .7 * np.cos(b)), (0, np.degrees(b), 0)):
            s.box((0, .55, 0), (.028, .22, .022), D, r=.008); s.box((0, .8, .0), (.055, .03, .03), D, r=.01); s.box((0, .32, 0), (.05, .025, .03), D, r=.01)
            s.tube([(-.05, .98, .01), (0, 1.03, .03), (.05, .98, .01)], .013, D); s.ball((0, .99, .02), (.02, .035, .02), D)      # an eagle in the spandrel
        kind = i % 4
        with s.at((.69 * np.sin(a), 0, .69 * np.cos(a)), (0, np.degrees(a), 0)):
            lean = (0, -.03, 0, .03)[kind]
            s.tube(curve([(lean, .84, .03), (0, .68, .035), (-lean, .5, .03), (0, .34, .02)], 5), [.05, .065, .07, .06, .075], G, .02); s.ball((lean, .94, .04), (.042, .055, .045), G, .012)
            for f in (-.05, 0, .05): s.tube([(f * .6, .74, .092), (f, .5, .098), (f * 1.2, .36, .085)], .007, D, .006)
            if kind == 0: s.disc((0, .94, .012), .1, .008, G, soft=.004); s.ball((0, 1.0, .04), .022, D, .01); s.tube([(.06, .82, .05), (.075, .72, .09), (.03, .8, .11)], .02, G, .01); s.tube([(-.06, .82, .05), (-.09, .68, .06), (-.07, .56, .08)], .02, G, .01)      # the Buddha, hand raised
            else: s.tube([(-.06, .82, .05), (-.05, .72, .1), (0, .77, .115)], .019, G, .01); s.tube([(.06, .82, .05), (.05, .72, .1), (0, .77, .115)], .019, G, .01); s.ball((0, 1.0 + .01 * kind, .04), (.03 + .008 * (kind == 2), .02, .03), D, .01)
            for q in (-1, 1): s.ball((q * .03, .33, .04), (.022, .014, .035), G, .01)
    s.patina(.18, 6, 2, '4a2f0c', .75); return s, 26000

@piece
def tooth_of_the_buddha():
    # The bell of seven gold caskets at Kandy, hung with chains and gems, a small bird at the crown.
    s = Piece((-.75, -.02, -.75), (.75, 2.25, .75), .0115); G = 'e0ab3c gold'; D = 'b57f22 gold'
    s.lathe([(.7, 0), (.72, .06), (.62, .09), (.6, .14), (.66, .19), (.6, .25), (.56, .3)], D)
    for i in range(28): a = i * TAU / 28; s.ball((.64 * np.sin(a), .1, .64 * np.cos(a)), (.05, .06, .05), G, .015)          # lotus petals
    s.lathe([(.56, .28), (.565, .4), (.54, .62), (.48, .86), (.38, 1.08), (.26, 1.24), (.17, 1.33)], G)
    s.lathe([(.17, 1.32), (.2, 1.35), (.2, 1.42), (.13, 1.44), (.14, 1.5), (.11, 1.52), (.115, 1.57), (.085, 1.6), (.09, 1.65), (.06, 1.69), (.05, 1.8), (.022, 1.98), (.008, 2.1)], D); s.ball((0, 2.12, 0), .034, 'd6e6ee gloss')
    R = lambda y: np.interp(y, [.28, .4, .62, .86, 1.08, 1.24, 1.33], [.56, .565, .54, .48, .38, .26, .17])
    for y, n, c in ((.36, 30, 'b01c30 gloss'), (.66, 26, '1f5fae gloss'), (.92, 20, '1f8f5a gloss'), (1.14, 14, 'b01c30 gloss')):
        s.ring((0, y, 0), R(y) + .004, .017, D, turn=(90, 0, 0))
        for i in range(n): a = i * TAU / n; s.ball(((R(y) + .016) * np.sin(a), y, (R(y) + .016) * np.cos(a)), .02, c)
    for i in range(12):                                                                       # garlands of chain
        a, b = i * TAU / 12, (i + 1) * TAU / 12
        for hi, lo in ((1.12, .16), (.9, .14), (.64, .12)):
            for t in np.linspace(0, 1, 15): u = a + (b - a) * t; y = hi - lo * 4 * t * (1 - t); s.ball(((R(y) + .018) * np.sin(u), y, (R(y) + .018) * np.cos(u)), .0125, 'f0c863 gold')
        with s.at(((R(.75) + .02) * np.sin(a), .77, (R(.75) + .02) * np.cos(a)), (0, np.degrees(a), 0)): s.ball((0, 0, 0), (.03, .045, .018), ('b01c30 gloss', '2a63b8 gloss', 'e8e2d0 gloss')[i % 3]); s.ring((0, 0, 0), .04, .007, D, sq=(1, 1.35))
    with s.at((0, .5, .57), (-4, 0, 0)):                                                          # the jewelled bird on the front
        s.ball((0, 0, .02), (.1, .07, .04), 'f2d27a gold', .01); s.tube(curve([(.07, .03, .03), (.12, .1, .03), (.1, .16, .035), (.15, .17, .04)]), [.03, .022, .025, .01], 'f2d27a gold', .02); s.ball((0, 0, .055), (.05, .035, .02), 'b01c30 gloss')
        for i in range(5): s.tube(curve([(-.07, 0, .02), (-.16, .02 + i * .035, .02), (-.2 + i * .014, .1 + i * .04, .015)]), [.018, .02, .012], ('1f8f5a gloss', 'f2d27a gold')[i % 2], .006)
    s.patina(.15, 7, 2, '5a3408', .7); return s, 26000

@piece
def antioch_chalice():
    # A plain silver cup inside an openwork cage of vines, birds and seated figures.
    s = Piece((-.75, -.02, -.75), (.75, 1.95, .75), .0105); S = '9c9587 metal'; V = 'a8946a metal'; r = np.random.default_rng(12)
    s.lathe([(.4, 0), (.42, .03), (.4, .07), (.24, .12), (.12, .17), (.1, .22), (.17, .28), (.18, .32), (.11, .38), (.12, .43)], V)
    prof = [(.12, .42), (.3, .5), (.46, .66), (.56, .9), (.61, 1.2), (.63, 1.5), (.64, 1.86)]; s.lathe(prof, S, wall=.04, wave=lambda a, y: .006 * np.sin(3 * a) * (y > 1.5)); R = lambda y: np.interp(y, [q[1] for q in prof], [q[0] for q in prof])
    P = lambda a, y, o=.02: ((R(y) + o) * np.sin(a), y, (R(y) + o) * np.cos(a))
    for i in range(12):                                                                       # vines climbing and winding into rings
        a = i * TAU / 12
        s.tube([P(a + .17 * np.sin(t * 9 + i), .5 + t * 1.12) for t in np.linspace(0, 1, 34)], .016, V, .008)
        for j in range(5):
            y = .7 + j * .2; b = a + .26 + .1 * (j % 2)
            s.tube([P(b + .115 * np.cos(t) * (.62 / R(y)) * (1 - t / 14), y + .075 * np.sin(t) * (1 - t / 14)) for t in np.linspace(0, 7.5, 20)], .011, V, .006)
            for q in range(3): s.ball(P(b + r.uniform(-.07, .07), y + r.uniform(-.05, .05), .03), (.02, .026, .016), 'b7a272 metal', .006)
    for i in range(10):
        a = i * TAU / 10 + .2; y = 1.32 if i % 2 else .92
        with s.at(P(a, y, .02), (0, np.degrees(a), 0)):                                            # Christ, the apostles and evangelists in high-backed chairs
            s.box((0, -.02, 0), (.085, .12, .02), '8d7b52 metal', r=.02); s.tube([(0, .1, .03), (0, 0, .045), (0, -.05, .07), (0, -.15, .06)], [.035, .05, .05, .05], 'b9a87e metal', .015); s.ball((0, .155, .045), (.032, .04, .034), 'c2b186 metal', .008)
            s.tube([(-.05, .08, .03), (-.07, 0, .07), (.0, .02, .09)], .016, 'b9a87e metal', .008); s.tube([(.05, .08, .03), (.09, .04, .06), (.09, .1, .08)], .016, 'b9a87e metal', .008)
    for i in range(44): a = i * TAU / 44; s.ball(P(a, 1.64, .015), (.032, .022, .02), V, .008)
    s.ring((0, 1.69, 0), R(1.69) + .006, .013, V, turn=(90, 0, 0)); s.ring((0, 1.6, 0), R(1.6) + .006, .012, V, turn=(90, 0, 0)); s.rough(.006, 8, 3); s.patina(.5, 5, 9, '3b3226', .85); return s, 30000

@piece
def blue_quran():
    # A leaf of indigo parchment, fifteen lines of gold Kufic.
    s = Piece((-1.2, -.02, -.12), (1.2, 1.7, .14), .011); edge = [(-1.12, .02), (-.5, .0), (.3, .03), (1.1, .01), (1.13, .6), (1.1, 1.2), (1.13, 1.62), (.4, 1.64), (-.3, 1.61), (-1.1, 1.64), (-1.13, 1.0), (-1.1, .5)]
    sh = Sheet(-1.2, -.02, 1.2, 1.7, 300); q = curve(edge + [edge[0]], 14); r = np.random.default_rng(5); sh.poly([(x + r.uniform(-.008, .008), y + r.uniform(-.008, .008)) for x, y in q])
    s.put(lambda x, y, z: np.maximum(sh.edge(x, y), np.abs(z - .03 * np.sin(x * 2.3 + .6) - .022 * np.sin(y * 3.1)) - .016) * .8, (-1.2, -.02, -.1), (1.2, 1.7, .1), 'f6f6fa')
    s.picture = ((-1.2, -.02, 1.2, 1.7), kufic()); return s, 9000
def kufic():
    r = np.random.default_rng(21); im = Image.new('RGB', (1440, 1032), (255, 255, 255)); d = ImageDraw.Draw(im); ink = (255, 205, 92); X, base, gap = 1300, 118, 58
    im.paste((52, 86, 134), (0, 0, 1440, 1032)); a = np.asarray(im, np.float32) * (1 + .3 * ndimage.gaussian_filter(r.standard_normal((1032, 1440, 1)), (22, 22, 0)) * 22); im = Image.fromarray(np.clip(a, 0, 255).astype('u1')); d = ImageDraw.Draw(im)
    for l in range(15):
        x, y = X, base + l * gap
        while x > 160:
            k = r.integers(0, 9); w = int(r.choice([26, 34, 48, 86, 120], p=[.3, .3, .2, .13, .07])); w = min(w, x - 130)
            d.rectangle([x - w, y - 7, x, y], fill=ink)                                                # the long flat base line
            if k in (0, 1, 2): d.polygon([(x - 8, y), (x, y), (x + 3, y - 34), (x - 5, y - 37)], fill=ink)
            elif k == 3: d.ellipse([x - 24, y - 20, x - 2, y], outline=ink, width=7)
            elif k == 4: d.arc([x - 34, y - 8, x, y + 20], 0, 150, fill=ink, width=7)
            elif k == 5: [d.rectangle([x - 6 - j * 11, y - 17, x - 1 - j * 11, y], fill=ink) for j in range(3)]
            elif k == 6: d.rectangle([x - w, y - 21, x, y - 15], fill=ink); d.rectangle([x - 6, y - 21, x, y], fill=ink)
            elif k == 7: d.polygon([(x - 8, y), (x, y), (x + 3, y - 34), (x - 5, y - 37)], fill=ink); d.polygon([(x - 26, y), (x - 18, y), (x - 9, y - 34), (x - 17, y - 37)], fill=ink)
            x -= w + (3 if r.random() < .55 else 16)
    d.ellipse([92, 560, 142, 610], outline=(208, 176, 110), width=5); d.ellipse([106, 574, 128, 596], fill=(208, 176, 110)); return im

@piece
def reliquary_of_sainte_foy():
    # The gold child saint enthroned at Conques, staring ahead, crowned and crusted with gems.
    s = Piece((-.75, -.02, -.65), (.75, 2.2, .8), .0115); G = 'd6a03a gold'; D = 'a87422 gold'; r = np.random.default_rng(3); gem = ['b3202e gloss', '2660a8 gloss', '2d8a58 gloss', 'e4ddcb gloss', '6b3f92 gloss']
    s.box((0, .06, .04), (.6, .06, .52), D, r=.02); s.box((0, .52, -.18), (.46, .42, .3), G, r=.02)                       # the throne
    for x in (-.5, .5):
        for z in (-.46, .12): s.rod((x, .1, z), (x, 1.25 if z < 0 else .98, z), .045, D); s.ball((x, 1.3 if z < 0 else 1.03, z), .075, 'd8e4ea gloss')
        s.rod((x, .9, -.46), (x, .9, .12), .035, D)
    s.box((0, .95, -.45), (.46, .28, .03), D, r=.015)
    s.tube([(0, 1.42, -.05), (0, 1.12, -.02), (0, .86, 0)], [.2, .27, .33], G, .06); s.ball((0, .8, .2), (.4, .17, .36), G, .1)     # body and lap
    s.tube([(0, .74, .46), (0, .42, .5), (0, .14, .5)], [.26, .3, .37], G, .1); [s.ball((q * .13, .13, .74), (.075, .05, .12), D, .02) for q in (-1, 1)]
    for q in (-1, 1): s.tube(curve([(q * .2, 1.38, 0), (q * .38, 1.12, .1), (q * .33, .98, .38), (q * .3, 1.0, .58)]), [.1, .11, .085, .055], G, .05); s.ball((q * .3, 1.01, .63), .06, D, .02); s.rod((q * .3, 1.06, .65), (q * .3, 1.17, .65), .022, D)
    s.rod((0, 1.4, 0), (0, 1.55, .02), .12, D, .03); s.ball((0, 1.73, .03), (.2, .25, .2), 'e2b250 gold', .03); s.ball((0, 1.62, .1), (.13, .13, .13), 'e2b250 gold', .06)   # the late Roman face
    s.rod((0, 1.78, .22), (0, 1.69, .265), .024, 'e2b250 gold', .03, .034); s.ball((0, 1.6, .215), (.055, .014, .02), D, .006); s.rod((-.05, 1.615, .222), (.05, 1.615, .222), .006, '7c5010 gold')
    for q in (-1, 1): s.ball((q * .08, 1.755, .195), (.05, .03, .03), 'f4f0e4 gloss', .004); s.ball((q * .08, 1.755, .222), .018, '1c2c55 gloss'); s.tube(curve([(q * .03, 1.81, .215), (q * .09, 1.83, .2), (q * .15, 1.8, .16)]), .012, D, .008); s.ball((q * .2, 1.7, .02), (.03, .06, .03), D, .01); s.rod((q * .21, 1.62, .03), (q * .22, 1.5, .05), .016, gem[1])
    s.ring((0, 1.88, .02), .205, .028, D, turn=(90, 0, 0), tall=1.6)
    for a, b in ((0, 0), (90, 0)): s.tube([(.2 * np.cos(t) * np.cos(np.radians(a)), 1.9 + .2 * np.sin(t), .02 + .2 * np.cos(t) * np.sin(np.radians(a))) for t in np.linspace(0, np.pi, 14)], .02, D)
    s.ball((0, 2.12, .02), .035, gem[0])
    for i in range(8):
        a = i * TAU / 8; s.ball((.23 * np.sin(a), 1.88, .02 + .23 * np.cos(a)), .024, gem[i % 5]); s.ball((.21 * np.sin(a + .39), 1.97, .02 + .21 * np.cos(a + .39)), .03, D, .01)
    def stud(p, k, sz=.03): s.ball(p, sz * 1.35, D, .006); s.ball(np.array(p) + [0, 0, sz * .7], sz, gem[k % 5])
    for i in range(7): stud((-.36 + i * .12, .2, .86 - .02 * abs(i - 3)), i)
    for i in range(6): stud((0, .28 + i * .085, .8 - .005 * i), i, .026)
    for i in range(5): t = (i - 2) * .11; stud((t, 1.38 - .25 * (1 - (t / .25) ** 2) * .4, .2 - abs(t) * .3), i, .026)
    for j in range(26):
        q = r.choice([-1, 1]); stud((q * r.uniform(.08, .28), r.uniform(.25, .66), .765 - r.uniform(0, .03)), j, r.uniform(.014, .024))
    s.patina(.18, 6, 5, '4c2f08', .75); return s, 30000

@piece
def iron_crown_of_lombardy():
    # Six hinged plates of gold and green enamel, gold rosettes and gems, held by a thin ring within.
    s = Piece((-1.05, -.02, -1.05), (1.05, .62, 1.05), .0115); G = 'dfae45 gold'; E = '1f7a4d gloss'; gem = ['a51c28 gloss', '28519c gloss', '6e47a0 gloss', 'a51c28 gloss']
    s.lathe([(.9, .05), (.92, .07), (.92, .53), (.9, .55)], G, wall=.045); s.ring((0, .3, 0), .865, .018, '55524e metal', turn=(90, 0, 0), tall=1.8)
    P = lambda a, y, o=0: ((.925 + o) * np.sin(a), y, (.925 + o) * np.cos(a))
    for i in range(6):
        a = i * TAU / 6
        s.rod(P(a + TAU / 12, .07), P(a + TAU / 12, .53), .02, 'c08d2c gold')
        for y in (.09, .51): s.tube([P(a + t, y, .006) for t in np.linspace(-.5, .5, 14)], .015, 'c08d2c gold')
        for col, da in ((0, -.27), (1, .02), (2, .31)):
            for row, y in enumerate((.19, .41)):
                with s.at(P(a + da, y), (0, np.degrees(a + da), 0)):
                    if col == 1: continue
                    s.box((0, 0, 0), (.105, .085, .008), E, r=.008)
                    for q in range(5): b = q * TAU / 5 + col; s.ball((.045 * np.cos(b), .045 * np.sin(b), .012), (.024, .024, .012), G)
                    s.ball((0, 0, .012), .017, ('e8e0c8 gloss', 'a51c28 gloss')[(row + col) % 2])
        with s.at(P(a + .02, .3), (0, np.degrees(a + .02), 0)):
            for j, y in enumerate((-.14, 0, .14)): s.ball((0, y, .005), (.055, .055, .026), 'c08d2c gold', .006); s.ball((0, y, .025), (.038, .042, .026), gem[(i + j) % 4])
        if i in (0, 3): s.ball(P(a + .165, .3, .012), (.03, .1, .02), G, .006)
    s.patina(.14, 7, 5, '51330a', .7); return s, 24000

@piece
def shrine_of_the_three_kings():
    # Cologne's gold basilica: two shrines side by side and a third above, prophets and kings under every arch.
    s = Piece((-.82, -.02, -1.15), (.82, 1.95, 1.15), .0125); G = 'd9a43a gold'; D = 'a3701e gold'; B = '26508e gloss'; r = np.random.default_rng(6); gem = ['b3202e gloss', '2660a8 gloss', '2d8a58 gloss', 'e4ddcb gloss']
    s.box((0, .06, 0), (.76, .06, 1.08), D, r=.02)
    def gable(w, y0, y1, roof, zz, x=0): s.put(lambda px, y, z: np.maximum(np.maximum(np.abs(z) - zz, y0 - y), np.maximum(np.abs(px - x) - w, (y - y1 + np.abs(px - x) * roof) / np.hypot(1, roof))), (x - w, y0, -zz), (x + w, y1, zz), G)
    gable(.34, .12, 1.12, .9, 1.0, -.35); gable(.34, .12, 1.12, .9, 1.0, .35); gable(.36, .9, 1.8, .85, .98)
    def figure(x, y, z, turn, size, k):
        with s.at((x, y, z), (0, turn, 0), size):
            s.tube(curve([(0, .36, .02), (0, .24, .05), (.01, .1, .07), (0, 0, .06)], 4), [.05, .065, .07, .08], G, .02); s.ball((0, .46, .035), (.037, .047, .04), 'e6ba5a gold', .01); s.ball((0, .5, .02), (.045, .02, .045), D, .006)
            s.tube([(-.05, .34, .04), (-.06, .22, .1), (.02, .26, .12)], .02, G, .01); s.tube([(.05, .34, .04), (.08, .2, .09), (.03 + .04 * (k % 2), .16 + .1 * (k % 3), .13)], .02, G, .01)
    def arch(x, y, z, turn, w, h, k):
        with s.at((x, y, z), (0, turn, 0)):
            s.box((0, h * .5, 0), (w * .8, h * .5, .012), B if k % 2 else '7c2430 gloss', r=.01)
            for q in (-1, 1): s.rod((q * w, 0, .03), (q * w, h * .72, .03), .017, ('2660a8 gloss', D)[k % 2]); s.ball((q * w, h * .74, .03), .026, D); s.ball((q * w, 0, .03), .026, D)
            s.tube([(w * np.cos(t), h * .74 + w * .95 * np.sin(t) ** (.7 if k % 2 else 1), .035) for t in np.linspace(0, np.pi, 11)], .018, D)
    for i in range(6):                                                                      # along both flanks, two storeys
        z = -.82 + i * .328
        for q in (-1, 1): arch(q * .69, .17, z, q * 90, .13, .5, i); figure(q * .7, .2, z, q * 90, .95, i); arch(q * .36, 1.02, z, q * 90, .125, .38, i + 1); figure(q * .37, 1.04, z, q * 90, .72, i + 2)
    for q in (-1, 0, 1): arch(q * .35, .17, 1.0, 0, .14, .62, q + 1); figure(q * .35, .2, 1.01, 0, 1.12, q + 2)            # the front: the Virgin, the kings, the baptism
    arch(0, .95, .98, 0, .16, .5, 0); figure(0, .98, .99, 0, 1.0, 1); [figure(q * .25, .98, .98, 0, .7, q + 3) for q in (-1, 1)]
    for zz, y0, w, roof, x0 in ((1.0, 1.12, .34, .9, -.35), (1.0, 1.12, .34, .9, .35), (.98, 1.8, .36, .85, 0)):
        for z in np.linspace(-zz, zz, 21): s.ball((x0, y0 + .015, z), (.018, .035, .02), D, .01)
        for e in (-1, 1): [s.ball((x0 + t * w, y0 - abs(t) * w * roof + .02, e * zz), .021, gem[int(abs(t) * 7) % 4] if e > 0 else D) for t in np.linspace(-1, 1, 11)]
        for e in (-1, 1): s.ball((x0, y0 + .08, e * zz), .045, D)
    for i in range(60):
        x = r.uniform(-.7, .7); s.ball((x, .885 + r.uniform(-.02, .02), 1.0), r.uniform(.012, .022), gem[i % 4])
        s.ball((r.uniform(-.74, .74), .1, 1.08), .016, gem[i % 4])
    for i in range(30): q = 1 if i % 2 else -1; s.ball((q * .765, .07, -1.0 + i * .069), .02, gem[i % 4])
    s.patina(.2, 6, 3, '4a2c08', .75); return s, 40000

@piece
def cloisters_cross():
    # Walrus ivory, a tree with its branches cut, crowded with tiny figures and lines of Latin.
    s = Piece((-.72, -.02, -.16), (.72, 2.3, .2), .0085); I = 'd9bd92 satin'; D = 'b08c5e satin'; r = np.random.default_rng(9)
    s.box((0, 1.1, 0), (.062, 1.0, .042), I, r=.012); s.box((0, 1.62, 0), (.52, .06, .042), I, r=.012)
    for i in range(17):                                                                       # lopped branches of the tree of life
        y = .22 + i * .072
        for q in (-1, 1): s.ball((q * .066, y + (q > 0) * .034, .0), (.022, .017, .034), I, .012)
    for i in range(6):
        for q in (-1, 1):
            for e in (-1, 1): s.ball((q * (.16 + i * .056), 1.62 + e * .063, 0), (.017, .02, .034), I, .012)
    t = Sheet(-.06, .12, .06, 1.45, 520)
    for i, ch in enumerate('CHAM RIDET DVM NVDA VIDET PVDIBVNDA PARENTIS'): t.text((-.028 if i % 2 else .028, 1.42 - i * .029), ch, .04)
    s.press(t, .008, '7a5a36', 0); w = Sheet(-.48, 1.57, .48, 1.67, 520); w.text((-.28, 1.62), 'IVDEI RISERE', .036); w.text((.29, 1.62), 'DEI PENAM', .036); s.press(w, .008, '7a5a36', 0)
    def crowd(p, w, h, n, seed):
        q = np.random.default_rng(seed)
        with s.at(p):
            s.box((0, 0, 0), (w, h, .05), I, r=.015); s.box((0, 0, .05), (w - .02, h - .02, .02), None, cut=True)
            for e in (-1, 1): s.rod((-w, e * h, .045), (w, e * h, .045), .012, D); s.rod((e * w, -h, .045), (e * w, h, .045), .012, D)
            for i in range(n):
                x = -w * .72 + (i % 3) * w * .72 + q.uniform(-.012, .012); y = h * (.42 - .85 * (i // 3) / max(1, (n - 1) // 3)) ; a = q.uniform(-.02, .02)
                s.tube([(x, y, .05), (x + a, y - .055, .058), (x + a * 2, y - .1, .05)], [.018, .024, .026], I, .008); s.ball((x - a, y + .034, .062), (.017, .02, .017), I, .004); s.rod((x, y - .01, .068), (x + q.uniform(-.05, .05), y - .03 + q.uniform(-.02, .05), .074), .008, D, .004)
    crowd((0, 2.13, 0), .115, .125, 9, 1); crowd((.6, 1.62, 0), .1, .125, 9, 2); crowd((-.6, 1.62, 0), .1, .125, 9, 3)
    s.disc((0, 1.62, .03), .155, .035, I, soft=.012); s.disc((0, 1.62, .068), .125, .018, None, cut=True); s.ring((0, 1.62, .062), .145, .011, D)
    for i in range(12): a = i * TAU / 12; s.ball((.095 * np.cos(a), 1.62 + .095 * np.sin(a), .058), (.017, .022, .015), I, .006)
    s.tube(curve([(0, 1.69, .06), (0, 1.62, .07), (.012, 1.55, .06)]), [.018, .03, .02], I, .008); s.ball((0, 1.72, .068), .02, I, .004); s.tube(curve([(-.05, 1.68, .06), (-.015, 1.66, .075), (.05, 1.7, .06)]), .01, D, .005)     # Moses and the brazen serpent
    s.lathe([(.16, 0), (.17, .02), (.16, .07), (.1, .1), (.075, .13)], '3b332c satin'); s.patina(.3, 6, 3, '5e3f20', .85); return s, 34000

@piece
def shroud_of_turin():
    # The long linen, hung as it is shown: a faint man front and back, scorch lines and the patches of 1534.
    s = Piece((-1.75, -.02, -.2), (1.75, 1.25, .25), .0125)
    def cloth(x, y, z): w = .022 * np.sin(x * 9 + np.sin(y * 3)) * (.4 + y) + .012 * np.sin(x * 23 + 2); return np.maximum(np.maximum(np.abs(z - w - .02) - .013, np.abs(x) - 1.6 - .006 * np.sin(y * 40)), np.maximum(.1 - y - .01 * np.sin(x * 6), y - 1.12)) * .8
    s.put(cloth, (-1.65, .05, -.1), (1.65, 1.15, .14), 'd6c4a0'); s.rod((-1.7, 1.13, .02), (1.7, 1.13, .02), .035, '4a3423 satin')
    for x in (-1.66, 1.66): s.rod((x, 0, .02), (x, 1.13, .02), .03, '4a3423 satin'); s.box((x, .02, .02), (.06, .02, .16), '4a3423 satin', r=.01); s.ball((x, 1.17, .02), .045, 'b98f43 gold')
    s.picture = ((-1.6, .1, 1.6, 1.12), linen()); s.patina(.15, 3, 3, '8b7450', .4); return s, 16000
def linen():
    W, H = 1600, 510; r = np.random.default_rng(2); a = np.ones((H, W)); y, x = np.mgrid[0:H, 0:W]
    def soft(im, b): return ndimage.gaussian_filter(np.asarray(im, float) / 255, b)
    body = Image.new('L', (W, H)); d = ImageDraw.Draw(body); c = H // 2
    for back, o, q in ((0, 770, -1), (1, 830, 1)):                                                  # head to head at the middle, feet at the ends
        X = lambda t: o + q * t
        def bar(p, w, v): d.line([(X(a), c + b) for a, b in p], fill=v, width=w, joint='curve'); [d.ellipse([X(a) - w / 2, c + b - w / 2, X(a) + w / 2, c + b + w / 2], fill=v) for a, b in p]
        bar([(40, 0), (72, 0)], 58, 130); bar([(28, -34), (105, -38)], 16, 120); bar([(28, 34), (105, 38)], 16, 120)               # head and hair
        bar([(150, -44), (150, 44)], 62, 120); bar([(180, -26), (300, -18)], 70, 105); bar([(180, 26), (300, 18)], 70, 105); bar([(330, -26), (470, -24), (640, -16)], 46, 120); bar([(330, 26), (470, 24), (640, 16)], 46, 120)
        if not back: bar([(150, -76), (270, -88), (335, -10)], 24, 150); bar([(150, 76), (270, 88), (325, 14)], 24, 150); bar([(52, -11), (58, -11)], 10, 60); bar([(52, 11), (58, 11)], 10, 60); bar([(48, 0), (76, 0)], 9, 220); bar([(86, -9), (86, 9)], 7, 210); bar([(98, 0), (112, 0)], 22, 190)
        else: bar([(110, 0), (150, 0)], 34, 110); bar([(655, -14), (690, -14)], 24, 170); bar([(655, 14), (690, 14)], 24, 170)
    m = soft(body, 9) * (.75 + .5 * ndimage.gaussian_filter(r.standard_normal((H, W)), 3) * 3); im = np.stack([np.full((H, W), v, float) for v in (247, 236, 212)], -1); im -= m[..., None] * np.array([92, 112, 128])
    b = Image.new('L', (W, H)); d = ImageDraw.Draw(b)
    for px, py in ((770 - 325, 0), (770 - 200, 62), (770 - 30, -12), (770 - 690, 6)): [d.ellipse([u - 4, v - 4, u + 5, v + 4], fill=200) for u, v in r.normal((px, c + py), 7, (9, 2))]
    im -= soft(b, 1.6)[..., None] * np.array([60, 125, 130]); e = Image.new('L', (W, H)); p = Image.new('L', (W, H)); de, dp = ImageDraw.Draw(e), ImageDraw.Draw(p)
    for yy in (c - 128, c + 128):
        de.line([(0, yy), (W, yy)], fill=150, width=7)
        for k in range(8): X = 100 + k * 200; dp.polygon([(X - 34, yy), (X, yy - 44), (X + 34, yy), (X, yy + 44)], fill=255); de.polygon([(X - 44, yy), (X, yy - 58), (X + 44, yy), (X, yy + 58)], outline=220, width=9)
    im -= soft(e, 2.5)[..., None] * np.array([95, 125, 135]); q = soft(p, 1)[..., None]; im = im * (1 - q) + np.array([250, 241, 222]) * q
    im *= (1 + .025 * np.sin((x + y) * 1.1) + .02 * r.standard_normal((H, W)))[..., None]; return Image.fromarray(np.clip(im, 0, 255).astype('u1'))
