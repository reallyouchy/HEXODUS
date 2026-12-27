"""Flesh for the life of other stars: the modelling kit with finer rounds, closed ends, muscle and folded skin.

`Living` stands in for `Shape` in tools/aliens.py, tools/peoples.py and tools/alien_parts.py. The shade is worked out on a
quick version of the same model (SPEED[0] = 0) and carried over to the fine one, so no Blender is needed.
"""
import runpy, sys, shapes
from shapes import *
def pace(q):
    """How fine what follows is: 1 for a figure met face to face, less for herds and forests."""
    SPEED[0] = 0 if getattr(runpy, 'quick', False) else q
SPEED = getattr(sys, '_living_speed', [1.0]); sys._living_speed = SPEED   # one list, however often this file is read
SOFT = (PLAIN, FUR, METAL, LEAF, WOOD)

def ripple(p, k, a=0.):
    """Cheap smooth noise over many points, between -1 and 1."""
    x, y, z = p[:, 0] * k + a, p[:, 1] * k + 2 * a, p[:, 2] * k - a
    return (np.sin(x * 1.7 + 1.3 * np.sin(y * 1.1 + z)) + np.sin(y * 1.9 + 1.2 * np.sin(z * 1.3 - x)) + np.sin(z * 1.6 + 1.4 * np.sin(x * .9 + y * 1.2))) / 3

class Living(Shape):
    hard = False                                  # crystals and stones keep their edges
    def loft(s, path, radii, col, code=PLAIN, n=8, smooth=True, cols=None, up=(0, 1, 0), fine=0, **k):
        q = SPEED[0]
        if s.hard or not smooth or code not in SOFT: return super().loft(path, radii, col, code, n, smooth, cols, up, fine, **k)
        if not q or len(s.f) > 22000: return s.sweep(path, radii, col, code, n, cols, up, fine, **k)
        p = np.array(path, float); r = np.array([(a, a) if np.isscalar(a) else a for a in radii], float); c = None if cols is None else [hexcol(a) for a in cols]
        big = r.max(); thin = r.min(1).max() < big * .3; small = big < .02
        # Ends are closed with a round, not cut off flat.
        if not thin and len(p) > 1 and (q >= 1 or big > .1):
            for end in (0, -1):
                d = p[end] - p[1 if end == 0 else -2]; l = np.linalg.norm(d); w = r[end]; m = w.min()
                if m < big * .12 or l < 1e-6: continue
                d = d / l; t = [(p[end] + d * m * a, w * b) for a, b in ((.34, .86), (.52, .52), (.58, .12))]
                if end: p = np.vstack([p] + [a for a, _ in t]); r = np.vstack([r] + [b for _, b in t]); c = c and c + [c[-1]] * 3
                else: p = np.vstack([a for a, _ in t[::-1]] + [p]); r = np.vstack([b for _, b in t[::-1]] + [r]); c = c and [c[0]] * 3 + c
        n = max(n, int(round(min(n * (1 + (.25 if small else .7) * q), 48 if big > .06 else 34))))
        fine = max(fine, 2) if len(p) > 2 and not small and q >= 1 else min(fine, 2) if small and fine else fine
        if fine and big > .03: fine = int(round(fine * (1 + (.9 if big > .06 else .4) * q)))
        s.flesh = 0 if thin or small else big; s.sweep(p, r, col, code, n, c, up, fine, **k); s.flesh = 0; return s
    def sweep(s, path, radii, col, code, n, cols, up, fine, **k):
        """The loft of the kit, but each ring starts where the last one did, so that a limb never twists at a bend."""
        p = np.array(path, float); r = np.array([(a, a) if np.isscalar(a) else a for a in radii], float); cc = None if cols is None else np.array([hexcol(a) for a in cols])
        if fine and len(p) > 2:
            t = np.linspace(0, len(p) - 1, (len(p) - 1) * fine + 1); i = np.minimum(t.astype(int), len(p) - 2); u = (t - i)[:, None]
            def cr(a): a0, a1, a2, a3 = a[np.maximum(i - 1, 0)], a[i], a[i + 1], a[np.minimum(i + 2, len(a) - 1)]; return .5 * (2 * a1 + (a2 - a0) * u + (2 * a0 - 5 * a1 + 4 * a2 - a3) * u * u + (3 * a1 - a0 - 3 * a2 + a3) * u ** 3)
            low = np.minimum(r[i], r[i + 1]) * .8; cc = None if cc is None else np.clip(cr(cc), 0, 1); p, r = cr(p), np.maximum(cr(r), np.maximum(low, .0002))
        v = []; f = []; last = None; g = tau * np.arange(n) / n
        for j in range(len(p)):
            d = p[min(j + 1, len(p) - 1)] - p[max(j - 1, 0)]; d = d / max(1e-9, np.linalg.norm(d)); ref = np.array(up, float)
            if abs(d @ ref) > .96: ref = np.array((0, 0, 1.)) if abs(d[2]) < .9 else np.array((1., 0, 0))
            side = np.cross(ref, d); side /= np.linalg.norm(side); top = np.cross(d, side); a = 0 if last is None else np.arctan2(last @ top, last @ side); last = side * cos(a) + top * sin(a)
            v += list(p[j] + side * np.cos(g + a)[:, None] * r[j][0] + top * np.sin(g + a)[:, None] * r[j][1])
        for j in range(len(p) - 1):
            for i in range(n): m = (i + 1) % n; f.append((j * n + i, j * n + m, j * n + n + m, j * n + n + i))
        f += [tuple(range(n))[::-1], tuple(range(len(v) - n, len(v)))]
        return s.add(v, f, col, code, True, cols=None if cc is None else np.repeat(cc, n, 0), **k)
    def lathe(s, x, y, z, prof, col, code=PLAIN, n=12, smooth=True, sx=1, sz=1, yaw=0, **k):
        q = SPEED[0]
        if q and not s.hard and smooth and code in SOFT + (PLASTER,) and max(a for a, _ in prof) > .03: n = int(n * (1 + .4 * q)); prof = curve(prof, 3 if q >= 1 else 2) if len(prof) > 3 else prof
        return super().lathe(x, y, z, prof, col, code, n, smooth, sx, sz, yaw, **k)
    def blob(s, x, y, z, r, col, code=LEAF, sy=.85, n=7):
        s.balls += 1
        if not SPEED[0] or s.hard or s.balls > 90: return super().blob(x, y, z, r, col, code, sy, n)
        m = 8 if r < .012 else 12 if r < .03 or SPEED[0] < 1 else 18; rows = np.linspace(-1.35, 1.35, max(5, m // 2)); yaw = s.rng.random() * 6
        Shape.lathe(s, x, y, z, [(.0001, -r * sy)] + [(r * cos(a), r * sy * sin(a)) for a in rows] + [(.0001, r * sy)], col, code, m, True, yaw=yaw, jitter=.03)
    flesh = 0; balls = 0
    def add(s, v, faces, col, code=PLAIN, smooth=False, jitter=.05, cols=None, sheet=False):
        # Muscle swells under the skin and the skin folds over it. Colour runs in fine flecks instead of whole patches.
        if s.flesh:
            v = np.array(v, float); a = len(s.v) % 97; m = s.flesh; t = np.array([(f[0], f[1], f[2]) for f in faces if len(f) < 9]); fn = np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]); vn = np.zeros_like(v)
            for f in faces:
                if len(f) == 4:
                    g = np.cross(v[f[2]] - v[f[0]], v[f[3]] - v[f[1]])
                    for i in f: vn[i] += g
            vn /= np.maximum(np.linalg.norm(vn, axis=1), 1e-9)[:, None]; mid = v.mean(0)
            if ((v - mid) * vn).sum() < 0: vn = -vn
            h = .05 * ripple(v, 1.5 / m, a) + .022 * ripple(v, 4.2 / m, a) - .012 * np.abs(ripple(v, 9 / m, a)); v = v + vn * (h * m)[:, None]
            base = np.array(cols) if cols is not None else np.repeat(hexcol(col)[None], len(v), 0)
            cols = np.clip(base * (1 + .13 * ripple(v, 6 / m, a) + .09 * ripple(v, 15 / m, a))[:, None], 0, 1); col = None if col is None else col
        return super().add(v, faces, col, code, smooth, jitter * (.5 if s.flesh else 1), cols, sheet)

def curve(prof, k):
    """A smoother line through the points of a turned shape. Sharp corners and straight walls are left as they were."""
    p = np.array(prof, float); out = [p[0]]
    for i in range(len(p) - 1):
        a, b = p[i], p[i + 1]; l, m = p[max(i - 1, 0)], p[min(i + 2, len(p) - 1)]; d = b - a; L = np.linalg.norm(d)
        turn = lambda u, w: (u @ w) / max(1e-12, np.linalg.norm(u) * np.linalg.norm(w))
        ok = L > .02 and (i == 0 or turn(a - l, d) > .45) and (i + 2 >= len(p) or turn(d, m - b) > .45)
        for j in range(1, k + 1):
            u = j / k
            if ok: q = .5 * (2 * a + (b - l) * u + (2 * l - 5 * a + 4 * b - m) * u * u + (3 * a - l - 3 * b + m) * u ** 3); out.append(np.array((max(q[0], 1e-4), q[1])))
            elif j == k: out.append(b)
    return [tuple(q) for q in out]

def shade(file, fine, rays=12):
    """Darkens the folds of the fine models by the shade cast in quick ones of the same shape."""
    SPEED[0] = 0; runpy.quick = True; rough = runpy.run_path(file, run_name='rough')['S']; at = {s.name: s for s in rough}
    for s in rough: s.c = [np.ones(3)] * len(s.v)
    bake([s for s in rough if s.name in {f.name for f in fine}], rays)
    for s in fine:
        q = at[s.name]; v, n, c = np.array(q.v), np.array(q.n), np.array(q.c)[:, 0]; w = max(np.ptp(v, axis=0)) * .035; a = np.hstack([v, n * w]); b = np.hstack([np.array(s.v), np.array(s.n) * w]); aa = (a * a).sum(1); got = []
        for i in range(0, len(b), 1500):
            x = b[i:i + 1500]; d = np.maximum((x * x).sum(1)[:, None] + aa - 2 * x @ a.T, 0); k = np.argpartition(d, 5, axis=1)[:, :6]; e = 1 / (np.take_along_axis(d, k, 1) + (w * .12) ** 2); got.append((c[k] * e).sum(1) / e.sum(1))
        s.c = [x * y for x, y in zip(s.c, np.concatenate(got))]
