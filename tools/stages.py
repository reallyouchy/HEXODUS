"""Hand-built sets for the leader scenes: python tools/stages.py [Keys]. Writes art/stages/<Key>.glb.

Authored in metres at one sixteenth size, in the camera's frame: the ruler stands at the origin facing +z and the
view runs away down -z. The lower two fifths of the screen carry the talks, so what matters rises above eye level,
and landmarks stand left of centre because the ruler stands right of it.
"""
import sys, os, lean
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import *
from math import sqrt, hypot, floor
OAK = '6f4c30'; GOLD = 'd9a441'; IRON = '4a4c50'; MARBLE = 'e6dfcf'; DARK = '1c1714'; BRONZE = '9a7038'
SETS = {}
def atan2_(y, x): return math.atan2(y, x)
def stage(f): SETS[f.__name__] = f; return f

# ---- a kit of parts
def cloth(s, x, y, z, w, h, col, yaw=0, wave=.08, turns=2.2, fork=0, m=14, n=10, sag=0.):
    """A hanging or flying cloth from its top left corner. col may be a function of (u, v)."""
    v = []; f = []; c = []; ph = s.rng.random() * 6
    for j in range(n + 1):
        for i in range(m + 1):
            u, t = i / m, j / n; q = u - fork * max(0, u - .7) * (1 - abs(2 * t - 1)) * 2; v.append((w * q, -h * t - sag * sin(pi * u), wave * w * u * sin(u * turns * tau + t * 1.6 + ph))); c.append(hexcol(col(u, t) if callable(col) else col) * (.86 + .14 * cos(u * turns * tau + t * 1.6 + ph)))
    for j in range(n):
        for i in range(m): a = j * (m + 1) + i; f.append((a, a + 1, a + m + 2, a + m + 1))
    with s.push(x, y, z, yaw): s.add(v, f, None, PLASTER, smooth=True, cols=c, sheet=True, jitter=.01); s.add(v, [q[::-1] for q in f], None, PLASTER, smooth=True, cols=c, sheet=True, jitter=.01)
def low(z, h): return min(h, (.5 + 1.5 * (1 - z / 6)) * .97) if z > -14 else h  # what the frame can hold at that depth
def flag(s, x, y, z, h, w, hh, col, yaw=0, tip=GOLD, r=.035, **k): h = low(z, h) if y == 0 else h; s.rod((x, y, z), (x, y + h, z), r, OAK, WOOD, n=8); s.lathe(x, y + h, z, [(r * 1.6, 0), (r * 2.4, r * 2), (.002, r * 7)], tip, METAL, 8); cloth(s, x, y + h - .05, z, w, hh, col, yaw, **k)
def nobori(s, x, y, z, h, w, col, yaw=0): h = low(z, h); s.rod((x, y, z), (x, y + h, z), .03, DARK, WOOD, n=6); s.rod((x, y + h - .05, z), (x + w * cos(yaw), y + h - .05, z - w * sin(yaw)), .02, DARK, WOOD, n=5); cloth(s, x, y + h - .06, z, w, h * .72, col, yaw, wave=.12, turns=.8, m=18, n=44)
def merlons(s, x, y, z, w, col, yaw=0, step=1.1, h=.7, d=.4, code=STONE, top=1.):
    n = max(2, int(w / step))
    with s.push(x, y, z, yaw): [s.box(-w / 2 + step * .5 + (w - step) * i / (n - 1), 0, 0, step * .58, h, d, col, code, top=top) for i in range(n)]
def wall(s, x, z, w, h, d, col, yaw=0, y=0, code=STONE, mer=True, step=1.1): s.box(x, y, z, w, h, d, col, code, yaw); mer and merlons(s, x, y + h, z, w, col, yaw, step, step * .6, d * .8, code)
def tower(s, x, z, w, h, col, y=0, code=STONE, step=.9, round_=False, top=1.):
    if round_: s.cyl(x, y, z, w / 2, h, col, code, 20, top=w / 2 * top); [s.box(x + cos(a) * w * .46, y + h, z + sin(a) * w * .46, w * .16, w * .17, w * .12, col, code, yaw=-a + pi / 2) for a in np.linspace(0, tau, 10, False)]
    else: s.box(x, y, z, w, h, w, col, code, top=top); [merlons(s, x + dx * w * .5 * top, y + h, z + dz * w * .5 * top, w * top, col, yw, step, step * .6, .3, code) for dx, dz, yw in ((0, 1, 0), (0, -1, 0), (1, 0, pi / 2), (-1, 0, pi / 2))]
def column(s, x, y, z, r, h, col, n=24, cap=None, flutes=0, code=PLASTER, base=True, square=True):
    cap = cap or col
    if base: s.box(x, y, z, r * 3, r * .5, r * 3, cap, code); s.lathe(x, y + r * .5, z, [(r * 1.35, 0), (r * 1.4, r * .2), (r * 1.1, r * .4), (r * 1.2, r * .6), (r, r * .75)], cap, code, n)
    if flutes:
        v = []; f = []; m = flutes * 2; R = 6
        for k in range(R + 1):
            q = r * (1 - .16 * (k / R) ** 1.5)
            for i in range(m): a = pi * i / flutes; w = q * (1 if i % 2 else .9); v.append((x + cos(a) * w, y + r + (h - r * 2.6) * k / R, z + sin(a) * w))
        for k in range(R):
            for i in range(m): j = (i + 1) % m; f.append((k * m + i, k * m + j, k * m + m + j, k * m + m + i))
        s.add(v, f, col, code, smooth=True, jitter=.02)
    else: s.cyl(x, y + r * .8, z, r, h - r * 2.4, col, code, n, top=r * .88)
    s.lathe(x, y + h - r * 1.7, z, [(r * .9, 0), (r * 1.05, r * .2), (r, r * .35), (r * 1.45, r * 1.2)], cap, code, n)
    if square: s.box(x, y + h - r * .5, z, r * 3, r * .5, r * 3, cap, code)
def voussoirs(s, x, y, z, r, t, d, cols, yaw=0, n=13, point=0., legs=0., inner=None, a0=0, a1=pi):
    """An arch ring of cut stones. point > 0 makes it pointed, cols alternate."""
    def at(q, a): px = -cos(a) * q; return (px, sin(a) * q * (1 + point * (1 - abs(cos(a)))))
    with s.push(x, y, z, yaw):
        for i in range(n):
            a, b = a0 + (a1 - a0) * i / n, a0 + (a1 - a0) * (i + 1) / n; q = [at(r, a), at(r, b), at(r + t, b), at(r + t, a)]; v = [(p[0], p[1], e * d / 2) for e in (-1, 1) for p in q]; s.add(v, [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)], cols[i % len(cols)], PLASTER)
        if legs: [s.box(e * (r + t / 2), -legs, 0, t, legs, d, cols[0], PLASTER) for e in (-1, 1)]
def arcwall(s, x, y, z, w, h, d, r, spring, col, yaw=0, point=0., n=16, code=PLASTER, soffit=None):
    """Wall face with one arched opening, solid above and at the sides."""
    def at(a): return (-cos(a) * r, spring + sin(a) * r * (1 + point * (1 - abs(cos(a)))))
    with s.push(x, y, z, yaw):
        for e in (-1, 1): s.box(e * (w / 2 + r) / 2, 0, 0, w / 2 - r, h, d, col, code)
        pts = [at(pi * i / n) for i in range(n + 1)]
        for zz in (-d / 2, d / 2): s.sheet([p for i in range(n) for p in ((*pts[i], zz), (*pts[i + 1], zz), (pts[i + 1][0], h, zz), (pts[i][0], h, zz))], [(4 * i, 4 * i + 1, 4 * i + 2, 4 * i + 3) for i in range(n)], col, code, (0, 0, zz))
        s.add([(p[0], p[1], q * d / 2) for p in pts for q in (-1, 1)], [(2 * i + 1, 2 * i, 2 * i + 2, 2 * i + 3) for i in range(n)], soffit or col, code, sheet=True); s.add([(p[0], p[1], q * d / 2) for p in pts for q in (-1, 1)], [(2 * i, 2 * i + 1, 2 * i + 3, 2 * i + 2) for i in range(n)], soffit or col, code, sheet=True)
def onion(s, x, y, z, r, h, col, tip=GOLD, code=PLASTER, bulge=.25, n=24, ribs=0): s.dome(x, y, z, r, h, col, code, n, 10, .02, bulge); s.rod((x, y + h * .97, z), (x, y + h * 1.3, z), r * .035, tip, METAL); s.blob(x, y + h * 1.08, z, r * .08, tip, METAL); [s.loft([(x + cos(a) * r * 1.01 * (cos(b) + bulge * sin(2 * b)), y + h * sin(b), z + sin(a) * r * 1.01 * (cos(b) + bulge * sin(2 * b))) for b in np.linspace(0, 1.45, 8)], [r * .03] * 8, tip, METAL, 5) for a in np.linspace(0, tau, ribs, False)]
def minaret(s, x, z, h, r, col, y=0, roof='58666e'):
    s.cyl(x, y, z, r * 1.5, h * .16, col, PLASTER, 12, top=r * 1.1); s.cyl(x, y + h * .16, z, r, h * .62, col, PLASTER, 16, top=r * .82)
    for k in (.42, .62, .78): s.lathe(x, y + h * k - r * .6, z, [(r * .85, 0), (r * 1.6, r * .6), (r * 1.6, r * .95), (r * .8, r * .96)], col, PLASTER, 16)
    s.lathe(x, y + h * .78, z, [(r * .84, 0), (r * .02, h * .2)], roof, METAL, 16); s.rod((x, y + h * .97, z), (x, y + h * 1.03, z), r * .08, GOLD, METAL)
FOLK = np.load(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'folk.npz')); FP = {str(k): i for i, k in enumerate(FOLK['parts'])}
def aim_(a, b):
    """The turn that carries direction a onto direction b."""
    a, b = np.array(a, float), np.array(b, float); a /= np.linalg.norm(a) + 1e-9; b /= np.linalg.norm(b) + 1e-9; v = np.cross(a, b); c = a @ b
    if c < -.9999: return np.diag([1., -1., -1.])
    k = np.array([[0, -v[2], v[1]], [v[2], 0, -v[0]], [-v[1], v[0], 0]]); return np.eye(3) + k + k @ k / (1 + c)
def reach_(S, T, l1, l2, hint):
    """Where a joint must sit for two bones of these lengths to run from S to T, bent toward the hint."""
    d = T - S; L = np.linalg.norm(d); m = min(L, (l1 + l2) * .995); d = d / max(L, 1e-6); c = (l1 * l1 + m * m - l2 * l2) / (2 * m); q = np.sqrt(max(0, l1 * l1 - c * c)); h = np.array(hint, float); h -= d * (h @ d); h /= np.linalg.norm(h) + 1e-9; return S + d * c + h * q, S + d * m
def person_(sex, far, hands, feet, bend=0., turn=0., nod=0., drop=0.):
    """The bystander's mesh in a pose. hands and feet are targets (None keeps them at rest); bend leans from the hips."""
    k = sex + ('far' if far else ''); V, W, J = FOLK[k + '_V'].astype(float), FOLK[k + '_W'], FOLK[k + '_J'].astype(float); n = len(FP); R = [np.eye(3)] * n; P = [None] * n; ix = lambda q: FP[q]; at = lambda q: J[ix(q)] if q in FP else J[n + ('foot.L', 'foot.R').index(q)]
    rx = lambda a: np.array([[1, 0, 0], [0, cos(a), -sin(a)], [0, sin(a), cos(a)]]); ry = lambda a: np.array([[cos(a), 0, sin(a)], [0, 1, 0], [-sin(a), 0, cos(a)]])
    base = at('hips') + np.array([0, -drop, 0]); R[ix('hips')] = np.eye(3); P[ix('hips')] = base
    def child(c, p, r=None): P[ix(c)] = P[ix(p)] + R[ix(p)] @ (at(c) - at(p)); R[ix(c)] = R[ix(p)] if r is None else r @ R[ix(p)]
    child('spine', 'hips', rx(bend * .6)); child('chest', 'spine', rx(bend * .4) @ ry(turn * .4)); child('neck', 'chest', rx(-bend * .4)); child('head', 'neck', rx(nod) @ ry(turn))
    for i, q in enumerate('LR'):
        child('clav.' + q, 'chest'); child('upperarm.' + q, 'clav.' + q); S = P[ix('upperarm.' + q)]; a, b, c = at('upperarm.' + q), at('forearm.' + q), at('hand.' + q); l1, l2 = np.linalg.norm(b - a), np.linalg.norm(c - b); e = 1 if q == 'L' else -1
        T = np.array(hands[i], float) if hands[i] is not None else S + R[ix('chest')] @ np.array([e * .1, -(l1 + l2) * .965, .07]); E, H = reach_(S, T, l1, l2, (e * .5, -.6, -.7)); R[ix('upperarm.' + q)] = aim_(b - a, E - S); P[ix('forearm.' + q)] = E; R[ix('forearm.' + q)] = aim_(c - b, H - E); P[ix('hand.' + q)] = H; R[ix('hand.' + q)] = R[ix('forearm.' + q)]
        child('thigh.' + q, 'hips'); S = P[ix('thigh.' + q)]; a, b, c = at('thigh.' + q), at('shin.' + q), at('foot.' + q); l1, l2 = np.linalg.norm(b - a), np.linalg.norm(c - b); T = np.array(feet[i], float) if feet[i] is not None else np.array([S[0], c[1], c[2]]); K, H = reach_(S, T, l1, l2, (e * .15, .1, 1)); R[ix('thigh.' + q)] = aim_(b - a, K - S); P[ix('shin.' + q)] = K; R[ix('shin.' + q)] = aim_(c - b, H - K)
    puff = np.zeros(len(V))  # cloth hangs clear of the muscles
    for q, w in (('chest', .022), ('spine', .026), ('hips', .02), ('upperarm.L', .017), ('upperarm.R', .017), ('forearm.L', .013), ('forearm.R', .013), ('thigh.L', .018), ('thigh.R', .018), ('shin.L', .012), ('shin.R', .012)): puff += W[:, ix(q)] * w
    F0 = FOLK[k + '_F']; N = np.zeros_like(V); fn = np.cross(V[F0[:, 1]] - V[F0[:, 0]], V[F0[:, 2]] - V[F0[:, 0]]); [np.add.at(N, F0[:, i], fn) for i in range(3)]; N /= np.linalg.norm(N, axis=1)[:, None] + 1e-9; V = V + N * puff[:, None]
    out = np.zeros_like(V)
    for i in range(n): out += W[:, i:i + 1] * ((V - J[i]) @ R[i].T + P[i])
    return out, FOLK[k + '_F'].astype(int).tolist(), W.argmax(1), P, R, FOLK[k + '_E']
def man(s, x, y, z, h, tunic, skin='9c6a48', yaw=0, helm=None, spear=0, shield=None, pose='stand', cape=None, pants=None, crest=None, shcol=None, plume=None, sex='m', hands=None, bend=0., nod=0., look=0., skirt=None, hat=None, hair=None, apron=None, sleeves=True):
    """A bystander or statue. shield is a radius; pose stand, march, seat, row, kneel or haul. hands are two targets in metres, x across, y up, z ahead."""
    with s.push(x, y, z, yaw, h / 1.75):
        far = s.name == 'Far'; same = str(skin) == str(tunic); low = pose not in ('stand', 'march', 'haul'); drop = .44 if pose in ('seat', 'row') else .4 if pose == 'kneel' else .04 if pose == 'march' else 0.; hip = .92 - drop
        H = list(hands) if hands else [None, None]; Ft = [None, None]
        if pose == 'march': Ft = [(.1, .07, .3), (-.1, .13, -.32)]; H = H if hands else [(.26, .96, -.16), (-.26, 1., .22)]
        elif pose in ('seat', 'row'): Ft = [(.13, .07, .46), (-.13, .07, .42)]; H = H if hands else ([(.12, hip + .3, .42), (-.12, hip + .3, .42)] if pose == 'row' else [(.14, hip + .14, .3), (-.14, hip + .14, .3)])
        elif pose == 'kneel': Ft = [(.12, .07, .3), (-.12, .06, -.42)]; H = H if hands else [(.12, hip + .1, .4), (-.12, hip + .16, .42)]
        elif pose == 'haul': bend = bend or .3; Ft = [(.12, .07, .34), (-.12, .1, -.34)]; H = H if hands else [(.05, 1.12, .5), (-.05, 1.2, .3)]
        if spear and not hands: H[0] = (.34, hip + .52, .22)
        if shield and not hands: H[1] = (-.17, hip + .3, .36)
        V, F, who, P, R, eye = person_(sex, far, H, Ft, bend, look, nod, drop); names = list(FP); hc, hr = P[FP['head']], R[FP['head']]; hj = FOLK[sex + ('far' if far else '') + '_J'][FP['head']]; on = lambda p: hc + hr @ (np.array(p, float) - hj)
        sk, tu, pa = hexcol(skin), hexcol(tunic), hexcol(skin if pants is None else pants); hue = hexcol(hair) if hair else hexcol(('1c1613', '3a281c', '5a4028', '2a201a')[int(abs(x * 7 + z * 13)) % 4]); wear = bool(helm or hat); C = []; rest = FOLK[sex + ('far' if far else '') + '_V']; ey = eye[1]
        for i, w in enumerate(who):
            n = names[w].split('.')[0]; c = sk if n in ('head', 'neck', 'hand') or (n == 'forearm' and (spear or not sleeves)) else pa if n in ('thigh', 'shin') else tu
            if n == 'shin' and rest[i][1] < .1 and not same: c = hexcol('2a1c14')
            if n == 'head' and not same and (rest[i][1] > ey + .058 or (rest[i][2] < eye[2] - .1 and rest[i][1] > ey - .07)): c = hue
            if n == 'head' and not same and not far and sex == 'm' and int(abs(x * 11 + z * 5)) % 3 and rest[i][1] < ey - .062 and rest[i][2] > eye[2] - .06: c = hue * .7 + sk * .3
            C.append(c)
        s.add(V, F, None, PLAIN, smooth=True, cols=C, jitter=.02)
        if not same and not far:
            for e in (-1, 1): p = on((e * eye[0], eye[1], eye[2] + .012)); s.blob(*p, .0125, '1a1410', PLAIN, .55, 6); p = on((e * eye[0], eye[1] + .021, eye[2] + .014)); s.box(*p, .032, .006, .008, hue * .8, PLAIN)
        if not same and not wear: p = on((0, ey + .055, eye[2] - .088)); s.blob(*p, .098, hue, FUR, 1.02, 7 if far else 12)
        if not same and sex == 'f' and not wear: a, b, c = on((0, ey + .03, eye[2] - .16)), on((0, ey - .12, eye[2] - .17)), on((0, ey - .3, eye[2] - .19)); s.loft([a, b, c], [(.075, .04), (.07, .035), (.03, .02)], hue, FUR, 8)
        if not same:
            q = 10 if far else 22; g = skirt or tunic; f0 = .26 if sex == 'm' else .06; base = P[0]
            if not low or skirt:
                if pants is not None and not skirt: f0 = hip - .3
                L = (hip - f0) if not low else hip * .8; rings = []
                for j in range(5):
                    t = j / 4; r = .185 + (.09 + .06 * (sex == 'f')) * t * min(1, L / .5); rings += [(cos(a) * r * (1 + .06 * t * sin(a * 7)), hip + .1 - (L + .1) * t, base[2] + sin(a) * r * (.84 + 1.1 * t * (pose in ('march', 'haul'))) * (1 + .06 * t * sin(a * 7)) + bend * .1 * (1 - t)) for a in np.linspace(0, tau, q, False)]
                fs = [(j * q + i, j * q + (i + 1) % q, j * q + q + (i + 1) % q, j * q + q + i) for j in range(4) for i in range(q)]; s.add(rings, fs, g, PLASTER, smooth=True, jitter=.03, sheet=True); s.add(rings, [f[::-1] for f in fs], g, PLASTER, smooth=True, jitter=.03, sheet=True)
            w0 = P[FP['spine']]; s.lathe(0, w0[1] - .04, w0[2], [(.186, 0), (.192, .025), (.186, .05)], '3a261a', PLAIN, q, sz=.78)
            if apron: s.add([(-.13, hip + .3, .15 + bend * .2), (.13, hip + .3, .15 + bend * .2), (.16, hip - .3, .2), (-.16, hip - .3, .2)], [(0, 1, 2, 3), (3, 2, 1, 0)], apron, PLASTER, sheet=True)
        top = on((0, ey + .035, eye[2] - .085))
        if helm: s.dome(*top, .12, .16, helm, METAL if helm != DARK else PLAIN, 14, 5); far or s.lathe(*top, [(.118, 0), (.13, .006), (.118, .02)], helm, METAL if helm != DARK else PLAIN, 14)
        if hat:
            hk, hcol = hat if isinstance(hat, tuple) else ('cap', hat)
            if hk == 'cap': s.dome(top[0], top[1] + .012, top[2], .113, .13, hcol, PLASTER, 14, 5)
            elif hk == 'brim': s.lathe(*(top + [0, .02, 0]), [(.23, -.012), (.235, 0), (.112, .012), (.1, .11), (.001, .13)], hcol, PLASTER, 18)
            elif hk == 'cone': s.lathe(*(top + [0, .01, 0]), [(.27, -.03), (.12, .07), (.001, .17)], hcol, THATCH, 18)
            elif hk == 'turban': s.lathe(*(top + [0, -.005, 0]), [(.1, 0), (.15, .035), (.15, .085), (.09, .13), (.001, .14)], hcol, PLASTER, 16)
            elif hk == 'scarf': s.dome(top[0], top[1] - .015, top[2] - .008, .118, .15, hcol, PLASTER, 14, 5); s.loft([on((0, ey + .02, eye[2] - .16)), on((0, ey - .13, eye[2] - .15)), on((0, ey - .24, eye[2] - .16))], [(.1, .05), (.1, .06), (.13, .05)], hcol, PLASTER, 10)
            elif hk == 'tall': s.cyl(*top, .11, .2, hcol, PLASTER, 14, top=.115); s.lathe(*top, [(.18, 0), (.18, .01), (.1, .012)], hcol, PLASTER, 16)
        if crest: s.loft([(0, hip + .84, -.16), (0, hip + 1.0, -.04), (0, hip + .98, .1)], [(.02, .05), (.022, .07), (.015, .03)], crest, FUR, 6, fine=2)
        if cape: s.loft([(0, hip + .52, -.06), (0, hip + .1, -.17), (0, .25, -.24)], [(.2, .05), (.25, .05), (.3, .04)], cape, PLASTER, 12, fine=2)
        if spear: s.rod((.34, 0, .24), (.34, spear, .22), .014, OAK, WOOD, n=5); s.lathe(.34, spear, .22, [(.014, 0), (.03, .08), (.001, .26)], 'b9bec4', METAL, 6)
        if shield:
            with s.push(-.2, hip + .22, .44, 0, 1, pi / 2): s.lathe(0, 0, 0, [(shield, 0), (shield * .96, .02), (shield * .5, .07), (.001, .09)], shcol or helm or GOLD, METAL, 20)
def tent(s, x, z, w, h, a, b, yaw=0, y=0, n=16, fl=None):
    with s.push(x, y, z, yaw):
        for i in range(n):
            p, q = tau * i / n, tau * (i + 1) / n; c = (a, b)[i % 2]; L = lambda k, r, yy: (cos(k) * r, yy, sin(k) * r); s.add([L(p, w * .5, 0), L(q, w * .5, 0), L(q, w * .52, h * .45), L(p, w * .52, h * .45)], [(0, 1, 2, 3), (3, 2, 1, 0)], c, PLASTER, sheet=True); s.add([L(p, w * .58, h * .43), L(q, w * .58, h * .43), L(q, w * .22, h * .72), L(p, w * .22, h * .72)], [(0, 1, 2, 3), (3, 2, 1, 0)], c, PLASTER, sheet=True); s.add([L(p, w * .22, h * .72), L(q, w * .22, h * .72), (0, h, 0)], [(0, 1, 2), (2, 1, 0)], c, PLASTER, sheet=True)
        s.rod((0, h * .9, 0), (0, h * 1.22, 0), .035, OAK, WOOD); cloth(s, 0, h * 1.22, 0, w * .32, h * .13, fl or b, .4, fork=.4)
def house(s, x, z, w, h, d, col, roof=None, yaw=0, y=0, win=(2, 2), rc='8a4a34', kind='gable', wc='2a211c', code=PLASTER):
    with s.push(x, y, z, yaw):
        s.box(0, -.3, 0, w, h + .3, d, col, code); a, b = win; [s.box(-w / 2 + w * (i + .5) / a, h * (j + .35) / b, d / 2, w * .11, h / b * .4, .06, wc, PLAIN) for i in range(a) for j in range(b)]
        if roof: (s.gable if kind == 'gable' else s.hip)(0, h, 0, w, roof, d, rc, TILE)
        elif kind == 'flat': [s.box(0, h, q * d / 2, w, .25, .15, col, code) for q in (-1, 1)]
def crag(s, x, y, z, w, h, d, col, n=11, rows=7, rough=.16, yaw=0, smooth=True): s.rock(x, y, z, w, h, d, col, ROCK, n, rough, yaw, smooth, rows)
def pot(s, x, y, z, r, col, band=None): s.lathe(x, y, z, [(r * .45, 0), (r, r * .9), (r * .95, r * 1.4), (r * .45, r * 1.95), (r * .55, r * 2.15)], col, PLASTER, 16); band and s.lathe(x, y + r * 1.0, z, [(r * 1.01, 0), (r * 1.01, r * .2)], band, PLASTER, 16)
def wheel(s, x, y, z, r, col=OAK, n=10, yaw=0, w=.06):
    with s.push(x, y, z, yaw): s.loft([(cos(a) * r, sin(a) * r, 0) for a in np.linspace(0, tau, 25)], [(w, w)] * 25, col, WOOD, 6); [s.rod((0, 0, 0), (cos(a) * r, sin(a) * r, 0), w * .5, col, WOOD, n=5) for a in np.linspace(0, tau, n, False)]; s.rod((0, 0, -w * 2), (0, 0, w * 2), w * 1.7, IRON, METAL, n=10)
def hang(s, x, y, z, L, r, col=GOLD, glow='ffcf80', n=8):
    """A hanging lamp ring."""
    s.rod((x, y, z), (x, y + L, z), .012, col, METAL); s.loft([(x + cos(a) * r, y, z + sin(a) * r) for a in np.linspace(0, tau, 21)], [.02] * 21, col, METAL, 5); [s.rod((x + cos(a) * r, y, z + sin(a) * r), (x, y + L * .4, z), .008, col, METAL, n=4) for a in np.linspace(0, tau, 4, False)]; [(s.lathe(x + cos(a) * r, y - .02, z + sin(a) * r, [(.02, 0), (.045, .1), (.035, .12)], 'cfe0e0', PLASTER, 8), s.blob(x + cos(a) * r, y + .13, z + sin(a) * r, .03, glow, GLOW, 1.7, 6)) for a in np.linspace(0, tau, n, False)]
def candle(s, x, y, z, h=.2, r=.016): s.cyl(x, y, z, r, h, 'efe6cf', PLASTER, 8); s.blob(x, y + h + .035, z, .016, 'ffd080', GLOW, 2., 6)
def tree(s, x, y, z, h, cols, trunk='5d4632', n=26, spread=.34, flat=.8, t=.38, bare=False):
    """Trunk, limbs and masses of real leaves; or, bare, the limbs and their twigs."""
    r = s.rng; T = h * t; near = s.name != 'Far'; hi = mix(trunk, 'd8c4a4', .4); s.stem([(x, y - .3, z), (x + h * .02, y + T * .6, z), (x - h * .01, y + T, z), (x, y + h * .75, z)], [h * .036, h * .026, h * .018, h * .006], mix(trunk, '1a130e', .35), hi, 12 if near else 7, .07, 5, .9, 5, fine=3 if near else 2, reach=.12); m = max(4, n // (2 if near else 3))
    for i in range(n if bare else m):
        k = n if bare else m; a = i * 2.4; d = spread * h * sqrt((i + .5) / k); yy = T + (h - T) * (1 - (i / k) * .5) * r.uniform(.35, 1.); e = (x + cos(a) * d, y + yy, z + sin(a) * d); q = (x + cos(a) * d * .5, y + yy * .8, z + sin(a) * d * .5)
        if bare: s.loft([(x, y + T * .8 + yy * .15, z), q, e], [h * .011, h * .007, h * .002], trunk, BARK, 5); [s.rod(q, (e[0] + r.uniform(-1, 1) * h * .08, e[1] + h * r.uniform(-.02, .09), e[2] + r.uniform(-1, 1) * h * .08), h * .004, trunk, BARK, h * .001, 3) for _ in range(3)]
        else:
            if i % 2 == 0: s.loft([(x, y + T * .85, z), q, e], [h * .011, h * .007, h * .003], trunk, BARK, 5)
            c = hexcol(cols[i % len(cols)]); s.crown(e, h * r.uniform(.105, .15) * (26 / max(12, n)) ** .3 * (1 if near else 1.25), flat, BROAD if i % 3 else FINE, c * .55, np.clip(c * 1.3, 0, 1), 16 if near else 8, .5, .62, c * .4)
def conifer(s, x, y, z, h, cols, w=.24, tiers=9, trunk='4f3b2b', low=.2):
    r = s.rng; near = s.name != 'Far'; s.stem([(x, y - .3, z), (x, y + h * .5, z), (x, y + h * .97, z)], [h * .028, h * .018, h * .003], mix(trunk, '1a130e', .3), mix(trunk, 'c8b090', .35), 9 if near else 6, .06, 4, .6, 4, fine=2); tiers = int(tiers * 1.5) if near else tiers
    for k in range(tiers):
        t = k / tiers; yy = y + h * (low + (.98 - low) * t); q = w * h * (1.12 * (1 - t) ** .85 + .05); m = 7 if near else 5
        for i in range(m):
            a = i * tau / m + k * 1.7 + r.uniform(-.2, .2); l = q * r.uniform(.82, 1.14); u = np.array((cos(a), 0, sin(a))); o = np.array((x, yy + q * .16, z)); c = hexcol(cols[(i + k) % len(cols)]); s.bough([o, o + u * l * .55 - (0, l * .1, 0), o + u * l - (0, l * (.42 - .5 * t), 0)], l * .46, BOUGH, c * .55, np.clip(c * 1.25, 0, 1), .4, u * .6 + (0, .5, 0))
    c = hexcol(cols[0]); [s.card((x, y + h * .96, z), (cos(a) * h * .03, 0, sin(a) * h * .03), (0, h * .06, 0), BOUGH, (cos(a), 1, sin(a)), c * .8, c * 1.2) for a in (0, 1.6)]
def palm(s, x, y, z, h, n=16, fr=.36, lean=.08, royal=False):
    r = s.rng; tx = x + h * lean; near = s.name != 'Far'; s.stem([(x, y - .3, z), (x + h * lean * .3, y + h * .5, z), (tx, y + h, z)], [h * .03, h * (.026 if royal else .02), h * .016], '8f8778' if royal else '5a4632', 'cfc6b4' if royal else 'a88a64', 12 if near else 7, .02, 3, .5 if not royal else .1, 5, fine=6 if near else 3)
    # Old leaf scars ring the stem.
    if not royal and near: [s.lathe(x + h * lean * (i / 13) ** 1.5, y + h * i / 13, z, [(h * .0235 * (1 - .28 * i / 13), 0), (h * .019, h * .012)], '7a6046', BARK, 9) for i in range(1, 13)]
    if royal: s.cyl(tx, y + h * .97, z, h * .017, h * .12, '6f8f4a', PLASTER, 10); y += h * .1
    top = np.array((tx, y + h, z)); m = int(n * (1.5 if near else 1))
    for i in range(m):
        a = i * 2.39996; l = h * r.uniform(.85, 1.1) * fr; t = i / max(1, m - 1); e = 1.15 - 1.5 * t; u = np.array((cos(a), 0, sin(a))); c = hexcol(('4c7a34', '5f8f3e', '6d7f3a')[i % 3])
        s.bough([top, top + (u * .3 + (0, .3 * e + .06, 0)) * l, top + (u * .62 + (0, .36 * e - .02, 0)) * l, top + (u * .86 + (0, .27 * e - .18, 0)) * l, top + (u + (0, .1 * e - .42, 0)) * l], l * .2, PALM, c * .55, np.clip(c * 1.3, 0, 1), .7, u * .4 + (0, .7, 0))
    [s.blob(tx + cos(i * 2.1) * h * .022, y + h * .975, z + sin(i * 2.1) * h * .022, h * .016, '6a4a2a', PLAIN, 1.1, 8) for i in range(5 if not royal else 0)]
def boat(s, x, z, L, W, H, col, yaw=0, y=0, sail=None, mast=0, trim=OAK, rise=1., men=0, lateen=False, mc='8a5a3a'):
    with s.push(x, y, z, yaw):
        n = 14; v = []; f = []
        for i in range(n + 1):
            t = i / n; w = W * sin(pi * (.03 + .94 * t)) ** .6; sh = H * (1 + rise * abs(2 * t - 1) ** 2.6)
            for q, yy in ((-1, sh), (-.9, H * .4), (-.4, -.3 * H), (.4, -.3 * H), (.9, H * .4), (1, sh)): v.append(((t - .5) * L, yy, q * w / 2))
        for i in range(n):
            for k in range(5): a = i * 6 + k; f.append((a, a + 1, a + 7, a + 6))
        s.add(v, f, col, WOOD, sheet=True); s.add(v, [q[::-1] for q in f], col, WOOD, sheet=True); [s.loft([v[i * 6 + q] for i in range(n + 1)], [.05 * L / 8] * (n + 1), trim, WOOD, 6) for q in (0, 5)]
        if mast:
            s.rod((0, 0, 0), (0, mast, 0), .045 * L / 8, OAK, WOOD)
            if sail and lateen: a, b = (-L * .28, mast * .35, .05), (L * .22, mast * 1.18, .05); s.rod(a, b, .035 * L / 8, OAK, WOOD); c = (L * .38, H * 1.6, W * .2); q = [a, b, c]; m = tuple(sum(p[i] for p in q) / 3 + (0, 0, W * .3)[i] for i in range(3)); s.add(q + [m], [(0, 1, 3), (1, 2, 3), (2, 0, 3)], sail, PLASTER, sheet=True, smooth=True); s.add(q + [m], [(3, 1, 0), (3, 2, 1), (3, 0, 2)], sail, PLASTER, sheet=True, smooth=True)
            elif sail: cloth(s, -L * .2, mast * .95, .06, L * .4, mast * .6, sail, 0, wave=.05, turns=.5)
        for i in range(men): man(s, -L * .32 + L * .62 * i / max(1, men - 1), H * .15, 0, 1.6, mc, yaw=pi / 2, pose='row'); s.rod((-L * .32 + L * .62 * i / max(1, men - 1), H * 1.2, .1), (-L * .36 + L * .62 * i / max(1, men - 1), -.2, W * 1.1), .025, OAK, WOOD)
def fence(s, pts, h, col=OAK, r=.05, tip=True): [s.loft([(x, 0, z), (x, h, z), (x, h + r * 3, z)], [r, r, .004], col, WOOD, 6) for x, z in pts]
def rug(s, x, z, w, d, col, trim, yaw=0, y=.02): s.box(x, y, z, w, .015, d, trim, PLASTER, yaw); s.box(x, y + .012, z, w * .9, .012, d * .86, col, PLASTER, yaw); s.box(x, y + .02, z, w * .5, .01, d * .4, trim, PLASTER, yaw)
def books(s, x, y, z, n=5, yaw=0): h = 0; [(s.box(x, y + (h := h + .055) - .055, z, .34, .05, .25, c, PLASTER, yaw + s.rng.uniform(-.3, .3))) for c in (['6b2420', '2a4a5a', '7a5a2a', '3a4a2a', '4a2a4a'] * 3)[:n]]
def statue(s, x, y, z, h, col):
    """A figure in stone: robed, its weight on one leg, hair and face cut in the same block, on a moulded plinth."""
    w = h * .4; c = hexcol(col); s.box(x, y, z, w * 1.16, w * .14, w * 1.16, c * .86, STONE); s.box(x, y + w * .14, z, w, w * .74, w, c * .95, STONE); s.box(x, y + w * .88, z, w * 1.12, w * .12, w * 1.12, c, STONE); [s.box(x + q * w * .5, y + w * .24, z, w * .01, w * .52, w * .62, c * .84, PLASTER) for q in (-1, 1)]; s.box(x, y + w * .24, z + w * .5, w * .62, w * .52, w * .01, c * .84, PLASTER)
    n0 = len(s.v); k = int(abs(x * 13 + z * 7)) % 3; m = lambda q: '%02x%02x%02x' % tuple(int(255 * min(1, e * q)) for e in c); pose = [((.3, 1.32, .3), (-.24, .92, .14)), ((.16, 1.18, .3), (-.3, 1.62, .16)), ((.3, .9, .1), (-.14, 1.2, .28))][k]
    man(s, x, y + w, z, h * .85, m(.93), m(1.), yaw=(.25, -.3, .1)[k], hair=m(.86), skirt=m(.9), sex='mf'[k == 1], hands=pose, cape=m(.88), look=(.3, -.35, .2)[k], nod=.05)
    with s.push(x, y + w, z, (.25, -.3, .1)[k], h * .85 / 1.75):
        # Folds thrown over the shoulder and falling down the front.
        for i in range(6): q = i / 5; s.loft([(-.2 + .04 * i, 1.42 - .02 * i, .02), (-.1 + .05 * i, 1.12 - .03 * i, .19), (.1 + .03 * i, .8 - .05 * i, .2), (.2 + .008 * i, .38 - .03 * i, .17)], [.012, .02, .022, .012], c * (.84 + .1 * (i % 2)), PLASTER, 5, fine=3)
        [s.box(e * .1, 0, .06, .11, .05, .26, c * .9, PLASTER) for e in (-1, 1)]
    for i in range(n0, len(s.v)):   # one block, one stone: whatever a living figure would show in colour is taken out of it
        l = float(np.dot(s.c[i], (.3, .59, .11))); s.c[i] = c * max(.42, min(1.04, .55 + .6 * l / max(.2, float(np.dot(c, (.3, .59, .11)))))); s.u[i] = (PLASTER if s.u[i][0] != SPRAY else SPRAY, s.u[i][1])
def dog(s, x, z, yaw=0., k=.75, col='8a7a6a', y=0, slim=1., curl=False, prick=False):
    """A hound on its feet: deep chest, tucked belly, a head with muzzle, eyes and folded ears, legs with hocks and paws."""
    c = hexcol(col); pale = mix(c, 'efe6d6', .5); dark = c * .6
    with s.push(x, y, z, yaw, k):
        P = lambda pts, rad, cc, n=12, f=3, code=FUR: s.loft(pts, rad, cc, code, n, fine=f)
        P([(-.5, .66, 0), (-.4, .67, 0), (-.18, .64, 0), (.08, .62, 0), (.28, .62, 0), (.42, .7, 0)], [(.05, .06), (.1 * slim, .125), (.08 * slim, .1), (.105 * slim, .16), (.115 * slim, .19), (.08 * slim, .12)], c); P([(-.1, .57, 0), (.12, .5, 0), (.34, .54, 0)], [(.05, .03), (.08 * slim, .06), (.06, .07)], pale, 10)
        P([(.34, .72, 0), (.47, .86, 0), (.55, .97, 0)], [(.085, .11), (.065, .08), (.06, .065)], c, 11); P([(.5, 1.0, 0), (.58, 1.01, 0), (.67, .99, 0), (.75, .95, 0), (.86, .93, 0), (.905, .925, 0)], [(.05, .05), (.075, .075), (.066, .066), (.042, .045), (.034, .036), (.02, .022)], c, 12); P([(.66, .935, 0), (.76, .912, 0), (.86, .905, 0)], [(.04, .02), (.03, .018), (.022, .012)], pale, 8, 2)
        s.blob(.912, .94, 0, .02, '14100e', METAL, .8, 9)
        for e in (-1, 1):
            s.blob(.672, 1.022, e * .05, .0155, '2a1a10', METAL, .9, 9); s.blob(.683, 1.027, e * .056, .0024, 'e8e2d8', PLAIN, 1, 5); s.loft([(.655, 1.04, e * .044), (.69, 1.043, e * .046)], [.009, .006], dark, FUR, 5); P([(.56, 1.05, e * .05), (.55, 1.11, e * .062), (.55, 1.165, e * .066)], [(.034, .014), (.022, .01), (.004, .003)], dark, 7) if prick else P([(.56, 1.055, e * .055), (.545, 1.035, e * .095), (.57, .955, e * .1)], [(.03, .014), (.038, .012), (.012, .006)], dark, 7)
            for a, hip in ((.3, .6), (-.4, .62)):
                if a > 0: q = [(a, hip, e * .085), (a - .02, .38, e * .09), (a + .01, .2, e * .088), (a, .05, e * .088)]; w = [(.05, .075), (.032, .036), (.02, .022), (.02, .022)]
                else: q = [(a, hip, e * .08), (a + .1, .42, e * .095), (a - .06, .25, e * .09), (a - .02, .05, e * .09)]; w = [(.055, .11), (.038, .055), (.019, .024), (.019, .021)]
                P(q, w, c, 9); s.loft([(q[-1][0] - .02, .03, q[-1][2]), (q[-1][0] + .035, .032, q[-1][2]), (q[-1][0] + .07, .02, q[-1][2])], [(.026, .026), (.032, .03), (.02, .018)], pale, FUR, 8, fine=2)
        P([(-.48, .7, 0), (-.62, .66 + .2 * curl, 0), (-.72, .5 + .5 * curl, 0), (-.74 + .16 * curl, .36 + .66 * curl, 0)], [.03, .024, .017, .006], c, 8); None if prick else s.lathe(.45, .815, 0, [(.085, 0), (.088, .012), (.084, .024)], '6a2a22', PLASTER, 14)

# ---- the scenes
@stage
def Washington(s, f):
    W = '6a4c34'; r = s.rng  # a Durham boat, seen from amidships
    for q, zz in ((1, .95), (-1, -1.1)):
        s.loft([(-7, 1.15, zz * .6), (-4.5, .75, zz * 1.05), (-1, .55, zz * 1.1), (2.4, .6, zz * 1.02), (4.6, 1.0, zz * .5), (5.6, 1.5, 0)], [(.07, .1)] * 6, '4a3424', WOOD, 8, fine=3)
        for k in range(4): s.loft([(-7, .95 - k * .2, zz * .58), (-4.5, .55 - k * .2, zz * 1.02), (-1, .35 - k * .2, zz * 1.07), (2.4, .4 - k * .2, zz * .99), (4.6, .8 - k * .2, zz * .48), (5.6, 1.3 - k * .2, 0)], [(.05, .12)] * 6, (W, '5c4130')[k % 2], WOOD, 6, fine=3)
    s.box(-1, -.08, -.05, 11, .08, 1.9, '7a5a40', WOOD)
    for i, x in enumerate((-4.6, -3.5, -2.4, -1.4, 1.5, 2.6)): s.box(x, .42, -.05, .24, .06, 1.9, W, WOOD); man(s, x, -.02, -.62, 1.72, ('2f3f5a', '6a4a34', '4a5040', '7a2f2a', '3a3a44', '5a4a3a')[i], 'd0a080', yaw=pi / 2 + r.uniform(-.2, .2), pose='row', helm=DARK, pants='8a7a62'); s.rod((x + .25, .95, -.7), (x - .7, -.5, -2.6), .026, OAK, WOOD); s.loft([(x - .7, -.5, -2.6), (x - .95, -.8, -3.1)], [(.09, .015), (.1, .012)], OAK, WOOD, 6)
    def stripes(u, v): return 'efe6d2' if u < .4 and v < .54 and min(hypot((u - .2) * 1.6 - cos(a) * .16, v - .27 - sin(a) * .16) for a in np.linspace(0, tau, 13, False)) < .026 else ('27406e' if u < .4 and v < .54 else ('a8322c', 'efe6d2')[int(v * 13) % 2])
    man(s, -1.75, 0, -.15, 1.78, '3a4a6a', 'd0a080', yaw=.5, helm=DARK, cape='4a3a30'); s.rod((-1.35, .1, -1.0), (-1.3, 2.9, -1.0), .028, OAK, WOOD); cloth(s, -1.3, 2.42, -1.0, -1.75, 1.1, stripes, 0, wave=.09, m=40, n=26)
    for i in range(60): a = r.uniform(-24, 18); z = -2.6 - 34 * r.random() ** 1.3; q = r.uniform(.5, 2.2) * (1 - z * .02); f.rock(a, -.62, z, q * 1.6, r.uniform(.12, .4), q, ('dfe8ee', 'c4d6e2', 'eef3f6')[i % 3], PLASTER, 8, .3, r.random() * 6, rows=2)
    for i, (x, z) in enumerate(((-8, -13), (-15, -20), (3.5, -19), (-4, -27), (9, -30))): boat(f, x, z, 9, 2, .8, '5a4230', y=-.55, yaw=.12 * i, men=5, mc=('2f3f5a', '6a4a34')[i % 2]); [man(f, x + q, -.2, z - .2, 1.7, '3a4460', 'c09070', helm=DARK) for q in (-1, .4)]
    for i in range(46): x = -44 + i * 1.95; tree(f, x + r.uniform(-1, 1), .8, -44 - r.random() * 9, r.uniform(6, 11), None, '3a322e', 11, .32, bare=True)
    house(f, -12, -46, 5, 2.6, 4, 'b9ada0', 2, y=1, rc='e2e8ee'); f.rod((-10.6, 3, -46), (-10.6, 5.2, -46), .3, '7a6a60', STONE)
@stage
def Charlemagne(s, f):
    A = ('efe6d6', '4a4a52'); W = 'cbbfa8'; R = 9.6  # Aachen: the octagon and its striped arches
    for i in range(8):
        a = tau * (i + .5) / 8; x, z = sin(a) * R, cos(a) * R - 6.2
        if z > 2.2: continue
        yw = a; L = 2 * R * sin(pi / 8) * 1.08; s.box(x + cos(a) * L / 2 * 1.0, 0, z - sin(a) * L / 2, 1.5, 15, 1.5, W, STONE, yaw=a + pi / 8); s.box(x - cos(a) * L / 2, 0, z + sin(a) * L / 2, 1.5, 15, 1.5, W, STONE, yaw=a - pi / 8)
        arcwall(s, x, 0, z, L, 5.6, 1.1, 2.3, 2.7, W, yw, code=STONE); voussoirs(s, x, 2.7, z, 2.3, .62, 1.25, A, yw, 17, legs=0)
        s.box(x, 5.6, z, L, .35, 1.6, MARBLE, PLASTER, yaw=yw); arcwall(s, x, 5.95, z, L, 7.4, 1.1, 2.3, 4.2, W, yw, code=STONE); voussoirs(s, x, 10.15, z, 2.3, .6, 1.25, A, yw, 17)
        for q in (-.78, .78): column(s, x + cos(a) * q, 5.95, z - sin(a) * q, .17, 3.4, ('5a3a3a', '3f5a50', '6a5a5a')[i % 3], 16, 'e9dfc8')
        s.box(x, 9.35, z, 4.5, .22, .4, MARBLE, PLASTER, yaw=yw); [column(s, x + cos(a) * q, 9.55, z - sin(a) * q, .12, 2.0, '5a3a3a', 12, 'e9dfc8') for q in (-.78, .78)]
        for k in range(15): q = -2.1 + k * .3; s.rod((x + cos(a) * q, 5.95, z - sin(a) * q), (x + cos(a) * q, 7.0, z - sin(a) * q), .02, BRONZE, METAL, n=4)
        s.rod((x - cos(a) * 2.2, 7.0, z + sin(a) * 2.2), (x + cos(a) * 2.2, 7.0, z - sin(a) * 2.2), .035, BRONZE, METAL)
        f.box(x * 1.62, 0, (z + 6.2) * 1.62 - 6.2, 12, 15, .4, '8a7c68', STONE, yaw=yw); [f.box(x * 1.6 + cos(a) * q, 7.2, (z + 6.2) * 1.6 - 6.2 - sin(a) * q, 1.1, 3.4, .3, 'ffe6b0', GLOW, yaw=yw) for q in (-2, 2)]
    for k in range(6): s.box(-4.3, k * .2, -9.2, 3.0 - k * .18, .2, 3.4 - k * .42, MARBLE, PLASTER)
    s.box(-4.3, 1.2, -9.9, 1.3, .9, 1.0, 'ddd2bd', PLASTER); s.box(-4.3, 1.2, -10.35, 1.3, 2.4, .14, 'ddd2bd', PLASTER); s.lathe(-4.3, 3.6, -10.35, [(.65, 0), (.5, .4), (.001, .62)], 'ddd2bd', PLASTER, 20, sz=.11); [s.box(-4.3 + q * .62, 1.2, -9.8, .12, 1.45, 1.1, 'ddd2bd', PLASTER) for q in (-1, 1)]
    hang(s, -2.2, 4.4, -6.5, 9, 1.7, GOLD, n=24); [s.box(-2.2 + cos(a) * 1.7, 4.3, -6.5 + sin(a) * 1.7, .3, .55, .3, GOLD, METAL, yaw=-a, top=.6) for a in np.linspace(0, tau, 8, False)]
    for x, z in ((-2.7, -2.8), (2.6, -3.2), (-6.8, -5.2)): s.lathe(x, 0, z, [(.22, 0), (.05, .12), (.04, 1.3), (.09, 1.35), (.05, 1.42)], GOLD, METAL, 12); candle(s, x, 1.42, z, .4, .035)
    [man(s, x, 0, z, 1.75, c, 'c99a78', yaw=y, cape=cc) for x, z, c, cc, y in ((-7.2, -7.4, '7a2f2a', 'e6dcc6', .7), (-6.4, -8.4, '3a4a34', '2a2f4a', .5), (3.8, -8.6, 'e6dcc6', '8a2a2a', -.5))]
@stage
def Saladin(s, f):
    L = 'd8bd8e'; r = s.rng  # the Noble Sanctuary from the Mount of Olives, tents of the besiegers near
    cx, cz = -8.5, -40; f.box(cx, -1, cz, 26, 3.4, 18, 'd9c6a0', STONE)
    f.lathe(cx, 2.4, cz, [(5.6, 0), (5.6, 4.0)], '2f7fa0', PLASTER, 8, smooth=False); f.lathe(cx, 2.4, cz, [(5.7, 0), (5.7, 1.5)], 'e8dfcc', PLASTER, 8, smooth=False); f.lathe(cx, 6.2, cz, [(5.75, 0), (5.75, .5)], 'e6c36a', PLASTER, 8, smooth=False)
    for i in range(8):
        a = tau * (i + .5) / 8
        for q in np.linspace(-1.55, 1.55, 5): x, z = cx + sin(a) * 5.24 + cos(a) * q, cz + cos(a) * 5.24 - sin(a) * q; f.box(x, 4.0, z, .46, 1.5, .14, '174a6a', PLASTER, yaw=a); f.lathe(x, 5.5, z, [(.23, 0), (.001, .25)], '174a6a', PLASTER, 8)
    f.cyl(cx, 6.7, cz, 2.9, 2.2, '3a8fb0', PLASTER, 32); f.cyl(cx, 8.7, cz, 3.0, .25, GOLD, METAL, 32); onion(f, cx, 8.9, cz, 2.95, 3.6, 'e8b040', GOLD, METAL, .1, 32, 16)
    for q in range(-3, 4): voussoirs(f, cx + q * 1.9 + 8, 2.4 + 1.2, cz + 8.4, .75, .22, .4, ('e6d8b8', 'c9b48a'), n=9, legs=1.2)
    for i in range(9): x = -32 + i * 7.6; wall(f, x, -30 + .3 * i % 2, 7.6, 3.4, 1, 'c9ac7c', y=-1.5); tower(f, x, -29.8, 2.6, 5.0, 'd2b686', y=-1.5)
    for i in range(70): x = r.uniform(-34, 30); z = -44 - r.random() * 26; w = r.uniform(1.6, 3); h = r.uniform(1.6, 3.6) + (-z - 44) * .06; f.box(x, .4, z, w, h, w, mix('d8bd8e', 'b99668', r.random()), PLASTER); r.random() < .35 and f.dome(x, .4 + h, z, w * .4, w * .36, 'e2cfa6', PLASTER, 12, 5); f.box(x + w * .2, .4 + h * .5, z + w / 2, w * .16, h * .22, .05, DARK)
    for x, z, h in ((4, -48, 9), (-22, -52, 10), (14, -55, 8)): minaret(f, x, z, h, .55, 'e2cfa6', 1, 'c9ac7c')
    for x, z, w, h in ((-7.4, -9, 3.6, 3.2), (-9.6, -13, 4.4, 4), (5.4, -12, 4.2, 3.8), (-13.5, -18, 4, 3.6), (9.5, -17, 4, 3.6)): tent(s, x, z, w, h, 'e6cf98', 'c8962c', y=-.3, fl='e2b12a')
    for x, z, h, y in ((-4.6, -5.4, 3.5, .2), (-6.0, -7.6, 3.8, .1), (3.1, -5.2, 3.6, -.1), (-7, -9.5, 4, 0)): flag(s, x, 0, z, h, 1.25, .8, lambda u, v: '7a1f22' if hypot((u - .45) * 1.5, v - .5) < .16 or abs(v - .5) > .44 else 'e6b52e', y, fork=.35)
    man(s, -3.5, 0, -5.4, 1.75, '8a6a2a', yaw=.4, helm='b8b8b8', spear=2.6, shield=.32, shcol='8a5a2a'); man(s, 4.2, 0, -7.6, 1.75, '2a4a3a', yaw=-.3, helm='c9a24a', spear=2.6); [s.box(x, 0, z, 1.1, .5, .8, L, STONE, yaw=y) for x, z, y in ((-1.7, -2.0, .3), (2.4, -2.6, -.4), (-2.6, -2.3, 1))]
@stage
def Suleyman(s, f):
    I = ('f2f0ea', '1f5fa8', '1f8a8a', 'b5342c'); M = 'e9e4d8'  # a kiosk of Topkapi over the Golden Horn
    tile = lambda x, y, z, w, h, n, m: [s.box(x - w / 2 + w * (i + .5) / n, y + h * (j + .5) / m - h / m * .48, z, w / n * .94, h / m * .94, .03, I[(i * 2 + j * 3 + (i * j) % 3) % 4 if (i + j) % 2 else 0], PLASTER) for i in range(n) for j in range(m)]
    for x in (-6.2, -2.6, 3.4): column(s, x, 0, -3.4, .17, 3.1, 'd6d2c6' if x > -4 else '5a7a6a', 24, 'e2c060')
    for x0, x1 in ((-9.8, -6.2), (-6.2, -2.6), (-2.6, 3.4)): r = (x1 - x0) / 2 - .22; voussoirs(s, (x0 + x1) / 2, 3.1, -3.4, r, .34, .4, ('f0ebdd', '8c3a34'), n=17 if r < 2 else 25, point=.12)
    tile(-7.9, 0, -3.62, 3.2, 1.0, 14, 5)
    for i in range(34): x = -6 + i * .28; s.lathe(x, 0, -3.5, [(.05, 0), (.035, .06), (.075, .22), (.035, .5), (.05, .62)], M, PLASTER, 8) if -6 < x < 3.2 else None
    s.box(-1.4, .62, -3.5, 9.4, .1, .24, M, PLASTER); s.box(-1.4, 0, -3.5, 9.4, .06, .3, M, PLASTER)
    s.box(-4.6, 0, -2.6, 2.6, .36, 1.0, '7a1f2a', PLASTER); [s.blob(x, .52, -2.75, .3, c, PLASTER, .6, 14) for x, c in ((-5.5, 'd8aa48'), (-4.8, '1f6a7a'), (-4.0, 'a82a30'))]; rug(s, -.6, -.6, 4.6, 2.6, '8a1f2a', 'd8aa48'); s.lathe(-3.0, 0, -1.9, [(.2, 0), (.04, .1), (.04, .5), (.34, .56), (.34, .6)], 'c9963a', METAL, 16); s.lathe(-3.0, .6, -1.9, [(.05, 0), (.09, .1), (.03, .2), (.05, .28)], '1f5fa8', PLASTER, 12); [s.lathe(-3 + dx, .86, -1.9, [(.012, 0), (.012, .14), (.035, .2), (.004, .28)], c, PLASTER, 6) for dx, c in ((0, 'c0202c'), (.05, 'e0a030'), (-.04, 'c0202c'))]
    hang(s, -4.4, 2.7, -3.0, 1.4, .3, n=8); hang(s, .6, 3.0, -3.1, 1.4, .3, n=8)
    def mosque(x, z, k, y=0, mins=4):  # cascading half domes, as Sinan drew them
        with f.push(x, y, z, .25, k):
            f.box(0, 0, 0, 12, 3.6, 12, 'cfc8ba', STONE); f.box(0, 3.6, 0, 8.4, 1.8, 8.4, 'cfc8ba', STONE); f.cyl(0, 5.4, 0, 3.7, 1, 'cfc8ba', PLASTER, 24); f.dome(0, 6.4, 0, 3.7, 2.7, '6d7d88', METAL, 28, 8); f.rod((0, 9, 0), (0, 10, 0), .07, GOLD, METAL)
            for a in range(4): q = a * pi / 2; f.dome(sin(q) * 4, 4.2, cos(q) * 4, 2.9, 2.0, '6d7d88', METAL, 20, 6); [f.dome(sin(q + e) * 6.0, 3.4, cos(q + e) * 6.0, 1.1, .9, '6d7d88', METAL, 14, 5) for e in (-.45, .45, .785)]; [f.box(sin(q) * 6.02 + cos(q) * e, .8, cos(q) * 6.02 - sin(q) * e, .5, 1.6, .1, 'ffcf80', GLOW, yaw=q) for e in (-3.6, -1.8, 0, 1.8, 3.6)]
            [minaret(f, dx * 6.6, dz * 6.6, 14, .38, 'd8d1c2') for dx, dz in ((-1, 1), (1, 1), (-1, -1), (1, -1))[:mins]]
    mosque(-11, -56, 1.05, 2.2); mosque(8, -66, .75, 2.5, 2); mosque(-31, -70, .7, 2.5, 2); r = f.rng
    for i in range(150): x = r.uniform(-48, 34); z = -46 - r.random() * 26; w = r.uniform(1.2, 2.4); h = r.uniform(1, 2.2); y = max(0, (-z - 46) * .09) - .1; f.box(x, y, z, w, h, w, mix('b99a80', 'd8c8b0', r.random()), PLASTER); f.hip(x, y + h, z, w, .6, w, '8a4a3a', TILE); r.random() < .5 and f.box(x, y + h * .4, z + w / 2, .26, .36, .05, 'ffb860', GLOW)
    for i in range(16): x = r.uniform(-44, 30); f.tree(x, r.uniform(0, 2), -46 - r.random() * 20, r.uniform(3, 5), 'cypress', '1f2f2a')
    for x, z, y in ((-13, -30, .3), (9, -34, -.2), (-24, -34, .1), (0, -41, 0)): boat(f, x, z, 7, 1.3, .5, '4a2f22', y=-1.55, yaw=y, sail='e6d8bc', mast=5, lateen=True)
@stage
def Akbar(s, f):
    R = 'a8482f'; R2 = 'c0603f'; L = '8a3a26'; r = f.rng  # Fatehpur Sikri
    def chhatri(g, x, y, z, w, h, dome=R): [g.box(x + a * w * .4, y, z + b * w * .4, w * .1, h, w * .1, R2, PLASTER) for a in (-1, 1) for b in (-1, 1)]; g.box(x, y + h, z, w * 1.25, w * .08, w * 1.25, R, PLASTER); g.dome(x, y + h + w * .08, z, w * .46, w * .44, dome, PLASTER, 16, 7, .01, .12); g.rod((x, y + h + w * .5, z), (x, y + h + w * .75, z), w * .025, GOLD, METAL)
    with f.push(-7.5, 0, -25, .28):  # Panch Mahal, five storeys of pillars
        for k, (n, m) in enumerate(((9, 6), (7, 5), (5, 4), (3, 3))):
            y = k * 2.05; f.box(0, y, 0, n * 1.25 + .5, .22, m * 1.25 + .5, R, PLASTER); f.box(0, y + 1.86, 0, n * 1.25 + .9, .12, m * 1.25 + .9, L, PLASTER)
            for i in range(n):
                for j in range(m):
                    if i in (0, n - 1) or j in (0, m - 1): X, Z = (i - (n - 1) / 2) * 1.25, (j - (m - 1) / 2) * 1.25; f.lathe(X, y + .2, Z, [(.17, 0), (.12, .2), (.11, 1.3), (.22, 1.62)], R2, PLASTER, 8); f.box(X, y + 1.62, Z, .5, .1, .16, R2, PLASTER); f.box(X, y + 1.62, Z, .16, .1, .5, R2, PLASTER)
            if k < 3: [f.box((i - n) * .6 + .3, y + 2.0, m * .62 + .2, .5, .42, .05, L, PLASTER) for i in range(2 * n)]
        chhatri(f, 0, 8.2, 0, 2.2, 1.5)
    with f.push(17, 0, -46, -.3):  # Buland Darwaza
        f.box(0, 0, 0, 17, 2.4, 9, R, STONE); arcwall(f, 0, 2.4, 0, 9, 13, 3, 2.6, 7, R2, point=.25, soffit=L); f.box(0, 2.4, -1.4, 6, 11, .3, L, PLASTER); voussoirs(f, 0, 9.4, 1.55, 2.6, .3, .1, ('efe2c8',), n=20, point=.25, legs=7); [f.box(q * 6, 2.4, -.4, 3.4, 10.4, 2.4, R2, PLASTER) for q in (-1, 1)]; [f.box(q * 6, 3.2 + 3.1 * k, .82, 1.6, 2.2, .1, L, PLASTER) for q in (-1, 1) for k in range(3)]; [chhatri(f, x, 15.4, 0, 1.1, 1.0, 'efe2c8') for x in np.linspace(-3.8, 3.8, 7)]; f.stairs(0, 0, 7, 15, 9, 2.4, 9, R, PLASTER, .0)
    for x in np.linspace(-34, 34, 24): column(f, x, 0, -52, .3, 4, R2, 8);
    f.box(0, 4, -52, 72, 1.1, 3, R, STONE); [chhatri(f, x, 5.1, -52, 1.8, 1.4) for x in np.linspace(-32, 32, 9)]; f.box(0, 0, -54, 72, 4.2, .4, L, STONE)
    s.box(-4.4, 0, -9.6, 11, .24, 7.4, R2, PLASTER); s.box(-4.4, .1, -9.6, 10.2, .16, 6.6, '3a7a80', WATER); s.box(-4.4, .1, -9.6, 3, .42, 3, R, PLASTER); [s.box(-4.4 + dx * 3.3, .22, -9.6 + dz * 2.3, 3.8 if dx else .7, .2, .7 if dx else 2.2, R2, PLASTER) for dx, dz in ((1, 0), (-1, 0), (0, 1), (0, -1))]; chhatri(s, -4.4, .5, -9.6, 2.0, 1.9)
    rug(s, 0, -.3, 4, 2.6, '7a1f2a', 'd8a24a'); s.box(1.9, 0, -1.6, 1.2, .5, 1.0, 'c9963a', PLASTER); s.blob(1.9, .62, -1.6, .5, 'a82a30', PLASTER, .35, 16)
    for q, z in ((-2.6, -3.0), (3.2, -3.4)): s.rod((q, 0, z), (q, 3.4, z), .03, GOLD, METAL); s.lathe(q, 3.0, z, [(.85, 0), (.8, .06), (.02, .5)], 'b5232c', PLASTER, 20); s.lathe(q, 2.8, z, [(.86, 0), (.85, .2)], GOLD, PLASTER, 20); [s.blob(q + cos(a) * .85, 2.78, z + sin(a) * .85, .04, GOLD, METAL, n=6) for a in np.linspace(0, tau, 20, False)]
    [man(s, x, 0, z, 1.7, c, yaw=y, helm=h) for x, z, c, h, y in ((-3.4, -4.4, 'e6d8b8', 'c0402a', .5), (4.2, -5, '3a6a4a', 'e6b040', -.5), (-6.4, -5.2, 'c98a2c', 'efe2c8', .6))]
@stage
def Nobunaga(s, f):
    W = 'ece4d4'; T = '2f343c'; r = f.rng  # Azuchi, the keep that announced him
    with f.push(-6.4, -1.6, -31, .35):
        for k in range(6): f.box(0, -.5 + k * 1.05, 0, 13 - k * .75, 1.05, 11 - k * .7, mix('6d6a66', '8a857c', (k % 2) * .5), ROCK, top=.965)
        y = 5.8; w, d = 8.4, 7.2
        for k in range(5):
            h = 2.0 - k * .12; c = (DARK, W, DARK, 'a82a22', 'd9a441')[k]; f.box(0, y, 0, w, h, d, c, PLASTER if k != 4 else METAL)
            for i in range(int(w / 1.1)): x = -w / 2 + (i + .7) * w / (int(w / 1.1) + .4); f.box(x, y + h * .3, d / 2, .34, h * .42, .06, 'ffb050' if (i + k) % 3 == 0 else '181412', GLOW if (i + k) % 3 == 0 else PLAIN)
            f.box(0, y + h * .92, 0, w * 1.02, .1, d * 1.02, '7a2a20', WOOD); f.hip(0, y + h, 0, w * 1.12, 1.15, d * 1.12, T, TILE, sweep=.55, over=.16, ridge=.3); k in (0, 2) and f.gable(0, y + h + .1, d * .5, w * .42, 1.25, d * .35, T, TILE); f.box(0, y + h + .2, 0, w * .7, 1.0, d * .7, c, PLASTER); y += h + .85; w *= .8; d *= .8
        for q in (-1, 1): f.loft([(q * 1.5, y - .1, 0), (q * 1.7, y + .35, 0), (q * 1.45, y + .75, 0)], [.14, .12, .02], GOLD, METAL, 8, fine=2)
    for x, z, w in ((-20, -22, 9), (4, -31, 10), (-26, -34, 12)): f.box(x, -.4, z, w, 2.6, 2, '77726a', ROCK, top=.94); f.box(x, 2.2, z, w, 1.6, 1.6, W, PLASTER); f.hip(x, 3.8, z, w, 1, 2, T, TILE, sweep=.4)
    crest = lambda u, v: DARK if any(hypot((u - .5) * .55 - cos(a) * .1, (v - q) * 2.6 - sin(a) * .1) < .085 for q in (.14, .4) for a in np.linspace(.3, tau + .3, 5, False)) else 'e0b030'
    for i, (x, z) in enumerate(((-4.6, -4.4), (-6.0, -6.0), (-7.6, -7.8), (-10, -10), (2.6, -4.4), (3.9, -6.4), (5.6, -8.6), (-13, -13))): nobori(s, x, 0, z, 4.4, .62, crest if i % 3 else (lambda u, v: 'b52a24' if v < .86 else DARK), .3 if x < 0 else -.2)
    for i in range(13):  # ashigaru behind the palisade of Nagashino
        x = -9.4 + i * 1.5
        if abs(x) < 1.6: continue
        z = -7.4 - abs(x) * .28; man(s, x, 0, z, 1.65, '3a2f34', 'b98a66', yaw=.1, helm=DARK, pants='2a2a34', spear=0 if i % 2 else 3.6); s.lathe(x, 1.62, z, [(.3, 0), (.001, .16)], '1a1718', METAL, 12)
    for i in range(26): x = -10 + i * .78; z = -5.8 - abs(x) * .25; abs(x) > 1.4 and s.rod((x, 0, z), (x, 1.5, z), .045, '4a3828', WOOD, .03)
    [s.rod((a, y, -5.8 - abs(a) * .25), (b, y, -5.8 - abs(b) * .25), .035, '4a3828', WOOD) for y in (.6, 1.15) for a, b in ((-10, -1.5), (1.5, 9.5))]
    s.box(-2.1, 0, -1.7, .5, .45, .4, DARK, WOOD); s.box(-2.1, .45, -1.7, .62, .06, .5, 'a82a22', WOOD); s.dome(-2.1, .51, -1.7, .17, .2, '2a2c34', METAL, 16, 6); s.loft([(-2.28, .6, -1.6), (-2.4, .85, -1.55), (-2.3, 1.05, -1.55)], [.03, .025, .004], GOLD, METAL, 6); s.loft([(-1.92, .6, -1.6), (-1.8, .85, -1.55), (-1.9, 1.05, -1.55)], [.03, .025, .004], GOLD, METAL, 6)
@stage
def Bolivar(s, f):
    r = s.rng; col3 = lambda u, v: 'e8b92c' if v < .5 else ('2446a0' if v < .75 else 'b5232c')  # over the Páramo de Pisba
    for x, z, w, h in ((-3.4, -4.6, 3, 1.7), (3.6, -4, 2.6, 1.3), (-7, -8, 5, 3.4), (6.8, -8.5, 5, 2.8), (-1.6, -2.9, 1, .5), (2.2, -2.2, .8, .35)): crag(s, x, -.3, z, w, h, w * .7, mix('55565c', '77756f', r.random()), yaw=r.random() * 6)
    for x, z, w, h, d in ((-19, -50, 44, 19, 26), (-1, -64, 44, 17, 24), (18, -56, 46, 18, 26), (36, -66, 46, 22, 26), (-40, -62, 50, 22, 26)):
        def ridge(x=x, z=z, w=w, h=h, d=d):
            n = 44; R = 22; v = []; c = []; g = f.rng; ph = [g.random() * 6 for _ in range(6)]
            for j in range(R + 1):
                t = j / R
                for i in range(n): a = tau * i / n; q = (1 - t) ** 1.12 * (1 + .26 * sin(3 * a + ph[0]) + .2 * sin(7 * a + ph[1] + t * 4) + .1 * sin(15 * a + ph[3] + t * 7) + .1 * g.uniform(-1, 1)); hh = h * t ** .92 * (1 + .05 * g.uniform(-1, 1)); v.append((x + sin(a) * w * .5 * q, hh - 2, z + cos(a) * d * .5 * q)); sn = min(1, max(0, (hh / h - .42 + .16 * sin(5 * a + ph[2])) * 6)); c.append(mix('4c5058', 'eef3fa', sn))
            f.add(v, [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(R) for i in range(n)], None, ROCK, smooth=False, cols=c)
        ridge()
    flag(s, -2.1, 0, -2.6, 4.3, 2.4, 1.5, col3, .15, wave=.13, m=22, n=12)
    for i in range(34):  # the army of the Andes strung out along the trail
        t = i / 33; x = -5 - 9 * sin(t * 5.2) * (1 - t * .4) - t * 3; z = -7.5 - t * 30; y = t * t * 6.5; man(s if i < 12 else f, x, y - .1, z, 1.7, ('2a3a5a', '7a2f28', '8a7a5a', '3a4a3a')[i % 4], 'a87a58', yaw=.6 + pi * (i % 5 == 0), helm=DARK if i % 3 else None, pants='8a8070', spear=2.0 if i % 2 else 0, cape='6a5040' if i % 3 == 0 else None); i % 9 == 4 and flag(s if i < 12 else f, x + .5, y, z, 3.4, 1.4, .9, col3, .2)
    s.rod((4.6, 0, -5.4), (4.7, 2.7, -5.4), .06, '5a4a3a', WOOD); s.rod((4.05, 2.0, -5.4), (5.3, 2.05, -5.4), .05, '5a4a3a', WOOD); [crag(s, 4.65 + q * .3, 0, -5.4 + .2 * q, .6, .4, .5, '6a6a6a') for q in (-1, 0, 1)]
    for i in range(40): x = r.uniform(-12, 12); z = -2.5 - r.random() * 12; abs(x) > 1.3 and [s.loft([(x, 0, z), (x + cos(a) * .12, .3, z + sin(a) * .12), (x + cos(a) * .34, .42, z + sin(a) * .34)], [(.03, .008), (.035, .008), (.004, .003)], ('8a8f5a', '6f7a4a')[i % 2], LEAF, 4) for a in np.linspace(0, tau, 9, False)]
    for i in range(9): x = -9 + i * 2.3; z = -9 - (i * 7 % 5); s.cyl(x, 0, z, .14, 1.1, '5a4a38', WOOD, 8); [s.loft([(x, 1.1, z), (x + cos(a) * .3, 1.5, z + sin(a) * .3), (x + cos(a) * .55, 1.35, z + sin(a) * .55)], [(.05, .01), (.07, .012), (.006, .004)], '9aa88a', LEAF, 5) for a in np.linspace(0, tau, 14, False)]
@stage
def Catherine(s, f):
    W = 'eef0ee'; G = 'e0b850'; M = '1f7a5e'  # the Winter Palace
    for i in range(5):
        x = -9.6 + i * 4.1; column(s, x + 2.05, .5, -7.4, .3, 5.4, M, 28, G); s.box(x + 2.05, 0, -7.4, 1.05, .5, 1.05, W, PLASTER); s.box(x + 2.05, .06, -6.86, .8, .38, .03, G, METAL)
        for e in (-1, 1): s.box(x + e * 1.35, 0, -8, .5, 6.4, .5, W, PLASTER)
        s.box(x, 0, -8, 2.3, .6, .4, W, PLASTER); voussoirs(s, x, 4.3, -7.8, 1.12, .16, .3, (G,), n=14, legs=3.7); [s.box(x + q * .55, .6, -8, .05, 4.8, .06, W, WOOD) for q in (-1, 0, 1)]; [s.box(x, .6 + k * .72, -8, 2.2, .05, .06, W, WOOD) for k in range(7)]
        s.loft([(x - .5, 5.9, -7.72), (x - .2, 6.15, -7.68), (x, 5.95, -7.66), (x + .2, 6.15, -7.68), (x + .5, 5.9, -7.72)], [.06, .07, .09, .07, .06], G, METAL, 8, fine=3)
        for e in (-1, 1): cloth(s, x + e * 1.2, 5.5, -7.6, -e * .62, 5.0, 'a8283a', 0, wave=.2, turns=2, m=12)
    s.box(-1.4, 6.4, -8, 24, .4, 1.2, W, PLASTER); s.box(-1.4, 6.5, -7.36, 24, .14, .1, G, METAL); [s.box(-13 + i * .5, 6.75, -7.5, .24, .18, .3, G, METAL) for i in range(47)]; s.box(-1.4, 7, -8, 24, 2, 1.4, W, PLASTER)
    def chandelier(x, y, z, k):
        s.rod((x, y, z), (x, y + 3, z), .02 * k, G, METAL)
        for R, yy, n in ((1.0, 0, 18), (.7, .42, 12), (.36, .8, 7)):
            s.loft([(x + cos(a) * R * k, y + yy * k, z + sin(a) * R * k) for a in np.linspace(0, tau, 25)], [.03 * k] * 25, G, METAL, 6)
            for i in range(n): a = tau * i / n; X, Z = x + cos(a) * R * k, z + sin(a) * R * k; candle(s, X, y + yy * k, Z, .13 * k, .014 * k); [s.dot(X, y + yy * k - .07 * k * j, Z, .022 * k, 'f4faff', GLOW if (i + j) % 3 == 0 else GLASS) for j in range(1, 5)]
            for i in range(n): a = tau * i / n; [s.dot(x + cos(a) * R * k * (1 - t), y + yy * k + t * .5 * k, z + sin(a) * R * k * (1 - t), .016 * k, 'eef6ff', PLASTER) for t in (.25, .5, .75)]
    chandelier(-3.6, 3.75, -4.2, 1.); chandelier(4.4, 4.1, -5.4, .8)
    s.box(-6.6, 0, -5.4, 3.0, .18, 2.0, 'a02434', PLASTER); s.box(-6.6, .18, -5.6, 2.4, .18, 1.4, 'a02434', PLASTER); s.box(-6.6, .36, -5.7, .95, .5, .8, 'a02434', PLASTER); s.box(-6.6, .86, -6.1, .95, 1.3, .1, 'a02434', PLASTER); [s.lathe(-6.6 + e * .5, .36, -6.1 + d, [(.05, 0), (.045, h), (.08, h + .06), (.001, h + .16)], G, METAL, 10) for e in (-1, 1) for d, h in ((0, 1.85), (.75, .75))]; s.loft([(-7.1, 2.16, -6.1), (-6.85, 2.45, -6.1), (-6.6, 2.62, -6.1), (-6.35, 2.45, -6.1), (-6.1, 2.16, -6.1)], [.06, .05, .09, .05, .06], G, METAL, 8, fine=3)
    for x, z in ((2.7, -2.7), (-2.6, -2.6)): s.lathe(x, 0, z, [(.26, 0), (.1, .1), (.06, .5), (.1, .9), (.05, 1.3), (.2, 1.36)], G, METAL, 16); [candle(s, x + cos(a) * .2, 1.4 + .16 * (i % 2), z + sin(a) * .2, .2) for i, a in enumerate(np.linspace(0, tau, 7, False))]
    r = f.rng  # outside: the frozen Neva and the Peter and Paul spire
    f.box(-10, 0, -60, 40, 4, 6, 'c9b8a0', STONE); f.box(-8, 4, -60, 5, 6, 5, 'e2c878', PLASTER); f.lathe(-8, 10, -60, [(2, 0), (1.2, 2.6), (.5, 3.4), (.02, 14)], G, METAL, 12); [house(f, x, -58, 6, r.uniform(4, 6), 5, ('d8c890', 'c89a80', 'a8b8b0')[i % 3], 2, win=(5, 2), rc='dfe6ee', wc='ffc070', code=PLASTER) for i, x in enumerate(np.linspace(-34, 30, 11))]
@stage
def Boudicca(s, f):
    r = s.rng; C = 'b9ab98'; burnt = '2a201c'  # Camulodunum burns; the temple of Claudius last
    with f.push(-8.5, .6, -30, .4):
        for k in range(4): f.box(0, k * .35, 0, 13 - k * .6, .35, 18 - k * .6, C, STONE)
        for i in range(6): column(f, -5 + i * 2, 1.4, 7.8, .48, (7.4, 7.4, 7.4, 4.4, 7.4, 2.4)[i], C, 16, flutes=12)
        for i in range(6): column(f, -5, 1.4, 5.6 - i * 2.4, .48, 7.4 if i != 3 else 3, C, 16, flutes=12); column(f, 5, 1.4, 5.6 - i * 2.4, .48, 7.4, C, 16)
        f.box(-2.6, 8.8, 7.8, 7, .9, 1.6, C, STONE); f.box(0, 1.4, -1, 8, 7, 13, '8a7464', STONE); f.sheet([(-6.2, 9.7, 8), (2.4, 9.7, 8), (0, 12.3, 8)], [(0, 1, 2)], '9a8a78', STONE, (0, 0, 1)); [f.rod((-5.6, 9.7, 7 - k * 2), (0, 12.6, 7 - k * 2), .16, burnt, WOOD) for k in range(7)]; [f.rod((0, 12.6, 7 - k * 2), (5.6, 9.7 - (k % 3) * 1.2, 7 - k * 2), .16, burnt, WOOD) for k in range(7)]
    for i in range(16):
        x = r.uniform(-34, 26); z = -17 - r.random() * 26; w = r.uniform(3, 5); h = r.uniform(2.2, 3.4)
        if abs(x + 8) < 9 and z < -20: continue
        f.box(x, 0, z, w, h, w * .8, '6a5444', PLASTER); [f.rod((x - w / 2 + w * k / 4, h, z), (x, h + 1.9, z), .09, burnt, WOOD) for k in range(5)]; [f.box(x + e * w * .25, h * .3, z + w * .41, .7, 1.1, .05, 'ff7a20', GLOW) for e in (-1, 1)]
    def chariot(x, z, yaw):
        with s.push(x, 0, z, yaw): [wheel(s, 0, .5, e * .72, .5, '5a3a24', 10, 0, .045) for e in (-1, 1)]; s.rod((0, .5, -.75), (0, .5, .75), .05, IRON, METAL); s.box(0, .55, 0, 1.2, .07, 1.1, '7a5434', WOOD); [s.loft([(-.5, .6, e * .55), (-.2, 1.15, e * .56), (.3, 1.15, e * .56), (.55, .6, e * .55)], [.035] * 4, '7a5434', WOOD, 6, fine=4) for e in (-1, 1)]; [s.box(0, .66, e * .55, .7, .34, .03, ('8a2a24', '2a4a6a')[e > 0], PLASTER) for e in (-1, 1)]; s.loft([(.5, .56, 0), (1.6, .75, 0), (2.9, 1.0, 0)], [.05] * 3, '5a3a24', WOOD, 6, fine=2); s.rod((2.8, 1.02, -.6), (2.8, 1.02, .6), .045, '5a3a24', WOOD); [s.rod((-.3, .6, e * .4), (-.5, 2.5, e * .5), .015, OAK, WOOD) for e in (-1, 1)]
    chariot(-3.3, -3.9, .35); chariot(-9, -10.5, .15); wo = lambda u, v: '2a5f9c' if abs(hypot((u - .5) * 1.4, v - .5) - .22) < .05 else '7a2a20'; flag(s, -2.2, 0, -5.6, 3.9, 1.5, 1.0, wo, .3, fork=.3, tip='b0793a'); flag(s, 4.6, 0, -7, 4.2, 1.5, 1.0, wo, -.2, fork=.3, tip='b0793a')
    for i in range(22): x = -11 + i * 1.02 + r.uniform(-.3, .3); z = -7.5 - r.random() * 5; abs(x - .2) > 1.3 and man(s, x, 0, z, r.uniform(1.6, 1.85), ('5a6a34', '7a3a26', '3a4a5a', '8a6a3a')[i % 4], 'c8987a', yaw=pi * .9 + r.uniform(-.5, .9), spear=2.4 if i % 3 else 0, shield=.36 if i % 2 else None, shcol=('8a2a24', '2a4a6a', 'b98a3a')[i % 3], pants='6a5a44', cape='4a3a2a' if i % 4 == 0 else None)
    for i in range(8): x = (-1.9, 1.9, -2.8, 2.9, -4.4, 3.8, 1.2, -1.2)[i]; z = -1.9 - i * .23; s.box(x, 0, z, r.uniform(.4, .9), r.uniform(.2, .5), .5, C, STONE, yaw=r.random() * 3)
    s.cyl(2.7, 0, -3.3, .38, 1.5, C, PLASTER, 16, top=.36); s.loft([(3.4, .36, -2.7), (5.6, .36, -3.7)], [.36, .34], C, PLASTER, 16)
@stage
def Sejong(s, f):
    R = '8f2a22'; Gn = '2f7a62'; r = s.rng  # Geunjeongjeon, the sun, moon and five peaks behind the throne
    n, m = 96, 44; X0, X1, Y0, Y1 = -5.4, .9, .95, 3.12; v = []; c = []
    peaks = [(.5, .82, .13), (.3, .66, .12), (.7, .66, .12), (.12, .54, .12), (.88, .54, .12)]
    for j in range(m + 1):
        for i in range(n + 1):
            u, t = i / n, j / m; col = '2a5f9a'; h = 0
            for a, b, w in peaks: q = b - abs(u - a) / w * .34 * (1 + .25 * sin(u * 90)); h = max(h, q)
            if t < h: col = ('2f7a5a', '3f8f6a', '256a52', '1f5f66')[int((h - t) * 26 + 2 * sin(u * 40)) % 4]
            if hypot((u - .16) * 2.3, t - .84) < .085: col = 'f4f0e2'
            if hypot((u - .84) * 2.3, t - .84) < .085: col = 'd8301f'
            if t < .22: col = ('e8efe8', '3a7a9a', '2a5f8a')[int(t * 34 + 1.6 * abs(sin(u * 30))) % 3]
            if abs(u - .5) < .025 and t < .5 or (abs(u - .06) < .012 or abs(u - .94) < .012) and .1 < t < .62: col = '9a3a24' if abs(u - .5) > .1 else 'e6f0f0'
            v.append((X0 + (X1 - X0) * u, Y0 + (Y1 - Y0) * t, -6.6)); c.append(hexcol(col))
    s.add(v, [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(m) for i in range(n)], None, PLASTER, cols=c, sheet=True, jitter=.01); [s.box((X0 + X1) / 2, y, -6.62, X1 - X0 + .3, .14, .1, R, WOOD) for y in (.84, 3.12)]; [s.box(x, .85, -6.62, .13, 2.35, .1, GOLD if 0 else R, WOOD) for x in (X0 - .06, X1 + .06)]
    s.box(-2.25, 0, -6, 7.6, .5, 3.2, R, WOOD); s.box(-2.25, .5, -6, 7.2, .45, 2.8, '7a241c', WOOD); [s.box(-5.7 + i * .58, .12, -4.38, .44, .3, .04, (Gn, GOLD)[i % 2], PLASTER) for i in range(13)]; [s.box(-5.8 + i * .36, .95, -4.66, .05, .42, .05, R, WOOD) for i in range(21) if not 7 < i < 13]; [s.box(x, 1.36, -4.66, 2.5, .07, .08, GOLD, METAL) for x in (-4.6, .1)]
    s.box(-2.25, .95, -5.7, 1.7, .5, 1.0, '9c2f26', WOOD); s.box(-2.25, 1.45, -6.1, 1.7, .42, .12, '9c2f26', WOOD); s.box(-2.25, 1.5, -6.02, 1.3, .26, .05, GOLD, METAL); [s.loft([(-2.25 + e * .85, 1.85, -6.1), (-2.25 + e * 1.0, 2.1, -6.1), (-2.25 + e * .8, 2.18, -6.1)], [.06, .05, .02], GOLD, METAL, 8, fine=2) for e in (-1, 1)]
    for x, z in ((-7.4, -4.6), (2.8, -4.6), (-7.4, -8), (2.8, -8), (-11.6, -6), (7.2, -6), (-6.6, -1.6)): s.cyl(x, 0, z, .42, .25, 'b9b2a4', PLASTER, 20); s.cyl(x, .2, z, .3, 6.4, R, PLASTER, 24); [s.lathe(x, 5.2 + k * .28, z, [(.315, 0), (.315, .24)], (Gn, 'd8a040', '2a5f9a', 'c0402a')[k], PLASTER, 24) for k in range(4)]
    for z in (-4.6, -8):
        s.box(-2, 5.5, z, 20, .55, .42, Gn, WOOD); s.box(-2, 6.1, z, 20, .3, .6, 'b5402a', WOOD)
        for i in range(40): x = -11.8 + i * .5; s.box(x, 5.62, z + .22, .3, .3, .04, ('d8a040', '2a5f9a', 'e6dcc4', 'c0402a')[i % 4], PLASTER); s.loft([(x, 6.3, z + .1), (x, 6.45, z + .5), (x, 6.75, z + .62)], [.07, .09, .05], (Gn, 'c0402a')[i % 2], WOOD, 6)
    for i in range(9):  # lattice doors to the courtyard night
        x = -14 + i * 2.6
        if -6 < x < 1.6: continue
        [s.box(x + q * .3, 0, -9.4, .05, 4.6, .06, Gn, WOOD) for q in range(-4, 5)]; [s.box(x, .5 + k * .3, -9.4, 2.4, .04, .06, Gn, WOOD) for k in range(14)]; s.box(x, 0, -9.46, 2.5, .8, .06, R, WOOD)
    s.box(-2.25, 0, -9.8, 7.8, 7, .1, '5a2a20', WOOD)
    with s.push(-4.1, 0, -2.5):  # armillary sphere
        s.lathe(0, 0, 0, [(.42, 0), (.38, .1), (.1, .16), (.08, .7), (.2, .78)], '6a4a24', METAL, 16); [s.loft([(cos(a) * .42 * cos(t), 1.25 + sin(a) * .42, cos(a) * .42 * sin(t)) for a in np.linspace(0, tau, 33)], [(.02, .012)] * 33, 'd8aa48', METAL, 6) for t in (0, pi / 2, .8)]; s.loft([(cos(a) * .43, 1.25 + sin(a) * .15, sin(a) * .4) for a in np.linspace(0, tau, 33)], [(.022, .012)] * 33, 'f0cc70', METAL, 6); s.blob(0, 1.25, 0, .1, '3a6a9a', METAL, 1, 12)
    s.box(-2.4, 0, -1.9, 1.2, .34, .6, '5a2f1c', WOOD); books(s, -2.7, .34, -1.9, 4); [s.box(-2.25 + (i % 6) * .075, .34, -2.05 + (i // 6) * .08, .055, .05, .055, 'b98a48', METAL) for i in range(24)]
    for x, z in ((-5.6, -3.4), (2.3, -3.0), (4.4, -4)): s.lathe(x, 0, z, [(.2, 0), (.05, .08), (.035, 1.3), (.12, 1.34)], BRONZE, METAL, 12); s.lathe(x, 1.36, z, [(.16, 0), (.2, .16), (.15, .36)], 'ffc470', GLOW, 6, smooth=False); s.lathe(x, 1.72, z, [(.22, 0), (.02, .12)], R, WOOD, 6, smooth=False)
@stage
def Gajah(s, f):
    B = 'a8512f'; B2 = '8a3f26'; r = s.rng  # Trowulan: the split gate of Majapahit
    for q in (-1, 1):
        with s.push(-4.0 + q * 1.35, 0, -10.5, .12):
            w = 3.4
            for k in range(13):
                h = .62; W = w * (1 - .062 * k) * (1.12 if k % 4 == 3 else 1); s.box(q * W / 2 - q * 0, k * h, 0, W, h, 2.4 * (1 - .05 * k) * (1.1 if k % 4 == 3 else 1), (B, B2)[k % 4 == 3], STONE); k % 4 == 3 and [s.box(q * W * u, k * h + h, 0, .28, .4, 2.0 * (1 - .05 * k), B, STONE, top=.4) for u in (.5, .75, .97)]
            s.box(q * .9, 8.0, 0, .9, 1.1, .8, B2, STONE, top=.2); s.box(q * 5.4, 0, 0, 5.4, 2.3, .8, B, STONE); s.box(q * 5.4, 2.3, 0, 5.6, .3, 1.1, B2, STONE)
    for q in (-1, 1): X = -4 + q * 2.6; s.box(X, 0, -8.6, .9, .7, .9, '6a665e', ROCK); man(s, X, .7, -8.6, 1.5, '6f6b62', '6f6b62', pose='kneel', helm='5f5b54'); s.rod((X + .35, .7, -8.2), (X + .45, 1.8, -8.2), .07, '6f6b62', ROCK, .12)
    for i in range(6): s.box(-4, -.1 + i * .0, -8.4 + i * .9, 2.6, .12, .8, '9a8a78', STONE)
    def meru(g, x, z, n, k, y=0):
        with g.push(x, y, z, .2, k):
            g.box(0, 0, 0, 4.2, 1.2, 4.2, B, STONE); g.box(0, 1.2, 0, 2.4, 1.6, 2.4, B2, STONE); [g.box(a * 1.6, 1.2, b * 1.6, .16, 1.7, .16, OAK, WOOD) for a in (-1, 1) for b in (-1, 1)]
            for i in range(n): W = 4.6 * (1 - i * .72 / n); g.hip(0, 2.8 + i * .92, 0, W, .8, W, '3a2c24', THATCH, over=.05, ridge=.25); g.box(0, 3.3 + i * .92, 0, W * .3, .6, W * .3, '7a4a2a', WOOD)
            g.rod((0, 2.8 + n * .92, 0), (0, 3.6 + n * .92, 0), .06, GOLD, METAL)
    meru(f, -13, -21, 7, 1.); meru(f, 6.2, -20, 5, 1.); meru(f, 12, -27, 9, 1.1); meru(f, -21, -30, 11, 1.2)
    for k in range(9):  # paddies stepping up the slope
        z = -26 - k * 3.4; y = -.4 + k * .75; f.loft([(x, y + .3 * sin(x * .3 + k), z + 1.6 * sin(x * .16 + k * .7)) for x in np.linspace(-44, 40, 30)], [(1.9, .42)] * 30, ('6f9a3a', '86ad48', '5f8a38')[k % 3], CROP, 8)
    n = 30; R = 14; v = []; c = []
    for j in range(R + 1):  # Penanggungan and its smoke
        t = j / R
        for i in range(n): a = tau * i / n; q = (1 - t) ** 1.55 * 27 + 1.6 + 1.0 * sin(a * 9) * (1 - t) * (.5 + t); v.append((-14 + sin(a) * q, -1 + 21 * t - (1.4 if j == R else 0), -78 + cos(a) * q)); c.append(mix('3f5a44', '6a6470', min(1, t * 1.3)))
    f.add(v, [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(R) for i in range(n)], None, ROCK, smooth=True, cols=c)
    for x, z in ((-2.4, -3.6), (3.0, -4.6), (-7.8, -8)): s.loft([(x, 0, z), (x + .1, 2.6, z), (x - .3, 4.0, z + .1), (x - 1.2, 4.6, z + .2), (x - 1.7, 3.9, z + .3)], [.05, .045, .035, .02, .008], 'c9b45a', WOOD, 6, fine=3); [cloth(s, x - .02 + dx, y, z + .06, .2, .9, ('f1e6c8', 'd8a030')[k % 2], 0, m=3, n=6) for k, (dx, y) in enumerate(((0, 3.2), (-.2, 3.9), (-.75, 4.4), (-1.2, 4.5)))]
    for x, z, c in ((-2.0, -2.4, 'd8a030'), (2.8, -3.0, 'e6dcc4')): s.rod((x, 0, z), (x, 2.7, z), .025, OAK, WOOD); s.lathe(x, 2.45, z, [(.7, 0), (.02, .3)], c, PLASTER, 20); s.lathe(x, 2.28, z, [(.71, 0), (.7, .18)], '8f2a24', PLASTER, 20)
    for i in range(12): palm(f, r.uniform(-30, 26), 0, -17 - r.random() * 16, r.uniform(5, 8))
    [man(s, x, 0, z, 1.65, c, 'a06a44', yaw=.3, spear=2.7, pants=p) for x, z, c, p in ((-6.6, -6.8, 'a06a44', '5a2f1c'), (-1.9, -7, 'a06a44', '2a3a5a'), (4.4, -7.2, 'a06a44', '5a2f1c'))]
@stage
def Hiawatha(s, f):
    BK = '8a6a4a'; r = s.rng; A = ('c8421f', 'e08a24', 'd8b030', 'a82f1c', 'e06a1c')  # Onondaga: the longhouse and the Tree of Peace
    def longhouse(g, x, z, L, w, h, yaw, y=0):
        with g.push(x, y, z, yaw):
            n = 14; v = []; prof = [(-w / 2, 0), (-w / 2, h * .5)] + [(-w / 2 * cos(a), h * .5 + h * .5 * sin(a)) for a in np.linspace(.2, pi - .2, 9)] + [(w / 2, h * .5), (w / 2, 0)]
            for k in range(n):
                z0, z1 = -L / 2 + L * k / n, -L / 2 + L * (k + 1) / n + .08; q = 1 + .012 * (k % 2)
                for a, b in zip(prof, prof[1:]): e = r.uniform(.97, 1.03) * q; g.add([(a[0] * e, a[1] * e, z0), (b[0] * e, b[1] * e, z0), (b[0] * e, b[1] * e, z1), (a[0] * e, a[1] * e, z1)], [(0, 1, 2, 3), (3, 2, 1, 0)], mix(BK, ('5f4630', 'a8845e')[r.random() < .5], r.random() * .7), WOOD, sheet=True)
            for k in range(8): z0 = -L / 2 + L * k / 7; [g.rod((a[0] * 1.05, a[1] * 1.05, z0), (b[0] * 1.05, b[1] * 1.05, z0), .05, '4a3626', WOOD) for a, b in zip(prof, prof[1:])]
            for q in (1.6, 3): [g.rod((e * w * .54, q * h / 5, -L / 2), (e * w * .54, q * h / 5, L / 2), .045, '4a3626', WOOD) for e in (-1, 1)]
            g.add([(p[0], p[1], L / 2) for p in prof], [tuple(range(len(prof)))], '7a5a3e', WOOD, sheet=True); g.add([(p[0], p[1], L / 2) for p in prof], [tuple(range(len(prof)))[::-1]], '7a5a3e', WOOD, sheet=True); g.box(0, 0, L / 2, 1.2, 2.0, .12, DARK, PLAIN); g.box(.2, .1, L / 2 + .06, .8, 1.8, .05, '9a6f48', FUR); [g.dot(dx, 2.6, L / 2 + .06, .13, c, PLASTER) for dx, c in ((-.5, 'a82f1c'), (0, 'efe6d2'), (.5, 'a82f1c'))]
    longhouse(s, -6.6, -13, 13, 4.8, 4.4, .55); longhouse(f, -17, -24, 16, 5, 4.6, .4); longhouse(f, 8.5, -25, 14, 5, 4.6, -.5)
    x, z = 3.9, -8.5; conifer(s, x, 0, z, 15, ('2f5a44', '3a6a4e', '26483a'), .2, 12, '6a5040', .28); s.loft([(x, 15.1, z), (x, 15.5, z), (x + .1, 15.75, z + .2)], [.16, .2, .08], '3a2a20', FUR, 8); s.blob(x + .1, 15.85, z + .24, .12, 'f4f0e6', PLASTER)
    [s.loft([(x, .5, z), (x + cos(a) * 1.0, .16, z + sin(a) * 1.0), (x + cos(a) * 2.6, -.05, z + sin(a) * 2.6)], [.24, .17, .05], 'd8cfc0', WOOD, 7, fine=2) for a in (0, pi / 2, pi, -pi / 2)]
    for i in range(34): X = r.uniform(-36, 32); Z = -19 - r.random() * 26; tree(f, X, 0, Z, r.uniform(6, 11), [A[(i + k) % 5] for k in (0, 1, 0, 2)], n=20)
    for i in range(12): conifer(f, r.uniform(-36, 32), 0, -30 - r.random() * 20, r.uniform(9, 14), ('2f5a44', '26483a'), .2, 8)
    boat(s, -1.9, -17.5, 6, .95, .42, 'c9a26a', yaw=.2, y=-.35, rise=1.6, men=2, mc='8a5a3a'); boat(s, -3.4, -5.8, 5, .85, .4, 'b98a58', yaw=.7, rise=1.6)
    [s.blob(-1.95 + cos(a) * .48, .06, -3.3 + sin(a) * .48, .15, '6a6660', ROCK, .7, 7) for a in np.linspace(0, tau, 11, False)]; [s.rod((-1.95 + cos(a) * .4, .04, -3.3 + sin(a) * .4), (-1.95 - cos(a) * .08, .42, -3.3 - sin(a) * .08), .055, '3a2a20', WOOD) for a in np.linspace(0, tau, 7, False)]
    [man(s, X, 0, Z, 1.72, c, 'a87450', yaw=y, cape=q, pants='9a7048') for X, Z, c, q, y in ((-3.3, -4.6, 'b08050', '6a4a30', .9), (-4.6, -5.4, '3a4a6a', None, .8), (1.4, -5.8, 'b98a5a', '7a2f24', -.7))]
    for q in (-5.2, -4.4): s.rod((q, 0, -4.2), (q, 1.9, -4.2), .035, OAK, WOOD)
    s.rod((-5.4, 1.85, -4.2), (-4.2, 1.85, -4.2), .03, OAK, WOOD); [s.loft([(-5.3 + .1 * i, 1.8, -4.18), (-5.3 + .1 * i, 1.4, -4.14)], [.035, .02], ('d8a830', 'a8482c', 'e6c860')[i % 3], CROP, 6) for i in range(11)]
@stage
def Nzinga(s, f):
    r = s.rng; K = ('3a3436', '4a4042', '544846')  # Pungo a Ndongo, the black rocks
    for x, z, w, h, d in ((-9, -30, 11, 13, 9), (-17, -36, 13, 17, 11), (-3.4, -38, 8, 11, 8), (3.4, -44, 11, 13.5, 9), (12, -36, 10, 11, 9), (-27, -42, 14, 13, 12), (21, -44, 13, 16, 12), (-12.4, -24, 4, 4.4, 4)):
        n = 20; R = 12; v = []; c = []; ph = r.random() * 6
        for j in range(R + 1):
            t = j / R
            for i in range(n): a = tau * i / n; q = cos(t * pi / 2) ** .42 * (1 + .1 * sin(3 * a + ph) + .06 * sin(5 * a + ph * 2 + t * 5) + .02 * r.uniform(-1, 1)); v.append((x + sin(a) * w * .5 * q, h * sin(t * pi / 2) ** .8 - .5, z + cos(a) * d * .5 * q)); c.append(mix(K[int(a * 5 + ph) % 3], '8a6a50', max(0, .5 * sin(a * 7 + ph) * (1 - t))))
        f.add(v, [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(R) for i in range(n)], None, ROCK, smooth=True, cols=c)
    def baobab(g, x, z, h):
        g.loft([(x, -.3, z), (x, h * .3, z), (x, h * .55, z), (x, h * .7, z)], [h * .17, h * .13, h * .12, h * .05], '8a7466', WOOD, 14, fine=2)
        for i in range(9): a = i * 2.4; L = h * r.uniform(.24, .42); e = (x + cos(a) * L, h * r.uniform(.82, 1.02), z + sin(a) * L); g.loft([(x, h * .56, z), (x + cos(a) * L * .5, h * .72, z + sin(a) * L * .5), e], [h * .05, h * .03, h * .007], '8a7466', WOOD, 7); [g.rod(e, (e[0] + r.uniform(-1, 1) * h * .1, e[1] + h * r.uniform(.02, .1), e[2] + r.uniform(-1, 1) * h * .1), h * .006, '7a6458', WOOD, .004) for _ in range(4)]; g.blob(e[0], e[1] + h * .03, e[2], h * .055, '7a7a3a', LEAF, .5)
    baobab(s, -5.6, -12, 8.6); baobab(f, 7.4, -18, 8); baobab(f, -20, -22, 8)
    for x, z, k in ((-8.8, -9.8, 1.), (3.8, -12.4, 1.), (-12.6, -13.5, 1.1), (8.8, -12, 1.)): s.cyl(x, 0, z, 1.5 * k, 1.7, 'b07a4a', PLASTER, 20); [s.lathe(x, .7 + j * .3, z, [(1.52 * k, 0), (1.52 * k, .1)], ('efe2c8', '7a2f20')[j % 2], PLASTER, 20) for j in range(2)]; s.lathe(x, 1.6, z, [(2.1 * k, 0), (1.3 * k, 1.0), (.03, 2.1)], 'b0904a', THATCH, 24); s.box(x + .1, 0, z + 1.5 * k, .7, 1.4, .1, DARK)
    rug(s, -.2, -.5, 3.6, 2.4, 'b5402a', 'd8a24a'); s.box(-1.9, 0, -1.9, .85, .4, .7, '4a2c1a', WOOD); s.box(-1.9, .4, -2.2, .85, 1.0, .1, '4a2c1a', WOOD); s.box(-1.9, .4, -1.88, .8, .06, .62, 'd29a4c', FUR); [s.lathe(-1.9 + e * .42, .4, -2.2, [(.05, 0), (.05, 1.05), (.09, 1.15), (.001, 1.3)], GOLD, METAL, 8) for e in (-1, 1)]
    for x, z, h in ((2.4, -2.4, .9), (2.95, -2.7, .7), (3.3, -2.2, .55)): s.lathe(x, 0, z, [(.16, 0), (.24, h * .6), (.22, h)], '7a4a2a', WOOD, 16); s.cyl(x, h, z, .23, .02, 'e6d2ac', PLASTER, 16); [s.rod((x + cos(a) * .235, h, z + sin(a) * .235), (x + cos(a + .3) * .2, h * .35, z + sin(a + .3) * .2), .008, 'e6d2ac', PLAIN, n=4) for a in np.linspace(0, tau, 10, False)]
    [man(s, x, 0, z, 1.75, c, '5a3a2a', yaw=y, spear=2.6, shield=.42, shcol='c9a06a') for x, z, c, y in ((-3.6, -4.6, '7a2f20', .5), (-5.1, -5.6, 'd8a24a', .5), (-6.8, -6.8, '7a2f20', .6), (4.2, -5.4, 'd8a24a', -.5), (5.6, -6.6, '7a2f20', -.6))]
    flag(s, -2.7, 0, -3.6, 3.6, 1.3, .9, lambda u, v: 'd8a24a' if abs(u - .5) + abs(v - .5) < .28 else '8a2a20', .2)
    for i in range(6): x = (-9, 9, -14, 13, -4, 6)[i]; f.loft([(x, 0, -14), (x + .2, 3.4, -14), (x + .5, 4.4, -14)], [.12, .08, .04], '7a5a3a', WOOD, 6); [f.blob(x + .5 + cos(a) * 1.6, 4.5 + .2 * sin(a * 3), -14 + sin(a) * 1.4, .8, '7a7a34', LEAF, .3) for a in np.linspace(0, tau, 7, False)]
@stage
def Justinian(s, f):
    G = 'd9a03a'; M = 'd8d2c6'; n = 40  # San Vitale: the apse of gold
    v = []; c = []; R = 5.2; r = s.rng
    for j in range(23):  # the half dome
        b = pi / 2 * j / 22
        for i in range(n + 1):
            a = pi * i / n; u = i / n; t = j / 22; col = mix('d8a23a', 'f2cc66', r.random()); X = (u - .5) * pi
            if t < .16: col = hexcol(('4a7a3a', '6a9a4a')[(i + j) % 2])
            if hypot(X, (t - .42) * 1.5) < .3 and t < .62: col = hexcol('2a4a9a' if t < .38 else 'f1ead6')
            if abs(X) < .16 and .2 < t < .52: col = hexcol('6a2a6a' if t < .42 else 'd8a888')
            for e, k in ((-.75, 'f1ead6'), (.75, 'f1ead6'), (-1.15, '8a3a2a'), (1.15, '3a6a5a')):
                if abs(X - e) < .11 and .12 < t < .5: col = hexcol(k if t < .42 else 'd8a888')
                if abs(hypot(X - e, (t - .47) * 1.4) - .1) < .03: col = hexcol('f6e6a8')
            v.append((-1.6 - cos(a) * R * cos(b), 2.1 + sin(b) * R * .72, -9.5 - sin(a) * R * cos(b) * .9)); c.append(hexcol(col))
    s.add(v, [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(22) for i in range(n)], None, METAL, cols=c, sheet=True, jitter=.12); s.add(v, [(j * (n + 1) + i, (j + 1) * (n + 1) + i, (j + 1) * (n + 1) + i + 1, j * (n + 1) + i + 1) for j in range(22) for i in range(n)], None, METAL, cols=c, sheet=True, jitter=.12)
    for i in range(n):
        a = pi * (i + .5) / n; x, z = -1.6 - cos(a) * R, -9.5 - sin(a) * R * .9; k = i % 13; s.box(x, 0, z, .5, 2.1, .14, ('7a5a60', '4f6a5c', 'c9bfae', '8a4a40')[(i // 3) % 4], PLASTER, yaw=atan2_(cos(a), sin(a))); s.box(x, 1.95, z, .5, .2, .24, G, METAL, yaw=atan2_(cos(a), sin(a)))
    for u in (.25, .5, .75): a = pi * u; x, z = -1.6 - cos(a) * (R - .1), -9.5 - sin(a) * (R - .1) * .9; s.box(x, .55, z, .7, .9, .1, 'ffeec0', GLOW, yaw=atan2_(cos(a), sin(a))); voussoirs(s, x, 1.4, z, .35, .1, .2, (G,), yaw=atan2_(cos(a), sin(a)), n=9, legs=.85)
    voussoirs(s, -1.6, 2.1, -9.4, R, 1.0, .9, (G, 'c98a2c', '3a5a8a', G, '8a3a2a'), n=45); s.box(-1.6 - R - 1.8, 0, -9.2, 2.6, 12, 1.4, M, STONE); s.box(-1.6 + R + 1.8, 0, -9.2, 2.6, 12, 1.4, M, STONE)
    def basket(x, z, h, col): s.box(x, 0, z, .9, .3, .9, M, PLASTER); s.lathe(x, .3, z, [(.4, 0), (.42, .12), (.33, .24), (.3, .3)], M, PLASTER, 24); s.cyl(x, .6, z, .28, h - 1.6, col, PLASTER, 24, top=.25); s.lathe(x, h - 1.0, z, [(.26, 0), (.3, .08), (.34, .2), (.56, .8)], 'efe8d8', PLASTER, 4, smooth=False, yaw=pi / 4 * 0); s.box(x, h - .2, z, .95, .3, .95, 'efe8d8', PLASTER); [s.loft([(x + cos(a) * .3, h - .95, z + sin(a) * .3), (x + cos(a + .5) * .46, h - .3, z + sin(a + .5) * .46)], [.03, .03], G, METAL, 5) for a in np.linspace(0, tau, 12, False)]
    for q in (-1, 1):
        for k, (x, z) in enumerate(((3.6, -7.2), (4.9, -4.6), (6.6, -2.2))):
            X = -1.6 + q * (x + 1.0); basket(X, z, 4.2, ('5a7a6a', '7a5a62', '6a6a72')[k]);
            if k < 2: nx, nz = ((4.9, -4.6), (6.6, -2.2))[k]; NX = -1.6 + q * (nx + 1.0); L = hypot(NX - X, nz - z); voussoirs(s, (X + NX) / 2, 4.3, (z + nz) / 2, L / 2 - .35, .4, .7, ('efe6d2', G, '8a3a2a', G), yaw=atan2_(nz - z, NX - X) * -1, n=19); s.box((X + NX) / 2, 6.0, (z + nz) / 2, L + .6, 3.4, .6, 'c9973a', METAL, yaw=-atan2_(nz - z, NX - X))
    hang(s, -4.2, 3.7, -5.2, 6, .62, n=12); hang(s, 2.9, 3.9, -6, 6, .5, n=10); hang(s, -1.6, 4.4, -8.6, 6, .8, n=16)
    s.box(-1.6, 0, -11, 2.4, 1.1, 1.1, 'efe6d2', PLASTER); s.box(-1.6, 1.1, -11, 2.7, .14, 1.4, 'efe6d2', PLASTER); s.box(-1.6, .2, -10.42, 1.9, .7, .05, '7a1f2a', PLASTER); [s.rod((-1.6, y, -10.9), (-1.6 + dx, y + dy, -10.9), .035, 'f0cc60', METAL) for y, dx, dy in ((1.24, 0, .8), (1.75, .24, 0), (1.75, -.24, 0))]
    [man(s, x, 0, z, 1.78, c, 'd0a080', yaw=y, helm=h, spear=sp, cape=cp, shield=sh, shcol='3a6a4a') for x, z, c, h, sp, cp, sh, y in ((-5.4, -4.8, 'efe6d2', None, 0, '5a2a5a', None, .6), (-6.3, -4.1, '8a3a2a', GOLD, 2.5, None, .4, .7), (-4.6, -6.2, 'd9c9a0', None, 0, None, None, .4), (3.0, -4.6, '8a3a2a', GOLD, 2.5, None, .4, -.6))]

@stage
def Frederick(s, f):
    Y = 'e2b85a'; ST = 'e6ddc8'; r = f.rng  # Sanssouci and its vineyard terraces
    for k in range(6):
        z = -19 - k * 4.0; y = k * .62; f.box(-5, y - .62, z - 20, 52, .62, 40, '6a7a4a', EARTH); f.box(-5, y, z - .05, 52, .55, .4, 'c9bda0', STONE); f.box(-5, y + .55, z, 52, .1, .6, ST, PLASTER)
        for i in range(34): x = -30 + i * 1.5; abs(x + 5) > 2.6 and (f.box(x, y + .1, z + .22, 1.1, .42, .06, ('3a5a4a', '46684a', '3a5a4a', 'c98a48')[(i + k) % 4], LEAF if (i + k) % 4 < 3 else GLOW), i % 2 == 0 and f.tree(x + .7, y + .62, z - .8, 1.5, 'cypress', '35502f'))
        f.stairs(-5, y, z + 1.5, 4.4, 2.6, .62, 5, ST, PLASTER, 0)
    y0 = 3.5
    with f.push(-5, y0, -46):
        f.box(0, 0, 0, 36, 5, 6, Y, PLASTER); f.box(0, 5, 0, 36.6, .5, 6.6, ST, PLASTER); f.hip(0, 5.5, 0, 36, 1.4, 6, '6a7f74', METAL); [f.lathe(x, 5.5, 3.2, [(.2, 0), (.1, .2), (.3, .6), (.12, .9), (.2, 1.0)], ST, PLASTER, 10) for x in np.linspace(-17, 17, 18)]
        for x in np.linspace(-16.5, 16.5, 15):
            if abs(x) > 3.4: f.box(x, .3, 3.0, 1.2, 3.3, .1, 'ffcf80' if int(x * 3) % 3 else 'ffe0a0', GLOW); voussoirs(f, x, 3.6, 3.05, .6, .16, .14, (ST,), n=8); [f.box(x, .3 + q * .8, 3.08, 1.2, .06, .05, ST, WOOD) for q in range(5)]
            man(f, x + 1.18, .2, 3.25, 4.4, ST, ST)
        f.lathe(0, 0, 3, [(3.9, 0), (3.9, 5.2)], Y, PLASTER, 28); f.lathe(0, 5.2, 3, [(4.1, 0), (4.1, .5)], ST, PLASTER, 28); f.dome(0, 5.7, 3, 3.9, 3.3, '5f8a78', METAL, 32, 9); f.blob(0, 9.1, 3, .4, GOLD, METAL); [f.box(sin(a) * 3.92, .3, 3 + cos(a) * 3.92, 1.3, 3.7, .1, 'ffd890', GLOW, yaw=a) for a in (-.9, -.3, .3, .9)]
    s.lathe(-5, 0, -13, [(4.2, 0), (4.4, .5), (4.0, .55), (3.9, .2)], ST, PLASTER, 40); s.cyl(-5, .15, -13, 3.95, .2, '4a7a9a', WATER, 40); s.lathe(-5, .2, -13, [(.7, 0), (.3, .5), (.35, .9), (1.3, 1.3), (1.2, 1.36)], ST, PLASTER, 24); [s.loft([(-5, 1.4, -13), (-5 + cos(a) * .5 * k, 1.4 + 2.6 / k, -13 + sin(a) * .5 * k), (-5 + cos(a) * 1.5 * k, .4, -13 + sin(a) * 1.5 * k)], [.05, .035, .02], 'cfe4f0', GLASS, 5, fine=4) for k in (1, 2) for a in np.linspace(0, tau, 10, False)]
    for x, z in ((-10.6, -11), (.6, -11.4), (5.4, -9.4), (-14, -9)): statue(s, x, 0, z, 2.9, 'e9e4d8')
    for i in range(8): x = (-8.4, -3, 3.4, 8, -12, 11, 14, -16)[i]; z = -8 - i % 3; s.box(x, 0, z, .8, .7, .8, ST, WOOD, top=1.05); s.tree(x, .7, z, 1.9, 'round', '3f5f34')
    s.rod((-1.75, 0, -1.3), (-1.75, 1.05, -1.3), .022, '6a4426', WOOD); [s.rod((-1.75, .12, -1.3), (-1.75 + cos(a) * .28, 0, -1.3 + sin(a) * .28), .018, '6a4426', WOOD) for a in (0, 2.1, 4.2)]; s.add([(-2.1, 1.05, -1.2), (-1.4, 1.05, -1.2), (-1.4, 1.5, -1.42), (-2.1, 1.5, -1.42)], [(0, 1, 2, 3), (3, 2, 1, 0)], '6a4426', WOOD, sheet=True); [s.add([(x, 1.1, -1.18), (x + .3, 1.1, -1.18), (x + .3, 1.46, -1.38), (x, 1.46, -1.38)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'f4ecd8', PLASTER, sheet=True) for x in (-2.07, -1.73)]
    for x, z in ((-2.35, -1.6), (2.2, -2.2), (-3.6, -3.2), (3.6, -3.6)): s.lathe(x, 0, z, [(.17, 0), (.045, .08), (.03, 1.25), (.13, 1.3)], 'c9ccd0', METAL, 12); [candle(s, x + cos(a) * .1, 1.32, z + sin(a) * .1, .2) for a in np.linspace(0, tau, 4, False)]
    hound = lambda x, z, yaw, k=.75, col='8a7a6a': dog(s, x, z, yaw, k, col, slim=.82)
    hound(1.15, -.5, 2.6, .5); hound(-1.0, -1.0, .4, .46, 'b9a890')
@stage
def Isabella(s, f):
    R = 'b5653f'; R2 = 'c98058'; r = f.rng  # Granada, January 1492
    f.push(1, -4.4, -4)
    f.loft([(-44, 0, -40), (-24, 3, -38), (-8, 5.4, -36), (8, 3.6, -38), (24, 0, -42)], [(9, 3), (10, 4), (11, 5), (10, 4), (8, 2)], '6a7248', EARTH, 16, fine=4)
    def tw(x, z, w, h, y=8.6): f.box(x, y - 3, z, w, h + 3, w, mix(R, R2, r.random()), PLASTER); merlons(f, x, y + h, z + w / 2, w, R2, step=.7, h=.45, d=.3, code=PLASTER); [f.box(x + e * w * .2, y + h * .55, z + w / 2, w * .13, h * .16, .06, DARK) for e in (-1, 1)]
    for x, z, w, h in ((-13, -33.6, 4.2, 6.2), (-8.4, -33.6, 2.6, 4.4), (-4.4, -33, 3.6, 7.2), (.4, -34, 2.4, 4), (-18, -35, 3, 4.6), (5, -35, 3.2, 3.6)): tw(x, z, w, h)
    for a, b in ((-20, -13), (-13, -4), (-4, 7)): f.box((a + b) / 2, 5.4, -34.6, b - a, 5.4, 1, R, PLASTER); merlons(f, (a + b) / 2, 10.8, -34.2, b - a, R2, step=.7, h=.45, d=.3, code=PLASTER)
    f.box(-9, 9, -38, 9, 3, 6, R2, PLASTER); f.hip(-9, 12, -38, 9, 1.4, 6, '9a5a3a', TILE); f.box(-1.6, 9, -39, 5, 4.4, 5, 'e2cfa8', PLASTER); f.box(-1.6, 13.2, -39, 5.3, .5, 5.3, 'd0b888', PLASTER); [f.tree(r.uniform(-30, 16), r.uniform(2.6, 5), -31 - r.random() * 3, r.uniform(2.5, 4.2), 'cypress', '35502f') for _ in range(34)]
    f.stack.pop()
    for i in range(60): x = r.uniform(-34, 26); z = -22 - r.random() * 8; w = r.uniform(1.4, 2.6); h = r.uniform(1.3, 2.6); f.box(x, .0, z, w, h, w, 'ece2d0', PLASTER); f.hip(x, h, z, w, .6, w, 'a8603c', TILE); f.box(x, h * .4, z + w / 2, .3, .45, .05, DARK)
    arms = lambda u, v: (('b5282c' if (hypot((u % .5 - .25) * 2, (v % .5 - .25) * 2) > .24) else 'e8c050') if (u < .5) == (v < .5) else ('f1ead8' if hypot((u % .5 - .25) * 2, (v % .5 - .25) * 2) > .26 else '6a2a6a'))
    for x, z, h, y in ((-2.3, -3.0, 4.0, .15), (-4.0, -5.4, 4.4, .1), (3.4, -4.8, 4.1, -.15), (-7.8, -9, 4.4, .1)): flag(s, x, 0, z, h, 1.7, 1.25, arms, y, wave=.09, m=26, n=22)
    for x, z, w, h, a, b in ((-5.8, -8, 4, 3.7, 'f1ead8', 'b5282c'), (5.6, -9.4, 4.2, 3.9, 'f1ead8', 'd8aa48'), (-11, -12, 4.2, 3.8, 'f1ead8', '3a5a8a'), (10, -14, 4, 3.6, 'f1ead8', 'b5282c')): tent(s, x, z, w, h, a, b)
    [man(s, x, 0, z, 1.78, c, 'd0a080', yaw=y, helm='c8ccd0', spear=2.8, cape=cp, pants='9aa0a6') for x, z, c, cp, y in ((-3.4, -4.4, 'a8adb2', 'b5282c', .4), (2.7, -4.0, 'a8adb2', '3a3a6a', -.4), (-6.2, -5.6, 'a8adb2', None, .5), (4.7, -6.0, 'a8adb2', None, -.5))]; man(s, -4.6, 0, -4.0, 1.72, '2a2422', 'd0a080', yaw=.5)
    s.box(2.0, 0, -1.8, .7, .75, .6, '6a4426', WOOD); s.box(2.0, .75, -1.8, 1.0, .05, .8, 'a8283a', PLASTER); s.lathe(2.1, .8, -1.8, [(.09, 0), (.02, .04), (.02, .4), (.03, .44)], GOLD, METAL, 10); [s.rod(a, b, .016, GOLD, METAL) for a, b in (((2.1, 1.2, -1.8), (2.1, 1.62, -1.8)), ((1.98, 1.48, -1.8), (2.22, 1.48, -1.8)))]; rug(s, 0, -.3, 3.6, 2.6, '4a2a5a', 'd8aa48')
@stage
def Harun(s, f):
    r = f.rng; E = 'c9a878'; N = 'b5946a'  # Madinat al-Salam by night
    f.box(-9, 0, -44, 60, 3.6, 2, N, STONE); merlons(f, -9, 3.6, -43.4, 60, N, step=1.1); [(f.cyl(x, 0, -43, 1.6, 4.8, E, PLASTER, 18), merlons(f, x, 4.8, -41.8, 2.4, E, step=.7)) for x in np.linspace(-37, 19, 11)]
    with f.push(-9.5, 1, -56): f.box(0, 0, 0, 13, 6.5, 11, E, PLASTER); arcwall(f, 0, 0, 6.4, 6.4, 8.4, 1.8, 2.1, 3.7, 'd8bc8c', point=.25, soffit='2f7a7a'); f.box(0, 0, 5.7, 4.2, 6.2, .1, 'ffb860', GLOW); [f.box(e * (4.6 + .0), 1.0 + 2.6 * k, 5.6, 1.2, 1.7, .1, 'ffb050', GLOW) for e in (-1, 1) for k in (0, 1)]; f.cyl(0, 6.5, 0, 4.2, 2.0, 'd8bc8c', PLASTER, 28); f.lathe(0, 8.1, 0, [(4.24, 0), (4.24, .3)], '2f8a7a', PLASTER, 28); onion(f, 0, 8.5, 0, 4.1, 5.2, '2f8a66', GOLD, PLASTER, .12, 32, 16); f.loft([(-.5, 15.1, 0), (0, 15.3, 0), (.5, 15.4, 0), (.7, 15.8, 0)], [.14, .2, .16, .08], GOLD, METAL, 8, fine=2); f.rod((0, 15.3, 0), (.1, 16.2, 0), .1, GOLD, METAL); f.rod((.0, 15.9, 0), (1.3, 16.2, 0), .03, GOLD, METAL)
    for i in range(110): x = r.uniform(-44, 32); z = -48 - r.random() * 24; w = r.uniform(1.6, 3); h = r.uniform(2, 4.6); (abs(x + 9.5) < 8.5 and z > -64) or (f.box(x, 0, z, w, h + 1.4, w, mix(E, '9a7a58', r.random()), PLASTER), r.random() < .4 and f.dome(x, h + 1.4, z, w * .42, w * .4, ('c9a878', '2f8a7a')[r.random() < .3], PLASTER, 12, 5), f.box(x + r.uniform(-.3, .3), h * .75, z + w / 2, .3, .42, .05, ('ffb050', 'ffd080')[r.random() < .4], GLOW))
    for x, z, h in ((5, -52, 11), (-27, -56, 12), (17, -60, 11)): minaret(f, x, z, h, .55, 'd8bc8c', 0, '2f8a7a')
    for i in range(20): palm(f, r.uniform(-34, 26), -.2, -39 - r.random() * 3, r.uniform(4, 7))
    for x, z, y in ((-13, -20, .2), (6.4, -24, -.3), (-19, -27, .1), (-1, -33, .3), (11, -28, 0)): boat(f, x, z, 6, 1.3, .5, '4a3020', y=-1.05, yaw=y, sail='d8c8a8' if x < 0 else None, mast=4.4, lateen=True); f.blob(x + 1.6, .1, z + .3, .13, 'ffb050', GLOW, 1.2)
    T = ('2f8a8a', 'e6dcc4', '2a4f8a', 'd8aa48')  # the pavilion on the bank
    for x0, x1, rr in ((-8.2, -4.6, 1.45), (-4.6, 3.2, 3.35)): X = (x0 + x1) / 2; arcwall(s, X, 0, -3.6, x1 - x0, 5.6, .5, rr, 2.0, 'cfae7c', point=.22, soffit='2f7a7a'); voussoirs(s, X, 2.0, -3.32, rr, .3, .08, T, n=33, point=.22, legs=2.0); [s.box(X - (x1 - x0) / 2 + .2 + i * .3, 5.2, -3.32, .24, .3, .06, T[i % 4], PLASTER) for i in range(int((x1 - x0) / .3))]
    for i in range(24): x = -8 + i * .46; s.box(x, 0, -3.5, .07, .7, .07, '6a4426', WOOD)
    s.box(-2.6, .7, -3.5, 11.2, .08, .2, '6a4426', WOOD)
    for x, y, z in ((-2.9, 2.75, -2.6), (-4.6, 2.5, -3.0), (2.3, 2.9, -2.8), (-6.4, 2.7, -3.2)): s.rod((x, y + .4, z), (x, y + 3, z), .008, GOLD, METAL); s.lathe(x, y, z, [(.04, 0), (.15, .1), (.17, .22), (.08, .36), (.02, .44)], 'ffb450', GLOW, 8, smooth=False); [s.loft([(x + cos(a) * .05, y, z + sin(a) * .05), (x + cos(a) * .17, y + .1, z + sin(a) * .17), (x + cos(a) * .18, y + .24, z + sin(a) * .18), (x, y + .46, z)], [.01] * 4, GOLD, METAL, 4) for a in np.linspace(0, tau, 8, False)]
    rug(s, -.4, -.7, 4.8, 2.8, '7a1f2a', '2a4f6a'); [s.blob(x, .2, z, .36, c, PLASTER, .5, 16) for x, z, c in ((-3.7, -2.3, 'a82a30'), (-4.5, -2.0, 'd8aa48'), (-3.0, -2.6, '2f6a7a'))]; books(s, -2.3, 0, -1.6, 6); books(s, -2.75, 0, -1.4, 3, .6); s.lathe(-1.9, 0, -2.2, [(.16, 0), (.03, .05), (.03, .4), (.26, .46), (.27, .5)], 'c9963a', METAL, 16); pot(s, -1.9, .5, -2.2, .07, '2f8a8a'); [s.blob(-1.8 + .06 * i, .53, -2.1, .035, 'b5402a', PLASTER) for i in range(3)]
@stage
def Sargon(s, f):
    M = 'b98a5a'; M2 = 'a07448'; r = f.rng  # Agade by the river, first of empires
    def zig(x, z, tiers, y=0, yaw=.3):
        with f.push(x, y, z, yaw):
            h0 = 0
            for w, d, h in tiers:
                f.box(0, h0, 0, w, h, d, mix(M, M2, r.random() * .6), STONE, top=.94)
                for i in range(int(w / 1.5)): X = -w / 2 + .75 + i * (w - 1.5) / max(1, int(w / 1.5) - 1); f.box(X * .98, h0, d / 2 * .985, .6, h * .98, .5, M2, STONE, top=.94)
                f.box(0, h0 + h, 0, w * .95, .25, d * .95, 'c9a070', PLASTER); h0 += h + .2
            w, d, h = tiers[0]; f.add([(-1.4, 0, d / 2 + 8), (1.4, 0, d / 2 + 8), (1.4, h, d / 2 - .3), (-1.4, h, d / 2 - .3), (-1.4, 0, d / 2 - .3), (1.4, 0, d / 2 - .3)], [(0, 1, 2, 3), (0, 3, 4), (1, 5, 2)], 'c9a070', STONE, sheet=True); [f.box(0, h * i / 18, d / 2 + 8 - 8.3 * i / 18, 2.6, .16, .5, 'd8b484', STONE) for i in range(18)]
            f.box(0, h0, 0, 3.2, 2.4, 2.8, 'e6dcc4', PLASTER); f.box(0, h0, 1.42, .9, 1.7, .1, DARK); merlons(f, 0, h0 + 2.4, 1.2, 3.2, '3a6a9a', step=.5, h=.35, d=.3, code=PLASTER)
    zig(-6.5, -39, ((18, 14, 5), (12.5, 9.6, 3.2), (7.5, 6, 2.4)))
    for i in range(14): x = -40 + i * 5.6; wall(f, x, -27, 5.6, 2.9, 1.2, M, y=-.2, step=.8); tower(f, x + 2.8, -26.6, 2, 4.0, M2, y=-.2, step=.7)
    for i in range(80): x = r.uniform(-40, 34); z = -30 - r.random() * 22; w = r.uniform(1.6, 3.2); h = r.uniform(1.4, 2.6); (abs(x + 6.5) < 12 and z < -28 and z > -48) or (f.box(x, 0, z, w, h, w, mix(M, 'd8b484', r.random()), PLASTER), f.box(x, h, z, w * 1.02, .2, w * 1.02, M2, PLASTER), f.box(x, h * .3, z + w / 2, .4, .7, .05, DARK))
    for i in range(26): palm(f, r.uniform(-34, 28), -.2, -23 - r.random() * 3.5, r.uniform(5, 8))
    for x, z in ((-4.2, -12), (3.6, -16), (-11, -17)): s.lathe(x, -.75, z, [(.5, 0), (1.15, .25), (1.3, .75), (1.2, .85)], '6a4a2e', THATCH, 20); man(s, x, -.45, z, 1.6, 'd8c49a', 'a06a48', yaw=.4)
    boat(s, -8.5, -14, 6.5, 1.3, .5, 'a07a48', yaw=.2, y=-.7, rise=2.2, sail='e0cc9c', mast=3.6)
    for i in range(130): x = r.uniform(-13, 12); z = -5.2 - r.random() * 3.2; abs(x) > 1.6 and (s.loft([(x, -.3, z), (x + .05, 1.0, z), (x + r.uniform(-.3, .3), r.uniform(1.5, 2.3), z + .1)], [(.016, .01), (.018, .008), (.003, .003)], ('8a9a4a', '6f8a3f', 'a8a05a')[i % 3], LEAF, 4), i % 3 == 0 and s.loft([(x, 1.7, z), (x + .02, 2.0, z)], [.03, .012], 'c9a878', FUR, 5))
    s.push(-1.9, 0, -.6, 0, .8)
    s.loft([(-2.9, 0, -3.1), (-2.9, 1.7, -3.1), (-2.85, 2.7, -3.1), (-2.75, 3.1, -3.1)], [(.68, .16), (.62, .15), (.42, .12), (.1, .06)], '5f5650', ROCK, 16, fine=3); [man(s, x, y, -2.92, h, '7a6f66', '7a6f66', yaw=.3) for x, y, h in ((-2.8, 1.75, .8), (-3.2, 1.05, .46), (-2.95, 1.0, .46), (-2.7, 1.05, .46), (-3.1, .45, .46), (-2.8, .45, .46), (-2.5, .5, .46))]; s.lathe(-2.8, 2.75, -2.97, [(.07, 0), (.001, .02)], GOLD, METAL, 8); s.stack.pop()
    [man(s, x, 0, z, 1.72, c, 'a06a48', yaw=y, helm=BRONZE, spear=2.5, shield=.4, shcol='8a5a34') for x, z, c, y in ((-4.6, -4.2, 'd8c49a', .5), (3.2, -3.8, '8a3a24', -.5), (4.6, -4.4, 'd8c49a', -.6))]; pot(s, 1.9, 0, -2.1, .3, 'b5744a', '3a2a22'); pot(s, 2.5, 0, -2.5, .22, 'c98a5a')
@stage
def Ashurbanipal(s, f):
    A = 'c9b48e'; r = s.rng; L = 'd2bf9a'  # Nineveh: the library and the lion hunt
    s.box(-2, 0, -9.4, 26, 7, .5, '7a4a34', PLASTER); arc = -4.0
    s.box(arc, 0, -9.1, 3.0, 4.9, .3, DARK); s.box(arc, 0, -9.0, 2.4, 4.5, .3, 'ffd890', GLOW); voussoirs(s, arc, 4.1, -8.9, 1.5, .45, .5, ('2a4f8a', 'd8aa48', 'efe6d2'), n=21)
    def lamassu(x, z, q):
        with s.push(x, 0, z, 0, 1.0):
            s.box(0, 0, 0, 1.5, .25, 2.6, A, PLASTER); s.loft([(0, 1.9, -1.2), (0, 1.95, -.4), (0, 2.1, .5), (0, 2.5, .9)], [(.42, .5), (.44, .52), (.5, .62), (.4, .5)], L, PLASTER, 14, fine=3); [s.loft([(e * .28, .25, zz), (e * .28, .9, zz + .05), (e * .26, 1.7, zz)], [.15, .13, .2], L, PLASTER, 8, fine=2) for e in (-1, 1) for zz in (-1.0, .25, .85)]
            s.loft([(0, 2.7, .95), (0, 3.2, 1.05), (0, 3.7, 1.1)], [(.3, .3), (.28, .3), (.27, .29)], L, PLASTER, 14, fine=2); s.blob(0, 3.5, 1.15, .33, 'd8c49e', PLASTER, 1.2, 14); s.loft([(0, 3.35, 1.4), (0, 2.9, 1.45), (0, 2.5, 1.35)], [(.24, .1), (.24, .12), (.17, .08)], 'a8906a', PLASTER, 10, fine=2); s.cyl(0, 3.78, 1.05, .33, .5, 'e0ccA0'.lower(), PLASTER, 18); [s.loft([(e * .33, 3.8 + .1 * k, 1.05), (e * .3, 3.86 + .1 * k, 1.36), (0, 3.92 + .1 * k, 1.4)], [.03, .035, .01], GOLD, PLASTER, 6, fine=2) for e in (-1, 1) for k in range(3)]
            for e in (-1, 1): [s.loft([(e * .4, 2.3 + .05 * k, .5), (e * .62, 3.0 + .13 * k, -.1 - .1 * k), (e * .6, 3.2 + .2 * k, -.8 - .16 * k)], [(.07, .12), (.06, .13), (.01, .04)], ('d8c49e', 'b0422c', '2a4f8a')[k % 3], PLASTER, 6, fine=3) for k in range(6)]
            s.loft([(0, 3.62, 1.46), (0, 3.44, 1.56), (0, 3.4, 1.46)], [.04, .07, .04], 'd8c49e', PLASTER, 6); [s.blob(e * .13, 3.6, 1.43, .06, '3a2c24', PLAIN, .5) for e in (-1, 1)]; [s.loft([(e * .03, 3.7, 1.47), (e * .15, 3.74, 1.45), (e * .27, 3.67, 1.36)], [.03, .035, .02], 'a8906a', PLASTER, 6, fine=2) for e in (-1, 1)]
    s.push(-1.9, 0, -2.2, 0, .74); lamassu(-6.0, -7.8, 1); lamassu(.2, -7.8, -1); s.stack.pop()
    def lion(g, x, y, z, k, yaw=0, col=L):
        with g.push(x, y, z, yaw, k): g.loft([(-.8, .7, 0), (-.3, .68, 0), (.3, .75, 0), (.7, .92, 0)], [(.1, .2), (.1, .17), (.12, .25), (.1, .22)], col, PLASTER, 10, fine=3); g.blob(.75, .98, 0, .27, mix(col, '7a5a3a', .4), PLASTER, 1, 12); g.loft([(.85, 1.02, 0), (1.08, .97, 0)], [.15, .08], col, PLASTER, 8); [g.loft([(a, .62, 0), (a + d, .3, 0), (a + d * 1.6, .02, 0)], [.1, .06, .05], col, PLASTER, 6, fine=2) for a, d in ((-.7, -.16), (-.52, .1), (.38, .14), (.55, .3))]; g.loft([(-.85, .8, 0), (-1.15, .7, 0), (-1.3, .95, 0)], [.045, .035, .06], col, PLASTER, 6, fine=3)
    for j in range(3):  # reliefs along the right wall and the far left
        y = .5 + j * 1.35; s.box(4.6, y, -9.0, 8.4, 1.22, .22, A, PLASTER); s.box(-12, y, -9.0, 7, 1.22, .22, A, PLASTER)
        for i in range(5): lion(s, 1.4 + i * 1.75 + .3 * j, y + .04, -8.86, .82, 0, mix(L, A, .4)) if (i + j) % 3 else man(s, 1.4 + i * 1.75 + .3 * j, y + .05, -8.86, 1.08, L, L, yaw=-1.2, spear=1.6)
        for i in range(3): lion(s, -14 + i * 2.2, y + .04, -8.86, .82, 0, mix(L, A, .4))
    [s.box(-14 + i * .42, 5.35 + .5 * (k), -9.05, .36, .42, .2, ('2a4f8a', 'd8aa48', 'efe6d2', 'b0422c')[(i + 2 * k) % 4], PLASTER) for i in range(66) for k in range(2) if not (-5.7 < -14 + i * .42 < -2.3)]
    def shelf(x, z, yaw, w=2.6):
        with s.push(x, 0, z, yaw):
            [s.box(e * w / 2, 0, 0, .1, 3.0, .5, '5a3a24', WOOD) for e in (-1, 1)]
            for k in range(6): s.box(0, .15 + k * .52, 0, w, .06, .5, '5a3a24', WOOD); X = -w / 2 + .14;
            for k in range(6):
                X = -w / 2 + .14
                while X < w / 2 - .14: t = r.uniform(.05, .1); h = r.uniform(.24, .38); s.box(X, .21 + k * .52, .05, t, h, .28, mix('c98a58', 'a86a40', r.random()), PLASTER, yaw=r.uniform(-.1, .1)); X += t + r.uniform(.01, .05)
    shelf(-8.9, -4.6, .75); shelf(3.6, -4.8, -.55); shelf(6.0, -3.2, -.9); shelf(-10.6, -2.4, 1.1)
    s.box(-2.7, 0, -2.6, 1.5, .8, .8, '6a4426', WOOD); [s.box(-3.2 + i * .28, .8 + .05 * (i % 2), -2.6 + .1 * sin(i * 3), .2, .06, .28, 'c98a58', PLASTER, yaw=i) for i in range(5)]; [s.box(-3.3 + i * .2, .8, -2.2, .03, .02, .2, 'e6d8b8', WOOD, yaw=.4 * i) for i in range(3)]
    for x, z in ((-5.4, -5.6), (1.0, -6.0), (2.5, -2.6), (-7.0, -2.0)): s.lathe(x, 0, z, [(.26, 0), (.06, .1), (.045, 1.35), (.24, 1.5), (.26, 1.56)], BRONZE, METAL, 14)
    for x in (-9.3, 2.0, 8): column(s, x, 0, -6.8, .3, 6, '6a3424', 20, 'd8aa48')
    s.box(-2, 6.6, -6.8, 26, .5, .6, '4a2c1c', WOOD); [s.box(-14 + i * 1.3, 7.1, -5, .3, .3, 9, '4a2c1c', WOOD) for i in range(20)]
@stage
def Gilgamesh(s, f):
    r = s.rng; BK = ('6a4630', '5a3a2a', '7a5438'); Gs = ('24462e', '30583a', '1c3826', '3d6a44')  # the Cedar Forest of Humbaba
    def cedar(g, x, z, R, h=26, lim=True):
        n = 22; K = 12; v = []; c = []; ph = r.random() * 6
        for j in range(K + 1):
            t = j / K; y = -.4 + h * t
            for i in range(n): a = tau * i / n; flare = 1 + 1.3 * max(0, 1 - y / 2.2) ** 2.2 * (.55 + .45 * sin(5 * a + ph)); q = R * (1 - .45 * t) * flare * (1 + .07 * sin(9 * a + ph + t * 4) + .03 * r.uniform(-1, 1)); v.append((x + sin(a) * q, y, z + cos(a) * q)); c.append(mix(BK[int(i + ph) % 3], '4a5a30', .35 * max(0, sin(a + ph)) * max(0, 1 - t * 2)))
        g.add(v, [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(K) for i in range(n)], None, WOOD, smooth=True, cols=c)
        if lim:
            for i in range(9):
                a = i * 2.4 + ph; y = r.uniform(4, 11); L = r.uniform(2.5, 5); e = (x + cos(a) * L, y + .3, z + sin(a) * L); g.loft([(x, y - .5, z), (x + cos(a) * L * .5, y, z + sin(a) * L * .5), e], [R * .2, R * .12, .03], BK[0], WOOD, 7, fine=2); [g.blob(x + cos(a + d) * L * u, y + .25 + .15 * d, z + sin(a + d) * L * u, r.uniform(.7, 1.3), Gs[(i + k) % 4], LEAF, .28, 9) for k, (u, d) in enumerate(((.55, .1), (.75, -.15), (.95, .05), (1.1, .2)))]
    for x, z, R in ((-4.6, -7.4, .95), (-8.8, -10, 1.15), (4.9, -7.6, 1.05), (-2.1, -13.5, 1.0), (2.6, -15, .9), (8.6, -12, 1.2), (-6.4, -17, 1.1), (-13.5, -15, 1.3)): cedar(s, x, z, R)
    for i in range(34): x = r.uniform(-30, 28); z = -20 - r.random() * 26; cedar(f, x, z, r.uniform(.6, 1.1), 24, False)
    s.loft([(-7.6, .7, -4.7), (-3.2, .62, -4.3), (-1.3, .55, -3.9)], [.62, .56, .5], BK[2], WOOD, 18, fine=2); s.loft([(-1.32, .55, -3.9), (-1.2, .55, -3.87)], [.5, .02], 'd8a870', WOOD, 18); [s.rod((-6 + i * 1.1, .9, -4.5), (-6.2 + i * 1.1, 2.1, -4.2 + .3 * (i % 2)), .09, BK[1], WOOD, .03) for i in range(4)]
    s.lathe(2.1, 0, -3.0, [(.95, -.1), (.72, .3), (.66, .75), (.66, .8)], BK[1], WOOD, 18); [s.add([(2.1 + .64 * cos(a), .8, -3 + .64 * sin(a)), (2.1, 1.0, -3), (2.1 + .64 * cos(a + .4), .8, -3 + .64 * sin(a + .4))], [(0, 1, 2), (2, 1, 0)], 'd8a870', WOOD, sheet=True) for a in np.linspace(0, tau, 16, False)]
    with s.push(-3.1, .1, -11.6, .25, 1.5):  # the guardian's face, grown into the rock
        crag(s, 0, -.6, -.8, 4, 3.6, 2.4, '4a5044', 14, 7, .12); s.blob(0, 1.35, .25, .85, '5a6050', ROCK, 1.15, 16)
        for e in (-1, 1): s.blob(e * .33, 1.6, .98, .17, '0f120e', PLAIN, .8, 10); s.blob(e * .33, 1.6, 1.08, .055, 'ffb040', GLOW); s.loft([(e * .08, 1.85, 1.0), (e * .36, 1.95, 1.0), (e * .65, 1.75, .8)], [.09, .1, .05], '6a705e', ROCK, 8, fine=2)
        for k in range(7): s.loft([(cos(a) * (.18 + .09 * k), .95 - .0 * k + sin(a) * (.1 + .065 * k), 1.1 - .035 * k) for a in np.linspace(pi, tau, 12)], [.045] * 12, ('6a705e', '4a5044')[k % 2], ROCK, 6, fine=2)
        [s.loft([(-.3 + .12 * i, .98, 1.12), (-.3 + .12 * i, .86, 1.16)], [.035, .006], 'd8d0b8', PLASTER, 5) for i in range(6)]
    for i in range(170): x = r.uniform(-11, 11); z = -1.6 - r.random() * 11; abs(x) > 1.2 and [s.loft([(x, 0, z), (x + cos(a) * .22, .38, z + sin(a) * .22), (x + cos(a) * .55, .3, z + sin(a) * .55)], [(.03, .006), (.075, .006), (.006, .003)], ('3f7a3a', '57903f', '2f5f34')[i % 3], LEAF, 4) for a in np.linspace(i, i + tau, 7, False)]
    [crag(s, x, -.15, z, w, w * .5, w * .8, '55604a', yaw=x) for x, z, w in ((-2.2, -1.9, .8), (3.4, -2.3, 1.1), (-5.2, -3.2, 1.4), (1.4, -2.4, .5))]
@stage
def Nebuchadnezzar(s, f):
    B = '1f4f9c'; B2 = '2a63b0'; G = 'e0b048'; W = 'f1e8d6'  # the Ishtar Gate and the Processional Way
    def beast(g, x, y, z, k, kind, yaw=0, col=G):
        with g.push(x, y, z, yaw, k):
            if kind == 'lion': g.loft([(-.8, .7, 0), (-.3, .68, 0), (.3, .75, 0), (.7, .92, 0)], [(.05, .2), (.05, .17), (.06, .25), (.05, .22)], W, PLASTER, 8, fine=2); g.blob(.75, .98, 0, .2, G, PLASTER, 1.2, 10); g.loft([(.85, 1.02, .04), (1.08, .97, .04)], [.13, .07], W, PLASTER, 6); g.loft([(-.85, .8, 0), (-1.15, .7, 0), (-1.3, .95, 0)], [.045, .035, .06], G, PLASTER, 6, fine=2)
            elif kind == 'bull': g.loft([(-.8, .85, 0), (0, .85, 0), (.7, .95, 0)], [(.05, .24), (.05, .22), (.06, .27)], G, PLASTER, 8, fine=2); g.loft([(.75, 1.1, .02), (1.05, 1.0, .03)], [.14, .08], G, PLASTER, 6); g.loft([(.85, 1.22, 0), (1.05, 1.4, 0), (1.0, 1.55, 0)], [.04, .03, .01], W, PLASTER, 5); g.loft([(-.85, .95, 0), (-1.0, .5, 0)], [.03, .05], B, PLASTER, 5)
            else: g.loft([(-.8, .75, 0), (0, .75, 0), (.55, .85, 0), (.85, 1.35, 0), (1.0, 1.7, 0), (1.2, 1.65, 0)], [(.04, .16), (.04, .15), (.05, .18), (.04, .09), (.04, .09), (.03, .05)], W, PLASTER, 8, fine=3); g.loft([(-.8, .8, 0), (-1.1, 1.1, 0), (-1.2, 1.7, 0)], [.05, .04, .015], W, PLASTER, 6, fine=2); g.rod((1.0, 1.75, 0), (1.05, 2.0, 0), .025, G, PLASTER)
            [g.loft([(a, .65, 0), (a + d, .33, 0), (a + d * 1.5, .02, 0)], [.09, .055, .05], W if kind != 'bull' else G, PLASTER, 6, fine=2) for a, d in ((-.7, -.12), (-.52, .1), (.38, .12), (.55, .26))]
    with s.push(-4.4, 0, -21, .22):
        for q in (-1, 1):
            for back, k in ((0, 1.), (-5.5, 1.28)):
                X = q * 4.3 * (1 if back == 0 else 1.05); w = 4.0 * (1 if back == 0 else 1.15); h = 9.6 * k; s.box(X, 0, back, w, h, 3.4, B, STONE); [s.box(X, y, back + 1.74, w * 1.005, .22, .06, c, PLASTER) for y, c in ((.4, G), (h - 1.6, G), (h - 1.3, W), (h - 1.0, G))]; s.box(X, h, back, w * 1.1, .5, 3.8, B2, PLASTER)
                for i in range(5): Y = h + .5; [s.box(X - w * .46 + i * w * .23, Y + .26 * j, back + 1.6, w * .19 * (1 - j * .3), .26, .5, (B2, G)[j == 2], PLASTER) for j in range(3)]
                for row in range(5): [beast(s, X - w * .24 + e * w * .5, 1.1 + row * 1.42 * k, back + 1.74, .62, ('dragon', 'bull')[row % 2]) for e in (0, 1)]
                [s.dot(X - w * .42 + i * w * .14, h - 1.95, back + 1.75, .16, (W, G)[i % 2], PLASTER) for i in range(7)]
        arcwall(s, 0, 0, .3, 4.8, 9.6, 2.6, 1.75, 4.8, B, code=STONE, soffit='d8b070'); voussoirs(s, 0, 4.8, 1.66, 1.75, .36, .1, (G, W, B2), n=21, legs=4.8); [beast(s, e * .95 - .1, 7.4, 1.64, .62, 'dragon') for e in (-1, 1)]; [s.box(-2 + i * 1.0, 9.6 + .3 * j, 1.3, .8 * (1 - j * .3), .3, .5, (B2, G)[j == 2], PLASTER) for i in range(5) for j in range(3)]
    for q, x0 in ((-1, -9.2), (1, 6.0)):  # striding lions along the way
        with s.push(x0, 0, -10, q * -.1):
            s.box(0, 0, 0, 1.4, 4.2, 18, B, STONE); s.box(-q * .72, .5, 0, .06, .16, 18, G, PLASTER); s.box(-q * .72, 2.7, 0, .06, .16, 18, G, PLASTER); [s.box(0, 4.2 + .26 * j, -8.6 + i * 1.35, 1.0 * (1 - .15 * j), .26, .9 * (1 - j * .3), (B2, G)[j == 2], PLASTER) for i in range(14) for j in range(3)]
            for i in range(5): beast(s, -q * .76, .9, -7 + i * 3.4, 1.2, 'lion', -pi / 2 if q < 0 else pi / 2 + pi)
    r = f.rng
    with f.push(9, 0, -62, .3):  # Etemenanki
        w = 24
        for k in range(7): f.box(0, k * 2.5, 0, w, 2.5, w, (('c9a070', 'b98a5a', 'd8b484', 'a8603c', 'e6d8b8', '8a7a9a', B)[k]), STONE, top=.96); w -= 3.1
        f.box(0, 17.5, 0, 4, 2.4, 4, B2, PLASTER)
    for k in range(4): f.box(-24 + k * .6, k * 2.4, -44, 16 - k * 3, 2.4, 9 - k * 1.5, 'c09468', STONE); [f.blob(-31 + k * 1.8 + i * (14 - k * 3) / 8, k * 2.4 + 2.7, -40.2 - k * .8, r.uniform(.6, 1.1), ('4a7a3a', '5f9048', '3a6034')[i % 3]) for i in range(9)]; [palm(f, -29 + k * 1.7 + i * 3, k * 2.4 + 2.4, -42, 3.4) for i in range(4 - k // 2)]
    for x, z in ((-3.2, -5.4), (3.8, -6), (-6.2, -8.6)): palm(s, x, 0, z, 5.4, 18, .36)
    [man(s, x, 0, z, 1.72, c, 'a87450', yaw=y, helm=h, spear=sp) for x, z, c, h, sp, y in ((-3.6, -7.6, 'd8aa48', '3a2a20', 2.4, .3), (-5.4, -10, B2, '3a2a20', 2.4, .3), (2.2, -8.4, 'd8aa48', '3a2a20', 2.4, -.2), (-1.8, -12, 'efe6d2', None, 0, .2), (-2.6, -13, 'b5432e', None, 0, .1), (-4.4, -14, 'efe6d2', None, 0, .3))]
@stage
def Jayavarman(s, f):
    r = s.rng; K = ('6f7068', '7d7c70', '5f6258', '857f70')  # the Bayon, its towers all faces
    def face(g, w):
        """The half smile of the Bayon, on the +z side of a tower."""
        g.loft([(0, -1.0 * w, .62 * w), (0, -.5 * w, .86 * w), (0, .1 * w, .92 * w), (0, .75 * w, .82 * w), (0, 1.0 * w, .6 * w)], [(.42 * w, .16 * w), (.66 * w, .24 * w), (.74 * w, .24 * w), (.7 * w, .2 * w), (.6 * w, .1 * w)], K[1], ROCK, 16, fine=4, up=(0, 0, 1)); g.loft([(0, .3 * w, 1.1 * w), (0, -.02 * w, 1.22 * w), (0, -.16 * w, 1.24 * w), (0, -.22 * w, 1.1 * w)], [(.07 * w, .06 * w), (.1 * w, .08 * w), (.19 * w, .09 * w), (.1 * w, .04 * w)], K[3], ROCK, 10, fine=2, up=(0, 0, 1))
        for e in (-1, 1):
            g.loft([(e * .1 * w, .32 * w, 1.1 * w), (e * .32 * w, .4 * w, 1.07 * w), (e * .58 * w, .28 * w, .92 * w)], [.05 * w, .06 * w, .03 * w], K[3], ROCK, 7, fine=2); g.loft([(e * .13 * w, .16 * w, 1.08 * w), (e * .32 * w, .19 * w, 1.1 * w), (e * .52 * w, .12 * w, .95 * w)], [(.03 * w, .06 * w)] * 3, K[1], ROCK, 7, fine=2); g.loft([(e * .13 * w, .1 * w, 1.1 * w), (e * .32 * w, .07 * w, 1.13 * w), (e * .52 * w, .09 * w, .97 * w)], [.014 * w] * 3, '2f322c', ROCK, 5, fine=2); g.loft([(e * .74 * w, .4 * w, .55 * w), (e * .8 * w, 0, .55 * w), (e * .76 * w, -.6 * w, .52 * w)], [(.06 * w, .12 * w), (.08 * w, .15 * w), (.05 * w, .09 * w)], K[3], ROCK, 8, fine=2)
        for y, k in ((-.4, 1.), (-.5, .92)): g.loft([(-.36 * w * k, y * w + .07 * w, .98 * w), (-.18 * w, y * w + .01 * w, 1.15 * w), (0, y * w, 1.17 * w), (.18 * w, y * w + .01 * w, 1.15 * w), (.36 * w * k, y * w + .07 * w, .98 * w)], [.02 * w, .05 * w, .055 * w, .05 * w, .02 * w], K[3], ROCK, 8, fine=3)
        g.box(0, .78 * w, .72 * w, 1.5 * w, .22 * w, .5 * w, K[2], ROCK); [g.dot(-.6 * w + i * .2 * w, .9 * w, 1.0 * w, .08 * w, K[3], ROCK) for i in range(7)]
    def ftower(g, x, z, w, y, yaw):
        with g.push(x, y, z, yaw):
            g.box(0, -y - .5, 0, w * 2.6, y + .5, w * 2.6, K[2], STONE); g.box(0, 0, 0, w * 2.0, w * 1.0, w * 2.0, K[0], STONE); g.box(0, w, 0, w * 1.6, w * 2.2, w * 1.6, K[0], STONE)
            for a in range(4):
                with g.push(0, w * 2.1, 0, a * pi / 2): face(g, w * .98)
            for k in range(5): g.lathe(0, w * (3.1 + .3 * k), 0, [(w * (.95 - .16 * k), 0), (w * (.98 - .16 * k), w * .12), (w * (.78 - .16 * k), w * .3)], K[k % 4], ROCK, 14); [g.box(cos(b) * w * (.92 - .16 * k), w * (3.2 + .3 * k), sin(b) * w * (.92 - .16 * k), w * .14, w * .26, w * .14, K[3], ROCK, top=.2) for b in np.linspace(0, tau, 10, False)]
    ftower(s, -7.6, -20, 1.8, .1, .3); ftower(f, -16, -27, 1.8, .8, .5); ftower(f, 6.4, -27, 1.8, .9, -.2); ftower(f, -2.6, -36, 2.6, 2.4, .1); ftower(f, 12, -29, 1.8, 2, -.35); ftower(f, -22, -31, 1.9, 2, .5)
    for z, h, w in ((-21, 2.2, 40), (-28, 3.8, 34)): f.box(-4, -.5, z, w, h, 1.4, K[0], STONE); [f.box(-4 - w / 2 + i * 2.1, h - .5, z, 1.3, .7, 1.0, K[3], STONE, top=.7) for i in range(int(w / 2.1))]; [f.box(-4 - w / 2 + 1 + i * 2.1, .1, z + .72, .9, h * .55, .08, '2a2c26') for i in range(int(w / 2.1))]
    for q, x0 in ((-1, -3.0), (1, 3.9)):  # the naga causeway
        s.loft([(x0, .85, -15), (x0, .85, -9), (x0, .85, -4.4), (x0, 1.15, -3.4), (x0, 1.8, -3.0)], [.2, .2, .2, .2, .16], K[1], ROCK, 10, fine=3); [s.loft([(x0, 1.7, -3.05), (x0 + a * .3, 2.2, -2.95), (x0 + a * .5, 2.62 - abs(a) * .28, -2.7)], [.12, .15, .05], K[3], ROCK, 8, fine=2) for a in np.linspace(-1.2, 1.2, 7)]; [man(s, x0 + q * .1, -.1, -4.8 - i * 1.5, 1.25, K[i % 4], K[(i + 1) % 4], yaw=q * -1.2, pose='seat', helm=None) for i in range(7)]
    for i in range(24): x = r.uniform(-34, 30); z = -27 - r.random() * 20; tree(f, x, 0, z, r.uniform(9, 15), ('2f5a34', '3a6a3a', '244a2c', '4a7a40'), '8a8070', 20, .3)
    x, z = 7.4, -12.5; s.loft([(x, 1.8, z), (x + .3, 7, z), (x + .2, 13, z)], [1.0, .75, .4], 'a89c86', WOOD, 14, fine=2); [s.loft([(x + cos(a) * .6, 2.8, z + sin(a) * .6), (x + cos(a) * 1.5, 1.6, z + sin(a) * 1.5), (x + cos(a) * 2.4, .1, z + sin(a) * 2.6), (x + cos(a) * 3.6, -.1, z + sin(a) * 3.8)], [.35, .26, .18, .05], 'a89c86', WOOD, 8, fine=3) for a in np.linspace(.3, tau + .3, 9, False)]; s.box(x + .4, 0, z - .6, 3.2, 1.8, 2.8, K[2], STONE); [s.blob(x + cos(i * 2.4) * 2.6, 10 + (i % 4), z + sin(i * 2.4) * 2.4, 1.5, ('2f5a34', '3a6a3a')[i % 2]) for i in range(14)]
    for i in range(16): x = r.uniform(-12, 11); z = -7 - r.random() * 7; -2.6 < x < 3.4 or (s.lathe(x, -.42, z, [(.3, 0), (.32, .02)], '4a7a4a', LEAF, 12), i % 2 and s.lathe(x + .1, -.4, z, [(.02, 0), (.1, .12), (.001, .22)], 'e8a0b8', PLASTER, 8))
@stage
def Kupe(s, f):
    W = '7a5232'; W2 = '9a6c42'; R = '8a2f22'; r = s.rng  # Matawhaorua, a double-hulled voyager
    for zz in (1.75, -2.6): s.loft([(-9, 1.0, zz), (-6, .1, zz), (0, -.25, zz), (6, .1, zz), (8.6, 1.2, zz)], [(.12, .3), (.4, .5), (.48, .55), (.4, .5), (.1, .25)], W, WOOD, 12, fine=3); [s.rod((-5 + i * .9, .28, zz), (-4.6 + i * .9, .34, zz), .02, 'e6dcc4', WOOD) for i in range(12)]; s.loft([(-7, .75, zz), (0, .3, zz), (7, .78, zz)], [(.05, .1)] * 3, R, WOOD, 6, fine=4)
    for i in range(9): x = -4.6 + i * 1.12; s.rod((x, .2, -2.9), (x, .2, 2.0), .08, W2, WOOD)
    for i in range(26): s.box(0, .0, -2.05 + i * .145, 9.8, .06, .13, mix('a87c4e', '8a6038', r.random()), WOOD)
    def claw(x, z, h, w, col, lean=.0):  # crab-claw sail
        s.rod((x, 0, z), (x + .1, h * .72, z), .06, W, WOOD); a = (x + .2, .5, z + .05); m = 14; v = []; f_ = []; c = []
        for j in range(m + 1):
            t = j / m; l = (a[0] - w * .28 * t + -.25 * sin(t * pi), a[1] + (h - .3) * t, a[2]); q = (a[0] + w * .75 * t ** .8, a[1] + (h - 1.0) * t ** 1.25, a[2])
            for i in range(11): u = i / 10; v.append((l[0] + (q[0] - l[0]) * u, l[1] + (q[1] - l[1]) * u - .55 * t * sin(pi * u), z + .05 + .45 * t * sin(pi * u))); c.append(hexcol(col) * (.9 + .1 * ((j * 2 + i) % 3 > 0)) if not (i in (0, 10) or j % 5 == 0) else hexcol('8a5a34'))
        f_ = [(j * 11 + i, j * 11 + i + 1, j * 11 + 12 + i, j * 11 + 11 + i) for j in range(m) for i in range(10)]; s.add(v, f_, None, PLASTER, smooth=True, cols=c, sheet=True); s.add(v, [q[::-1] for q in f_], None, PLASTER, smooth=True, cols=c, sheet=True); s.loft([v[j * 11] for j in range(m + 1)], [.05] * (m + 1), W, WOOD, 6); s.loft([v[j * 11 + 10] for j in range(m + 1)], [.05] * (m + 1), W, WOOD, 6); [s.loft([v[m * 11 + i], (v[m * 11 + i][0] + .15, v[m * 11 + i][1] + .3, v[m * 11 + i][2])], [(.03, .01), (.004, .003)], '2a201a', FUR, 4) for i in range(0, 11, 2)]
    claw(-3.3, -1.3, 7.4, 4.6, 'd8bd86'); claw(2.6, -1.9, 6.4, 3.8, 'cfae74')
    for a, b in (((-3.2, 5.3, -1.3), (-5.6, .5, -2.4)), ((-3.2, 5.3, -1.3), (-5.4, .5, 1.6)), ((2.7, 4.6, -1.9), (4.8, .5, -2.6)), ((-3.2, 5.3, -1.3), (2.7, 4.6, -1.9))): s.rod(a, b, .012, 'c9b48a', PLAIN)
    s.loft([(-9, 1.0, -2.6), (-9.6, 2.0, -2.6), (-9.5, 3.4, -2.6), (-9.0, 4.0, -2.6)], [(.1, .35), (.08, .32), (.06, .22), (.02, .05)], R, WOOD, 10, fine=3); [s.loft([(-9.45 + cos(a) * .2 * (1 - a / 14), 2.0 + k * .7 + sin(a) * .2 * (1 - a / 14), -2.5) for a in np.linspace(0, 11, 20)], [.03] * 20, 'e6b0a0'.lower(), WOOD, 5) for k in range(3)]; [s.loft([(-9.2 + .1 * i, 3.9, -2.6), (-9.7 + .1 * i, 4.5 + .1 * i, -2.6)], [(.05, .015), (.008, .004)], '2a201a', FUR, 5) for i in range(5)]
    s.box(-2.4, .06, -1.6, 1.5, .1, 1.0, W, WOOD); [s.rod((-3.1 + i * .7, .1, -2.0 + j * .8), (-3.1 + i * .7, 1.2, -2.0 + j * .8), .035, W, WOOD) for i in (0, 2) for j in (0, 1)]; s.gable(-2.4, 1.15, -1.6, 1.8, .55, 1.2, 'c0a060', THATCH); [s.lathe(1.7 + .34 * i, .06, -1.9, [(.1, 0), (.17, .16), (.12, .36), (.05, .4)], 'b98a4a', PLASTER, 12) for i in range(3)]; [s.blob(3.0 + .2 * i, .16, -1.4, .11, '7a5a34', FUR) for i in range(4)]
    [man(s, x, .06, z, 1.75, 'c0a070', '9a6644', yaw=y, pose=p, pants='9a6644') for x, z, y, p in ((-4.4, -.9, 1.2, 'row'), (-4.6, .6, 1.4, 'row'), (3.9, -1.4, -.9, 'stand'))]; s.rod((4.2, 1.4, -1.6), (6.8, -.8, -2.2), .05, W, WOOD, .04); s.loft([(6.4, -.4, -2.1), (7.1, -1.1, -2.3)], [(.2, .03), (.24, .02)], W, WOOD, 6)
    for x, z, w, h in ((-20, -92, 46, 9), (8, -98, 40, 6), (-46, -96, 40, 7)): crag(f, x, -2, z, w, h, 12, '3f5f54', 20, 8, .22)
    for i in range(9): x = (-7, -9, -5.5, 4, 6, -11, 2, -3, 8)[i]; y = 5.5 + (i * 7 % 5) * .7; z = -13 - i * 1.3; [f.loft([(x, y, z), (x + e * .45, y + .2, z), (x + e * .95, y + .02, z - .1)], [(.09, .03), (.08, .02), (.01, .005)], 'f4f6f6', PLASTER, 5, fine=2) for e in (-1, 1)]; f.loft([(x, y - .02, z - .3), (x, y, z), (x, y, z + .3)], [.02, .08, .03], 'f4f6f6', PLASTER, 6, fine=2)
    for x, z in ((-5.4, -9), (-7, -10.4)): f.loft([(x - .9, -1.0, z), (x - .3, -.1, z), (x + .4, .1, z), (x + 1.1, -.5, z)], [.06, .22, .24, .07], '4a5a66', PLASTER, 10, fine=3); f.loft([(x + .05, .25, z), (x - .15, .6, z)], [(.03, .15), (.01, .03)], '4a5a66', PLASTER, 6)
@stage
def Hammurabi(s, f):
    M = 'c99a68'; M2 = 'b08050'; r = s.rng  # the court of Shamash, the laws standing in it
    s.box(-4, 0, -14, 30, 7.4, 2, M, PLASTER)
    for i in range(19): x = -18.4 + i * 1.6; abs(x + 4.0) > 2.6 and (s.box(x, 0, -12.9, .85, 7.4, .5, M2, PLASTER), s.box(x, 0, -12.7, .45, 7.4, .3, M, PLASTER))
    merlons(s, -4, 7.4, -13.4, 30, M, step=1.0, h=.8, d=.6, code=PLASTER, top=.4); [s.box(-7.6 + e * 7.2 + 0, 0, -12.6, 3.0, 9.6, 2.4, M, PLASTER, top=.96) for e in (0, 1)]; [merlons(s, -7.6 + e * 7.2, 9.6, -11.6, 3.0, M2, step=.75, h=.6, d=.4, code=PLASTER, top=.4) for e in (0, 1)]
    s.box(-4, 0, -12.9, 4.2, 6, .3, '5a3a26', WOOD); voussoirs(s, -4, 4.4, -12.6, 1.7, .5, .5, ('2a5f9a', 'e0b048', 'efe2c4'), n=17, legs=4.4); s.box(-4, 0, -12.7, 3.4, 4.4, .3, '3a2418', WOOD)
    X, Y, Z = -4, 3.0, -12.35; s.lathe(0, 0, 0, [(.001, 0)], GOLD, METAL, 3)  # the sun disk of the god of justice
    with s.push(X, Y, Z, 0, 1, pi / 2): s.lathe(0, 0, 0, [(1.15, 0), (1.15, .12), (.95, .16), (.3, .2), (.001, .26)], 'e0a83a', METAL, 32); [s.loft([(cos(a) * .3, .22, sin(a) * .3), (cos(a) * .62, .24, sin(a) * .62), (cos(a) * 1.02, .18, sin(a) * 1.02)], [(.12, .05), (.09, .05), (.01, .02)], 'f6d070', METAL, 6) for a in np.linspace(0, tau, 4, False)]; [s.loft([(cos(a + k * .08) * .35, .2, sin(a + k * .08) * .35), (cos(a + k * .1) * .95, .17, sin(a + k * .1) * .95)], [.025, .02], 'b5432e', METAL, 5) for a in np.linspace(pi / 4, tau + pi / 4, 4, False) for k in (-1, 0, 1)]
    s.push(-1.7, 0, -1.2, .25, .76)
    s.box(-2.75, 0, -3.5, 1.7, .35, 1.2, 'b9a080', STONE); s.loft([(-2.75, .35, -3.5), (-2.75, 1.4, -3.5), (-2.75, 2.5, -3.5), (-2.72, 2.95, -3.5), (-2.7, 3.12, -3.5)], [(.52, .3), (.48, .28), (.44, .25), (.36, .2), (.1, .06)], '3a373e', PLASTER, 20, fine=3)
    for j in range(26):
        y = .5 + j * .062; w = .46 - j * .002
        for i in range(17): a = -1.15 + i * 2.3 / 16; r.random() < .86 and s.box(-2.75 + sin(a) * w * 1.03, y, -3.5 + cos(a) * w * .61, .02 + .02 * r.random(), .03, .012, '9a95a0', PLAIN, yaw=a)
    man(s, -2.98, 2.18, -3.27, .56, '6a6670', '6a6670', yaw=1.2); man(s, -2.52, 2.2, -3.27, .6, '6a6670', '6a6670', yaw=-1.2, pose='seat'); s.box(-2.5, 2.14, -3.3, .24, .2, .16, '6a6670', PLASTER); [s.rod((-2.5, 2.7, -3.3), (-2.5 + cos(a) * .16, 2.7 + sin(a) * .13, -3.28), .008, '9a95a0', PLAIN) for a in np.linspace(.4, 2.7, 5)]; s.stack.pop()
    for x, z, h in ((-10.4, -9.6, 6.6), (3.4, -10.2, 6.2), (8, -9, 6.8), (-6.8, -10.6, 5.6)): palm(s, x, 0, z, h, 18); s.lathe(x, 0, z, [(1.0, 0), (1.0, .4), (.85, .42), (.8, .25)], M2, PLASTER, 16)
    [man(s, x, 0, z, 1.7, c, 'a87450', yaw=y, pose=p) for x, z, c, y, p in ((-5.0, -4.8, 'efe2c4', .7, 'kneel'), (-6.2, -5.4, 'b5432e', .8, 'stand'), (-7.4, -5.8, 'd8c49a', .8, 'stand'), (2.6, -4.6, 'efe2c4', -.6, 'stand'), (3.5, -5.2, '7a5a3a', -.7, 'stand'), (-8.4, -7, '3a5a8a', .8, 'stand'))]
    [pot(s, x, 0, z, q, c, b) for x, z, q, c, b in ((1.9, -2.2, .28, 'b5744a', '2a2422'), (2.45, -2.0, .2, 'c98a5a', None), (2.4, -2.7, .34, 'a8683e', '2a2422'), (-1.6, -2.0, .18, 'c98a5a', None))]; [s.rod((e, 5.0, -12.2), (e, 5.0, -8.4), .07, OAK, WOOD) for e in (-9.5, 1.4)]; cloth(s, 1.4, 5.0, -8.6, 6.2, 3.4, lambda u, v: ('b5432e', 'e6d4a8')[int(u * 8) % 2], 0, wave=.02)
    f.box(12, 0, -34, 14, 5, 12, M2, STONE); f.box(12, 5, -34, 9, 4, 8, M, STONE); f.box(12, 9, -34, 5, 3, 5, '2a5f9a', PLASTER)
@stage
def Ramses(s, f):
    K = 'd0986a'; K2 = 'b87f55'; K3 = 'e0ac7c'; r = f.rng  # Abu Simbel at the winter sunrise
    with f.push(-7, -.6, -31, .16):
        crag(f, -2, 0, -9, 52, 20, 18, 'c08a60', 26, 10, .1); f.box(0, 0, 0, 25, 14.6, 5, K, STONE, top=.94); f.box(0, 14.6, 0, 23.9, 1.0, 5, K2, PLASTER); [f.loft([(-11 + i * 1.05, 15.6, 2.0), (-11 + i * 1.05, 16.1, 2.0), (-11 + i * 1.05, 16.5, 2.0)], [.3, .34, .18], K3, PLASTER, 6) for i in range(22)]; f.box(0, 0, 2.6, 2.2, 5.2, .4, '1a120e'); f.box(0, 5.2, 2.7, 3.0, .5, .5, K2, PLASTER); man(f, 0, 6.3, 2.5, 3.4, K3, K3); f.lathe(0, 9.3, 2.5, [(.5, 0), (.5, .1)], 'e0b048', METAL, 16)
        for n_, x in enumerate((-9.2, -4.5, 4.5, 9.2)):
            with f.push(x, 0, 3.4, 0, 1.02):
                f.box(0, 0, 0, 4.0, 1.2, 4.4, K2, PLASTER); f.box(0, 1.2, -.9, 3.2, 3.6, 2.4, K2, PLASTER); f.box(0, 1.2, -1.7, 3.2, 8, .9, K2, PLASTER)
                for e in (-1, 1): f.loft([(e * .75, 1.3, 1.9), (e * .75, 1.5, 1.2), (e * .72, 3, 1.25), (e * .72, 4.6, 1.2), (e * .72, 4.9, .8)], [(.45, .25), (.5, .45), (.52, .52), (.6, .5), (.6, .5)], K, PLASTER, 12, fine=2); f.loft([(e * .72, 5.1, 1.0), (e * .72, 5.2, -.4)], [(.62, .5), (.66, .56)], K, PLASTER, 12); f.loft([(e * 1.55, 8.4, -.6), (e * 1.7, 7, -.5), (e * 1.3, 5.9, .2), (e * .85, 5.75, 1.0)], [.5, .42, .36, .26], K, PLASTER, 10, fine=2)
                f.loft([(0, 5.0, -.6), (0, 6.4, -.6), (0, 7.8, -.6), (0, 8.7, -.6)], [(1.1, .8), (1.05, .8), (1.45, .85), (1.0, .7)], K, PLASTER, 16, fine=2); f.box(0, 4.5, 1.36, .9, 1.0, .2, K3, PLASTER)
                if n_ == 1: f.rock(.4, 8.7, -.6, 1.5, .5, 1.3, K2, ROCK); f.rock(1.5, 0, 4.6, 3, 1.9, 2.4, K, ROCK, yaw=.6); f.rock(-1.4, 0, 5, 1.7, 1.1, 1.5, K3, ROCK)  # one lies broken, as it has since his own reign
                else:
                    f.loft([(0, 8.6, -.6), (0, 9.1, -.5), (0, 9.8, -.35), (0, 10.5, -.4), (0, 10.9, -.5)], [(.5, .5), (.62, .6), (.74, .72), (.7, .7), (.5, .5)], K3, PLASTER, 16, fine=3); [f.loft([(e * .5, 10.9, -.6), (e * 1.15, 10.2, -.7), (e * 1.15, 9.1, -.5), (e * .8, 8.3, .1)], [(.3, .3), (.34, .28), (.38, .24), (.26, .12)], K2, PLASTER, 8, fine=3) for e in (-1, 1)]; f.cyl(0, 10.8, -.55, .72, 1.5, K, PLASTER, 16, top=.86); f.loft([(0, 12.1, -.8), (0, 13.4, -.9)], [.42, .3], K, PLASTER, 12); f.loft([(0, 9.15, .25), (0, 8.4, .35)], [.18, .24], K2, PLASTER, 8)
                    [f.blob(e * .28, 10.0, .33, .1, '3a2418', PLAIN, .6) for e in (-1, 1)]; f.loft([(0, 10.0, .36), (0, 9.7, .52), (0, 9.62, .4)], [.07, .11, .06], K3, PLASTER, 6); f.loft([(-.24, 9.45, .3), (0, 9.42, .42), (.24, 9.45, .3)], [.05, .06, .05], K2, PLASTER, 6)
        [f.box(-11.5 + i * 1.1, 0, 6.6, .5, .7, .5, K2, STONE) for i in range(22) if abs(-11.5 + i * 1.1) > 1.5]
    for x, z, y in ((-3.6, -7.5, .35), (4.4, -8.4, -.3)): s.box(x, 0, z, 1.0, .7, 2.6, K2, STONE, yaw=y);
    for x, z, y in ((-3.6, -7.5, .35), (4.4, -8.4, -.3)):  # rams along the approach
        with s.push(x, .7, z, y): s.loft([(0, .35, -1.0), (0, .4, 0), (0, .5, .7)], [(.4, .36), (.38, .36), (.36, .42)], K, PLASTER, 12, fine=2); s.loft([(0, .85, .75), (0, 1.15, .95), (0, 1.0, 1.3)], [(.26, .28), (.25, .26), (.13, .13)], K3, PLASTER, 10, fine=2); [s.loft([(e * .2 + e * .12 * k / 12, 1.2 + .2 * sin(k * .45), .85 - .2 * cos(k * .45)) for k in range(13)], [.08 - .005 * k for k in range(13)], K2, PLASTER, 6) for e in (-1, 1)]; [s.loft([(e * .28, .12, .3), (e * .28, .1, 1.2)], [.13, .1], K, PLASTER, 8) for e in (-1, 1)]
    for x, z in ((-2.5, -3.6), (2.9, -4.2)): s.rod((x, 0, z), (x, 4.2, z), .05, 'a8602c', WOOD); cloth(s, x, 4.15, z, .5, 2.2, ('b5332a', '2a5f9a')[x > 0], .2, wave=.3, m=6, n=12)
    [man(s, x, 0, z, 1.72, 'f1e8d6', '9a6242', yaw=y, spear=2.4 if sp else 0, shield=.36 if sp else None, shcol='e6d2ac', pants='9a6242') for x, z, y, sp in ((-4.8, -5.2, .5, 1), (-6.4, -6.2, .5, 1), (3.7, -5.6, -.4, 1), (5.4, -6.4, -.5, 1), (-3.0, -5.8, .3, 0))]; [s.lathe(x, 0, -2.4, [(.16, 0), (.05, .1), (.045, .9), (.2, 1.05), (.22, 1.1)], 'd8aa48', METAL, 14) for x in (-1.9, 1.9)]
@stage
def Pericles(s, f):
    M = 'efe6d2'; r = f.rng; ROCKC = 'a89a84'  # from the Pnyx to the Acropolis
    crag(f, -9, -2, -47, 42, 11.4, 22, ROCKC, 26, 6, .1, smooth=False); f.box(-9, 6.6, -47, 33, 1.6, 15, 'b9ab94', STONE)
    f.temple(-4.6, 8.0, -48, 8.4, 16, 6.8, M, 'c9a48a', 8, 15, yaw=.5, cella='e2d6c0'); f.temple(-19.5, 7.8, -45, 7, 6, 4.6, M, 'c9a48a', 6, 4, yaw=.35); f.temple(-13.6, 8, -52, 4.6, 7, 4.4, M, 'c9a48a', 4, 6, yaw=.5); f.box(-13, 8, -45, 1.4, 1.4, 1.4, M, PLASTER); man(f, -13, 9.4, -45, 5.4, 'b98a3e', 'b98a3e', helm='d9aa58', spear=2.9, shield=.4, shcol='d9aa58', crest='b98a3e')
    for i in range(90): x = r.uniform(-40, 30); z = -20 - r.random() * 14; w = r.uniform(1.5, 3); h = r.uniform(1.3, 2.4); f.box(x, -1.2, z, w, h, w * 1.2, 'e2d2b6', PLASTER); f.gable(x, h - 1.2, z, w, .6, w * 1.2, 'b06a48', TILE)
    f.temple(8.5, -1, -30, 6, 12, 5, M, 'b06a48', 6, 11, yaw=1.0)
    for i in range(26): x = r.uniform(-34, 26); tree(f, x, -1.0, -18 - r.random() * 16, r.uniform(2.6, 4), ('7f8f68', '8f9f78', '6a7a56'), n=14, spread=.4) if i % 3 else f.tree(x, -1, -18 - r.random() * 12, 5, 'cypress')
    s.box(.2, 0, -3.4, 5.4, .3, 3.4, 'c9bda6', STONE); s.box(.4, .3, -3.9, 4.2, .3, 2.4, 'c9bda6', STONE); s.box(.6, .6, -4.2, 2.6, 1.1, 1.7, 'd2c7b0', STONE)
    for i in range(46): a = -1.25 + i * .034 * 1.6; R_ = 7 + (i * 7 % 5) * 1.1; x = sin(a) * R_ * 1.35 - 1.0; z = -cos(a) * R_ - 1.2; (abs(x) > 1.9) and man(s, x, -.35 - .05 * R_, z, r.uniform(1.6, 1.78), ('efe6d2', 'd8c8a8', 'b0603c', '6a8aa0', 'c9a86a')[i % 5], 'c8966c', yaw=atan2_(-x, -z - .0), cape=('efe6d2', '8a4a3a', '4a6a80')[i % 3] if i % 2 else None)
    [column(s, x, -.3, z, .34, h, M, 24, flutes=16) for x, z, h in ((-6.2, -9.6, 5.8), (-8.4, -10.4, 5.8), (5.8, -8.6, 5.8))]; s.box(-7.3, 5.5, -10, 3.4, .6, 1.0, M, PLASTER, yaw=.35)
    x, z = 4.4, -5.8; tree(s, x, 0, z, 4.8, ('7f8f68', '95a57e', '6a7a56', '88986f'), '7a6a56', 34, .36, .7, .36); s.box(-2.3, 0, -1.9, .8, .9, .8, 'd2c7b0', PLASTER); s.lathe(-2.3, .9, -1.9, [(.14, 0), (.24, .25), (.26, .5), (.12, .72), (.18, .8)], 'b5542c', PLASTER, 16); s.lathe(-2.3, 1.12, -1.9, [(.247, 0), (.262, .2)], '1c1714', PLASTER, 16)
@stage
def Leonidas(s, f):
    r = s.rng; K = ('6a625a', '7a7064', '5a5450')  # the Hot Gates: mountain on one hand, sea on the other
    for i, (x, z, w, h) in enumerate(((-9.5, -13, 10, 11), (-11, -22, 13, 16), (-12.5, -33, 16, 20), (-17, -46, 24, 25), (-7.4, -7.4, 4.4, 4.6), (-6.4, -18, 5, 6))):
        n = 15; R = 9; v = []; c = []
        for j in range(R + 1):
            t = j / R
            for q in range(n): a = tau * q / n; k = (1 - .72 * t ** 1.4) * r.uniform(.86, 1.12) * (1 + .1 * sin(4 * a + i)); v.append((x + sin(a) * w * .5 * k, -1 + h * t * r.uniform(.96, 1.04), z + cos(a) * w * .5 * k)); c.append(mix(K[(q + i) % 3], '5a6040', .35 if r.random() < .2 else 0))
        s.add(v, [(j * n + q, j * n + (q + 1) % n, j * n + n + (q + 1) % n, j * n + n + q) for j in range(R) for q in range(n)] + [tuple(range(R * n, R * n + n))], None, ROCK, cols=c)
    for j in range(5):  # the Phocian wall
        for i in range(17 - j): x = -7.4 + i * .86 + (j % 2) * .4; (i + j * 3) % 11 and s.box(x, j * .36, -6.6 + .3 * sin(i), .82, .38, .8, mix('8a7f70', '6f665a', r.random()), STONE, yaw=r.uniform(-.06, .06))
    for i in range(16): x = -7.2 + i * .98; abs(x - .1) > 1.3 and man(s, x, 0, -4.9 - .25 * abs(sin(i * 2)), 1.78, 'b98a3e', 'c08a64', yaw=.12, helm='b98a3e', crest='a81c20', cape='9c1a1e', spear=2.7, shield=.45, shcol='b98a3e', pants='b98a3e')
    for i in range(64): x = r.uniform(-7, 7); z = -1.4 - r.random() * 5; abs(x) > .9 and (s.rod((x, -.02, z), (x + r.uniform(-.1, .1), .7, z - .34), .009, 'b99a6a', WOOD), s.loft([(x, .6, z - .3), (x + .01, .78, z - .39)], [(.03, .006), (.025, .004)], 'e6dcc4', PLASTER, 4))
    for x, z, y in ((-1.9, -2.0, .5), (2.1, -2.5, -.7), (3.4, -3.5, .2)):
        with s.push(x, .1, z, y, 1, .5): s.lathe(0, 0, 0, [(.44, 0), (.42, .02), (.2, .1), (.001, .12)], ('8c1418', 'b98a3e')[x > 3], METAL, 28); s.box(0, .11, 0, .06, .02, .5, 'd9aa58', METAL)
    r2 = f.rng
    for i in range(34): x = 3 + r2.random() * 40; z = -34 - r2.random() * 40; boat(f, x, z, 5.5, 1.2, .6, '4a3024', y=-1.9, yaw=r2.uniform(-.3, .3), sail=('c9a86a', '8a3a4a')[i % 2], mast=4, rise=1.6)
    for i in range(70): x = -4 + r2.random() * 9 - 0; z = -30 - r2.random() * 14; man(f, x, -.6, z, 1.7, ('7a3a5a', '3a5a7a', 'c9963a', '8a4a2a')[i % 4], '9a6a48', helm='c9963a' if i % 3 == 0 else None, spear=2.6)
    [flag(f, x, -.6, z, 5, 1.8, 1.2, lambda u, v: 'e0b048' if abs(u - .5) + abs(v - .5) < .25 else '5a2a6a', .1) for x, z in ((-2, -31), (2.6, -33), (5, -31))]
@stage
def QinShiHuang(s, f):
    r = s.rng; T = ('8a6a52', '7a5c48', '96745a', '6f5648')  # the army under Mount Li
    def soldier(g, x, z, k, yaw=0): col = T[k % 4]; man(g, x, 0, z, 1.85, col, mix(col, 'b08a6c', .4), yaw=yaw, pants=mix(col, '3a2c24', .3)); g.blob(x + .03, 1.93, z - .02, .06, mix(col, '2a201c', .5), PLASTER); [g.box(x, 1.02 + .13 * j, z + .13, .36, .1, .06, mix(col, '4a3a30', .35 * (j % 2)), PLASTER, yaw=yaw) for j in range(4)]; k % 3 == 0 and (g.rod((x + .3, 0, z + .16), (x + .3, 2.7, z + .16), .018, '4a3424', WOOD), g.lathe(x + .3, 2.7, z + .16, [(.03, 0), (.035, .06), (.002, .3)], '7f9a7a', METAL, 5))
    def horse(g, x, z, col):
        with g.push(x, 0, z, 0, 1.0): g.loft([(0, 1.12, -.75), (0, 1.1, -.2), (0, 1.12, .4), (0, 1.3, .62)], [(.24, .27), (.23, .26), (.25, .29), (.18, .24)], col, PLASTER, 12, fine=2); g.loft([(0, 1.3, .6), (0, 1.75, .85), (0, 1.95, .95)], [(.14, .22), (.11, .16), (.09, .12)], col, PLASTER, 10, fine=2); g.loft([(0, 1.98, .92), (0, 1.86, 1.2), (0, 1.72, 1.36)], [.11, .1, .07], col, PLASTER, 8, fine=2); [g.loft([(e * .15, 1.0, zz), (e * .15, .5, zz + .03), (e * .15, 0, zz)], [.1, .055, .06], col, PLASTER, 7) for e in (-1, 1) for zz in (-.65, .45)]; g.loft([(0, 1.25, -.85), (0, .9, -1.05), (0, .6, -1.0)], [.06, .07, .02], mix(col, '2a201c', .4), PLASTER, 6, fine=2)
    lanes = (-9.8, -6.6, -3.4, 3.6, 6.8)
    for li, x0 in enumerate(lanes):
        for row in range(15):
            z = -3.6 - row * 1.35 - (1.6 if li in (2, 3) else 0); g = s if row < 5 else f
            if row in (4, 9) : [horse(g, x0 + q, z, T[(li + i) % 4]) for i, q in enumerate((-.75, 0, .75))]; continue
            if row in (5, 10): continue
            for q in (-.95, -.32, .32, .95): soldier(g, x0 + q, z, r.randrange(12))
    for x in (-8.2, -5.0, 5.2, -11.4, 8.4): s.box(x, 0, -16.5, .9, 1.3, 22, '9a7a5a', EARTH); [s.box(x, .1 + .28 * k, -5.5, .92, .02, .02, '6a5038', EARTH) for k in range(5)]
    for i in range(7): z = -4 - i * 3; s.box(-1.5, 5.0, z, 26, .42, .42, '4a3222', WOOD); [s.box(x, 0, z, .4, 5.0, .4, '6a2a1e', WOOD) for x in (-11.4, -5.0, 5.2, 8.4) for _ in (0,)]
    for i in range(26): s.box(-14 + i, 5.42, -13, .3, .2, 22, '3a281c', WOOD)
    [voussoirs(f, -1.4, 1.2, -26 - k * .01, 3.2 + k * .5, .5, .8, ('7a5a3e', '5a4230'), n=17, legs=1.2) for k in range(3)]; f.box(-1.4, 0, -27, 26, 8, .6, '6a4e38', EARTH); f.box(-1.4, 0, -26.6, 5.6, 4.0, .2, '1a1210')
    for q in (-1, 1): [s.box(-1.0 + q * 2.6 + .0, 0, -2.6 - k, .7, .24, .7, '8a7a66', STONE) for k in ()]; X = -.0 + q * 2.05; s.lathe(X - (0 if q > 0 else .1), 0, -2.2, [(.32, 0), (.14, .16), (.1, .9), (.34, 1.05), (.4, 1.3), (.36, 1.32)], '5f7a5e', METAL, 16); [s.loft([(X + cos(a) * .3, 1.1, -2.2 + sin(a) * .3), (X + cos(a) * .46, 1.45, -2.2 + sin(a) * .46)], [.03, .02], '7f9a7a', METAL, 5) for a in (0, 2.1, 4.2)]
    with s.push(-1.5, 0, -9.4, 0, 1.0):  # the bronze chariot
        [wheel(s, e * .95, .62, 0, .62, '7f8f6a', 20, pi / 2, .035) for e in (-1, 1)]; s.box(0, .6, 0, 1.5, .5, 1.3, '8a9a72', METAL); s.box(0, 1.1, -.35, 1.4, 1.0, .6, '7a8a66', METAL); s.lathe(0, 2.4, 0, [(1.3, 0), (1.25, .06), (.02, .32)], 'a8b088', METAL, 28); s.rod((0, 1.1, 0), (0, 2.45, 0), .035, '7f8f6a', METAL); [horse(s, -.9 + .6 * i, 2.3, '8f9a78') for i in range(4)]; man(s, 0, .7, .4, 1.6, '7f8f6a', '9aa880', pose='seat')
    [cloth(s, x, 4.9, -5.2, 1.0, 3.4, lambda u, v: 'b9974a' if abs(u - .5) > .43 or v > .95 or hypot((u - .5) * .3, v - .3) < .05 else '17131a', 0, wave=.08, turns=1) for x in (-7.2, 4.6)]
@stage
def Julius(s, f):
    r = s.rng; SH = 'a8242c'  # January, the bank of the Rubicon
    st = 'a89c88';
    with s.push(-6.2, 0, -10.5, .5): [voussoirs(s, x, -.5, 0, 1.5, .4, 2.6, ('b9ad98', '9a8f7c'), n=13) for x in (-2.2, 2.2)]; [s.add([(a, -.6, e * 1.3), (b, -.6, e * 1.3), (b, 1.7 - .14 * abs(b), e * 1.3), (a, 1.7 - .14 * abs(a), e * 1.3)], [(0, 1, 2, 3), (3, 2, 1, 0)], st, STONE, sheet=True) for e in (-1, 1) for a, b in ((-6.4, -3.9), (-.3, .3), (3.9, 6.4))]; s.loft([(-7, .9, 0), (-3.5, 1.45, 0), (0, 1.75, 0), (3.5, 1.45, 0), (7, .9, 0)], [(1.45, .18)] * 5, st, STONE, 8, fine=3); [s.loft([(-7, 1.35, e * 1.3), (-3.5, 1.9, e * 1.3), (0, 2.2, e * 1.3), (3.5, 1.9, e * 1.3), (7, 1.35, e * 1.3)], [(.13, .3)] * 5, 'b9ad98', STONE, 6, fine=3) for e in (-1, 1)]
    def legion(g, x, z, yaw=0, k=0):
        man(g, x, 0, z, 1.72, SH, 'c8966c', yaw=yaw, helm='a8adb0', pants='c8966c', spear=2.3, pose='stand')
        with g.push(x, 0, z, yaw): v = [(sin(a) * .42, .25 + 1.1 * j, .34 + cos(a) * .22) for j in (0, 1) for a in np.linspace(-.9, .9, 7)]; q = [(i, i + 1, i + 8, i + 7) for i in range(6)]; g.add(v, q, '9c1f26', PLASTER, sheet=True, smooth=True); g.add(v, [w[::-1] for w in q], '7a4a2a', PLASTER, sheet=True, smooth=True); g.blob(0, .8, .58, .1, 'd9aa58', METAL); g.box(0, .3, .57, .03, 1.0, .01, 'e0b048', METAL); g.box(0, .78, .55, .5, .03, .03, 'e0b048', METAL)
    for i in range(13): legion(s, -3.4 - i * .85, -4.8 - (i % 3) * 1.0 - i * .12, .25)
    for i in range(9): legion(s, 2.6 + i * .85, -5.4 - (i % 3) * 1.0, -.2)
    for i in range(110): legion(f, -24 + (i % 28) * 1.5 + r.uniform(-.1, .1), -19 - (i // 28) * 1.7, .1)
    def eagle(x, z, h=3.7):
        h = low(z, h) - .85
        s.rod((x, 0, z), (x, h, z), .035, '7a5030', WOOD, n=8); s.loft([(x, h + .02, z), (x, h + .25, z + .04), (x, h + .4, z + .1), (x, h + .4, z + .22)], [(.07, .07), (.12, .13), (.07, .07), (.02, .02)], 'f0c860', METAL, 10, fine=2); [s.loft([(x + e * .08, h + .25, z), (x + e * .32, h + .6, z - .02), (x + e * .5, h + .75, z - .04)], [(.12, .03), (.14, .025), (.02, .01)], 'f0c860', METAL, 8, fine=2) for e in (-1, 1)]; s.box(x, h - .12, z, .34, .12, .16, 'f0c860', METAL)
        cloth(s, x - .36, h - .35, z + .05, .72, .75, lambda u, v: 'f0c860' if v > .88 or abs(v - .5) < .16 and .16 < u < .84 and int(u * 14) % 2 else SH, 0, wave=.06, turns=1); s.rod((x - .4, h - .34, z + .05), (x + .4, h - .34, z + .05), .02, 'f0c860', METAL); [s.lathe(x, h - 1.4 - k * .28, z, [(.16, 0), (.17, .05), (.14, .1)], 'f0c860', METAL, 16) for k in range(3)]
    eagle(-2.5, -3.9, 4.6); eagle(-4.6, -5.0, 4.6); eagle(2.3, -4.6, 4.6)
    for i in range(22): x = -34 + i * 3.1 + r.uniform(-.8, .8); z = -30 - r.random() * 10; h = r.uniform(8, 12); f.loft([(x, -.3, z), (x, h * .5, z), (x, h, z)], [.2, .12, .02], '4a4038', WOOD, 7); [f.loft([(x, h * (.2 + .7 * k / 16), z), (x + cos(k * 2.4) * h * .06, h * (.3 + .7 * k / 16), z + sin(k * 2.4) * h * .06), (x + cos(k * 2.4) * h * .075, h * (.42 + .62 * k / 16), z + sin(k * 2.4) * h * .075)], [.05, .035, .008], '5a4e44', WOOD, 5) for k in range(17)]
    for i in range(6): x = -20 + i * 7.6; z = -25; f.box(x, 0, z, 3.4, 1.1, 3, 'c9b48e', PLASTER); f.gable(x, 1.1, z, 3.4, 1.3, 3, 'd8c49e', PLASTER);
    for i in range(80): x = r.uniform(-12, 11); z = -2 - r.random() * 7; abs(x) > 1.5 and s.loft([(x, 0, z), (x + .06, .5, z), (x + r.uniform(-.3, .3), r.uniform(.6, .95), z)], [(.012, .008), (.012, .006), (.002, .002)], ('a89a6a', '8a8456', 'c0b080')[i % 3], LEAF, 4)
    [crag(s, x, -.2, z, w, w * .45, w * .7, '8a8278', yaw=x) for x, z, w in ((-2.0, -2.0, .9), (2.4, -2.4, 1.2), (-5, -7.4, 1.6), (1.7, -8.0, 1.3))]
@stage
def Ezana(s, f):
    G = '8f918e'; G2 = '7c7f7d'; r = f.rng  # the stelae field at Aksum
    def stele(g, x, z, h, w, st, yaw=0, y=0, roll=0):
        h *= .7; w *= .86
        with g.push(x, y, z, yaw, 1, 0, roll):
            g.box(0, 0, 0, w * 1.9, .3, w * 1.5, 'a89f90', STONE); g.box(0, .3, 0, w, h - .3 - w * .9, w * .62, G, PLASTER, top=.78); W = w * .78; Y = h - w * .9; g.lathe(0, Y, 0, [(W * .52, 0), (W * .56, W * .3), (W * .44, W * .75), (W * .02, W * 1.05)], G, PLASTER, 20, sz=.5)
            for k in range(st):
                y0 = .3 + (h - .6 - w) * (k + .06) / st; q = 1 - .22 * (y0 / h); H = (h - w) / st
                if k == 0: g.box(0, y0, w * .31, w * .34, H * .72, .06, G2, PLASTER); g.lathe(0, y0 + H * .36, w * .345, [(.05, 0), (.05, .02)], '3a3a38', METAL, 10); g.box(0, y0 + H * .76, w * .305, w * .5, H * .06, .1, G2, PLASTER)
                else:
                    [g.box(e * w * .2 * q, y0 + H * .22, w * .31 * q, w * .22, H * .5, .05, '4a4c4a', PLASTER) for e in (-1, 1)]; [g.box(e * w * .2 * q, y0 + H * .44, w * .32 * q, w * .22, H * .04, .05, G, PLASTER) for e in (-1, 1)]
                [g.cyl(-w * .4 * q + i * w * .2 * q, y0 + H * .86, w * .31 * q, w * .045, .001 + w * .06, 'a0a29e', PLASTER, 8) for i in range(5)]; g.box(0, y0 + H * .97, 0, w * 1.02 * q, H * .05, w * .65 * q, G2, PLASTER)
    stele(s, -4.3, -13.5, 11.2, 1.7, 9, .15); stele(s, -9.4, -18, 13.2, 1.9, 10, .2); stele(f, 4.8, -22, 11.5, 1.7, 8, -.15); stele(f, -1.0, -27, 10, 1.5, 7, .05); stele(f, -16, -26, 9, 1.5, 6, .2, roll=.05); stele(f, 11, -30, 10, 1.6, 6, -.2)
    for i in range(22): x = r.uniform(-22, 18); z = -9 - r.random() * 20; h = r.uniform(1.2, 4); abs(x) > 2 and f.box(x, -.2, z, .6, h, .4, G2, ROCK, yaw=r.uniform(-.4, .4), top=.7)
    with s.push(5.6, .5, -8.4, .5, 1, 0, pi / 2 - .06): s.box(0, 0, 0, 1.3, 3.2, .9, G, PLASTER, top=.95); s.box(.1, 3.5, 0, 1.25, 2.6, .85, G, PLASTER, top=.9)
    f.box(-19, 0, -38, 14, 1.6, 11, 'a8937a', STONE); f.box(-19, 1.6, -38, 11, 5.4, 8, 'b9a284', STONE); [f.box(-19 - 5 + i * 1.1, 2.1 + 1.25 * j, -33.95, .3, .3, .4, '6a4a30', WOOD) for i in range(10) for j in range(4)]; [f.box(-21.5 + 2.5 * i, 2.8, -33.96, 1.0, 1.8, .1, DARK) for i in range(3)]; f.box(-19, 7, -38, 11.4, .5, 8.4, 'a8937a', STONE); f.rod((-19, 7.5, -36), (-19, 10, -36), .08, GOLD, METAL); f.rod((-19.7, 9.2, -36), (-18.3, 9.2, -36), .08, GOLD, METAL); f.stairs(-19, 0, -32.6, 6, 4, 1.6, 7, 'b9a284', STONE, 0)
    for x, z, w, h, d in ((-26, -84, 32, 15, 16), (4, -92, 26, 19, 16), (28, -82, 28, 14, 16), (-52, -92, 34, 18, 16), (52, -92, 32, 18, 16)):  # flat-topped ambas
        n = 22; v = []; c = []
        for j, (t, q) in enumerate(((0, 1.25), (.35, .95), (.42, .78), (.9, .7), (1, .66), (1.02, .4))):
            for i in range(n): a = tau * i / n; k = q * (1 + .13 * sin(3 * a + x) + .06 * r.uniform(-1, 1)); v.append((x + sin(a) * w / 2 * k, h * t - 2, z + cos(a) * d / 2 * k)); c.append(mix('6f7a5a', '8a7466', min(1, t * 1.6)))
        f.add(v, [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(5) for i in range(n)] + [tuple(range(5 * n, 6 * n))], None, ROCK, cols=c)
    tree(f, 14, 0, -18, 9, ('4f6f38', '5f7f42', '40602f'), '8a7a66', 30, .42, .6); tree(f, -26, 0, -22, 8, ('4f6f38', '5f7f42', '40602f'), '8a7a66', 30, .42, .6)
    [man(s, x, 0, z, 1.75, c, '6a4430', yaw=y, cape=cp, spear=sp, shield=.36 if sp else None, shcol='8a5a34') for x, z, c, cp, sp, y in ((-3.2, -5.0, 'f1e8d6', 'f1e8d6', 0, .5), (-4.3, -5.8, 'f1e8d6', '1f6a44', 0, .5), (3.2, -5.4, 'c9a24a', None, 2.6, -.4), (-6.6, -7.4, 'f1e8d6', None, 2.6, .5), (4.6, -6.6, 'f1e8d6', None, 2.6, -.5))]; s.rod((-3.0, 0, -5.0), (-3.0, 2.7, -5), .03, OAK, WOOD); s.lathe(-3.0, 2.45, -5.0, [(.85, 0), (.75, .16), (.02, .42)], 'c0282c', PLASTER, 20); s.lathe(-3.0, 2.3, -5.0, [(.87, 0), (.85, .16)], GOLD, PLASTER, 20)
@stage
def Dido(s, f):
    L = 'dcc7a0'; P = '6a1f5a'; r = f.rng  # Carthage: the round war harbour under the Byrsa
    cx, cz = -8, -34
    for i in range(44):
        a = tau * i / 44
        if sin(a) > .93: continue
        x, z = cx + cos(a) * 15, cz + sin(a) * 11; f.box(x + cos(a) * 1.4, -1.2, z + sin(a) * 1.4, 2.2, 3.6, 3.4, L, PLASTER, yaw=-a + pi / 2); column(f, x, -1.2, z, .26, 3.4, 'efe6d2', 12); f.box(x + cos(a) * .3, 2.2, z + sin(a) * .3, 2.3, .4, 1, 'efe6d2', PLASTER, yaw=-a + pi / 2); f.box(x + cos(a) * .7, -1.2, z + sin(a) * .7, 1.2, 2.4, .1, '3a2a26', PLAIN, yaw=-a + pi / 2)
    f.cyl(cx, -1.4, cz, 5.2, 1.0, L, STONE, 32); [column(f, cx + cos(a) * 4.6, -.4, cz + sin(a) * 3.6, .24, 3.0, 'efe6d2', 12) for a in np.linspace(0, tau, 18, False)]; f.cyl(cx, 2.6, cz, 5, .5, 'efe6d2', PLASTER, 32); f.box(cx, 3.1, cz, 3.2, 4.2, 3.2, L, PLASTER); merlons(f, cx, 7.3, cz + 1.5, 3.2, 'efe6d2', step=.7, h=.4, d=.3, code=PLASTER); f.cyl(cx, 7.3, cz, .8, 1.6, 'efe6d2', PLASTER, 16); f.dome(cx, 8.9, cz, .9, .7, P, PLASTER, 16)
    f.loft([(-36, 0, -62), (-16, 4.4, -60), (2, 6.4, -58), (20, 3.4, -60), (40, 0, -64)], [(9, 3), (11, 5), (12, 7), (11, 4), (8, 2)], '8a7a52', EARTH, 16, fine=4)
    for i in range(150): x = r.uniform(-34, 30); z = -47 - r.random() * 12; y = max(0, 11.5 - abs(x - 2) * .38) * (min(1, (-z - 47) / 11)); w = r.uniform(1.6, 3); h = r.uniform(2, 5); f.box(x, y - 1, z, w, h + 1, w, mix('e6d4b0', 'c9a878', r.random()), PLASTER); [f.box(x + e * w * .22, y + h * q, z + w / 2, .3, .5, .05, 'ffb860' if r.random() < .3 else DARK, GLOW if 0 else PLAIN) for e in (-1, 1) for q in (.3, .65)]
    f.temple(2, 13.0, -58, 8, 12, 7, 'efe6d2', 'a8583c', 6, 9, yaw=.1); f.box(2, 11.6, -58, 13, 1.6, 16, L, STONE)
    for x, z, y, sl in ((-12, -17, .2, P), (7.5, -19, -.15, 'a8324a'), (-14, -20, .3, P), (3.5, -28, 0, 'e6d2ac')): boat(f, x, z, 8.5, 1.9, .8, '5a3424', y=-1.3, yaw=y, sail=lambda u, v, c=sl: 'e0b048' if hypot(u - .5, v - .5) < .13 else c, mast=6, rise=2.0); f.blob(x + 4.3 * cos(y), .9, z - 4.3 * sin(y), .2, 'e6d2ac', PLASTER)
    for x in (-6.4, 3.7): column(s, x, 0, -3.2, .26, 4.4, 'efe6d2', 24, 'e0b048', flutes=16); [s.loft([(x + e * .3, 3.95, -3.2), (x + e * .55, 4.25, -3.2), (x + e * .35, 4.45, -3.2)], [.1, .11, .05], 'e0b048', METAL, 8, fine=2) for e in (-1, 1)]
    s.box(-2, 4.4, -3.2, 14, .6, .8, 'efe6d2', PLASTER); [s.box(-8.6 + i * .55, 4.55, -2.78, .32, .3, .05, (P, 'e0b048')[i % 2], PLASTER) for i in range(25)]
    for x, w, c in ((-6.1, 1.0, P), (3.4, -1.1, P), (-6.8, -1.0, 'a83a6a')): cloth(s, x, 4.4, -3.0, w, 4.0, c, 0, wave=.22, turns=2, m=18, n=14, sag=.2)
    s.box(-1.4, 0, -3.3, 10, .3, .3, 'efe6d2', PLASTER); s.box(-3.7, 0, -1.9, 1.7, .42, .75, '6a4426', WOOD); s.box(-3.7, .42, -1.9, 1.6, .12, .7, P, PLASTER); s.blob(-4.35, .66, -1.9, .24, 'e0b048', PLASTER, .6, 14); [pot(s, x, 0, z, q, c, b) for x, z, q, c, b in ((2.2, -2.2, .3, 'b5744a', P), (2.75, -2.5, .22, 'e6d2ac', 'a8324a'), (-2.2, -2.3, .2, 'e0b048', None))]; [s.loft([(2.2 + .05 * cos(k), .6, -2.2), (2.2 + .25 * cos(k * 2.4), 1.2, -2.2 + .25 * sin(k * 2.4)), (2.2 + .5 * cos(k * 2.4), 1.25 + .1 * (k % 3), -2.2 + .5 * sin(k * 2.4))], [(.02, .01), (.05, .01), (.005, .005)], ('4a7a3a', '6a9048')[k % 2], LEAF, 4) for k in range(12)]
@stage
def PedroII(s, f):
    r = s.rng  # Rio from the veranda of São Cristóvão
    def morro(x, z, w, h, d, col='5a6a5e', green=.5, ph=0.):
        n = 26; R = 14; v = []; c = []
        for j in range(R + 1):
            t = j / R
            for i in range(n): a = tau * i / n; q = cos(t * pi / 2) ** .62 * (1 + .09 * sin(3 * a + ph) + .04 * sin(7 * a + ph)); v.append((x + sin(a) * w * .5 * q, -1.5 + h * sin(t * pi / 2) ** .85, z + cos(a) * d * .5 * q)); g = max(0, 1 - t / max(.01, green)) + .4 * (t > .93) + .25 * max(0, sin(a * 3 + ph)); c.append(mix(col, '3a6a3c', min(1, g)))
        f.add(v, [(j * n + i, j * n + (i + 1) % n, j * n + n + (i + 1) % n, j * n + n + i) for j in range(R) for i in range(n)], None, ROCK, smooth=True, cols=c)
    morro(-8, -58, 10, 12.6, 10, '6d6a66', .3, 1); morro(-17.5, -56, 15, 6.6, 12, '5f6a5a', .75, 2); morro(9, -84, 34, 14, 14, '4f6a5a', 1.1, .4); morro(27, -80, 30, 17, 16, '4f665c', .8, 3); morro(-42, -84, 38, 17, 16, '4f6a5a', 1.1, 5); morro(-24, -100, 40, 15, 12, '5a7066', 1.1, 2)
    for i in range(80): x = r.uniform(-34, 26); z = -33 - r.random() * 8; w = r.uniform(1.4, 2.8); h = r.uniform(1.3, 2.6); f.box(x, -1, z, w, h + .6, w, ('f1e6d0', 'e8c890', 'd8a890', 'cfe0e0')[i % 4], PLASTER); f.hip(x, h - .4, z, w, .7, w, 'b0603c', TILE); f.box(x, h * .2, z + w / 2, .3, .6, .05, '3a4a4a')
    f.box(3, -1, -36, 3.6, 5, 5, 'f1e6d0', PLASTER); [(f.box(3 + e * 1.4, 4, -34.2, 1.2, 3, 1.2, 'f1e6d0', PLASTER), f.lathe(3 + e * 1.4, 7, -34.2, [(.7, 0), (.6, .5), (.02, 1.4)], '6a8a9a', PLASTER, 12)) for e in (-1, 1)]
    for x, z, y in ((-4, -26, .2), (6.6, -27, -.1), (-15, -29, .1)): boat(f, x, z, 6, 1.4, .6, '3a2a24', y=-1.75, yaw=y, sail='f4eee0', mast=5, lateen=True)
    for x, z, h in ((-7.4, -12, 3.6), (-10, -15.4, 4.4), (5.4, -13, 3.8), (8.6, -17, 4.8), (-13.4, -20, 5.6), (12.4, -21, 5.6)): palm(s, x, -.4, z, h, 18, .26, .0, True)
    M = 'f1ead8'; s.box(-1.5, 0, -3.5, 16, .14, .42, M, PLASTER); s.box(-1.5, .82, -3.5, 16, .13, .4, M, PLASTER); [s.lathe(-9.3 + i * .29, .14, -3.5, [(.08, 0), (.05, .06), (.105, .22), (.05, .5), (.045, .58), (.08, .68)], M, PLASTER, 10) for i in range(54)]; [s.box(x, 0, -3.5, .55, 1.0, .55, M, PLASTER) for x in (-5.4, -1.5, 3.2)]
    for x in (-5.4, 3.2): pot(s, x, 1.0, -3.5, .24, 'c9743e'); [s.loft([(x, 1.45, -3.5), (x + cos(a) * .3, 1.9, -3.5 + sin(a) * .3), (x + cos(a) * .7, 1.75, -3.5 + sin(a) * .7)], [(.03, .01), (.08, .01), (.006, .004)], ('3f7a3a', '5a9a48')[k % 2], LEAF, 5) for k, a in enumerate(np.linspace(0, tau, 14, False))]
    with s.push(-2.7, 0, -2.2):  # his telescope
        [s.rod((0, 1.1, 0), (cos(a) * .5, 0, sin(a) * .5), .03, '6a4426', WOOD) for a in (.4, 2.5, 4.6)]; s.blob(0, 1.15, 0, .07, 'd8aa48', METAL); s.rod((.5, .95, .35), (-.55, 1.75, -.4), .06, 'c9963a', METAL, .085, 16); s.rod((-.55, 1.75, -.4), (-.72, 1.88, -.52), .1, 'e0b850', METAL, .1, 16); s.rod((.5, .95, .35), (.62, .86, .44), .035, '2a2422', METAL, .04, 12)
    s.box(2.4, 0, -2.0, 1.1, .74, .7, '5a3220', WOOD); s.box(2.4, .74, -2.0, 1.3, .05, .85, '6a3c26', WOOD); books(s, 2.1, .79, -2.0, 5); books(s, 2.75, .79, -1.95, 3, .5); s.lathe(2.75, 1.0, -2.0, [(.07, 0), (.02, .04), (.02, .1)], 'c9963a', METAL, 10); s.blob(2.75, 1.27, -2.0, .16, '5a8aa0', PLASTER, 1, 16); s.box(2.1, 1.08, -1.9, .3, .16, .2, '6a4426', WOOD); s.lathe(2.1, 1.24, -1.9, [(.02, 0), (.02, .08), (.05, .14)], '1c1714', METAL, 10)
    with s.push(-1.5, .98, -3.5, .55, 1.15):  # a blue and yellow macaw on the rail
        B, Y_ = '2a62b8', 'e2a92c'
        s.loft([(0, .06, -.07), (0, .16, 0), (0, .3, .04), (0, .42, .035), (0, .5, .04), (0, .57, .055), (0, .615, .04)], [(.035, .035), (.075, .07), (.09, .085), (.07, .068), (.062, .066), (.058, .062), (.02, .02)], B, FUR, 14, fine=3); s.loft([(0, .1, .035), (0, .19, .07), (0, .3, .1), (0, .4, .085), (0, .48, .085)], [(.05, .04), (.072, .05), (.08, .05), (.058, .044), (.03, .025)], Y_, FUR, 10, fine=3); s.loft([(0, .56, .1), (0, .605, .075), (0, .625, .02)], [(.036, .016), (.04, .02), (.02, .01)], '3f8a5a', FUR, 8, fine=2)
        for e in (-1, 1):
            s.loft([(e * .068, .44, .03), (e * .095, .3, 0), (e * .072, .12, -.09), (e * .03, -.06, -.16)], [(.025, .05), (.026, .075), (.02, .055), (.006, .018)], '1f4fa4', FUR, 9, fine=3); [s.loft([(e * (.088 - .008 * k), .3 - .07 * k, .02 - .035 * k), (e * (.07 - .01 * k), .16 - .07 * k, -.06 - .035 * k)], [(.012, .03), (.004, .01)], ('2f74cc', '1a4590')[k % 2], FUR, 6, fine=2) for k in range(4)]
            s.blob(e * .046, .545, .092, .026, 'f0ebe0', PLASTER, .9, 9); s.blob(e * .061, .555, .096, .0095, 'e8c860', METAL, 1, 8); s.blob(e * .067, .555, .098, .0055, '100c0a', METAL, 1, 6); s.loft([(e * .03, .07, .02), (e * .032, .02, .045), (e * .032, -.012, .06)], [.014, .012, .008], '3a3636', PLASTER, 6)
            s.loft([(e * .014, .09, -.09), (e * .016, -.16, -.17), (e * .008, -.46, -.23)], [(.02, .008), (.02, .007), (.004, .003)], (B, '2f74cc')[e > 0], FUR, 7, fine=3)
        s.loft([(0, .575, .1), (0, .578, .15), (0, .54, .185), (0, .49, .18)], [(.03, .032), (.03, .032), (.018, .02), (.003, .004)], '1a1718', METAL, 10, fine=3); s.loft([(0, .51, .1), (0, .5, .135), (0, .515, .16)], [(.022, .014), (.02, .012), (.006, .004)], '1a1718', METAL, 8, fine=2)
@stage
def Attila(s, f):
    r = s.rng; r2 = f.rng  # the wagon camp before a burning city
    f.box(-10, 0, -58, 40, 5, 2, '3a302c', STONE); merlons(f, -10, 5, -57.4, 40, '3a302c', step=1.4); [tower(f, x, -57, 4, h, '453832', step=1) for x, h in ((-30, 8), (-20, 7), (-12, 10), (-3, 7.4), (6, 8.6))]
    for i in range(40): x = -28 + r2.random() * 36; z = -62 - r2.random() * 10; w = r2.uniform(2, 4); h = r2.uniform(5, 9); f.box(x, 0, z, w, h, w, '2a2220', STONE); [f.box(x + e * w * .25, h * .72, z + w / 2, .7, 1.1, .1, 'ff7a24', GLOW) for e in (-1, 1)]; [f.rod((x - w / 2, h, z), (x + w * .1, h + 1.8, z), .15, '1c1614', WOOD) for _ in (0,)]
    f.box(-9, 0, -64, 5, 11, 5, '332a28', STONE); f.lathe(-9, 11, -64, [(3.2, 0), (.2, 5)], '221a18', TILE, 8); [f.box(-9 + e, 8, -61.4, .9, 1.8, .1, 'ff8a30', GLOW) for e in (-1.1, 1.1)]
    def wagon(g, x, z, yaw, k=1., c='c9b48e'):
        with g.push(x, 0, z, yaw, k):
            [wheel(g, a, .6, e * 1.0, .6, '4a3222', 10, 0, .06) for a in (-1.1, 1.1) for e in (-1, 1)]; g.box(0, .75, 0, 3.6, .16, 1.9, '6a4a30', WOOD); [g.box(0, .9 + .2 * j, e * .95, 3.6, .15, .06, '7a5636', WOOD) for j in range(3) for e in (-1, 1)]
            g.lathe(0, .9, 0, [(1.35, 0), (1.35, 1.0), (.7, 1.6), (.25, 1.75)], c, FUR, 20, sx=1.2, sz=.85); [g.lathe(0, 1.2 + .4 * j, 0, [(1.37, 0), (1.37, .09)], ('8a2a20', '3a2a20')[j % 2], PLASTER, 20, sx=1.2, sz=.85) for j in range(2)]; g.rod((1.9, .8, 0), (3.6, .5, 0), .06, '4a3222', WOOD)
    wagon(s, -5.6, -8.6, .35); wagon(s, 5.2, -9.4, -.3, 1., 'b0986a'); wagon(s, -11, -13, .2); wagon(f, 2.4, -17, .1); wagon(f, -17, -20, .3); wagon(f, 11, -18, -.2); wagon(f, -7, -23, 0)
    def rider(g, x, z, yaw, k=0):
        with g.push(x, 0, z, yaw, .95):
            col = ('4a3626', '6a4a30', '2a221e', '8a7a66')[k % 4]; g.loft([(0, 1.08, -.8), (0, 1.05, -.2), (0, 1.08, .4), (0, 1.25, .65)], [(.23, .26), (.22, .25), (.24, .28), (.16, .22)], col, FUR, 10, fine=2); g.loft([(0, 1.25, .6), (0, 1.65, .95), (0, 1.75, 1.08)], [(.12, .2), (.1, .15), (.08, .11)], col, FUR, 8, fine=2); g.loft([(0, 1.78, 1.02), (0, 1.62, 1.3), (0, 1.48, 1.44)], [.1, .09, .06], col, FUR, 8, fine=2); [g.loft([(e * .14, 1.0, zz), (e * .14, .5, zz + d), (e * .14, 0, zz + d * .4)], [.1, .05, .055], col, FUR, 6) for e, zz, d in ((-1, -.68, .06), (1, -.68, -.1), (-1, .48, .16), (1, .48, 0))]; g.loft([(0, 1.2, -.9), (0, .85, -1.15), (0, .4, -1.1)], [.05, .08, .02], '1c1614', FUR, 6, fine=2); man(g, 0, .86, -.05, 1.62, ('6a3a26', '4a4a3a', '7a5a34')[k % 3], '9a6a48', pose='kneel', helm=('4a3626', IRON)[k % 2], spear=2.6 if k % 2 else 0, cape='3a2c22')
    [rider(s, x, z, y, k) for k, (x, z, y) in enumerate(((-3.6, -6.4, .7), (3.4, -6.2, -.8), (-8.4, -7.6, .9), (7.6, -7.4, -.9)))]; [rider(f, -26 + i * 2.5 + r2.uniform(-.6, .6), -26 - r2.random() * 6, r2.uniform(-.5, .5), i) for i in range(20)]
    for x, z in ((-2.1, -2.8), (2.5, -3.2), (-6.6, -5.4)): s.rod((x, 0, z), (x, 4.0, z), .04, '4a3222', WOOD); s.lathe(x, 3.5, z, [(.2, 0), (.22, .06), (.04, .2)], 'c9963a', METAL, 14); s.blob(x, 4.12, z + .04, .13, 'e0d4b8', PLASTER, 1.1, 10); [s.loft([(x + cos(a) * .18, 3.5, z + sin(a) * .18), (x + cos(a) * .24 + .12, 3.0, z + sin(a) * .24), (x + cos(a) * .16 + .34, 2.4, z + sin(a) * .16)], [.03, .036, .004], ('8a2a20', '1c1614', '5a3a26')[k % 3], FUR, 5, fine=2) for k, a in enumerate(np.linspace(0, tau, 18, False))]
    [s.rod((-2.9 + .16 * cos(a) + r.uniform(-.7, .7), .12 + .12 * j, -4.2 + .16 * sin(a) + r.uniform(-.7, .7)), (-2.9 + r.uniform(-.8, .8), .16 + .12 * j, -4.2 + r.uniform(-.8, .8)), .06, '4a3626', WOOD) for j in range(5) for a in np.linspace(0, tau, 8, False)]; [s.blob(2.0 + .3 * i, .12, -2.0 - .2 * (i % 2), .13, 'd8ccb0', PLASTER, .9, 9) for i in range(3)]
@stage
def JohnII(s, f):
    ST = 'd8c6a0'; r = s.rng  # the map room over the Tagus
    for x in (-8.6, -5.0, -1.4, 3.6): s.box(x, 0, -4.4, .8, .5, .8, ST, PLASTER); [s.loft([(x + cos(t * 5 + e) * .13, .5 + 2.5 * t, -4.4 + sin(t * 5 + e) * .13) for t in np.linspace(0, 1, 15)], [.13] * 15, (ST, 'c9b48a')[int(e) % 2], PLASTER, 8) for e in (0, 2.1, 4.2)]; s.lathe(x, 3.0, -4.4, [(.28, 0), (.32, .1), (.28, .2), (.46, .5)], ST, PLASTER, 8); s.box(x, 3.5, -4.4, .9, .2, .8, ST, PLASTER); [s.blob(x + cos(a) * .34, 3.3, -4.4 + sin(a) * .34, .08, 'c9b48a', PLASTER) for a in np.linspace(0, tau, 8, False)]
    for a, b in ((-8.6, -5), (-5, -1.4), (-1.4, 3.6)): w = b - a; X = (a + b) / 2; R_ = w / 2 - .42; arcwall(s, X, 3.7, -4.4, w, 3.6, .6, R_, 0, ST, point=.15); voussoirs(s, X, 3.7, -4.06, R_, .16, .12, ('c9b48a',), n=22, point=.15); voussoirs(s, X, 3.7, -4.06, R_ + .2, .07, .1, (ST,), n=22, point=.15); [s.blob(X - cos(q) * (R_ + .1), 3.7 + sin(q) * (R_ + .1) * (1 + .15 * (1 - abs(cos(q)))), -3.98, .09, 'b9a478', PLASTER) for q in np.linspace(.15, pi - .15, 13)]
    s.box(-2.4, 0, -4.4, 12, .75, .4, ST, PLASTER); s.box(-2.4, .75, -4.4, 12, .1, .6, 'c9b48a', PLASTER); s.box(-11, 0, -2, .6, 8, 6, ST, STONE); s.box(6.6, 0, -4.2, 5.4, 8, .8, ST, STONE)
    s.box(6.0, 1.2, -3.74, 3.0, 2.0, .06, '6a4426', WOOD); n, m = 48, 30; v = []; c = []  # a painted chart on the wall
    for j in range(m + 1):
        for i in range(n + 1): u, t = i / n, j / m; land = sin(u * 9) * .22 + sin(u * 4 + t * 7) * .24 + .2 * sin(t * 12 + u * 3); v.append((4.62 + 2.76 * u, 1.3 + 1.8 * t, -3.69)); c.append(hexcol('b98a4a' if land > .2 else 'e8d8ac' if land < .14 else '5a3a20'))
    s.add(v, [(j * (n + 1) + i, j * (n + 1) + i + 1, (j + 1) * (n + 1) + i + 1, (j + 1) * (n + 1) + i) for j in range(m) for i in range(n)], None, PLASTER, cols=c, sheet=True)
    s.box(-3.5, .72, -2.2, 3.0, .1, 1.3, '5a3420', WOOD); [s.lathe(-3.5 + a * 1.3, 0, -2.2 + b * .5, [(.08, 0), (.05, .1), (.1, .35), (.05, .6), (.08, .72)], '5a3420', WOOD, 10) for a in (-1, 1) for b in (-1, 1)]; s.box(-3.4, .82, -2.1, 1.9, .012, .95, 'ecdcb0', PLASTER, yaw=.05); [s.rod((-3.4 + cos(a) * .02, .835, -2.1), (-3.4 + cos(a) * .85, .835, -2.1 + sin(a) * .42), .004, ('8a2a20', '2a5a3a')[k % 2], PLAIN, n=4) for k, a in enumerate(np.linspace(0, tau, 16, False))]; [s.blob(-3.4 + r.uniform(-.7, .7), .835, -2.1 + r.uniform(-.35, .35), r.uniform(.06, .16), 'b98a4a', PLASTER, .08, 8) for _ in range(9)]; [s.rod((-4.8 + .1 * i, .88, -2.6), (-4.6 + .1 * i, .88, -1.8), .04, 'e2cf9c', PLASTER, n=10) for i in range(4)]; candle(s, -2.2, .82, -2.5, .26, .022); candle(s, -2.05, .82, -2.4, .18, .022)
    s.lathe(-2.6, 0, -3.1, [(.3, 0), (.05, .1), (.05, .8)], '5a3420', WOOD, 12); s.blob(-2.6, 1.28, -3.1, .42, 'c9b078', PLASTER, 1, 24); [s.blob(-2.6 + .4 * sin(a) * cos(b), 1.28 + .4 * sin(b), -3.1 + .4 * cos(a) * cos(b), .1, '7a8a4a', PLASTER, .5) for a, b in ((.2, .3), (-.5, -.1), (.6, -.4), (-.2, .7), (.9, .2), (-.9, .4))]; s.loft([(-2.6 + cos(a) * .47, 1.28 + sin(a) * .47, -3.1) for a in np.linspace(0, tau, 33)], [(.03, .015)] * 33, 'd8aa48', METAL, 6); s.loft([(-2.6 + cos(a) * .48, 1.28, -3.1 + sin(a) * .48) for a in np.linspace(0, tau, 33)], [(.015, .03)] * 33, 'd8aa48', METAL, 6)
    s.cyl(2.7, 0, -3.0, .24, 2.1, 'e0d2b0', PLASTER, 16, top=.22); s.box(2.7, 2.1, -3.0, .6, .55, .42, 'e0d2b0', PLASTER); s.box(2.7, 2.2, -2.78, .3, .32, .03, '2a4a8a', PLASTER); [s.dot(2.7 + dx, 2.36 + dy, -2.76, .035, 'f1ead8', PLASTER) for dx, dy in ((0, 0), (.08, 0), (-.08, 0), (0, .09), (0, -.09))]; s.box(2.7, 2.65, -3.0, .13, .75, .12, 'e0d2b0', PLASTER); s.box(2.7, 3.0, -3.0, .55, .13, .12, 'e0d2b0', PLASTER)
    cross = lambda u, v: 'b5232c' if (abs(u - .5) < .1 and .14 < v < .86) or (abs(v - .5) < .1 and .14 < u < .86) else 'f1e8d2'
    for x, z, k, y in ((-4.6, -19, 1., .3), (-11.5, -26, 1.1, .15), (4.2, -24, 1., -.25), (-2, -36, 1.2, .1), (10, -36, 1.2, 0)):
        with f.push(x, -2.4, z, y, k): boat(f, 0, 0, 10, 3, 1.6, '5a3a26', rise=.7, trim='8a5a34'); f.box(-3.6, 1.7, 0, 2.6, 1.3, 2.2, '6a4430', WOOD); [f.rod((mx, 1, 0), (mx, h, 0), .1, OAK, WOOD) for mx, h in ((-2.6, 7), (.6, 9.4), (3.4, 7.4))]; cloth(f, -1.1, 8.8, .15, 3.4, 4.4, cross, 0, wave=.03, turns=.5, m=20, n=20); cloth(f, 2.3, 7.0, .15, 2.4, 3.2, cross, 0, wave=.03, turns=.5, m=20, n=20); cloth(f, -3.6, 6.6, .1, 2.0, 2.8, 'e6dcc0', 0, wave=.03, turns=.5); [f.rod((mx, h, 0), (e * 4.6, 1.8, 0), .02, OAK, PLAIN) for mx, h, e in ((-2.6, 7, -1), (3.4, 7.4, 1))]; cloth(f, .6, 10.0, 0, 1.4, .5, 'b5232c', 0, fork=.3)
    r = f.rng; f.loft([(-46, -1, -66), (-22, 3, -62), (0, 1.6, -64), (22, 4, -64), (46, 0, -68)], [(9, 3), (11, 5), (11, 4), (11, 6), (9, 3)], '7a7a50', EARTH, 14, fine=4); [(f.box(x := r.uniform(-34, 34), (y := r.uniform(1, 6)), z := -56 - y * .7, w := r.uniform(1.4, 2.8), 2, w, ('f1e6d0', 'e6cfa8')[i % 2], PLASTER), f.hip(x, y + 2, z, w, .7, w, 'b0603c', TILE)) for i in range(90)]; [tower(f, x, -61, 3, 5, 'c9b48a', y=6.5) for x in (-25, -20, -15)]; f.box(-20, 6.5, -61.4, 10, 3.6, 1, 'c9b48a', STONE)
@stage
def William(s, f):
    r = f.rng; BR = '9a5238'  # Leiden, 1574: the dykes cut, the fleet of beggars on the fields
    def mill(g, x, z, h, a0, y=0):
        with g.push(x, y, z, .25):
            g.lathe(0, 0, 0, [(h * .24, 0), (h * .2, h * .22), (h * .13, h * .72)], '5a4634', THATCH, 8, smooth=False); g.lathe(0, 0, 0, [(h * .25, 0), (h * .235, h * .16)], BR, STONE, 8, smooth=False); g.lathe(0, h * .72, 0, [(h * .15, 0), (h * .13, h * .1), (h * .02, h * .2)], '4a3a2c', THATCH, 10); g.lathe(0, h * .2, 0, [(h * .3, 0), (h * .3, h * .02)], OAK, WOOD, 12); g.box(0, .1, h * .235, h * .09, h * .15, .1, '2f5a3a', WOOD); g.box(0, h * .42, h * .165, h * .05, h * .06, .08, 'f1ead8', PLASTER)
            Y = h * .8; g.moving(TURN, Y / 16, .1); L = h * .5
            for k in range(4):
                a = a0 + k * pi / 2; c, q = cos(a), sin(a); P = lambda u, w: (c * u - q * w, Y + q * u + c * w, h * .2); g.rod(P(0, 0), P(L, 0), h * .012, OAK, WOOD); [g.rod(P(L * (.18 + .8 * i / 12), 0), P(L * (.18 + .8 * i / 12), h * .09), h * .004, OAK, WOOD, n=4) for i in range(13)]; [g.rod(P(L * .18, w), P(L * .98, w), h * .004, OAK, WOOD, n=4) for w in (h * .045, h * .09)]; g.add([P(L * .2, .02), P(L * .97, .02), P(L * .97, h * .085), P(L * .2, h * .085)], [(0, 1, 2, 3), (3, 2, 1, 0)], 'd8c49a', PLASTER, sheet=True)
            g.still(); g.rod((0, Y, 0), (0, Y, h * .22), h * .02, OAK, WOOD)
    mill(s, -5.6, -21, 8.2, .4, -.2); mill(f, 6.6, -28, 9, 1.0, -.2); mill(f, -20, -31, 10, .1, -.2); mill(f, 16, -40, 10, .7, -.2)
    for i in range(46): x = -30 + i * 1.35 + r.uniform(-.2, .2); z = -50 - r.random() * 3; w = r.uniform(1.4, 2.0); h = r.uniform(2.6, 4.6); f.box(x, -.3, z, w, h, 3, (BR, '8a4a3a', 'b0785a', '7a4a3a')[i % 4], PLASTER); [f.box(x, h - .3 + .32 * k, z + 1.3, w * (1 - .24 * k), .34, .3, (BR, 'b0785a')[i % 2], PLASTER) for k in range(4)]; f.gable(x, h - .3, z, w, 1.1, 3, '5a3a30', TILE); [f.box(x + e * w * .22, h * q, z + 1.52, .24, .4, .05, 'e6dcc4' if r.random() < .2 else '2a2422') for e in (-1, 1) for q in (.25, .55)]
    with f.push(-9, -.3, -56): f.box(0, 0, 0, 14, 7, 6, 'a88a70', STONE); f.gable(0, 7, 0, 6, 4, 14, '4a4a50', TILE, yaw=pi / 2); f.box(7.5, 0, 0, 4, 12, 4, 'b0947a', STONE); f.lathe(7.5, 12, 0, [(2.3, 0), (1.5, 1.6), (1.3, 3.4), (1.7, 3.6), (.6, 5.4), (.03, 10)], '4a4a52', TILE, 8, smooth=False); [f.box(-5.6 + 2.2 * i, 1.6, 3.02, .9, 4, .1, '3a4450') for i in range(6)]
    f.box(-4, -.4, -48, 70, 1.6, 1.4, 'a07a60', STONE); [f.cyl(x, -.4, -47.4, 1.5, 3.2, 'a07a60', STONE, 14) for x in (-32, -16, 2, 18)]; [f.lathe(x, 2.8, -47.4, [(1.8, 0), (.03, 2.4)], '4a4a52', TILE, 14) for x in (-32, -16, 2, 18)]
    prince = lambda u, v: ('e07818', 'f1ead8', '2a4a8a')[min(2, int(v * 3))]
    for x, z, y in ((-13, -17, .25), (9.5, -20, -.2), (-17, -25, .15), (13, -29, .1), (-1.5, -36, 0)): boat(f if z < -20 else s, x, z, 7.5, 2.1, .8, '4a3626', y=-.8, yaw=y, sail='b0643a' if z % 2 else 'e0d2b0', mast=5.6, rise=.6, lateen=True); flag(f if z < -20 else s, x - 3 * cos(y), 0, z + 3 * sin(y), 2.6, 1.3, .8, prince, .1)
    flag(s, -2.2, 0, -2.7, 4.3, 2.1, 1.4, prince, .12, wave=.1, m=20, n=12)
    for x0, x1, z in ((-14, -1.8, -5.2), (2.4, 12, -5.6)): [s.rod((x, -.5, z + .1 * sin(x)), (x, .55, z + .1 * sin(x)), .07, '4a3c30', WOOD) for x in np.arange(x0, x1, .8)]; s.rod((x0, .4, z), (x1, .4, z), .05, '5a4a3a', WOOD)
    for i in range(150): x = r.uniform(-13, 12); z = -3.2 - r.random() * 3; abs(x) > 1.4 and s.loft([(x, -.2, z), (x + .04, .5, z), (x + r.uniform(-.25, .25), r.uniform(.7, 1.2), z)], [(.012, .008), (.014, .006), (.002, .002)], ('7a8a4a', '9a9858', '5f7a40')[i % 3], LEAF, 4)
    s.loft([(3.4, 0, -4.4), (3.5, 1.1, -4.4), (3.2, 1.9, -4.4)], [.32, .3, .36], '5a4a38', WOOD, 12, fine=2); [s.loft([(3.2, 1.9, -4.4), (3.2 + cos(a) * .5, 3.0, -4.4 + sin(a) * .5), (3.2 + cos(a) * 1.0, 4.3 + .4 * sin(a * 3), -4.4 + sin(a) * 1.0)], [.05, .03, .006], '7a6a48', WOOD, 5, fine=2) for a in np.linspace(0, tau, 26, False)]
    [man(s, x, 0, z, 1.76, c, 'd0a080', yaw=y, helm=h, spear=sp, pants='3a3430') for x, z, c, h, sp, y in ((-3.4, -4.0, '3a3a44', IRON, 3.2, .5), (-4.6, -4.4, '6a4a34', IRON, 3.2, .6), (2.4, -3.8, '4a5040', DARK, 0, -.5))]; s.box(-1.75, 0, -1.8, .7, .62, .6, '5a3a26', WOOD); s.box(-1.75, .62, -1.8, .5, .02, .36, 'f1e6cc', PLASTER, yaw=.2); s.box(-1.9, .64, -1.75, .1, .05, .1, 'b5232c', PLASTER)

# ---- the first roster, each on ground of their own
def horse(s, x, z, col, yaw=0., k=1., y=0, mane='241a15', rider=None, cloth_=None, head=1.):
    with s.push(x, y, z, yaw, k):
        s.loft([(0, 1.12, -.75), (0, 1.1, -.2), (0, 1.12, .4), (0, 1.3, .62)], [(.24, .27), (.23, .26), (.25, .29), (.18, .24)], col, PLASTER, 12, fine=2); s.loft([(0, 1.3, .6), (0, 1.75, .85), (0, 1.95, .95)], [(.14, .22), (.11, .16), (.09, .12)], col, PLASTER, 10, fine=2); s.loft([(0, 1.98, .92), (0, 1.86, 1.2), (0, 1.72, 1.36)], [.11, .1, .07], col, PLASTER, 8, fine=2)
        [s.loft([(e * .15, 1.0, zz), (e * .15, .5, zz + .03), (e * .15, .08, zz), (e * .15, 0, zz + .02)], [.1, .055, .045, .065], col if e * zz > 0 else mix(col, mane, .25), PLASTER, 7) for e in (-1, 1) for zz in (-.65, .45)]; s.loft([(0, 1.25, -.9), (0, .95, -1.08), (0, .5, -1.04)], [(.06, .06), (.09, .07), (.02, .02)], mane, FUR, 7, fine=2)
        s.loft([(0, 1.45, .52), (0, 1.9, .74), (0, 2.1, .92)], [(.03, .1), (.04, .12), (.03, .05)], mane, FUR, 6, fine=2); [s.loft([(e * .05, 2.02, .9), (e * .07, 2.16, .9)], [.03, .004], col, PLASTER, 5) for e in (-1, 1)]
        for e in (-1, 1): s.blob(e * .082, 1.98, 1.02, .018, '1a100c', METAL, 1, 9); s.blob(e * .035, 1.72, 1.36, .012, '1a100c', PLAIN, 1, 7); [s.lathe(e * .15, 0, zz + .02, [(.07, 0), (.066, .03), (.05, .075)], '2a221c', PLAIN, 9) for zz in (-.65, .45)]
        s.loft([(-.075, 1.83, 1.19), (0, 1.9, 1.24), (.075, 1.83, 1.19)], [.009] * 3, '4a2c1c', PLASTER, 5)
        if cloth_: s.loft([(0, 1.1, -.35), (0, 1.12, .2)], [(.275, .31), (.275, .31)], cloth_, PLASTER, 14)
        if rider: man(s, 0, .92, -.05, 1.7, rider[0], rider[1], pose='seat', helm=rider[2] if len(rider) > 2 else None, spear=rider[3] if len(rider) > 3 else 0)
def elephant(s, x, z, k=1., yaw=0., rug_=None, col='7d766e'):
    with s.push(x, 0, z, yaw, k):
        s.loft([(0, 1.9, -1.5), (0, 2.0, -.6), (0, 1.95, .5), (0, 2.05, 1.1)], [(.6, .75), (.85, .95), (.82, .9), (.55, .65)], col, PLASTER, 16, fine=3); s.loft([(0, 2.3, 1.1), (0, 2.45, 1.6), (0, 2.1, 2.0)], [(.5, .6), (.48, .55), (.26, .3)], col, PLASTER, 14, fine=2); s.loft([(0, 2.1, 1.95), (0, 1.5, 2.25), (0, .8, 2.2), (.1, .4, 2.4)], [.24, .17, .12, .07], col, PLASTER, 10, fine=3)
        [s.loft([(e * .45, 1.6, zz), (e * .47, .8, zz), (e * .47, 0, zz + .04)], [.34, .25, .27], mix(col, '4a443e', .2), PLASTER, 10, fine=2) for e in (-1, 1) for zz in (-1.1, .75)]; [s.loft([(e * .45, 2.7, 1.25), (e * 1.0, 2.4, 1.05), (e * .85, 1.7, 1.15)], [(.05, .3), (.04, .5), (.02, .2)], mix(col, '8a6a60', .25), PLASTER, 8, fine=2) for e in (-1, 1)]; [s.loft([(e * .25, 1.9, 2.0), (e * .34, 1.6, 2.5), (e * .3, 1.75, 2.95)], [.07, .055, .008], 'efe6cf', PLASTER, 7, fine=2) for e in (-1, 1)]
        if rug_: s.loft([(0, 2.0, -.7), (0, 2.02, .35)], [(.93, 1.02), (.93, 1.0)], rug_[0], PLASTER, 18); s.box(0, 2.95, -.2, 1.2, .5, 1.1, rug_[1], WOOD); s.lathe(0, 4.3, -.2, [(.9, 0), (.02, .5)], rug_[0], PLASTER, 12); [s.rod((e * .5, 3.4, -.2 + q * .45), (e * .5, 4.4, -.2 + q * .45), .03, GOLD, METAL) for e in (-1, 1) for q in (-1, 1)]
def ger(s, x, z, w, h, col='ece6d8', band='2f5d86', yaw=0, y=0):
    with s.push(x, y, z, yaw): s.lathe(0, 0, 0, [(w * .5, 0), (w * .51, h * .5), (w * .3, h * .82), (w * .1, h * .95)], col, PLASTER, 28); s.lathe(0, h * .93, 0, [(w * .12, 0), (w * .1, h * .08), (.01, h * .1)], '8a3a2a', WOOD, 16); [s.lathe(0, h * q, 0, [(w * .513, 0), (w * .513, h * .05)], band, PLASTER, 28) for q in (.08, .42)]; s.box(0, 0, w * .5, w * .17, h * .42, .12, '9c3a24', WOOD); s.box(0, .1, w * .5 + .06, w * .12, h * .34, .04, 'd0a040', WOOD); [s.rod((cos(a) * w * .5, h * .5, sin(a) * w * .5), (cos(a) * w * .1, h * .95, sin(a) * w * .1), .02, '7a5a3a', PLAIN) for a in [tau * i / 10 for i in range(10)]]
def tug(s, x, z, h, col='1c1714', tip=GOLD): h = low(z, h); s.rod((x, 0, z), (x, h, z), .035, OAK, WOOD); s.lathe(x, h, z, [(.09, 0), (.03, .1), (.002, .42)], tip, METAL, 6); s.lathe(x, h - .1, z, [(.2, 0), (.05, .12)], tip, METAL, 12); [s.loft([(x + cos(a) * .15, h - .1, z + sin(a) * .15), (x + cos(a) * .24, h - .6, z + sin(a) * .24), (x + cos(a) * .15, h - 1.25, z + sin(a) * .15)], [.03, .05, .01], col, FUR, 5) for a in [tau * i / 11 for i in range(11)]]
def bull(s, x, y, z, k, col): [(s.loft([(e * .1, 0, 0), (e * .55, .1, 0), (e * .85, .45, .0)], [(.3, .36), (.26, .3), (.2, .24)], col, PLASTER, 10, fine=2), s.loft([(e * .8, .4, 0), (e * 1.1, .55, 0), (e * 1.25, .35, 0)], [.2, .17, .1], col, PLASTER, 8), [s.loft([(e * .85, .65, q * .15), (e * .95, .9, q * .22)], [.05, .01], col, PLASTER, 5) for q in (-1, 1)]) for e in (-1, 1) for _ in (s.push(x, y, z, 0, k),) for _2 in (0,)]; [s.stack.pop() for _ in (0, 1)]
def pylon(s, x, z, w, h, col, trim, yaw=0):
    with s.push(x, 0, z, yaw):
        for e in (-1, 1): s.box(e * w * .32, 0, 0, w * .36, h, w * .16, col, STONE, top=.86); s.box(e * w * .32, h, 0, w * .35, h * .05, w * .17, trim, PLASTER); [man(s, e * w * .32 + q * w * .08, h * (.18 + .0 * q), w * .075, h * .42, mix(col, trim, .5), mix(col, '7a4a30', .4), yaw=0) for q in (-1, 1)]; s.rod((e * w * .17, 0, w * .1), (e * w * .17, h * 1.2, w * .1), .07, '8a4a2a', WOOD); cloth(s, e * w * .17, h * 1.19, w * .1, w * .1, h * .1, trim, .3, fork=.4)
        s.box(0, 0, 0, w * .3, h * .62, w * .12, col, STONE); s.box(0, 0, w * .063, w * .15, h * .5, .1, '1c1410', PLAIN); s.box(0, h * .62, 0, w * .31, h * .06, w * .14, trim, PLASTER)
def smooth_pyramid(s, x, z, w, h, col, y=0, cut=1., steps=0):
    if steps: [s.box(x, y + h * i / steps, z, w * (1 - i / steps * cut), h / steps, w * (1 - i / steps * cut), mix(col, '6a4a30', .1 * (i % 2)), STONE, top=.97) for i in range(steps)]
    else: s.box(x, y, z, w, h, w, col, STONE, top=.02)
def lotus_column(s, x, z, r, h, a, b, c):
    s.lathe(x, 0, z, [(r * 1.5, 0), (r * 1.5, .15), (r, .16), (r * .92, h * .2), (r * .85, h * .78), (r * .8, h * .8), (r * 1.5, h * .95), (r * 1.55, h * .97)], a, PLASTER, 22); s.box(x, h * .97, z, r * 2, h * .06, r * 2, a, PLASTER)
    [s.lathe(x, h * q, z, [(r * .95, 0), (r * .94, h * .03)], k, PLASTER, 22) for q, k in ((.24, b), (.3, c), (.7, b), (.75, c))]; [s.loft([(x + cos(t) * r * .84, h * .8, z + sin(t) * r * .84), (x + cos(t) * r * 1.2, h * .88, z + sin(t) * r * 1.2), (x + cos(t) * r * 1.52, h * .95, z + sin(t) * r * 1.52)], [(.02, .02), (r * .22, .03), (.02, .02)], (b, c)[i % 2], PLASTER, 5) for i, t in enumerate([tau * i / 14 for i in range(14)])]
def rank(s, x0, x1, z, n, col, skin, h=1.75, yaw=0, **k): [man(s, x0 + (x1 - x0) * i / max(1, n - 1), 0, z + s.rng.uniform(-.12, .12), h, col, skin, yaw=yaw, **k) for i in range(n)]
@stage
def Cleopatra(s, f):
    r = s.rng; M = 'e8d8b4'  # a terrace over the harbour of Alexandria, the lighthouse lit
    for x in (-6.4, -3.3, 3.2, 6.2): lotus_column(s, x, -4.6 if abs(x) < 4 else -5.4, .34, 5.4, M, '2a7a8a', 'c0482e')
    s.box(-.2, 5.35, -4.9, 16, .6, 1.4, M, PLASTER); s.box(-.2, 5.95, -4.9, 16.4, .3, 1.7, '2a7a8a', PLASTER); [s.box(-7.6 + i * .8, 5.42, -4.16, .4, .42, .05, ('c0482e', '2a7a8a', GOLD)[i % 3], PLASTER) for i in range(20)]
    s.lathe(-.2, 5.62, -4.1, [(.001, 0)], GOLD, METAL, 3); s.blob(-1.7, 5.68, -4.1, .24, 'd83a24', PLASTER, 1, 14); [s.loft([(-1.7 + e * .25, 5.7, -4.1), (-1.7 + e * .9, 5.85, -4.1), (-1.7 + e * 1.7, 5.72, -4.1)], [(.05, .16), (.04, .18), (.02, .05)], GOLD, METAL, 6) for e in (-1, 1)]
    [cloth(s, x, 5.3, -4.8, 1.2, 4.0, lambda u, v: 'f4ead8' if v < .93 else '2a7a8a', 0, wave=.16, turns=1.6) for x in (-5.9, 4.0)]
    s.box(-1, 0, -6.4, 22, .5, .5, M, STONE); s.box(-1, .5, -6.4, 22, .12, .7, 'cbb48a', STONE)
    with s.push(-3.6, 0, -2.7, .55, .85): s.box(0, 0, 0, 1.0, .8, 2.4, '6a4a3a', STONE); s.loft([(0, 1.1, -.9), (0, 1.15, 0), (0, 1.3, .6)], [(.36, .34), (.34, .34), (.32, .42)], '3a3438', PLASTER, 14, fine=2); [s.loft([(e * .26, .92, .3), (e * .26, .88, 1.15)], [.13, .1], '3a3438', PLASTER, 8) for e in (-1, 1)]; s.blob(0, 1.85, .68, .24, '3a3438', PLASTER, 1.15, 14); s.loft([(0, 2.1, .55), (0, 1.85, .5), (0, 1.35, .5)], [(.24, .18), (.38, .2), (.3, .12)], GOLD, METAL, 12, fine=2); s.rod((0, 2.02, .88), (0, 2.2, .95), .03, GOLD, METAL)
    [pot(s, x, 0, z, q, c, GOLD) for x, z, q, c in ((2.3, -2.8, .3, '2a6a78'), (2.9, -2.4, .2, 'b5744a'), (-2.2, -4.0, .24, 'e8d8b4'))]; [s.loft([(2.3 + cos(a) * .1, .6, -2.8 + sin(a) * .1), (2.3 + cos(a) * .4, 1.5, -2.8 + sin(a) * .4), (2.3 + cos(a) * .7, 1.7, -2.8 + sin(a) * .7)], [(.02, .02), (.09, .02), (.01, .01)], '5a8a3a', LEAF, 5) for a in [i * .7 for i in range(9)]]
    [man(s, x, 0, z, 1.66, 'f0e6d0', '8a5634', yaw=y) for x, z, y in ((3.9, -3.4, -.5), (-5.0, -3.8, .5))]
    with f.push(-9.5, -1.2, -40):  # the Pharos
        f.box(0, 0, 0, 13, 2.4, 13, 'c9b48c', STONE); f.box(0, 2.4, 0, 6.4, 11, 6.4, 'f0e4c8', STONE, top=.86); f.box(0, 13.4, 0, 6.0, .5, 6.0, 'cbb48a', STONE); f.lathe(0, 13.9, 0, [(2.2, 0), (1.85, 6)], 'f0e4c8', STONE, 8, smooth=False); f.lathe(0, 19.9, 0, [(2.1, 0), (2.1, .4), (1.2, .4), (1.05, 3.2), (1.5, 3.3)], 'f0e4c8', STONE, 16); f.lathe(0, 23.4, 0, [(1.1, 0), (.7, .9), (.03, 2.2)], 'ffb040', GLOW, 10); [f.box(-2.4 + 1.6 * i, 4 + 3 * j, 3.0 - j * .12, .5, 1, .2, '5a4a3a', PLAIN) for i in range(4) for j in range(3)]
    for i in range(34): x = -34 + i * 2.1 + r.uniform(-.4, .4); h = r.uniform(1.4, 4.2); abs(x + 9.5) > 7 and house(f, x, -50 - r.random() * 6, r.uniform(1.6, 2.6), h, 3, ('e8d8b4', 'd8c09a', 'f0e4cc')[i % 3], kind='flat', win=(2, 1))
    f.temple(12, -.6, -50, 12, 8, 6, 'f0e4c8', 'b5644a', 6, 6)
    [boat(f if z < -20 else s, x, z, L, L * .22, L * .1, '7a4a2a', yaw=y, y=-1.15, sail=c, mast=L * .75, rise=2.2, lateen=True) for x, z, L, y, c in ((-4.6, -15, 6, .2, 'f0dcb4'), (6.5, -19, 7, -.3, 'c0482e'), (-16, -24, 7, .3, 'e8d8b4'), (1.4, -30, 8, .1, '2a7a8a'), (17, -32, 8, -.2, 'f0dcb4'))]
@stage
def Alexander(s, f):
    r = s.rng; C = ('b0322c', '8f2a28', 'c4503a')  # the camp under the walls, the phalanx drawn up at first light
    for row in range(3):
        for i in range(17):
            x = -15 + i * 1.28 + .5 * (row % 2); z = -8.6 - row * 1.5
            if abs(x - .5) < 1.2: continue
            man(s, x, 0, z, 1.76, C[(i + row) % 3], 'b07a54', helm=BRONZE, shield=.36, shcol='c89a48', crest='e8e0d0' if i % 6 == 0 else 'b0322c'); s.rod((x + .36, 0, z + .24), (x + .2, 5.6, z - .5 - row * .1), .016, '7a5a3a', WOOD); s.lathe(x + .2, 5.55, z - .5 - row * .1, [(.012, 0), (.04, .1), (.001, .36)], 'c8ccd0', METAL, 5)
    tent(s, -5.6, -5.4, 4.6, 3.6, 'e9dcc0', '8f2a28', .3, fl='d2a03c'); tent(f, -14, -17, 6, 4, 'e0d0b0', '2a3f6a', .1); tent(f, 12, -18, 6, 4, 'e9dcc0', '8f2a28', .4)
    horse(s, 3.3, -3.3, '1a1513', -1.0, 1.02, cloth_='8f2a28', mane='0e0b0a'); man(s, 4.2, 0, -3.9, 1.7, 'd8c8a0', 'b07a54', yaw=-.6)
    s.lathe(3.3 - .3, 1.72, -2.86, [(.001, 0)], 'f0e8d8', PLASTER, 3)
    sun_ = lambda u, v: 'f0c040' if hypot(u - .5, (v - .5) * 1.0) < .14 or (hypot(u - .5, v - .5) < .36 and (math.atan2(v - .5, u - .5) * 8 / pi) % 1 < .42) else '6a2030'
    flag(s, -2.7, 0, -3.0, 4.2, 1.7, 1.5, sun_, .1, wave=.1, m=30, n=26); flag(s, 5.6, 0, -6, 4.8, 1.8, 1.2, 'd2a03c', .3, fork=.4)
    with s.push(-3.4, 0, -2.0, .4, .9): s.rod((0, 0, 0), (0, 1.35, 0), .04, OAK, WOOD); s.rod((-.4, 1.2, 0), (.4, 1.2, 0), .04, OAK, WOOD); s.loft([(0, .75, 0), (0, 1.0, 0), (0, 1.25, 0)], [(.22, .15), (.25, .17), (.2, .13)], 'c89a48', METAL, 14, fine=2); s.dome(0, 1.42, 0, .13, .2, 'c89a48', METAL, 14, 5); s.loft([(0, 1.6, -.2), (0, 1.8, 0), (0, 1.66, .16)], [(.02, .06), (.03, .09), (.015, .03)], 'f0e8d8', FUR, 6, fine=2)
    for i in range(15): x = -26 + i * 3.7; h = 6.4 + (i % 2) * 1.6; f.box(x, 0, -44, 3.8, h, 3, 'b98a5e', STONE); merlons(f, x, h, -42.8, 3.8, 'a87a50', step=.95, h=.7, d=.5)
    [(f.box(-6 + e * 3.4, 0, -42, 3.2, 12, 4, '3a62a0', PLASTER), merlons(f, -6 + e * 3.4, 12, -40.2, 3.2, 'd8b060', step=.8, h=.8, d=.5)) for e in (-1, 1)]; f.box(-6, 0, -41.6, 3.8, 9.4, 3, '3a62a0', PLASTER); f.box(-6, 0, -40, 2.4, 6.4, .2, '1a1410', PLAIN)
    [f.box(11, 7 + 2.6 * k, -58, 12 - 2.4 * k, 2.6, 10 - 2 * k, ('b98a5e', 'c89a6a')[k % 2], STONE, top=.94) for k in range(5)]
    [crag(f, x, -2, z, w, h, 14, '9a8a90') for x, z, w, h in ((-34, -88, 40, 15), (4, -96, 50, 19), (42, -90, 40, 14))]
@stage
def Mansa(s, f):
    M = 'c08a52'; D = 'a87244'; r = s.rng  # the great mosque of Timbuktu, a caravan of gold come in
    def spikes(g, x, z, w, h, d=0): [g.rod((x - w / 2 + w * (i + .5) / max(2, int(w / .7)), h * (.42 + .2 * j), z), (x - w / 2 + w * (i + .5) / max(2, int(w / .7)), h * (.42 + .2 * j), z + .55), .06, '4a3020', WOOD) for i in range(max(2, int(w / .7))) for j in range(3)]
    s.box(-3, 0, -17, 25, 5.4, 6, M, EARTH, top=.97)
    for i in range(13): x = -14.5 + i * 1.95; s.loft([(x, 0, -13.8), (x, 4, -13.9), (x, 5.9, -14), (x, 6.9, -14)], [(.46, .4), (.36, .3), (.26, .22), (.04, .04)], D, EARTH, 9); i % 2 == 0 and s.blob(x, 7.0, -14, .13, 'f4ecd8', PLASTER, 1.3, 8)
    for x, h, w in ((-9.4, 11.2, 3.0), (-3.4, 13, 3.4), (3.0, 11.2, 3.0)): s.box(x, 0, -14.2, w, h, 2.6, M, EARTH, top=.72); spikes(s, x, -12.95, w * .75, h); s.loft([(x, h, -14.2), (x, h + 1.4, -14.2), (x, h + 2.4, -14.2)], [(.7, .6), (.4, .36), (.03, .03)], D, EARTH, 10); s.blob(x, h + 2.5, -14.2, .16, 'f4ecd8', PLASTER, 1.3, 9); [s.box(x, 1.6 + 2 * k, -12.86 - k * .1, .5, .9, .1, '3a2418', PLAIN) for k in range(1, 4)]
    s.box(-3.4, 0, -12.75, 1.5, 2.9, .2, '3a2418', WOOD); [s.box(-3.4, .4 + .6 * k, -12.62, 1.4, .08, .05, GOLD, METAL) for k in range(5)]
    def camel(g, x, z, yaw, k=1., load=None):
        with g.push(x, 0, z, yaw, k): c = 'b98a58'; g.loft([(0, 1.5, -.8), (0, 1.6, -.2), (0, 1.55, .5), (0, 1.5, .8)], [(.25, .3), (.33, .42), (.32, .38), (.2, .26)], c, PLASTER, 12, fine=3); g.loft([(0, 1.9, -.35), (0, 2.25, -.1), (0, 1.9, .2)], [(.18, .1), (.17, .16), (.18, .1)], c, FUR, 9, fine=2); g.loft([(0, 1.5, .8), (0, 1.35, 1.2), (0, 1.9, 1.5), (0, 2.35, 1.5)], [.2, .16, .11, .1], c, PLASTER, 9, fine=3); g.loft([(0, 2.38, 1.42), (0, 2.34, 1.7), (0, 2.22, 1.9)], [.1, .1, .06], c, PLASTER, 8); [g.loft([(e * .17, 1.4, q), (e * .17, .75, q + .04), (e * .17, 0, q)], [.12, .07, .08], c, PLASTER, 7) for e in (-1, 1) for q in (-.6, .6)]; load and [g.loft([(e * .42, 1.2, -.4), (e * .46, 1.5, -.1), (e * .42, 1.25, .3)], [(.16, .2), (.24, .3), (.16, .2)], load, PLASTER, 9, fine=2) for e in (-1, 1)]; load and g.box(0, 2.0, -.1, .5, .3, .7, '27447e', PLASTER)
    camel(s, -5.0, -5.0, 1.3, 1.05, 'a03a2a'); camel(s, -7.9, -5.8, 1.35, 1.05, '27447e'); camel(s, -10.9, -6.6, 1.3, 1.05, 'a03a2a'); camel(s, 4.4, -6.2, -1.1, 1.05, 'd8a040')
    [man(s, x, 0, z, 1.76, c, '4a2f20', yaw=y, spear=sp, helm=hh) for x, z, c, y, sp, hh in ((-3.6, -4.6, 'f0e6d0', 1.2, 0, None), (-6.4, -5.0, '27447e', 1.2, 0, None), (3.1, -4.0, 'f0e6d0', -.5, 3.1, GOLD), (-2.4, -5.6, 'a03a2a', .4, 3.1, GOLD), (5.9, -5.2, '27447e', -.7, 0, None))]
    for x, z, k in ((-2.3, -2.3, 1), (2.5, -2.5, .85), (-3.0, -2.9, .8)):
        s.lathe(x, 0, z, [(.26 * k, 0), (.4 * k, .3 * k), (.36 * k, .42 * k)], '8a5a30', THATCH, 16); [s.box(x + r.uniform(-.24, .24) * k, .38 * k + r.random() * .12, z + r.uniform(-.24, .24) * k, .12, .06, .07, 'f0c040', METAL, yaw=r.random() * 3) for _ in range(26)]; s.blob(x, .38 * k, z, .28 * k, 'e0a830', METAL, .5, 10)
    s.rod((2.0, 0, -3.3), (2.0, 3.5, -3.3), .04, GOLD, METAL); s.lathe(2.0, 3.1, -3.3, [(1.5, 0), (1.45, .06), (.03, .62)], 'a03a2a', PLASTER, 20); [s.rod((2.0 + cos(a) * 1.48, 3.1, -3.3 + sin(a) * 1.48), (2.0 + cos(a) * 1.48, 2.85, -3.3 + sin(a) * 1.48), .02, GOLD, METAL) for a in [tau * i / 24 for i in range(24)]]; s.blob(2.0, 3.8, -3.3, .1, GOLD, METAL)
    for i in range(26): x = -34 + i * 2.7; house(f, x, -30 - r.random() * 12, r.uniform(2, 3.6), r.uniform(1.8, 4), 3, (M, D, 'd0a068')[i % 3], kind='flat', win=(2, 1))
    [palm(f, x, 0, z, h, 14) for x, z, h in ((-17, -22, 8), (10, -21, 9), (14, -25, 7), (-22, -27, 8))]
@stage
def Tomyris(s, f):
    r = s.rng; W = ('7d4f33', 'b08a56', '3a2a22', 'd8ccb8')  # the steppe at evening: kurgans, wagons, the herd coming home
    ger(s, -6.6, -7.6, 5.0, 3.1, 'cbb48e', '7a2a40', .3); ger(s, 7.4, -9.2, 4.6, 2.9, 'c0a47a', '2f7a78', -.3); ger(f, -14, -15, 5, 3, 'cbb48e', '7a2a40'); ger(f, 2.4, -19, 5, 3, 'c8ac84', '2f7a78')
    [horse(s, x, z, W[i % 4], y, k, rider=('61233d' if i % 2 else '2f5a58', 'b07a54', BRONZE, 3.2) if i in (0, 3) else None, cloth_='c0503a' if i in (0, 3) else None) for i, (x, z, y, k) in enumerate(((-3.5, -4.4, .8, 1), (3.6, -4.8, -.7, 1), (4.9, -5.4, -.4, .96), (-4.9, -5.2, .7, 1), (6.2, -5.0, -1.2, .8)))]
    [horse(f, r.uniform(-20, 16), -20 - r.random() * 10, W[i % 4], r.uniform(-2, 2), 1) for i in range(12)]
    tug(s, -2.6, -2.7, 4.3); tug(s, 2.6, -3.4, 4.6, '6a2030'); tug(s, -1.7, -5.6, 5.2)
    with s.push(-1.9, 0, -2.6, 0, .85): s.lathe(0, 0, 0, [(.22, 0), (.12, .2), (.12, .4), (.5, .6), (.62, 1.0), (.58, 1.05)], BRONZE, METAL, 20); [s.loft([(e * .52, 1.0, 0), (e * .6, 1.25, 0), (e * .42, 1.3, 0)], [.05, .05, .04], GOLD, METAL, 6, fine=2) for e in (-1, 1)]; [s.box(.4 * cos(a), .02, .4 * sin(a), .1, .1, .7, '3a2a20', WOOD, yaw=a) for a in (0, 1, 2)]
    rug(s, .1, -1.0, 3.6, 2.2, '7a2a40', 'd0a050')
    with s.push(3.0, 0, -2.3, -.4): [wheel(s, e * .75, .55, 0, .55, OAK, 10, pi / 2) for e in (-1, 1)]; s.box(0, .7, 0, 1.4, .12, 2.0, OAK, WOOD); s.loft([(0, .85, -.8), (0, 1.3, 0), (0, .85, .8)], [(.6, .1), (.66, .75), (.6, .1)], 'c0a47a', PLASTER, 14, fine=2)
    for x, z, w, h in ((-13, -30, 17, 5.2), (10, -40, 24, 6.5), (-34, -46, 26, 6)): crag(f, x, -1, z, w, h, w * .7, '8a8a4a', rough=.04); f.box(x, h * .86, z, .4, 1.6, .3, '7a7266', STONE); man(f, x, h * .9, z, 1.9, '8a8276', '8a8276')
    [s.loft([(x, 0, z), (x + r.uniform(-.1, .1), .35, z), (x + r.uniform(-.25, .25), r.uniform(.5, .85), z)], [(.012, .01), (.012, .008), (.002, .002)], ('b09a4a', 'c8b060', '8a8a40')[i % 3], LEAF, 4) for i in range(260) for x, z in ((r.uniform(-12, 12), -2.6 - r.random() * 7),)]
@stage
def Pachacuti(s, f):
    r = s.rng; G = 'a8a294'; T = 'b89a58'  # Machu Picchu in the morning cloud
    def inca(g, x, y, z, w, h, d, yaw=0, roof=True, n=2):
        with g.push(x, y, z, yaw):
            g.box(0, 0, 0, w, h, d, G, STONE, top=.93); [g.box(-w / 2 + w * (i + .5) / n, h * .14, d * .485, w * .16, h * .6, .12, '1f1a16', PLAIN, top=.82) for i in range(n)]
            if roof: g.gable(0, h * .98, 0, d * 1.02, h * .85, w * 1.02, T, THATCH, yaw=pi / 2, over=.18)
    for k in range(7): y = -.4 + .95 * k; z = -7.6 - k * 1.5; s.box(-6.8 - k * .5, y - 3, z, 12.5 - k * .6, 3.95, 1.6, G, STONE); s.box(-6.8 - k * .5, y + .93, z + .1, 12.3 - k * .6, .06, 1.3, '6f8f3e', LEAF)
    [inca(s, x, y, z, 2.7, 1.9, 2.0, .12, True, 2) for x, y, z in ((-9.8, 2.5, -11.4), (-6.2, 3.4, -13), (-11.8, 4.3, -14.6), (-8.0, 5.3, -16.2))]; inca(s, 5.4, 0, -6.6, 4.4, 2.6, 2.6, -.25, True, 3); inca(s, 9.8, 0, -9.6, 4.4, 2.7, 2.6, -.2, True, 3)
    s.box(-3.3, 0, -3.6, 1.9, .55, 1.6, G, STONE, top=.9); s.box(-3.3, .55, -3.6, 1.15, .4, .95, G, STONE, top=.86); s.box(-3.2, .95, -3.65, .42, 1.0, .36, G, STONE, yaw=.3, top=.7)
    with s.push(-1.9, 2.7, -5.0, 0, 1, pi / 2): s.lathe(0, 0, 0, [(.95, 0), (.95, .08), (.5, .14), (.45, .24), (.001, .27)], 'f0b838', METAL, 32); [s.loft([(cos(a) * .9, .04, sin(a) * .9), (cos(a) * (1.25 + .18 * (i % 2)), .04, sin(a) * (1.25 + .18 * (i % 2)))], [(.12, .03), (.01, .01)], 'f0b838', METAL, 4) for i, a in enumerate([tau * i / 24 for i in range(24)])]; [s.blob(e * .17, .27, -.12, .06, '8a5a18', METAL, 1, 7) for e in (-1, 1)]
    s.box(-1.9, 0, -5.15, .5, 1.9, .3, G, STONE, top=.8)
    def llama(x, z, yaw, c, k=1.):
        with s.push(x, 0, z, yaw, k): s.loft([(0, .95, -.5), (0, 1.0, 0), (0, 1.0, .4)], [(.2, .22), (.27, .28), (.22, .24)], c, FUR, 11, fine=2); s.loft([(0, 1.0, .4), (0, 1.45, .55), (0, 1.75, .56)], [.16, .1, .09], c, FUR, 9, fine=2); s.loft([(0, 1.8, .5), (0, 1.76, .72), (0, 1.7, .82)], [.09, .08, .05], c, FUR, 7); [s.loft([(e * .05, 1.84, .5), (e * .07, 2.02, .52)], [.03, .006], c, FUR, 5) for e in (-1, 1)]; [s.loft([(e * .13, .9, q), (e * .13, 0, q)], [.075, .045], c, FUR, 6) for e in (-1, 1) for q in (-.4, .35)]; s.box(0, 1.14, -.05, .5, .12, .5, 'b03030', PLASTER)
    llama(3.0, -3.5, -.8, 'efe6d2'); llama(4.1, -4.1, -.3, '8a5a38', .95); llama(-4.9, -4.6, .9, 'd8c0a0', .95)
    [man(s, x, 0, z, 1.64, c, 'a06a44', yaw=y, helm=GOLD if sp else None, spear=sp) for x, z, c, y, sp in ((-5.6, -3.4, 'b03030', .6, 2.9), (2.2, -4.8, 'e0a030', -.2, 2.9), (5.0, -3.1, '2f6a78', -.8, 0))]
    def peak(x, z, w, h, col): f.loft([(x, -8, z), (x - w * .03, h * .3, z), (x + w * .04, h * .7, z), (x, h * .93, z), (x + w * .02, h, z)], [(w * .62, w * .5), (w * .42, w * .36), (w * .2, w * .18), (w * .09, w * .08), (w * .02, w * .02)], col, ROCK, 18, fine=6, jitter=.1)
    peak(-11, -46, 21, 25, '5f7a44'); peak(-23, -52, 14, 14, '66804a'); peak(9, -72, 40, 28, '6a7f6a'); peak(-46, -84, 44, 32, '7f9080'); peak(38, -80, 40, 24, '76897a')
@stage
def WuZetian(s, f):
    R = 'a8281e'; r = s.rng  # the throne hall of Luoyang by lamplight
    for x in (-8.2, -4.6, 4.2, 7.8):
        for z in (-4.4, -8.6): s.lathe(x, 0, z, [(.46, 0), (.46, .16), (.3, .22), (.28, 5.4)], R, PLASTER, 20); s.lathe(x, .16, z, [(.33, 0), (.31, .25)], GOLD, METAL, 20); [s.loft([(x + cos(a + q * .5) * .31, .8 + q * .55, z + sin(a + q * .5) * .31) for q in range(9)], [.05] * 9, GOLD, METAL, 6, fine=2) for a in (0,)]
    for z in (-4.4, -8.6): s.box(-.2, 5.2, z, 18, .55, .5, '1f5a52', PLASTER); [s.box(-8.6 + i * .7, 5.28, z + .27, .34, .36, .04, (GOLD, 'c8402c', '2f7a9a')[i % 3], PLASTER) for i in range(25)]; [(s.box(-8.5 + i * 1.2, 5.75, z, .3, .2, .9, GOLD, WOOD), s.box(-8.5 + i * 1.2, 5.95, z, .9, .2, .3, R, WOOD)) for i in range(15)]
    s.box(-2.6, 0, -10.4, 9, .5, 5, '8a2018', WOOD); s.box(-2.6, .5, -10.8, 7, .45, 4, 'a8281e', WOOD); [s.box(-2.6, .02 + .18 * k, -7.7 + -.3 * k, 2.4, .18, .4, GOLD, WOOD) for k in range(5)]
    with s.push(-2.6, .95, -11, 0, 1.0):  # the phoenix throne
        s.box(0, 0, 0, 2.2, .7, 1.1, GOLD, WOOD); s.box(0, .7, .05, 1.9, .14, .9, 'c8402c', PLASTER); s.box(0, .7, -.5, 2.2, 1.7, .16, GOLD, WOOD, top=.9); [s.box(e * 1.05, .7, 0, .14, .6, 1.0, GOLD, WOOD) for e in (-1, 1)]; s.lathe(0, 2.4, -.5, [(.001, 0)], GOLD, METAL, 3); s.blob(0, 2.75, -.45, .24, 'f0b838', METAL, 1.2, 10); s.loft([(0, 2.9, -.4), (.05, 3.2, -.3), (.16, 3.25, -.2)], [.09, .06, .02], 'f0b838', METAL, 7, fine=2)
        for e in (-1, 1): [s.loft([(e * .15, 2.7, -.5), (e * (.6 + .16 * k), 3.3 - .16 * k, -.55), (e * (1.2 + .2 * k), 3.5 - .42 * k, -.6)], [(.05, .1), (.05, .12), (.01, .03)], ('f0b838', 'c8402c', '2f7a9a')[k % 3], METAL, 6, fine=2) for k in range(6)]
    s.box(-2.6, .95, -13, 8, 4.4, .16, '3a1410', WOOD)
    for i in range(4):
        x = -5.5 + i * 1.95; s.box(x, 1.2, -12.88, 1.8, 3.9, .05, 'd8b468', PLASTER); [s.loft([(x + r.uniform(-.7, .7), 1.4 + r.random(), -12.83), (x + r.uniform(-.6, .6), 3, -12.83), (x + r.uniform(-.7, .7), 4.6, -12.83)], [.05, .035, .01], '5a3420', PLAIN, 5, fine=3) for _ in range(2)]; [s.blob(x + r.uniform(-.8, .8), r.uniform(2.2, 4.8), -12.82, r.uniform(.06, .13), ('e86a80', 'f4c0c8', 'c8304a')[q % 3], PLAIN, 1, 6) for q in range(16)]
    for x, z, h in ((-6.4, -6.4, 3.6), (-1.0, -6.6, 3.9), (5.9, -6.2, 3.6), (2.0, -9.6, 3.7)): s.rod((x, h + .8, z), (x, 6, z), .012, DARK, PLAIN); s.lathe(x, h, z, [(.12, 0), (.36, .16), (.42, .4), (.36, .64), (.12, .8)], 'ff6a30', GLOW, 16); s.lathe(x, h - .05, z, [(.15, 0), (.15, .08)], GOLD, METAL, 10); s.lathe(x, h + .78, z, [(.15, 0), (.15, .08)], GOLD, METAL, 10); s.rod((x, h - .5, z), (x, h, z), .03, R, FUR)
    for e, x in ((-1, -2.5), (1, 2.3)): s.lathe(x, 0, -2.9, [(.3, 0), (.18, .1), (.18, .3), (.36, .5), (.42, .8), (.36, .86)], BRONZE, METAL, 18); [s.rod((x + q * .1, .85, -2.9), (x + q * .1, 1.3, -2.9), .012, '9a5a3a', PLAIN) for q in (-1, 0, 1)]
    rug(s, .1, -1.3, 4.2, 3.6, '8a2018', GOLD); [man(s, x, 0, z, 1.64, c, 'd8a884', yaw=y) for x, z, c, y in ((-5.6, -5.6, '2f7a78', .5), (-6.9, -5.2, 'e0a0a8', .5), (5.4, -5.2, 'e0a0a8', -.5), (3.4, -6.4, '2f7a78', -.3))]
    [s.box(x, 0, -14.6, 3.2, 5.2, .1, '1a1424', PLAIN) for x in (-9.6, 4.6, 8.2)]; [(s.rod((x + q * .4, .4, -14.4), (x + q * .4, 5, -14.4), .03, R, WOOD), s.rod((x - 1.5, 2.6 + q * .5, -14.4), (x + 1.5, 2.6 + q * .5, -14.4), .03, R, WOOD)) for x in (-9.6, 4.6, 8.2) for q in range(-3, 4)]
@stage
def Kamehameha(s, f):
    r = s.rng; K = '3a3230'  # the war canoes drawn up under Mauna Loa
    def kii(x, z, h, yaw=0):  # a temple guardian cut from one log: crested head, flared mouth, arms held to the belly, knees bent
        with s.push(x, 0, z, yaw, h / 2.4):
            c = hexcol('5a3a24'); lo = c * .62; hi = c * 1.25; L = lambda pts, rad, cc=c, n=12, f=3: s.loft(pts, rad, cc, WOOD, n, fine=f)
            s.lathe(0, 0, 0, [(.27, 0), (.29, .06), (.27, .3), (.24, .34)], lo, BARK, 16); L([(0, .84, -.03), (0, 1.0, .05), (0, 1.16, .05), (0, 1.36, 0)], [(.17, .15), (.24, .22), (.25, .2), (.19, .14)], c, 16)
            for e in (-1, 1):
                L([(e * .13, .9, 0), (e * .22, .74, .16), (e * .19, .56, .02), (e * .17, .34, .03)], [(.12, .13), (.115, .12), (.085, .1), (.08, .1)]); L([(e * .17, .36, 0), (e * .18, .36, .2)], [(.09, .05), (.08, .03)])
                L([(e * .2, 1.33, -.02), (e * .36, 1.24, .01), (e * .38, 1.02, .1), (e * .15, .98, .27)], [.1, .095, .075, .055]); [L([(e * (.13 - .01 * q), 1.02 - .035 * q, .27), (e * (.05 - .01 * q), 1.01 - .035 * q, .285)], [.016, .012], hi, 5, 1) for q in range(3)]
                s.blob(e * .115, 1.8, .2, .062, lo, WOOD, 1.1, 14); s.blob(e * .118, 1.8, .222, .047, 'e6dcc0', METAL, 1.1, 14); s.blob(e * .12, 1.8, .256, .02, '14100c', METAL, 1.1, 9); L([(e * .03, 1.86, .24), (e * .13, 1.91, .23), (e * .23, 1.83, .12)], [.03, .036, .016], hi, 7); L([(e * .05, 1.7, .24), (e * .1, 1.68, .235)], [.034, .02], hi, 7, 1)
                L([(e * .2, 1.92, .0), (e * .25, 1.74, -.02), (e * .22, 1.52, 0)], [(.04, .07), (.03, .08), (.03, .05)], lo, 8)
            L([(0, 1.32, -.02), (0, 1.46, .03), (0, 1.62, .05), (0, 1.8, .03), (0, 1.94, -.01), (0, 2.02, -.03)], [(.15, .13), (.2, .19), (.21, .2), (.2, .19), (.17, .16), (.08, .08)], c, 18); L([(0, 1.86, .23), (0, 1.7, .28)], [(.025, .02), (.05, .035)], hi, 8, 2)
            # The figure-of-eight mouth stands clear of the face, teeth bared round a tongue.
            for sg, y0 in ((1, 1.545), (-1, 1.535)): L([(-.215, 1.54, .1), (-.15, y0 + sg * .075, .24), (0, y0 + sg * .05, .3), (.15, y0 + sg * .075, .24), (.215, 1.54, .1)], [.024, .034, .036, .034, .024], hi, 8, 4)
            L([(-.18, 1.54, .13), (0, 1.54, .235), (.18, 1.54, .13)], [(.05, .03), (.06, .03), (.05, .03)], '1a0f0a', 8); [s.blob(q * .042, 1.54 + sg * .045, .272 - abs(q) ** 1.6 * .011, .02, 'e6dcc0', METAL, 1.1, 7) for q in (-3, -2, -1, 1, 2, 3) for sg in (-1, 1)]; L([(0, 1.54, .22), (0, 1.52, .31), (0, 1.47, .335)], [(.045, .015), (.04, .016), (.02, .01)], '8a3a2a', 8, 2)
            # The crest runs over the head in notched ridges and down the back.
            for q in (-1, 0, 1): L([(q * .08, 1.96, .13), (q * .095, 2.2, .08), (q * .11, 2.3, -.1), (q * .1, 2.12, -.26), (q * .06, 1.6, -.24)], [(.032, .05), (.034, .09), (.034, .1), (.03, .08), (.02, .03)], hi if q == 0 else c, 9, 4)
            [s.blob(q * .105, 2.0 + .3 * sin(k * .52), .16 - k * .072, .04, hi, WOOD, 1, 8) for q in (-1, 0, 1) for k in range(1, 6)]; [s.lathe(0, 1.02 + .07 * k, .045, [(.243 - .006 * k, 0), (.256 - .006 * k, .012), (.243 - .006 * k, .024)], lo, WOOD, 16) for k in range(4)]
    kii(-3.3, -3.1, 2.9, .3); kii(-4.9, -4.0, 3.5, .35); kii(-6.7, -5.0, 3.0, .4)
    s.box(-7.0, 0, -7.6, 8.5, 1.1, 3.6, K, ROCK); [s.rock(r.uniform(-11, -2.8), r.uniform(.0, 1.0), -5.7 - r.random() * .3, r.uniform(.4, .8), r.uniform(.35, .6), .5, K, ROCK, 6) for _ in range(46)]; s.gable(-8.2, 2.2, -8, 2.8, 2.2, 3.2, 'a88a50', THATCH, over=.2); s.box(-8.2, 1.1, -8, 2.6, 1.2, 3.0, '9a7a44', THATCH)
    with s.push(5.2, 0, -7.4, -.35):  # a double hull with a crab claw sail
        for e in (-1, 1): s.loft([(e * .8, 1.7, -4.2), (e * .8, .7, -3.2), (e * .8, .45, 0), (e * .8, .7, 3.2), (e * .8, 1.8, 4.3)], [(.05, .3), (.22, .36), (.3, .42), (.22, .36), (.05, .3)], '4a2c1c', WOOD, 12, fine=4)
        [s.rod((-1.0, .95, q), (1.0, .95, q), .05, OAK, WOOD) for q in (-2, -1, 0, 1, 2)]; s.box(0, .98, 0, 1.3, .08, 3.6, 'b08a54', WOOD); s.rod((0, 1, .3), (0, 5.4, .3), .06, OAK, WOOD)
        A, B, C = (0, 1.2, .5), (0, 5.8, 2.3), (0, 5.3, -1.6); s.rod(A, B, .045, OAK, WOOD); s.rod(A, C, .045, OAK, WOOD); m = (.4, 4.4, .4); s.add([A, B, C, m, (.1, 4.5, .4)], [(0, 1, 3), (0, 3, 2), (1, 4, 3), (4, 2, 3), (3, 1, 0), (2, 3, 0), (3, 4, 1), (3, 2, 4)], 'd8a860', PLASTER, sheet=True, smooth=True)
    [palm(s, x, 0, z, h, 18, lean=l) for x, z, h, l in ((-2.6, -7.2, 6.4, -.12), (8.6, -6.4, 7, -.16), (-12, -8, 7.6, .1), (-9.8, -10, 8, .06))]
    [man(s, x, 0, z, 1.84, c, '7a4a30', yaw=y, spear=3.0, helm='c03a24', cape=c2) for x, z, c, c2, y in ((-2.5, -4.6, 'c03a24', 'e8b030', .3), (2.6, -4.2, 'e8b030', 'c03a24', -.4), (3.5, -4.7, 'c03a24', 'e8b030', -.4))]
    f.loft([(-14, -3, -70), (-14, 5, -70), (-14, 12, -70), (-14, 14.6, -70)], [(46, 30), (27, 18), (9, 7), (4.6, 4)], '3f4444', ROCK, 26, fine=5, jitter=.08); f.lathe(-14, 14.4, -70, [(4.2, 0), (3.2, .5), (.01, .1)], 'ff6a20', GLOW, 16)
    [f.loft([(-14 + a, 14.4, -66.6), (-14 + a * 1.8 + 1, 9, -61), (-14 + a * 3, 4, -52), (-14 + a * 3.8 - 1, -1, -44)], [.5, .45, .6, .8], 'ff5a18', GLOW, 6, fine=4) for a in (-1.4, .8, 3.2)]
@stage
def Harald(s, f):
    r = s.rng; P = ('4a6a4c', '3e5c44', '587a56')  # a jarl's harbour under the northern lights
    with s.push(-6.2, 0, -8.6, .32):  # the mead hall
        s.box(0, 0, 0, 6.2, 2.2, 9, '5a3c26', WOOD); [s.rod((-3.1 + .52 * i, 0, 4.55), (-3.1 + .52 * i, 2.3 + 2.5 * (1 - abs(i - 6) / 6), 4.55), .16, ('6a4a30', '5a3c26')[i % 2], WOOD, n=7) for i in range(13)]; s.gable(0, 2.1, 0, 6.8, 3.6, 9.8, '4a3a2c', THATCH, over=.3); s.box(0, 0, 4.8, 1.3, 2.3, .2, '2a1a12', WOOD); [s.loft([(e * .8, 0, 4.9), (e * .82, 2.4, 4.9), (0, 3.1, 4.9)], [(.12, .06)] * 3, '8a5a30', WOOD, 6, fine=2) for e in (-1, 1)]
        for q in (4.9, -4.9): [s.loft([(e * -.5, 5.2, q), (e * .4, 6.2, q), (e * .75, 6.9, q), (e * 1.15, 6.95, q)], [.13, .11, .1, .04], '8a5a30', WOOD, 7, fine=3) for e in (-1, 1)]
        [s.box(e * 1.4, 1.2, 4.75, .5, .5, .1, 'ffb050', GLOW) for e in (-1, 1)]
    def longship(g, x, z, L, yaw, c, sail, y=-.4):
        boat(g, x, z, L, L * .2, L * .075, '4a3020', yaw=yaw, y=y, sail=sail, mast=L * .62, rise=2.6)
        with g.push(x, y, z, yaw):
            for e in (-1, 1): g.loft([(e * L * .46, L * .18, 0), (e * L * .52, L * .32, 0), (e * L * .5, L * .42, 0), (e * L * .56, L * .43, 0)], [L * .018, L * .015, L * .014, L * .006], '6a4428', WOOD, 7, fine=3)
            for i in range(11):
                u = (i - 5) * L * .065
                with g.push(u, L * .1 + abs(i - 5) * L * .0035, L * .098, 0, 1, pi / 2): g.lathe(0, 0, 0, [(L * .036, 0), (L * .034, .02), (L * .012, .03), (.001, L * .012)], c[i % len(c)], PLASTER, 14)
    st = lambda u, v: 'c0382c' if int(u * 8) % 2 else 'ece2cc'
    longship(s, 4.6, -10.4, 11, .35, ('c0382c', 'e8b84a', '2f5a7a'), st); longship(f, -12, -24, 13, -.2, ('2f5a7a', 'ece2cc'), 'e8d8b0'); longship(f, 9, -30, 13, .1, ('c0382c', 'ece2cc'), st)
    [s.box(2.0 + i * .5, .02, -4.8 - i * .1, .46, .08, 2.4, ('6a4a30', '5a4028')[i % 2], WOOD) for i in range(16)]; [s.rod((2.0 + i * 1.5, -1.4, -3.7 - i * .3), (2.0 + i * 1.5, .5, -3.7 - i * .3), .1, '4a3424', WOOD) for i in range(6)]
    s.box(-2.6, 0, -2.7, .9, .4, .5, '8d8a84', STONE); s.loft([(-2.6, .3, -2.75), (-2.62, 1.3, -2.75), (-2.55, 2.0, -2.75), (-2.5, 2.3, -2.75)], [(.42, .14), (.46, .14), (.36, .12), (.08, .05)], '8d8a84', STONE, 9, fine=2); s.loft([(-2.85, .6, -2.6), (-2.9, 1.5, -2.6), (-2.55, 1.9, -2.6), (-2.3, 1.5, -2.6), (-2.5, 1.1, -2.6), (-2.72, 1.3, -2.6)], [.035] * 6, 'b03a2a', PLAIN, 5, fine=4)
    [man(s, x, 0, z, 1.8, c, 'd0a080', yaw=y, helm=IRON, spear=sp, pants='3a3028', cape=k) for x, z, c, y, sp, k in ((-3.9, -4.4, '2f4a6a', .6, 2.9, '5a4a3a'), (3.1, -4.2, '7a3a2a', -.4, 0, '4a4038'), (4.0, -4.7, '4a5a3a', -.6, 2.9, None), (-2.2, -5.4, '6a5a3a', .3, 0, None))]
    for x, z in ((1.9, -2.7),): s.lathe(x, 0, z, [(.34, 0), (.4, .35), (.34, .75)], '6a4428', WOOD, 16); [s.lathe(x, q, z, [(.4, 0), (.4, .05)], IRON, METAL, 16) for q in (.12, .55)]
    [conifer(s, x, -.2, z, h, P) for x, z, h in ((-11.5, -8, 7.5), (-13.6, -10, 9), (-10.6, -13, 9), (-9.4, -4.6, 5.4))]; [conifer(f, r.uniform(-42, -14) if i % 2 else r.uniform(18, 44), -.5, -32 - r.random() * 14, r.uniform(5, 9), P, tiers=6) for i in range(34)]
    for x, z, w, h in ((-30, -56, 34, 26), (-8, -84, 32, 20), (32, -58, 36, 30), (12, -96, 30, 22)): crag(f, x, -4, z, w, h, 26, '5c6670', rough=.22); crag(f, x, h * .52, z, w * .5, h * .5, 13, 'e6eef4', rough=.2)
@stage
def Cyrus(s, f):
    r = s.rng; M = 'd8c29a'; B = '2f6a9a'  # Pasargadae: a gate of winged bulls and a garden cut in four
    def pcol(g, x, z, h, k=1.):
        g.lathe(x, 0, z, [(.62 * k, 0), (.55 * k, .25), (.4 * k, .55), (.34 * k, .6), (.3 * k, h * .78), (.4 * k, h * .8), (.3 * k, h * .84), (.42 * k, h * .9)], M, STONE, 20); bull(g, x, h * .9, z, 1.0 * k, 'c8ae80')
    [pcol(s, x, z, 7.4) for x in (-9.6, -6.2, 5.0, 8.4) for z in (-6.8, -10.6)]; [pcol(f, x, -16, 7.4) for x in (-9.6, -6.2, 5.0, 8.4)]
    [s.box(x, 7.45, -9.6, .55, .5, 9, '7a4a2a', WOOD) for x in (-9.6, -6.2, 5.0, 8.4)]; s.box(-7.9, 7.9, -9.6, 5.4, .3, 9.4, B, PLASTER); s.box(6.7, 7.9, -9.6, 5.4, .3, 9.4, B, PLASTER)
    for e in (-1, 1):  # the gate of all nations
        X = -1.4 + e * 2.7; f.box(X, 0, -23, 2.0, 9, 5, M, STONE)
        with f.push(X, 0, -20.2, 0, 1.5): f.loft([(0, 1.6, -.6), (0, 1.7, .3), (0, 2.3, .7)], [(.5, .6), (.55, .7), (.4, .55)], 'c8ae80', PLASTER, 12, fine=2); f.blob(0, 3.1, .8, .38, 'c8ae80', PLASTER, 1.2, 12); f.loft([(0, 2.9, 1.1), (0, 2.2, 1.15)], [(.3, .16), (.22, .1)], 'a88a5c', FUR, 9); f.lathe(0, 3.4, .8, [(.36, 0), (.4, .5), (.42, .55)], 'c8ae80', PLASTER, 14); [f.box(q * .3, 0, .6, .3, 1.5, .36, 'c8ae80', PLASTER) for q in (-1, 1)]; [f.loft([(e * .3, 2.2 + .1 * k, .2), (e * (.7 + .1 * k), 3.0 + .3 * k, -.4)], [(.1, .2), (.03, .1)], 'b89a6a', PLASTER, 6) for k in range(4)]
    f.box(-1.4, 8.4, -23, 8.4, 1.6, 5, M, STONE); merlons(f, -1.4, 10, -21, 8.4, B, step=1.0, h=.8, d=.5)
    s.box(-1.4, .03, -9, 1.6, .06, 11, '5aa8c0', PLASTER); [s.box(-1.4 + e * .95, .0, -9, .3, .22, 11, 'efe2c4', STONE) for e in (-1, 1)]; s.lathe(-1.4, 0, -5.6, [(1.5, 0), (1.5, .3), (1.3, .32), (1.25, .2)], 'efe2c4', STONE, 8, smooth=False); s.lathe(-1.4, 0, -5.6, [(.16, 0), (.12, .8), (.5, .95), (.55, 1.05)], 'efe2c4', STONE, 14); [s.loft([(-1.4, 1.1, -5.6), (-1.4 + cos(a) * .3, 1.6, -5.6 + sin(a) * .3), (-1.4 + cos(a) * .6, .9, -5.6 + sin(a) * .6)], [.02, .025, .012], 'd8f0f8', GLOW, 5, fine=3) for a in [tau * i / 9 for i in range(9)]]
    for z in (-5.6, -7.8, -10, -12.2, -14.4):
        for x in (-4.1, 1.7): s.loft([(x, 0, z), (x, 1.2, z), (x, 3.0, z), (x, 4.8, z)], [.12, .5, .42, .03], ('3a5a34', '46683c')[int(z) % 2], LEAF, 10, fine=3)
    [s.blob(x + r.uniform(-.2, .2), .3, z, .22, c, LEAF, .8, 7) for x in (-3.0, .3) for i, z in enumerate(np.arange(-3.8, -13, -.42)) for c in (('d84a5a', 'f0d060', 'f4ecdc', '5a8a48')[i % 4],)]
    [man(s, x, 0, z, 1.76, c, 'b07a54', yaw=y, spear=sp, helm=hh) for x, z, c, y, sp, hh in ((-3.4, -3.2, '7a4aa0', .4, 3.2, GOLD), (2.7, -3.6, 'e0a83a', -.4, 3.2, GOLD), (-5.4, -4.2, 'e0a83a', .5, 3.2, GOLD), (4.4, -4.6, '7a4aa0', -.5, 3.2, GOLD), (-7.4, -5.0, '2f8a80', .6, 0, None))]
    [crag(f, x, -2, z, w, h, 16, 'b89a88') for x, z, w, h in ((-30, -70, 46, 14), (20, -78, 60, 18))]; [tree(f, x, 0, z, 4.5, ('5a7a3c', '6f8f4a', 'f0c0c8'), n=14) for x, z in ((-15, -22), (13, -21), (17, -28), (-20, -30))]
@stage
def Moctezuma(s, f):
    r = s.rng; W = 'd8ccb4'  # Tenochtitlan by night, seen from a palace roof across the plaza
    with f.push(-5.6, -3, -34):  # the great temple and its two shrines
        for k in range(5): f.box(0, 3.1 * k, -k * .9, 24 - 3.4 * k, 3.1, 19 - 3 * k, mix(W, 'a04030', .1 * (k % 2)), STONE, top=.95); f.box(0, 3.1 * k + 2.7, -k * .9, 24.2 - 3.4 * k, .4, 19.2 - 3 * k, 'b0402e', PLASTER)
        for e in (-1, 1): [f.box(e * 2.1, .52 * k, 9.6 - .32 * k, 2.8, .52, .5, 'c0b49a', STONE) for k in range(30)]; [f.loft([(e * 2.1 + q * 1.65, 0, 10), (e * 2.1 + q * 1.65, 15.4, .4)], [(.28, .28)] * 2, 'b0402e', PLASTER, 6) for q in (-1, 1)]; f.box(e * 2.5, 15.5, -4, 3.8, 3.0, 3.4, ('2f6a9a', 'c03a2a')[e > 0], PLASTER); f.box(e * 2.5, 15.5, -2.2, 1.5, 2.2, .1, '150c0a', PLAIN); f.box(e * 2.5, 18.5, -4, 4.1, 3.6, 3.6, W, PLASTER, top=.8); [f.box(e * 2.5 - 1.5 + q * .75, 19 + .9 * j, -2.15 - .06 * j, .4, .4, .1, ('efe6d2', '2f6a9a')[e < 0], PLASTER) for q in range(5) for j in range(3)]; f.lathe(e * 2.1, 15.6, .9, [(.4, 0), (.6, .6)], '6a5a4a', STONE, 10); f.lathe(e * 2.1, 16.1, .9, [(.5, 0), (.4, .8), (.02, 2)], 'ff8a30', GLOW, 8)
    for i in range(38): x = -40 + i * 2.2; house(f, x, -48 - r.random() * 16, r.uniform(2, 3.4), r.uniform(1.5, 3.8), 3, (W, 'c0a888', 'b0584a')[i % 3], y=-3, kind='flat', win=(2, 1), wc='ffb050' if i % 2 else '1a1210')
    smooth_pyramid(f, 17, -44, 15, 10, 'c8b898', -3, .8, 6); smooth_pyramid(f, -28, -46, 14, 9, 'c8b898', -3, .8, 6)
    s.box(-1, 0, -5.6, 22, .7, .7, W, STONE); [s.box(-11 + i * 1.5, .7, -5.6, .8, .55, .6, 'b0402e', STONE, top=.7) for i in range(15)]
    def serpent(x, z, yaw):
        with s.push(x, 0, z, yaw, .9): c = '4a8a6a'; s.box(0, 0, -.6, 1.0, .9, 1.6, c, STONE); s.box(0, .75, .4, .95, .5, 1.3, c, STONE, top=.9); s.box(0, .05, .4, .85, .3, 1.2, c, STONE); s.box(0, .35, .5, .6, .4, .9, '8a2018', PLASTER); [s.loft([(e * .32, .78, .95), (e * .32, .4, 1.05)], [.07, .01], 'f0e8d4', PLASTER, 6) for e in (-1, 1)]; [s.blob(e * .42, 1.2, .3, .14, 'f0e8d4', PLASTER, 1, 9) for e in (-1, 1)]; [s.blob(e * .46, 1.2, .38, .07, '1a100c', PLAIN, 1, 7) for e in (-1, 1)]; [s.loft([(cos(a) * .4, .9 + sin(a) * .5, -.5), (cos(a) * 1.0, .9 + sin(a) * 1.1, -.65)], [(.16, .05), (.05, .02)], ('c03a2a', 'e8c040', '4a8a6a')[i % 3], PLASTER, 5) for i, a in enumerate([.1 + i * .36 for i in range(9)])]
    serpent(-3.4, -3.4, .4); serpent(3.4, -3.8, -.4)
    with s.push(-6.2, 2.5, -4.9, 0, 1, pi / 2): s.lathe(0, 0, 0, [(1.7, 0), (1.7, .3), (1.5, .36), (1.45, .28), (1.05, .28), (1.0, .36), (.6, .36), (.55, .5), (.001, .5)], 'b8a078', STONE, 36); [s.loft([(cos(a) * .7, .34, sin(a) * .7), (cos(a) * 1.4, .34, sin(a) * 1.4)], [(.16, .04), (.02, .02)], 'c05a3a', PLASTER, 4) for a in [tau * i / 8 for i in range(8)]]; [s.blob(cos(a) * 1.25, .3, sin(a) * 1.25, .1, 'd8c490', PLASTER, 1, 6) for a in [tau * (i + .5) / 20 for i in range(20)]]; [s.blob(e * .2, .5, -.12, .08, '2a1a12', PLAIN, 1, 6) for e in (-1, 1)]
    s.box(-6.2, 0, -5.1, 1.4, 1.0, .8, W, STONE)
    for x, z in ((-1.9, -2.7), (2.2, -2.9), (-8.8, -4.4)): s.lathe(x, 0, z, [(.34, 0), (.2, .12), (.16, .7), (.4, .95), (.46, 1.15), (.4, 1.18)], '7a4a34', PLASTER, 16)
    [man(s, x, 0, z, 1.72, c, '8a5634', yaw=y, helm=h, spear=2.9, cape=k) for x, z, c, h, y, k in ((-4.9, -2.9, 'c8a058', 'c8a058', .6, None), (4.8, -3.4, '2f6a4a', 'b08030', -.6, '2f6a4a'))]; [[s.loft([(x + cos(a) * .1, 1.7, z), (x + cos(a) * .5, 1.75 + sin(a) * .7, z - .1)], [(.03, .02), (.09, .02)], ('2f9a6a', 'c03a2a', 'e8c040')[i % 3], LEAF, 5) for i, a in enumerate([.2 + i * .34 for i in range(9)])] for x, z in ((-4.9, -3.0), (4.8, -3.5))]
@stage
def Amanirenas(s, f):
    S0 = 'b8683c'; r = s.rng  # the steep pyramids of Meroe, and Augustus face down under the threshold
    def kush(g, x, z, w, y=0):
        h = w * 1.55; g.box(x, y, z, w, h, w, S0, STONE, top=.12); [g.box(x + e * w * .47, y, z + w * .47, w * .07, h * .25, w * .07, 'd08a58', STONE) for e in (-1, 1)]; g.box(x, y, z + w * .62, w * .44, h * .3, w * .4, S0, STONE); [g.box(x + e * w * .17, y, z + w * .85, w * .17, h * .4, w * .12, 'd08a58', STONE, top=.85) for e in (-1, 1)]; g.box(x, y, z + w * .86, w * .14, h * .22, w * .1, '20100c', PLAIN); [g.box(x, y + h * q, z, w * (1 - .88 * q) + .06, .05, w * (1 - .88 * q) + .06, '8a4a2c', STONE) for q in (.2, .4, .6, .8)]
    kush(s, -5.2, -10.5, 4.6); kush(s, -11, -13, 5.4); kush(s, 6.6, -12, 4.8); [kush(f, x, z, w) for x, z, w in ((-1.6, -20, 5), (-16, -22, 6), (12, -21, 6), (4.6, -28, 6), (-8.6, -30, 7), (20, -30, 7))]
    elephant(s, 4.6, -5.4, .95, -.7, ('1b4c7a', 'c8963c')); [man(s, x, 0, z, 1.76, c, '3a241a', yaw=y, spear=3.0) for x, z, c, y in ((3.1, -4.0, 'efe2c4', -.4), (-3.9, -4.4, 'c8963c', .5), (-5.1, -4.9, 'efe2c4', .5), (-6.3, -5.4, 'c8963c', .5))]
    s.box(-2.9, 0, -2.6, 1.5, .3, 1.1, 'd08a58', STONE); [s.box(-2.9 + e * 1.1, 0, -2.9, .5, 2.7, .5, 'd08a58', STONE, top=.9) for e in (-1, 1)]; s.box(-2.9, 2.7, -2.9, 3.0, .4, .7, 'd08a58', STONE); s.blob(-2.9, 2.95, -2.5, .16, 'e8b040', METAL, 1, 12); [s.loft([(-2.9 + e * .15, 2.95, -2.5), (-2.9 + e * .7, 3.06, -2.5), (-2.9 + e * 1.2, 2.95, -2.5)], [(.03, .1), (.03, .12), (.01, .04)], 'e8b040', METAL, 5) for e in (-1, 1)]
    s.blob(-2.75, .42, -2.15, .22, '5a7a68', METAL, .9, 16); s.loft([(-2.75, .42, -2.0), (-2.72, .33, -1.8), (-2.7, .3, -1.72)], [(.16, .14), (.13, .12), (.05, .05)], '5a7a68', METAL, 10, fine=2); [s.blob(-2.75 + .2 * cos(a), .52, -2.18 + .16 * sin(a), .055, '4a6a58', METAL, 1, 6) for a in [i * .5 for i in range(12)]]
    flag(s, 2.2, 0, -3.2, 4.2, 1.5, .9, '1b4c7a', .1, fork=.5); [tree(f, x, 0, z, h, ('6a6a34', '7a7a3c'), n=22, spread=.5, flat=.35, t=.6) for x, z, h in ((-22, -18, 6), (15, -15, 5.5), (26, -24, 7))]
    [s.box(x, 0, -7.4, .3, .8, .3, 'b8683c', STONE) for x in ()]
@stage
def Pakal(s, f):
    W = 'cfc6b0'; R = 'a8483a'; r = s.rng  # Palenque under the milky way, the jungle breathing
    def temple(g, x, y, z, w, n, h):
        for k in range(n): g.box(x, y + h * k, z - k * .35, w * (1 - k / n * .62), h, w * .7 * (1 - k / n * .55), mix(W, '6f7a5a', .12 + .12 * (k % 2)), STONE, top=.95)
        T = y + h * n; q = w * .4; g.box(x, T, z - n * .35, q, h * 1.7, q * .5, mix(W, R, .5), PLASTER); [g.box(x - q * .36 + q * .18 * i, T, z - n * .35 + q * .26, q * .09, h * 1.3, .1, '140e0c', PLAIN) for i in range(5)]; g.box(x, T + h * 1.7, z - n * .35, q * 1.08, h * 1.1, q * .55, R, PLASTER, top=.7); g.box(x, T + h * 2.8, z - n * .35, q * .62, h * 1.8, q * .1, W, STONE); [g.box(x - q * .22 + q * .147 * i, T + h * (3.0 + .7 * j), z - n * .35 + q * .06, q * .08, h * .45, .1, '1a1c2a', PLAIN) for i in range(4) for j in range(2)]
        [g.box(x, y + h * n * i / (n * 3), z + w * .37 - i * (w * .37) / (n * 3) * .82, w * .22, h / 3, .5, 'dcd4c0', STONE) for i in range(n * 3)]
    temple(s, -6.2, 0, -17, 14, 8, .9); temple(f, 9, 0, -30, 14, 6, 1.0); temple(f, -22, 0, -36, 16, 7, 1.1)
    with s.push(3.9, 0, -12.5): s.box(0, 0, 0, 6, 1.5, 4, W, STONE, top=.95); [s.box(0, 1.5 + 1.75 * k, 0, 2.6 - .2 * k, 1.55, 2.6 - .2 * k, mix(W, R, .15), STONE) for k in range(4)]; [s.box(0, 1.5 + 1.75 * k + 1.5, 0, 2.9 - .2 * k, .25, 2.9 - .2 * k, W, STONE) for k in range(4)]; [s.box(0, 1.8 + 1.75 * k, 1.31 - .1 * k, .8, 1.0, .06, 'ffa040' if k % 2 else '140e0c', GLOW if k % 2 else PLAIN) for k in range(4)]; s.box(0, 8.5, 0, 2.3, 1.3, 2.3, R, STONE, top=.5)
    for x, z, h in ((-3.1, -3.1, 2.7), (2.7, -3.9, 2.4)):  # carved stelae
        s.box(x, 0, z, 1.1, .3, .8, W, STONE); s.box(x, .3, z, .84, h - .3, .34, W, STONE, top=.94); man(s, x, .45, z + .16, h * .66, R, 'b88a68'); [s.box(x + e * .33, .5 + .24 * k, z + .18, .16, .18, .05, ('4a8a7a', R, 'd8b050')[k % 3], PLASTER) for e in (-1, 1) for k in range(int((h - .8) / .24))]; [s.loft([(x + cos(a) * .12, h * .82, z + .24), (x + cos(a) * .36, h * .82 + sin(a) * .4, z + .22)], [(.05, .03), (.02, .02)], '2f9a7a', PLASTER, 5) for a in [.2 + i * .4 for i in range(8)]]
    s.lathe(-1.9, 0, -2.5, [(.3, 0), (.2, .1), (.22, .5), (.36, .75), (.34, .85)], R, PLASTER, 14); s.lathe(2.0, 0, -2.6, [(.3, 0), (.2, .1), (.22, .5), (.36, .75), (.34, .85)], R, PLASTER, 14)
    J = ('24483a', '2f5a40', '1f3c34'); [tree(s if z > -14 else f, x, 0, z, h, J, n=20, trunk='3a3428') for x, z, h in ((-11.6, -7.6, 8), (8.4, -7.4, 8.4), (-14.5, -11, 10), (11.5, -10.5, 10), (-1.0, -24, 9), (17, -22, 12), (-14, -26, 12), (25, -34, 13), (-32, -30, 13))]
    for x, z in ((-4.6, -3.8), (3.9, -3.4), (-6.6, -4.8), (5.5, -4.4)): [s.loft([(x, 0, z), (x + cos(a) * .4, .9, z + sin(a) * .4), (x + cos(a) * 1.0, .75, z + sin(a) * 1.0)], [(.03, .02), (.16, .02), (.01, .01)], J[i % 3], LEAF, 5, fine=2) for i, a in enumerate([i * .8 for i in range(8)])]
@stage
def Augustus(s, f):
    M = 'f0e8d8'; r = s.rng  # the new forum, all of it marble
    f.temple(-6.6, 1.8, -25, 13, 17, 9.5, M, 'c0674a', 8, 9); f.box(-6.6, 0, -24.6, 15.5, 1.8, 21, 'd8ccb4', STONE); [f.box(-6.6, .3 * k, -13.6 + -.5 * k + .8, 10, .3, .6, 'e4dac4', STONE) for k in range(6)]
    f.temple(8.4, 1.0, -30, 9, 12, 7, M, 'c0674a', 6, 7)
    for i in range(7): column(s, 5.0 + i * .75, 0, -5.6 - i * 1.55, .3, 4.6, M, 20, flutes=14)
    [s.box(5.0 + i * .75 + .37, 4.6, -5.6 - i * 1.55 - .78, .7, .55, 1.95, M, STONE, yaw=.45) for i in range(6)]
    def quad(x, y, z, k):
        with s.push(x, y, z, .1, k): [horse(s, -.9 + .6 * i, .9, 'd8a83c', 0, .8, mane='b8862c') for i in range(4)]; [wheel(s, e * .55, .45, -1.0, .42, GOLD, 8, pi / 2) for e in (-1, 1)]; s.box(0, .5, -1.0, .9, .8, .7, GOLD, METAL); man(s, 0, .6, -1.0, 1.7, GOLD, GOLD)
    s.box(-4.6, 0, -8.6, 4.6, 5.4, 2.0, M, STONE); s.box(-4.6, 0, -7.55, 1.9, 3.3, .2, '6a5a4a', PLAIN); voussoirs(s, -4.6, 3.2, -7.5, 1.0, .35, .3, (M, 'd8ccb4'), n=13); [column(s, -4.6 + q, 0, -7.4, .2, 4.2, M, 16) for q in (-2.0, -1.35, 1.35, 2.0)]; s.box(-4.6, 4.2, -7.5, 4.9, .4, .5, 'd8ccb4', STONE); s.box(-4.6, 4.7, -7.55, 3.0, .5, .1, 'c8a050', METAL); quad(-4.6, 5.4, -8.6, .8)
    statue(s, -2.7, 0, -3.2, 2.7, 'e8e0d0'); statue(s, -8.6, 0, -5.2, 3.2, 'e8e0d0')
    for x, z in ((-1.75, -2.9), (2.5, -3.0)): s.rod((x, 0, z), (x, 3.0, z), .035, OAK, WOOD); s.box(x, 2.5, z, .5, .38, .05, 'a02a30', PLASTER); [s.lathe(x, 1.3 + .3 * k, z + .03, [(.001, 0), (.13, .02), (.13, .05), (.001, .07)], GOLD, METAL, 14) for k in range(3)]; s.blob(x, 3.12, z, .1, GOLD, METAL, 1.2, 8); [s.loft([(x, 3.1, z), (x + e * .25, 3.35, z), (x + e * .42, 3.55, z)], [(.03, .06), (.03, .1), (.01, .03)], GOLD, METAL, 5) for e in (-1, 1)]
    [man(s, x, 0, z, 1.72, c, 'c89a78', yaw=y) for x, z, c, y in ((-6.4, -4.6, 'f0e8d8', .7), (-7.2, -5.0, 'f0e8d8', -.8), (3.6, -5.2, 'f0e8d8', -.4), (4.3, -4.7, 'c8a0a0', -.8), (-1.2, -10, 'f0e8d8', .3), (.4, -12, 'a86a5a', .2))]; [man(s, x, 0, z, 1.78, 'a02a30', 'c08a64', yaw=y, helm='c8ccd0', crest='c03a30', spear=2.8, cape='8a2028') for x, z, y in ((3.0, -3.9, -.4), (-3.6, -4.2, .4))]
    [tree(f, x, 0, z, 7, ('4a6a34', '587a3e'), n=20, spread=.4, flat=.4, t=.66) for x, z in ((-19, -26), (17, -24), (22, -32), (1.2, -40))]; [f.box(-34 + i * 4.4, 0, -56 - (i % 3) * 3, 4, 3 + (i * 7 % 5), 4, ('d8b890', 'c89a78', 'e0d0b0')[i % 3], PLASTER) for i in range(16)]; [f.hip(-34 + i * 4.4, 3 + (i * 7 % 5), -56 - (i % 3) * 3, 4, 1.3, 4, 'b5644a', TILE) for i in range(16)]
@stage
def Ashoka(s, f):
    T = 'dcae7c'; r = s.rng  # Sanchi: the dome, the carved gate and the wheel, a thousand lamps at dusk
    with f.push(-7.4, 0, -27): f.lathe(0, 0, 0, [(9.4, 0), (9.4, 2.4), (8.4, 2.4), (8.3, 3.0)], T, STONE, 40); f.dome(0, 3.0, 0, 8.2, 7.4, 'efd8b0', STONE, 40, 14, .12); f.box(0, 10, 0, 2.6, 1.3, 2.6, T, STONE); f.rod((0, 11.3, 0), (0, 14.4, 0), .14, T, STONE); [f.lathe(0, 11.9 + .8 * k, 0, [(1.3 - .3 * k, 0), (.1, .3)], GOLD, METAL, 20) for k in range(3)]; [f.box(cos(a) * 10.2, 0, sin(a) * 10.2, .3, 2.0, .3, T, STONE) for a in [tau * i / 44 for i in range(44)]]; [f.lathe(0, .5 + .6 * k, 0, [(10.32, 0), (10.32, .3), (10.08, .3), (10.08, 0)], T, STONE, 40) for k in range(3)]
    with s.push(-5.4, 0, -10.6, .12):  # the torana
        for e in (-1, 1): s.box(e * 1.75, 0, 0, .62, 4.6, .62, T, STONE); [s.box(e * 1.75, .4 + .95 * k, .3, .5, .7, .08, 'c8925c', STONE) for k in range(4)]; [man(s, e * 1.75 + q * .13, .45 + .95 * k, .36, .62, 'b87a48', 'b87a48') for k in range(4) for q in (-1, 1)]; elephant(s, e * 1.75, .1, .22, 0, None, T); s.stack and None
        for k in range(3): Y = 4.9 + 1.0 * k; s.loft([(-3.3, Y - .06, 0), (-1.6, Y, 0), (0, Y + .12, 0), (1.6, Y, 0), (3.3, Y - .06, 0)], [(.24, .2)] * 5, T, STONE, 8, fine=3); [s.lathe(e * 3.3, Y - .08, .0, [(.001, 0)], T, STONE, 3) for e in (-1, 1)]; [s.blob(e * 3.3, Y - .04, .06, .27, 'c8925c', STONE, 1, 10) for e in (-1, 1)]; k < 2 and [s.box(q, Y + .2, 0, .22, .62, .22, T, STONE) for q in (-1.75, -.6, .6, 1.75)]
        with s.push(0, 7.7, 0, 0, 1, pi / 2): s.lathe(0, -.05, 0, [(.62, 0), (.62, .1), (.5, .1), (.5, 0)], GOLD, METAL, 28); [s.rod((0, 0, 0), (cos(a) * .55, 0, sin(a) * .55), .025, GOLD, METAL) for a in [tau * i / 16 for i in range(16)]]
    s.lathe(3.6, 0, -7.4, [(.5, 0), (.36, .1), (.3, 5.0), (.5, 5.3), (.55, 5.6), (.5, 5.7)], 'e8d4b0', STONE, 22)  # the lions
    for a in (.5, .5 + pi / 2, .5 + pi, .5 - pi / 2):
        with s.push(3.6, 5.7, -7.4, a, .9): s.loft([(0, .1, .3), (0, .5, .26), (0, .95, .3)], [(.2, .16), (.26, .22), (.24, .24)], 'e8d4b0', PLASTER, 10, fine=2); s.blob(0, 1.08, .42, .24, 'e8d4b0', FUR, 1.1, 10); s.box(0, .95, .66, .2, .16, .14, 'e8d4b0', PLASTER)
    [elephant(s, x, z, k, y, ('c4632a', GOLD)) for x, z, k, y in ((5.6, -5.6, .8, -.8),)]; tree(s, -10.2, 0, -7.6, 7.6, ('5a7a34', '6f9040', '86a24a'), n=46, spread=.46, flat=.6, t=.34)
    [man(s, x, 0, z, 1.66, 'd87a2a', '8a5634', yaw=y, pose=p) for x, z, y, p in ((-3.5, -4.2, .5, 'stand'), (-4.4, -4.5, .5, 'stand'), (-5.3, -4.8, .5, 'stand'), (2.8, -4.0, -.4, 'stand'), (-8.7, -5.6, .6, 'kneel'), (-9.7, -5.4, .6, 'kneel'))]
    for i in range(44): x = -8 + i * .38; z = -2.9 - .35 * abs(sin(i * 1.7)); abs(x - .1) > 1.5 and (s.lathe(x, 0, z, [(.035, 0), (.075, .05), (.06, .05)], 'a8683e', PLASTER, 8), s.lathe(x, .05, z, [(.02, 0), (.022, .03), (.001, .1)], 'ffb040', GLOW, 6))
    [palm(f, x, 0, z, h, 14) for x, z, h in ((9, -19, 9), (12, -24, 10), (-21, -21, 9), (18, -28, 11))]
@stage
def Genghis(s, f):
    r = s.rng; W = ('7d4f33', 'b08a56', '3a2a22', '9a9088', 'd8ccb8')  # the great camp on the Kherlen, winter grass and blue sky
    s.box(-5.6, .75, -9.4, 7.4, .3, 6.4, OAK, WOOD); [wheel(s, -5.6 + e * 3.0, .8, -6.1, .8, OAK, 12) for e in (-1, -.33, .33, 1)]; ger(s, -5.6, -9.4, 6.0, 3.8, 'f0ece0', '2f5d86', .0, 1.05); s.lathe(-5.6, 4.85, -9.4, [(.5, 0), (.02, .9)], GOLD, METAL, 12); [s.box(-5.6, .1 + .2 * k, -5.9 + -.2 * k + .5, 1.5, .2, .3, '8a5a34', WOOD) for k in range(4)]
    [ger(f if z < -18 else s, x, z, 4.4, 2.6, ('e4dcc8', 'd8ceb8')[i % 2], ('2f5d86', 'b03a2a')[i % 2], .2 * i) for i, (x, z) in enumerate(((7.0, -13), (-14, -16), (12, -20), (.6, -23), (-9, -26), (-22, -24), (20, -28), (8, -32), (-16, -36), (-2, -38)))]
    tug(s, -2.5, -2.8, 4.4, 'efe8da'); tug(s, 2.7, -3.2, 4.4, 'efe8da'); tug(s, -1.4, -4.6, 5.0, '1c1714'); [tug(s, 3.6 + i * .7, -5.4 - i * .4, 5.0, 'efe8da') for i in range(5)]
    [horse(s, x, z, W[i % 5], y, 1, rider=(('2f5d86', '8a3a2a', '4a5a3a')[i % 3], 'c08a60', IRON, 3.3), cloth_='b03a2a') for i, (x, z, y) in enumerate(((-3.6, -4.8, .5), (3.7, -4.5, -.5), (5.2, -5.2, -.5), (6.8, -5.9, -.5)))]; [horse(f, -24 + i * 2.1, -17 - (i % 3) * 1.8, W[i % 5], .1, 1, rider=('3a4a5a', 'c08a60', IRON, 3.2)) for i in range(22) if abs(-24 + i * 2.1 + 5.6) > 4]
    s.rod((-3.2, 0, -2.0), (-3.2, 1.35, -2.0), .04, OAK, WOOD); s.rod((-3.5, 1.35, -2.0), (-2.9, 1.35, -2.0), .04, OAK, WOOD); s.loft([(-3.2, 1.4, -2.05), (-3.2, 1.65, -2.0), (-3.2, 1.86, -1.95)], [(.08, .08), (.14, .13), (.08, .08)], '4a3222', LEAF, 9, fine=2); s.blob(-3.2, 1.95, -1.92, .07, '6a4a2c', LEAF, 1, 8); s.loft([(-3.2, 1.95, -1.86), (-3.2, 1.9, -1.78)], [.025, .005], GOLD, METAL, 5); [s.loft([(-3.2 + e * .1, 1.75, -2.02), (-3.2 + e * .2, 1.55, -2.08), (-3.2 + e * .12, 1.2, -2.12)], [(.03, .08), (.04, .1), (.01, .03)], '3a281c', LEAF, 6, fine=2) for e in (-1, 1)]
    rug(s, .1, -1.0, 3.8, 2.4, '2f5d86', GOLD); [crag(f, x, -2, z, w, h, 20, c, rough=.1) for x, z, w, h, c in ((-40, -80, 60, 13, '8a8a68'), (10, -96, 80, 17, '8f94a0'), (52, -84, 50, 12, '8a8a68'))]; crag(f, 10, 11, -97, 34, 6.5, 14, 'eef2f6', rough=.12)
@stage
def Elizabeth(s, f):
    r = s.rng; O = '5a3820'  # a long gallery at Greenwich, the fleet lying off the windows
    s.box(-1, 0, -7.6, 22, 1.2, .3, O, WOOD); [s.box(-11.5 + i * .95, .2, -7.42, .72, .8, .06, '6a4428', WOOD) for i in range(23)]; s.box(-1, 5.0, -7.6, 22, 1.4, .3, O, WOOD); [s.box(-11.5 + i * .95, 5.15, -7.42, .72, .5, .06, GOLD if i % 2 else 'a02a34', PLASTER) for i in range(23)]
    for x in (-10.8, -7.3, -3.8, -.3, 3.2, 6.7): s.box(x, 0, -7.4, .5, 5.2, .5, O, WOOD); s.lathe(x, 1.2, -7.1, [(.16, 0), (.11, .2), (.11, 3.2), (.18, 3.5)], '7a4e2c', WOOD, 12)
    for x0 in (-9.05, -5.55, -2.05, 1.45, 4.95):
        [s.rod((x0 + q * 1.0, 1.2, -7.55), (x0 + q * 1.0, 5.0, -7.55), .05, 'd8ccb4', STONE) for q in (-1, 0, 1)]; s.rod((x0 - 1.5, 3.5, -7.55), (x0 + 1.5, 3.5, -7.55), .05, 'd8ccb4', STONE)
        for i in range(-9, 10): 
            for e in (-1, 1):
                a, b = x0 + i * .36, x0 + i * .36 + e * 3.8; y0, y1 = 1.2, 5.0; lo, hi = x0 - 1.5, x0 + 1.5; P = [(a, y0), (b, y1)]
                t0 = max(0, min(((lo if e > 0 else hi) - a) / (b - a), 1)); t1 = max(0, min(((hi if e > 0 else lo) - a) / (b - a), 1)); t1 > t0 + .02 and s.rod((a + (b - a) * t0, y0 + 3.8 * t0, -7.6), (a + (b - a) * t1, y0 + 3.8 * t1, -7.6), .009, '4a4640', PLAIN, n=3)
    [cloth(s, x, 5.0, -7.1, .8, 4.6, '8c2438', 0, wave=.2, turns=2.4, m=20) for x in (-7.7, -4.2, 3.0)]
    with s.push(3.5, 0, -4.6, -.35):  # chair of state under a cloth of estate
        s.box(0, 0, 0, 2.8, .25, 2.2, O, WOOD); s.box(0, .25, 0, 1.0, .5, .9, '8c2438', PLASTER); s.box(0, .75, -.42, 1.0, 1.3, .12, '8c2438', PLASTER); [s.lathe(e * .5, .25, q, [(.06, 0), (.05, .9), (.08, .95), (.001, 1.05)], GOLD, METAL, 9) for e in (-1, 1) for q in (.4,)]; [s.lathe(e * .5, .25, -.42, [(.06, 0), (.05, 1.9), (.1, 2.0), (.001, 2.15)], GOLD, METAL, 9) for e in (-1, 1)]; cloth(s, -1.2, 4.3, -.9, 2.4, 4.0, lambda u, v: GOLD if abs(u - .5) > .44 or v > .95 or hypot(u - .5, (v - .28) * 1.6) < .1 else '8c2438', 0, wave=.06, turns=2); s.box(0, 4.3, -.1, 2.6, .12, 1.8, '8c2438', PLASTER); [s.box(-1.2 + .2 * i, 4.0, .78, .17, .34, .04, GOLD if i % 2 else 'efe6d2', PLASTER) for i in range(13)]
    with s.push(-3.2, 0, -3.4, .3): s.box(0, .82, 0, 1.7, .1, .9, O, WOOD); [s.lathe(e * .7, 0, q * .32, [(.07, 0), (.1, .4), (.05, .7), (.07, .82)], O, WOOD, 10) for e in (-1, 1) for q in (-1, 1)]; s.box(0, .9, 0, 1.75, .03, .95, '8c2438', PLASTER); s.lathe(-.4, .93, 0, [(.18, 0), (.05, .06), (.04, .16)], GOLD, METAL, 12); s.blob(-.4, 1.38, 0, .3, '3f7a94', PLASTER, 1, 20); [s.blob(-.4 + .28 * cos(a), 1.38 + .1 * sin(a * 3), .28 * sin(a), .1, 'b8a060', PLASTER, .8, 7) for a in (.4, 1.1, 1.9, 2.7)]; s.lathe(-.4, 1.36, 0, [(.36, 0), (.36, .04), (.33, .04), (.33, 0)], GOLD, METAL, 24); s.box(.4, .94, .1, .6, .02, .45, 'efe2c0', PLASTER, yaw=.2); [candle(s, .75, .93, -.25, .3), candle(s, .62, .93, -.32, .22)]
    with s.push(-6.2, 0, -5.2, .4): s.box(0, 1.1, 0, 1.9, 1.5, .1, GOLD, WOOD); s.box(0, 1.2, .06, 1.65, 1.28, .03, '3a5a70', PLASTER); [(s.box(-.5 + .45 * i, 1.55, .09, .3, .09, .02, '3a2418', PLAIN), s.box(-.5 + .45 * i, 1.68, .09, .22, .3, .02, 'efe2c0', PLAIN)) for i in range(3)]; s.box(0, 1.2, .085, 1.65, .33, .02, '2a5a58', PLAIN); [s.rod((e * .7, 0, .3), (e * .35, 2.7, -.05), .03, OAK, WOOD) for e in (-1, 1)]; s.rod((0, 0, -.9), (0, 2.6, -.05), .03, OAK, WOOD)
    [man(s, x, 0, z, 1.68, c, 'e0b498', yaw=y, pants='efe6d2' if p else None) for x, z, c, y, p in ((-4.9, -4.4, '2a2430', .5, 1), (-5.7, -4.0, '6a2a34', .6, 1), (5.6, -4.4, '2a4a4a', -.6, 0))]; [s.lathe(x, 1.44, z, [(.1, 0), (.2, .02), (.1, .05)], 'f4f0e6', PLASTER, 14) for x, z in ((-4.9, -4.4), (-5.7, -4.0), (5.6, -4.4))]
    def galleon(x, z, L, yaw, k):
        with f.push(x, -1.6, z, yaw, L / 10):
            f.loft([(-5, 1.6, 0), (-4, .9, 0), (0, .5, 0), (3.6, .8, 0), (5, 1.6, 0)], [(.9, .6), (1.3, 1.1), (1.5, 1.1), (1.1, 1.0), (.3, .5)], '6a4426', WOOD, 12, fine=4); f.box(-4.1, 1.6, 0, 2.2, 1.9, 1.9, '7a5230', WOOD); f.box(3.6, 1.5, 0, 1.6, 1.1, 1.6, '7a5230', WOOD); f.box(-.2, 1.35, 1.46, 8, .14, .06, GOLD, PLASTER); [f.box(-3 + i * 1.0, .9, 1.45, .3, .3, .08, '1a1210', PLAIN) for i in range(7)]; f.rod((4.8, 1.8, 0), (7.4, 3.2, 0), .1, OAK, WOOD)
            for mx, mh in ((-3.4, 7), (0, 9.4), (3, 7.8)): f.rod((mx, 1, 0), (mx, mh, 0), .12, OAK, WOOD); [f.box(mx + .1 + .55 * sin(pi * (j + .5) / 7), mh * (a + (b - a) * j / 7), 0, .1, mh * (b - a) / 7 + .03, 2 * w * (1 - .12 * j / 7), 'efe6d0', PLASTER) for a, b, w in ((.3, .6, 1.9), (.66, .88, 1.4)) for j in range(7)]; cloth(f, mx, mh + .5, 0, 1.6, .5, 'c03038', .2, fork=.5)
    galleon(-9.5, -24, 9, .5, 0); galleon(2.4, -30, 10, .3, 1); galleon(-20, -36, 11, .6, 2); galleon(12, -40, 11, .2, 3); galleon(-6, -48, 11, .4, 4)
    [f.box(-46 + i * 7, -1.6, -78, 8, 2.5 + (i % 3), 6, '6a7a5a', EARTH) for i in range(15)]
@stage
def Shaka(s, f):
    r = s.rng; T = ('b09050', 'a08044', 'c0a060')  # kwaBulawayo: the royal kraal, the regiments in their colours
    def hut(g, x, z, w, c): g.dome(x, 0, z, w * .5, w * .42, c, THATCH, 22, 9, .02, .12); [g.lathe(x, w * .42 * q, z, [(w * .5 * sqrt(max(0, 1 - q * q)) * 1.03, 0), (w * .5 * sqrt(max(0, 1 - q * q)) * 1.02, .05)], '7a5a2c', THATCH, 22) for q in (.25, .5, .72)]; g.dome(x, 0, z + w * .47, w * .11, w * .19, '1c120c', PLAIN, 10, 4)
    [hut(s, x, z, w, T[i % 3]) for i, (x, z, w) in enumerate(((-6.4, -7.4, 4.4), (-10.8, -9.6, 4.6), (6.6, -8.6, 4.4), (10.8, -11, 4.6)))]; [hut(f, 24 * sin(a), -24 - 9 * cos(a), 4.6, T[i % 3]) for i, a in enumerate(np.linspace(-1.5, 1.5, 15))]
    s.name == 'Near' and [s.loft([(x, 0, z), (x + r.uniform(-.06, .06), r.uniform(1.3, 1.8), z)], [.07, .03], '6a5030', WOOD, 5) for x, z in [(-14 + i * .3, -13 + 1.5 * sin(i * .1)) for i in range(94)]]
    def impi(g, x, z, sh, yaw):
        with g.push(x, 0, z, yaw):
            man(g, 0, 0, 0, 1.78, '6a4a30', '3f281c'); g.lathe(0, .72, 0, [(.26, 0), (.2, .22)], 'c8a878', FUR, 12); [g.lathe(e * .1, .25, .03, [(.1, 0), (.07, .16)], 'efe8da', FUR, 8) for e in (-1, 1)]; g.lathe(0, 1.62, .01, [(.115, 0), (.12, .06)], 'c89050', FUR, 12); g.loft([(0, 1.72, .08), (0, 2.15, .02)], [(.02, .02), (.05, .02)], 'efe8da', LEAF, 5)
            g.loft([(-.1, .35, .34), (-.1, .7, .37), (-.1, 1.05, .38), (-.1, 1.4, .37), (-.1, 1.72, .34)], [(.03, .02), (.27, .03), (.32, .035), (.27, .03), (.03, .02)], sh, FUR, 14, fine=2); g.rod((-.1, .15, .33), (-.1, 1.95, .33), .014, OAK, WOOD); [g.box(-.1 + e * .055, .55 + .16 * k, .4, .05, .09, .02, '2a1c12' if sh != '2a1c14' else 'efe8da', PLAIN) for e in (-1, 1) for k in range(6)]; g.rod((.36, .7, .3), (.36, 1.9, .24), .012, OAK, WOOD); g.lathe(.36, 1.85, .24, [(.012, 0), (.045, .1), (.001, .42)], 'c8ccd0', METAL, 6)
    for i in range(7): impi(s, -3.0 - i * .85, -3.7 - i * .42, 'efe8da', .5)
    for i in range(6): impi(s, 3.1 + i * .85, -3.9 - i * .42, '2a1c14', -.5)
    [impi(f, -13 + i * 1.0, -16.5, ('8a4a2a', 'efe8da')[i % 2], 0) for i in range(27) if abs(-13 + i) > 0]
    with s.push(-1.75, 0, -2.6): s.lathe(0, 0, 0, [(.3, 0), (.46, .3), (.4, .62), (.2, .7), (.24, .78)], '7a4a2c', PLASTER, 16); s.lathe(0, .34, 0, [(.47, 0), (.45, .1)], '2a1a12', PLASTER, 16)
    s.box(2.1, 0, -3.0, .8, .12, .6, '5a3a22', WOOD); s.box(2.1, .12, -3.0, .2, .4, .2, '5a3a22', WOOD); s.box(2.1, .5, -3.0, .9, .12, .55, '5a3a22', WOOD, top=1.05); s.loft([(2.1, .64, -3.3), (2.1, .67, -3.0), (2.1, .5, -2.6)], [(.4, .02), (.42, .03), (.25, .02)], 'c89a50', FUR, 8, fine=2)
    [tree(f, x, 0, z, h, ('7a8038', '8f9444'), n=24, spread=.52, flat=.3, t=.62) for x, z, h in ((-17, -18, 6.5), (16, -19, 6), (-28, -30, 8), (28, -32, 8), (4, -40, 7))]; [crag(f, x, -3, z, w, h, 22, '8a8a58', rough=.09) for x, z, w, h in ((-34, -74, 54, 15), (14, -88, 70, 19), (56, -76, 46, 13))]
@stage
def Napoleon(s, f):
    r = s.rng; B = '26376a'  # the sun of Austerlitz coming through the mist
    def grenadier(g, x, z, yaw=0, k=1.): man(g, x, 0, z, 1.76, B, 'd8a888', yaw=yaw, pants='efe8da'); g.lathe(x, 1.6 * k, z - .01, [(.12, 0), (.16, .16), (.13, .34), (.02, .4)], '1c1614', FUR, 12); g.box(x, 1.02, z + .12, .1, .42, .05, 'efe8da', PLAIN, yaw); [g.blob(x + e * .22, 1.42, z, .07, 'c03038', FUR, .6, 6) for e in (-1, 1)]; g.rod((x + .26, .5, z + .14), (x + .28, 2.1, z + .1), .018, '4a3020', WOOD); g.rod((x + .28, 2.1, z + .1), (x + .29, 2.6, z + .09), .008, 'd0d4d8', METAL); g.loft([(x + .1, 1.95, z), (x + .15, 2.2, z)], [.03, .04], 'c03038', FUR, 5)
    for row in range(2): [grenadier(s, -11.5 + i * .82 + .3 * row, -7.4 - row * 1.1) for i in range(12)]
    [grenadier(f, -20 + i * 1.0, -20 - (i // 14) * .0 - 2 * (i % 2), 0) for i in range(26)]
    def cannon(g, x, z, yaw):
        with g.push(x, 0, z, yaw): [wheel(g, e * .62, .68, 0, .68, '5a6a4a', 12, pi / 2, .08) for e in (-1, 1)]; g.rod((-.6, .68, 0), (.6, .68, 0), .06, IRON, METAL); g.loft([(0, .75, .1), (0, .5, -1.0), (0, .06, -2.0)], [(.18, .14), (.16, .12), (.12, .06)], '5a6a4a', WOOD, 6); g.loft([(0, .84, -.6), (0, .92, 0), (0, 1.03, .85), (0, 1.05, 1.0)], [.17, .15, .11, .14], 'c08a3a', METAL, 14, fine=2); g.blob(0, .83, -.72, .07, 'c08a3a', METAL)
    cannon(s, 3.2, -3.7, -.45); cannon(s, 5.4, -4.7, -.4); cannon(s, 7.8, -5.8, -.35); [s.blob(2.2 + .16 * (i % 4) + .08 * (i // 4), .08 + .13 * (i // 4), -3.0 - .0 * i, .08, '2a2a2c', METAL, 1, 9) for i in range(7)]
    tent(s, -5.7, -5.4, 4.4, 3.4, 'efe6d2', '4a6aa0', .2, fl='c03038')
    with s.push(-2.9, 0, -2.9, .35): s.box(0, .78, 0, 1.6, .06, 1.0, '6a4428', WOOD); [s.rod((e * .7, 0, q * .4), (-e * .7, .78, q * .4), .03, OAK, WOOD) for e in (-1, 1) for q in (-1, 1)]; s.box(0, .84, 0, 1.4, .015, .85, 'efe0b8', PLASTER, yaw=.05); [s.loft([(-.6, .86, -.3 + q * .25), (-.1, .86, -.1 + q * .2), (.6, .86, -.25 + q * .27)], [.012] * 3, ('3a6a9a', '8a5a34', 'a03030')[q], PLAIN, 4, fine=3) for q in range(3)]; [s.box(-.3 + .2 * i, .86, .2 - .1 * (i % 2), .1, .05, .05, (B, 'c03038')[i % 2], PLASTER) for i in range(5)]; s.lathe(.55, .85, .3, [(.05, 0), (.05, .03), (.03, .2), (.04, .3)], GOLD, METAL, 10)
    tri = lambda u, v: (B, 'f0ece0', 'c03038')[min(2, int(u * 3))]
    flag(s, -1.6, 0, -4.4, 4.7, 2.0, 1.4, tri, .15, wave=.12, m=24, n=12); flag(s, -9.4, 0, -6.6, 5.0, 1.7, 1.2, tri, .2, wave=.12, m=18); flag(s, 9.0, 0, -8, 5, 1.7, 1.2, tri, .1, m=18)
    horse(s, 2.4, -5.6, 'e8e2d8', -.9, 1.0, mane='cfc8bc', cloth_='8a2030'); [horse(f, 9 + i * 1.5, -15 - (i % 3) * 1.4, ('5a3420', '3a261c')[i % 2], -.3, 1, rider=('3a5a4a', 'd8a888', GOLD)) for i in range(10)]; [man(s, x, 0, z, 1.76, B, 'd8a888', yaw=y, pants='efe8da', helm=DARK) for x, z, y in ((-4.2, -3.6, .8), (-3.4, -4.4, .3))]
    with f.push(-15, 0, -32, .3): f.lathe(0, 0, 0, [(2.2, 0), (1.6, 6), (1.7, 6.2), (.05, 8)], 'b0a088', PLASTER, 12); [f.box(cos(a) * 2.5, 6.6 + sin(a) * 2.5, 1.9, .9, .1, .1, '6a5038', WOOD) for a in ()]; [f.rod((0, 6.4, 1.9), (cos(a) * 4.6, 6.4 + sin(a) * 4.6, 1.9), .12, OAK, WOOD) for a in (.6, .6 + pi / 2, .6 + pi, .6 - pi / 2)]; [f.box(cos(a) * 3, 6.4 + sin(a) * 3 - .4, 1.92, .8, .8, .04, 'd8ccb0', PLASTER) for a in (.6, .6 + pi / 2, .6 + pi, .6 - pi / 2)]
    [tree(f, x, 0, z, h, ('5a5a3a',), n=16, bare=True) for x, z, h in ((-23, -24, 7), (13, -25, 7.5), (21, -30, 8), (-4, -36, 7))]; [house(f, -3 + i * 3, -46, 2.6, 2.4, 3, 'd8ccb4', 1.8, win=(2, 1)) for i in range(6)]; f.box(5, 0, -48, 2.4, 6, 2.4, 'd8ccb4', PLASTER); f.lathe(5, 6, -48, [(1.4, 0), (.6, 1), (.03, 3.6)], '6a5a5a', TILE, 8)
@stage
def Warden(s, f):
    r = s.rng; P = ('3f5a44', '4a6a4c', '35503c')  # a ring of old stones above the clan's valley
    for i in range(11):
        a = -1.9 + i * .38; x, z = 7.8 * sin(a) - .6, -4.0 - 5.2 * cos(a); h = r.uniform(2.5, 3.8)
        s.loft([(x, -.2, z), (x + r.uniform(-.1, .1), h * .5, z), (x + r.uniform(-.15, .15), h, z)], [(.62, .36), (.56, .32), (.36, .22)], '80807a', ROCK, 8, fine=2, jitter=.1); i % 3 == 1 and s.loft([(x - .2, h * .3, z + .33), (x + .1, h * .5, z + .33), (x - .1, h * .7, z + .3)], [.03] * 3, 'a8483a', PLAIN, 5, fine=3)
    [s.box(.0 + x, 3.1, z, 2.8, .5, .8, '80807a', ROCK, yaw=y) for x, z, y in ()]
    with s.push(-2.2, 0, -3.0): [s.rock(.55 * cos(a), 0, .55 * sin(a), .26, .22, .24, '6a6a64', ROCK, 6) for a in [tau * i / 10 for i in range(10)]]; [s.rod((.4 * cos(a), .05, .4 * sin(a)), (-.05 * cos(a), .6, -.05 * sin(a)), .06, '4a3020', WOOD) for a in [tau * i / 6 for i in range(6)]]
    def cairn(x, z): [s.rock(x + r.uniform(-.05, .05), .3 * k, z, .8 - .14 * k, .34, .7 - .12 * k, '7a7a74', ROCK, 7) for k in range(5)]; [s.loft([(x + e * .1, 1.55, z), (x + e * .45, 1.9, z), (x + e * .4, 2.4, z), (x + e * .7, 2.7, z)], [.05, .04, .03, .006], 'd8ccb0', PLASTER, 6, fine=3) for e in (-1, 1)]; [s.loft([(x + e * .43, 2.0, z), (x + e * .7, 2.2, z)], [.03, .005], 'd8ccb0', PLASTER, 5) for e in (-1, 1)]; s.blob(x, 1.6, z + .1, .13, 'e4dac4', PLASTER, 1.2, 8)
    cairn(-4.2, -3.4); cairn(3.2, -3.6)
    [man(s, x, 0, z, 1.78, c, 'c89a78', yaw=y, cape=k, spear=sp, pants='4a3a2c') for x, z, c, k, y, sp in ((-3.6, -5.0, '5a4a3a', '7a6a58', .4, 2.8), (-5.6, -5.0, '4a5a48', '4a3a2c', .5, 0), (2.4, -5.0, '6a4a3a', '6a6258', -.3, 2.8), (4.8, -4.8, '4a4a54', '4a3a2c', -.6, 0))]
    [conifer(s, x, -.2, z, h, P) for x, z, h in ((-10.6, -7, 8), (-12.8, -10, 10), (8.8, -7.6, 8.6), (11.4, -10, 10), (-9.0, -12.5, 10.4), (6.6, -13, 10))]; [conifer(f, r.uniform(-36, 36), -.6, -20 - r.random() * 26, r.uniform(7, 12), P, tiers=6) for _ in range(60)]
    [(f.box(x, 0, z, 4, 1.7, 6, '5a3c26', WOOD), f.gable(x, 1.6, z, 4.6, 2.8, 6.6, '6a5a3c', THATCH, over=.2)) for x, z in ((-4, -17), (3, -21), (-13, -20))]
    for x, z, w, h in ((-26, -78, 44, 26), (14, -92, 56, 32), (54, -80, 40, 24)): crag(f, x, -4, z, w, h, 26, '66707c', rough=.2); crag(f, x, h * .5, z, w * .5, h * .52, 14, 'e2eaf0', rough=.2)
@stage
def Envoy(s, f):
    r = s.rng; W = 'f0e2c8'  # the quay of a free city, everything for sale
    s.box(-1, -1.6, -5.6, 26, 1.62, 1.0, 'c8b490', STONE); [s.cyl(x, 0, -5.4, .17, .55, '6a5a4a', STONE, 10) for x in (-9, -6, -3, 2.4, 5.4, 8.4)]
    def amphora(x, z, k, c, lay=0):
        with s.push(x, .22 * k if lay else 0, z, lay, k, pi / 2 if lay else 0): s.lathe(0, 0, 0, [(.05, 0), (.2, .3), (.24, .6), (.12, .9), (.08, 1.05), (.11, 1.1)], c, PLASTER, 14); [s.loft([(e * .09, 1.04, 0), (e * .22, .98, 0), (e * .2, .76, 0)], [.025] * 3, c, PLASTER, 5, fine=2) for e in (-1, 1)]
    [amphora(x, z, k, c) for x, z, k, c in ((-2.4, -2.9, .85, 'b5643c'), (-2.9, -3.2, .9, 'c07a4c'), (-3.4, -2.9, .8, 'a85a38'), (-2.7, -3.7, .85, 'b5643c'), (2.5, -3.0, .85, 'c07a4c'), (2.95, -3.4, .9, 'a85a38'))]
    [(s.box(x, y, z, w, w * .8, w, ('8a5f3a', '7a5230')[i % 2], WOOD, yaw=a), [s.box(x, y + w * .8 * q, z, w * 1.02, .05, w * 1.02, '5a3c24', WOOD, yaw=a) for q in (.06, .9)]) for i, (x, y, z, w, a) in enumerate(((-4.7, 0, -3.8, .95, .2), (-5.7, 0, -3.9, .9, -.1), (-5.1, .76, -3.85, .8, .4), (4.3, 0, -3.8, .95, .3), (5.4, 0, -4.1, .9, 0)))]
    [(s.lathe(x, 0, z, [(.36, 0), (.44, .24), (.4, .36)], 'b08a54', THATCH, 16), [s.blob(x + r.uniform(-.26, .26), .38 + r.random() * .08, z + r.uniform(-.26, .26), .08, c, PLASTER, 1, 6) for _ in range(20)]) for x, z, c in ((-1.8, -2.3, 'e88a2a'), (1.95, -2.4, 'a02a3a'), (3.6, -2.9, 'e8c840'))]
    st = lambda u, v: '2c7a86' if int(u * 6) % 2 else 'f0e2c8'
    for x, z in ((-7.6, -4.4),): [s.rod((x + e * 1.4, 0, z + q * .8), (x + e * 1.4, 2.5 + .3 * (q < 0), z + q * .8), .05, OAK, WOOD) for e in (-1, 1) for q in (-1, 1)]; s.box(x, .9, z, 2.8, .1, 1.4, OAK, WOOD); [s.add([(x - 1.6 + .4 * i, 2.85, z - .9), (x - 1.2 + .4 * i, 2.85, z - .9), (x - 1.2 + .4 * i, 2.35, z + 1.1), (x - 1.6 + .4 * i, 2.35, z + 1.1)], [(0, 1, 2, 3), (3, 2, 1, 0)], ('2c7a86', 'f0e2c8')[i % 2], PLASTER, sheet=True) for i in range(8)]; [s.loft([(x - 1.1 + i * .55, 1.05, z - .5), (x - 1.1 + i * .55, 1.08, z + .5)], [(.2, .08)] * 2, ('8a2a4a', 'd8a03a', '2a5a8a', '4a7a3a', 'c0503a')[i], PLASTER, 9) for i in range(5)]
    boat(s, -5.2, -8.6, 9, 2.4, 1.1, '7a4a2c', yaw=.12, y=-1.2, sail=st, mast=6.6, rise=1.5, men=3); boat(s, 6.6, -9.4, 9, 2.4, 1.1, '5a3a28', yaw=-.15, y=-1.2, sail='d8783a', mast=6.4, rise=1.5, lateen=True); [boat(f, x, z, 9, 2.4, 1.1, '6a4428', yaw=y, y=-1.2, sail=c, mast=6.5, lateen=True) for x, z, y, c in ((-15, -20, .3, 'f0e2c8'), (1.5, -24, -.1, '2c7a86'), (16, -26, .2, 'f0e2c8'))]
    for i in range(48): x = -36 + (i * 7.3) % 72; k = i % 4; h = r.uniform(2.2, 4.0); house(f, x, -40 - k * 4, r.uniform(2.6, 4), h, 4, (W, 'e0c49a', 'f4ecdc', 'e8b890')[i % 4], None if i % 3 else 1.3, y=-1 + k * 2.4, kind='flat' if i % 3 else 'gable', win=(2, 2), rc='c0674a')
    [onion(f, x, y, z, w, w * 1.2, c, bulge=.05) for x, y, z, w, c in ((-9, 12, -56, 3.4, '2c7a86'), (11, 10, -54, 2.4, 'e0a83a'))]; f.cyl(-9, 6, -56, 3.4, 6, W, PLASTER, 20); f.cyl(11, 6, -54, 2.4, 4, W, PLASTER, 18); tower(f, -18, -38, 3, 11, W, y=-1); tower(f, 21, -38, 3, 9, W, y=-1)
    [man(s, x, 0, z, 1.7, c, k, yaw=y) for x, z, c, k, y in ((-3.9, -4.5, 'd8783a', '6a4430', .5), (-6.6, -3.4, 'f0e2c8', 'a87450', -2.4), (3.3, -4.4, '2c7a86', 'c89a78', -.5), (6.4, -3.6, '8a2a4a', '4a2f20', -.8))]
@stage
def David(s, f):
    L = 'e4c896'; r = s.rng; G = ('7a8a5a', '8a9a68', '66784a')  # sunrise on the City of David, the tent of the Ark before him
    def court(g, x, z, w, h, d, y=0, i=0): g.box(x, y, z, w, h, d, (L, 'd8b880', 'ecd6ac')[i % 3], STONE); [g.box(x + e * w * .47, y + h, z, w * .06, .35, d, L, STONE) for e in (-1, 1)]; g.box(x, y + h, z + d * .47, w, .35, d * .06, L, STONE); [g.box(x - w * .25 + w * .5 * q, y + h * .45, z + d * .5, w * .13, h * .3, .06, '4a3424', PLAIN) for q in range(2)]
    for k in range(6):  # the city climbs its ridge
        for i in range(11 - k): x = -20 + i * 2.9 + k * 1.5 + r.uniform(-.4, .4); court(f, x, -25 - k * 3.2, r.uniform(2.2, 3.1), r.uniform(1.9, 2.9), 2.8, .6 + k * 1.95, i + k)
        f.box(-6, -2, -26 - k * 3.2, 32 - k * 2.4, 2.6 + k * 1.95, 3.2, 'c8a878', ROCK)
    wall(f, -6, -21, 34, 3.6, 1.4, L, step=1.0); [tower(f, x, -20.6, 2.8, 5.6, L) for x in (-21, -12.5, -1.4, 9.6)]; f.box(-7, 0, -20.2, 2.2, 2.8, .4, '3a2618', WOOD); voussoirs(f, -7, 2.4, -20.1, 1.1, .4, .3, (L, 'c8a878'), n=11)
    with f.push(-8, 13.4, -44): f.box(0, 0, 0, 9, 4.6, 6, L, STONE); merlons(f, 0, 4.6, 3, 9, L, step=.9, h=.6, d=.4); [f.cyl(-3.4 + 1.7 * i, 0, 3.6, .3, 3.8, '9a5a34', WOOD, 10) for i in range(5)]; f.box(0, 3.8, 3.5, 9.2, .5, 1.2, '9a5a34', WOOD)
    with s.push(-5.4, 0, -8.2, .28):  # the tent of the Ark
        n = 9; [s.rod((-2.9 + 5.8 * i / (n - 1), 0, 1.9), (-2.9 + 5.8 * i / (n - 1), 3.1, 1.9), .07, GOLD, METAL, n=9) for i in range(0, n, 2)]; [s.lathe(-2.9 + 5.8 * i / (n - 1), 0, 1.9, [(.14, 0), (.12, .16)], 'c3c8cc', METAL, 10) for i in range(0, n, 2)]
        [cloth(s, x, 3.05, 1.85, 1.35, 3.0, lambda u, v: ('2f4a9a', '7a2a6a', 'b0303a', 'efe6d2')[int(v * 16) % 4] if v < .25 else ('2f4a9a' if abs(u - .5) > .4 else 'efe6d2'), 0, wave=.1, turns=1.8) for x in (-2.9, 1.55)]
        s.add([(-3.3, 3.1, 2.2), (3.3, 3.1, 2.2), (3.3, 3.5, -.4), (-3.3, 3.5, -.4), (3.4, 2.9, -3), (-3.4, 2.9, -3)], [(0, 1, 2, 3), (3, 2, 1, 0), (3, 2, 4, 5), (5, 4, 2, 3)], '8a4a34', PLASTER, sheet=True); [s.box(e * 3.2, 0, -.6, .1, 3.0, 4.8, 'c8a070', PLASTER) for e in (-1, 1)]; s.box(0, 0, -3, 6.4, 3, .1, '5a2a4a', PLASTER)
        s.box(0, .55, -.4, 1.5, .75, .9, 'f0b838', METAL); s.box(0, 1.3, -.4, 1.62, .1, 1.0, 'f8cc50', METAL); [s.rod((-1.6, .7, -.4 + q * .52), (1.6, .7, -.4 + q * .52), .045, 'f0b838', METAL) for q in (-1, 1)]; s.box(0, 0, -.4, 1.9, .55, 1.3, '7a5a3a', STONE)
        for e in (-1, 1): s.loft([(e * .5, 1.4, -.4), (e * .48, 1.65, -.4), (e * .4, 1.9, -.4)], [(.12, .14), (.11, .12), (.07, .07)], 'f8cc50', METAL, 9, fine=2); s.blob(e * .36, 2.0, -.4, .085, 'f8cc50', METAL, 1.1, 9); [s.loft([(e * .52, 1.75, -.4 + q * .1), (e * .5, 2.25, -.4 + q * .24), (e * .06, 2.36, -.4 + q * .2)], [(.05, .1), (.05, .15), (.01, .03)], 'f8cc50', METAL, 6, fine=3) for q in (-1, 1)]
    X, Z = 2.5, -3.1; s.lathe(X, 0, Z, [(.34, 0), (.3, .1), (.08, .16), (.06, .8)], 'f0b838', METAL, 16); s.rod((X, .7, Z), (X, 1.75, Z), .04, 'f0b838', METAL)  # the lampstand
    [s.loft([(X, 1.0 + .16 * (3 - k), Z), (X + e * .22 * k * .8, 1.05 + .16 * (3 - k), Z), (X + e * .22 * k, 1.4, Z), (X + e * .22 * k, 1.75, Z)], [.035] * 4, 'f0b838', METAL, 7, fine=4) for k in (1, 2, 3) for e in (-1, 1)]; [(s.lathe(X + .22 * k, 1.75, Z, [(.03, 0), (.07, .06), (.05, .07)], 'f0b838', METAL, 9), s.lathe(X + .22 * k, 1.82, Z, [(.025, 0), (.028, .05), (.001, .17)], 'ffc050', GLOW, 6)) for k in range(-3, 4)]
    [tree(s, x, 0, z, h, G, trunk='7a6a54', n=30, spread=.42, flat=.7, t=.3) for x, z, h in ((6.4, -7.0, 4.6), (-10.8, -6.6, 5.2), (9.8, -9, 5))]; [tree(f, r.uniform(-30, 26), 0, -15 - r.random() * 4, r.uniform(2.6, 3.8), G, trunk='7a6a54', n=12) for _ in range(12)]
    [man(s, x, 0, z, 1.72, c, 'b07a54', yaw=y, spear=sp, helm=hh, shield=sh) for x, z, c, y, sp, hh, sh in ((3.9, -4.4, '2f4a9a', -.5, 3.0, BRONZE, .36), (-2.9, -4.6, '2f4a9a', .4, 3.0, BRONZE, .36), (-7.8, -4.8, 'efe6d2', .5, 0, None, None), (-8.6, -5.4, 'efe6d2', .5, 0, None, None), (5.2, -5.0, 'b0303a', -.6, 0, None, None))]
    s.box(-2.5, 0, -2.6, .7, .5, .5, L, STONE); s.box(1.9, 0, -2.2, .01, .01, .01, L, STONE)
    [crag(f, x, -3, z, w, h, 20, 'c0a080', rough=.08) for x, z, w, h in ((-46, -78, 50, 13), (30, -72, 60, 15))]

# ---- 0.32
def ridge(g, n, x0, x1, z, h, col, seed=1., d=22, y=-3):
    for i in range(n): a = x0 + (x1 - x0) * i / max(1, n - 1); crag(g, a, y, z - 6 * (i % 3), (x1 - x0) / n * 1.7, h * (.62 + .38 * abs(sin(i * 2.3 + seed))), d, col, rough=.12)
def bison(g, x, z, yaw, k=1.):
    with g.push(x, 0, z, yaw, k): g.loft([(0, 1.0, -1.0), (0, 1.12, -.4), (0, 1.38, .35), (0, 1.15, .85)], [(.3, .34), (.38, .42), (.44, .58), (.3, .38)], '4a3222', FUR, 12, fine=3); g.loft([(0, 1.1, .85), (0, .85, 1.2), (0, .62, 1.35)], [(.28, .34), (.22, .26), (.13, .14)], '2a1c14', FUR, 9); [g.loft([(e * .2, .98, 1.12), (e * .36, 1.05, 1.15), (e * .34, 1.24, 1.13)], [.05, .04, .008], '1a1512', PLAIN, 6, fine=2) for e in (-1, 1)]; [g.loft([(e * .2, .9, q), (e * .2, .45, q), (e * .2, 0, q + .03)], [.13, .07, .07], '2f2018', FUR, 7) for e in (-1, 1) for q in (-.75, .55)]
def tipi(g, x, z, r, h, col, band, yaw=0):
    with g.push(x, 0, z, yaw): g.lathe(0, 0, 0, [(r, 0), (r * .52, h * .47), (r * .1, h * .92)], col, PLASTER, 22); g.lathe(0, 0, 0, [(r * 1.01, 0), (r * .88, h * .13)], band, PLASTER, 22); [g.lathe(0, h * q, 0, [(r * (1 - q * .97) * 1.012, 0), (r * (1 - (q + .03) * .97) * 1.012, h * .03)], c, PLASTER, 22) for q, c in ((.3, band), (.36, '2a2420'), (.62, band))]; [g.rod((sin(a) * r * .1, h * .86, cos(a) * r * .1), (sin(a) * r * -.34, h * 1.2, cos(a) * r * -.34), .035, OAK, WOOD, .02, 5) for a in np.linspace(0, tau, 9, False)]; g.add([(-r * .2, .1, r * .985), (r * .2, .1, r * .985), (r * .1, h * .36, r * .655), (-r * .1, h * .36, r * .655)], [(0, 1, 2, 3), (3, 2, 1, 0)], '1a1410', PLAIN, sheet=True)
@stage
def Quanah(s, f):
    r = s.rng  # the staked plains at dusk, his people's camp and the last great herd below Palo Duro's red wall
    for x, z, a, h, c, b in ((-5.6, -7.2, 2.3, 6.2, 'ead9b4', '8a3026'), (-10.4, -9.5, 2.1, 5.8, 'dcc79c', '3a5a7a'), (5.6, -9.2, 2.1, 5.6, 'e2d0a8', 'a86a24'), (-15.4, -13, 2.2, 6.0, 'e6d6b0', '8a3026'), (10.4, -13.6, 2.2, 6.0, 'd8c498', '2f6a5a'), (.8, -15.6, 2.1, 5.8, 'ead9b4', '6a3a6a')): tipi(s, x, z, a, h, c, b, x * .1)
    horse(s, 2.9, -4.1, 'c8a070', -.7, 1.04, mane='2a1c14', cloth_='8a3026'); horse(s, -3.4, -4.6, 'efe6d6', 1.0, 1.0, mane='3a2a20', cloth_='3a5a7a')
    s.rod((-2.2, 0, -2.6), (-2.2, 2.75, -2.6), .035, OAK, WOOD); s.lathe(-2.2, 2.0, -2.55, [(.001, 0)], 'e0c890', PLAIN, 3)
    with s.push(-2.2, 1.95, -2.52, .2, 1, pi / 2): s.lathe(0, 0, 0, [(.5, 0), (.48, .03), (.001, .06)], 'ead9b4', PLASTER, 26); s.lathe(0, .035, 0, [(.36, 0), (.3, .025)], '8a3026', PLASTER, 26); s.lathe(0, .05, 0, [(.14, 0), (.001, .02)], '3a5a7a', PLASTER, 16)
    [s.loft([(-2.2 + .13 * i, 1.5, -2.5), (-2.2 + .14 * i, 1.0, -2.48)], [(.035, .008), (.012, .004)], ('f4efe2', '2a2420')[i % 2], FUR, 5) for i in range(-3, 4)]
    [man(s, x, 0, z, 1.76, c, 'a8683f', yaw=y, spear=sp) for x, z, c, y, sp in ((4.4, -5.0, 'd2ad78', -.7, 0), (-4.7, -5.0, '8a3026', .6, 2.7), (-7.4, -5.6, 'd2ad78', .9, 0), (7.0, -6.2, '3a5a7a', -.8, 2.6))]
    s.lathe(1.6, 0, -4.4, [(.5, 0), (.36, .12)], '6a5a4a', STONE, 12); [s.rod((1.6 + cos(a) * .4, .05, -4.4 + sin(a) * .4), (1.6, .5, -4.4), .05, '4a3222', WOOD) for a in (0, 1.3, 2.6, 3.9, 5.2)]
    [bison(f, -34 + (i * 7.7) % 62, -24 - (i * 5.3) % 20, (i * 1.7) % 6, 1.25) for i in range(46)]
    for i in range(9): x = -48 + i * 12; [f.box(x, -1 + k * 2.6, -64 - abs(i - 4) * 1.5, 13.5 - k * 1.2, 2.7, 10 - k * 1.2, ('a8482c', 'c8693c', 'd89058', '9a3f2a')[k % 4], ROCK, top=.95, yaw=.1 * sin(i * 3)) for k in range(3 + (i * 7) % 3)]
    [f.lathe(x, 0, z, [(.0, 0), (.5, .4), (.7, .9), (.2, 1.4)], '7a7a48', LEAF, 7) for x, z in [(r.uniform(-30, 30), r.uniform(-20, -16)) for _ in range(26)]]
@stage
def Lincoln(s, f):
    M = 'e8e2d2'; T = f  # the unfinished dome of the Capitol, a camp on the Mall, four years in
    for x in (-7.4, -4.3, 3.6, 6.6): column(s, x, 0, -6.4, .42, 7.4, M, flutes=10, cap='f2ecdc')
    s.box(-.4, 7.4, -6.4, 17, .9, 1.4, M, STONE); s.box(-.4, 0, -6.4, 17.5, .16, 1.8, 'd8d0bc', STONE); [s.box(-.4, -.18 * k, -4.9 + .34 * k, 15 + k, .18, .5, M, STONE) for k in range(1, 3)]
    with T.push(-8, 0, -52): 
        T.box(0, 0, 0, 40, 9, 9, M, STONE); [T.cyl(-18.8 + i * 1.65, 1.6, 4.9, .36, 6, 'f2ecdc', PLASTER, 9) for i in range(24)]; T.box(0, 7.7, 4.8, 41, 1.3, 1.6, M, STONE); T.gable(0, 9, 4.8, 10, 2.4, 2, M, STONE); T.box(0, 9, 0, 14, 2.4, 9, M, STONE)
        T.cyl(0, 11.4, 0, 6, 4.4, 'efe8d8', PLASTER, 30); [T.cyl(cos(a) * 6.5, 11.4, sin(a) * 6.5, .28, 4.2, 'f8f2e4', PLASTER, 7) for a in np.linspace(0, tau, 26, False)]; T.cyl(0, 15.7, 0, 6.8, .5, M, PLASTER, 30); T.cyl(0, 16.2, 0, 5.2, 2, 'efe8d8', PLASTER, 30)
        [T.loft([(cos(a) * 5.2 * cos(b), 18.2 + 6.2 * sin(b), sin(a) * 5.2 * cos(b)) for b in np.linspace(0, 1.3, 8)], [.13] * 8, '6a6460', METAL, 5) for a in np.linspace(0, tau, 22, False)]; T.dome(0, 18.2, 0, 5.0, 3.0, 'f4eee0', PLASTER, 28); T.rod((2.2, 11, 7), (5.4, 27, 2), .16, OAK, WOOD); T.rod((5.4, 27, 2), (-3.4, 25, 1), .13, OAK, WOOD); T.rod((-3.4, 25, 1), (-3.4, 21, 1), .04, DARK, PLAIN); [T.rod((cos(a) * 5.7, 16, sin(a) * 5.7), (cos(a) * 5.4, 23, sin(a) * 5.4), .07, OAK, WOOD) for a in np.linspace(.2, 2.9, 9)]
    US = lambda u, v: ('26386a' if (int(u * 28) + int(v * 18)) % 3 else 'e8e6de') if u < .4 and v < .54 else ('b0303a' if int(v * 13) % 2 == 0 else 'f0ece0')
    flag(s, -2.9, 0, -4.0, 4.8, 2.5, 1.5, US, .1, wave=.12, m=34, n=26); flag(s, 9.0, 0, -8.2, 5.2, 2.3, 1.4, US, .15, wave=.12, m=30, n=26)
    [tent(f, -26 + i * 4.4, -26 - (i % 3) * 3.6, 3.0, 2.8, 'e8e0cc', 'dcd2ba', 0, fl='b0303a') for i in range(13)]
    def soldier(g, x, z, yaw): man(g, x, 0, z, 1.76, '26365c', 'c89a80', yaw=yaw, pants='5a7aa8'); g.lathe(x, 1.62, z, [(.13, 0), (.13, .07), (.1, .16), (.001, .17)], '1c2846', PLASTER, 10); g.rod((x + .26, .4, z + .16), (x + .27, 1.9, z + .12), .02, '4a3020', WOOD); g.rod((x + .27, 1.9, z + .12), (x + .27, 2.35, z + .11), .008, 'd0d4d8', METAL)
    [soldier(s, x, z, y) for x, z, y in ((-5.8, -4.6, .3), (-8.8, -5.0, .3), (5.1, -4.8, -.4), (8.0, -5.4, -.5))]; [soldier(f, -20 + i * 1.05, -19.5 - (i % 2) * 1.0, 0) for i in range(24)]
    s.box(2.4, 0, -2.9, .9, 1.0, .6, '5a3a26', WOOD); s.box(2.4, 1.0, -2.9, 1.0, .06, .7, '6a4630', WOOD); [s.box(2.3 + .05 * k, 1.06 + .03 * k, -2.9, .4, .03, .28, ('f0e8d4', 'e6dcc0')[k % 2], PLASTER, yaw=.15 * k) for k in range(4)]; s.cyl(2.72, 1.06, -2.8, .04, .09, '1a1a1e', METAL, 9); s.loft([(2.72, 1.12, -2.8), (2.8, 1.34, -2.86)], [(.004, .004), (.02, .006)], 'f4f0e4', PLAIN, 5)
    [tree(f, x, 0, z, h, ('8a6a3a', 'a8803a', '6f6a3a'), n=22) for x, z, h in ((-24, -30, 8), (17, -28, 9), (24, -34, 8), (12, -36, 7))]
@stage
def Darius(s, f):
    S1 = 'd8c49a'; B = '2f7f94'; G = 'e0b050'  # New Year at Persepolis, the nations climbing the great stair with gifts
    def bullcol(g, x, z, h, r=.55):
        g.lathe(x, 0, z, [(r * 1.5, 0), (r * 1.2, r), (r, r * 1.3)], S1, PLASTER, 20); g.cyl(x, r * 1.3, z, r * .86, h - r * 3.6, 'e4d4ae', PLASTER, 18, top=r * .74); [g.loft([(x + cos(a) * r * .84, h - r * 2.6, z + sin(a) * r * .84), (x + cos(a) * r * 1.15, h - r * 1.7, z + sin(a) * r * 1.15), (x + cos(a) * r * .8, h - r * 1.2, z + sin(a) * r * .8)], [r * .16] * 3, G, PLASTER, 6) for a in np.linspace(0, tau, 10, False)]
        for e in (-1, 1): g.loft([(x, h - r * .3, z), (x + e * r * 1.3, h - r * .2, z), (x + e * r * 1.75, h + r * .55, z), (x + e * r * 2.2, h + r * .4, z)], [(r * .55, r * .6), (r * .5, r * .55), (r * .36, r * .4), (r * .2, r * .24)], 'c8b48a', PLASTER, 9, fine=3); [g.loft([(x + e * r * 1.7, h + r * .8, z + q * r * .3), (x + e * r * 1.75, h + r * 1.25, z + q * r * .5)], [r * .1, r * .02], G, METAL, 6) for q in (-1, 1)]
    for x, z in ((-8.6, -8.4), (-3.2, -8.4), (3.6, -8.4), (9.0, -8.4), (-8.6, -14), (-3.2, -14), (3.6, -14), (9.0, -14)): bullcol(s, x, z, 9.6)
    for z in (-8.4, -14): s.box(.2, 9.7, z, 24, .7, 1.1, '7a4a2a', WOOD); s.box(.2, 10.4, z, 24.6, .5, 1.5, B, TILE); [s.lathe(-11 + i * 1.0, 10.64, z + .76, [(.001, 0)], G, PLAIN, 3) or s.blob(-11 + i * 1.0, 10.65, z + .78, .17, G, METAL, 1, 8) for i in range(23)]
    s.box(0, 0, -6.8, 26, .22, .8, 'cbb78c', STONE)
    for e in (-1, 1): [s.box(e * (1.9 + .36 * k) - .4, .0, -5.9, .38, .2 + .13 * k, 1.5, S1, STONE) for k in range(9)]
    with s.push(-6.4, 0, -4.9, .3): s.box(0, 0, 0, 1.7, .5, 1.3, G, METAL); s.box(0, .5, -.45, 1.3, 1.9, .16, '6a2a5a', PLASTER); [s.rod((e * .6, .5, .4), (e * .6, 1.2, .4), .05, G, METAL) for e in (-1, 1)]; s.box(0, .95, 0, 1.3, .12, .95, '8a2f6a', PLASTER); [s.blob(e * .62, 2.5, -.45, .12, G, METAL) for e in (-1, 1)]; [s.rod((e * 1.05, 0, q * .8), (e * 1.05, 3.6, q * .8), .05, G, METAL) for e in (-1, 1) for q in (-1, 1)]; s.box(0, 3.6, 0, 2.4, .14, 1.9, '6a2a5a', PLASTER); [s.lathe(-1.1 + .2 * i, 3.35, .96, [(.001, 0), (.05, .08), (.03, .25)], G, METAL, 6) for i in range(12)]
    gifts = (('b8483a', 0), ('3a6a8a', 1), ('e0c070', 2), ('5a7a4a', 0), ('8a4a7a', 1), ('d08a3a', 2), ('3a5a7a', 0), ('c8a058', 1))
    for i, (c, k) in enumerate(gifts):
        x = 3.0 + i * 1.15; z = -4.2 - i * .42; man(s, x, 0, z, 1.72, c, ('b07a54', '7a5038', 'c49070')[i % 3], yaw=-1.2); (s.lathe(x - .3, 1.1, z + .28, [(.05, 0), (.13, .12), (.08, .24), (.1, .28)], G, METAL, 10) if k == 0 else s.box(x - .3, 1.05, z + .28, .3, .16, .22, '7a4a2a', WOOD) if k == 1 else s.loft([(x - .34, 1.15, z + .1), (x - .3, 1.18, z + .5)], [.1, .1], c, PLASTER, 8))
    [man(s, x, 0, z, 1.8, ('d8a63a', '7a3a6a')[i % 2], 'b07a54', yaw=.35, spear=3.0, helm=G, shield=.38, shcol='8a5a34') for i, (x, z) in enumerate(((-2.5, -4.6), (-3.9, -4.9), (-9.0, -5.4), (-10.4, -5.8)))]
    for i in range(12): x = -30 + i * 5.4; f.lathe(x, 0, -34, [(.9, 0), (.7, .8), (.62, 9.5), (1, 10)], 'dcc8a0', PLASTER, 12); f.box(x, 10, -34, 5.6, .9, 1.6, B, TILE)
    f.box(0, 0, -36, 74, 3.2, 3, S1, STONE); [f.box(-34 + i * 2, 3.2, -35, 1.1, .9, .8, S1, STONE) for i in range(35)]; ridge(f, 9, -58, 58, -80, 24, 'b89a7c', 2.)
@stage
def Timur(s, f):
    T = '2a8fa8'; D = '1f5a8a'; S1 = 'dcc090'; G = 'e0b850'; W = 'efe6cc'  # the Registan rising in turquoise, skull-white dust, the army drawn up
    def portal(g, x, z, w, h, yaw=0):
        with g.push(x, 0, z, yaw):
            arcwall(g, 0, 0, 0, w, h, 2.0, w * .29, h * .5, S1, point=.35, soffit=D); voussoirs(g, 0, h * .5, 1.05, w * .29, .32, .2, (T, W, D), n=21, point=.35, legs=h * .5); g.box(0, 0, -1.1, w * .7, h * .84, .3, D, TILE)
            [g.box(e * w * .43, .4, 1.04, w * .11, h - .8, .1, T, TILE) for e in (-1, 1)]; g.box(0, h - .95, 1.05, w * .94, .75, .1, D, TILE); [g.box(-w * .42 + i * w * .07, h - .8, 1.12, w * .035, .45, .04, W, PLASTER) for i in range(13)]
            [g.box(e * w * .43, .9 + i * .62, 1.1, .3, .3, .06, (G, W)[i % 2], PLASTER, yaw=0) for e in (-1, 1) for i in range(int(h / .7))]
            for i in range(9):
                for j in range(3): g.box(-w * .24 + i * w * .06, .8 + j * h * .16, -.93, .22, .5, .05, (T, G)[(i + j) % 2], TILE)
    portal(s, -7.6, -15.5, 9.4, 11.4); portal(s, 8.6, -17.5, 8.6, 10.0, -.25)
    for x, z, h in ((-13.2, -15.4, 13.6), (-2.1, -15.4, 13.6), (3.5, -17.2, 12), (13.9, -19.6, 12)):
        s.cyl(x, 0, z, .8, h * .86, S1, PLASTER, 18, top=.62); [s.lathe(x, .8 + i * 1.15, z, [(.815 - .016 * i, 0), (.8 - .016 * i, .42)], (T, D, W)[i % 3], TILE, 18) for i in range(int(h * .72))]; s.lathe(x, h * .86, z, [(.62, 0), (1.0, .5), (1.0, .8), (.55, .82)], T, TILE, 18); s.dome(x, h * .86 + .8, z, .55, .9, T, TILE, 16)
    onion(f, -14, 9, -40, 5.4, 8.4, T, bulge=.2, ribs=34, n=40); f.cyl(-14, 0, -40, 5.2, 9, S1, PLASTER, 30); [f.lathe(-14, 3 + k * 1.8, -40, [(5.25, 0), (5.25, .7)], (D, W, T)[k % 3], TILE, 30) for k in range(3)]; onion(f, 12, 6, -44, 3.6, 5.4, D, bulge=.2, ribs=26, n=30); f.cyl(12, 0, -44, 3.5, 6, S1, PLASTER, 26)
    [man(s, x, 0, z, 1.78, c, 'c08a60', yaw=y, spear=3.3, helm='8f979c', shield=.42, shcol=T, plume='b8283a') for x, z, c, y in ((-3.0, -4.6, D, .4), (-4.6, -5.2, '7a2a24', .4), (-6.2, -5.8, D, .4), (3.4, -4.8, '7a2a24', -.4), (5.0, -5.4, D, -.4), (6.6, -6.0, '7a2a24', -.4))]
    [horse(f, -24 + i * 2.3, -24 - (i % 2) * 2.2, ('5a3a26', '2f221a', 'b89a78')[i % 3], .1, 1.1, rider=(('7a2a24', D)[i % 2], 'c08a60', '8f979c')) for i in range(21)]
    tug_col = 'e8e0d0'
    for x, z, h in ((-2.0, -3.6, 4.4), (8.4, -7, 5.0), (-9.6, -7.6, 5.0)): h = low(z, h); s.rod((x, 0, z), (x, h, z), .035, OAK, WOOD); [s.blob(x + e * dx, h * k + .1, z, .1, G, METAL, 1, 12) for e, dx, k in ((0, 0, 1), (-1, .16, .93), (1, .16, .93))]; s.lathe(x, h * .74, z, [(.2, 0), (.17, .3), (.05, .55)], tug_col, FUR, 12)
    with s.push(2.7, 0, -2.9, -.4): s.box(0, .5, 0, 1.1, .1, 1.1, '6a3f24', WOOD); [s.rod((e * .48, 0, q * .48), (e * .48, .5, q * .48), .04, OAK, WOOD) for e in (-1, 1) for q in (-1, 1)]; [s.box(-.4 + .1 * i + .05, .6, -.4 + .1 * j + .05, .1, .012, .1, ('efe6cc', '4a2a1a')[(i + j) % 2], WOOD) for i in range(8) for j in range(8)]; [s.lathe(-.35 + (i * .3) % .75, .612, -.35 + (i * .47) % .75, [(.035, 0), (.02, .05), (.03, .09), (.001, .13 + .02 * (i % 3))], ('efe6cc', '8a2f24')[i % 2], PLASTER, 8) for i in range(13)]
    ridge(f, 8, -56, 56, -78, 13, 'b8a084', 1.)
@stage
def MariaTheresa(s, f):
    W = 'f6f0e2'; G = 'e0b450'; r = s.rng  # the Great Gallery at Schönbrunn by candlelight, the garden and the Gloriette beyond the glass
    s.box(-9.3, 0, -7, .5, 9, 16, W, PLASTER); s.box(9.5, 0, -7, .5, 9, 16, W, PLASTER)
    for i in range(5):
        x = -8.0 + i * 3.6; arcwall(s, x, 0, -13.6, 3.6, 8.6, .5, 1.12, 5.0, W, soffit=G); voussoirs(s, x, 5.0, -13.3, 1.12, .12, .14, (G,), n=16, legs=5.0); [s.rod((x + e * .37, 0, -13.6), (x + e * .37, 6.0, -13.6), .035, W, WOOD) for e in (-1, 1)]; [s.box(x, 1.2 + k * 1.25, -13.6, 2.24, .05, .06, W, WOOD) for k in range(4)]
        s.box(x + 1.8, 0, -13.2, .42, 7.6, .16, W, PLASTER); s.box(x + 1.8, .5, -13.1, .24, 6.4, .06, G, METAL); s.lathe(x + 1.8, 7.4, -13.1, [(.1, 0), (.34, .3), (.3, .45)], G, METAL, 10); [cloth(s, x + (e * 1.12 if e < 0 else .62), 5.6, -13.1, .5, 5.4, 'a83a50', 0, wave=.2, turns=2) for e in (-1, 1)]
    s.box(0, 8.4, -13.3, 19, .5, .7, G, METAL); [s.lathe(-8.6 + i * .72, 8.15, -12.95, [(.08, 0), (.17, .16), (.12, .3)], W, PLASTER, 8) for i in range(25)]
    for x, z in ((-4.4, -7.4), (2.9, -8.6)):
        y = low(z, 4.7); s.rod((x, y, z), (x, 9, z), .03, G, METAL); [hang(s, x, y - .15 + k * .5, z, .3, 1.15 - .36 * k, G, 'ffd890', 14 - 4 * k) for k in range(3)]; [s.blob(x + cos(a) * 1.0, y - .36 - .08 * (i % 2), z + sin(a) * 1.0, .035, 'e8f2f8', GLASS, 1.7, 6) for i, a in enumerate(np.linspace(0, tau, 28, False))]; s.blob(x, y - .4, z, .14, 'e8f2f8', GLASS, 1.3, 10)
    with s.push(-5.6, 0, -4.4, .5): s.box(0, .42, 0, 1.3, .16, .9, 'b04058', PLASTER); s.box(0, .58, -.42, 1.3, 1.3, .12, 'b04058', PLASTER); s.loft([(-.68, 1.0, -.42), (-.6, 1.9, -.42), (0, 2.15, -.42), (.6, 1.9, -.42), (.68, 1.0, -.42)], [.06] * 5, G, METAL, 7, fine=3); [s.loft([(e * .64, .95, -.4), (e * .68, .98, .1), (e * .64, .5, .4)], [.05, .05, .05], G, METAL, 7, fine=3) for e in (-1, 1)]; [s.loft([(e * .58, .42, q * .38), (e * .66, .2, q * .46), (e * .58, 0, q * .42)], [.05, .04, .03], G, METAL, 6, fine=2) for e in (-1, 1) for q in (-1, 1)]; s.blob(0, 2.25, -.42, .13, G, METAL)
    with s.push(3.0, 0, -3.6, -.4):  # a harpsichord, for the boy who played here at six
        s.loft([(-.6, .82, .5), (-.55, .82, -.4), (-.3, .82, -1.3)], [(.5, .1), (.45, .1), (.16, .1)], W, PLASTER, 6); s.box(0, .74, .1, 1.3, .2, 1.1, W, PLASTER); s.box(0, .72, .1, 1.33, .04, 1.13, G, METAL); s.box(0, .9, .62, 1.0, .03, .2, 'f8f4e8', PLASTER); [s.box(-.48 + i * .055, .93, .59, .025, .02, .12, '1a1614', PLAIN) for i in range(18) if i % 7 not in (2, 6)]; [s.rod((e * .52, 0, q), (e * .52, .74, q), .04, G, METAL) for e in (-1, 1) for q in (.55, -.3)]; s.box(0, 1.0, .18, .6, .4, .03, 'f0e8d0', PLASTER)
    def dame(x, z, c, yaw): 
        with s.push(x, 0, z, yaw): s.lathe(0, 0, 0, [(.62, 0), (.6, .25), (.42, .75), (.16, 1.05)], c, PLASTER, 18, sz=.8); s.loft([(0, 1.0, 0), (0, 1.25, 0), (0, 1.4, 0)], [(.15, .11), (.19, .13), (.07, .07)], c, PLAIN, 10); s.cyl(0, 1.38, 0, .045, .1, 'f0c8b0', PLAIN, 7); s.blob(0, 1.56, .01, .095, 'f0c8b0', PLAIN, 1.25, 11); s.blob(0, 1.68, -.03, .13, 'e6ded0', FUR, 1.2, 10); [s.loft([(e * .19, 1.32, 0), (e * .28, 1.1, .1), (e * .12, 1.0, .24)], [.06, .05, .04], c, PLAIN, 6) for e in (-1, 1)]
    dame(-3.4, -5.2, '7a9ab8', .7); dame(-2.4, -6.0, 'd8a8a0', -.3); dame(6.2, -5.8, 'a8b88a', -.8); dame(7.4, -5.2, 'c89ab0', -.9); [man(s, x, 0, z, 1.76, c, 'ecc0a4', yaw=y, pants='efe8d8') for x, z, c, y in ((-7.4, -6.0, '8a3a4a', .8), (5.2, -6.4, '3a5a7a', -.3))]
    f.box(0, -.4, -44, 60, .4, 56, '5f8a48', LEAF); [f.box(e * (6 + k * 5), .02, -28 - q * 8, 3.6, .1, 6, ('d86a7a', 'f0e0b0', '8a6ab0')[(k + q) % 3], CROP) for e in (-1, 1) for k in range(3) for q in range(4)]; [f.box(e * 24, 0, -40, 2, 5, 44, '3f6a34', LEAF) for e in (-1, 1)]
    with f.push(-4, 7, -78): f.box(0, -7, 0, 70, 7, 14, '6a9450', LEAF, top=.7); [arcwall(f, -9 + i * 3.0, 0, 0, 3.0, 5.4, 1, 1.0, 3.0, 'f0e0b0', soffit='c8b080') for i in range(7) if i != 3]; f.box(0, 0, 0, 5.4, 7.4, 2, 'f0e0b0', PLASTER); voussoirs(f, 0, 4, 1.1, 1.5, .4, .3, ('f8f0d8',), n=11, legs=4); f.box(0, 7.4, 0, 21, .6, 1.6, 'f8f0d8', PLASTER) if 0 else None; f.box(0, 5.4, 0, 21.5, .5, 1.6, 'f8f0d8', PLASTER); f.blob(0, 8.4, 0, 1.0, G, METAL)
@stage
def Samudragupta(s, f):
    S1 = 'd8a870'; R = 'b8603a'; G = 'e8b848'  # the horse sacrifice by the Ganges: a golden post, a white stallion, a poet-king's garden
    with s.push(-6.2, 0, -10.6, .2):  # a Gupta shrine with its square tower and river-goddess door
        s.box(0, 0, 0, 7.6, .8, 6.4, S1, STONE); s.stairs(0, 0, 4.0, 2.2, .8, 1.6, 5, 'c89860'); s.box(0, .8, -.4, 4.8, 4.0, 4.2, 'cf9c64', PLASTER); [s.box(0, 4.8 + i * .84, -.4, 4.5 - i * .5, .86, 3.9 - i * .44, ('d8a870', 'c8905a')[i % 2], PLASTER, top=.93) for i in range(7)]; s.lathe(0, 10.6, -.4, [(.9, 0), (1.0, .3), (.4, .6), (.5, .9), (.02, 1.8)], G, METAL, 18)
        s.box(0, .8, 1.72, 1.5, 2.9, .1, '2f1c14', PLAIN); [s.box(e * (.95 + .22 * k), .8, 1.78 - .05 * k, .2, 3.1 + .2 * k, .14, (R, S1, G)[k], PLASTER) for e in (-1, 1) for k in range(3)]; s.box(0, 3.9, 1.8, 2.9, .5, .2, S1, PLASTER); [column(s, e * 1.9, .8, 2.6, .2, 3.3, S1, cap=G) for e in (-1, 1)]; s.box(0, 4.1, 2.4, 4.6, .3, 1.7, R, STONE)
    s.lathe(-1.9, 0, -4.4, [(.5, 0), (.5, .2), (.16, .24)], S1, STONE, 8); s.lathe(-1.9, .2, -4.4, [(.16, 0), (.15, 2.9), (.22, 2.95), (.2, 3.2), (.02, 3.5)], G, METAL, 8); [cloth(s, -1.85, 3.0, -4.35, .8, .35, 'c8342c', .2, wave=.2)]
    horse(s, 2.9, -4.4, 'f8f4ec', -.8, 1.08, mane='e8e0d4', cloth_='c8342c'); s.loft([(2.5, 1.45, -3.9), (.6, 1.0, -4.2), (-1.7, 1.3, -4.4)], [.02] * 3, G, PLAIN, 5, fine=5)
    with s.push(2.3, 0, -2.5, -.3): s.lathe(0, .5, 0, [(.02, 0), (.26, .16), (.24, .36), (.05, .5)], '8a4a24', WOOD, 16); s.loft([(-.1, .8, 0), (-.7, 1.05, .1), (-1.1, 1.0, .1)], [.05, .04, .06], '6a3a20', WOOD, 8, fine=3); [s.rod((.02, .98 + .012 * q, .04 * q - .06), (-1.0, 1.08, .1 + .02 * q), .004, G, METAL, n=4) for q in range(4)]; s.box(0, 0, 0, .9, .5, .7, 'a8302a', PLASTER)  # his veena, as on the coins
    elephant(s, 7.4, -8.2, -.7, 1.1) if 0 else None
    [man(s, x, 0, z, 1.72, c, k, yaw=y, spear=sp) for x, z, c, k, y, sp in ((-3.4, -4.9, 'f4ead2', 'a8714a', .8, 0), (-.7, -5.4, 'f4ead2', 'a8714a', -.4, 0), (4.6, -5.0, 'c8482c', '8a5a3c', -.6, 2.8), (5.8, -5.5, G, '9a6444', -.6, 2.8), (-9.8, -5.6, 'c8482c', '8a5a3c', .5, 2.8), (6.9, -6.6, 'f4ead2', 'a8714a', -.7, 0))]
    [s.lathe(x, 0, z, [(.3, 0), (.42, .3), (.34, .55), (.2, .62), (.26, .7)], c, PLASTER, 14) or [s.blob(x + .13 * cos(a), .78, z + .13 * sin(a), .09, 'e87a30', LEAF, .7, 6) for a in np.linspace(0, tau, 6, False)] for x, z, c in ((-2.9, -3.0, G), (-3.7, -3.5, R), (3.9, -3.3, G))]
    f.box(0, -.2, -34, 120, .15, 22, '4a90a0', WATER); [f.box(-30 + i * 1.6, 0 - .25 * (i % 1), -22, 1.6, .2, 2, 'd0a070', STONE) for i in range(38)]; [f.box(0, -.2 - .16 * k, -23 - .7 * k, 62, .2, .8, 'd8a870', STONE) for k in range(4)]
    [boat(f, x, z, y, .9, sail=c) if 0 else None for x, z, y, c in ()]; [palm(f, x, 0, z, h, 14) for x, z, h in ((-22, -20, 9), (13, -21, 9), (17, -22, 7), (-16, -48, 8), (8, -48, 8), (24, -49, 9))]; [tree(f, -40 + i * 5.2, 0, -52 - (i % 3) * 3, 7.5, ('3f7a34', '5a9440', '4a8238'), n=20, spread=.5) for i in range(17)]
    for i in range(8): x = -26 + i * 7.3; f.box(x, 0, -60, 3, 3, 3, R, FACADE); [f.box(x, 3 + k * 1.1, -60, 2.7 - k * .4, 1.1, 2.7 - k * .4, S1, FACADE) for k in range(4 + i % 3)]
@stage
def Rajaraja(s, f):
    S1 = 'c8a878'; R = 'b0482c'; G = 'e0aa3c'; r = s.rng  # the great temple at Thanjavur, sixty metres of granite, on the day its finial was set
    with f.push(-7, 0, -46):
        f.box(0, 0, 0, 16, 2.0, 16, 'b89868', STONE); f.box(0, 2, 0, 12.6, 7, 12.6, S1, FACADE); [f.box(e * 5 * q, 2, 6.4, .7, 6.6, .4, 'd8b888', STONE) for e in (-1, 1) for q in (.2, .6, 1)]; f.box(0, 9, 0, 13.4, .6, 13.4, 'd8b888', STONE)
        for i in range(13):
            w = 12 * (1 - i / 16.5); f.box(0, 9.6 + i * 1.32, 0, w, 1.05, w, (S1, 'bf9a68')[i % 2], FACADE); f.box(0, 10.62 + i * 1.32, 0, w * 1.05, .3, w * 1.05, 'd8b888', STONE); [f.dome(-w / 2 + w * (k + .5) / 6, 10.9 + i * 1.32, w * .5, w * .055, .5, 'e0c090', PLASTER, 7, 3) for k in range(6)]
        f.dome(0, 26.8, 0, 2.6, 2.8, 'd0ac78', PLASTER, 8, 6, bulge=.2); f.lathe(0, 29.4, 0, [(.3, 0), (.6, .5), (.2, 1.0), (.3, 1.3), (.01, 2.2)], G, METAL, 14)
    with s.push(5.8, 0, -13.2, -.18):
        s.box(0, 0, 0, 7, 3.6, 3.4, S1, STONE); s.box(0, 0, 1.75, 1.7, 3.1, .1, '241610', PLAIN)
        for i in range(6): w = 6.6 - i * .72; s.box(0, 3.6 + i * 1.02, 0, w, .82, 3.0 - i * .3, (R, '3f8a80', G, '9a4a7a')[i % 4], PLASTER); s.box(0, 4.42 + i * 1.02, 0, w * 1.04, .2, 3.2 - i * .3, 'e8cc98', STONE); [man(s, -w * .42 + w * .84 * k / 6, 3.62 + i * 1.02, 1.62 - i * .15, .74, ('e0aa3c', '3f8a80', 'd8685a', '5a7ab0')[(k + i) % 4], '5a8ab0' if k % 3 == 0 else 'c08a60') for k in range(7)]
        s.loft([(-1.5, 9.9, 0), (1.5, 9.9, 0)], [(.6, .5)] * 2, G, PLASTER, 14); [s.lathe(-1.2 + .6 * k, 10.4, 0, [(.12, 0), (.16, .15), (.01, .6)], G, METAL, 8) for k in range(5)]
    with s.push(-4.4, 0, -6.4, .5):  # Nandi, black with oil
        s.box(0, 0, 0, 2.6, .8, 3.6, S1, STONE); s.loft([(0, 1.35, -1.1), (0, 1.55, -.3), (0, 1.6, .5), (0, 1.75, .9)], [(.6, .5), (.72, .66), (.68, .66), (.4, .46)], '2c2826', METAL, 16, fine=3); s.blob(0, 2.3, .15, .34, '2c2826', METAL, .9, 12); s.loft([(0, 1.7, .8), (0, 2.35, 1.15), (0, 2.55, 1.45), (0, 2.3, 1.85)], [.38, .28, .27, .16], '2c2826', METAL, 14, fine=3); [s.loft([(e * .2, 2.72, 1.35), (e * .3, 3.0, 1.35), (e * .2, 3.2, 1.4)], [.08, .06, .01], '2c2826', METAL, 7, fine=2) or s.loft([(e * .24, 2.55, 1.3), (e * .55, 2.45, 1.25)], [(.1, .05), (.03, .02)], '2c2826', METAL, 7) or s.loft([(e * .55, 1.0, .9), (e * .5, .95, 1.5), (e * .3, .9, 1.7)], [.2, .16, .14], '2c2826', METAL, 8) for e in (-1, 1)]; [s.blob(.42 * cos(a), 1.95 + .3 * sin(a), 1.08, .08, 'f08a2c', LEAF, .8, 6) for a in np.linspace(pi, tau, 11)]
    [man(s, x, 0, z, 1.74, c, '7a4a34', yaw=y, spear=sp, shield=sh, shcol=R) for x, z, c, y, sp, sh in ((-2.4, -4.4, 'f4ead2', .5, 0, None), (3.0, -4.3, R, -.5, 3.0, .4), (4.4, -4.9, R, -.5, 3.0, .4), (-7.6, -5.6, 'f4ead2', .6, 0, None), (-8.6, -6.2, 'e0aa3c', .6, 0, None), (6.6, -6.2, 'f4ead2', -.7, 0, None))]
    for x, z in ((-2.6, -2.7), (2.5, -2.6)): s.lathe(x, 0, z, [(.26, 0), (.22, .1), (.06, .2), (.05, 1.1), (.2, 1.18), (.05, 1.24), (.04, 1.6), (.15, 1.66), (.02, 1.9)], G, METAL, 16); [s.lathe(x + cos(a) * .19, 1.2, z + sin(a) * .19, [(.018, 0), (.022, .05), (.001, .14)], 'ffb850', GLOW, 6) for a in np.linspace(0, tau, 7, False)]
    [palm(f, x, 0, z, h, 15) for x, z, h in ((-25, -24, 10), (-21, -28, 8), (15, -26, 9), (20, -30, 10), (26, -26, 9))]; f.box(0, 0, -34, 90, 2.4, 1, 'b89868', STONE); [f.box(-44 + i * 2.2, 2.4, -34, 1.4, .9, .8, S1, STONE) for i in range(41)]
@stage
def Tamar(s, f):
    S1 = 'c8b48c'; R = '9a4434'; r = s.rng  # Vardzia: a palace and thirteen storeys of cells cut into a cliff above the river
    crag(s, -9.4, -1, -19, 24, 15, 9, 'b89a72', 15, 9, .07); crag(f, 14, -2, -40, 46, 20, 18, 'b0946c', 15, 8, .08)
    for k in range(5):
        for i in range(8 - k // 2): x = -16.8 + i * 2.25 + (k % 2) * .9; z = -14.0 + .32 * abs(x + 9) * .25; y = 1.2 + k * 2.25; s.box(x, y, z, 1.15, 1.5, .5, '2a1c14', PLAIN); voussoirs(s, x, y + 1.35, z + .1, .56, .22, .5, (S1, 'b8a078'), n=7, legs=1.3); (i * 3 + k) % 4 == 0 and s.blob(x, y + .5, z + .3, .13, 'ffb850', GLOW, 1.4, 7); (i + k) % 5 == 2 and s.box(x, y - .12, z + .75, 1.7, .1, 1.1, OAK, WOOD)
    [s.stairs(-13 + i * 5.2, .0 + i * 2.2, -13.0, 2.2, 2.2, 1.2, 9, S1) for i in range(3)]
    with s.push(6.6, 0, -11.6, -.25):  # a drum-domed church
        s.box(0, 0, 0, 5.4, 3.8, 4.0, S1, PLASTER); s.gable(0, 3.8, 0, 4.4, 1.5, 5.6, R, TILE, yaw=pi / 2); s.box(0, 0, 0, 2.6, 5.0, 5.0, S1, PLASTER); s.gable(0, 5.0, 0, 2.8, 1.3, 5.2, R, TILE); s.cyl(0, 5.6, 0, 1.25, 2.6, S1, PLASTER, 16); [s.box(cos(a) * 1.24, 6.0, sin(a) * 1.24, .22, 1.7, .16, '2a1c14', PLAIN, yaw=-a + pi / 2) for a in np.linspace(0, tau, 12, False)]; s.lathe(0, 8.2, 0, [(1.45, 0), (.02, 3.0)], R, TILE, 16); s.rod((0, 11.1, 0), (0, 12.0, 0), .05, GOLD, METAL); s.box(0, 11.6, 0, .5, .08, .08, GOLD, METAL); s.box(0, 0, 2.55, 1.1, 2.2, .1, '3a2418', WOOD); [voussoirs(s, x, 2.6, 2.56, .5, .12, .1, ('a88a60',), n=9, legs=2.4) for x in (-.0,)]; s.box(0, 3.9, 2.56, .14, 1.0, .08, 'a88a60', STONE); s.box(0, 4.35, 2.56, .5, .14, .08, 'a88a60', STONE)
    flag(s, -2.6, 0, -4.2, 4.7, 1.9, 1.25, lambda u, v: 'b8283a' if abs(u - .5) < .08 or abs(v - .5) < .1 or (abs(u % .5 - .25) < .06 and abs(v % .5 - .25) < .09) and 0 else 'f4efe4', .12, wave=.12, m=30, n=22)
    flag(s, 8.6, 0, -6.6, 5, 1.8, 1.2, lambda u, v: 'b8283a' if abs(u - .5) < .08 or abs(v - .5) < .1 else 'f4efe4', .1, m=26, n=20)
    [man(s, x, 0, z, 1.78, c, 'd8a888', yaw=y, spear=3.0, helm='8f979c', shield=.42, shcol=R, cape='2a3a78') for x, z, c, y in ((-3.9, -5.0, '7f868c', .5), (3.2, -4.6, '7f868c', -.5), (4.7, -5.2, '7f868c', -.5))]; man(s, -5.6, 0, -4.6, 1.76, '2a2428', 'd8a888', yaw=.7); s.box(-5.3, 1.05, -4.3, .3, .06, .24, 'f0e4c4', PLASTER, yaw=.7)
    for k in range(6): a = k / 6; s.loft([(2.4 + .1 * sin(k * 2), .0, -2.7 - .5 * k), (2.4 + .3 * sin(k), 1.5, -2.7 - .5 * k)], [.05, .035], '5a4030', WOOD, 6); [s.blob(2.4 + r.uniform(-.5, .5), 1.4 + r.uniform(-.2, .3), -2.7 - .5 * k + r.uniform(-.3, .3), .16, ('5a8a3a', '7aa048')[q % 2], LEAF, .7, 6) for q in range(7)]; [s.blob(2.3 + r.uniform(-.4, .5), 1.15, -2.65 - .5 * k + r.uniform(-.2, .3), .06, '5a2a5a', PLAIN, 1.5, 6) for q in range(4)]  # the vines
    for i in range(9): x = -64 + i * 16; f.loft([(x, 6, -96), (x + 5, 30 + 9 * abs(sin(i * 1.9)), -100), (x + 6, 34 + 9 * abs(sin(i * 1.9)), -100)], [(14, 10), (4, 4), (.2, .2)], 'e8eef4', ROCK, 7) if 0 else crag(f, x, 4, -92, 24, 22 + 12 * abs(sin(i * 1.9)), 18, 'dfe7ee', 9, 7, .2)
    [conifer(f, r.uniform(-34, 34), 0, r.uniform(-32, -24), r.uniform(5, 8), ('2f5a34', '3f6a3a', '284e30')) for _ in range(24)]; f.box(0, -.3, -26, 90, .2, 5, '4a8a98', WATER)
@stage
def Casimir(s, f):
    B = 'a8543a'; C = 'e0cda0'; r = s.rng  # Kraków in snow, half timber and half new brick, Wawel on its hill
    with s.push(-6.6, 0, -13.4, .1):  # the cloth hall with its arcade
        s.box(0, 0, 0, 13, 4.4, 4, 'e4cfa0', PLASTER); [voussoirs(s, -5.6 + i * 1.6, 1.7, 2.1, .56, .22, .3, (C, 'c8a878'), n=9, legs=1.7) for i in range(8)]; [s.box(-5.6 + i * 1.6, 0, 1.95, 1.1, 2.2, .15, '2a1c16', PLAIN) for i in range(8)]; s.gable(0, 4.4, 0, 4.6, 2.2, 13.4, 'eef2f6', TILE, yaw=pi / 2)
        for i in range(17): x = -6.2 + i * .775; s.box(x, 4.4, 2.05, .5, 1.0 + .5 * (i % 2), .25, C, PLASTER); s.blob(x, 5.6 + .5 * (i % 2), 2.05, .16, C, PLASTER, 1.3, 7)
    with s.push(6.8, 0, -15.5):  # Saint Mary's, two unequal towers
        s.box(0, 0, -4, 7.6, 7, 10, B, PLASTER); s.gable(0, 7, -4, 8, 3.4, 10, 'eef2f6', TILE); [s.box(x, 0, 1.6, 2.7, h, 2.7, B, PLASTER) for x, h in ((-2.6, 13.2), (2.6, 10.4))]; [s.box(x + dx, 1.8 + 2.6 * k, 3.0, .34, 1.7, .08, '241814', PLAIN) for x, n in ((-2.6, 4), (2.6, 3)) for k in range(n) for dx in (-.5, .5)]; s.lathe(-2.6, 13.2, 1.6, [(1.5, 0), (.75, 1.6), (.02, 6)], '4a5a5e', TILE, 8); [s.lathe(-2.6 + 1.2 * cos(a), 13.2, 1.6 + 1.2 * sin(a), [(.3, 0), (.01, 1.8)], '4a5a5e', TILE, 6) for a in np.linspace(0, tau, 8, False)]; s.lathe(-2.6, 15.0, 1.6, [(.66, 0), (.7, .16), (.6, .3)], GOLD, METAL, 12); s.dome(2.6, 10.4, 1.6, 1.35, 1.8, '4a5a5e', TILE, 12, bulge=.1); s.lathe(2.6, 12.1, 1.6, [(.4, 0), (.4, .6), (.02, 1.6)], '4a5a5e', TILE, 8); s.box(0, 0, 1.6, 2.6, 8, 2, B, PLASTER); s.box(0, 1.2, 2.62, 1.2, 4.6, .06, '241814', PLAIN)
    with s.push(-3.3, 0, -4.8, .5): [s.rod((e * .9, 0, q * .7), (0, 3.6 if 0 else 2.9, 0), .06, OAK, WOOD) for e in (-1, 1) for q in (-1, 1)]; s.rod((0, 2.9, 0), (0, 1.5, 0), .015, 'b8a078', PLAIN); s.box(0, 1.2, 0, .5, .32, .34, C, STONE); [s.box(-.6 + .42 * (i % 3), .24 * (i // 3), .95, .4, .22, .26, (B, 'b86044')[i % 2], STONE) for i in range(8)]
    [s.box(2.2 + .5 * (i % 4), .22 * (i // 4), -3.2 - .02 * i, .46, .2, .24, (B, 'b86044', '9a4a34')[i % 3], STONE) for i in range(15)]; s.box(3.0, .88, -3.2, 1.9, .06, .3, 'f4f7fa', PLASTER)
    P = lambda u, v: 'f4efe4' if abs(u - .45) < .16 and abs(v - .5) < .3 and (abs(u - .45) < .05 or abs(v - .4 - abs(u - .45)) < .11) else 'b8283a'
    flag(s, -2.0, 0, -3.9, 4.6, 1.8, 1.4, P, .12, wave=.1, m=30, n=22); flag(s, 9.6, 0, -8, 5.2, 1.8, 1.4, P, .1, m=26, n=20)
    [man(s, x, 0, z, 1.74, c, 'e0b090', yaw=y, cape=k, helm=h) for x, z, c, y, k, h in ((-4.9, -4.0, '6a4a34', .9, None, None), (-2.0, -5.6, '7a5a3a', -.4, None, None), (4.2, -4.6, '7a1f2a', -.5, '7a1f2a', '9aa0a6'), (5.4, -5.2, '3a5a6a', -.6, None, None), (-8.6, -5.8, '4a3a4a', .6, '5a3a2a', None), (7.4, -6.2, '8a6a4a', -.7, None, None))]
    f.lathe(-15, -2, -52, [(19, 0), (14, 7), (12, 8)], 'dfe6ec', ROCK, 20); [f.box(-15 + x, 6, -50 + z, w, h, w, c, PLASTER) or f.lathe(-15 + x, 6 + h, -50 + z, [(w * .7, 0), (.02, w * 1.7)], ('3f7a6a', 'eef2f6')[i % 2], TILE, 4 if i % 2 else 10) for i, (x, z, w, h, c) in enumerate(((-7, 2, 3, 9, C), (-2, 0, 3.4, 11, B), (3, 2, 2.8, 8, C), (7, -1, 3.2, 7, B), (0, 5, 4.4, 4, C)))]; f.dome(-12, 12, -45, 1.8, 2.2, GOLD, METAL, 16)
    for i in range(22): x = -34 + i * 3.2; h = r.uniform(3, 5.4); house(f, x, -32 - (i % 3) * 3, 2.9, h, 3, (C, 'd8a888', 'c8b090', B)[i % 4], 2.2, win=(2, 3), rc='eef2f6')
    f.box(0, -.12, -30, 120, .12, 60, 'e6ecf2', PLASTER)
@stage
def Askia(s, f):
    M = 'b87a48'; D = '9a6238'; W = 'f0ead8'  # the pyramid tomb at Gao, the river Niger behind, and the pilgrim's camels home from Mecca
    for k in range(5): w = 13 - k * 2.3; s.box(-6.4, k * 1.7, -17, w, 1.9, w * .72, (M, 'c08450')[k % 2], EARTH, top=.88)
    s.loft([(-6.4, 8.4, -17), (-6.4, 9.6, -17), (-6.4, 10.2, -17)], [(.8, .7), (.5, .45), (.04, .04)], D, EARTH, 12)
    for k in range(5):
        w = 13 - k * 2.3; [s.rod((-6.4 - w * .42 + w * .84 * i / 8, .9 + 1.7 * k, -17 + w * .33), (-6.4 - w * .42 + w * .84 * i / 8 + .1, .95 + 1.7 * k, -17 + w * .33 + .9), .06, '4a3020', WOOD, .045) for i in range(9)]
    s.box(-6.4, 0, -12.2, 1.3, 2.2, .3, '3a2418', WOOD); s.stairs(-2.6, 0, -13.8, 1.6, 3.4, 4, 14, D)
    s.box(6.6, 0, -14.6, 12, 3.4, 4, M, EARTH, top=.97); [s.loft([(1.2 + i * 1.8, 0, -12.5), (1.2 + i * 1.8, 3.0, -12.6), (1.2 + i * 1.8, 4.5, -12.7)], [(.4, .34), (.3, .25), (.03, .03)], D, EARTH, 8) for i in range(7)]; [s.box(2.1 + i * 1.8, .0, -12.5, .8, 1.9, .2, '3a2418', PLAIN) for i in range(6)]
    def camel(g, x, z, yaw, k=1., load=None):
        with g.push(x, 0, z, yaw, k): c = 'c0946a'; g.loft([(0, 1.5, -.8), (0, 1.6, -.2), (0, 1.55, .5), (0, 1.5, .8)], [(.25, .3), (.33, .42), (.32, .38), (.2, .26)], c, PLASTER, 12, fine=3); g.loft([(0, 1.9, -.35), (0, 2.25, -.1), (0, 1.9, .2)], [(.18, .1), (.17, .16), (.18, .1)], c, FUR, 9, fine=2); g.loft([(0, 1.5, .8), (0, 1.35, 1.2), (0, 1.9, 1.5), (0, 2.35, 1.5)], [.2, .16, .11, .1], c, PLASTER, 9, fine=3); g.loft([(0, 2.38, 1.42), (0, 2.34, 1.7), (0, 2.22, 1.9)], [.1, .1, .06], c, PLASTER, 8); [g.loft([(e * .17, 1.4, q), (e * .17, .75, q + .04), (e * .17, 0, q)], [.12, .07, .08], c, PLASTER, 7) for e in (-1, 1) for q in (-.6, .6)]; load and g.box(0, 2.0, -.1, 1.0, .5, .8, load, PLASTER); load and [g.lathe(e * .55, 1.3, -.1, [(.2, 0), (.26, .3), (.1, .6)], load, PLASTER, 9) for e in (-1, 1)]
    camel(s, 4.0, -5.4, -.9, 1.05, W); camel(s, 6.8, -6.6, -1.0, 1.05, '27447e'); camel(s, -8.8, -6.6, 1.2, 1.05, W)
    [s.box(-2.5 + .34 * (i % 3), .12 * (i // 3), -2.9 - .1 * (i % 2), .3, .11, .22, ('7a2f24', '2f5a4a', '8a6a34', '27406e')[i % 4], PLASTER, yaw=.1 * i) for i in range(12)]; [s.box(2.3 + .5 * (i % 3), .26 * (i // 3), -3.0, .48, .25, .3, 'eef0ee', STONE) for i in range(7)]  # books, and slabs of Taghaza salt
    [man(s, x, 0, z, 1.76, c, '5a3a28', yaw=y, spear=sp, helm=h) for x, z, c, y, sp, h in ((-3.6, -4.4, W, .6, 0, None), (-4.8, -5.0, '27406e', .6, 0, None), (2.9, -4.4, 'c89a38', -.4, 3.0, '8f979c'), (-6.6, -5.4, 'c89a38', .5, 3.0, '8f979c'), (8.6, -6.2, W, -.8, 0, None), (5.4, -4.4, W, -.8, 0, None))]
    f.box(0, -.25, -40, 130, .15, 24, '4a8a9a', WATER)
    for x, z, y, k in ((-14, -32, .2, 1.2), (8, -36, -.2, 1.3), (22, -31, .1, 1.1), (-28, -40, 0, 1.2)):
        with f.push(x, -.15, z, y + pi / 2, k): f.loft([(0, .5, -3.6), (0, .12, -2), (0, .05, 0), (0, .12, 2), (0, .5, 3.6)], [(.06, .06), (.42, .26), (.55, .32), (.42, .26), (.06, .06)], '3a261a', WOOD, 9, fine=3); f.rod((0, .3, 0), (0, 3.6, 0), .05, OAK, WOOD); man(f, 0, .2, -2.2, 1.7, W, '5a3a28')
    [palm(f, x, 0, z, h, 14) for x, z, h in ((-22, -24, 8), (15, -24, 9), (18, -26, 7), (27, -25, 8))]; f.box(0, -.1, -66, 140, 2.2, 26, 'd8a868', EARTH); ridge(f, 7, -56, 56, -86, 9, 'd89a58', .4)
    for i in range(16): house(f, -34 + i * 4.6, -26.5 - (i % 2), 2.8, 2.0 + (i * 7 % 3) * .6, 2.6, (M, 'c08a58', D)[i % 3], kind='flat', win=(2, 1))
@stage
def Gustavus(s, f):
    B = '2f5a9a'; Y = 'f0cf4a'; r = s.rng  # the raising of a great warship at Stockholm; grey light, cold water, brass guns
    with f.push(-9, 0, -34, 1.15):
        L = 30; v = []; F = []; C = []; n = 22
        for i in range(n + 1): u = i / n; w = 4.2 * sin(pi * min(1, .1 + u * .95)) ** .55; k = 5.2 + 3.4 * max(0, u - .62) * 2.6 + 1.6 * max(0, .2 - u) * 5; [v.append((q * w * m, -1 + (k + 1) * h, -L / 2 + L * u)) or C.append(hexcol(c)) for q, m, h, c in ((-1, .35, 0, '3a261a'), (-1, .95, .3, '5a3a24'), (-1, 1, .62, '6a4428'), (-1, .86, 1, '7a4a2a'), (1, .86, 1, '7a4a2a'), (1, 1, .62, '6a4428'), (1, .95, .3, '5a3a24'), (1, .35, 0, '3a261a'))]
        F = [(i * 8 + j, i * 8 + j + 1, i * 8 + j + 9, i * 8 + j + 8) for i in range(n) for j in range(7)]; f.add(v, F, None, WOOD, cols=C, sheet=True); f.add(v, [q[::-1] for q in F], None, WOOD, cols=C, sheet=True)
        for z, h, y in ((-8, 22, 5), (1, 26, 5), (9.5, 19, 7)):
            f.rod((0, y, z), (0, y + h, z), .34, OAK, WOOD, .14)
            for a, w, hh in ((.2, 10, 6.4), (.5, 8, 5.4), (.76, 5.4, 3.6)): f.rod((-w * .6, y + h * a + hh, z), (w * .6, y + h * a + hh, z), .12, OAK, WOOD); cloth(f, -w * .5, y + h * a + hh, z + .4, w, hh, 'ece4d0', 0, wave=.05)
            cloth(f, 0, y + h + .8, z, 4, 1.4, lambda u, v: Y if abs(v - .5) < .12 or abs(u - .35) < .06 else B, .2, fork=.3)
        [f.box(e * 4.3, 2.2 + 1.9 * k, -10 + i * 2.1, .4, .8, .8, 'c84a34', WOOD) for e in (-1, 1) for k in range(2) for i in range(10)]; [f.rod((e * 4.3, 2.6 + 1.9 * k, -10 + i * 2.1), (e * 5.3, 2.6 + 1.9 * k, -10 + i * 2.1), .22, BRONZE, METAL) for e in (-1, 1) for k in range(2) for i in range(10)]; f.box(0, 8, 14.6, 6.6, 5, 1.2, Y, METAL)
    f.box(0, -.35, -44, 160, .15, 60, '3f6478', WATER); [s.box(0, -.12, -7 - k * 1.0, 26, .14, .92, ('8a7058', '7a6450')[k % 2], WOOD) for k in range(-6, 8)]
    def gun(x, z, yaw):
        with s.push(x, 0, z, yaw): [wheel(s, e * .6, .62, 0, .62, '5a2a20', 12, pi / 2, .08) for e in (-1, 1)]; s.rod((-.6, .62, 0), (.6, .62, 0), .06, IRON, METAL); s.loft([(0, .7, .1), (0, .45, -1.0), (0, .05, -1.9)], [(.16, .13), (.14, .1), (.1, .05)], '5a2a20', WOOD, 6); s.loft([(0, .8, -.6), (0, .9, .1), (0, 1.05, 1.1), (0, 1.07, 1.25)], [.19, .16, .12, .16], 'c89a44', METAL, 14, fine=2)
    gun(-3.6, -4.0, .5); gun(-6.4, -4.8, .45); gun(3.4, -4.2, -.5)
    for x, z, y in ((-5.0, -6.0, .3), (-7.6, -6.6, .35), (4.8, -5.4, -.4), (6.2, -5.9, -.4), (7.6, -6.4, -.45)): man(s, x, 0, z, 1.78, B, 'e8bc9c', yaw=y, pants='c8a878'); s.lathe(x, 1.6, z, [(.27, .02), (.26, 0), (.12, .02), (.11, .13), (.001, .15)], '2a2420', FUR, 12); s.rod((x + .26, 0, z + .16), (x + .26, 4.2, z + .1), .02, OAK, WOOD); s.lathe(x + .26, 4.2, z + .1, [(.02, 0), (.04, .1), (.001, .34)], 'b9bec4', METAL, 6)
    flag(s, -2.0, 0, -3.8, 4.8, 2.4, 1.5, lambda u, v: Y if abs(v - .5) < .1 or abs(u - .36) < .065 else B, .1, wave=.12, m=32, n=20); [s.cyl(2.3 + .5 * (i % 2), 0, -2.8 - .5 * (i // 2), .24, .62, '7a5434', WOOD, 12) for i in range(3)]; s.cyl(2.55, .62, -3.0, .24, .62, '7a5434', WOOD, 12)
    for i in range(22): x = -6 + i * 2.5; h = r.uniform(3, 6); house(f, x, -66 - (i % 3) * 3, 2.4, h, 3, ('c8885a', 'd8b080', 'b8604a', 'e0c898')[i % 4], 2.4, win=(2, 3), rc='5a4a4a')
    f.box(14, 0, -74, 5, 15, 5, 'c89a78', PLASTER); f.lathe(14, 15, -74, [(3, 0), (1.6, 3), (1.4, 5), (.03, 11)], '4f7a6a', TILE, 10); [(f.blob(14, 22, -72.6, .9, Y, METAL)) for _ in (0,)]; [conifer(f, -52 + i * 3.4, 0, -76 - (i % 3) * 3, r.uniform(7, 11), ('2a4a3a', '365a44')) for i in range(16)]
@stage
def Cnut(s, f):
    O = '5a3e28'; G = 'd8a848'; r = s.rng  # his chair set down on the strand, and the tide coming in regardless
    with s.push(-3.4, 0, -4.2, .55):
        s.box(0, .0, 0, 1.6, .55, 1.3, O, WOOD); s.box(0, .55, -.6, 1.6, 2.4, .16, O, WOOD); [s.loft([(e * .8, .5, -.6), (e * .82, 3.0, -.6), (e * .98, 3.4, -.45), (e * .9, 3.6, -.2)], [.1, .09, .08, .04], O, WOOD, 8, fine=3) for e in (-1, 1)]; [s.blob(e * .9, 3.6, -.16, .1, G, METAL) for e in (-1, 1)]; [s.box(e * .78, 1.15, .0, .14, .1, 1.2, O, WOOD) or s.blob(e * .78, 1.25, .6, .13, G, METAL) for e in (-1, 1)]; [s.loft([(-.5 + .05 * sin(i), .9 + .3 * i, -.5), (0, 1.05 + .3 * i, -.48), (.5 - .05 * sin(i), .9 + .3 * i, -.5)], [.04] * 3, G, METAL, 6, fine=3) for i in range(6)]; s.box(0, .56, .05, 1.3, .1, 1.1, '7a2430', PLASTER)
    [s.loft([(-14 + 2.0 * i + .4 * sin(i * 2.1), .03, -5.2 - .5 * k + .35 * sin(i * 1.7 + k)) for i in range(15)], [(.1, .05)] * 15, 'f0f6f6', PLASTER, 5, fine=2) for k in (0, 1.6, 3.4)]
    def ship(g, x, z, yaw, k, a, b, up=True):
        with g.push(x, 0, z, yaw, k):
            P = [(0, 3.4, -8.6), (0, 1.5, -7.2), (0, .45, -4.6), (0, .2, 0), (0, .45, 4.6), (0, 1.5, 7.2), (0, 3.9, 8.8)]; g.loft(P, [(.08, .1), (.5, .5), (1.2, .7), (1.6, .8), (1.2, .7), (.5, .5), (.08, .1)], O, WOOD, 12, fine=4); g.loft([(0, 3.8, 8.8), (0, 4.7, 9.1), (0, 5.0, 9.8), (0, 4.7, 10.4)], [.14, .2, .24, .06], G, METAL, 9, fine=3); [g.lathe(e * 1.52 * (1 - abs(i - 6) * .04), .55, 0, [(.001, 0)], a, PLAIN, 3) for e in (-1, 1) for i in ()]
            for e in (-1, 1):
                for i in range(12):
                    with g.push(e * 1.58 * (1 - ((i - 5.5) / 9.5) ** 2 * .62), 1.0, -4.4 + i * .8, 0, 1, 0, -e * pi / 2): g.lathe(0, 0, 0, [(.42, 0), (.4, .05), (.12, .08), (.1, .16), (.001, .18)], (a, b, 'e8dcc0')[i % 3], PLASTER, 14)
            g.rod((0, .3, 0), (0, 8.4, 0), .13, OAK, WOOD); g.rod((-3.4, 7.4, .1), (3.4, 7.4, .1), .08, OAK, WOOD); cloth(g, -3.2, 7.35, .2, 6.4, 5.0, lambda u, v: a if int(u * 8) % 2 else b, 0, wave=.05, m=24, n=12)
    ship(s, -8.4, -14.5, .75, .82, '9a2a30', 'ece0c4'); ship(f, 9, -28, -.6, 1.0, '2f5a7a', 'e0c890'); ship(f, -26, -40, .5, 1.0, 'c89a3a', '7a2430'); ship(f, 26, -48, -.3, 1.0, '9a2a30', 'e8dcc0'); ship(f, 2, -58, .2, 1., '3f6a4a', 'ece0c4')
    [man(s, x, 0, z, 1.78, c, 'e0b090', yaw=y, cape=k, helm=h, shield=sh, shcol=sc) for x, z, c, y, k, h, sh, sc in ((3.0, -4.2, '7f868c', -.6, '2a4a6a', '9aa0a6', .45, '9a2a30'), (4.4, -4.9, '7f868c', -.6, '5a3a2a', '9aa0a6', .45, 'd8a848'), (6.0, -5.2, '5a4a6a', -.8, '7a2430', None, None, None), (-5.8, -5.0, '6a5a3a', .8, '3f5a4a', None, None, None), (-7.0, -4.4, '7a2430', .9, None, None, None, None))]
    flag(s, 2.2, 0, -3.3, 4.6, 1.7, 1.2, lambda u, v: '17141a' if (u - .45) ** 2 * 3 + (v - .5) ** 2 < .06 or (abs(v - .35 - .5 * abs(u - .45)) < .08 and abs(u - .45) < .35) else 'f0ead8', .1, wave=.1, m=30, n=22)
    [crag(s, x, -.3, z, w, h, w * .8, '6a645c', 9, 5, .2) for x, z, w, h in ((5.0, -2.9, 1.1, .55), (6.8, -3.8, 1.5, .8), (-10.6, -5.2, 2.0, 1.1))]; [crag(f, x, -2, z, w, h, 14, 'e8e4d8', 11, 5, .06) for x, z, w, h in ((34, -78, 44, 13), (-40, -86, 50, 11))]; f.box(34, 10, -80, 40, 1.2, 12, '6a9050', LEAF)
@stage
def Ram(s, f):
    G = 'e8b84a'; W = 'f0e8d8'; R = 'b8482c'; r = s.rng  # Sukhothai at Loy Krathong: a lake of candles, a lotus-bud spire, a bell by the gate for any wronged subject to ring
    with s.push(-6.8, 0, -16):
        for k in range(5): s.box(0, k * .62, 0, 9 - k * 1.3, .66, 9 - k * 1.3, (W, 'd8ccb4')[k % 2], STONE)
        s.box(0, 3.1, 0, 3.0, 1.5, 3.0, W, PLASTER); s.box(0, 4.6, 0, 2.2, 2.6, 2.2, W, PLASTER, top=.82); s.lathe(0, 7.2, 0, [(.7, 0), (1.15, .7), (1.2, 1.3), (.85, 2.2), (.35, 3.0), (.12, 3.9), (.02, 5.0)], W, PLASTER, 22); s.lathe(0, 10.6, 0, [(.22, 0), (.08, 1.2), (.01, 2.0)], G, METAL, 12); [s.lathe(ex * 3.2, 1.8, ez * 3.2, [(.8, 0), (.62, .5), (.66, 1.0), (.3, 1.7), (.12, 2.3), (.01, 3.2)], W, PLASTER, 14) for ex in (-1, 1) for ez in (-1, 1)]
    with s.push(5.6, 0, -11.6, -.2):  # a seated Buddha, forty feet of stucco, between two rows of laterite pillars
        s.box(0, 0, 0, 5.2, 1.3, 3.6, 'b87a54', STONE); s.loft([(-2.0, 1.55, .5), (0, 1.5, .95), (2.0, 1.55, .5)], [(.42, .36), (.5, .42), (.42, .36)], W, PLASTER, 14, fine=3); s.loft([(0, 1.5, -.2), (0, 2.6, -.2), (0, 3.7, -.2), (0, 4.1, -.2)], [(.95, .7), (.72, .52), (1.0, .55), (.36, .34)], W, PLASTER, 18, fine=3); s.blob(0, 4.85, -.1, .5, W, PLASTER, 1.25, 16); s.lathe(0, 5.2, -.14, [(.46, 0), (.34, .24), (.17, .3), (.14, .5), (.01, 1.1)], G, METAL, 14); [s.blob(e * .5, 4.7, -.12, .12, W, PLASTER, 2.2, 8) for e in (-1, 1)]; s.loft([(.95, 3.5, -.2), (1.25, 2.4, .1), (.9, 1.75, .75), (.95, 1.35, 1.0)], [.26, .22, .18, .1], W, PLASTER, 9, fine=3); s.loft([(-.95, 3.5, -.2), (-1.3, 2.4, 0), (-.5, 1.95, .8), (.2, 1.95, .95)], [.26, .22, .18, .12], W, PLASTER, 9, fine=3); cloth(s, -.75, 3.75, .42, 1.1, 1.8, 'e88a2c', 0, wave=.05); [s.lathe(0, 4.4, -.75, [(.001, 0)], G, PLAIN, 3) for _ in ()]
    [column(s, x, 0, z, .3, 4.6, 'b87a54', square=False) for x, z in ((1.6, -9.4), (9.4, -9.4), (1.8, -14), (10, -14))]
    with s.push(-2.9, 0, -3.8, .35): [s.rod((e * .7, 0, 0), (e * .7, 2.7, 0), .06, R, WOOD) for e in (-1, 1)]; s.hip(0, 2.7, 0, 2.2, .7, 1.1, 'c8602c', TILE, sweep=.5); s.rod((0, 2.7, 0), (0, 2.2, 0), .02, DARK, PLAIN); s.lathe(0, 1.3, 0, [(.36, 0), (.33, .1), (.28, .6), (.2, .85), (.05, .92)], 'b88a3c', METAL, 20); s.rod((-.9, 1.5, .5), (-.3, 1.55, .3), .06, OAK, WOOD)
    s.box(2.6, 0, -3.0, .8, 1.7, .5, '5a5450', STONE, top=.9); [s.box(2.6, .3 + .13 * k, -2.73, .56, .05, .02, 'e8dcc0', PLAIN) for k in range(9)]  # his inscription
    f.box(-2, -.2, -34, 130, .15, 34, '2f5a6a', WATER); [(f.lathe(x, -.05, z, [(.3, 0), (.42, .12), (.1, .16)], '5a9a4a', LEAF, 8), f.blob(x, .3, z, .14, 'ffc060', GLOW, 1.6, 6)) for x, z in [(r.uniform(-34, 30), r.uniform(-48, -20)) for _ in range(110)]]
    [(f.lathe(x, y, z, [(.4, 0), (.55, .6), (.5, 1.1), (.2, 1.3)], 'ffb868', GLOW, 8)) for x, y, z in [(r.uniform(-34, 32), r.uniform(8, 24), r.uniform(-70, -30)) for _ in range(46)]]
    [man(s, x, 0, z, 1.68, c, 'c08a5c', yaw=y, pose=p) for x, z, c, y, p in ((-4.8, -4.8, 'e88a2c', .6, 'stand'), (-6.0, -5.2, 'e88a2c', .6, 'stand'), (4.2, -4.6, G, -.5, 'stand'), (5.6, -5.4, '3f8a7a', -.6, 'stand'), (7.2, -5.8, R, -.7, 'stand'))]
    [palm(f, x, 0, z, h, 15) for x, z, h in ((-26, -21, 8), (16, -20, 9), (22, -22, 8), (-31, -24, 9))]; [tree(f, -46 + i * 5.8, 0, -58 - (i % 3) * 3, 8, ('2a5a3a', '3a6a40', '244e34'), n=20, spread=.5) for i in range(17)]; [f.lathe(x, 0, -54, [(3, 0), (2.4, 1.6), (2.4, 2.6), (1.0, 4.4), (.3, 6), (.02, 9)], W, PLASTER, 18) for x in (-14, 6, 19)]
@stage
def Otto(s, f):
    S1 = 'b8a68a'; R = '8a3a2c'; G = 'e0b040'; r = s.rng  # Aachen's octagon? No: his own cathedral at Magdeburg, the night after Lechfeld, captured standards on the floor
    for x in (-8.4, -4.4, 4.0, 8.0): column(s, x, 0, -9.4, .46, 4.8, 'c8787a' if abs(x) < 5 else '5a6a5a', cap='e8dcc0'); column(s, x, 0, -15.4, .46, 4.8, S1, cap='e8dcc0')
    for z in (-9.4, -15.4): [voussoirs(s, x, 4.8, z, 1.55, .5, .9, ('e8dcc4', R), n=13) for x in (-6.4, 6.0)]; voussoirs(s, -.2, 4.8, z, 3.7, .6, .9, ('e8dcc4', R), n=21); [s.box(x, 6.4, z, 4.0, 3.6, .7, S1, STONE) for x in (-6.4, 6.0)]; s.box(-.2, 9.1, z, 8.6, 1.2, .7, S1, STONE)
    s.lathe(-.2, 0, -22, [(6, 0), (6, 9)], 'a8967a', STONE, 24); s.dome(-.2, 9, -22, 6, 4, G, METAL, 24); [s.box(-.2 + cos(a) * 5.8, 3.4, -22 + sin(a) * 5.8, .9, 3.6, .3, 'ffdc98', GLOW, yaw=-a + pi / 2) for a in np.linspace(.6, pi - .6, 5)]
    with s.push(-.2, 0, -18): s.box(0, 0, 0, 3.6, .3, 2.2, S1, STONE); s.box(0, .3, 0, 2.8, 1.1, 1.2, G, METAL); s.box(0, 1.4, 0, 3.0, .1, 1.4, 'f0ead8', PLASTER); s.rod((0, 1.5, -.3), (0, 4.2, -.3), .09, G, METAL); s.box(0, 3.2, -.3, 1.5, .18, .16, G, METAL); [s.box(-1.1 + .55 * i, .5, .62, .4, .8, .04, ('b8283a', '2a5fb0', '1f8a5a')[i % 3], METAL) for i in range(5)]; [candle(s, e * 1.1, 1.5, 0, .5, .05) for e in (-1, 1)]
    hang(s, -.2, low(-11, 6.2), -11.4, 2.8, 2.3, G, 'ffc870', 24); [s.box(-.2 + cos(a) * 2.3, low(-11, 6.2) - .1, -11.4 + sin(a) * 2.3, .3, .5, .3, G, METAL, yaw=-a) for a in np.linspace(0, tau, 8, False)]
    with s.push(-3.7, 0, -4.4, .5): [s.box(0, .0 + .22 * k, .6 - .3 * k, 2.2 - .2 * k, .22, 1.8, S1, STONE) for k in range(3)]; s.box(0, .66, -.2, 1.2, .55, .9, 'e8dcc4', STONE); s.box(0, 1.2, -.6, 1.2, 1.7, .14, 'e8dcc4', STONE); s.lathe(0, 2.6, -.6, [(.001, 0)], G, PLAIN, 3); s.dome(0, 2.8, -.6, .6, .5, 'e8dcc4', STONE, 14); [s.box(e * .6, 1.2, -.2, .12, .55, .9, 'e8dcc4', STONE) for e in (-1, 1)]; s.box(0, 1.2, -.1, .96, .1, .7, '7a1f2a', PLASTER)
    E = lambda u, v: '17141a' if (abs(u - .5) < .07 and .15 < v < .85) or (abs(v - .32 - .7 * abs(u - .5)) < .1 and abs(u - .5) < .38) else G
    flag(s, 2.7, 0, -3.9, 4.6, 1.5, 1.7, E, .12, wave=.08, m=26, n=26); [cloth(s, x - .8, 8.9, -9.0, 1.6, 3.2, E, 0, wave=.05, m=24, n=30) for x in (-6.4, 6.0)]
    [s.rod((4.2 + .5 * i, .05 + .06 * i, -3.0 - .3 * i), (6.6 + .3 * i, .1 + .05 * i, -4.6 + .5 * i), .03, OAK, WOOD) for i in range(4)]; [cloth(s, 4.6 + .5 * i, .18 + .05 * i, -3.2 - .4 * i, 1.4, .1, c, .3 * i, wave=.12) for i, c in enumerate(('3f7a4a', 'b8482c', '7a5a9a'))]
    [man(s, x, 0, z, 1.8, '7f868c', 'e0b090', yaw=y, spear=3.0, helm='9aa0a6', shield=.42, shcol=c, cape=c) for x, z, y, c in ((-5.8, -5.6, .4, R), (3.9, -5.2, -.4, '2a2a4e'), (5.6, -5.8, -.4, R), (-7.6, -6.0, .5, '2a2a4e'))]; man(s, -2.4, 0, -6.6, 1.76, 'f0e8d4', 'e0b090', yaw=.2, cape='7a2a5a'); s.lathe(-2.4, 1.68, -6.6, [(.11, 0), (.14, .16), (.01, .36)], 'f0e8d4', PLASTER, 8, sz=.6)
    [s.box(e * 11.6, 0, -13, .8, 11, 22, 'a8967a', STONE) for e in (-1, 1)]; [s.box(e * 11.1, 5.6, -6 - 4 * k, .1, 2.6, 1.0, '7a9ac8', GLOW) for e in (-1, 1) for k in range(4)]; s.box(0, 11, -13, 24, .6, 22, '4a3222', WOOD); [s.box(0, 10.5, -4 - 2.4 * k, 24, .5, .5, OAK, WOOD) for k in range(8)]
@stage
def Stephen(s, f):
    S1 = 'd8c8a4'; R = 'a8523a'; r = s.rng  # Christmas morning at Esztergom above the Danube bend; pagan horse skulls on one side, a new church on the other
    with s.push(-7.0, 0, -14.6, .18):
        s.box(0, 0, 0, 5.4, 5.8, 9, S1, PLASTER); s.gable(0, 5.8, 0, 5.8, 2.4, 9.4, R, TILE); [s.box(e * 3.6, 0, 3.6, 2.3, 10.4, 2.3, S1, PLASTER) or s.lathe(e * 3.6, 10.4, 3.6, [(1.7, 0), (.02, 3.6)], R, TILE, 4, smooth=False) or [voussoirs(s, e * 3.6 + dx, 6.6 + 2.0 * k, 4.8, .26, .1, .1, ('f0e4c8',), n=7, legs=.7) or s.box(e * 3.6 + dx, 5.9 + 2.0 * k, 4.72, .5, .8, .06, '241a14', PLAIN) for k in range(2) for dx in (-.4, .4)] for e in (-1, 1)]
        [voussoirs(s, 0, 2.2, 4.62 + .1 * k, 1.0 + .22 * k, .2, .24, (('f0e4c8', 'c8b088')[k % 2],), n=13, legs=2.2) for k in range(4)]; s.box(0, 0, 4.5, 2.0, 3.0, .1, '4a2a1c', WOOD); s.lathe(0, 4.6, 4.6, [(.001, 0)], S1, PLAIN, 3); s.rod((0, 8.1, 4.6), (0, 9.4, 4.6), .06, GOLD, METAL); s.box(0, 8.8, 4.6, .7, .1, .1, GOLD, METAL)
    [s.rod((-10.5 + i * .9, .0, -9.0), (-10.5 + i * .9, 6 + .1 * (i % 3), -9.1), .06, OAK, WOOD) for i in range(4)]; [s.box(-9.2, 1.5 + 1.5 * k, -9.0, 3.4, .08, .8, 'a88a60', WOOD) for k in range(3)]
    ger(s, 6.6, -10.4, 3.2, 2.6, 'ece2cc', 'b8483a') if 0 else tent(s, 6.4, -10.2, 6.0, 4.6, 'ece2cc', '4c8a5c', .2, fl='b8283a')
    for x, z, h in ((3.6, -5.2, 3.0), (4.8, -5.9, 3.3), (9.4, -7.2, 3.4)): s.rod((x, 0, z), (x, h, z), .05, OAK, WOOD, .035); s.loft([(x, h + .1, z - .1), (x, h + .2, z + .12), (x, h - .02, z + .5), (x, h - .1, z + .62)], [(.1, .13), (.12, .15), (.07, .08), (.05, .05)], 'efe6d0', PLASTER, 9, fine=2); [s.blob(x + e * .09, h + .18, z + .2, .035, '1a1410', PLAIN, 1, 6) for e in (-1, 1)]; [cloth(s, x, h - .2, z, .5, .16, c, a, wave=.15) for c, a in (('b8283a', .3), ('4c8a5c', 2.2))]
    flag(s, -2.6, 0, -4.0, 4.7, 1.7, 1.5, lambda u, v: 'f4efe4' if abs(u - .5) < .06 or abs(v - .32) < .06 and abs(u - .5) < .2 or abs(v - .5) < .05 and abs(u - .5) < .28 else ('b8283a' if v < .8 else '4c8a5c'), .12, wave=.1, m=30, n=26)
    horse(s, 3.0, -3.9, '8a5a38', -.8, 1.0, mane='2a1c14', cloth_='4c8a5c'); [man(s, x, 0, z, 1.74, c, 'd8a884', yaw=y, cape=k, spear=sp, helm=h) for x, z, c, y, k, sp, h in ((-3.8, -4.8, '2a2428', .6, None, 0, None), (-5.0, -5.2, 'f0e8d4', .6, '7a2a5a', 0, None), (5.6, -4.8, '4a7a4a', -.6, '7a5a3a', 2.8, '9aa0a6'), (7.2, -5.6, '8a5a34', -.7, None, 2.8, '9aa0a6'), (-7.0, -5.8, '2a2428', .7, None, 0, None))]
    s.lathe(2.1, 0, -2.6, [(.3, 0), (.2, .12), (.14, .7), (.34, .85), (.36, 1.05), (.28, 1.02)], S1, STONE, 8)
    f.box(0, -2.2, -44, 160, .2, 30, '5a86a0', WATER); f.box(0, -2.4, -24, 90, 2.4, 14, '7f9a58', EARTH, top=.98); [tree(f, r.uniform(-34, 34), 0, r.uniform(-30, -23), r.uniform(4, 7), ('8a6a3a', '6a7a40', 'a87a38'), n=16) for _ in range(15)]; ridge(f, 9, -60, 60, -66, 13, '7f8f6a', 1.); ridge(f, 8, -66, 66, -92, 19, '9aa8a8', 2.4)
    [boat(f, x, z, y) if 0 else f.loft([(x - 2, -1.6, z), (x - 1.2, -2.0, z), (x + 1.2, -2.0, z), (x + 2, -1.6, z)], [(.06, .06), (.5, .3), (.5, .3), (.06, .06)], '4a3222', WOOD, 7, fine=2) for x, z, y in ((-14, -36, 0), (12, -40, 0), (24, -37, 0))]
@stage
def Conqueror(s, f):
    S1 = 'e4dac0'; R = 'c8502c'; B = '2f4a7a'; r = s.rng  # the White Tower going up on the Thames, with a tapestry to explain how it happened
    with f.push(-9, 0, -40):
        f.box(0, 0, 0, 17, 15, 15, S1, PLASTER); [f.box(ex * 8, 0, ez * 7, 3.4, h, 3.4, S1, PLASTER) for ex, ez, h in ((-1, 1, 19), (1, 1, 16), (-1, -1, 19), (1, -1, 19))]; [f.box(-6 + i * 2.4, 0, 7.6, .7, 14.6, .5, 'd4c8a8', STONE) for i in range(6)]; [f.box(-4.8 + i * 2.4, 3 + 4 * k, 7.55, .9, 2.0, .2, '2a2018', PLAIN) for i in range(5) for k in range(3)]; merlons(f, 0, 15, 7, 13, S1, step=1.5, h=1.0, d=.6)
        [f.lathe(ex * 8, 19, 7, [(2.0, 0), (1.8, 1.4), (.03, 4)], '6a7078', TILE, 4, smooth=False) for ex in (-1,)]; [f.rod((x, 0, 9.6), (x, 18.6, 9.4), .1, OAK, WOOD) for x in (4, 6.4, 8.8, 11.2)]; [f.box(7.6, 3.6 + 3.6 * k, 9.4, 8, .16, 1.6, 'a88a60', WOOD) for k in range(5)]; f.rod((8, 16, 6), (13, 23, 9), .18, OAK, WOOD); f.rod((13, 23, 9), (13, 12, 9), .04, DARK, PLAIN); f.box(13, 11, 9, 1.2, 1.0, 1.0, S1, STONE); [man(f, 4.6 + 2.2 * k, 3.76 + 3.6 * (k % 4), 9.4, 1.7, ('8a5a34', '5a6a4a', R)[k % 3], 'e0b090') for k in range(4)]
    [s.rod((x, 0, -7.0), (x, 3.55, -7.0), .07, OAK, WOOD) for x in (-10.6, -7.2, -3.8)]
    def bayeux(u, v):
        if v < .13 or v > .87: return ('c8502c', 'e8dcc0', '3f6a5a', 'e8dcc0')[int(u * 60) % 4]
        q = (u * 7) % 1; w = v; k = int(u * 7)
        if .52 < w < .72 and .15 < q < .75: return ('8a4a2c', '2f4a7a', 'c89a3a')[k % 3]
        if .72 <= w < .84 and (abs(q - .22) < .04 or abs(q - .34) < .04 or abs(q - .56) < .04 or abs(q - .68) < .04): return ('8a4a2c', '2f4a7a', 'c89a3a')[k % 3]
        if .4 < w < .62 and .74 < q < .86: return ('8a4a2c', '2f4a7a', 'c89a3a')[k % 3]
        if .26 < w < .54 and abs(q - .45) < .09: return ('3f6a5a', 'c8502c')[k % 2]
        if abs(w - .5 + .9 * (q - .45)) < .025 and q > .3: return '5a3a24'
        return 'efe6d0'
    cloth(s, -10.6, 3.5, -6.95, 6.8, 2.0, bayeux, 0, wave=.015, turns=3, m=150, n=44)
    with s.push(6.2, 0, -12.4):  # a motte, with its timber keep
        s.lathe(0, 0, 0, [(5.0, 0), (2.7, 3.0), (2.6, 3.1)], '7f9450', LEAF, 26); s.box(0, 3.0, 0, 2.4, 3.6, 2.4, '7a5838', WOOD); s.box(0, 6.2, 0, 3.0, 1.0, 3.0, '6a4a30', WOOD); s.hip(0, 7.2, 0, 3.2, 1.5, 3.2, '8a7a4a', THATCH, ridge=.2); [s.rod((cos(a) * 2.5, 2.9, sin(a) * 2.5), (cos(a) * 2.5, 4.3, sin(a) * 2.5), .09, '7a5838', WOOD, .07) for a in np.linspace(0, tau, 34, False)]
    def norman(x, z, yaw, c): man(s, x, 0, z, 1.78, '8f959a', 'e0b090', yaw=yaw, spear=3.0, cape=None); s.lathe(x, 1.62, z, [(.12, 0), (.1, .12), (.001, .32)], '9aa0a6', METAL, 10); s.box(x + sin(yaw) * .13, 1.55, z + cos(yaw) * .13, .03, .16, .03, '9aa0a6', METAL)
    [norman(x, z, y, c) for x, z, y, c in ((-2.7, -4.6, .4, R), (3.0, -4.3, -.5, B), (4.5, -4.9, -.5, R), (6.0, -5.5, -.5, B))]; horse(s, -4.6, -4.6, '3a2a20', .9, 1.08, mane='1a1410', cloth_=B); horse(s, 7.8, -6.6, 'a87a54', -.8, 1.05, mane='3a261a', cloth_=R)
    LEO = lambda u, v: 'e0b040' if (abs((v % .5) - .25 + .03 * sin(u * 20)) < .07 and .15 < u < .8) or (abs(u - .74) < .06 and .08 < v % .5 < .3) else 'a8242c'
    flag(s, 2.2, 0, -3.4, 4.6, 1.9, 1.3, LEO, .12, wave=.12, m=34, n=26); flag(s, -12.4, 0, -8, 5.2, 1.9, 1.3, LEO, .12, m=30, n=24)
    f.box(6, -.25, -26, 150, .15, 14, '4a6a78', WATER); [house(f, 6 + i * 3.4, -40 - (i % 3) * 3, 2.8, 2.0, 3.4, 'c8b088', 2.4, win=(2, 1), rc='8a7848') for i in range(9)]
    for x, z in ((14, -26), (25, -28)):
        with f.push(x, -.1, z, pi / 2 + .2): f.loft([(0, 2.2, -4.6), (0, .5, -3), (0, .2, 0), (0, .5, 3), (0, 2.4, 4.8)], [(.06, .06), (.8, .6), (1.1, .7), (.8, .6), (.06, .06)], '5a3a24', WOOD, 9, fine=3); f.rod((0, .4, 0), (0, 5.6, 0), .09, OAK, WOOD); cloth(f, -1.9, 5.3, .1, 3.8, 3.2, lambda u, v: R if int(u * 6) % 2 else 'efe6d0', 0, wave=.05)
    [tree(f, x, 0, z, h, ('5a7a3c', '6f8a44', '4a6a34'), n=20) for x, z, h in ((-30, -30, 8), (-25, -34, 7), (32, -36, 8), (38, -42, 9))]; ridge(f, 8, -60, 60, -84, 9, '7f9068', 1.4)

@stage
def Mansur(s, f):
    P = 'd8906a'; W = 'f4ead4'; Z = '2f8f6a'; B = '2f6fa0'; G = 'e0b850'  # El Badi, the Incomparable: long pools, sunk orange groves, gold from Tondibi and the snow of the Atlas
    def koubba(g, x, z, w, h, yaw=0):
        with g.push(x, 0, z, yaw):
            for e in (-1, 1): g.box(e * w * .43, 0, 0, w * .14, h, w * .8, P, PLASTER); [g.box(e * w * .43, .02, w * .41, w * .12, 1.5, .05, (Z, W, B)[k], TILE, yaw=0) if k == 0 else g.box(e * w * .43, .3 * k, w * .42, w * .1, .14, .05, (Z, W, B)[k], TILE) for k in range(3)]
            arcwall(g, 0, 0, w * .4, w * .74, h, .5, w * .24, h * .42, W, point=.2, soffit=P); voussoirs(g, 0, h * .42, w * .4 + .27, w * .24, .26, .14, (W, B, G), n=23, point=.2, legs=h * .42); g.box(0, h - .7, w * .4 + .3, w * .72, .5, .08, Z, TILE); [g.box(-w * .33 + i * w * .055, h - .62, w * .4 + .36, w * .025, .32, .04, G, METAL) for i in range(13)]
            g.box(0, h, 0, w * 1.06, .3, w * .9, '8a5a34', WOOD); g.hip(0, h + .3, 0, w * 1.14, h * .34, w * .98, Z, TILE, ridge=.12); [g.blob(0, h * 1.34 + .4 + .3 * i, 0, .2 - .05 * i, G, METAL) for i in range(3)]
    koubba(s, -8.2, -9.4, 5.2, 5.6, .35); koubba(s, 8.6, -10.4, 5.2, 5.6, -.4); koubba(f, 0, -44, 13, 12)
    s.box(0, .0, -13, 6.4, .26, 17, W, STONE); s.box(0, .27, -13, 5.4, .02, 16, '3f9fb4', WATER); [s.box(e * 3.0, .26, -13, .3, .05, 17, (B, Z)[e > 0], TILE) for e in (-1, 1)]; s.lathe(0, .25, -7.4, [(.16, 0), (.14, .7), (.9, .95), (1.05, 1.15), (.95, 1.12), (.02, 1.0)], W, STONE, 24); s.rod((0, 1.1, -7.4), (0, 2.2, -7.4), .035, 'dcf0f4', WATER, .01)
    for e in (-1, 1):
        for i in range(5): x, z = e * (4.6 + .4 * (i % 2)), -6.4 - i * 2.5; tree(s, x, -.2, z, 2.9, ('3f6f34', '4f8238', '356030'), n=16, spread=.3); [s.blob(x + cos(q * 1.9 + i) * .75, 1.7 + .24 * (q % 4), z + sin(q * 1.9 + i) * .75, .095, 'f08a2a') for q in range(11)]
    s.box(2.5, 0, -3.0, 1.0, .5, .6, '6a3a22', WOOD); [s.box(2.2 + .2 * (i % 4), .5 + .07 * (i // 4), -3.12 + .16 * (i % 3), .18, .07, .1, G, METAL, yaw=.2 * i) for i in range(16)]; [s.lathe(3.5 + i * .5, 0, -3.5 - .2 * i, [(.24, 0), (.2, .5), (.12, .8), (.02, .92)], 'f6f2ea', PLASTER, 16) for i in range(3)]
    s.lathe(-2.5, 0, -2.9, [(.36, 0), (.36, .1), (.08, .16), (.08, .6), (.5, .68), (.5, .72), (.001, .72)], '8a5a34', WOOD, 24); s.lathe(-2.5, .72, -2.9, [(.12, 0), (.17, .14), (.05, .3), (.07, .34), (.01, .44)], G, METAL, 16); [s.lathe(-2.5 + cos(a) * .32, .72, -2.9 + sin(a) * .32, [(.03, 0), (.045, .09)], '5ac0b0', GLASS, 10) for a in (0, 1.3, 2.6, 3.9, 5.2)]
    [man(s, x, 0, z, 1.78, c, sk, yaw=y, spear=sp) for x, z, c, sk, y, sp in ((-3.6, -4.2, 'c23a4a', '8a5a3c', .4, 2.9), (-5.2, -5.0, 'c23a4a', '6a4430', .4, 2.9), (3.9, -4.6, W, 'b08a66', -.4, 0), (5.4, -4.9, '3a6a8a', 'a87a56', -.5, 0), (6.8, -5.8, 'c23a4a', '6a4430', -.5, 2.9), (-6.9, -5.6, '4a7a4a', 'b08a66', .6, 0))]
    crenels_y = 5.2; f.box(0, 0, -52, 96, crenels_y, 2.4, P, PLASTER); [f.box(-46 + i * 2.3, crenels_y, -51, 1.2, 1.1, .7, P, PLASTER) for i in range(41)]; [f.box(x, 0, -51, 5, 8.6, 5, 'c87e58', PLASTER) for x in (-34, -19, 19, 34)]
    f.box(-27, 0, -66, 6.4, 25, 6.4, 'd0885e', PLASTER); f.box(-27, 25, -66, 3.4, 5, 3.4, 'd0885e', PLASTER); f.box(-27, 22, -62.7, 6.5, 1.4, .1, Z, TILE); [arcwall(f, -28.6 + 3.2 * i, 14, -62.7, 2.6, 5, .3, .7, 2.4, 'dca078', soffit='7a4a34') for i in range(2)]; [f.blob(-27, 30.6 + i * 1.1, -66, .8 - .2 * i, G, METAL) for i in range(3)]
    [palm(f, x, 0, z, h, 15) for x, z, h in ((-30, -36, 10), (-22, -40, 12), (24, -38, 11), (31, -34, 9), (17, -47, 12), (-13, -48, 11))]
    ridge(f, 9, -78, 78, -120, 34, '8a8aa0', 1.3); ridge(f, 9, -74, 82, -126, 46, 'eef2f8', 2.1, y=2)

if __name__ == '__main__':
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../art/stages'); os.makedirs(out, exist_ok=True); import traceback
    for k in [a for a in sys.argv[1:] if a in SETS] or list(SETS):
        try:
            s, f = Shape('Near', sum(map(ord, k))), Shape('Far', sum(map(ord, k)) + 7); s.push(k=1 / 16); f.push(k=1 / 16); SETS[k](s, f); L = [q for q in (s, f) if q.f]; bake(L, 7); p = os.path.join(out, k + '.glb'); write(p, L); lean.lean(p); print(k, [q.tris() for q in L], os.path.getsize(p) // 1024, 'KB', flush=True)
        except Exception: print('FAILED', k); traceback.print_exc()
