"""The wider company: the envoys of the city states, the clan chiefs, the great people and the governors.

  HUMAN_DATA=... python3 tools/cast.py [Keys] [--figures|--sets|--data]

Each entry is authored in cast_minors.py, cast_people.py or cast_governors.py: who they are, what they wear, what they
are doing when you walk in, where, in what light, and what they say. This file is the shared bench they are made on.
Figures go to art/court, sets to art/stages, and the scenes, framing, lines and sources to src/cast_data.gd.
"""
import os, sys, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from rulers import *
import rulers, court
CAST = {}
SKIN, LINEN, INK, LEATHER, IRON = 'c9966e', 'f0e8d6', '1a1614', '6b4628', '6d747c'
W_ = 'f6f1e6'

# ---------------------------------------------------------------- acting
def T(x, fwd, up, turn=0.): return ('to', x, fwd, up, turn)
POSES = dict(rest=REST, hip=HIP, heart=HEART, palm=PALM, open=OPEN, point=POINT, fist=FIST, high=HIGH, chin=CHIN, clasp=CLASP, belly=BELLY, offer=OFFER, back=BACK, cross=CROSS, wide=WIDE, staff=STAFF, sweep=SWEEP, pray=PRAY, low=LOW, plant=PLANT)
LEAN = dict(bow=dict(sp=(.16, 0, 0), hd=(.16, 0, 0)), nod=dict(hd=(.14, 0, 0)), back=dict(sp=(-.07, 0, 0), hd=(-.08, 0, 0)), lean=dict(sp=(.12, 0, 0), hd=(-.04, 0, 0)), tilt=dict(hd=(.02, .13, .05)), tilt2=dict(hd=(.02, -.13, -.05)), look=dict(hd=(0, 0, .22)), look2=dict(hd=(0, 0, -.22)), twist=dict(sp=(0, 0, .13)), twist2=dict(sp=(0, 0, -.13)), down=dict(hd=(.24, 0, 0)), up=dict(hd=(-.2, 0, 0)), shake=dict(hd=(.05, 0, .16)), tall=dict(sp=(-.04, 0, 0), hd=(-.05, 0, 0)))
def beat(text):
    """'R:palm L:hip bow' -> a pose laid over the stance."""
    out = {}
    for w in text.split():
        if w[:2] in ('L:', 'R:'): out[w[0]] = POSES[w[2:]]
        else:
            for k, v in LEAN[w].items(): out[k] = tuple(a + b for a, b in zip(out.get(k, (0, 0, 0)), v))
    return out
def acts(greet, talk, angry, pleased):
    """Each a string of beats parted by '>'. They are spread over the clip, and the body returns to its stance."""
    def line(s): b = [beat(q) for q in s.split('>')]; n = len(b); return [K((.42 if n == 1 else .27 + .46 * i / (n - 1)), **q) for i, q in enumerate(b)]
    return dict(Greet=line(greet), Talk=line(talk), Angry=line(angry), Pleased=line(pleased))
def solve(fig, p, n):
    """The arm that brings a hand to a point in front of the body, elbow low. Points are for the left; the right is its mirror."""
    h, k = fig.h, fig.k; S0, E0, W0 = h.joint('upperarm01.L'), h.joint('lowerarm01.L'), h.joint('wrist.L'); a, b = E0 - S0, W0 - E0; goal = Vector((p[1] * k, -p[2] * k, p[3] * k)); import numpy as np
    def hand(v): q = E(v[0], v[1], 0); return S0 + q @ (a + E(v[2], 0, v[3]) @ b)
    def cost(v): d = hand(v) - goal; bad = sum(max(0, l - x) + max(0, x - u) for x, l, u in zip(v, (-2.6, -1.2, -2.5, -1.35), (.6, .3, -.03, 1.1))); return d.length_squared * 60 + .012 * (v[1] + .16) ** 2 + .006 * v[3] ** 2 + bad * 2
    v = [-.4, -.15, -1.1, -.3]; best = cost(v); step = .4
    while step > .004:
        moved = False
        for i in range(4):
            for q in (step, -step):
                w = list(v); w[i] += q; c = cost(w)
                if c < best: v, best, moved = w, c, True
        if not moved: step *= .5
    t = p[4]; return ((v[0], v[1], 0), (v[2], 0, v[3]), (-.22 * t, 0, .95 * t))
def settle_arms(fig):
    def fix(d):
        for n in 'LR':
            if n in d and d[n][0] == 'to': d[n] = solve(fig, d[n], n)
    fix(fig.L['st']); [fix(q) for a in fig.L['acts'].values() for _, q in a]

# What the hands are doing when you walk in. (left, right, body, [(channel, axis, swing, cycles, phase)])
def job(L, R, osc=(), n=1, dur=5., **body): return dict(L=L, R=R, osc=list(osc), body=body, dur=dur)
JOBS = dict(
 write=lambda: job(T(.2, .36, .98), T(.1, .4, 1.0), [('fR', 2, .05, 6, 0), ('uR', 1, .05, 1, 0), ('hR', 0, .06, 12, 0)], sp=(.12, 0, -.05), hd=(.26, 0, -.06)),
 paint=lambda: job(T(.24, .3, 1.12), T(.2, .52, 1.32), [('uR', 0, .06, 4, 0), ('fR', 2, .08, 2, 0), ('hd', 1, .05, 1, 0)], sp=(.03, 0, -.06), hd=(-.02, .05, -.16)),
 lift=lambda: job(T(.1, .38, 1.2, .6), T(.06, .36, 1.36), [('uR', 0, .09, 1, 0), ('fL', 0, .05, 2, 0), ('hd', 1, .06, 1, 1)], sp=(-.02, 0, .06), hd=(.05, .06, -.06)),
 inspect=lambda: job(T(.09, .4, 1.3), T(.07, .38, 1.36), [('hL', 1, .1, 2, 0), ('hd', 0, .04, 1, 0), ('fR', 2, .04, 2, 0)], sp=(.05, 0, 0), hd=(.1, .05, 0)),
 hammer=lambda: job(T(.14, .42, 1.0), T(.16, .42, 1.24), [('uR', 0, .2, 3, 0), ('fR', 0, .22, 3, .5), ('sp', 0, .03, 3, 0)], sp=(.14, 0, -.06), hd=(.18, 0, 0)),
 carve=lambda: job(T(.08, .44, 1.1), T(.14, .38, 1.2), [('fR', 0, .1, 6, 0), ('uR', 0, .04, 2, 0), ('hd', 1, .05, 1, 0)], sp=(.1, 0, 0), hd=(.17, .04, 0)),
 measure=lambda: job(T(.3, .38, 1.14), T(.3, .38, 1.14), [('uL', 1, .09, 1, 0), ('uR', 1, .09, 1, 0), ('hd', 2, .16, 1, 0)], sp=(.05, 0, 0), hd=(.14, 0, 0)),
 pour=lambda: job(T(.12, .36, 1.06, .6), T(.12, .34, 1.3), [('hR', 0, .2, 1, 0), ('uR', 0, .06, 1, 0), ('hd', 0, .04, 1, 0)], sp=(.06, 0, 0), hd=(.2, 0, 0)),
 haul=lambda: job(T(-.02, .42, 1.22), T(.08, .26, 1.02), [('uL', 0, .14, 2, 0), ('uR', 0, .14, 2, pi), ('sp', 0, .08, 2, 0), ('hp', 2, .04, 2, 0)], sp=(.06, 0, .22), hd=(-.04, 0, -.2)),
 play=lambda: job(T(.24, .42, 1.0), T(.24, .42, 1.0), [('uL', 1, .1, 2, 0), ('uR', 1, .1, 3, 1), ('fL', 0, .05, 7, 0), ('fR', 0, .05, 9, 0), ('sp', 1, .04, 1, 0)], sp=(.1, 0, 0), hd=(.13, 0, .04)),
 conduct=lambda: job(T(.36, .4, 1.3), T(.3, .42, 1.42), [('uR', 0, .16, 3, 0), ('fR', 2, .2, 3, 0), ('uL', 0, .1, 1, 0), ('sp', 2, .06, 1, 0)], hd=(-.04, .04, .06)),
 fiddle=lambda: job(T(.2, .42, 1.42), T(.0, .36, 1.36), [('uR', 1, .16, 4, 0), ('fR', 2, .22, 4, .5), ('sp', 2, .06, 1, 0)], sp=(0, .02, .04), hd=(.08, .16, .16)),
 pray=lambda: job(T(.03, .3, 1.28), T(.03, .3, 1.28), [('ch', 0, .02, 2, 0), ('hd', 0, .03, 1, 0)], hd=(.2, 0, 0)),
 bless=lambda: job(T(.16, .32, 1.1, .7), T(.2, .36, 1.42), [('uR', 0, .05, 1, 0), ('hd', 1, .04, 1, 0)], hd=(.04, .04, 0)),
 weigh=lambda: job(T(.3, .4, 1.3, .8), T(.28, .4, 1.16, .8), [('uL', 0, .08, 1, 0), ('uR', 0, .08, 1, pi), ('hd', 2, .16, 1, 0)], hd=(.1, 0, .06)),
 gaze=lambda: job(T(.24, .26, 1.0), T(.12, .32, 1.52), [('hd', 2, .13, 1, 0), ('sp', 2, .05, 1, 0)], sp=(-.03, 0, 0), hd=(-.12, 0, .2)),
 scope=lambda: job(T(.08, .44, 1.5), T(.04, .3, 1.52), [('sp', 2, .1, 1, 0), ('hd', 0, .03, 1, 0)], sp=(-.03, 0, 0), hd=(-.02, 0, 0)),
 point=lambda: job(T(.22, .36, 1.0), T(.24, .56, 1.12), [('uR', 1, .12, 1, 0), ('fR', 0, .05, 2, 0), ('hd', 2, .1, 1, 0)], sp=(.14, 0, -.08), hd=(.16, 0, -.08)),
 read=lambda: job(T(.1, .36, 1.2, .5), T(.12, .34, 1.18), [('hd', 2, .08, 2, 0), ('fR', 2, .06, 1, 0)], sp=(.03, 0, 0), hd=(.2, 0, .04)),
 signal=lambda: job(T(.24, .22, 1.04), T(.44, .3, 1.72), [('uR', 1, .14, 2, 0), ('hd', 2, .08, 1, 0)], sp=(-.04, 0, .06), hd=(-.08, 0, -.12)),
 sow=lambda: job(T(.16, .26, 1.04), T(.34, .4, 1.06, .6), [('uR', 1, .22, 2, 0), ('uR', 0, .12, 2, 1), ('sp', 2, .08, 2, 0)], sp=(.08, 0, -.06), hd=(.1, 0, -.08)),
 type=lambda: job(T(.14, .4, 1.02), T(.14, .4, 1.02), [('fL', 0, .035, 9, 0), ('fR', 0, .035, 11, 1), ('hd', 2, .05, 1, 0)], sp=(.08, 0, 0), hd=(.12, 0, 0)),
 touch=lambda: job(T(.26, .34, 1.08), T(.2, .52, 1.38), [('uR', 1, .12, 2, 0), ('uR', 0, .06, 3, 0), ('hd', 2, .1, 1, 0)], hd=(.0, 0, -.12)),
 stir=lambda: job(T(.18, .36, 1.02), T(.06, .42, 1.12), [('uR', 0, .06, 3, 0), ('uR', 1, .08, 3, pi / 2), ('hd', 0, .03, 1, 0)], sp=(.1, 0, 0), hd=(.22, 0, 0)),
 string=lambda: job(T(.34, .34, 1.34), T(.12, .34, 1.12), [('fR', 2, .08, 6, 0), ('hR', 0, .1, 6, 0), ('sp', 2, .04, 1, 0)], hd=(.1, .08, .16)),
 still=lambda: job(T(.12, .3, 1.02, .5), T(.12, .3, 1.02, .5), [('ch', 0, .03, 2, 0), ('hd', 0, .02, 1, 0)], hd=(.08, 0, 0)),
 watch=lambda: job(T(.2, .2, .98), T(.26, .22, 1.02), [('hd', 2, .18, 1, 0), ('sp', 2, .04, 1, 0)], hd=(-.03, 0, .3)),
 brace=lambda: job(T(.3, .4, 1.3), T(.26, .34, 1.16), [('sp', 1, .07, 1, 0), ('sp', 0, .05, 2, 0), ('hd', 1, -.05, 1, 0)], sp=(.05, 0, .1), hd=(-.05, 0, -.1)))

_pose0 = rulers.ruler_pose
def cast_pose(L, action, t, dur):
    if action != 'Work': return _pose0(L, action, t, dur)
    j = L['job']; M = dict(L); M['st'] = {**L['st'], 'L': j['L'], 'R': j['R'], **j['body']}; M['habits'] = j['osc']; P = _pose0(M, 'Idle', t, dur); return P

# ---------------------------------------------------------------- figures
class Cast(Ruler):
    def build(s):
        L = s.L; s.lite = L.get('lite', 0); random.seed(L['seed']); super().build()
    def __getattr__(s, k):
        if k == s.__dict__.get('key', '').lower(): return lambda t: s.dress_(t)
        raise AttributeError(k)
    def dress_(s, t):
        t.dense = .5 if s.lite else .78; k = .72 if s.lite else .85; tuft0 = t.tuft; t.tuft = lambda roots, *a, **q: tuft0([r for i, r in enumerate(roots) if len(roots) < 160 or (i * k) % 1 < k], *a, **q)
        beard0 = t.beard; t.beard = lambda col, length=.04, n=1500, *a, **q: beard0(col, length, int(n * (.5 if s.lite else .62)), *a, **q)
        s.L['wear'](s, t)
        for p in s.L.get('hold', ()): s.put(t, *p)
        j = s.L['job'] = JOBS[s.L['work']]() if isinstance(s.L['work'], str) else s.L['work']
        for n in 'LR':
            if j[n][0] == 'to': j[n] = solve(s, j[n], n)
        settle_arms(s)
    # ---- cuts
    def hemline(s, r, c, d=.014, w=.0085):
        """The bound edge of a neck opening: a cord laid where the cloth stops, r from the hollow of the throat."""
        N = s.neck; P = []
        for a in np.linspace(-pi, pi, 41):
            best = None
            for z in np.linspace(N.z + .035, N.z - r, 34):
                q = s.t.radius(a, z, N.y); p = Vector((sin(a) * q, N.y - cos(a) * q, z)); e = abs((p - N).length - r)
                if q > .02 and (best is None or e < best[0]): best = (e, a, q, z)
            _, a, q, z = best; P.append([a, q, z])
        for _ in range(3): P = [[P[i][0], (P[i - 1 if i else -2][1] + 2 * P[i][1] + P[(i + 1) % 41 or 1][1]) / 4, (P[i - 1 if i else -2][2] + 2 * P[i][2] + P[(i + 1) % 41 or 1][2]) / 4] for i in range(41)]
        s.t.tube([(sin(a) * (q + d), N.y - cos(a) * (q + d), z) for a, q, z in P], w, c, 'cloth', 'chest', 8, 1)
    def tunic(s, c, lo=None, sl=.55, trim=None, neck=.085, vee=0., flare=.06, folds=12, d=.012, mat='cloth', slim=.0):
        lo = s.knee - .02 if lo is None else lo; f = (lambda p: trim if p.z < lo + .045 or (sl and False) else (c(p) if callable(c) else c)) if trim else c
        s.bodice(f, d, neck=neck, sleeve=sl, vee=vee, mat=mat, fold=.003); s.t.skirt(s.waist + .01, lo, flare, f, folds, .014, d=d + .005, mat=mat)
        if trim and sl: [s.cuff(n, sl - .07, sl, trim, d + .003, 'cloth') for n in 'LR']
        if trim: s.hemline(neck + .02, trim, d + .003)
    def drape(s, c, trim=None, lo=None, side=1, roll=True, d=.026, skirt=True, slope=2.9, hi=0.):
        """A long cloth over one shoulder and under the other arm: himation, toga, kasaya, sari."""
        lo = s.ankle + .06 if lo is None else lo; N = s.neck; top = lambda x: s.sh.z + .03 + hi - max(0, .07 - x * side) * slope
        s.t.shell(lambda p, b: b in ('hips', 'spine', 'chest', 'clav.L', 'clav.R') and p.z > s.waist - .06 and p.z < top(p.x) and hypot(p.x, p.y - N.y) > .075, d, c, 'cloth', 4, .006)
        if skirt: s.t.skirt(s.waist + .03, lo, .185, (lambda p: trim if p.z < lo + .05 else (c(p) if callable(c) else c)) if trim else c, 15, .014, d=d + .008)
        if roll:
            q = side; r = mixc(c, trim or '000000', .16) if isinstance(c, str) else trim or c
            s.t.ribbon([(q * 2.5, s.sh.z - .06), (q * 1.5, N.z + .005, .8), (q * .75, N.z - .05), (q * .1, s.bust + .0), (-q * .62, s.ribs), (-q * 1.05, s.waist + .05, .7)], .075, r, d=d + .012, folds=3, bone=None); s.t.ribbon([(q * 1.35, N.z - .01), (q * 2.1, s.bust), (q * 2.5, s.waist), (q * 2.6, s.hip - .1), (q * 2.6, s.knee)], .17, r, d=d + .01, folds=4)
    def gown_(s, c, trim=None, sl=1.9, hem=.03, flare=.14, folds=15, neck=.09, vee=.04):
        f = (lambda p: trim if p.z < hem + .07 and p.z > hem + .015 else (c(p) if callable(c) else c)) if trim else c; s.robe(f, neck, sl, hem, flare, folds, .02, .013, vee=vee); trim and s.hemline(neck + .02, trim, .016)
    def under(s, c, sl=1.9, neck=.08, d=.007): s.bodice(c, d, neck=neck, sleeve=sl, low=s.waist - .1)
    def pants(s, c, boots=None, shoe=None, top=None, mat='cloth', d=.013):
        s.trousers(c, d=d, mat=mat)
        if boots: s.boots(boots, top or s.ankle + .2)
        if shoe: s.shoes(shoe)
    def shirt(s, c=W_, vee=.0, sl=1.9, neck=.066): s.bodice(c, .008, neck=neck, sleeve=sl, vee=vee, low=s.waist - .1, smooth=3)
    def jacket(s, c, lapel=None, low=None, vee=.3, sl=1.88, d=.021, wide=.0, close=0., lapw=.062, btn=None, mat='cloth'):
        """A tailored coat: open to the waist over the shirt, lapels turned back, skirts to the hip or lower."""
        low = s.hip - .1 if low is None else low; N = s.neck; z0 = N.z - .02 - vee
        def gap(p): return p.y < N.y and p.z > z0 and abs(p.x) < .018 + wide + .1 * min(1.1, (p.z - z0) / max(.05, vee))
        s.t.shell(lambda p, b: (b in ('hips', 'spine', 'chest', 'clav.L', 'clav.R') and p.z > s.waist - .05 and p.z < N.z + .005 and not gap(p)) or (b.startswith(('upperarm', 'forearm')) and s.arm(p, b[-1]) < sl), d, c, mat, 3, .002, grow=slimmed(s, .009))
        s.t.skirt(s.waist + .02, low, .02 if low > s.knee + .1 else .07, c, 5, .004, d=d, open=.05 + close, mat=mat); l = lapel or c
        for q in (1, -1): s.t.ribbon([(q * 2.6, N.z + .008), (q * 1.4, N.z + .004), (q * .75, N.z - .035), (q * .5, N.z - .09), (q * .2, z0 + .03), (q * .06, z0 - .01)], lapw, l, d=d + .004, bone='chest')
        if btn: [s.t.ball((.012, -s.t.radius(0, z, 0) - .003, z), (.0085, .005, .0085), btn, 'metal', 'spine', 8, 5) for z in (z0 - .03, z0 - .1)]
    def tie(s, c, w=.05, bow=False):
        N = s.neck; r = s.t.radius(0, N.z - .03, 0)
        if bow: [s.t.plate([(0, 0), (.055, .022), (.055, -.018)], c, 'cloth', 'chest', .012, lambda x, y, k, q=q: Vector((q * x, -r - .01 - k, N.z - .018 + y))) for q in (1, -1)]; s.t.ball((0, -r - .018, N.z - .018), (.011, .009, .013), c, 'cloth', 'chest')
        else: s.t.ball((0, -r - .006, N.z - .022), (.017, .012, .018), c, 'cloth', 'chest'); s.t.ribbon([(0, N.z - .03, .5), (0, s.bust, .8), (0, s.waist + .0, 1.)], w, c, d=.006, n=16)
    def stand(s, c, h=.045, d=.0, mat='cloth'):
        """A standing collar."""
        N = s.neck; s.t.neckband(N.z - .02, N.z + h - .006, .004 + d * .6, c, mat, dip=.022)
    def points(s, c=W_):
        """A turned-down shirt collar."""
        s.stand(c, .03); N = s.neck; r = s.t.radius(0, N.z - .02, 0); [s.t.plate([(.0, .016), (.05, .03), (.045, -.03)], c, 'cloth', 'chest', .006, lambda x, y, k, q=q: Vector((q * (x + .004), -r - .004 - k + x * .5, N.z + y))) for q in (1, -1)]
    def cape(s, c, lo=.4, lining=None, arc=1.6, spread=.13, clasp=None, mat='cloth', folds=10): 
        s.t.cloak(s.sh.z + .04, lo, spread, c, mat, arc=arc, folds=folds, lining=lining)
        if clasp: r = s.t.radius(0, s.neck.z - .04, 0); s.t.tube([(-.1, -r + .015, s.neck.z - .02), (0, -r - .008, s.neck.z - .045), (.1, -r + .015, s.neck.z - .02)], .0065, clasp, 'metal', 'chest', 8); [s.t.ball((q * .095, -r + .008, s.neck.z - .02), .018, clasp, 'metal', 'chest') for q in (1, -1)]
    def veil(s, c, lo=None, arc=2.0, d=.012, mat='cloth', trim=None, back=.0, high=0., lift=.02):
        """A cloth over the head, open at the face, falling to the shoulders or lower."""
        t = s.t; lo = s.sh.z - .16 if lo is None else lo; z = t.brow; c0 = t.top.y; crown = t.top.z + d; n = 56; V = []; F = []; W = []; N = s.neck; rows = list(np.linspace(0, 1, 9)[1:] ** .6 * (crown - z)) ; Z = [crown + .002 - q for q in rows] + list(np.linspace(z - .03, lo, 15))
        for zz in Z:
            for i in range(n + 1):
                u = i / n * 2 - 1; a = pi + u * arc
                if zz >= z - .001: k = min(1., (zz - z) / (crown - z)); r = (t.skull(a, z + .005, c0) + d) * sqrt(max(.0, 1 - k ** 2.4)) + .001; y = c0
                else:
                    g = min(1, (z - zz) / (z - s.sh.z - .02)); r0 = t.skull(a, z + .005, c0) + d; body = min(s.t.radius(a, min(zz, s.sh.z + .03), 0), .24) + .012; e = max(0, (g - .55) / .45); e = e * e * (3 - 2 * e); r = (r0 + .012 * g + .006 * sin(a * 9 + g * 4) * g) * (1 - e) + (body + .01 * sin(a * 11)) * e; y = c0 * (1 - e)
                V.append(Vector((sin(a) * r, y - cos(a) * r, zz + (lift * (1 - abs(u)) * 0)))); W.append({'head': 1.} if zz > z - .07 else ({'head': .5, 'neck': .5} if zz > N.z + .04 else ({'neck': .3, 'chest': .7} if zz > s.sh.z else {'chest': 1.})))
        m = len(Z)
        for j in range(m - 1):
            for i in range(n): b = j * (n + 1) + i; F.append((b, b + 1, b + n + 2, b + n + 1))
        top = len(V); V.append(Vector((0, c0, crown + .004))); W.append({'head': 1.}); F += [(top, i + 1, i) for i in range(n)]
        f = (lambda p: trim if hypot(p.x, 0) >= 0 and False else c) if False else c; t.add(V, [tuple(reversed(q)) for q in F], f, mat, W); t.add([v * 1 for v in V], F, f, mat, W, solid=False)
        if trim: [t.tube([V[j * (n + 1) + (0 if q > 0 else n)] for j in range(6, m)], .006, trim, 'cloth', 'head', 6, W=None) for q in (1, -1)] if lo > s.sh.z else [t.tube([V[j * (n + 1) + (0 if q > 0 else n)] for j in range(5, 12)], .0055, trim, 'cloth', 'head', 6) for q in (1, -1)]
    def hood(s, c, lo=None): s.veil(c, lo, 2.25, .02)
    def cap(s, c, h=.07, rim=None, mat='cloth', flat=.0, k=.0):
        s.t.crown([(h, -.0 + k, .55 + flat), (h * .8, .008 + k, .85 + flat * .3), (h * .4, .014 + k), (.0, .014), (-.012, .012)], c, mat, cap=True, n=44)
        if rim: s.t.crown([(.022, .021), (.004, .025), (-.014, .02)], rim, 'fur' if mat == 'fur' else mat)
    def brim(s, c, h=.1, r=.09, taper=.9, band=None, mat='felt', dip=.0, curl=0.):
        t = s.t; t.crown([(h, .004, taper * .72), (h * .92, .01, taper), (h * .4, .015, 1.), (.0, .018)], c, mat, cap=True, n=48); c0 = t.top.y; L = [t.skull(a, t.brow, c0) + .016 for a in ring(48)]
        up = lambda a: curl * abs(sin(a)) ** 2 - dip * max(0, cos(a)); t.rings([(t.brow + .004, L, 0, c0), (t.brow + .0, [q + r for q in L], 0, c0, up), (t.brow - .006, [q + r for q in L], 0, c0, up), (t.brow - .004, L, 0, c0)], c, mat, 'head', thick=1)
        if band: t.crown([(.032, .02), (.006, .022)], band, 'cloth')
    def bun(s, col, y=.09, z=.06, r=.045, x=0.): e = s.t.top; s.t.ball((x, e.y + y, s.t.brow + z), (r, r * .85, r), col, 'hairball', n=18, m=12)
    def plait(s, col, q=1, L=.45, r=.017, front=True, tie_=None):
        c = s.t.top.y; z = s.t.brow; y = -.11 if front else .1; P = [(q * .082, c + .0, z - .08), (q * .1, c + (y if front else .06) * .45, z - .2), (q * .1, c + y, z - .34), (q * .092, c + y, z - .1 - L)]; s.t.tube(P, [r * .9, r, r, r * .5], col, 'hairball', 'chest', 9)
        if tie_: s.t.ball(P[-1], (r * .8, r * .8, r), tie_, 'metal', 'chest')
    def locks(s, col, n=500, L=.16, wide=.011, curl=.5, face_=.02):
        """Long loose hair falling from the crown past the shoulders, over whatever cap of hair is worn."""
        t = s.t; e = t.top; R = [(p, (n0 * .6 + Vector((0, .15, -.9))).normalized()) for p, n0 in t.scatter(lambda p: p.z > s.eye.z - .02 and p.y > e.y + .0 + max(0, p.z - s.eye.z - .06) * .3, n)]; t.tuft(R, col, length=L, wide=wide, fall=1.5, curl=curl)
    def crop(s, col, low=.03): s.cap_hair(col, low)
    def jaw(s, col, L=.04, n=1500, full=True, moustache=True, low=0.): s.t.beard(col, L, n, low=low, full=full, moustache=moustache)
    def wig(s, col='e8e4da'):
        s.hair('short03', col); t = s.t; c = t.top.y; z = t.brow
        for q in (1, -1): [t.tube([(q * (.0835 + .003 * i), c - .004 + .034 * e, z - .058 - .0245 * i) for e in (-1, -.5, 0, .5, 1)], [.009, .0135, .0145, .0135, .009], mixc(col, '8a8478', .08 * i), 'hairball', 'head', 10) for i in range(3)]
        t.tube([(0, c + .1, z - .08), (0, c + .12, z - .16), (0, c + .115, z - .28)], [.022, .018, .006], col, 'hairball', 'neck', 9); t.ball((0, c + .12, z - .13), (.045, .015, .018), '1a1614', 'cloth', 'neck')
    def glasses(s, c='2a2420', r=.024):
        e = s.eye; y = e.y - .036; [s.t.tube([(q * e.x + cos(a) * r, y + .006 * abs(cos(a)), e.z + sin(a) * r * .86) for a in np.linspace(0, tau, 22)], .0022, c, 'metal', 'head', 6, 1) for q in (1, -1)]; s.t.tube([(-e.x + r, y, e.z + .004), (0, y - .006, e.z + .008), (e.x - r, y, e.z + .004)], .0022, c, 'metal', 'head', 6); [s.t.tube([(q * (e.x + r), y + .004, e.z + .004), (q * .078, e.y + .02, e.z + .006), (q * .082, e.y + .085, e.z - .0)], .0022, c, 'metal', 'head', 6) for q in (1, -1)]
    def apron(s, c, w=.2, lo=None, bib=True, mat='leather'):
        lo = s.knee if lo is None else lo; s.t.ribbon([(0, s.waist + .03), (0, s.hip - .05), (0, lo)], w * 1.9, c, mat, d=.02, bone='hips', n=20); s.sash(s.waist, .025, c, .02)
        if bib: s.t.ribbon([(0, s.sh.z - .1), (0, s.bust - .04), (0, s.waist)], w * 1.1, c, mat, d=.016, bone='chest', n=16); [s.t.ribbon([(q * .3, s.sh.z - .1), (q * .7, s.sh.z), (q * 1.5, s.neck.z + .0)], .02, c, mat, d=.02, bone='chest', n=12) for q in (1, -1)]
    def strap(s, c, q=1, w=.035, d=.018, bag=None):
        s.t.ribbon([(q * 1.3, s.neck.z - .01), (q * .6, s.sh.z - .06), (0, s.ribs + .03), (-q * .8, s.waist), (-q * 1.4, s.waist - .06)], w, c, 'leather', d=d)
        if bag: r = s.t.radius(-q * 1.5, s.hip, 0) + .05; x = -q * r; [s.t.ball((x, .0, s.hip - .02), (.035, .085, .085), bag, 'leather', 'hips', 14, 10), s.t.ball((x - q * .018, .0, s.hip + .02), (.028, .088, .05), mixc(bag, '000000', .25), 'leather', 'hips', 14, 8), s.t.ball((x - q * .045, .0, s.hip - .01), .009, GOLD, 'metal', 'hips', 8, 6)]
    def pendant(s, c=GOLD, drop=.12, r=.016, mat='metal', chain=None, gem=None):
        a = .1; z = s.neck.z - drop - .02; R = lambda a, z: s.t.radius(a, z, 0) + .008; P = [(sin(q) * min(.12, R(q, s.neck.z - .01)), -cos(q) * min(.13, R(q, s.neck.z - .02)), s.neck.z - .012 - drop * max(0, cos(q)) ** 2) for q in np.linspace(-1.9, 1.9, 21)]; P = [(x, min(y, -R(atan2(x, -y), zz)) if abs(atan2(x, -y)) < 1.2 else y, zz) for x, y, zz in P]; s.t.tube(P, .0032, chain or c, 'metal', 'chest', 5, 1); y = -R(0, z); s.t.ball((0, y - .003, z), (r, .007, r * 1.15), c, mat, 'chest', 16, 10)
        if gem: s.t.ball((0, y - .009, z), r * .5, gem, 'gem', 'chest', 10, 8)
    def pads(s, c, rows=3, mat='metal'): s.lames([c, mixc(c, '000000', .2)], rows, mat=mat)
    def mail(s, c='7d848c', lo=None, sl=1.2): s.tunic(c, lo or s.hip - .12, sl, mat='mail', d=.016, flare=.03, folds=9, neck=.09)
    def plate_(s, c='9aa2ac', trim=GOLD, legs=True):
        s.cuirass(c, trim); s.lames([c, mixc(c, '20242a', .3)], 5); [s.cuff(n, 1.05, 1.85, c, .016) for n in 'LR']; [s.cuff(n, .92, 1.1, trim, .022) for n in 'LR']
        if legs: s.t.shell(lambda p, b: b.startswith('thigh') and s.knee < p.z < s.hip - .04, .014, c, 'metal', 2, 0); s.greaves(c); s.t.shell(lambda p, b: b.startswith(('shin', 'thigh')) and abs(p.z - s.knee) < .055, .024, trim if False else c, 'metal', 2, 0); s.boots(c, s.ankle + .06, mat='metal')
    def suit(s, c, accent, trim=None, bulk=.022, pack=True, gloves=None, mat='cloth', ring_=None, seams=True, side=None):
        """A pressure suit: quilted, with a neck ring, hoses, a chest unit and gloves."""
        t = s.t; tr = trim or accent; f = lambda p: accent if seams and abs(abs(p.x) - .115) < .006 and p.z > s.waist else side if side and (abs(p.x) > abs(s.sh.x) + .015 or p.z < s.waist and abs(p.x) > .155) else c; s.trousers(f, d=bulk, mat=mat); s.bodice(f, bulk + .004, neck=.085, sleeve=1.9, mat=mat, smooth=3, fold=.004)
        for n in 'LR': s.cuff(n, 1.82, 1.95, ring_ or 'b8c0c8', bulk + .012); s.cuff(n, .9, .98, tr, bulk + .008, 'cloth'); s.cuff(n, .3, .36, accent, bulk + .007, 'cloth')
        s.boots(gloves or mixc(c, '303840', .35), s.ankle + .16, bulk + .004); N = s.neck; t.rings([(N.z + .052, [.098] * 48, 0, N.y - .012), (N.z + .03, [.112] * 48, 0, N.y - .01), (N.z + .005, [.112] * 48, 0, N.y - .008), (N.z - .02, [.1] * 48, 0, N.y - .006)], ring_ or 'b8c0c8', 'metal', 'neck', thick=1); s.belt(s.waist, .035, tr, bulk + .012, 'cloth', ring_ or 'b8c0c8')
        if pack: r = t.radius(0, s.bust - .06, 0); [t.ball((x, -r - .012, z), sz, col, m, 'chest', 14, 8) for x, z, sz, col, m in ((0, s.bust - .07, (.075, .022, .05), mixc(c, '20282e', .4), 'leather'), (-.04, s.bust - .055, (.012, .024, .012), 'e04a30', 'gem'), (0, s.bust - .055, (.012, .024, .012), 'e8c040', 'gem'), (.04, s.bust - .055, (.012, .024, .012), '50c070', 'gem'))]; [t.tube([(q * .06, -r - .012, s.bust - .1), (q * .12, -r + .0, s.bust - .16), (q * .15, -r + .07, s.waist + .02)], .011, accent, 'leather', 'spine', 8) for q in (1, -1)]
    def visor(s, c='c0c8d0', glow='7ad0f0'):
        t = s.t; c0 = t.top.y; z = s.eye.z; t.tube([(sin(a) * (t.skull(a, t.brow, c0) + .016), c0 - cos(a) * (t.skull(a, t.brow, c0) + .02), z + .055) for a in np.linspace(-2.0, 2.0, 24)], .006, c, 'metal', 'head', 8, 1); [t.ball((q * .09, c0 + .0, z + .045), (.012, .022, .022), c, 'metal') for q in (1, -1)]; t.ball((.092, c0 - .012, z + .045), .008, glow, 'gem')
    def earring_(s, c=GOLD, drop=.02): s.earring(c, .009, drop)
    def pin(s, c, x=.07, z=0., r=.012, mat='metal'): a = asin_(x / .16); q = s.t.radius(a, s.bust + z, 0); s.t.ball((sin(a) * q, -cos(a) * q - .004, s.bust + z), (r, .005, r), c, mat, 'chest', 14, 8)
    # ---- what they hold. Along a grip: d up out of the fist, x to their left, z toward the body.
    def put(s, t, kind, n='R', *a, **k):
        B = 'hand.' + n; o = s.grips[n]; at = lambda d, x=0., z=0.: o + Vector((x, -d, z)); HOLD[kind](s, t, at, B, *a, **k)
def slimmed(s, k): x = abs(s.t.h.joint('upperarm01.L').x) - .02; return lambda p: -k * max(0, min(1, (abs(p.x) - x) / .05))
def asin_(x): return math.asin(max(-1, min(1, x)))
HOLD = {}
def hold(f): HOLD[f.__name__.strip('_')] = f; return f
def slab(t, at, B, x0, x1, d0, d1, z0, z1, col, mat='cloth'):
    V = [at(d, x, z) for d in (d0, d1) for x, z in ((x0, z0), (x1, z0), (x1, z1), (x0, z1))]; F = [(3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]; t.add(V, F + [f[::-1] for f in F], col, mat, B, solid=False)
def bar(t, at, B, a, b, r, col, mat='leather', n=8, x=0., z=0.): t.tube([at(a, x, z), at((a + b) / 2, x, z), at(b, x, z)], r, col, mat, B, n)
@hold
def pen(s, t, at, B, col='d8c090', L=.16, tip='1a1614'): t.tube([at(-.05, 0, .01), at(.0), at(-.0 + L * .3, 0, .02), at(L, 0, .05)][::-1], [.0028, .0038, .0038, .0025], col, 'leather', B, 6); t.ball(at(-.055, 0, .01), .004, tip, 'metal', B, 6, 4)
@hold
def quill(s, t, at, B, col='f4efe4'): t.tube([at(-.06, 0, -.03), at(.03, 0, .0)], .003, 'e8dcc0', 'bone', B, 6); s.plume(at(.03, 0, .0), at(.24, .02, .08), .016, col, None, B, .1)
@hold
def brush(s, t, at, B, col='a8302a', L=.22, wood='7a5230'): bar(t, at, B, -.09, L - .06, .0045, wood); t.tube([at(-.09), at(-.112)], .006, 'c0c4c8', 'metal', B, 6); t.tube([at(-.11), at(-.128), at(-.145)], [.006, .0075, .001], col, 'fur', B, 6)
@hold
def palette(s, t, at, B, cols=('e8e0d0', 'c8a040', 'a8402a', '2f5a8a', '3a6a40', '2a2020')):
    t.plate([(cos(a) * (.15 + .02 * cos(2 * a)), sin(a) * .1) for a in ring(26)], '8a5c34', 'leather', B, .008, lambda x, y, k: at(.035 + k, x + .05, y - .05)); [t.ball(at(.048, .05 + cos(a) * .1, -.05 + sin(a) * .065), (.017, .007, .015), c, 'gem', B, 8, 5) for c, a in zip(cols, np.linspace(.3, 4.6, len(cols)))]
@hold
def tablet(s, t, at, B, col='b8875c', w=.075, h=.1, marks='6a4426'):
    slab(t, at, B, -w, w, .03, .055, -h - .04, h - .04, col, 'leather')
    for j in range(7):
        for i in range(8): x = -w * .82 + i * w * .235; z = -h - .02 + j * h * .27; t.ball(at(.0565, x + .003 * (j % 2), z), (.0045 if (i * 3 + j) % 3 else .0075, .002, .0024), marks, 'leather', B, 5, 3)
@hold
def book(s, t, at, B, col='6b2420', open=True, w=.1, h=.13, mark='c0302a'):
    if open:
        for q in (1, -1):
            slab(t, at, B, *sorted((0, q * w)), .02, .026, -h - .03, h - .03, col); V = [at(.03 + .022 * sin(pi * min(1, u * 1.15)) + .002, q * u * w * .95, z) for z in (-h * .95 - .03, h * .95 - .03) for u in np.linspace(0, 1, 7)]; F = [(i, i + 1, i + 8, i + 7) for i in range(6)]; t.add(V, F + [f[::-1] for f in F], 'f2e8d0', 'cloth', B, solid=False)
            for j in range(9): z = -h * .8 - .03 + j * h * .19; [t.tube([at(.034 + .022 * sin(pi * min(1, u * 1.15)), q * u * w * .95, z) for u in (.16, .4, .62, .86)], .0011, '4a3a30', 'leather', B, 4, 1)]
        t.ribbon if False else t.tube([at(.05, 0, -h - .03), at(.02, .004, -h - .07)], .004, mark, 'cloth', B, 5, flat=.3)
    else: slab(t, at, B, -w * .8, w * .8, .02, .028, -h - .02, h - .02, col); slab(t, at, B, -w * .76, w * .78, .028, .062, -h * .97 - .02, h * .97 - .02, 'efe6d0'); slab(t, at, B, -w * .8, w * .8, .062, .07, -h - .02, h - .02, col)
@hold
def scroll(s, t, at, B, L=.17, r=.018, col='efe0bc', tie_='a8302a'): bar(t, at, B, -L, L, r, col, 'cloth', 14); bar(t, at, B, -.045, -.025, r + .003, tie_, 'cloth', 12); [t.ball(at(q * (L + .012)), .011, '6b4426', 'leather', B, 8, 6) for q in (1, -1)]
@hold
def sheet(s, t, at, B, w=.11, h=.15, col='f2ead6', lines='5a4a3c', n=8, fn=None):
    V = [at(.03 + .02 * sin(u * pi), -w + 2 * w * u, -h * 1.4 + 2 * h * v) for v in np.linspace(0, 1, 9) for u in np.linspace(0, 1, 9)]; F = [(j * 9 + i, j * 9 + i + 1, j * 9 + i + 10, j * 9 + i + 9) for j in range(8) for i in range(8)]; C = [lin(fn(u, v)) for v in np.linspace(0, 1, 9) for u in np.linspace(0, 1, 9)] if fn else col; t.add(V, F + [f[::-1] for f in F], C, 'cloth', B, solid=False)
    if lines: [t.tube([at(.033 + .02 * sin(u * pi), -w + 2 * w * u, -h * 1.4 + 2 * h * v) for u in np.linspace(.12, .5 + .38 * ((k * 7) % 5) / 4, 5)], .0012, lines, 'leather', B, 4, 1) for k, v in enumerate(np.linspace(.12, .88, n))]
@hold
def staff(s, t, at, B, L0=-1.0, L1=.65, col='6b4426', r=.013, top=None, knob=.025, mat='leather'):
    bar(t, at, B, L0, L1, r, col, mat, 9)
    if top: t.ball(at(L1 + knob * .6), knob, top, 'metal', B)
@hold
def spear(s, t, at, B, L0=-1.0, L1=.9, tip='b9bec4', L=.24, w=.03, wood='7a5230', tassel=None): bar(t, at, B, L0, L1, .0125, wood); t.tube([at(L1), at(L1 + L * .35), at(L1 + L)], [.012, w, .001], tip, 'metal', B, 8, flat=.25); tassel and t.tuft([(at(L1 - .02 - .006 * (i % 6)), Vector((cos(i), .5, sin(i)))) for i in range(50)], tassel, 'fur', B, .08, .008, .6)
@hold
def sword(s, t, at, B, L=.72, w=.024, col='c9ced4', g=GOLD, grip='3a2418', curve=0., guard=.07, knob=.018):
    bar(t, at, B, -.09, .06, .0125, grip); t.tube([at(.066, 0, -guard), at(.07), at(.066, 0, guard)], .0085, g, 'metal', B, 8); t.ball(at(-.1), knob, g, 'metal', B); V = []; F = []; n = 20
    for i in range(n + 1): u = i / n; ww = w * (1 - u ** 6) + .0008; c = at(.075 + L * u, 0, curve * u * u); V += [c + Vector((0, 0, ww)), c + Vector((.004, 0, 0)), c - Vector((0, 0, ww)), c - Vector((.004, 0, 0))]
    F = [(i * 4 + j, i * 4 + (j + 1) % 4, i * 4 + 4 + (j + 1) % 4, i * 4 + 4 + j) for i in range(n) for j in range(4)]; t.add(V, F + [f[::-1] for f in F], col, 'metal', B, solid=False)
@hold
def axe(s, t, at, B, L=.45, col='9aa0a6', wood='5a3a22', m=.85): bar(t, at, B, -.25, L, .0125, wood); t.plate([(x * m, y * m) for x, y in [(-.03, .02), (.02, .06), (.075, .13), (.12, .15), (.05, .172), (-.05, .172), (-.13, .15), (-.075, .13), (-.04, .06)]], col, 'metal', B, .013, lambda x, y, q: at(L - .07 + x, q - .0065, -y)); t.ball(at(L - .07), .025, col, 'metal', B)
@hold
def hammer(s, t, at, B, L=.24, col='7a8088', wood='7a5230', big=1.): bar(t, at, B, -.12, L, .012 * big, wood); t.tube([at(L, 0, -.06 * big), at(L, 0, .06 * big)], .024 * big, col, 'metal', B, 10)
@hold
def chisel(s, t, at, B, col='a8b0b8', L=.14): bar(t, at, B, -.02, .1, .01, '7a5230'); bar(t, at, B, -.02 - L, -.02, .007, col, 'metal', 6)
@hold
def dividers(s, t, at, B, col='d0a850', L=.17, spread=.05): [t.tube([at(.05), at(-.04, q * spread * .5), at(.05 - L, q * spread)], [.007, .0055, .0015], col, 'metal', B, 6) for q in (1, -1)]; t.ball(at(.055), .011, col, 'metal', B); t.tube([at(-.03, -spread * .45), at(-.02), at(-.03, spread * .45)], .003, col, 'metal', B, 5)
@hold
def square(s, t, at, B, col='8a5c34'): slab(t, at, B, -.012, .012, -.06, .26, -.008, .008, col, 'leather'); slab(t, at, B, -.006, .17, .24, .262, -.007, .007, col, 'leather')
@hold
def cord(s, t, at, B, col='c8a468', L=.5, knots=7, bob='8a8f96', swing=.0):
    t.tube([at(.0), at(-L * .3, swing, -.0), at(-L * .7, swing * 1.4), at(-L, swing * 1.6)], .0045, col, 'cloth', B, 6); [t.ball(at(-L * (i + 1) / (knots + 1), swing * 1.2), .0095, mixc(col, '4a2a18', .3), 'cloth', B, 6, 5) for i in range(knots)]
    if bob: t.tube([at(-L, swing * 1.6), at(-L - .03, swing * 1.6), at(-L - .075, swing * 1.6)], [.006, .017, .001], bob, 'metal', B, 8)
@hold
def coil(s, t, at, B, col='b8925c', n=5, r=.08, tail=.3): [t.tube([at(-.02 + .016 * j + .01 * sin(a * 2 + j), r * cos(a), -r * .7 + r * sin(a)) for a in np.linspace(0, tau, 18)], .0085, mixc(col, '3a2818', .1 * (j % 3)), 'leather', B, 6, 1) for j in range(n)]; t.tube([at(0, .0, -.02), at(-tail * .4, .02, -.06), at(-tail, .0, -.04)], .0085, col, 'leather', B, 6)
@hold
def skein(s, t, at, B, col='6a1f5a', wet='8a2f74', L=.42):
    for i in range(16): a = i * 2.4; q = .012 + .018 * ((i * 7) % 5) / 4; t.tube([at(.03, cos(a) * q, sin(a) * q * .7), at(-.03, cos(a) * q * 1.3, sin(a) * q), at(-L * .5, cos(a) * q * 1.9, sin(a) * q * 1.5), at(-L - .03 * (i % 3), cos(a) * q * 1.2, sin(a) * q)], [.005, .0068, .0068, .004], (col, wet, mixc(col, '200818', .4))[i % 3], 'cloth', B, 6)
    t.tube([at(.0, cos(a) * .03, sin(a) * .025) for a in np.linspace(0, tau, 14)], .007, wet, 'cloth', B, 6, 1); [t.ball(at(-L - .06 - .05 * i, .012 * (i % 2)), (.0045, .0045, .008), wet, 'gem', B, 6, 5) for i in range(4)]
@hold
def cloth(s, t, at, B, col='c02a3a', w=.16, L=.4, trim=None):
    n = 12; V = []; C = []
    for j in range(n + 1):
        v = j / n
        for i in range(n + 1): u = i / n - .5; V.append(at(.02 - L * v, u * w * (1 + .5 * v), .02 * sin(u * 19 + v * 3) * (.4 + v))); q = trim if trim and v > .88 else (col(u, v) if callable(col) else col); C.append(lin(q))
    F = [(j * (n + 1) + i, j * (n + 1) + i + 1, j * (n + 1) + i + n + 2, j * (n + 1) + i + n + 1) for j in range(n) for i in range(n)]; t.add(V, F + [f[::-1] for f in F], C, 'cloth', B, solid=False)
@hold
def bowl(s, t, at, B, col='a06a3c', r=.07, fill=None, mat='leather'):
    P = [(.0, .3), (.012, .62), (.035, .9), (.058, 1.)]; t.rings if False else None; n = 22; V = [at(.03 + h, cos(a) * r * k, -.03 + sin(a) * r * k) for h, k in P + [(.056, .93), (.02, .6)] for a in ring(n)]; F = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(5) for i in range(n)]; t.add(V, F + [f[::-1] for f in F], col, mat, B, solid=False)
    if fill: t.ball(at(.074, 0, -.03), (r * .9, .012, r * .9), fill, 'fur' if fill in ('d8b060',) else 'leather', B, 18, 6)
@hold
def cup(s, t, at, B, col='d8b060', r=.034, h=.08, mat='metal'): n = 18; V = [at(d, cos(a) * q, sin(a) * q) for d, q in ((-h * .5, r * .7), (0, r * .85), (h * .5, r), (h * .5, r * .86), (-h * .3, r * .6)) for a in ring(n)]; F = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(4) for i in range(n)]; t.add(V, F + [f[::-1] for f in F], col, mat, B, solid=False)
@hold
def jug(s, t, at, B, col='b8683c', r=.055, mat='leather'): t.tube([at(-.17, 0, -.06), at(-.12, 0, -.06), at(-.05, 0, -.06), at(.02, 0, -.06), at(.06, 0, -.06)], [r * .6, r, r * .95, r * .45, r * .6], col, mat, B, 16); t.tube([at(.04, 0, -.03), at(.02, 0, .01), at(-.08, 0, .0), at(-.1, 0, -.02)], .009, col, mat, B, 7)
@hold
def lamp(s, t, at, B, col='c89a40', glow='ffd890'): t.tube([at(-.02), at(-.06)], .008, col, 'metal', B); t.tube([at(-.06), at(-.08), at(-.09)], [.012, .05, .054], col, 'metal', B, 12); t.ball(at(-.15), (.034, .055, .034), glow, 'gem', B, 12, 10); [t.tube([at(-.09, cos(a) * .046, sin(a) * .046), at(-.21, cos(a) * .046, sin(a) * .046)], .004, col, 'metal', B, 5) for a in ring(6)]; t.tube([at(-.21), at(-.225)], .054, col, 'metal', B, 12)
@hold
def flask(s, t, at, B, col='8ad0b0', glass='cfe4e8', glow=False): t.tube([at(.09), at(.03), at(.0), at(-.05), at(-.09)], [.014, .014, .022, .05, .046], glass, 'gem', B, 16); t.ball(at(-.06), (.045, .032, .045), col, 'gem', B, 14, 8)
@hold
def globe(s, t, at, B, col='3a6a9a', r=.06, land='7a9a50', ring_=None):
    t.ball(at(.05 + r, 0, -.03), r, col, 'gem', B, 24, 16); [t.ball(at(.05 + r + cos(a * 2.1) * r * .6, sin(a) * cos(a * 1.3) * r * .75, -.03 - abs(cos(a)) * r * .62), r * .38, land, 'leather', B, 8, 6) for a in ring(5)]
    if ring_: t.tube([at(.05 + r + sin(a) * r * .5, cos(a) * r * 1.5, -.03 + sin(a) * r * 1.3) for a in np.linspace(0, tau, 30)], .004, ring_, 'metal', B, 6, 1)
@hold
def slate(s, t, at, B, col='1a2028', glow='6ad0f0', w=.1, h=.075, mat='metal'):
    """A lit pane: whatever the age reads from."""
    slab(t, at, B, -w, w, .02, .03, -h - .05, h - .05, col, mat); slab(t, at, B, -w * .92, w * .92, .031, .032, -h * .9 - .05, h * .9 - .05, mixc(glow, '10181c', .55), 'gem'); [slab(t, at, B, -w * .8, -w * .8 + w * (.5 + .9 * ((i * 5) % 4) / 4), .0325, .0335, -h * .75 - .05 + i * h * .28, -h * .67 - .05 + i * h * .28, glow, 'gem') for i in range(5)]
@hold
def orb(s, t, at, B, col='a0e0ff', r=.045, ring_='d8dce4', lift=.12):
    t.ball(at(lift, 0, -.04), r, col, 'gem', B, 20, 14)
    if ring_: [t.tube([at(lift + sin(a) * r * 1.5 * c, cos(a) * r * 1.5, -.04 + sin(a) * r * 1.5 * d) for a in np.linspace(0, tau, 26)], .0028, ring_, 'metal', B, 5, 1) for c, d in ((.4, .9), (.9, -.4))]
@hold
def flower(s, t, at, B, col='f0f0e8', heart='e8c040', stem='4a7a34', r=.035, n=9): t.tube([at(-.16), at(0), at(.14, 0, .01)], .004, stem, 'leather', B, 6); [s.plume(at(.14, 0, .01), at(.15 + .01 * sin(a), cos(a) * r * 1.4, .01 + sin(a) * r * 1.4), r * .4, col, None, B) for a in ring(n)]; t.ball(at(.15, 0, .008), r * .33, heart, 'fur', B, 8, 6)
@hold
def branch(s, t, at, B, col='4f7a34', L=.34, fruit=None): t.tube([at(-.1), at(.06, .01), at(L, .05)], [.006, .005, .002], '5a4028', 'leather', B, 6); [s.plume(at(.02 + L * .09 * i, .01 + .004 * i), at(.05 + L * .1 * i, (.09 if i % 2 else -.07), -.03 + .02 * (i % 3)), .013, col, None, B) for i in range(10)]; fruit and [t.ball(at(.08 + .05 * i, .03 * (1 if i % 2 else -1), -.02), .013, fruit, 'gem', B, 8, 6) for i in range(4)]
@hold
def wheat(s, t, at, B, col='d8b050', n=9): [(t.tube([at(-.14, .003 * i), at(.05, .008 * (i - n / 2)), at(.24 + .02 * (i % 3), .02 * (i - n / 2), .02 * (i % 3 - 1))], .0028, col, 'leather', B, 5), [t.ball(at(.2 + .014 * j + .02 * (i % 3), .02 * (i - n / 2) * (1 + .05 * j), .02 * (i % 3 - 1)), (.007, .007, .01), mixc(col, 'a87020', .2 * (j % 2)), 'leather', B, 6, 4) for j in range(5)]) for i in range(n)]; t.tube([at(-.02), at(.02)], .022, 'a04030', 'cloth', B, 10)
@hold
def shears(s, t, at, B, col='b0b6bc'): [t.tube([at(-.06, q * .02, 0), at(.02, -q * .004), at(.14, -q * .02)], [.006, .008, .001], col, 'metal', B, 6, flat=.5) for q in (1, -1)]
@hold
def scales(s, t, at, B, col='d0a850', w=.16):
    t.tube([at(.02, -w), at(.05), at(.02, w)], .005, col, 'metal', B, 6); t.ball(at(.06), .012, col, 'metal', B)
    for q in (1, -1): [t.tube([at(.02, q * w), at(-.14, q * w + cos(a) * .045, sin(a) * .045)], .0016, col, 'metal', B, 4) for a in ring(3)]; t.tube([at(-.14, q * w), at(-.152, q * w)], [.05, .035], col, 'metal', B, 16); t.ball(at(-.13, q * w), (.022, .015, .022), ('b8283a', 'e8d8b0')[q > 0], 'gem', B, 8, 6)
@hold
def beads(s, t, at, B, col='7a3a22', n=26, L=.3): [t.ball(at(-L * .5 + cos(a) * L * .5, sin(a) * L * .13, -.01), .0085, col, 'gem', B, 8, 6) for a in ring(n)]
@hold
def baton_(s, t, at, B, col='f1e8d6', L=.34, r=.004): t.tube([at(-.07), at(.0), at(L)], [r * 2.2, r * 1.6, r * .5], col, 'bone', B, 7)
@hold
def violin(s, t, at, B, col='8a4420'):
    t.plate([(cos(a) * (.095 - .028 * exp_(sin(a) * 2.4) + .012 * (sin(a) < 0)), sin(a) * .165) for a in ring(36)], col, 'leather', B, .04, lambda x, y, k: at(k - .02, y - .0, x)) if False else t.plate([(cos(a) * (.1 - .032 * exp_(sin(a) * 2.6)), sin(a) * .16) for a in ring(36)], col, 'leather', B, .036, lambda x, y, k: at(.02 + k, x, .2 + y)); bar_ = [at(.056, 0, .1), at(.05, 0, -.02), at(.04, 0, -.13)]; t.tube(bar_, [.014, .012, .01], '1a1210', 'leather', B, 7); t.ball(at(.035, 0, -.16), (.012, .016, .022), col, 'leather', B); [t.tube([at(.066, x, .3), at(.075, x, .2), at(.056, x * .6, -.13)], .0009, 'e8e0d0', 'metal', B, 4) for x in (-.012, -.004, .004, .012)]
def exp_(x): return math.exp(-x * x)
@hold
def bow_(s, t, at, B, col='5a3020'): t.tube([at(.0, -.1, 0), at(.012, .2), at(.0, .52)], .0035, col, 'leather', B, 6); t.tube([at(-.02, -.08), at(-.012, .52)], .0022, 'f0ece0', 'fur', B, 5); t.ball(at(-.008, -.09), .012, '1a1412', 'leather', B, 8, 6)
@hold
def lyre(s, t, at, B, col='c89a50', h=.4): t.tube([at(-.02, .09, .0), at(.02, .11), at(h * .5, .13), at(h, .1)], .011, col, 'leather', B, 8); t.tube([at(-.02, -.09), at(.02, -.11), at(h * .5, -.13), at(h, -.1)], .011, col, 'leather', B, 8); t.tube([at(h * .95, -.14), at(h * .95, .14)], .009, mixc(col, '3a2010', .4), 'leather', B, 8); t.ball(at(-.06), (.11, .03, .08), '7a4a26', 'leather', B, 20, 10); [t.tube([at(-.05, x * .6, -.03), at(h * .95, x, -.01)], .0013, 'f0e8d0', 'metal', B, 4) for x in np.linspace(-.08, .08, 7)]
@hold
def drum(s, t, at, B, col='a0522a', r=.12): t.tube([at(-.02, 0, -.1), at(.05, 0, -.1)], r, col, 'leather', B, 26); t.ball(at(.05, 0, -.1), (r, .008, r), 'ead8b0', 'leather', B, 26, 5)
@hold
def flag_(s, t, at, B, col='c02a30', L=.5, w=.3, pole=.7): bar(t, at, B, -.12, pole, .008, '6b4426'); HOLD['cloth'](s, t, lambda d, x=0., z=0.: at(pole - w * .5 + x, .02 - (d - .02), z), B, col, w, L)
@hold
def telescope(s, t, at, B, col='d0a850', body='3a2418'): [t.tube([at(.02, 0, a), at(.02, 0, b)], r, c, m, B, 14) for a, b, r, c, m in ((.16, .02, .016, col, 'metal'), (.02, -.14, .021, body, 'leather'), (-.14, -.3, .026, body, 'leather'), (-.3, -.33, .03, col, 'metal'), (.01, .03, .024, col, 'metal'))]
@hold
def key(s, t, at, B, col='d0a850', n=3): [(t.tube([at(-.02, .01 * i), at(-.12, .02 * i - .02)], .004, col, 'metal', B, 6), t.tube([at(-.12, .02 * i - .02), at(-.12, .02 * i + .002)], .004, col, 'metal', B, 5), t.tube([at(-.105, .02 * i - .02), at(-.105, .02 * i - .004)], .004, col, 'metal', B, 5)) for i in range(n)]; t.tube([at(cos(a) * .035 + .01, sin(a) * .035) for a in np.linspace(0, tau, 18)], .0045, col, 'metal', B, 6, 1)
@hold
def seal(s, t, at, B, col='d0a850', wax='a01c22'): bar(t, at, B, -.05, .05, .012, '3a2418'); t.tube([at(-.05), at(-.075)], [.018, .022], col, 'metal', B, 14); t.tube([at(-.075), at(-.08)], .02, wax, 'gem', B, 14)
@hold
def fish(s, t, at, B, col='8aa0b0'): t.tube([at(.05), at(-.02), at(-.12), at(-.24), at(-.3)], [.008, .026, .034, .012, .006], col, 'gem', B, 12, flat=.5); [s.plume(at(-.29), at(-.37, q * .05), .02, col, None, B) for q in (1, -1)]
@hold
def shell(s, t, at, B, col='e8d0c0', pearl='fbf6ee'): [t.ball(at(.03 + .012 * q, 0, -.05 - .0 * q), (.055, .012, .05), col, 'gem', B, 16, 6) for q in (0,)]; t.tuft if False else None; t.tube([at(.05, -.05, -.02), at(.1, -.055, .0), at(.1, .055, .0), at(.05, .05, -.02)], [.004, .02, .02, .004], col, 'gem', B, 8); t.ball(at(.052, 0, -.055), .013, pearl, 'gem', B, 14, 10)
@hold
def mask(s, t, at, B, col='e8c050', lip='a02a30'): t.ball(at(.12, 0, -.0), (.075, .1, .03), col, 'gem', B, 24, 14); [t.ball(at(.14, q * .028, -.028), (.014, .008, .006), '1a1210', 'leather', B, 10, 6) for q in (1, -1)]; t.tube([at(.085, -.03, -.027), at(.075, 0, -.033), at(.085, .03, -.027)], .006, lip, 'leather', B, 6); t.tube([at(.12, 0, -.03), at(.1, 0, -.042)], [.008, .013], col, 'gem', B, 8); bar(t, at, B, -.08, .05, .006, '6b4426')
@hold
def helmet(s, t, at, B, c='e8ecf0', vis='c89030', stripe='c03028'):
    """A helmet carried on the arm."""
    o = lambda d, x, z: at(d - .02, x + .12, z - .06); t.ball(o(0, 0, 0), (.14, .15, .15), c, 'gem', B, 26, 18); t.ball(o(.01, 0, -.055), (.105, .095, .11), vis, 'gem', B, 22, 14); t.tube([o(-.13, cos(a) * .1, sin(a) * .1) for a in np.linspace(0, tau, 26)], .013, 'b0b8c0', 'metal', B, 8, 1); t.tube([o(sin(a) * .152, 0, cos(a) * .152) for a in np.linspace(.3, 2.6, 14)], .009, stripe, 'cloth', B, 6, 1)
@hold
def wrench(s, t, at, B, col='a8b0b8'): bar(t, at, B, -.12, .14, .009, col, 'metal'); [t.tube([at(.13, 0, 0), at(.17, q * .026), at(.2, q * .02)], .009, col, 'metal', B, 6) for q in (1, -1)]
@hold
def torch(s, t, at, B): bar(t, at, B, -.25, .22, .014, '5a3a22'); t.ball(at(.25), (.03, .045, .03), '3a2a20', 'cloth', B); t.tube([at(.24), at(.3), at(.36, .01), at(.45)], [.022, .04, .026, .002], 'ffb040', 'gem', B, 10)
@hold
def fan(s, t, at, B, col='e8e0d0', ink='a83028'): [t.plate([(0, 0), (.026, .2), (-.026, .2)], (col, mixc(col, ink, .35))[i % 2], 'cloth', B, .003, lambda x, y, k, a=a: at(-.03 + y * cos(a) - x * sin(a), y * sin(a) + x * cos(a), k + .002 * (int(a * 10) % 2))) for i, a in enumerate(np.linspace(-1.1, 1.1, 11))]
@hold
def model(s, t, at, B, col='d8b888', kind='bridge'):
    """A small working model stood on the open hand."""
    if kind == 'bridge': slab(t, at, B, -.13, .13, .07, .08, -.07, -.01, col, 'leather'); [t.tube([at(.02 + .055 * sin(a), cos(a) * .12, z) for a in np.linspace(0, pi, 14)], .006, mixc(col, '5a3a20', .4), 'leather', B, 6, 1) for z in (-.065, -.015)]; [bar(t, at, B, .03, .075, .004, col, x=x, z=-.04) for x in (-.07, -.035, 0, .035, .07)]
    elif kind == 'wing': [t.plate([(0, 0), (.05, .03), (.2, .01), (.15, -.04), (.08, -.02), (.05, -.05)], col, 'cloth', B, .004, lambda x, y, k, q=q: at(.06 + x * .25 + k, q * x, y - .03)) for q in (1, -1)]; t.tube([at(.06, 0, .05), at(.065, 0, -.1)], .008, '7a5230', 'leather', B, 6)
    elif kind == 'ship': t.tube([at(.05, 0, .09), at(.03, 0, .03), at(.03, 0, -.05), at(.06, 0, -.13)], [.006, .026, .026, .003], '6b4426', 'leather', B, 9); bar(t, at, B, .04, .2, .003, '6b4426', z=-.02); slab(t, at, B, -.05, .05, .08, .18, -.03, -.026, col)
    elif kind == 'engine': t.tube([at(.03, -.05, -.04), at(.03, .08, -.04)], .03, '9a6a3a', 'metal', B, 14); bar(t, at, B, .04, .14, .008, '7a8088', 'metal', x=.05, z=-.04); t.tube([at(.13, .05, -.04), at(.15, -.02, -.04), at(.12, -.08, -.04)], .006, '7a8088', 'metal', B, 6); t.tube([at(.06 + cos(a) * .05, -.09, -.04 + sin(a) * .05) for a in np.linspace(0, tau, 20)], .006, '5a6068', 'metal', B, 6, 1)
    elif kind == 'rocket': t.tube([at(.02), at(.06), at(.18), at(.27), at(.33)], [.02, .026, .026, .018, .001], col, 'gem', B, 14); [slab(t, at, B, *sorted((q * .02, q * .06)), .02, .09, -.002, .002, 'c03028') for q in (1, -1)]
    elif kind == 'station': [t.tube([at(.1 + cos(a) * r, sin(a) * r, -.03) for a in np.linspace(0, tau, 30)], w, col, 'metal', B, 7, 1) for r, w in ((.09, .011), (.03, .014))]; [t.tube([at(.1, 0, -.03), at(.1 + cos(a) * .09, sin(a) * .09, -.03)], .004, col, 'metal', B, 5) for a in ring(6)]

DUR_ = dict(Work=5., Idle=6., Talk=3.6, Greet=3.0, Angry=2.8, Pleased=2.6)
def figure(k):
    e = CAST[k]; L = deepcopy({q: v for q, v in e['who'].items() if q not in ('acts', 'st')}); L['st'] = deepcopy(e['who']['st']); L['acts'] = deepcopy(e['who']['acts'])
    L.update(wear=e['wear'], hold=e.get('hold', ()), work=e['work'], seed=sum(map(ord, k)), lite=e.get('lite', 0), aim=e.get('aim', 'up'), prop='', grip=tuple(e.get('grip', tuple({h[1] if len(h) > 1 else 'R' for h in e.get('hold', ())}))))
    court.MOODS[k] = dict(calm='proud').get(e.get('mood'), e.get('mood', 'warm')); L['ideal'] = True; L['age'] *= .82; L['weight'] = .47 + (L['weight'] - .5) * .75; L['muscle'] = max(L['muscle'], .55 if L['sex'] == 'm' else .45)  # at their best, and still their own age
    rulers.DUR = DUR_; rulers.ruler_pose = cast_pose; random.seed(L['seed']); f0 = Cast(k, L); f0.build(); f0.assemble(); rulers.perform(f0); export(f0)
def who_(sex, race, age, skin, tint, eye, brow, dye, height=1.72, muscle=.55, weight=.48, tempo=.85, st=None, habits=None, tall=0., **fc):
    r = {'C': {CA: 1}, 'A': {AF: 1}, 'S': {AS: 1}}.get(race) if isinstance(race, str) else race
    return who(sex, r, age, muscle, weight, height, skin, tint, eye, brow, dye, st or S(L=BELLY, R=STAFF), habits or [('hd', 2, .1, 1, .5), ('ch', 0, .015, 2, 0), ('fL', 2, .04, 1, 1)], {}, '', tempo, None, **fc)
def mix_(c=0., a=0., s=0.): return {k: v for k, v in ((CA, c), (AF, a), (AS, s)) if v}

# ---------------------------------------------------------------- light
HOURS = dict(
 dawn=dict(sky=['3c4a84', 'd08a8c', 'ffc890', 'ffe0bc', '7a6488', .4, .15, 2.], sun=[150, 9, 'ffc488', 1.4, .024], rim=[156, 20, 'ffc080', 2.2], key=[-34, 28, 'ffe6c8', 1.25], amb=['a496b4', .42], fog=['e8b498', .0066], exp=.93),
 morning=dict(sky=['3a78c0', 'a4c8e0', 'fcecd0', 'fffaf0', 'b0bcc8', .35, 0., 1.4], sun=[-54, 30, 'fff0d0', 1.6, 0.], rim=[148, 30, 'ffeccc', 1.6], key=[30, 28, 'fff2e0', 1.2], amb=['a8b8d0', .4], fog=['e4dccc', .0055], exp=.88),
 noon=dict(sky=['2468b8', '84b8e4', 'f0ecdc', 'ffffff', 'a8b8c8', .3, 0., 1.1], sun=[-48, 50, 'fff6e4', 1.7, 0.], rim=[146, 38, 'fff2dc', 1.5], key=[32, 30, 'fff6ea', 1.2], amb=['a8bcd8', .42], fog=['dce4e4', .0045], exp=.85),
 gold=dict(sky=['3a5a98', 'd8a888', 'ffd090', 'ffe8c0', '9a7a80', .42, 0., 2.2], sun=[-64, 14, 'ffcc88', 1.6, 0.], rim=[150, 22, 'ffc880', 2.2], key=[32, 26, 'ffe8cc', 1.1], amb=['a49cb4', .4], fog=['ecc498', .0064], exp=.92),
 dusk=dict(sky=['28284e', '8a4a6a', 'ff9058', 'ffb488', '4a3454', .46, .35, 2.6], sun=[158, 6, 'ff9a58', 1.35, .034], rim=[158, 18, 'ff9858', 2.6], key=[-36, 28, 'ffdab4', 1.5], amb=['8c749c', .42], fog=['c87860', .0076], exp=.97),
 night=dict(sky=['060a1c', '14243e', '30445a', '5a6a80', '0e1628', .3, 1.1, 1.2], sun=[-138, 40, 'b4c8f0', .95, -.022], rim=[152, 28, 'a0c0e8', 2.1], key=[-34, 28, 'ffd8ac', 1.7], amb=['6078a0', .48], fog=['28384c', .0085], exp=1.03, night=.55),
 storm=dict(sky=['28323e', '4e5c68', '96a0a0', 'b4bcbc', '2c343c', .92, 0., 3.2], sun=[-60, 26, 'dce4ea', 1.1, 0.], rim=[150, 28, 'dce8f0', 2.], key=[32, 28, 'fff0e0', 1.35], amb=['8a98a8', .46], fog=['7e8a90', .0105], exp=.96),
 mist=dict(sky=['7a90a0', 'aebcc0', 'e4e6d8', 'f4f4ea', '94a0a4', .8, 0., 1.6], sun=[140, 18, 'f8eed8', 1.15, 0.], rim=[152, 28, 'f8f0dc', 1.8], key=[-32, 28, 'fff2e2', 1.2], amb=['a4b0b4', .46], fog=['ccd4cc', .0155], exp=.92),
 snow=dict(sky=['5a7ea8', 'a8c0d4', 'f0eee6', 'ffffff', '94a4b4', .6, 0., 1.6], sun=[-52, 20, 'fff0dc', 1.35, 0.], rim=[150, 28, 'e8f2ff', 1.9], key=[32, 26, 'ffeedc', 1.15], amb=['a4b8d0', .44], fog=['d8e2ea', .0085], exp=.88),
 room=dict(sky=['6a88a8', 'b4c4d0', 'f4ecd8', 'ffffff', '94a0ac', .5, 0., 1.4], sun=[-58, 34, 'fff0d4', 1.35, 0.], rim=[148, 32, 'ffeccc', 1.7], key=[-36, 30, 'fff0dc', 1.35], amb=['a49c94', .46], fog=['b8a890', .0085], exp=.95),
 lamp=dict(sky=['0c0c18', '1c1a28', '3a2c2c', '4a3a38', '100e18', .4, .5, 1.], sun=[-128, 36, 'ffcc94', .6, 0.], rim=[152, 28, 'ffb070', 2.2], key=[-34, 26, 'ffdcb0', 2.05], amb=['90705c', .42], fog=['4a3024', .012], exp=1.02, night=.5),
 void=dict(sky=['02040c', '060a1c', '0e1830', '26345a', '04060e', .12, 1.6, .8], sun=[-52, 26, 'fff6e8', 1.5, 0.], rim=[150, 26, '9cd0ff', 2.3], key=[32, 26, 'f4f4ff', 1.35], amb=['6c80a8', .5], fog=['101a30', .0035], exp=1., night=.35))
def hour(kind, az=None, **k):
    d = json.loads(json.dumps(HOURS[kind]))
    if az is not None: d['sun'][0] = az
    for q, v in k.items():
        if q == 'tint': d['sky'][2] = v; d['fog'][0] = v
        elif q == 'high': d['sky'][0] = v
        elif q == 'mid': d['sky'][1] = v
        elif q == 'thick': d['fog'][1] = v
        elif q == 'cloud': d['sky'][5] = v
        elif q == 'warm': d['key'][2] = v
        elif q == 'rimc': d['rim'][2] = v
        else: d[q] = v
    return d

# ---------------------------------------------------------------- places
from stages import *
import stages
Shape.cone = lambda s, x, y, z, r, h, col, code=PLASTER, n=8: s.lathe(x, y, z, [(r, 0), (r * .5, h * .5), (.005, h)], col, code, n)
def room(s, w=9., h=4., d=5.5, wall_='c8b494', trim='6a4a30', win=(), beams=0, glow='fff2d8', code=PLASTER, side=True, dado=None, ceil=None, pane='5a4634', dim=1.):
    """Back and side walls with their windows, seen from where the visitor stands."""
    s.box(0, 0, -d - .15, w, h, .3, wall_, code)
    if side: [s.box(q * w / 2, 0, -d / 2 - .6, .3, h, d + 1.2, mix(wall_, '000000', .08), code) for q in (-1, 1)]
    if dado: s.box(0, 0, -d + .03, w, 1.05, .08, dado, WOOD); s.box(0, 1.05, -d + .05, w, .07, .14, mix(dado, 'ffffff', .1), WOOD); [s.box(-w / 2 + (i + .5) * w / 10, .16, -d + .09, w / 13, .72, .03, mix(dado, '000000', .18), WOOD) for i in range(10)]
    s.box(0, h - .22, -d + .04, w, .22, .2, trim, WOOD); s.box(0, 0, -d + .03, w, .16, .12, trim, WOOD)
    if ceil: s.box(0, h, -d / 2 - .6, w, .2, d + 1.4, ceil, WOOD)
    for i in range(beams): s.box(0, h - .3 + .02, -d + .7 + i * (d - .4) / max(1, beams), w, .24, .22, trim, WOOD)
    for x, y, ww, hh, *k in win:
        kind = k[0] if k else 'sash'; z = -d + .02
        if kind == 'arch': s.box(x, y, z, ww, hh - ww / 2, .04, glow, GLOW); s.add([(x, y + hh - ww / 2, z + .021)] + [(x + cos(a) * ww / 2, y + hh - ww / 2 + sin(a) * ww / 2, z + .021) for a in np.linspace(0, pi, 15)], [(0, i, i + 1) for i in range(1, 15)], glow, GLOW); voussoirs(s, x, y + hh - ww / 2, z + .06, ww / 2, .16, .16, (trim, mix(trim, 'ffffff', .12)), n=13, legs=hh - ww / 2)
        elif kind == 'round': s.add([(x, y + hh / 2, z + .021)] + [(x + cos(a) * ww / 2, y + hh / 2 + sin(a) * hh / 2, z + .021) for a in np.linspace(0, tau, 29)], [(0, i, i + 1) for i in range(1, 29)], glow, GLOW); [s.rod((x + cos(a) * ww / 2, y + hh / 2 + sin(a) * hh / 2, z + .05), (x + cos(b) * ww / 2, y + hh / 2 + sin(b) * hh / 2, z + .05), .06, trim, WOOD) for a, b in zip(np.linspace(0, tau, 21), np.linspace(0, tau, 21)[1:])]; s.rod((x - ww / 2, y + hh / 2, z + .05), (x + ww / 2, y + hh / 2, z + .05), .03, trim, WOOD); s.rod((x, y, z + .05), (x, y + hh, z + .05), .03, trim, WOOD)
        else:
            s.box(x, y, z, ww, hh, .04, glow, GLOW); [s.box(x + q * (ww / 2 + .05), y - .05, z + .05, .1, hh + .1, .12, trim, WOOD) for q in (-1, 1)]; [s.box(x, yy, z + .05, ww + .24, .1, .16, trim, WOOD) for yy in (y - .1, y + hh)]; nx = 1 if kind == 'open' else max(2, round(ww / .42)); ny = 1 if kind == 'open' else max(2, round(hh / .5))
            [s.box(x - ww / 2 + ww * i / nx, y, z + .04, .025, hh, .03, pane, WOOD) for i in range(1, nx)]; [s.box(x, y + hh * i / ny, z + .04, ww, .025, .03, pane, WOOD) for i in range(1, ny)]
def desk(s, x=0., z=.62, w=1.7, d=.62, h=.9, col='6a4428', cloth_=None, legs=True, apron_=.16, yaw=0):
    with s.push(x, 0, z, yaw):
        s.box(0, h - .05, 0, w, .05, d, col, WOOD); s.box(0, h - .05 - apron_, 0, w * .94, apron_, d * .86, mix(col, '000000', .15), WOOD)
        if legs: [s.lathe(a * w * .44, 0, b * d * .36, [(.035, 0), (.05, .1), (.03, .3), (.045, h - .3), (.045, h - .1)], mix(col, '000000', .1), WOOD, 10) for a in (-1, 1) for b in (-1, 1)]
        if cloth_: s.box(0, h, 0, w * 1.02, .012, d * 1.04, cloth_, PLASTER); s.box(0, h - .3, d * .53, w * 1.02, .3, .012, cloth_, PLASTER)
def papers(s, x, y, z, n=6, col='efe6d0', w=.2, h=.28): [s.box(x + s.rng.uniform(-.1, .1), y + .004 * i, z + s.rng.uniform(-.06, .06), w, .004, h, mix(col, 'ffffff', .3 * s.rng.random()), PLASTER, yaw=s.rng.uniform(-.5, .5)) for i in range(n)]
def rolls(s, x, y, z, n=6, L=.4, col='eadcb8', yaw=0): [s.rod((x + (i % 3) * .07 - .07 - L / 2 * cos(yaw), y + .035 + .06 * (i // 3), z + L / 2 * sin(yaw)), (x + (i % 3) * .07 - .07 + L / 2 * cos(yaw), y + .035 + .06 * (i // 3), z - L / 2 * sin(yaw)), .033, mix(col, '8a6a40', .15 * (i % 3)), PLASTER, n=8) for i in range(n)]
def shelf(s, x, z, w=1.6, h=2.6, col='5a3a24', kind='books', yaw=0, rows=5, y=0., d=.34):
    P = ['6b2420', '2a4a5a', '7a5a2a', '3a4a2a', '4a2a4a', '8a7a5a', '2f3a5a']; r = s.rng
    with s.push(x, y, z, yaw):
        s.box(0, 0, -d / 2 + .02, w, h, .04, mix(col, '000000', .3), WOOD); [s.box(q * w / 2, 0, 0, .06, h, d, col, WOOD) for q in (-1, 1)]; [s.box(0, h * i / rows, 0, w, .045, d, col, WOOD) for i in range(rows + 1)]
        for j in range(rows):
            y0 = h * j / rows + .045; a = -w / 2 + .08; H = h / rows - .1
            while a < w / 2 - .12:
                if kind == 'books': ww = r.uniform(.035, .075); hh = H * r.uniform(.66, .96); r.random() < .93 and s.box(a + ww / 2, y0, .02, ww * .92, hh, d * .7, P[r.randrange(7)], PLASTER); a += ww
                elif kind == 'scrolls': q = .045; [s.rod((a + q + (k % 2) * .04, y0 + .05 + .08 * k, -.12), (a + q + (k % 2) * .04, y0 + .05 + .08 * k, .13), q * .9, mix('e6d6b0', 'a88850', r.random() * .5), PLASTER, n=7) for k in range(int(H / .1))]; a += .12
                elif kind == 'jars': q = r.uniform(.05, .085); s.lathe(a + q, y0, 0, [(q * .7, 0), (q, H * .3), (q * .9, H * .55), (q * .5, H * .68), (q * .55, H * .76)], ('b8683c', '7a8a6a', 'c8b48a', '5a6a7a', '8a4a34')[r.randrange(5)], PLASTER, 12); a += q * 2.3
                elif kind == 'boxes': q = r.uniform(.12, .24); s.box(a + q / 2, y0, 0, q * .92, H * r.uniform(.5, .9), d * .8, mix('a88858', '5a6a70', r.random()), WOOD); a += q
                elif kind == 'glow': q = .1; s.box(a + q / 2, y0, .05, q * .7, H * .8, .05, ('6ad0f0', 'f0c060', '80e0a0')[r.randrange(3)] if r.random() < .7 else '20282e', GLOW); a += q * 1.2
def easel(s, x, z, w, h, fn, yaw=0, y=.75, frame=None, m=30):
    with s.push(x, 0, z, yaw):
        [s.rod((q * .34, 0, .1), (q * .06, y + h + .25, -.04), .022, OAK, WOOD, n=6) for q in (-1, 1)]; s.rod((0, 0, -.6), (0, y + h, -.06), .02, OAK, WOOD, n=6); s.box(0, y - .04, .06, w * .9, .04, .1, OAK, WOOD); picture(s, 0, y, .06, w, h, fn, m=m, frame=frame)
def picture(s, x, y, z, w, h, fn, yaw=0, frame=None, m=30, n=None):
    """A painted surface, one colour for each small patch."""
    n = n or max(6, int(m * h / w))
    with s.push(x, y, z, yaw):
        V = [(-w / 2 + w * i / m, h * j / n, .012) for j in range(n + 1) for i in range(m + 1)]; F = [(j * (m + 1) + i, j * (m + 1) + i + 1, j * (m + 1) + m + 2 + i, j * (m + 1) + m + 1 + i) for j in range(n) for i in range(m)]; C = [hexcol(fn(i / m, 1 - j / n)) if isinstance(fn(i / m, 1 - j / n), str) else fn(i / m, 1 - j / n) for j in range(n + 1) for i in range(m + 1)]; s.add(V, F, None, PLASTER, smooth=True, cols=C, jitter=0, sheet=True); s.box(0, 0, -.01, w, h, .02, 'b8a888', PLASTER)
        if frame: [s.box(q * (w / 2 + .04), -.08, .01, .08, h + .16, .07, frame, METAL if frame == GOLD else WOOD) for q in (-1, 1)]; [s.box(0, yy, .01, w + .16, .08, .07, frame, METAL if frame == GOLD else WOOD) for yy in (-.08, h)]
def stool(s, x, z, h=.48, r=.18, col=OAK): s.cyl(x, h - .04, z, r, .05, col, WOOD, 16); [s.rod((x + cos(a) * r * .9, 0, z + sin(a) * r * .9), (x + cos(a) * r * .6, h - .03, z + sin(a) * r * .6), .018, col, WOOD, n=6) for a in (.5, 2.6, 4.7)]
def chair(s, x, z, yaw=0, col='5a3a24', seat='7a2c2c', h=1.15): 
    with s.push(x, 0, z, yaw): s.box(0, .44, 0, .5, .07, .48, seat, PLASTER); [s.box(a * .22, 0, b * .2, .05, .44, .05, col, WOOD) for a in (-1, 1) for b in (-1, 1)]; [s.box(a * .22, .44, -.21, .05, h - .44, .05, col, WOOD) for a in (-1, 1)]; s.box(0, .62, -.21, .4, h - .72, .04, seat, PLASTER); s.box(0, h - .06, -.21, .5, .08, .06, col, WOOD)
def lantern(s, x, y, z, r=.11, glow='ffcf80', col='3a2a20'): s.cyl(x, y, z, r, r * 2.2, glow, GLOW, 8); [s.rod((x + cos(a) * r, y, z + sin(a) * r), (x + cos(a) * r, y + r * 2.2, z + sin(a) * r), .012, col, WOOD, n=4) for a in ring(6)]; s.lathe(x, y + r * 2.2, z, [(r * 1.25, 0), (r * .3, r * .6), (.001, r * .8)], col, METAL, 8); s.cyl(x, y - .03, z, r * 1.15, .03, col, METAL, 8)
def awning(s, x, z, w, d, h, a, b, yaw=0, drop=.5, n=12):
    with s.push(x, 0, z, yaw):
        [s.rod((q * w / 2, 0, d / 2), (q * w / 2, h - drop, d / 2), .035, OAK, WOOD, n=6) for q in (-1, 1)]; [s.rod((q * w / 2, 0, -d / 2), (q * w / 2, h, -d / 2), .035, OAK, WOOD, n=6) for q in (-1, 1)]
        for i in range(n):
            x0, x1 = -w / 2 + w * i / n, -w / 2 + w * (i + 1) / n; c = (a, b)[i % 2]; sag = lambda t: -.16 * sin(pi * t); P = [(xx, h - drop * t + sag(t), -d / 2 + d * t) for t in np.linspace(0, 1, 6) for xx in (x0, x1)]; F = [(2 * j, 2 * j + 1, 2 * j + 3, 2 * j + 2) for j in range(5)]; s.add(P, F, c, PLASTER, smooth=True, sheet=True); s.add(P, [q[::-1] for q in F], c, PLASTER, smooth=True, sheet=True); s.box((x0 + x1) / 2, h - drop - .2, d / 2, w / n, .2, .012, c, PLASTER)
def stall(s, x, z, w=1.6, goods=('c8502a', 'e0b040', '6a8a3a'), col='7a5230', yaw=0, aw=None, h=.8):
    with s.push(x, 0, z, yaw):
        s.box(0, 0, 0, w, h, .6, col, WOOD); n = len(goods)
        for i, c in enumerate(goods): xx = -w / 2 + (i + .5) * w / n; s.lathe(xx, h, 0, [(w / n * .42, 0), (w / n * .46, .1), (w / n * .4, .1)], '9a7040', THATCH, 12); [s.blob(xx + s.rng.uniform(-1, 1) * w / n * .28, h + .11 + .03 * s.rng.random(), s.rng.uniform(-.13, .13), .055, c, PLASTER, 1, 6) for _ in range(9)]
        if aw: awning(s, 0, 0, w * 1.15, 1.2, 2.2, *aw, n=8)
def forge(s, x, z, k=1., col='6a5a50'): s.box(x, 0, z, 1.3 * k, .8 * k, .9 * k, col, STONE); s.box(x, .8 * k, z, .9 * k, .06, .6 * k, 'ff7a28', GLOW); [s.blob(x + s.rng.uniform(-.35, .35) * k, .87 * k, z + s.rng.uniform(-.2, .2) * k, .07 * k, ('ff9a40', '3a2420', 'ffc060')[i % 3], GLOW if i % 3 != 1 else PLASTER, 1, 6) for i in range(14)]; s.loft([(x, 1.7 * k, z - .1), (x, 2.4 * k, z - .15), (x, 4.6 * k, z - .2)], [.7 * k, .4 * k, .3 * k], mix(col, '000000', .25), STONE, 10)
def anvil(s, x, z, y=0): s.cyl(x, y, z, .2, .5, OAK, WOOD, 12); s.box(x, y + .5, z, .2, .1, .16, IRON, METAL); s.box(x, y + .6, z, .42, .13, .16, IRON, METAL); s.loft([(x + .2, y + .67, z), (x + .42, y + .7, z)], [(.06, .06), (.005, .005)], IRON, METAL, 8)
def crate(s, x, z, w=.6, y=0, yaw=0, col='8a6238'): s.box(x, y, z, w, w * .8, w, col, WOOD, yaw); [s.box(x, y + w * .8 * q, z, w * 1.04, .05, w * 1.04, mix(col, '000000', .25), WOOD, yaw) for q in (.02, .88)]
def barrel(s, x, z, h=.8, y=0, col='7a5230'): s.lathe(x, y, z, [(h * .3, 0), (h * .38, h * .3), (h * .38, h * .7), (h * .3, h), (.001, h)], col, WOOD, 16); [s.lathe(x, y + h * q, z, [(h * .375, 0), (h * .385, .03), (h * .375, .06)], '4a4a4c', METAL, 16) for q in (.2, .72)]
def sack(s, x, z, r=.26, y=0, col='c8b088', open_=None): s.lathe(x, y, z, [(r * .8, 0), (r * 1.05, r * .5), (r, r * 1.2), (r * .7, r * 1.7), (r * .8, r * 1.9)], col, PLASTER, 14); open_ and s.blob(x, y + r * 1.75, z, r * .74, open_, FUR, .5, 10)
def scaffold(s, x, z, w, h, d=1., col='a07a48', n=3): [s.rod((x + a * w / 2, 0, z + b * d / 2), (x + a * w / 2, h, z + b * d / 2), .045, col, WOOD, n=6) for a in (-1, 0, 1) for b in (-1, 1)]; [(s.box(x, h * (i + 1) / (n + .3), z, w * 1.1, .06, d, mix(col, 'ffffff', .1), WOOD), s.rod((x - w / 2, h * i / (n + .3), z + d / 2), (x, h * (i + 1) / (n + .3), z + d / 2), .03, col, WOOD, n=5)) for i in range(n)]
def crane(s, x, z, h, L, yaw=0, col='7a5a38', load=None):
    with s.push(x, 0, z, yaw): s.rod((0, 0, 0), (0, h, 0), .12, col, WOOD, n=8); s.rod((0, h * .9, 0), (L, h * 1.12, 0), .09, col, WOOD, n=8); s.rod((0, h * .55, 0), (L * .55, h * 1.02, 0), .06, col, WOOD, n=6); s.rod((L, h * 1.12, 0), (L, h * .5, 0), .02, 'c8b088', PLAIN, n=4); load and s.box(L, h * .5 - .7, 0, 1., .7, .8, load, STONE)
def town(g, n, x0, x1, z, cols=('d8c4a0', 'c8a87c', 'e4d4b4'), roof=('a8583a', '8a4a34'), h=(2.5, 5.), seed=1., d=10, kind='gable', y=0.):
    r = g.rng
    for i in range(n): x = x0 + (x1 - x0) * (i + .5) / n + r.uniform(-.5, .5); w = (x1 - x0) / n * r.uniform(.8, 1.15); hh = r.uniform(*h); zz = z - r.random() * d; g.box(x, y, zz, w, hh, w, cols[i % len(cols)], PLASTER, yaw=r.uniform(-.1, .1)); [g.box(x - w * .3 + w * .3 * k, y + hh * .5, zz + w * .51, w * .1, hh * .16, .05, '4a3a30', PLAIN) for k in range(3)]; (g.gable(x, y + hh, zz, w, w * .45, w, roof[i % len(roof)], TILE) if kind == 'gable' else g.hip(x, y + hh, zz, w, w * .4, w, roof[i % len(roof)], TILE) if kind == 'hip' else g.dome(x, y + hh, zz, w * .4, w * .4, roof[i % len(roof)], PLASTER, 12, 5) if kind == 'dome' and i % 3 == 0 else g.box(x, y + hh, zz, w * 1.02, .3, w * 1.02, mix(cols[i % len(cols)], '000000', .12), PLASTER) if kind != 'none' else None)
def skyline(g, n, x0, x1, z, h=(12, 40), cols=('5a7088', '7a8ea0', '3e5468'), lit='f8e4b0', d=18, y=0., taper=1., glowing=.5):
    r = g.rng
    for i in range(n):
        x = x0 + (x1 - x0) * (i + .5) / n + r.uniform(-1, 1); w = (x1 - x0) / n * r.uniform(.6, 1.); hh = r.uniform(*h); zz = z - r.random() * d; c = cols[i % len(cols)]; g.box(x, y, zz, w, hh, w, c, PLASTER, top=taper)
        for j in range(int(hh / 1.6)): r.random() < glowing + .3 and g.box(x, y + .8 + j * 1.6, zz + w * .5 * (1 - (1 - taper) * j * 1.6 / hh) + .03, w * .8 * (1 - (1 - taper) * j * 1.6 / hh), .5, .05, lit if r.random() < glowing else mix(c, 'ffffff', .25), GLOW if glowing > .3 else PLAIN)
def hills(g, z=-60, h=12, col='6a8a4a', seed=1., n=9, w=70): ridge(g, n, -w, w, z, h, col, seed)
def sea_rocks(g, n, z, col='6a6a64'): [g.rock(g.rng.uniform(-24, 24), -.8, z - g.rng.random() * 12, g.rng.uniform(1, 3.5), g.rng.uniform(.8, 2.6), g.rng.uniform(1, 3), col, ROCK, 8, .3) for _ in range(n)]
def screen(s, x, y, z, w, h, glow='6ad0f0', yaw=0, bg='0e1a22', rows=6, frame='3a444c', kind='text'):
    with s.push(x, y, z, yaw):
        s.box(0, 0, 0, w, h, .03, bg, GLOW); [s.box(q * w / 2, -.03, 0, .04, h + .06, .06, frame, METAL) for q in (-1, 1)]; [s.box(0, yy, 0, w, .04, .06, frame, METAL) for yy in (-.04, h)]; r = s.rng
        if kind == 'text': [s.box(-w * .42 + w * .5 * q / 2, h * (.1 + .8 * i / rows), .02, w * .5 * q, h * .25 / rows, .01, glow, GLOW) for i in range(rows) for q in (r.uniform(.4, 1.6),)]
        elif kind == 'graph': P = [(-w * .42 + w * .84 * i / 12, h * (.2 + .55 * (.5 + .5 * sin(i * .7 + w)) * (i + 4) / 16), .025) for i in range(13)]; [s.rod(a, b, .012, glow, GLOW, n=4) for a, b in zip(P, P[1:])]; [s.box(-w * .4 + w * .8 * i / 7, h * .08, .02, w * .05, h * .1 * (1 + (i * 3) % 4), .01, mix(glow, bg, .4), GLOW) for i in range(8)]
        elif kind == 'map': [s.blob(r.uniform(-.38, .38) * w, r.uniform(.2, .8) * h, .015, w * r.uniform(.04, .1), mix(glow, bg, .35), GLOW, .7, 8) for _ in range(12)]; [s.rod((r.uniform(-.4, .4) * w, r.uniform(.15, .85) * h, .03), (r.uniform(-.4, .4) * w, r.uniform(.15, .85) * h, .03), .006, glow, GLOW, n=4) for _ in range(6)]
        elif kind == 'orbit': [[s.rod((cos(a) * w * q, h / 2 + sin(a) * h * q * .7, .025), (cos(b) * w * q, h / 2 + sin(b) * h * q * .7, .025), .006, glow, GLOW, n=4) for a, b in zip(np.linspace(0, tau, 19), np.linspace(0, tau, 19)[1:])] for q in (.16, .28, .4)]; s.blob(0, h / 2, .03, h * .07, 'ffd070', GLOW)
def planet(g, x, y, z, r, a='3a6a9a', b='6a8a50', c='f0f4f4', n=48):
    N = n; M = n // 2; V = []; C = []; rr = g.rng.random() * 9
    for j in range(M + 1):
        t = pi * j / M
        for i in range(N + 1): p = tau * i / N; q = (sin(t) * cos(p), cos(t), sin(t) * sin(p)); V.append((x + r * q[0], y + r * q[1], z + r * q[2])); e = sin(q[0] * 4 + rr) + sin(q[1] * 5 + rr * 2) + sin(q[2] * 4.6 + q[0] * 3); f_ = sin(q[1] * 13 + 2.5 * sin(q[0] * 5 + rr)) ; C.append(hexcol(c) if f_ > .72 or abs(q[1]) > .93 else (hexcol(b) if e > .55 else hexcol(a)))
    F = [(j * (N + 1) + i, j * (N + 1) + i + 1, (j + 1) * (N + 1) + i + 1, (j + 1) * (N + 1) + i) for j in range(M) for i in range(N)]; g.add(V, F, None, PLASTER, smooth=True, cols=C, jitter=0)
def torus(g, x, y, z, R, r, col, tilt=0., yaw=0., n=48, code=METAL, lit=None, spokes=0, flat=1.):
    P = [Vector((cos(a) * R, 0, sin(a) * R)) for a in np.linspace(0, tau, n + 1)]; q = Euler((tilt, yaw, 0), 'XYZ').to_matrix(); P = [q @ p + Vector((x, y, z)) for p in P]; [g.rod(tuple(a), tuple(b), r, col, code, n=8) for a, b in zip(P, P[1:])]
    if lit: [g.blob(*(p * .0 + (p - Vector((x, y, z))) * (1 - r * .9 / R) + Vector((x, y, z))), r * .35, lit, GLOW, 1, 6) for p in P[::2]]
    [g.rod((x, y, z), tuple(P[int(i * n / spokes)]), r * .35, col, code, n=6) for i in range(spokes)]
def stars(g, n=60, z=-90, w=90, h=50, cols=('ffffff', 'bcd8ff', 'ffe0b0')): [g.blob(g.rng.uniform(-w, w), g.rng.uniform(-6, h), z - g.rng.random() * 20, g.rng.uniform(.06, .22), cols[i % len(cols)], GLOW, 1, 5) for i in range(n)]
def goat(s, x, z, yaw=0, k=.5, col='c8b8a0', horn=True):
    with s.push(x, 0, z, yaw, k): s.loft([(-.55, .9, 0), (-.2, .95, 0), (.35, .95, 0), (.6, 1.05, 0)], [(.2, .24), (.25, .28), (.24, .27), (.16, .2)], col, FUR, 10, fine=2); s.loft([(.55, 1.05, 0), (.8, 1.4, 0), (1.05, 1.42, 0), (1.2, 1.32, 0)], [(.13, .14), (.1, .12), (.1, .12), (.05, .06)], col, FUR, 8, fine=2); [s.rod((a, 0, b * .14), (a, .85, b * .14), .045, mix(col, '4a3a30', .3), FUR, n=6) for a in (-.45, .4) for b in (-1, 1)]; horn and [s.rod((.95, 1.5, b * .06), (.8, 1.85, b * .16), .035, '6a5a48', PLAIN, r2=.008, n=6) for b in (-1, 1)]
def bird(s, x, y, z, k=.3, col='f0f0ec', yaw=0): 
    with s.push(x, y, z, yaw, k): s.loft([(-.4, 0, 0), (0, 0, 0), (.4, .08, 0)], [.02, .12, .05], col, PLASTER, 7); [s.add([(.12, .04, 0), (-.14, .04, 0), (-.2, .3, b * .9), (.0, .32, b * .8)], [(0, 1, 2, 3), (3, 2, 1, 0)], col, PLASTER) for b in (-1, 1)]
def furrows(g, x, z, w, d, n, a='7a5a38', b='7a9a40', y=.0): [(g.box(x - w / 2 + w * (i + .5) / n, y, z, w / n * .6, .14, d, a, PLASTER), [g.blob(x - w / 2 + w * (i + .5) / n, y + .22, z - d / 2 + d * (j + .5) / 9, .18, b, LEAF, 1, 6) for j in range(9)]) for i in range(n)]
def waterwheel(s, x, y, z, r, yaw=0): [wheel(s, x + cos(yaw) * q, y, z - sin(yaw) * q, r, OAK, 12, yaw + pi / 2) for q in (-.35, .35)]; [s.box(x + 0, y + sin(a) * r, z + cos(a) * r, .8, .06, .3, '7a5a38', WOOD) for a in ring(12)]
def kiln(s, x, z, k=1., col='b87a50'): s.dome(x, 0, z, 1. * k, 1.5 * k, col, PLASTER, 20, 8); s.box(x, .1, z + .9 * k, .5 * k, .5 * k, .3 * k, 'ff8a38', GLOW); s.cyl(x, 1.4 * k, z, .22 * k, .5 * k, col, PLASTER, 12)
def loom(s, x, z, yaw=0, cols=('a8302a', 'e0b040', '2a4a7a'), w=1.4, h=1.9):
    with s.push(x, 0, z, yaw): [s.rod((q * w / 2, 0, 0), (q * w / 2, h, 0), .05, OAK, WOOD, n=8) for q in (-1, 1)]; [s.rod((-w / 2 - .1, y, 0), (w / 2 + .1, y, 0), .045, OAK, WOOD, n=8) for y in (.3, h)]; [s.rod((-w * .45 + w * .9 * i / 26, .3, .02), (-w * .45 + w * .9 * i / 26, h, .02), .005, 'efe6d0', PLAIN, n=3) for i in range(27)]; picture(s, 0, .32, .02, w * .9, h * .55, lambda u, v: cols[int(abs((u * 8) % 2 - 1) * 3 + v * 9) % len(cols)], m=24)

# ---------------------------------------------------------------- short hand for the authored files
SK = dict(ycm='young_caucasian_male', yc2='young_caucasian_male2', mcm='middleage_caucasian_male', ocm='old_caucasian_male', yam='young_african_male', mam='middleage_african_male', ysm='young_asian_male', msm='middleage_asian_male', ycf='young_caucasian_female', yf2='young_caucasian_female2', mcf='middleage_caucasian_female', yaf='young_african_female', maf='middleage_african_female', ysf='young_asian_female')
FC = dict(hn='nose_hump_incr', nl='nose_scale_vert_incr', nw='nose_scale_horiz_incr', nt='nose_scale_horiz_decr', np='nose_point_down', nu='nose_point_up', ng='nose_greek_incr', cb='cheek_bones_incr', cf='cheek_volume_incr', ch='cheek_volume_decr', cw='chin_width_incr', cn='chin_width_decr', cp='chin_prominent_incr', cd='chin_prominent_decr', lw='mouth_scale_horiz_incr', ln='mouth_scale_horiz_decr', lf='mouth_lowerlip_volume_incr', lu='mouth_upperlip_volume_incr', lt='mouth_upperlip_volume_decr', es='eye_scale_incr', ew='eye_scale_horiz_incr', eb='eye_bag_incr', ep='eye_epicanthus_in', et='eye_corner2_up', ed='eye_eyefold_angle_down', eh='eye_height2_decr', bd='brows_trans_down', fh='forehead_scale_vert_incr', fn='forehead_nubian_incr', nd='neck_double_incr', nk='neck_scale_vert_incr', er='ear_wing_incr', el='ear_lobe_incr', O='head_oval', R='head_round', S='head_square', T='head_triangular', D='head_diamond', G='head_rectangular')
def P(spec, traits, L='belly', R='rest', habits=None, **st):
    """'m C1 .4 mcm f0c8ac blue 03 5a4030 1.76 .6 .5 .9': sex, peoples, age, skin, tint, eyes, brows, hair, height, muscle, weight, tempo. Traits are the letters of FC with tenths."""
    q = spec.split(); race = {'CAS'.index(c[0]): float(c[1:] or 1) for c in q[1].split('+')}; n = {0: CA, 1: AF, 2: AS}; fc = {}
    for w in traits.split(): a = w.rstrip('0123456789'); fc[FC[a]] = float(w[len(a):] or 10) / 10
    g = lambda i, d: float(q[i]) if len(q) > i else d; pose = lambda v: POSES[v] if isinstance(v, str) else v
    return who_(q[0], {n[a]: b for a, b in race.items()}, float(q[2]), SK[q[3]], q[4], q[5], q[6], q[7], float(q[8]), g(9, .55), g(10, .45), g(11, .85), S(L=pose(L), R=pose(R), **st), habits, **fc)
# ---- whole costumes, cut in the wearer's own stuffs
def suit_(s, c, tie='7a2028', vest=None, shirt=W_, shoe='1a1614', bow=False, vee=.26, trouser=None, low=None):
    s.pants(trouser or c, shoe=shoe); s.shirt(shirt); vest and s.bodice(vest, .013, neck=.09, sleeve=0, vee=.2, low=s.waist - .08); s.points(shirt); tie and s.tie(tie, .045, bow); s.jacket(c, vee=vee, btn=mixc(c, '000000', .4), low=low)
def georgian(s, c, vest, breech='d8ccb0', lace=W_, metal=GOLD, face_=None, stock=W_, low=None):
    s.shoes('1a1614', metal, stock); s.trousers(breech, low=s.knee - .06); s.coat(c, face_ or c, metal, vest, low or s.knee + .02, face_ or mixc(c, '000000', .15), c); s.stand(lace, .035); s.tie(lace, .07); [s.cuff(n, 1.8, 1.93, lace, .022, 'cloth') for n in 'LR']
def doublet(s, c, hose='2a2624', ruff=None, trim=None, collar=None, shoe='1a1614', slash=None, sleeve=None, trunk=True):
    s.trousers(hose, d=.006); s.shoes(shoe); trunk and s.t.skirt(s.waist - .03, s.hip - .2, .07, lambda p: (slash or mixc(c, 'ffffff', .1)) if slash and sin(atan2(p.x, -p.y) * 14) > .5 else c, 16, .02, d=.03)
    s.bodice(sleeve or c, .013, neck=.075, sleeve=1.9); s.bodice(lambda p: trim if trim and abs(p.x) < .008 else c, .019, neck=.08, sleeve=.35, low=s.waist - .06, smooth=3); s.belt(s.waist, .018, trim or '2a1c14', .026, 'leather', GOLD)
    if ruff: N = s.neck; s.t.rings([(N.z + .03, [.078] * 72, 0, N.y - .012), (N.z + .034, [.15] * 72, 0, N.y - .012, lambda a: .016 * sin(a * 18)), (N.z + .004, [.152] * 72, 0, N.y - .01, lambda a: .016 * sin(a * 18)), (N.z - .004, [.085] * 72, 0, N.y - .006)], ruff, 'cloth', 'neck', thick=1); [s.cuff(n, 1.84, 1.95, ruff, .02, 'cloth') for n in 'LR']
    if collar: N = s.neck; s.t.rings([(N.z + .02, [.076] * 48, 0, N.y - .01), (N.z + .004, [.12] * 48, 0, N.y - .006), (N.z - .04, [.17] * 48, 0, N.y + .0)], collar, 'cloth', 'chest', thick=1); [s.cuff(n, 1.8, 1.95, collar, .02, 'cloth') for n in 'LR']
def hanfu(s, c, trim, inner=W_, sash_='7a2028', lining=None, over=None, wide=.17):
    s.robe(inner, .075, 1.8, .03, .08, 12, .014, .009, vee=.06); s.robe(c, .085, .9, .07, .13, 14, .02, .016, vee=.1); s.wide(c, lining or trim, wide); s.cross(trim, .045); s.sash(s.waist + .03, .06, sash_); s.tail(.1, s.waist, .35, .05, sash_); s.shoes('1a1614')
    if over: s.robe(over, .1, .0, .16, .16, 14, .022, .03, open=.5, vee=.3)
def kaftan(s, c, under_, sash_, trim=None, sl=1.85, lo=.06):
    s.robe(under_, .078, 1.86, .05, .08, 12, .014, .009, vee=.03); s.sash(s.waist, .07, sash_); s.robe(c, .1, sl, lo, .13, 14, .022, .024, open=.55, vee=.28); s.sandals('6b4428')
    if trim: [s.t.ribbon([(q * .55, s.sh.z - .02), (q * .5, s.bust), (q * .55, s.waist), (q * .62, s.knee)], .03, trim, d=.034, folds=0) for q in (1, -1)]
def kasaya(s, c, inner=None, skin_=True, trim=None): inner and s.bodice(inner, .008, neck=.1, sleeve=.0); s.drape(c, trim or mixc(c, '5a1a08', .25), slope=2.6); s.sandals('6b4428')
def gown_c(s, c, bod=None, sl=1.85, neck=.1, trim=None, waist_=None, full=.22, sleeve=None, puff=None, shawl=None, vee=0.):
    """A fitted bodice over a full skirt."""
    s.t.skirt(s.waist + .0, .02, full, (lambda p: trim if trim and p.z < .1 else c), 20, .026, d=.02); s.bodice(sleeve or bod or c, .01, neck=neck, sleeve=sl, smooth=3, vee=vee); s.bodice(bod or c, .016, neck=neck + .004, sleeve=.12, low=s.waist - .02, smooth=3, vee=vee); waist_ and s.sash(s.waist, .03, waist_, .024); trim and s.hemline(neck + .02, trim, .019)
    if puff: [s.t.sleeve(n, .1, .1, .0, .5, puff, drop=.01, folds=8, amp=.012) for n in 'LR']
    if shawl: s.t.ribbon([(2.9, s.sh.z - .12), (1.7, s.sh.z + .0), (.7, s.sh.z - .06), (0, s.bust - .05), (-.7, s.sh.z - .06), (-1.7, s.sh.z), (-2.9, s.sh.z - .12)], .15, shawl, d=.03, folds=4)

# ---------------------------------------------------------------- landmarks and furniture
def temple_front(g, x, y, z, w, h, col='e8dcc4', n=6, roof='b8603a', steps=3, cella='c8b490', d=None):
    d = d or w * 1.5; [g.box(x, y + i * .3, z - d / 2 + 1, w + (steps - i) * .8, .3, d + (steps - i) * .8, mix(col, '8a7a60', .15), STONE) for i in range(steps)]; y0 = y + steps * .3; [column(g, x - w * .44 + w * .88 * i / (n - 1), y0, z + .6, w * .04, h, col, 12) for i in range(n)]; g.box(x, y0, z - d * .4, w * .74, h, d * .7, cella, STONE); g.box(x, y0 + h, z - d / 2 + 1, w, h * .16, d, col, STONE); g.gable(x, y0 + h * 1.16, z - d / 2 + 1, w * 1.03, w * .2, d, roof, TILE)
def pagoda(g, x, z, w, n=5, col='a03828', roof='3a4a48', y=0.): 
    for i in range(n): k = 1 - i * .13; h = w * .5 * k; g.box(x, y, z, w * .7 * k, h, w * .7 * k, col, WOOD); y += h; g.hip(x, y, z, w * 1.25 * k, w * .26 * k, w * 1.25 * k, roof, TILE); y += w * .13 * k
    g.rod((x, y, z), (x, y + w * .7, z), w * .02, GOLD, METAL)
def church(g, x, z, k=1., col='b8b0a0', roof='4a5058', towers=2, spire=1., y=0.):
    g.box(x, y, z - 7 * k, 6 * k, 9 * k, 14 * k, col, STONE); g.gable(x, y + 9 * k, z - 7 * k, 6.4 * k, 3.4 * k, 14.2 * k, roof, TILE); g.box(x, y, z + .1, 1.6 * k, 3 * k, .3, '3a2a20', WOOD); [g.box(x + .0 + q * 1.9 * k, y + 2.5 * k, z + .05, .7 * k, 4 * k, .3, '3a4a60', PLAIN) for q in (-1, 1)]; g.blob(x, y + 7 * k, z + .1, 1.0 * k, '5a4a70', PLAIN, 1, 12)
    for q in ((-1, 1) if towers == 2 else (0,) if towers else ()): tower(g, x + q * 3.6 * k, z - .8 * k, 2.4 * k, 14 * k, col, y=y); spire and g.lathe(x + q * 3.6 * k, y + 14.4 * k, z - .8 * k, [(1.4 * k, 0), (.7 * k, 4 * k * spire), (.02, 9 * k * spire)], roof, TILE, 8)
def colonnade(s, x0, x1, z, n, h, col='d8ccb4', r=.22, y=0, beam=True, arch=False, cap=None): X = np.linspace(x0, x1, n); [column(s, float(x), y, z, r, h, col, 16, cap=cap) for x in X]; beam and s.box((x0 + x1) / 2, y + h, z, abs(x1 - x0) + r * 4, h * .12, r * 3.2, col, STONE); arch and [voussoirs(s, float((a + b) / 2), y + h, z, abs(b - a) / 2 - r * .4, .22, r * 2, (col, mix(col, '000000', .1)), n=11) for a, b in zip(X, X[1:])]
def piano(s, x, z, yaw=0, col='241812', k=1.):
    with s.push(x, 0, z, yaw, k): s.box(0, .62, 0, 1.5, .26, .7, col, WOOD); s.box(0, .74, .42, 1.3, .03, .2, 'f4efe2', PLASTER); [s.box(-.6 + i * .052, .77, .39, .026, .02, .12, '141210', PLAIN) for i in range(24) if i % 7 not in (2, 6)]; s.loft([(-.1, .75, -.35), (-.14, .75, -.9), (-.3, .75, -1.5)], [(.65, .13), (.55, .13), (.3, .13)], col, WOOD, 14); s.box(-.05, .92, -.8, 1.3, .03, 1.2, mix(col, 'ffffff', .1), WOOD, yaw=.0) ; [s.lathe(a, 0, b, [(.05, 0), (.03, .2), (.06, .6)], col, WOOD, 10) for a, b in ((-.65, .2), (.65, .2), (-.3, -1.2))]; s.box(0, .92, .1, .6, .34, .03, col, WOOD); papers(s, 0, 1.0, .12, 1, 'f4ecd8', .4, .02)
def organ(s, x, z, w=4., h=4.6, col='6a4428', y=0.): s.box(x, y, z, w, 1.4, .8, col, WOOD); [s.rod((x - w * .47 + w * .94 * i / 22, y + 1.4, z + .1), (x - w * .47 + w * .94 * i / 22, y + 1.4 + (h - 1.6) * (.62 + .38 * abs(cos(i / 22 * pi * 3))), z + .1), w * .017, 'c8ccd0', METAL, n=9) for i in range(23)]; [s.box(x + q * w * .5, y, z, .22, h, .8, col, WOOD) for q in (-1, 0, 1)]; s.box(x, y + h, z, w * 1.1, .24, .9, GOLD, METAL)
def stupa(g, x, z, r, col='e8e0d0', y=0., tip=GOLD): g.cyl(x, y, z, r * 1.2, r * .3, mix(col, '8a7a60', .2), STONE, 24); g.dome(x, y + r * .3, z, r, r * .95, col, PLASTER, 26, 9); g.box(x, y + r * 1.2, z, r * .4, r * .25, r * .4, col, PLASTER); g.lathe(x, y + r * 1.45, z, [(r * .2, 0), (r * .1, r * .4), (.01, r * .8)], tip, METAL, 10)
def rocket_(g, x, z, h, col='f0f0ec', acc='a83028', y=0., gantry=True): r = h * .05; g.lathe(x, y, z, [(r * 1.3, 0), (r, h * .1), (r, h * .6), (r * .7, h * .66), (r * .7, h * .84), (r * .3, h * .93), (.02, h)], col, METAL, 18); [g.box(x + q * r * 1.3, y, z, r * .8, h * .1, .1, acc, METAL) for q in (-1, 1)]; [g.lathe(x, y + h * q, z, [(r * 1.02, 0), (r * 1.02, h * .02)], acc, METAL, 18) for q in (.3, .58)]; gantry and ([g.rod((x + 2.4 * r + a, y, z + b), (x + 2.4 * r + a, y + h * .92, z + b), .08, acc, METAL, n=5) for a in (0, r * 1.4) for b in (-r * .7, r * .7)], [g.box(x + 3.1 * r, y + h * .92 * i / 9, z, r * 1.7, .08, r * 1.6, acc, METAL) for i in range(1, 10)], [g.rod((x + 2.4 * r, y + h * .92 * i / 9, z + r * .7), (x + 3.8 * r, y + h * .92 * (i + 1) / 9, z + r * .7), .05, acc, METAL, n=4) for i in range(9)])
def flowerbed(s, x, z, w, d, cols, n=40, h=.35, leaf='4a7a3a'): [(s.rod((a, 0, b), (a, h * k, b), .008, leaf, LEAF, n=4), s.blob(a, h * k, b, .045, cols[i % len(cols)], LEAF, .8, 6), s.blob(a, .08, b, .1, leaf, LEAF, .8, 5)) for i in range(n) for a, b, k in ((x + s.rng.uniform(-w, w) / 2, z + s.rng.uniform(-d, d) / 2, s.rng.uniform(.6, 1.2)),)]
def cave(s, col='6a5a4c', w=8., h=4.2, d=5., mouth=True):
    r = s.rng
    for i in range(15): a = pi * i / 14; s.rock(cos(a) * w * .56, sin(a) * h * .95 - .6, -d * .5 + r.uniform(-.4, .4), 2.3, 1.7, 2.6, mix(col, '2a2018', r.random() * .4), ROCK, 9, .22, rows=5)
    if not mouth: s.rock(0, -.6, -d - 1.2, w * 1.5, h * 1.6, 2., mix(col, '1a1410', .35), ROCK, 14, .16, rows=8)
def fire_(s, x, z, k=1.): [s.rod((x + cos(a) * .3 * k, .04, z + sin(a) * .3 * k), (x, .2 * k, z), .045 * k, '4a3020', WOOD, n=6) for a in ring(6)]; [s.lathe(x + a * k, .1, z + b * k, [(.09 * k, 0), (.12 * k, .12 * k), (.05 * k, .34 * k), (.002, .52 * k)], c, GLOW, 8) for a, b, c in ((0, 0, 'ffc050'), (.12, .05, 'ff8a30'), (-.11, -.03, 'ff9a38'))]; [s.blob(x + cos(a) * .42 * k, .05, z + sin(a) * .42 * k, .09 * k, '6a625a', ROCK, .8, 6) for a in ring(10)]
def cradle(s, x, z, w=1.9, col='6a4a30', sheet='e8e0d0', cover='7a8a9a', yaw=0): 
    with s.push(x, 0, z, yaw): s.box(0, .3, 0, w, .16, .8, col, WOOD); s.box(0, .46, 0, w * .96, .14, .74, sheet, PLASTER); s.box(w * .12, .56, 0, w * .7, .08, .78, cover, PLASTER); s.box(-w * .38, .58, 0, .34, .12, .56, 'fbf8f0', PLASTER); [s.box(q * w / 2, 0, 0, .06, .95 if q < 0 else .6, .82, col, WOOD) for q in (-1, 1)]
def bust(s, x, y, z, k=.5, col='e8e4da'): s.lathe(x, y, z, [(.2 * k, 0), (.12 * k, .1 * k), (.1 * k, .25 * k), (.36 * k, .4 * k), (.3 * k, .55 * k), (.11 * k, .66 * k)], col, PLASTER, 14); s.blob(x, y + .86 * k, z, .17 * k, col, PLASTER, 1.3, 12)
def candles(s, pts): [candle(s, *p) for p in pts]
def girder(g, x0, y0, x1, y1, z, d=1., col='6a7078', n=10): [g.rod((x0, y0 + q, z), (x1, y1 + q, z), .08, col, METAL, n=5) for q in (0, d)]; [g.rod((x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n + d * (i % 2), z), (x0 + (x1 - x0) * (i + 1) / n, y0 + (y1 - y0) * (i + 1) / n + d * ((i + 1) % 2), z), .05, col, METAL, n=4) for i in range(n)]

# ---------------------------------------------------------------- the ledger
def add(key, name, who, wear, work, act, place, light, shot, enter=None, cam=None, top=None, **k):
    """shot: [side, frame, rise, lens, turn, lean, mirror]. enter: [x, z, yaw, seconds, gait]."""
    who['acts'] = acts(*act)
    # The great people are remembered as they were, so they keep more of their years, their build and their features than a ruler painted at court.
    if key.startswith('Gp'): who.update(ideal=True, true=True, age=who['age'] * .82, muscle=min(who['muscle'], .7) * .9)
    CAST[key] = dict(key=key, name=name, who=who, wear=wear, work=work, place=place, light=light, shot=list(shot) + [0, False][len(shot) - 5:] if len(shot) < 7 else list(shot), enter=enter, cam=cam, top=top, **k)
def scene(e):
    d = dict(e['light']); f = e['shot']; seed = sum(map(ord, e['key'])); d.setdefault('floor', [10, 'a08a68', '80694c', 26, 0.]); d.setdefault('fx', ['dust', 60]); d['cam'] = e['cam'] or [[f[2], f[1] + .3, .2, f[3]], [(-1) ** seed * (14 + seed % 17), f[2] + 3 + seed % 4, f[1] * 1.75, .1], 3.4 + (seed % 7) * .2, ('push', 'truck', 'breathe', 'orbit', 'crane')[seed % 5], (.05, .03, .015, 2.5, 1.)[seed % 5]]
    d['enter'] = e['enter'] or [0., 0., (38 if f[4] >= 0 else -38) + f[4], 1.8, 'turn']; d['yaw'] = f[4]; d['top'] = e['top'] or e['who']['height'] + .06; d['lines'] = e.get('lines', []); return {q: v for q, v in d.items() if v is not None}
def build_set(k):
    s, f = Shape('Near', sum(map(ord, k))), Shape('Far', sum(map(ord, k)) + 7); s.push(k=1 / 16); f.push(k=1 / 16); CAST[k]['place'](s, f); L = [q for q in (s, f) if q.f]; bake(L, 5 if CAST[k].get('lite') else 7); p = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../art/stages', k + '.glb'); write(p, L); lean.lean(p); print(k, [q.tris() for q in L], os.path.getsize(p) // 1024, 'KB', flush=True)
def gd(v):
    if v is None: return 'null'
    if isinstance(v, bool): return 'true' if v else 'false'
    if isinstance(v, (int, float)): return repr(round(float(v), 4) if isinstance(v, float) else v)
    if isinstance(v, str): return json.dumps(v, ensure_ascii=False)
    if isinstance(v, dict): return '{' + ', '.join(gd(a) + ': ' + gd(b) for a, b in v.items()) + '}'
    return '[' + ', '.join(gd(q) for q in v) + ']'
def ledger():
    out = ['extends RefCounted', '## Written by tools/cast.py --data. Change the cast there, not here.', 'const SCENES = {']
    for k, e in CAST.items(): out.append(' %s: %s,' % (gd(k), gd(scene(e))))
    out += ['}', 'const SHOTS = {'] + [' %s: %s,' % (gd(k), gd(e['shot'])) for k, e in CAST.items()] + ['}', '## name, group, what you walk in on, sound of the work, sound of the place, and for the great people their account.', 'const CARDS = {']
    for k, e in CAST.items(): out.append(' %s: %s,' % (gd(k), gd({q: e[q] for q in ('name', 'group', 'beat', 'cue', 'air', 'work', 'about', 'place_note', 'known', 'source', 'age', 'costume', 'scene') if q in e and isinstance(e[q], (str, int, list))})))
    out += ['}', '## How each face is set when nobody asks anything of it.', 'const TEMPERS = ' + gd({k: v for k, v in court.MOODS.items()} | {k: {'calm': 'proud'}.get(e.get('mood', 'stern'), e.get('mood', 'stern')) for k, e in CAST.items()})]
    out += ['']; p = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../src/cast_data.gd'); open(p, 'w').write('\n'.join(out)); print('cast_data.gd', len(CAST), 'entries', os.path.getsize(p) // 1024, 'KB')

if __name__ == '__main__':
    import traceback; sys.modules['cast'] = sys.modules['__main__']
    for m in ('cast_minors', 'cast_clans', 'cast_havens', 'cast_people', 'cast_governors', 'cast_space', 'cast_agents'):
        if os.path.exists(os.path.join(os.path.dirname(os.path.abspath(__file__)), m + '.py')): __import__(m)
    flags = [a for a in sys.argv[1:] if a.startswith('--')]; keys = [a for a in sys.argv[1:] if a in CAST] or ([] if '--data' in flags else list(CAST)); [print('UNKNOWN', a) for a in sys.argv[1:] if a not in CAST and not a.startswith('--')]
    if '--list' in flags: print('\n'.join(CAST)); keys = []
    for k in keys:
        for flag, job_ in (('--figures', figure), ('--sets', build_set)):
            if flags and flag not in flags: continue
            try: job_(k)
            except Exception as x: q = [f for f in traceback.extract_tb(x.__traceback__) if 'cast_' in f.filename]; print('FAILED', k, flag, repr(x)[:160], q and (q[-1].lineno, q[-1].colno, (q[-1].line or '')[q[-1].colno - 0 - (len(q[-1]._original_line) - len(q[-1]._original_line.lstrip())) if hasattr(q[-1], '_original_line') else 0:][:90]), 'FULL' in os.environ and traceback.print_exc() or '')
    if '--data' in flags or not flags: ledger()
