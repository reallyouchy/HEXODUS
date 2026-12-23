"""Pictures for great works, relics and artifacts, and the opening bars of the great music.
Everything is drawn and synthesized here; the melodies are in the public domain.
Run: python3 tools/treasures.py [art|music]   (writes art/works/*.png and audio/work_*.ogg)"""
import sys, os, math, random
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops
N = 256; Z = 3; W = N * Z
OUT = 'art/works/'
def C(h, a=255): return tuple(int(h[i:i+2], 16) for i in (0, 2, 4)) + (a,)
def field(seed, scale):
    r = np.random.default_rng(seed); k = max(2, W // scale)
    return np.asarray(Image.fromarray((r.random((k, k)) * 255).astype(np.uint8)).resize((W, W), Image.BICUBIC), float) / 255
def grad(a, b, seed=1, rough=.08):
    y = np.linspace(0, 1, W)[:, None, None]; A, B = np.array(C(a)[:3], float), np.array(C(b)[:3], float)
    im = np.broadcast_to(A * (1 - y) + B * y, (W, W, 3)) * (1 + rough * (field(seed, 60)[..., None] * 2 - 1))
    return Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).convert('RGBA')
def stage(c='2a2f36'):
    """A museum niche: dark wall, soft light from above, a plinth."""
    im = np.zeros((W, W, 3)); y, x = np.mgrid[0:W, 0:W] / W
    im[:] = np.array(C(c)[:3]); im *= (.45 + 1.25 * np.exp(-(((x - .5) / .36) ** 2 + ((y - .42) / .42) ** 2)))[..., None]
    im = Image.fromarray(np.clip(im, 0, 255).astype(np.uint8)).convert('RGBA'); d = ImageDraw.Draw(im)
    d.polygon([P(.14, .86), P(.86, .86), P(1, 1), P(0, 1)], fill=C('5b5248')); d.rectangle([P(.14, .855), P(.86, .868)], fill=C('83776a'))
    sh = Image.new('RGBA', (W, W)); ImageDraw.Draw(sh).ellipse([P(.24, .83), P(.8, .93)], fill=(0, 0, 0, 150)); im.alpha_composite(sh.filter(ImageFilter.GaussianBlur(14))); return im
def P(x, y): return (x * W, y * W)
def solid(im, draw, light=(-.6, -.7), depth=26, gloss=.35, tex=.12, seed=3):
    """Paint a flat silhouette and round it: light comes from the slope of its blurred outline."""
    l = Image.new('RGBA', (W, W)); draw(ImageDraw.Draw(l)); a = l.split()[3]
    h = np.zeros((W, W))
    for r in (depth, depth // 2, depth // 5 + 1): h += np.asarray(a.filter(ImageFilter.GaussianBlur(r)), float) / 255 * r
    lum = np.asarray(l.convert('L').filter(ImageFilter.GaussianBlur(2)), float); h += lum * .02
    gy, gx = np.gradient(h); nz = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1); k = (gx * -light[0] * -1 + gy * -light[1] * -1) * -1
    shade = .62 + .5 * nz * .7 + np.clip(-(gx * light[0] + gy * light[1]) * -.75, -.5, .45)
    shade *= 1 + tex * (field(seed, 9) * 2 - 1) + tex * .7 * (field(seed + 1, 40) * 2 - 1)
    c = np.asarray(l, float).copy(); c[..., :3] = c[..., :3] * shade[..., None] + (np.clip(shade - 1.12, 0, 1) * gloss * 420)[..., None]
    im.alpha_composite(Image.fromarray(np.clip(c, 0, 255).astype(np.uint8)))
def lathe(d, prof, c, cx=.5):
    pts = [P(cx + r, y) for r, y in prof] + [P(cx - r, y) for r, y in reversed(prof)]; d.polygon(pts, fill=C(c))
def smooth(pts, n=12):
    out = []; m = len(pts)
    for i in range(m - 1):
        a, b, c, e = [np.array(pts[max(0, min(m - 1, j))], float) for j in (i - 1, i, i + 1, i + 2)]
        for t in np.linspace(0, 1, n, endpoint=False): out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3)))
    return out + [tuple(pts[-1])]
def loop(pts, n=10):
    q = pts + pts[:3]; out = []
    for i in range(len(pts)):
        a, b, c, e = [np.array(q[j % len(pts)], float) for j in (i - 1, i, i + 1, i + 2)]
        for t in np.linspace(0, 1, n, endpoint=False): out.append(P(*(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3))))
    return out
def save(im, name, frame=False):
    im = im.convert('RGB').resize((N, N), Image.LANCZOS); im.save(OUT + name + '.png', optimize=True); print(name, os.path.getsize(OUT + name + '.png') // 1024, 'KB')
def strokes(im, n, size, angle, seed=1, jitter=14, width=.35):
    """Repaint an image in brush strokes that follow an angle field."""
    src = np.asarray(im.convert('RGB').filter(ImageFilter.GaussianBlur(4)), int); out = im.copy(); d = ImageDraw.Draw(out); r = random.Random(seed)
    for _ in range(n):
        x, y = r.randrange(W), r.randrange(W); a = angle(x / W, y / W); L = size * r.uniform(.6, 1.3)
        c = tuple(max(0, min(255, int(v + r.uniform(-jitter, jitter)))) for v in src[y, x])
        d.line([(x - math.cos(a) * L, y - math.sin(a) * L), (x + math.cos(a) * L, y + math.sin(a) * L)], fill=c + (255,), width=max(2, int(size * width)))
    return out

def paintings():
    # The Great Wave
    im = grad('e9dcbc', 'cdb98f', 4, .03); d = ImageDraw.Draw(im)
    d.polygon([P(.44, .66), P(.56, .535), P(.6, .535), P(.74, .66)], fill=C('5b7286')); d.polygon([P(.525, .573), P(.56, .535), P(.6, .535), P(.64, .573), P(.61, .565), P(.585, .582), P(.56, .565)], fill=C('f4efe0'))
    d.polygon([P(x, y) for x, y in smooth([(0, .8), (.2, .74), (.45, .7), (.7, .69), (1, .62)])] + [P(1, 1), P(0, 1)], fill=C('2c5a80'))
    body = smooth([(0, .98), (0, .42), (.1, .24), (.26, .13), (.42, .14), (.53, .24), (.55, .36), (.47, .3), (.4, .33), (.36, .44), (.4, .6), (.55, .76), (.8, .9), (1, .97)])
    d.polygon([P(*p) for p in body] + [P(1, 1), P(0, 1)], fill=C('1d4468'))
    for k in range(9):
        t = k / 9; d.line([P(*p) for p in smooth([(.02 + t * .1, .95 - t * .02), (.06 + t * .12, .5 + t * .06), (.16 + t * .11, .3 + t * .07), (.3 + t * .06, .22 + t * .09)])], fill=C('7ea4bd' if k % 2 else '3c6e94'), width=9)
    r = random.Random(3); edge = smooth([(.03, .36), (.1, .24), (.26, .13), (.42, .14), (.53, .24), (.555, .37)], 26)
    for x, y in edge:
        for _ in range(3): q = r.uniform(.008, .024); a = x + r.uniform(-.018, .02); b = y + r.uniform(-.012, .035); d.ellipse([P(a - q, b - q), P(a + q, b + q)], fill=C('f5efdf'), outline=C('24486a'), width=3)
        if r.random() < .5: a, b = x + r.uniform(0, .13), y + r.uniform(.02, .16); d.ellipse([P(a - .005, b - .005), P(a + .005, b + .005)], fill=C('f5efdf'))
    for bx, by, k in ((.62, .82, 1), (.2, .86, .9)): d.polygon([P(*p) for p in smooth([(bx - .17 * k, by - .03), (bx, by + .035), (bx + .19 * k, by - .05), (bx + .02, by + .005), (bx - .17 * k, by - .03)])], fill=C('d8b46a'), outline=C('3a2a1c')); [d.ellipse([P(bx - .08 + i * .035, by - .03), P(bx - .055 + i * .035, by - .005)], fill=C('2f3e55')) for i in range(5)]
    d.polygon([P(*p) for p in smooth([(.0, 1), (.1, .9), (.24, .93), (.4, .88), (.6, .95), (.8, .93), (1, .99)])] + [P(1, 1)], fill=C('1d4468')); d.line([P(*p) for p in smooth([(.0, .99), (.1, .9), (.24, .93), (.4, .88), (.6, .95), (.8, .93), (1, .99)])], fill=C('f5efdf'), width=10)
    d.rectangle([P(.06, .05), P(.115, .2)], fill=C('e0cfa2'), outline=C('7a4a34'), width=3); save(im, 'the_great_wave')
    # The Starry Night
    im = grad('17285c', '3a6aa0', 5, .18); d = ImageDraw.Draw(im); stars = [(.12, .14, .05), (.3, .09, .035), (.46, .16, .03), (.62, .08, .04), (.24, .3, .035), (.7, .27, .03), (.09, .4, .04), (.42, .42, .028)]
    for x, y, q in stars + [(.86, .15, .085)]:
        for k, c in ((2.0, '4f7fae'), (1.6, '8fb0a8'), (1.15, 'd8cf7a'), (.6, 'f7e58c')): d.ellipse([P(x - q * k, y - q * k), P(x + q * k, y + q * k)], fill=C(c))
    d.ellipse([P(.835, .1), P(.915, .19)], fill=C('f5b83a'))
    for k in range(5): d.line([P(*p) for p in smooth([(0, .5 + k * .02), (.25, .46 + k * .02), (.38, .33 + k * .012), (.52, .3 + k * .018), (.56, .4), (.47, .42)])], fill=C(['a9c8d8', '6f9cc4', 'd9e4c8', '4a78ac', '9ec0cc'][k]), width=16)
    d.polygon([P(*p) for p in smooth([(0, .72), (.2, .68), (.42, .7), (.6, .62), (.8, .6), (1, .5)])] + [P(1, 1), P(0, 1)], fill=C('28477c')); d.polygon([P(*p) for p in smooth([(0, .8), (.3, .76), (.6, .77), (1, .7)])] + [P(1, 1), P(0, 1)], fill=C('24513f'))
    def flow(x, y):
        a = .2 * math.sin(x * 9) + .1
        for sx, sy, q in stars + [(.86, .15, .085), (.5, .36, .07)]:
            e = math.hypot(x - sx, y - sy)
            if e < q * 2.6: return math.atan2(y - sy, x - sx) + math.pi / 2
        return a if y < .6 else -.25 + .3 * math.sin(x * 14)
    im = strokes(im, 9000, 13, flow, 2, 22, .4); d = ImageDraw.Draw(im); r = random.Random(4)
    for i in range(15): x = .3 + i * .045; h = r.uniform(.03, .05); y = .85 + r.uniform(-.03, .05); d.rectangle([P(x, y - h), P(x + .04, y + .03)], fill=C(['3e5a78', '54707e', '2f4866'][i % 3])); d.polygon([P(x - .005, y - h), P(x + .02, y - h - .035), P(x + .045, y - h)], fill=C('7a4a3a' if i % 3 else '46587c')); d.rectangle([P(x + .013, y - h + .012), P(x + .025, y - h + .028)], fill=C('f5d45a'))
    d.polygon([P(.57, .86), P(.585, .6), P(.6, .86)], fill=C('2b3f63'))
    for k in range(5): d.polygon([P(*p) for p in smooth([(.06 + k * .025, 1), (.05 + k * .03, .7), (.12 + k * .012, .45 - .05 * (2 - abs(k - 2))), (.14 + k * .012, .34 - .05 * (2 - abs(k - 2))), (.155 + k * .01, .5), (.17 + k * .024, .75), (.14 + k * .03, 1)])], fill=C(['14261e', '1f3a28', '0f1f1a', '2a4a30', '182e22'][k]))
    save(im, 'the_starry_night')
    # The Two Selves: two seated figures joined by one vein
    im = strokes(grad('5f7687', 'a7a99c', 7, .3), 2500, 26, lambda x, y: .3 + math.sin(x * 7 + y * 4), 1, 18, .5); d = ImageDraw.Draw(im); d.polygon([P(0, .78), P(1, .78), P(1, 1), P(0, 1)], fill=C('8a6a46'))
    for cx, dress, trim, m in ((.31, 'efe8dc', 'b8a88c', 1), (.69, '2f5f8a', 'd9a83c', -1)):
        d.polygon([P(*p) for p in smooth([(cx - .13, .44), (cx - .2, .72), (cx - .25, .98), (cx, 1), (cx + .25, .98), (cx + .2, .72), (cx + .13, .44), (cx, .4), (cx - .13, .44)])], fill=C(dress)); [d.line([P(cx + q * .04, .62), P(cx + q * .085, .98)], fill=C(trim), width=6) for q in range(-2, 3)]
        d.rectangle([P(cx - .035, .3), P(cx + .035, .42)], fill=C('b0764e')); d.ellipse([P(cx - .1, .1), P(cx + .1, .33)], fill=C('1c1411')); d.ellipse([P(cx - .07, .14), P(cx + .07, .335)], fill=C('c08558'))
        [d.arc([P(cx + q * .035 - .024, .2), P(cx + q * .035 + .024, .235)], 190, 350, fill=C('1c1411'), width=7) for q in (-1, 1)]; [d.ellipse([P(cx + q * .032 - .011, .222), P(cx + q * .032 + .011, .236)], fill=C('241812')) for q in (-1, 1)]; d.line([P(cx, .235), P(cx - .008, .27), P(cx + .008, .272)], fill=C('8f5a3a'), width=4); d.ellipse([P(cx - .02, .288), P(cx + .02, .302)], fill=C('a83a34'))
        [d.ellipse([P(cx - .075 + i * .036, .085 + abs(i - 2) * .012), P(cx - .035 + i * .036, .128 + abs(i - 2) * .012)], fill=C(['c23a34', 'e8a83c', 'd0486a', 'e8a83c', 'c23a34'][i])) for i in range(5)]
        d.polygon(loop([(cx - .03, .47), (cx, .455), (cx + .035, .47), (cx + .03, .52), (cx, .555), (cx - .03, .52)]), fill=C('b02a2a'))
    d.line([P(*p) for p in smooth([(.31, .47), (.4, .38), (.5, .42), (.6, .38), (.69, .47)])], fill=C('b02a2a'), width=8); d.line([P(.42, .7), P(.5, .73), P(.58, .7)], fill=C('c08558'), width=30); save(im, 'the_two_selves')

def pages():
    r = random.Random(8)
    def sheet(c='dcc79a', box=(.16, .1, .84, .9), torn=.012):
        im = stage('33291f'); x0, y0, x1, y1 = box; pts = []
        for i in range(30): pts.append((x0 + (x1 - x0) * i / 29, y0 + r.uniform(-torn, torn)))
        for i in range(30): pts.append((x1 + r.uniform(-torn, torn), y0 + (y1 - y0) * i / 29))
        for i in range(30): pts.append((x1 - (x1 - x0) * i / 29, y1 + r.uniform(-torn, torn)))
        for i in range(30): pts.append((x0 + r.uniform(-torn, torn), y1 - (y1 - y0) * i / 29))
        solid(im, lambda d: d.polygon([P(*p) for p in pts], fill=C(c)), depth=6, gloss=0, tex=.16, seed=r.randrange(99)); return im
    def script(d, x0, y0, x1, n, step, c='3a2616', gap=.16, h=.012):
        for j in range(n):
            x = x0
            while x < x1 - .01:
                L = r.uniform(.008, .02)
                if r.random() > gap: d.line([P(x + k * L / 4, y0 + j * step + r.uniform(-h, h) * .7) for k in range(5)], fill=C(c), width=4)
                x += L + .005
    im = sheet('cfb57c', torn=.03); d = ImageDraw.Draw(im); [d.line([P(.17, y), P(.83, y + r.uniform(-.004, .004))], fill=C('a98c56', 90), width=2) for y in np.linspace(.12, .88, 44)]; script(d, .22, .2, .76, 13, .047); d.polygon(loop([(.6, .62), (.72, .6), (.86, .7), (.86, .9), (.66, .9)]), fill=C('2c241c')); save(im, 'ode_to_aphrodite')
    im = stage('33291f'); solid(im, lambda d: [d.rectangle([P(.14, .24), P(.86, .76)], fill=C('dcc593'))], depth=5, gloss=0, tex=.15); solid(im, lambda d: [d.rounded_rectangle([P(x - .045, .18), P(x + .045, .82)], 40, fill=C('c9ac72')) or d.rounded_rectangle([P(x - .018, .1), P(x + .018, .9)], 20, fill=C('6b4426')) for x in (.14, .86)]); d = ImageDraw.Draw(im); [script(d, x, .3, x + .17, 12, .036) for x in (.22, .42, .62)]; save(im, 'the_histories')
    im = sheet('e6d3a2', (.08, .2, .92, .8), .004); d = ImageDraw.Draw(im); q = np.random.default_rng(2)
    [d.ellipse([P(x, y), P(x + .012, y + .012)], fill=C('d9b04a', 170)) for x, y in zip(q.uniform(.1, .9, 130), q.uniform(.21, .78, 130))]; d.polygon([P(.1, .5), P(.5, .3), P(.5, .34), P(.1, .56)], fill=C('8a5a34')); d.polygon([P(.1, .56), P(.5, .34), P(.5, .78), P(.1, .78)], fill=C('7f9a5a'))
    for x, y, c in ((.24, .62, 'b03a4a'), (.38, .6, '3f5f8a')): d.polygon(loop([(x - .1, y + .13), (x - .04, y), (x + .04, y), (x + .11, y + .13), (x, y + .15)]), fill=C(c)); d.ellipse([P(x - .03, y - .05), P(x + .03, y + .015)], fill=C('f2e4d0')); d.polygon(loop([(x - .035, y - .02), (x, y - .06), (x + .035, y - .02), (x + .05, y + .12), (x + .03, y + .03), (x, y - .035), (x - .03, y + .03)]), fill=C('17120f'))
    for i in range(7): x = .88 - i * .05; [d.line([P(x, .27 + j * .07), P(x + r.uniform(-.01, .01), .32 + j * .07)], fill=C('1c1410'), width=6) for j in range(int(r.uniform(4, 7)))]
    save(im, 'the_tale_of_genji')
    im = stage('2d2320'); solid(im, lambda d: d.polygon([P(.08, .3), P(.5, .36), P(.92, .3), P(.92, .82), P(.5, .88), P(.08, .82)], fill=C('5a2f22'))); solid(im, lambda d: [d.polygon([P(.11, .26), P(.49, .32), P(.49, .83), P(.11, .78)], fill=C('eadbb4')), d.polygon([P(.89, .26), P(.51, .32), P(.51, .83), P(.89, .78)], fill=C('e4d3a8'))], depth=8, gloss=0); d = ImageDraw.Draw(im); script(d, .56, .38, .84, 11, .036)
    try: f = ImageFont.truetype('art/Cinzel.ttf', 66); d.text(P(.3, .42), 'HAMLET', font=f, fill=C('2a1a12'), anchor='mm')
    except OSError: pass
    d.line([P(.17, .47), P(.43, .485)], fill=C('8a3a2a'), width=4); script(d, .18, .53, .42, 2, .035); d.ellipse([P(.25, .6), P(.35, .7)], fill=C('c9b78c'), outline=C('3a2616'), width=5); [d.ellipse([P(x, .64), P(x + .024, .665)], fill=C('3a2616')) for x in (.272, .305)]; d.rectangle([P(.275, .695), P(.325, .725)], fill=C('c9b78c'), outline=C('3a2616'), width=4); save(im, 'hamlet')
    # Music: a leaf of each score, with its own hand
    def staff(d, y, x0=.18, x1=.82, n=5, g=.014, c='3a2616'): [d.line([P(x0, y + i * g), P(x1, y + i * g)], fill=C(c), width=3) for i in range(n)]
    def notes(d, y, seq, square=False, beam=0, c='1c120c', g=.014, x0=.22, x1=.8):
        k = (x1 - x0) / len(seq); pts = []
        for i, v in enumerate(seq):
            x = x0 + k * (i + .5); yy = y + g * 4 - v * g / 2; q = .011
            if square: d.rectangle([P(x - q, yy - q * .8), P(x + q, yy + q * .8)], fill=C(c))
            else: d.ellipse([P(x - q * 1.15, yy - q * .8), P(x + q * 1.15, yy + q * .8)], fill=C(c)); d.line([P(x + q, yy), P(x + q, yy - .055)], fill=C(c), width=4)
            pts.append((x + .011, yy - .055))
        if beam:
            for i in range(0, len(pts) - beam + 1, beam): a, b = pts[i], pts[i + beam - 1]; [d.line([P(a[0], a[1] + e), P(b[0], b[1] + e)], fill=C(c), width=9) for e in (0, .013)]
    im = sheet('e2cf9e'); d = ImageDraw.Draw(im)
    for j in range(6): staff(d, .2 + j * .108, n=4, c='b03a2a'); notes(d, .19 + j * .108, [r.randint(0, 8) for _ in range(12)], True); script(d, .2, .27 + j * .108, .8, 1, 1)
    d.rectangle([P(.17, .13), P(.3, .27)], fill=C('24508a')); d.ellipse([P(.19, .145), P(.28, .255)], outline=C('e3b84a'), width=14); d.ellipse([P(.215, .175), P(.255, .225)], fill=C('b03a2a')); save(im, 'o_vis_aeternitatis')
    for name, seqs, beam, ink in (('prelude_in_c', [[1, 3, 5, 8, 10, 5, 8, 10]] * 5, 4, '2a1a10'), ('ode_to_joy', [[3, 3, 4, 5, 5, 4, 3, 2], [1, 1, 2, 3, 3, 2, 2], [3, 3, 4, 5, 5, 4, 3, 2], [1, 1, 2, 3, 2, 1, 1], [2, 2, 3, 1, 2, 3, 4, 3]], 0, '1a1410'), ('maple_leaf_rag', [[2, 6, 4, 9, 6, 4, 9, 7], [1, 5, 3, 8, 5, 3, 8, 6]] * 3, 4, '101418')):
        im = sheet({'prelude_in_c': 'e6d8b4', 'ode_to_joy': 'e0d0a6', 'maple_leaf_rag': 'efe6cf'}[name]); d = ImageDraw.Draw(im); top = .19
        if name == 'maple_leaf_rag': d.rectangle([P(.17, .11), P(.83, .27)], fill=C('8a2f2a')); d.text(P(.5, .19), 'MAPLE LEAF', font=ImageFont.truetype('art/Cinzel.ttf', 74), fill=C('f2dfa8'), anchor='mm'); top = .33; seqs = seqs[:4]
        for j, q in enumerate(seqs):
            y = top + j * .135; staff(d, y, c=ink); notes(d, y, q, beam=beam, c=ink); d.arc([P(.165, y - .012), P(.2, y + .06)], 60, 330, fill=C(ink), width=5)
            if name == 'ode_to_joy' and j in (1, 3): [d.line([P(r.uniform(.3, .6), y + r.uniform(-.02, .08)), P(r.uniform(.4, .8), y + r.uniform(-.02, .08))], fill=C(ink), width=5) for _ in range(5)]
        save(im, name)

def objects():
    rr = random.Random(5)
    im = stage('2f3338'); solid(im, lambda d: [d.polygon(loop([(.5, .14), (.7, .22), (.76, .45), (.68, .7), (.5, .82), (.32, .7), (.24, .45), (.3, .22)]), fill=C('b9ad95'))], depth=40)
    solid(im, lambda d: [d.polygon(loop([(.5, .36), (.545, .56), (.5, .59), (.455, .56)]), fill=C('c2b69e'))] + [d.polygon(loop([(.5 + q * .05, .34), (.5 + q * .13, .3), (.5 + q * .21, .35), (.5 + q * .13, .345)]), fill=C('c2b69e')) for q in (-1, 1)], depth=8)
    d = ImageDraw.Draw(im); [d.ellipse([P(.5 + q * .125 - .055, .385), P(.5 + q * .125 + .055, .445)], fill=C('17130f')) for q in (-1, 1)]; d.polygon(loop([(.41, .665), (.5, .645), (.59, .665), (.5, .71)]), fill=C('17130f')); [d.polygon([P(.44 + i * .03, .657), P(.462 + i * .03, .657), P(.452 + i * .03, .677)], fill=C('b9ad95')) for i in range(4)]; save(im, 'stone_mask')
    im = stage('3a2f2a'); body = [(.09, .14), (.1, .17), (.055, .2), (.06, .32), (.17, .4), (.215, .52), (.18, .68), (.09, .8), (.07, .82), (.11, .86)]
    solid(im, lambda d: [d.arc([P(.5 + q * .13 - .075, .19), P(.5 + q * .13 + .075, .44)], 90 if q > 0 else 180, 360 if q < 0 else 90, fill=C('1c1612'), width=26) if False else d.line([P(*p) for p in smooth([(.5 + q * .055, .22), (.5 + q * .19, .22), (.5 + q * .2, .33), (.5 + q * .16, .41)])], fill=C('1f1712'), width=26) for q in (-1, 1)] + [lathe(d, body, 'c0673a')], depth=34, gloss=.6, tex=.05); d = ImageDraw.Draw(im)
    [d.polygon([P(.5 - w, y), P(.5 + w, y), P(.5 + w2, y2), P(.5 - w2, y2)], fill=C('1c1410', 235)) for y, y2, w, w2 in ((.2, .32, .055, .06), (.375, .4, .145, .17), (.63, .8, .19, .09))]
    for i in range(4):
        x = .345 + i * .1; d.ellipse([P(x, .43), P(x + .026, .458)], fill=C('1c1410')); d.line([P(x + .012, .455), P(x + .02, .53)], fill=C('1c1410'), width=22); [d.line([P(x + .02, .525), P(x + .02 + a, .565), P(x + .02 + b, .61)], fill=C('1c1410'), width=12) for a, b in ((.035, .02), (-.02, -.05))]; [d.line([P(x + .015, .475), P(x + a, .5), P(x + a + .015, .48)], fill=C('1c1410'), width=9) for a in (-.03, .05)]
    save(im, 'painted_amphora')
    im = stage('2c3430'); solid(im, lambda d: [d.rounded_rectangle([P(x, .66), P(x + .07, .86)], 20, fill=C('4f7a68')) for x in (.26, .465, .67)] + [d.arc([P(x, .16), P(x + .16, .36)], 180, 360, fill=C('5d8a74'), width=34) for x in (.2, .64)] + [d.rounded_rectangle([P(.18, .27), P(.82, .72)], 110, fill=C('557f6c')), d.rectangle([P(.15, .26), P(.85, .32)], fill=C('6a9a84'))], depth=26, gloss=.5); d = ImageDraw.Draw(im); g = C('2c4a3e')
    for q in (-1, 1):
        x = .5 + q * .13; d.ellipse([P(x - .045, .43), P(x + .045, .5)], outline=g, width=9); d.ellipse([P(x - .015, .452), P(x + .015, .478)], fill=C('9fc4a8')); d.line([P(.5 + q * .04, .4), P(.5 + q * .2, .37), P(.5 + q * .25, .43)], fill=g, width=11); d.arc([P(.5 + q * .15 - .06, .52), P(.5 + q * .15 + .06, .64)], 0, 270, fill=g, width=11)
    d.line([P(.5, .38), P(.5, .62)], fill=g, width=11); d.line([P(.36, .66), P(.64, .66)], fill=g, width=11); save(im, 'bronze_cauldron')
    im = stage('33302c'); solid(im, lambda d: d.polygon(loop([(.24, .18), (.5, .14), (.76, .18), (.79, .5), (.75, .82), (.5, .86), (.25, .82), (.21, .5)]), fill=C('b98a5a')), depth=30, gloss=.1); d = ImageDraw.Draw(im)
    for j in range(13):
        x = .27 + rr.uniform(0, .02)
        while x < .72: y = .225 + j * .046; k = rr.choice([(0, .022), (.022, 0), (.015, .015)]); d.polygon([P(x - .004, y - .006), P(x + .009, y), P(x + k[0], y + k[1])], fill=C('6a4426')); d.line([P(x, y), P(x + k[0], y + k[1])], fill=C('6a4426'), width=4); x += rr.uniform(.022, .034)
    save(im, 'clay_tablet')
    im = stage('2a2620'); solid(im, lambda d: [d.polygon(loop([(.5, .14), (.68, .2), (.73, .42), (.66, .68), (.5, .8), (.34, .68), (.27, .42), (.32, .2)]), fill=C('d9a83a'))] + [d.polygon(loop([(.5 + q * .23, .38), (.5 + q * .29, .4), (.5 + q * .27, .52), (.5 + q * .22, .5)]), fill=C('d9a83a')) for q in (-1, 1)], depth=40, gloss=1.0, tex=.05)
    solid(im, lambda d: [d.polygon(loop([(.5, .37), (.535, .53), (.5, .56), (.465, .53)]), fill=C('e6b848')), d.polygon(loop([(.42, .625), (.5, .605), (.58, .625), (.5, .655)]), fill=C('e6b848'))] + [d.polygon(loop([(.5 + q * .05, .42), (.5 + q * .12, .39), (.5 + q * .19, .42), (.5 + q * .12, .45)]), fill=C('ecc458')) for q in (-1, 1)] + [d.line([P(*p) for p in smooth([(.5 + q * .04, .37), (.5 + q * .12, .34), (.5 + q * .21, .38)])], fill=C('e6b848'), width=18) for q in (-1, 1)] + [d.line([P(*p) for p in smooth([(.5, .585), (.5 + q * .08, .575), (.5 + q * .14, .6), (.5 + q * .17, .56)])], fill=C('ecc458'), width=16) for q in (-1, 1)], depth=7, gloss=1.0, tex=.03); d = ImageDraw.Draw(im); [d.line([P(.5 + q * .055, .42), P(.5 + q * .185, .42)], fill=C('6a4a14'), width=5) for q in (-1, 1)]; [d.line([P(.36 + i * .02, .68 + .1 * math.sin((i) / 14 * 3.14)), P(.37 + i * .0185, .7 + .1 * math.sin(i / 14 * 3.14))], fill=C('8a6420'), width=5) for i in range(15)]; save(im, 'gold_burial_mask')
    im = stage('28302c'); solid(im, lambda d: [d.polygon(loop([(.5, .15), (.63, .2), (.64, .33), (.58, .4), (.7, .46), (.72, .62), (.66, .84), (.34, .84), (.28, .62), (.3, .46), (.42, .4), (.36, .33), (.37, .2)]), fill=C('4f9a72'))], depth=38, gloss=1.1, tex=.09); solid(im, lambda d: [d.ellipse([P(.5 + q * .06 - .032, .265), P(.5 + q * .06 + .032, .3)], fill=C('5fae84')) for q in (-1, 1)] + [d.polygon(loop([(.5, .29), (.53, .335), (.47, .335)]), fill=C('5fae84')), d.ellipse([P(.45, .35), P(.55, .378)], fill=C('5fae84'))] + [d.line([P(.5 + q * .19, .5), P(.5 + q * .15, .62), P(.5 + q * .04, .6)], fill=C('5fae84'), width=42) for q in (-1, 1)] + [d.rectangle([P(.34, .19), P(.66, .225)], fill=C('5fae84'))], depth=7, gloss=.9); save(im, 'jade_figurine')
    bone = 'cdb893'
    im = stage('2e2c2a'); solid(im, lambda d: [d.polygon(loop([(.16, .52), (.2, .42), (.34, .37), (.48, .26), (.64, .22), (.78, .28), (.83, .42), (.78, .55), (.66, .56), (.44, .575), (.2, .6)]), fill=C(bone)), d.polygon(loop([(.2, .72), (.42, .67), (.62, .64), (.76, .57), (.81, .63), (.7, .74), (.46, .79), (.24, .79)]), fill=C(bone))], depth=26, gloss=.15); d = ImageDraw.Draw(im); [d.polygon(loop(p), fill=C('1a1512')) for p in ([(.56, .33), (.63, .31), (.65, .4), (.58, .42)], [(.42, .38), (.5, .36), (.51, .46), (.43, .48)], [(.69, .36), (.76, .38), (.75, .49), (.69, .48)], [(.22, .46), (.27, .44), (.27, .49), (.23, .5)])]
    [d.polygon([P(x, .575 - (x - .2) * .02), P(x + .028, .575 - (x - .2) * .02), P(x + .01, .575 + h)], fill=C('efe4c8')) for x, h in [(.2 + i * .037, .07 + .035 * math.sin(i * 1.3) ** 2) for i in range(12)]]; [d.polygon([P(x, .715 - (x - .22) * .1), P(x + .024, .715 - (x - .22) * .1), P(x + .012, .665 - (x - .22) * .1)], fill=C('efe4c8')) for x in [.23 + i * .038 for i in range(11)]]; save(im, 'tyrant_skull')
    im = stage('2e2c2a'); solid(im, lambda d: [d.polygon(loop([(.5, .62), (.62, .5), (.7, .3), (.8, .2), (.9, .3), (.88, .5), (.76, .66)]), fill=C('c2ab84')), d.polygon(loop([(.12, .7), (.24, .56), (.42, .46), (.62, .46), (.72, .58), (.66, .7), (.44, .74), (.2, .78)]), fill=C(bone))], depth=26, gloss=.15); solid(im, lambda d: [d.polygon([P(*p) for p in smooth(q)], fill=C('e2d3b0')) for q in ([(.56, .5), (.46, .3), (.26, .16), (.52, .26), (.65, .47)], [(.5, .5), (.38, .36), (.2, .28), (.42, .33), (.58, .48)], [(.26, .57), (.24, .47), (.18, .4), (.29, .45), (.34, .55)])], depth=9); d = ImageDraw.Draw(im); d.ellipse([P(.5, .53), P(.57, .6)], fill=C('1a1512')); d.polygon(loop([(.24, .62), (.31, .59), (.32, .66), (.26, .68)]), fill=C('1a1512')); d.polygon(loop([(.74, .4), (.79, .32), (.83, .4), (.78, .48)]), fill=C('6e5c44')); save(im, 'three-horned_skull')
    im = stage('2b2f33'); d0 = [(.5 + .034 * math.exp(.125 * a) * math.cos(a), .5 + .034 * math.exp(.125 * a) * math.sin(a), .013 * math.exp(.125 * a)) for a in np.linspace(0, 6.2 * math.pi - 2.2, 240)]
    solid(im, lambda d: [d.ellipse([P(x - q * 1.25, y - q * 1.25), P(x + q * 1.25, y + q * 1.25)], fill=C('a07a50' if i // 5 % 2 else 'b98f62')) for i, (x, y, q) in enumerate(d0)], depth=16, gloss=.6); d = ImageDraw.Draw(im); [d.line([P(.5 + (x - .5) * .84, .5 + (y - .5) * .84), P(.5 + (x - .5) * 1.18, .5 + (y - .5) * 1.18)], fill=C('5a3f28', 150), width=5) for x, y, q in d0[40::4]]; save(im, 'giant_ammonite')
    im = stage('28323a'); c = smooth([(.72, .84), (.4, .82), (.2, .62), (.2, .36), (.4, .2), (.6, .22)], 40); solid(im, lambda d: [d.ellipse([P(x - q, y - q), P(x + q, y + q)], fill=C('dcc79c')) for (x, y), q in zip(c, np.linspace(.062, .008, len(c)))], depth=20, gloss=.5, tex=.1); solid(im, lambda d: d.polygon(loop([(.66, .74), (.84, .76), (.86, .9), (.68, .9)]), fill=C('6a5644')), depth=10); save(im, 'mammoth_tusk')
    im = stage('35312c'); solid(im, lambda d: d.polygon(loop([(.2, .2), (.5, .12), (.82, .2), (.86, .6), (.76, .86), (.4, .88), (.16, .72)]), fill=C('8c8070')), depth=22, gloss=.05, tex=.25); solid(im, lambda d: [d.polygon(loop([(.5, .2), (.66, .28), (.7, .42), (.5, .4), (.3, .42), (.34, .28)]), fill=C('4a3d34'))] + [d.polygon(loop([(.5 - .19 + i * .009, .42 + i * .035), (.5, .405 + i * .035), (.69 - i * .009, .42 + i * .035), (.67 - i * .009, .452 + i * .035), (.5, .435 + i * .035), (.33 + i * .009, .452 + i * .035)]), fill=C('54463b' if i % 2 else '433830')) for i in range(10)] + [d.polygon(loop([(.41, .77), (.59, .77), (.55, .84), (.45, .84)]), fill=C('4a3d34'))], depth=7, gloss=.5); solid(im, lambda d: [d.ellipse([P(.5 + q * .1 - .03, .29), P(.5 + q * .1 + .03, .33)], fill=C('6a584a')) for q in (-1, 1)] + [d.rounded_rectangle([P(.465, .4), P(.535, .79)], 30, fill=C('55473c'))], depth=8, gloss=.6); save(im, 'trilobite')
    im = stage('3a322a'); solid(im, lambda d: d.ellipse([P(.12, .5), P(.88, .9)], fill=C('8a6a46')), depth=20, gloss=0, tex=.35); solid(im, lambda d: [d.ellipse([P(x - .075, y - .1), P(x + .075, y + .1)], fill=C(c)) for x, y, c in ((.3, .6, 'c9b896'), (.7, .6, 'c2ae88'), (.5, .54, 'd4c4a2'), (.4, .7, 'd0be9a'), (.6, .71, 'c9b68e'))], depth=20, gloss=.3, tex=.12); d = ImageDraw.Draw(im); d.line([P(.55, .62), P(.58, .68), P(.62, .67), (P(.65, .74))], fill=C('3a2c1e'), width=6); save(im, 'dinosaur_nest')
    # Relics
    im = stage('3a2620'); solid(im, lambda d: [d.polygon([P(.5 + math.cos(a - .1) * .19, .46 + math.sin(a - .1) * .19), P(.5 + math.cos(a) * (.36 if i % 2 else .3), .46 + math.sin(a) * (.36 if i % 2 else .3)), P(.5 + math.cos(a + .1) * .19, .46 + math.sin(a + .1) * .19)], fill=C('dca83a')) for i, a in enumerate(np.linspace(0, 2 * math.pi, 24, endpoint=False))] + [d.ellipse([P(.29, .25), P(.71, .67)], fill=C('e8b848'))], depth=16, gloss=1); solid(im, lambda d: [d.ellipse([P(.35, .31), P(.65, .61)], fill=C('f0c65a')), d.ellipse([P(.42, .4), P(.46, .44)], fill=C('8a5a1a')), d.ellipse([P(.54, .4), P(.58, .44)], fill=C('8a5a1a')), d.arc([P(.42, .42), P(.58, .55)], 20, 160, fill=C('8a5a1a'), width=9)], depth=9, gloss=1); save(im, 'votive_sun')
    im = stage('2a2438'); solid(im, lambda d: [d.rectangle([P(.24, .44), P(.76, .8)], fill=C('c2c6cc')), d.polygon([P(.2, .44), P(.5, .18), P(.8, .44)], fill=C('d8b04a')), d.rectangle([P(.2, .78), P(.8, .84)], fill=C('d8b04a')), d.rectangle([P(.485, .1), P(.515, .22)], fill=C('e8c45a')), d.rectangle([P(.45, .135), P(.55, .16)], fill=C('e8c45a'))], depth=16, gloss=1); d = ImageDraw.Draw(im); [d.pieslice([P(x, .5), P(x + .12, .66)], 180, 360, fill=C('3a2030')) or d.rectangle([P(x, .58), P(x + .12, .75)], fill=C('3a2030')) for x in (.28, .44, .6)]; [d.ellipse([P(x + .035, .6), P(x + .085, .66)], fill=C(c)) for x, c in ((.28, 'c23a44'), (.44, '3f8fd0'), (.6, '3fae6a'))]; save(im, 'founders_reliquary')
    im = stage('3a2a22'); solid(im, lambda d: [d.rounded_rectangle([P(.48, .6), P(.52, .86)], 12, fill=C('6b4426')), d.rounded_rectangle([P(.3, .24), P(.7, .64)], 40, fill=C('c98a3a')), d.rectangle([P(.27, .21), P(.73, .27)], fill=C('d9a84a')), d.rectangle([P(.27, .61), P(.73, .67)], fill=C('d9a84a')), d.polygon([P(.34, .21), P(.5, .1), P(.66, .21)], fill=C('d9a84a'))], depth=20, gloss=.9); solid(im, lambda d: [d.ellipse([P(.79, .5), P(.87, .58)], fill=C('d9a84a'))], depth=9); d = ImageDraw.Draw(im); d.line([P(.7, .4), P(.8, .52)], fill=C('8a6a3a'), width=6); [d.line([P(x, .36), P(x + .03, .36), P(x + .015, .36), P(x + .015, .42), P(x + .035, .47), P(x - .005, .5)], fill=C('7a2a1a'), width=9) for x in (.34, .41, .48, .55, .62)]; [d.ellipse([P(x, .29), P(x + .022, .312)], fill=C('3f8f9a')) for x in np.linspace(.32, .66, 8)]; save(im, 'prayer_wheel')
    im = stage('26302c'); solid(im, lambda d: [d.line([P(*p) for p in smooth([(.34, .87), (.46, .55), (.56, .3), (.62, .18)])], fill=C('7a5230'), width=38), d.ellipse([P(.58, .1), P(.7, .2)], fill=C('8a5e38'))], depth=14, gloss=.2, tex=.25); solid(im, lambda d: [d.polygon(loop([(.5, .36), (.66, .4), (.68, .56), (.58, .62), (.47, .56), (.46, .42)]), fill=C('b98a52'))], depth=18, gloss=.5); solid(im, lambda d: d.polygon(loop([(.28, .5), (.36, .42), (.45, .5), (.42, .6), (.365, .64), (.3, .6)]), fill=C('e8d4c0')), depth=9); d = ImageDraw.Draw(im); [d.line([P(.365, .63), P(.365 + math.sin(a) * .08, .63 - math.cos(a) * .16)], fill=C('b08a74'), width=4) for a in np.linspace(-.7, .7, 7)]; save(im, 'pilgrims_staff')
    im = stage('2c2230'); solid(im, lambda d: [lathe(d, [(.17, .16), (.175, .28), (.14, .4), (.05, .47), (.028, .52), (.05, .56), (.028, .6), (.03, .7), (.12, .8), (.15, .84), (.15, .86)], 'e0b040')], depth=34, gloss=1.1, tex=.03); d = ImageDraw.Draw(im); d.ellipse([P(.33, .135), P(.67, .19)], fill=C('5a1a22'), outline=C('f2d27a'), width=8); solid(im, lambda d: [d.ellipse([P(x - .022, .28), P(x + .022, .325)], fill=C(c)) for x, c in ((.38, '3f8fd0'), (.46, 'c23a44'), (.54, '3fae6a'), (.62, 'c23a44'))], depth=6, gloss=1.5); save(im, 'holy_chalice')
    im = stage('22283a'); solid(im, lambda d: d.rectangle([P(.26, .24), P(.74, .76)], fill=C('e2d2a6')), depth=5, gloss=0, tex=.12); solid(im, lambda d: [d.rounded_rectangle([P(.2, y - .045), P(.8, y + .045)], 40, fill=C('d2be8c')) for y in (.22, .78)] + [d.rounded_rectangle([P(x - .05, y - .024), P(x + .05, y + .024)], 20, fill=C('d9a83a')) for x in (.16, .84) for y in (.22, .78)], depth=14, gloss=.8); d = ImageDraw.Draw(im)
    for j in range(10):
        x = .31
        while x < .69: k = rr.uniform(.008, .02); d.line([P(x, .33 + j * .038), P(x + k, .33 + j * .038 + rr.uniform(-.008, .012))], fill=C('2a1a12'), width=6); x += k + .007
    save(im, 'scroll_of_the_covenant')

def music():
    import music as M
    SR = M.SR
    def render(notes, beat, voice, secs, mix=.25):
        x = np.zeros(int(secs * SR))
        for at, dur, midi, vol in notes:
            sig = voice(M.hz(midi), max(.12, dur * beat)) * vol; i = int(at * beat * SR); n = min(len(sig), len(x) - i)
            if n > 0: x[i:i + n] += sig[:n]
        x = np.concatenate([x, np.zeros(SR)]); x = M.reverb(x, 2.0, mix); f = int(1.2 * SR); x[-f:] *= np.linspace(1, 0, f); return M.master(x, .75)
    def piano(f, dur):
        n = int((dur + .5) * SR); t = np.arange(n) / SR; d = 2.2 + f / 500
        x = sum(a * np.sin(2 * np.pi * f * k * (1 + .0004 * k * k) * t) * np.exp(-t * d * (.6 + .3 * k)) for k, a in ((1, 1), (2, .5), (3, .28), (4, .16), (5, .09), (6, .05)))
        r = int(.35 * SR); x[-r:] *= np.linspace(1, 0, r); x[:60] *= np.linspace(0, 1, 60); return x
    def choir(f, dur):
        n = int((dur + .25) * SR); t = np.arange(n) / SR; v = 1 + .004 * np.sin(2 * np.pi * 4.8 * t) * np.minimum(1, t * 2); x = 0
        for det in (.997, 1, 1.0035):
            ph = 2 * np.pi * np.cumsum(f * det * v) / SR; x = x + sum(np.exp(-((f * k - 620) / 420) ** 2) * np.sin(k * ph) + .5 * np.exp(-((f * k - 1080) / 300) ** 2) * np.sin(k * ph) + .25 * np.sin(k * ph) / k ** 2 for k in range(1, 9))
        return x * M.env(n, .12, .1, .9, .3)
    # A chant in the manner of Hildegard: rising fifth, long melisma over a drone, E mode
    mel = [(52, 1.5), (59, 1), (59, .5), (60, .5), (59, .5), (57, .5), (59, 2), (62, .5), (64, 1.5), (62, .5), (60, .5), (59, .5), (57, .5), (55, .5), (57, .5), (59, 1.5), (55, .5), (57, .5), (55, .5), (53, .5), (52, 2.5)]; q = []; at = 0
    for m, L in mel: q.append((at, L, m + 7, .8)); at += L
    q += [(0, at, 47, .25), (0, at, 40 + 12, .22)]; M.write('work_vis', render(q, .82, choir, at * .82 + .4, .42))
    # Bach, Prelude in C, BWV 846, first bars
    q = []
    for b, ch in enumerate([(60, 64, 67, 72, 76), (60, 62, 69, 74, 77), (59, 62, 67, 74, 77), (60, 64, 67, 72, 76), (60, 64, 69, 76, 81), (60, 62, 66, 69, 74)]):
        for h in range(2):
            for i, k in enumerate((0, 1, 2, 3, 4, 2, 3, 4)): q.append((b * 4 + h * 2 + i * .25, 1.6 if i < 2 else .3, ch[k], .8 if i == 0 else .6))
    q += [(24, 4, m, .7) for m in (59, 62, 67, 74, 79)]; M.write('work_prelude', render(q, .72, piano, 28 * .72))
    # Beethoven, Symphony No. 9, the hymn theme: low strings alone, then everyone
    theme = [(66, 1), (66, 1), (67, 1), (69, 1), (69, 1), (67, 1), (66, 1), (64, 1), (62, 1), (62, 1), (64, 1), (66, 1)]; q = []; at = 0
    for part, end in ((0, [(66, 1.5), (64, .5), (64, 2)]), (1, [(64, 1.5), (62, .5), (62, 2)])):
        for m, L in theme + end:
            q.append((at, L, m - 12, .6)); q.append((at, L, m, .5 * part + .15))
            if part: q.append((at, L, m + 12, .3))
            at += L
    for i, r in enumerate([(38, 57), (45, 57), (38, 57), (45, 57), (38, 57), (45, 57), (38, 57), (38, 57)]): q += [(16 + i * 2, 2, m, .3) for m in r]
    M.write('work_joy', render(q, .5, lambda f, d: M.strings(f, d, 2400), at * .5 + .3, .35))
    # Joplin, Maple Leaf Rag, opening strain in A flat
    q = []; right = [(.5, 68), (1, 75), (1.5, 72), (2, 80), (2.5, 75), (3, 72), (3.5, 80)]
    for b in range(2): q += [(b * 4 + t * .5 * 2 / 2, .45, m, .55) for t, m in [(x * 1.0, y) for x, y in right]]
    for b, (lo, chord, top) in enumerate([((44, 56), (60, 63), None), ((39, 51), (58, 61, 67), None)] * 2 + [((44, 56), (60, 63, 68), None)] * 2): 
        for t in (0, 1, 2, 3): q += [(b * 4 + t, .5, m, .5) for m in ((lo[0], lo[1]) if t % 2 == 0 else chord)]
    for b, line in enumerate([[68, 75, 72, 80, 75, 72, 80], [67, 73, 70, 79, 73, 70, 79], [68, 75, 72, 80, 75, 72, 80], [67, 73, 70, 79, 73, 70, 79], [68, 72, 75, 80, 84, 87, 92], [92, 87, 84, 80, 75, 72, 68]]):
        if b < 2: continue
        q += [(b * 4 + .5 + i * .5, .45, m, .6) for i, m in enumerate(line)]
    q += [(b * 4 + .5 + i * .5, .45, m, .55) for b in (1,) for i, m in enumerate([67, 73, 70, 79, 73, 70, 79])]
    q = [e for e in q if not (4 <= e[0] < 8 and e[2] in (68, 75, 72, 80))]
    q += [(24, 1, m, .7) for m in (44, 56, 68, 72, 75, 80)]; M.write('work_rag', render(q, .33, piano, 26 * .33, .12))

if __name__ == '__main__':
    what = sys.argv[1:] or ['art', 'music']
    os.makedirs(OUT, exist_ok=True)
    if 'art' in what: paintings(); pages(); objects()
    if 'music' in what: music()
