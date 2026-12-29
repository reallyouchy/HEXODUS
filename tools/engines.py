"""Everything that rolls, sails or flies: wheels, treads, hulls, rigging, oars, barrels, wings, and the models made of them.

Each moving part carries a code (tools/body.py) that `machine` in art/works.gdshader reads: UV2 and CUSTOM0 say about which
point and how it moves, CUSTOM1 where its turret or neck turns, and in its last number how the whole thing rides: below ten
a gun on wheels that jumps back so many metres, 10 a ship on the swell, 20 something in the air, 30 a beast or a walker.
In metres, fronts towards +z.
"""
from body import *
BODY, TREAD, STEP, TRUNK, EAR = 45, 44, 46, 47, 48
SEA, AIR, BEAST = 10, 20, 30
TREADS = '2b2b29'
def engine(s, ride=0.): start(s); s.ride = ride; return s
def bind(s, a, part, u2=(0, 0), pivot=(0, 0, 0), w=0., root=(0, 0, 0)):
    """Ties what was made since `a` to a moving part, wherever the builder's frame stands."""
    start(s); m = s.stack[-1]; at = lambda p: tuple(m[:3, :3] @ np.array(p, float) + m[:3, 3])
    if not hasattr(s, 'ride'): s.ride = 0.
    mark(s, a, part, u2, at(pivot), w, at(root), -1)
def rideout(s):
    """Whatever has no part of its own goes along with the whole."""
    for i in range(len(s.v)):
        b = s.bone.get(i)
        if b is None: s.u[i] = (s.u[i][0], BODY); s.u2[i] = (0, 0); s.bone[i] = (0, 0, 0, 0, 0, 0, 0, s.ride)
        elif b[7] == -1: s.bone[i] = (*b[:7], s.ride)
        elif b[7] == 2 and s.ride >= 10: s.bone[i] = (*b[:7], 2 + s.ride)
def smooth_box(s, x, y, z, w, h, d, c, code=METAL, r=.06, top=1., yaw=0):
    """A box with its edges taken off, as cast or welded things have."""
    v = []; f = []; r = min(r, w * .3, h * .3, d * .3)
    for yy, k in ((0, 1 - r / w * 2), (r, 1), (h - r, 1 * top), (h, top * (1 - r / w * 2))):
        for sx, sz in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
            X, Z = sx * w / 2 * k, sz * d / 2 * (k if k != 1 else 1); v += [(X - sx * r * (sx * sz > 0), yy, Z - sz * r * (sx * sz < 0)), (X - sx * r * (sx * sz < 0), yy, Z - sz * r * (sx * sz > 0))]
    for j in range(3):
        for i in range(8): k = (i + 1) % 8; f.append((j * 8 + i, j * 8 + k, j * 8 + 8 + k, j * 8 + 8 + i))
    f += [tuple(range(8))[::-1], tuple(range(24, 32))]
    with s.push(x, y, z, yaw): s.add(v, f, c, code, jitter=.03)

# ---- Things that roll ----
def hoop(s, r0, r1, w, c, code=WOOD, n=20):
    """A ring about y, open in the middle."""
    v = [(r * sin(tau * i / n), y, r * cos(tau * i / n)) for r, y in ((r0, -w / 2), (r1, -w / 2), (r1, w / 2), (r0, w / 2)) for i in range(n)]
    for k, out in enumerate(((0, -1), (1, 0), (0, 1), (-1, 0))):
        for h in range(0, n, 5):
            e = [(k * n + i % n, k * n + (i + 1) % n, (k + 1) % 4 * n + (i + 1) % n, (k + 1) % 4 * n + i % n) for i in range(h, h + 5)]; a = tau * (h + 2.5) / n; idx = sorted({j for q in e for j in q}); s.sheet([v[j] for j in idx], [tuple(idx.index(j) for j in q) for q in e], c, code, (sin(a) * out[0], out[1], cos(a) * out[0]) if out[0] else (0, out[1], 0), smooth=True, jitter=.02)
def wheel(s, x, y, z, r, c=WOODC, w=.08, n=12, spokes=8):
    a = start(s); q = 1 if x >= 0 else -1; w = max(w, .07); dark = mix(c, '000000', .25); spokes = max(spokes, 6)
    with s.push(x, y, z, 0, 1, 0, pi / 2):
        hoop(s, r * .82, r * .965, w * .9, c); hoop(s, r * .96, r, w, '565a5c', METAL)
        for i in range(spokes): t = tau * i / spokes; d = (sin(t), cos(t)); s.loft([(d[0] * r * .1, 0, d[1] * r * .1), (d[0] * r * .4, 0, d[1] * r * .4), (d[0] * r * .86, 0, d[1] * r * .86)], [(r * .055, w * .3), (r * .04, w * .24), (r * .05, w * .3)], c, WOOD, 5, up=(0, 1, 0))
        s.lathe(0, 0, 0, [(r * .07, -w * 1.25), (r * .13, -w * 1.1), (r * .19, -w * .4), (r * .19, w * .4), (r * .13, w * 1.1), (r * .07, w * 1.25), (.001, w * 1.3)], dark, WOOD, 10); s.lathe(0, 0, 0, [(r * .15, -w * 1.05), (r * .155, -w * .8)], '4c4f50', METAL, 10); s.lathe(0, 0, 0, [(r * .155, w * .8), (r * .15, w * 1.05)], '4c4f50', METAL, 10)
    bind(s, a, WHEEL, (r, 0), (x, y, z))
def tyre(s, x, y, z, r, w=.28, c='6f7468'):
    a = start(s)
    with s.push(x, y, z, 0, 1, 0, pi / 2):
        s.lathe(0, 0, 0, [(r * .58, -w * .42), (r * .8, -w * .5), (r * .94, -w * .44), (r, -w * .3), (r, w * .3), (r * .94, w * .44), (r * .8, w * .5), (r * .58, w * .42)], '232322', HIDE_, 20); q = -1 if x > 0 else 1
        for e in (-1, 1): s.lathe(0, 0, 0, [(r * .6, e * w * .43), (r * .54, e * w * .3), (r * .3, e * w * .22), (r * .24, e * w * .4), (.001, e * w * .42)][::e], c, METAL, 14)
        for i in range(6): t = tau * i / 6; [s.dot(sin(t) * r * .4, e * w * .3, cos(t) * r * .4, r * .05, '3a3c36', METAL) for e in (-1, 1)]
    bind(s, a, WHEEL, (r, 0), (x, y, z))
def carriage(s, r=.5, w=1.0):
    for q in (-1, 1): wheel(s, q * w * .5, r, 0, r, w=.1, spokes=10)
    s.rod((-w * .46, r, 0), (w * .46, r, 0), .055, WOODC, WOOD, n=8)
def tread(s, x, y0, y1, z0, z1, w, c=TREADS, links=34, front=.55, back=.6):
    """An endless track about a flat loop; its links step along one pitch and start again, so it seems to run."""
    H = y1 - y0; P = []
    corner = [(z0 + H * back, y0), (z1 - H * front, y0), (z1, y0 + H * .62), (z1 - H * .3, y1), (z0 + H * .3, y1), (z0, y0 + H * .62)]
    pts = np.array(corner); n = len(pts); ring_ = []
    for i in range(n):
        a, b, d = pts[i - 1], pts[i], pts[(i + 1) % n]; r = min(H * .3, np.linalg.norm(b - a) * .45, np.linalg.norm(d - b) * .45); p = b + (a - b) / np.linalg.norm(a - b) * r; q = b + (d - b) / np.linalg.norm(d - b) * r
        for t in (0, .33, .67, 1): ring_.append((1 - t) ** 2 * p + 2 * t * (1 - t) * b + t * t * q)
    R = np.array(ring_ + [ring_[0]]); seg = np.linalg.norm(np.diff(R, axis=0), axis=1); S = np.concatenate([[0], np.cumsum(seg)]); L = S[-1]; pitch = L / links
    at = lambda t: np.array([np.interp(t % L, S, R[:, 0]), np.interp(t % L, S, R[:, 1])])
    mid = R.mean(0)
    for i in range(links):
        p = at(i * pitch); d = at(i * pitch + pitch) - p; u = d / max(1e-6, np.linalg.norm(d)); o = np.array((u[1], -u[0])); o = o if o @ (p - mid) > 0 else -o; a = start(s); m = p + d * .5
        for ww, h0, h1, dl, cc in ((w, -.035, .012, .46, c), (w * .94, .012, .05, .16, mix(c, '7a776e', .3))):
            v = [(x + sx * ww / 2, *(m + u * sl * pitch * dl + o * h)[::-1]) for h in (h0, h1) for sx, sl in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; s.add(v, [(0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], cc, METAL)
        start(s); m4 = s.stack[-1]; g = m4[:3, :3] @ np.array((0, d[1], d[0])); mark(s, a, TREAD, (pitch, 0), tuple(g), 0, (0, 0, 0), -1); s.ride = getattr(s, 'ride', 0.)
def roadwheel(s, x, y, z, r, w, c, holes=True):
    a = start(s); q = 1 if x > 0 else -1
    with s.push(x, y, z, 0, 1, 0, pi / 2):
        s.lathe(0, 0, 0, [(r * .84, -w / 2), (r, -w * .46), (r, w * .46), (r * .84, w / 2)], '20201f', HIDE_, 16); e = -q
        s.lathe(0, 0, 0, [(r * .84, e * w * .5), (r * .76, e * w * .3), (r * .34, e * w * .22), (r * .28, e * w * .52), (.001, e * w * .55)][::e], c, METAL, 16)
        if holes: [s.dot(sin(t) * r * .56, e * w * .29, cos(t) * r * .56, r * .1, '1c1d19') for t in [tau * i / 6 for i in range(6)]]
    bind(s, a, WHEEL, (r, 0), (x, y, z))
def tracks(s, w, L, h, c, n=6, skirt=False, wide=.46):
    for q in (-1, 1):
        x = q * w; tread(s, x, .02, h, -L / 2, L / 2, wide, links=int(L * 8)); r = min(h * .33, L * .72 / n / 2.05)
        for i in range(n): roadwheel(s, x + q * .06, r + .06, -L * .32 + L * .64 * i / (n - 1), r, wide * .62, c)
        for z in (-L / 2 + h * .32, L / 2 - h * .32): roadwheel(s, x + q * .04, h * .62, z, h * .27, wide * .5, mix(c, '000000', .15), False)
        for i in range(3): roadwheel(s, x + q * .04, h * .84, -L * .2 + L * .2 * i, h * .085, wide * .4, c, False)
        s.loft([(x, h + .05, -L * .5), (x, h + .07, -L * .3), (x, h + .07, L * .34), (x, h * .8, L * .53)], [(wide * .56, .018)] * 4, c, METAL, 8)
        if skirt:
            for i in range(6): s.box(x + q * wide * .56, h * .42, -L * .4 + L * .16 * i, .035, h * .62, L * .152, mix(c, '000000', .06 * (i % 2)), METAL)

# ---- Barrels ----
def barrel(s, a, b, r0, r1, c, code=METAL, brake=0, bore=True, kick=.5, turret=None, bands=0, n=12):
    """A gun's tube from breech to muzzle, that jumps back along itself."""
    t = start(s); a, b = np.array(a, float), np.array(b, float); d = b - a; L = np.linalg.norm(d); d /= L; at = lambda k: tuple(a + d * k)
    s.loft([at(0), at(L * .04), at(L * .3), at(L * .31), at(L * .8), at(L * .97), at(L)], [r0 * .8, r0, r0 * .92, r0 * .82, r1, r1 * 1.02, r1 * .96], c, code, n)
    if brake: s.loft([at(L * .93), at(L * .94), at(L * 1.0), at(L * 1.01)], [r1, r1 * 1.55, r1 * 1.55, r1 * 1.2], mix(c, '000000', .2), code, n); [s.box(*(np.array(at(L * k)) - (0, r1 * .5, 0)), r1 * 3.3, r1 * 1., r1 * .7, '15161a') for k in (.955, .985)]
    for i in range(bands): k = L * (.12 + .7 * i / max(1, bands - 1)); s.loft([at(k - .03), at(k + .03)], [(r0 + (r1 - r0) * k / L) * 1.16] * 2, mix(c, '000000', .15), code, n)
    if bore: s.loft([at(L * (1.012 if brake else 1.0) - .004), at(L * (1.012 if brake else 1.0) + .004)], [r1 * .66] * 2, '0c0c0d', PLAIN, n)
    s.ride = getattr(s, 'ride', 0.); bind(s, t, RECOIL, (0, 1 if turret else 0), (0, 0, 0), 0, turret or (0, 0, 0)); m = s.stack[-1]; g = m[:3, :3] @ (d * kick)
    for i in range(t, len(s.v)): s.bone[i] = (*g, *s.bone[i][3:])

# ---- Things that float ----
def hull(s, L, W, H, c, deck='a5804f', bow=.5, stern=.3, code=WOOD, n=12, trim=None, ports=0):
    """Bow towards +z, the waterline at zero. Planked and ribbed in wood, plated and painted below in metal."""
    start(s); s.ride = SEA; steel = code == METAL; N = 18; c = hexcol(c); foul = hexcol('7a2f28') if steel else mix(c, '2a1f16', .55); P = []; rows = []
    prof = [(-.0, -.42, 1), (-.45, -.36, 0), (-.82, -.1, 0), (-.97, .2, 0), (-1.0, .55, 0), (-.97, .86, 0), (-.94, 1.0, 0)]
    for i in range(N + 1):
        f = i / N; z = -L / 2 + L * f; g = abs(2 * f - .85); w = max(W / 2 * (1 - g ** 2.4 * (.86 if f > .43 else .32)), .035 if f > .5 else .1); h = H * (1 + bow * max(0, f - .55) ** 2 * 5 + stern * max(0, .4 - f) ** 2 * 6); P.append((z, w, h))
        sharp = max(0, (f - .6) / .4) ** 1.3; aft = max(0, (.25 - f) / .25) ** 1.5; rake = (.045 if steel else .06) * L * max(0, (f - .78) / .22) ** 2
        r = []
        for u, y, _ in prof:
            k = abs(u) ** (1 + 1.6 * sharp + .8 * aft); yy = h * y if y > 0 else H * y * (1 - .55 * sharp - .5 * aft); r.append((k * w * (1 - sharp * .35 * (1 - y if y > 0 else 1)), yy, z + rake * max(0, y) - rake * .5))
        rows.append(r)
    m = len(prof)
    for q in (-1, 1):
        for j in range(m - 1):
            v = []; f = []; cc = []
            for i in range(N + 1):
                for jj in (j, j + 1): x, y, z = rows[i][jj]; v.append((q * x, y, z))
            tone = foul if prof[j + 1][1] < (.19 if steel else .1) else c * (1 + (.05 if j % 2 else -.05) * (not steel))
            if trim and j == m - 2: tone = hexcol(trim)
            for i in range(N): f.append((i * 2, i * 2 + 1, i * 2 + 3, i * 2 + 2))
            s.sheet(v, f, tone, code, (q, -.05, 0), smooth=True, jitter=.03)
    # The transom, or the narrow stern.
    v = [(-x, y, z) for x, y, z in rows[0]] + [(x, y, z) for x, y, z in rows[0][::-1]]; s.sheet(v, [tuple(range(len(v)))], mix(c, '000000', .1), code, (0, 0, -1))
    # Planks run fore and aft along the deck, a little under the rail.
    drop = .1 * H if not steel else .02
    for i in range(N):
        (z0, w0, h0), (z1, w1, h1) = P[i], P[i + 1]; b = 6 if not steel else 1
        for k in range(b): a0, a1 = k / b * 2 - 1, (k + 1) / b * 2 - 1; s.sheet([(a0 * w0 * .95, h0 - drop, z0), (a1 * w0 * .95, h0 - drop, z0), (a1 * w1 * .95, h1 - drop, z1), (a0 * w1 * .95, h1 - drop, z1)], [(0, 1, 2, 3)], hexcol(deck) * (1 + .06 * ((k * 5 + i // 3) % 3 - 1)), code if not steel else PLAIN, (0, 1, 0))
        if drop > .03: [s.sheet([(q * w0 * .935, h0, z0), (q * w0 * .93, h0 - drop, z0), (q * w1 * .93, h1 - drop, z1), (q * w1 * .935, h1, z1)], [(0, 1, 2, 3)], mix(c, '000000', .2), code, (-q, 0, 0)) for q in (-1, 1)]
    for q in (-1, 1):
        s.loft([(q * r[-1][0], r[-1][1] + .012, r[-1][2]) for r in rows], [(.035 if not steel else .018, .022 if not steel else .012)] * (N + 1), trim if trim is not None else mix(c, 'd8b98a', .25), code, 5)
        if not steel: [s.loft([(q * (rows[i][j][0] + .012), rows[i][j][1], rows[i][j][2]) for i in range(1, N)], [.022] * (N - 1), mix(c, '000000', .35), code, 5) for j in (3, 4)]
    e = rows[-1]; s.loft([(0, p[1], p[2] + .02) for p in e[1:]] + [(0, e[-1][1] + .1 * H, e[-1][2] + .05)], [(.05, .06)] * (m - 1) + [(.045, .05)], mix(c, '000000', .3), code, 6)
    if not steel: s.box(0, -.3 * H, -L / 2 - .1, .06, H * .8, .24, mix(c, '000000', .3), code)
    return P
def cloth(s, V, rows, cols, col, bell, amount, code=CLOTH, seams=True, c2=None):
    """A sail: a grid of points that fills and slackens along `bell`, seen from both sides."""
    a = start(s); f = [(r * cols + k, r * cols + k + 1, r * cols + cols + k + 1, r * cols + cols + k) for r in range(rows - 1) for k in range(cols - 1)]; base = hexcol(col); alt = hexcol(c2) if c2 is not None else base * (.94 if seams else 1); cc = np.array([alt if k % 2 else base for r in range(rows) for k in range(cols)]); V = np.array(V, float); d = np.array(bell, float); d /= max(1e-9, np.linalg.norm(d))
    if c2 is not None:
        for k in range(cols - 1):
            v = [V[r * cols + k + e] for r in range(rows) for e in (0, 1)]; g = [(r * 2, r * 2 + 1, r * 2 + 3, r * 2 + 2) for r in range(rows - 1)]; s.sheet(v, g, alt if k % 2 else base, code, tuple(d), smooth=True, jitter=.02); s.sheet([p - d * .02 for p in v], g, (alt if k % 2 else base) * .9, code, tuple(-d), smooth=True, jitter=.02)
    else: s.sheet(V, f, base, code, tuple(d), smooth=True, cols=cc, jitter=.02); s.sheet(V - d * .02, f, base, code, tuple(-d), smooth=True, cols=cc * .9, jitter=.02)
    m = s.stack[-1]; W = V @ m[:3, :3].T + m[:3, 3]; D = m[:3, :3] @ d; g = m[:3, :3] @ np.array(bell, float)
    for i in range(a, len(s.v)):
        q = np.linalg.norm(W - s.v[i], axis=1).argmin(); s.u[i] = (s.u[i][0], SAIL); s.u2[i] = (0, 0); s.bone[i] = (*g, float(amount[q]), 0, 0, 0, -1)
def sail(s, x, y, z, w, h, c, belly=.35, stripe=None, yard=True):
    R, C = 7, 9; V = []; A = []
    for r in range(R):
        for k in range(C):
            u = k / (C - 1) - .5; t = r / (R - 1); amt = (1 - 3.4 * u * u) * sin(pi * (.12 + .8 * (1 - t) ** .8)); V.append((x + w * u * (1 - .14 * t) * (1 - .04 * sin(pi * t)), y + h * t + .07 * h * (1 - 4 * u * u) * (1 - t) ** 4, z + belly * amt * 1.25)); A.append(max(0, amt))
    cloth(s, V, R, C, c, (0, 0, belly * 1.25), A, c2=stripe)
    if yard: s.loft([(x - w * .52, y + h, z - .02), (x - w * .2, y + h + .02, z - .02), (x + w * .2, y + h + .02, z - .02), (x + w * .52, y + h, z - .02)], [.03, .055, .055, .03], WOODC, WOOD, 7)
    for q in (-1, 1): s.rod((x + q * w * .5, y, z), (x + q * w * .42, y - .55, z - .5), .01, '3a2c1e', PLAIN, n=3)
def lateen(s, z, y, L, h, c, mark_=None):
    s.loft([(0, y - .2, z + L * .5), (0, y + h * .5, z + L * .04), (0, y + h, z - L * .42)], [.045, .06, .03], WOODC, WOOD, 6); R, C = 7, 7; V = []; A = []
    for r in range(R):
        for k in range(C):
            t = r / (R - 1); u = k / (C - 1); top = np.array((0, y - .15 + (h + .15) * u, z + L * .5 - L * .92 * u)); clew = np.array((0, y - .1, z - L * .38)); foot_ = np.array((0, y - .15, z + L * .5)) * (1 - u) + clew * u; p = top * (1 - t) + foot_ * t; amt = sin(pi * t) * sin(pi * min(1, u * .9 + .1)); V.append((p[0] + .32 * amt, p[1], p[2])); A.append(amt)
    cloth(s, V, R, C, c, (.34, 0, 0), A)
    if mark_: a = start(s); [s.box(x, y + h * .3 + h * .15 - h * w1 / 2, z - L * .1, .02, h * w1, L * w2, mark_, CLOTH) for x in (.36, .08) for w1, w2 in ((.3, .05), (.09, .17))]; bind(s, a, SAIL, (0, 0), (.34, 0, 0), .8); m = s.stack[-1]; [s.bone.__setitem__(i, (*(m[:3, :3] @ np.array((.34, 0, 0))), .8, 0, 0, 0, -1)) for i in range(a, len(s.v))]
def mast(s, z, y0, h, W=0, r=.09, top=None, flag=None, x=0):
    """A mast with its shrouds, a fighting top and a pennant."""
    s.loft([(x, y0, z), (x, y0 + (h - y0) * .6, z), (x, h, z)], [r, r * .85, r * .4], '8a6338', WOOD, 8)
    if W:
        for q in (-1, 1):
            for dz in (-.34, -.12, .1): s.rod((x + q * W * .5, y0, z + dz - .1), (x + q * .04, y0 + (h - y0) * .72, z), .011, '2f261d', PLAIN, n=3)
            for k in range(1, 6): t = k / 7.5; s.rod((x + q * (W * .5 * (1 - t) + .04 * t), y0 + (h - y0) * .72 * t, z - .44 + .44 * t), (x + q * (W * .5 * (1 - t) + .04 * t), y0 + (h - y0) * .72 * t, z), .007, '2f261d', PLAIN, n=3)
    if top: s.lathe(x, top, z, [(r * 1.1, 0), (r * 3, .06), (r * 3.2, .22), (r * 2.9, .22), (r * 2.8, .08)], '7a5230', WOOD, 12)
    if flag: pennant(s, (x, h + .02, z), 1.0, .2, flag)
def pennant(s, p, L, h, c, c2=None, back=(0, 0, -1)):
    """A strip of cloth in the wind, held at p."""
    a = start(s); n = 9; b = np.array(back, float); V = [np.array(p) + b * L * i / (n - 1) + np.array((0, q * h * .5 * (1 - .75 * i / (n - 1) * (c2 is None)), 0)) for i in range(n) for q in (1, 0, -1)]; F = [(i * 3 + k, i * 3 + k + 1, i * 3 + k + 4, i * 3 + k + 3) for i in range(n - 1) for k in (0, 1)]; side = np.cross(b, (0, 1, 0)); g = lambda i: c2 if c2 is not None and i % 2 else c
    for e in (1, -1):
        for k in (0, 1): s.sheet([v + side * e * .006 for v in V], F[k::2], g(k), CLOTH, tuple(side * e), smooth=True, jitter=.02)
    m = s.stack[-1]; o = m[:3, :3] @ np.array(p, float) + m[:3, 3]; bb = m[:3, :3] @ b; g_ = m[:3, :3] @ side
    s.ride = getattr(s, 'ride', 0.)
    for i in range(a, len(s.v)): s.u[i] = (s.u[i][0], FLAG); s.u2[i] = (0, 0); s.bone[i] = (*g_, float((np.array(s.v[i]) - o) @ bb), 0, 0, 0, -1)
def oars(s, n, L, W, y, z=0, out=1.35, c='c39a63', back=0):
    for i in range(n):
        for q in (-1, 1):
            Z = z - L / 2 + L * i / max(1, n - 1); a = start(s); p = (q * W * .47, y, Z); e = (q * (W * .5 + out), -.12, Z - .1); m = tuple(p[k] * .25 + e[k] * .75 for k in range(3)); i_ = tuple(p[k] * 1.2 - e[k] * .2 for k in range(3))
            s.loft([i_, p, m], [.02, .026, .02], c, WOOD, 5); s.loft([m, tuple(m[k] * .7 + e[k] * .3 for k in range(3)), e], [(.02, .02), (.02, .075), (.014, .065)], mix(c, 'f0e0c0', .3), WOOD, 6, up=(0, 1, 0)); bind(s, a, OAR, (q, .06 * i), p); s.lathe(q * W * .485, y - .045, Z, [(.05, 0), (.05, .09)], '1d1510', PLAIN, 7)

# ---- Things that fly ----
def wing(s, y, z, span, chord, sweep, c, t=.09, up=.06, x0=.2, tip=.4, roundel=None):
    for q in (-1, 1):
        s.loft([(q * x0, y, z), (q * span * .25, y + up * .4, z - sweep * .45), (q * span * .44, y + up * .85, z - sweep * .88), (q * span / 2, y + up, z - sweep)], [(chord / 2, t), (chord * (.5 - .5 * (.5 - tip) * 1.1), t * .75), (chord * tip * .5 * 1.15, t * .5), (chord * tip * .2, t * .2)], c, METAL, 10, up=(0, 1, 0), fine=2)
        if roundel: [s.lathe(q * span * .34, y + up * .62 + e * t * .98, z - sweep * .6, [(r, 0), (.001, .012)] if e > 0 else [(.001, -.012), (r, 0)], cc, PLAIN, 14) for e in (1, -1) for r, cc in ((chord * .2, roundel[0]), (chord * .13, roundel[1]), (chord * .06, roundel[2])) ]
def propeller(s, x, y, z, r, blades=3, c='23262a', rate=26., axis=1, disk=True):
    a = start(s)
    for i in range(blades):
        t = tau * i / blades; d = np.array((sin(t), cos(t), 0)) if axis == 1 else np.array((sin(t), 0, cos(t))) if axis == 0 else np.array((0, cos(t), sin(t))); up = (0, 0, 1) if axis == 1 else (0, 1, 0) if axis == 0 else (1, 0, 0); s.loft([tuple(np.array((x, y, z)) + d * r * k) for k in (.05, .3, .7, 1)], [(r * .03, r * .02), (r * .075, r * .014), (r * .065, r * .01), (r * .03, r * .006)], c, METAL, 6, up=up)
        if axis == 1: s.loft([tuple(np.array((x, y, z)) + d * r * k) for k in (.9, 1.002)], [(r * .046, r * .0095), (r * .031, r * .0065)], 'd9b23a', METAL, 6, up=up)
    if axis == 1: 
        with s.push(x, y, z, 0, 1, pi / 2): s.lathe(0, 0, 0, [(r * .15, -r * .12), (r * .14, r * .08), (r * .08, r * .24), (.001, r * .32)], mix(c, '9aa0a4', .5), METAL, 12)
    bind(s, a, ROTOR, (axis, rate), (x, y, z))
def glass(s, pts, radii, c='7fb8cc', bars=0, n=10):
    s.loft(pts, radii, c, GLASS, n, fine=2)
    for i in range(bars): k = (i + .5) / bars * (len(pts) - 1); j = int(k); t = k - j; p = tuple(pts[j][e] * (1 - t) + pts[j + 1][e] * t for e in range(3)); r = [(radii[q] if not np.isscalar(radii[q]) else (radii[q],) * 2) for q in (j, j + 1)]; r = tuple(r[0][e] * (1 - t) + r[1][e] * t for e in (0, 1)); s.loft([(p[0], p[1], p[2] - .018), (p[0], p[1], p[2] + .018)], [(r[0] * 1.09, r[1] * 1.09)] * 2, '4a5148', METAL, n)
def leg(s, a, hip, knee, ankle, phase, stride=.36):
    """A limb made since `a` that swings from the hip and folds at the knee."""
    m = s.stack[-1]; al = along([hip, knee, ankle]) if (m == np.eye(4)).all() else along([tuple(m[:3, :3] @ np.array(p) + m[:3, 3]) for p in (hip, knee, ankle)]); bind(s, a, STEP, (phase, stride), knee, al, hip)

# ---- Elephants ----
def elephant(s, c='7d766f', cloth_=None, trim='d9b04a', tusk='eee4cc', pale=None):
    engine(s, BEAST); d = mix(c, '000000', .2); pk = mix(c, pale or 'b08a80', .45)
    s.loft([(0, 1.72, -1.6), (0, 1.76, -1.38), (0, 1.84, -.8), (0, 1.8, -.05), (0, 1.9, .6), (0, 2.08, 1.05), (0, 2.25, 1.35)], [(.2, .3), (.52, .68), (.71, .82), (.76, .86), (.69, .82), (.5, .64), (.34, .46)], c, HIDE_, 20, fine=2)
    neck = (0, 2.2, 1.15); a = start(s); ell(s, 0, 2.46, 1.6, .36, .47, .42, c, HIDE_, 16, 11); [ell(s, q * .15, 2.8, 1.5, .2, .17, .22, c, HIDE_, 10, 7) for q in (-1, 1)]; [ell(s, q * .24, 2.12, 1.66, .16, .24, .24, c, HIDE_, 10, 7) for q in (-1, 1)]; s.loft([(0, 1.98, 1.5), (0, 1.86, 1.72), (0, 1.84, 1.9)], [(.16, .12), (.13, .08), (.05, .03)], d, HIDE_, 9, fine=2)
    for q in (-1, 1):
        s.dot(q * .3, 2.42, 1.87, .042, '17110d', GLASS); s.loft([(q * .27, 2.5, 1.88), (q * .335, 2.46, 1.82), (q * .34, 2.4, 1.78)], [.03, .034, .02], d, HIDE_, 6, fine=2)
        s.loft([(q * .19, 2.06, 1.88), (q * .27, 1.8, 2.12), (q * .32, 1.6, 2.45), (q * .29, 1.62, 2.8), (q * .22, 1.82, 3.05)], [.085, .08, .068, .046, .006], tusk, PLAIN, 10, fine=3); s.loft([(q * .19, 2.08, 1.86), (q * .235, 1.93, 2.0)], [.12, .1], c, HIDE_, 9)
    bind(s, a, TRUNK, (0, 0), (0, 2.2, 1.95), 0, neck)
    a = start(s); path = [(0, 2.5, 1.9), (0, 2.22, 2.1), (0, 1.85, 2.2), (0, 1.4, 2.24), (0, .95, 2.24), (0, .58, 2.3), (0, .38, 2.44), (0, .42, 2.58)]; s.loft(path, [(.26, .2), (.225, .2), (.18, .175), (.145, .14), (.115, .11), (.09, .088), (.075, .07), (.05, .05)], c, HIDE_, 13, fine=3); al = along(path)
    for i in range(9): k = .9 + i * .55; j = int(k); u = k - j; pt = tuple(path[j][e] * (1 - u) + path[j + 1][e] * u for e in range(3)); r = .205 - .026 * k; s.loft([(-r * .75, pt[1], pt[2] + r * .66), (0, pt[1] - .01, pt[2] + r * 1.01), (r * .75, pt[1], pt[2] + r * .66)], [.012] * 3, d, HIDE_, 4, fine=2)
    bind(s, a, TRUNK, (0, 0), (0, 2.2, 1.95), lambda v: max(.001, al(v) / 6.), neck)
    for q in (-1, 1):
        a = start(s); s.loft([(q * .33, 2.78, 1.42), (q * .5, 2.72, 1.24), (q * .62, 2.42, 1.12), (q * .6, 2.05, 1.12), (q * .5, 1.72, 1.22), (q * .44, 1.6, 1.3)], [(.03, .06), (.028, .24), (.026, .34), (.022, .28), (.018, .15), (.008, .03)], c, HIDE_, 12, fine=3); s.loft([(q * .515, 2.6, 1.24), (q * .635, 2.36, 1.12), (q * .61, 2.05, 1.12), (q * .52, 1.8, 1.2)], [(.026, .12), (.026, .24), (.022, .2), (.012, .06)], pk, HIDE_, 9, fine=2); bind(s, a, EAR, (q, 0), (q * .34, 2.4, 1.4), 0, neck)
    for q, f, ph in ((-1, 1, 1.57), (1, 1, 4.71), (-1, -1, 0), (1, -1, 3.14)):
        z = .72 if f > 0 else -1.0; x = q * .38; a = start(s); hip, kn, an = (x, 1.6, z), (x * 1.02, .84, z + (.05 if f > 0 else .06)), (x, .16, z)
        s.loft([(x * .9, 1.75, z), (x, 1.35, z + .01), kn, (x, .5, z + .0), (x, .2, z), (x, .0, z + .02)], [(.26, .36), (.25, .3), (.19, .21), (.17, .185), (.2, .21), (.215, .23)], c, HIDE_, 13, fine=2); [s.dot(x + .19 * sin(t), .06, z + .02 + .205 * cos(t), .045, 'cfc4b0', PLAIN) for t in (-.7, -.23, .23, .7)]; leg(s, a, hip, kn, an, ph, .27)
    a = start(s); s.loft([(0, 2.05, -1.58), (0, 1.75, -1.74), (0, 1.3, -1.74), (0, .95, -1.68)], [.05, .035, .024, .016], c, HIDE_, 7, fine=2); s.loft([(0, 1.0, -1.69), (0, .72, -1.66)], [(.03, .02), (.008, .006)], '2a2420', FUR, 6); bind(s, a, FLAG, (0, 0), (0, 2.05, -1.58), lambda v: max(0, 2.05 - v[1]) * .7)
    for i in range(a, len(s.v)): s.bone[i] = (.6, 0, 0, *s.bone[i][3:])
    if cloth_: caparison(s, cloth_, trim); headstall(s, cloth_, trim, neck)
    return s
def caparison(s, c, trim, z0=-.95, z1=.62, low=125, fringe=True):
    """The cloth over the back, hanging to either side in soft folds."""
    n, m = 25, 7; v = []; f = []; cc = []
    for j in range(m):
        z = z0 + (z1 - z0) * j / (m - 1)
        for i in range(n):
            u = i / (n - 1) * 2 - 1; a = math.radians(low) * u; k = .028 * sin(i * 1.9 + j * .6) * abs(u) ** 2; r = 1.05 + .06 * abs(u) ** 3 + k; drop = max(0, abs(a) - 1.35); v.append((.78 * r * sin(max(-1.5, min(1.5, a))), 1.84 + .87 * 1.035 * cos(max(-1.45, min(1.45, a))) - drop * .72, z)); cc.append(hexcol(trim) if i in (0, 1, n - 2, n - 1) or j in (0, m - 1) else hexcol(c) * (1 + k * 5))
    for j in range(m - 1):
        for i in range(n - 1): k = j * n + i; f.append((k, k + 1, k + n + 1, k + n))
    two_sided(s, v, f, c, CLOTH, np.array(cc), thick=.02)
    if fringe:
        for q in (0, n - 1):
            for j in range(13): t = j / 12 * (m - 1); k = int(min(t, m - 2)); u = t - k; p = np.array(v[k * n + q]) * (1 - u) + np.array(v[(k + 1) * n + q]) * u; s.loft([tuple(p), (p[0], p[1] - .12, p[2])], [.022, .008], trim, CLOTH, 5)
def headstall(s, c, trim, neck):
    a = start(s); s.loft([(0, 3.0, 1.52), (0, 2.88, 1.83), (0, 2.6, 2.06), (0, 2.36, 2.13)], [(.16, .03), (.2, .03), (.17, .03), (.03, .02)], c, CLOTH, 8, fine=2); s.loft([(0, 3.02, 1.56), (0, 2.9, 1.86), (0, 2.62, 2.09)], [(.05, .03)] * 3, trim, METAL, 6, fine=2); s.blob(0, 2.66, 2.1, .075, trim, METAL, 1, 9); [s.loft([(q * .1, 3.0, 1.55), (q * .35, 2.62, 1.72), (q * .33, 2.2, 1.78)], [(.02, .03)] * 3, trim, METAL, 5, fine=3) for q in (-1, 1)]; bind(s, a, TRUNK, (0, 0), (0, 2.2, 1.95), 0, neck)

def recoil(s, a, d, turret=None):
    """What was made since `a` jumps back along d."""
    bind(s, a, RECOIL, (0, 1 if turret else 0), (0, 0, 0), 0, turret or (0, 0, 0)); g = s.stack[-1][:3, :3] @ np.array(d, float)
    for i in range(a, len(s.v)): s.bone[i] = (*g, *s.bone[i][3:])
