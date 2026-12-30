"""The great pieces that belong to one wonder alone. Run from the project root: python3 tools/wonder_works.py
The stone of Göbekli Tepe is a model of its own: python3 tools/sculpt/make.py vulture_stone"""
import sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image, ImageDraw
import pages as P
from paint import paint, curve
Z, W = P.Z, P.W

def leaf(name, maker, tone, col, first, body, date, weave=False, seed=5):
    im = P.paper(tone, seed, weave); d = ImageDraw.Draw(im)
    for a in (22, 27): d.rectangle([a * Z, a * Z, (W - a) * Z, (P.H - a) * Z], outline=col, width=Z)
    P.middle(d, 58, maker.upper(), P.font(P.CINZEL, 19), P.INK); s = 44
    while d.textlength(name, font=P.font(P.CINZEL, s)) > (W - 100) * Z: s -= 1
    P.middle(d, 92, name, P.font(P.CINZEL, s), col); P.rule(d, 162, 300, col); y = 190
    for l in first: P.middle(d, y, l, P.font(P.DEJA, 25), col); y += 40
    P.rule(d, y + 10, 120, col); y += 40
    for l in body: P.middle(d, y, l, P.font(P.DEJA, 21), P.INK); y += 34
    P.middle(d, P.H - 66, date, P.font(P.LATO, 17), P.INK); return im, d

def pinakes():
    im, d = leaf("The Pinakes", "Callimachus of Cyrene", P.PAPYRUS, (30, 74, 104), ["πίνακες τῶν ἐν πάσῃ παιδείᾳ", "διαλαμψάντων"],
        ["ῥητορικά · epic and oratory", "νόμοι · laws", "φιλόσοφα · philosophy", "ἰατρικά · medicine", "ἱστορικά · histories", "παντοδαπά · all that is left over", "", "each by name, by father, by city,", "by first line and number of lines"], "c. 245 BC", True)
    P.save(im, "The Pinakes")

def athos():
    im, d = leaf("Codex Athous Lavrensis", "The Great Lavra", P.VELLUM, (146, 34, 34), ["ἀρχὴ τοῦ εὐαγγελίου", "Ἰησοῦ Χριστοῦ"],
        ["καθὼς γέγραπται ἐν τῷ Ἠσαΐᾳ", "τῷ προφήτῃ· ἰδοὺ ἀποστέλλω", "τὸν ἄγγελόν μου πρὸ προσώπου", "σου, ὃς κατασκευάσει", "τὴν ὁδόν σου·"], "8th or 9th century", seed=21)
    g = (196, 150, 60); c = W * Z // 2
    for k in range(9): x = c + (k - 4) * 44 * Z; d.ellipse([x - 16 * Z, 560 * Z, x + 16 * Z, 592 * Z], outline=g, width=3 * Z); d.line([(x, 552 * Z), (x, 600 * Z)], fill=(146, 34, 34), width=Z)
    d.rectangle([c - 14 * Z, 620 * Z, c + 14 * Z, 706 * Z], fill=g); d.rectangle([c - 40 * Z, 642 * Z, c + 40 * Z, 664 * Z], fill=g)
    P.save(im, "Codex Athous Lavrensis")

def sydney():
    im, d = leaf("The Eighth Wonder", "Alan John", P.LAID, (24, 78, 104), ["An opera in two acts"], ["about a house of shells", "and the people who built it"], "1995", seed=33)
    base = 560
    def shell(x, w, h, lean):
        pts = [(x, base)] + [(x + w * t, base - h * math.sin(math.pi * .5 * t ** .8)) for t in np.linspace(0, 1, 24)] + [(x + w + lean, base)]
        d.polygon([(a * Z, b * Z) for a, b in pts], fill=(250, 246, 234), outline=(24, 78, 104), width=2 * Z)
        for k in range(1, 7): d.line([((x + w + lean * k / 7) * Z, base * Z), ((x + w) * Z, (base - h) * Z)], fill=(150, 172, 180), width=Z)
    for a in ((120, 62, 60, 34), (170, 84, 96, 46), (238, 104, 136, 54), (338, 70, 90, 40), (400, 54, 58, 30)): shell(*a)
    d.rectangle([104 * Z, base * Z, 496 * Z, (base + 16) * Z], fill=(176, 142, 116))
    for k in range(5): y = (600 + k * 12) * Z; d.line([(96 * Z, y), (504 * Z, y)], fill=(70, 60, 50), width=Z)
    for k, n in enumerate([4, 2, 3, 5, 6, 5, 3, 1, 2, 4, 6, 7]):
        x = (128 + k * 31) * Z; y = (654 - n * 6) * Z; d.ellipse([x - 7 * Z, y - 5 * Z, x + 7 * Z, y + 5 * Z], fill=(30, 26, 24)); d.line([(x + 6 * Z, y), (x + 6 * Z, y - 36 * Z)], fill=(30, 26, 24), width=2 * Z)
    P.save(im, "The Eighth Wonder")

def lohengrin():
    w, h = 1100, 760; im = Image.new('RGB', (w, h)); d = ImageDraw.Draw(im); r = np.random.default_rng(3)
    for y in range(h):      # evening over the river Scheldt
        t = min(1, y / 420); d.line([(0, y), (w, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip((92, 128, 172), (250, 208, 140))))
    d.ellipse([720, 220, 830, 330], fill=(255, 240, 196))
    for x0, top, c in ((0, 330, (126, 138, 158)), (260, 360, (112, 128, 140)), (640, 340, (120, 132, 146))): d.polygon(curve([(x0 - 200, 430), (x0, top), (x0 + 140, top + 34), (x0 + 260, top - 24), (x0 + 480, 430)]) + [(x0 + 480, 440)], fill=c)
    d.rectangle([0, 424, w, h], fill=(84, 118, 132))
    for _ in range(420): x, y = r.integers(0, w), int(430 + 330 * r.random() ** 1.4); l = int(14 + (y - 420) * .3); c = [(238, 204, 146), (58, 92, 112), (128, 156, 160)][r.integers(0, 3)]; d.line([(x, y), (x + l, y)], fill=c, width=2 + (y - 420) // 110)
    d.polygon([(0, 300), (70, 306), (70, 262), (120, 262), (120, 310), (230, 318), (230, 470), (0, 500)], fill=(150, 126, 104)); d.polygon([(66, 264), (95, 196), (124, 264)], fill=(110, 60, 52))
    for k in range(5): d.rectangle([20 + k * 42, 350, 34 + k * 42, 392], fill=(74, 58, 54))
    d.polygon([(0, 500), (260, 470), (330, 540), (210, 640), (0, 700)], fill=(86, 104, 58))
    for k in range(9):      # the people of Brabant on the bank
        x, y = 30 + k * 30, 566 - (k * 37) % 46; c = [(150, 36, 40), (36, 66, 120), (206, 164, 74), (70, 96, 62), (216, 206, 190)][k % 5]
        d.polygon([(x - 13, y + 62), (x - 8, y), (x + 8, y), (x + 13, y + 62)], fill=c); d.ellipse([x - 7, y - 16, x + 7, y], fill=(222, 180, 146)); d.line([(x + 6, y + 10), (x + 24, y - 8)], fill=c, width=6)
    d.polygon(curve([(560, 560), (600, 610), (740, 624), (850, 600), (890, 540)]) + [(850, 566), (600, 570)], fill=(196, 150, 70), outline=(108, 72, 34)); d.line(curve([(566, 560), (690, 586), (884, 544)]), fill=(244, 214, 130), width=6)
    d.polygon([(700, 572), (706, 440), (722, 414), (748, 414), (764, 440), (772, 572)], fill=(206, 212, 222), outline=(98, 106, 124)); d.polygon(curve([(716, 424), (690, 500), (676, 580)]) + [(712, 578), (724, 440)], fill=(238, 238, 244)); d.polygon(curve([(754, 424), (790, 500), (806, 566)]) + [(766, 570), (750, 440)], fill=(238, 238, 244))
    d.ellipse([718, 372, 752, 414], fill=(230, 190, 156)); d.pieslice([712, 360, 758, 410], 180, 360, fill=(212, 218, 228)); d.polygon([(728, 366), (704, 342), (724, 344), (736, 362), (750, 340), (768, 342), (746, 368)], fill=(250, 250, 252)); d.line([(782, 392), (782, 574)], fill=(230, 224, 200), width=5); d.ellipse([752, 446, 800, 512], fill=(240, 236, 224), outline=(196, 150, 70), width=4)
    d.polygon(curve([(392, 596), (420, 552), (490, 544), (548, 566), (556, 600), (500, 628), (430, 624), (392, 596)]), fill=(250, 248, 242), outline=(170, 172, 180)); d.line(curve([(410, 590), (384, 540), (400, 484), (376, 462), (352, 474)]), fill=(250, 248, 242), width=20, joint='curve'); d.polygon([(356, 464), (326, 482), (354, 486)], fill=(226, 130, 48)); d.arc([440, 540, 540, 610], 190, 330, fill=(190, 194, 204), width=5)
    d.line(curve([(410, 560), (480, 600), (566, 566)]), fill=(228, 190, 92), width=4)
    im.resize((1100, 760)); out = paint(im, (1080, 746), 'oil', 11); out.save('art/works/the_arrival_of_lohengrin.webp', quality=86, method=5); print('the_arrival_of_lohengrin')

if __name__ == '__main__':
    for f in (pinakes, athos, sydney, lohengrin): f()
