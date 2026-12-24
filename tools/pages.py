"""Pages for the great writings, with their real words, and engraved opening bars for the great music.
Writes art/works/*.webp. Run from the project root: python3 tools/pages.py [writing|music]"""
import sys, os, re, textwrap
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import songs
W, H, Z = 600, 800, 2
CINZEL, LATO = 'art/Cinzel.ttf', 'art/Lato.ttf'
DEJA = '/usr/share/fonts/truetype/dejavu/DejaVuSerif.ttf'; SANS = '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf'
INK = (52, 36, 24)
def font(p, s): return ImageFont.truetype(p, int(s * Z))
def slug(name):
    for a, b in ('āa', 'ṣs', 'üu', 'ée'): name = name.lower().replace(a, b)
    return re.sub('[^a-z0-9_]', '', name.replace(' ', '_').replace('-', '_'))
def noise(seed, scale):
    r = np.random.default_rng(seed); k = (max(2, H * Z // scale), max(2, W * Z // scale))
    return np.asarray(Image.fromarray((r.random(k) * 255).astype(np.uint8)).resize((W * Z, H * Z), Image.BICUBIC), float) / 255
def paper(tone, seed, weave=False):
    g = .5 * noise(seed, 300) + .3 * noise(seed + 1, 70) + .2 * noise(seed + 2, 5)
    y, x = np.mgrid[0:H * Z, 0:W * Z]; e = np.minimum(np.minimum(x, W * Z - x), np.minimum(y, H * Z - y)) / Z
    shade = .86 + .24 * g - .3 * np.exp(-e / 26) - .1 * np.exp(-e / 6)
    if weave: shade *= 1 + .045 * np.sin(x / 3.1 + 3 * noise(seed + 3, 90)) + .045 * np.sin(y / 3.3 + 3 * noise(seed + 4, 90))
    im = np.array(tone, float)[None, None] * shade[..., None]
    return Image.fromarray(np.clip(im, 0, 255).astype(np.uint8))
def save(im, name):
    os.makedirs('art/works', exist_ok=True); im.resize((W, H), Image.LANCZOS).save('art/works/%s.webp' % slug(name), quality=84); print(slug(name))
def middle(d, y, s, f, fill): d.text((W * Z / 2, y * Z), s, font=f, fill=fill, anchor='mt')
def rule(d, y, w, col):
    d.line([((W - w) * Z / 2, y * Z), ((W + w) * Z / 2, y * Z)], fill=col, width=Z); r = 4 * Z; c = W * Z / 2
    d.polygon([(c - r, y * Z), (c, y * Z - r), (c + r, y * Z), (c, y * Z + r)], fill=col)

PAPYRUS, VELLUM, LAID, SILK = (222, 190, 132), (238, 219, 178), (240, 228, 202), (232, 214, 170)
# title: paper, colour of the capitals, the first words as they were first written, script, further words
PAGES = {
"The Iliad": (PAPYRUS, (140, 48, 30), ["μῆνιν ἄειδε θεὰ", "Πηληϊάδεω Ἀχιλῆος"], DEJA),
"The Odyssey": (PAPYRUS, (30, 74, 104), ["ἄνδρα μοι ἔννεπε, μοῦσα,", "πολύτροπον"], DEJA),
"Ode to Aphrodite": (PAPYRUS, (150, 60, 74), ["ποικιλόθρον᾽ ἀθανάτ᾽", "Ἀφρόδιτα"], DEJA),
"The Histories": (PAPYRUS, (122, 72, 24), ["Ἡροδότου Ἁλικαρνησσέος", "ἱστορίης ἀπόδεξις ἥδε"], DEJA),
"Quiet Night Thought": (SILK, (156, 36, 28), ["Jìng yè sī"], DEJA),
"The Tale of Genji": (SILK, (120, 40, 90), ["Genji monogatari"], DEJA),
"Masnavi": (VELLUM, (20, 82, 110), ["بشنو این نی چون شکایت می‌کند"], SANS),
"The Divine Comedy": (VELLUM, (146, 34, 34), ["Nel mezzo del cammin di nostra vita", "mi ritrovai per una selva oscura"], DEJA),
"Hamlet": (LAID, (60, 30, 22), ["The Tragicall Historie of", "Hamlet, Prince of Denmarke"], DEJA),
"Sonnet 18": (LAID, (60, 30, 22), ["Shall I compare thee to a Summers day?", "Thou art more louely and more temperate"], DEJA),
"Don Quixote": (LAID, (120, 62, 20), ["En un lugar de la Mancha, de cuyo", "nombre no quiero acordarme"], DEJA),
"Pride and Prejudice": (LAID, (40, 66, 96), ["In three volumes", "By the Author of “Sense and Sensibility”"], DEJA),
"War and Peace": (LAID, (96, 30, 34), ["Война и миръ"], DEJA)}

def items():
    t = open('src/collection.gd').read()
    return {m[1]: m.groups()[1:] for m in re.finditer(r'^"([^"]+)": \["(\w+)", "([^"]*)", "([^"]*)", "([^"]*)", "([^"]*)", "([^"]*)"\]', t, re.M)}
def writing():
    all_ = items()
    for k, (name, (tone, col, first, script)) in enumerate(PAGES.items()):
        _, maker, _, date, _, words = all_[name]
        im = paper(tone, 40 + k * 7, tone is PAPYRUS); d = ImageDraw.Draw(im)
        for a in (22, 27): d.rectangle([a * Z, a * Z, (W - a) * Z, (H - a) * Z], outline=col, width=Z)
        middle(d, 58, maker.upper(), font(CINZEL, 19), INK)
        s = 44
        while d.textlength(name, font=font(CINZEL, s)) > (W - 100) * Z: s -= 1
        middle(d, 92, name, font(CINZEL, s), col); rule(d, 162, 300, col)
        y = 188
        for l in first:
            s = 25
            while d.textlength(l, font=font(script, s)) > (W - 100) * Z: s -= 1
            middle(d, y, l, font(script, s), INK); y += 38
        rule(d, y + 14, 120, col); y += 48
        # The passage, set around a painted capital.
        size = 32 if len(words) < 150 else 28; f = font(DEJA, size); cap = 112; x0 = 62
        d.rectangle([x0 * Z, y * Z, (x0 + cap) * Z, (y + cap) * Z], fill=col); d.rectangle([(x0 + 5) * Z, (y + 5) * Z, (x0 + cap - 5) * Z, (y + cap - 5) * Z], outline=(236, 200, 110), width=2 * Z)
        d.text(((x0 + cap / 2) * Z, (y + cap / 2) * Z), words[0], font=font(CINZEL, 76), fill=(246, 222, 150), anchor='mm')
        row, line_h, out = 0, size * 1.62, words[1:].split(' '); line = ''
        def left(r): return x0 + (cap + 14 if r * line_h < cap - 8 else 0)
        for w_ in out + [None]:
            trial = (line + ' ' + w_) if w_ and line else (w_ or '')
            if w_ is None or d.textlength(trial, font=f) > (W - 58 - left(row)) * Z:
                d.text((left(row) * Z, (y + 3 + row * line_h) * Z), line, font=f, fill=INK); row += 1; line = w_ or ''
            else: line = trial
        middle(d, H - 66, date, font(LATO, 17), INK); save(im, name)

# ---- engraving
def tunes():
    got = {}
    songs.render = lambda name, parts, *a, **k: got.__setitem__(name, parts[0][2])
    for f in ('elise', 'fifth', 'nacht', 'turca', 'spring', 'toccata', 'nocturne', 'swan', 'plum', 'clair', 'entertainer'): getattr(songs, f)()
    top = lambda q: [(a, d, max(n) if isinstance(n, tuple) else n) for a, d, n in q]
    out = {k: top(v) for k, v in got.items()}
    best = {}
    for a, d, n in out['work_fifth']:
        if a not in best or n > best[a][1]: best[a] = (d, n)
    out['work_fifth'] = [(a, round(d + .2) if d < 1 else d, n) for a, (d, n) in sorted(best.items())]
    L = lambda seq: songs.line(0, seq)
    out['work_joy'] = L([(66, 1), (66, 1), (67, 1), (69, 1), (69, 1), (67, 1), (66, 1), (64, 1), (62, 1), (62, 1), (64, 1), (66, 1), (66, 1.5), (64, .5), (64, 2)] + [(66, 1), (66, 1), (67, 1), (69, 1), (69, 1), (67, 1), (66, 1), (64, 1), (62, 1), (62, 1), (64, 1), (66, 1), (64, 1.5), (62, .5), (62, 2)])
    out['work_vis'] = L([(m + 7, d) for m, d in [(52, 1.5), (59, 1), (59, .5), (60, .5), (59, .5), (57, .5), (59, 2), (62, .5), (64, 1.5), (62, .5), (60, .5), (59, .5), (57, .5), (55, .5), (57, .5), (59, 1.5), (55, .5), (57, .5), (55, .5), (53, .5), (52, 2.5)]] * 2)
    out['work_prelude'] = L([(c[i], .25) for c in [(60, 64, 67, 72, 76), (60, 62, 69, 74, 77), (59, 62, 67, 74, 77), (60, 64, 67, 72, 76)] for i in (0, 1, 2, 3, 4, 2, 3, 4)])
    out['work_rag'] = L([(None, .5), (68, .5), (75, .5), (72, .5), (80, 1), (75, .5), (72, .5), (80, 2), (None, .5), (67, .5), (73, .5), (70, .5), (79, 1), (73, .5), (70, .5), (79, 2)] * 2)
    return out
# title: tune, quarter note in its own beats, sharps or flats, tempo as the composer wrote it, metre
SCORES = {"O Vis Aeternitatis": ("work_vis", 1, 0, "", None), "Spring": ("work_spring", 2, 4, "Allegro", (4, 4)), "Prelude in C": ("work_prelude", 1, 0, "", (4, 4)), "Toccata and Fugue in D minor": ("work_toccata", 1, -1, "Adagio", (4, 4)),
"Eine kleine Nachtmusik": ("work_nacht", 1, 1, "Allegro", (4, 4)), "Rondo alla Turca": ("work_turca", 4, 0, "Allegretto", (2, 4)), "Für Elise": ("work_elise", 4, 0, "Poco moto", (3, 8)), "Fifth Symphony": ("work_fifth", 2, -3, "Allegro con brio", (2, 4)),
"Ode to Joy": ("work_joy", 1, 2, "Allegro assai", (4, 4)), "Nocturne in E-flat": ("work_nocturne", 2, -3, "Andante", (12, 8)), "Swan Lake": ("work_swan", 2, 2, "Moderato", (4, 4)), "Dance of the Sugar Plum Fairy": ("work_plum", 2, 1, "Andante ma non troppo", (2, 4)),
"Clair de Lune": ("work_clair", 2, -5, "Andante très expressif", (9, 8)), "Maple Leaf Rag": ("work_rag", 2, -4, "Tempo di marcia", (2, 4)), "The Entertainer": ("work_entertainer", 4, 0, "Not fast", (2, 4))}
SHARP, FLAT = [6, 1, 8, 3, 10], [10, 3, 8, 1, 6]
def spell(m, key):
    """Step on the staff (0 = middle C) and the accidental needed."""
    pc, o = m % 12, m // 12 - 5
    nat = {0: 0, 2: 1, 4: 2, 5: 3, 7: 4, 9: 5, 11: 6}
    sh, fl = (SHARP[:key] if key > 0 else []), (FLAT[:-key] if key < 0 else [])
    if pc in nat: return nat[pc] + 7 * o, '♮' if (pc + 1) % 12 in sh or (pc - 1) % 12 in fl else ''
    if key < -1 or key in (0, -1) and pc == 10: return nat[(pc + 1) % 12] + 7 * o, '' if pc in fl else '♭'
    return nat[pc - 1] + 7 * o, '' if pc in sh else '♯'
def clef(d, x, y, g):
    """A treble clef from one winding stroke, thick on the way down."""
    p = np.array([(.1, 1.0), (.62, .72), (.75, 1.3), (.2, 1.72), (-.55, 1.35), (-.72, .5), (-.1, -.35), (.55, -1.05), (.72, -2.1), (.42, -3.0), (.05, -2.2), (.18, -.4), (.45, 1.9), (.4, 2.75), (-.1, 2.95), (-.35, 2.5)]) * (g * .95, g)
    pts = []
    for i in range(len(p) - 1):
        a, b, c, e = p[max(0, i - 1)], p[i], p[i + 1], p[min(len(p) - 1, i + 2)]
        for t in np.linspace(0, 1, 14, endpoint=False): pts.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3))
    for i, (u, v) in enumerate(pts):
        f = i / len(pts); r = g * (.07 + .1 * np.sin(np.pi * min(1, f * 1.5)) ** 2 + (.12 if f > .97 else 0)); d.ellipse([x + u - r, y + v - r, x + u + r, y + v + r], fill=INK)
def music():
    all_, got = items(), tunes()
    for k, (name, (tune, q, key, tempo, metre)) in enumerate(SCORES.items()):
        _, maker, _, date, _, _ = all_[name]; chant = metre is None
        im = paper(VELLUM if chant else LAID, 300 + k * 5); d = ImageDraw.Draw(im)
        s = 40
        while d.textlength(name, font=font(CINZEL, s)) > (W - 90) * Z: s -= 1
        middle(d, 44, name, font(CINZEL, s), (140, 34, 30) if chant else INK)
        middle(d, 100, maker, font(LATO, 20), INK); middle(d, 128, date, font(LATO, 14), INK)
        g = 9.5 * Z; notes = [n for n in got[tune] if n[2] > 56]; at = 0; rows = 5; per = 12 if len(notes) > 40 else 10; stave = (150, 40, 30) if chant else INK
        ink = ImageDraw.Draw(im)
        for r in range(rows):
            y = (215 + r * 112) * Z; x0, x1 = 48 * Z, (W - 40) * Z
            for l in range(4 if chant else 5): d.line([(x0, y + l * g), (x1, y + l * g)], fill=stave, width=max(1, Z))
            x = x0 + 24 * Z
            if chant:
                d.rectangle([x0 + 4 * Z, y + g * .6, x0 + 10 * Z, y + g * 1.4], fill=INK)
            else:
                clef(d, x0 + 17 * Z, y + 3 * g, g); x = x0 + 42 * Z
                spots = ([8, 5, 9, 6, 3] if key > 0 else [4, 7, 3, 6, 2])[:abs(key)]
                for st in spots: d.text((x, y + 4 * g - st * g / 2), '♯' if key > 0 else '♭', font=font(SANS, 25), fill=INK, anchor='mm'); x += 9 * Z
                if r == 0:
                    for j, n in enumerate(metre): d.text((x + 9 * Z, y + (1 + 2 * j) * g), str(n), font=font(DEJA, 23), fill=INK, anchor='mm')
                    d.text((x0, y - 40 * Z), tempo, font=font(DEJA, 15), fill=INK); x += 14 * Z
                x += 18 * Z
                d.line([(x0, y), (x0, y + 4 * g)], fill=INK, width=Z); d.line([(x1, y), (x1, y + 4 * g)], fill=INK, width=Z)
            row = notes[at:at + per]; at += per
            if not row: row = notes[(at - per) % len(notes):][:per]
            step = (x1 - x - 12 * Z) / per; bar = metre and metre[0] * 4 / metre[1] * q
            for i, (when, dur, m) in enumerate(row):
                nx = x + (i + .5) * step; st, acc = spell(m, key); ny = y + 4 * g - (st - 2) * g / 2
                if chant:
                    ny = y + 3 * g - (st - 4) * g / 2; d.rectangle([nx - g * .42, ny - g * .42, nx + g * .42, ny + g * .42], fill=INK)
                    if dur >= 1.5: d.line([(nx + g * .4, ny), (nx + g * .4, ny + g * 2)], fill=INK, width=Z)
                    continue
                if bar and i and int(when / bar + 1e-6) > int(row[i - 1][0] / bar + 1e-6): d.line([(nx - step * .5, y), (nx - step * .5, y + 4 * g)], fill=INK, width=Z)
                for led in range(0, st - 1, -2): d.line([(nx - g * .95, y + 4 * g - (led - 2) * g / 2), (nx + g * .95, y + 4 * g - (led - 2) * g / 2)], fill=INK, width=Z)
                for led in range(12, st + 1, 2): d.line([(nx - g * .95, y + 4 * g - (led - 2) * g / 2), (nx + g * .95, y + 4 * g - (led - 2) * g / 2)], fill=INK, width=Z)
                ln = dur / q; head = Image.new('L', (int(g * 2), int(g * 2))); hd = ImageDraw.Draw(head); c = g
                hd.ellipse([c - g * .64, c - g * .44, c + g * .64, c + g * .44], fill=255)
                if ln >= 1.95: hd.ellipse([c - g * .46, c - g * .24, c + g * .46, c + g * .24], fill=0)
                head = head.rotate(20, Image.BICUBIC); im.paste(INK, (int(nx - g), int(ny - g)), head)
                if ln < 3.9:
                    up = st < 6; sx = nx + g * .58 * (1 if up else -1); ty = ny + g * 3.4 * (-1 if up else 1); d.line([(sx, ny), (sx, ty)], fill=INK, width=int(1.4 * Z))
                    for fl in range(2 if ln < .45 else 1 if ln < .95 else 0):
                        fy = ty + fl * g * .8 * (1 if up else -1); s_ = 1 if up else -1
                        d.line([(sx, fy), (sx + g * .5, fy + s_ * g * .7), (sx + g * .62, fy + s_ * g * 1.5)], fill=INK, width=int(2.2 * Z), joint='curve')
                if any(abs(ln - v) < .05 for v in (.75, 1.5, 3)): d.ellipse([nx + g * .85, ny - g * .5, nx + g * 1.13, ny - g * .22], fill=INK)
                if acc: d.text((nx - g * 1.15, ny), acc, font=font(SANS, 21), fill=INK, anchor='mm')
        save(im, name)
if __name__ == '__main__':
    for k in sys.argv[1:] or ['writing', 'music']: globals()[k]()
