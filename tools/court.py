"""Rigged, animated court figures for the leader audience screen.

Each leader is a stylized caricature: metaball bodies (smooth, merged forms) on a shared
skeleton, with eyes, brows and mouth on their own bones for blinks, speech and expressions.
Skin weights come from the same metaball fields that shape the body, so joints blend the
way the forms merge. Every leader gets five actions in a personal style:
Idle (loop), Talk (loop), Greet, Angry and Pleased.

Run: python3.11 tools/court.py [Key ...]   (writes art/court/<Key>.glb)
"""
import bpy, os, sys, math, random
from mathutils import Vector, Quaternion, Euler, Matrix
from math import sin, cos, pi

OUT = os.path.abspath('art/court')
FPS = 30
K = .574  # metaball surface radius per unit radius (stiffness 2, threshold .6)

def hexc(h, f=1.):
    return tuple(min(1., int(h[i:i+2], 16) / 255 * f) for i in (0, 2, 4)) + (1.,)

# ---------------------------------------------------------------- leader sheets
# sex: proportions. build: bulk. tempo: animation speed. idle: signature idle stance.
LEADERS = {
 'Cleopatra': dict(sex='f', skin='b9805a', hair='1c1418', robe='f2ead8', robe2='2f8f8a', trim='e0b040',
    style='nemes', prop='flail', idle='poised', tempo=.8, eyes='2a1a12', liner=True),
 'Alexander': dict(sex='m', skin='e2b48c', hair='b07a3a', robe='c99a52', robe2='b8322e', trim='e8c060',
    style='curls', prop='sword', idle='restless', tempo=1.25, eyes='3a5a7a', legs='e2b48c',
    bands=[(.6, .99, 'efe6d2')]),
 'Mansa': dict(sex='m', skin='6e4128', hair='1a1210', robe='f4efe4', robe2='2e4a8e', trim='e8b830',
    style='crown', prop='scepter', idle='generous', tempo=.75, eyes='2a1a10', beard='short'),
 'Tomyris': dict(sex='f', skin='e0b08a', hair='5a3420', robe='8a5a34', robe2='b84a3a', trim='d8a840',
    style='braids', prop='axe', idle='crossed', tempo=1.0, eyes='3a4a2a', legs='6a3e2a'),
 'Pachacuti': dict(sex='m', skin='a8693f', hair='15100e', robe='c9a227', robe2='b23a2a', trim='e8c050',
    style='llauto', prop='staff', idle='stately', tempo=.7, eyes='2a1a12'),
 'WuZetian': dict(sex='f', skin='edc39a', hair='120e12', robe='b8282e', robe2='e8b84a', trim='f0d070',
    style='phoenix', prop='', idle='sleeves', tempo=.65, eyes='1e140e'),
 'Kamehameha': dict(sex='m', skin='8a5233', hair='14100e', robe='e8c030', robe2='c8302a', trim='f0d060',
    style='mahiole', prop='spear', idle='mighty', tempo=.8, eyes='22160e', bare=True, legs='8a5233'),
 'Harald': dict(sex='m', skin='e8bc98', hair='d09a48', robe='7c8590', robe2='2c5a8c', trim='c8a050',
    style='helm', prop='axe', idle='boisterous', tempo=1.15, eyes='4a6a8a', beard='full', legs='5a4a3a',
    belt='5a3a24'),
 'Cyrus': dict(sex='m', skin='c8956a', hair='1a1410', robe='5e3a86', robe2='e8c050', trim='f0d070',
    style='crown', prop='scepter', idle='generous', tempo=.8, eyes='2a1a12', beard='full', legs='3e2a5a'),
 'Himiko': dict(sex='f', skin='efcaa2', hair='0e0a0c', robe='f2efe6', robe2='b8282e', trim='d8b050',
    style='braids', prop='staff', idle='poised', tempo=.7, eyes='1e140e', liner=True),
 'Moctezuma': dict(sex='m', skin='9a5f3a', hair='120e0c', robe='2e8a6a', robe2='c8302a', trim='e8c040',
    style='mahiole', prop='spear', idle='mighty', tempo=.85, eyes='22160e', bare=True, legs='9a5f3a',
    bands=[(.62, .8, 'e8c040')]),
 'Amanirenas': dict(sex='f', skin='7a4a2c', hair='120c0a', robe='e8dcc0', robe2='b8862e', trim='e8c040',
    style='crown', prop='sword', idle='crossed', tempo=1.0, eyes='1a100a', legs='7a4a2c'),
 'Warden': dict(sex='m', skin='c49270', hair='5a5048', robe='5d6370', robe2='3f4450', trim='a89060',
    style='hood', prop='staff', idle='stately', tempo=.7, eyes='2a2a2a', beard='short'),
 'Envoy': dict(sex='f', skin='d8a47c', hair='3a2418', robe='3f7a6a', robe2='e6dcc4', trim='d8b050',
    style='hat', prop='scroll', idle='poised', tempo=.95, eyes='2a1a12'),
}

class Fig:
    def __init__(s, key, L):
        s.key = key; s.L = L
        m = L['sex'] == 'm'
        s.m = m
        # Bold caricature proportions: broad wedge and strong jaw, or long elegant line.
        s.zh = .95 if m else .93       # hips
        s.zc = 1.30 if m else 1.25     # chest
        s.zs = 1.47 if m else 1.40     # shoulders
        s.zn = 1.53 if m else 1.47     # neck base
        s.zhc = 1.71 if m else 1.645   # head center
        s.sw = .33 if m else .19       # shoulder half width
        s.hr = (.152, .158, .175) if m else (.136, .142, .162)
        s.fs = s.hr[0] / .125   # face feature scale
        s.fams = {}   # name -> dict(elements, color, colorfn)
        s.rigid = []  # (verts, faces, colors, bone)
        s.bones = {}

    # ------------------------------------------------------------ geometry helpers
    def fam(s, name, color, colorfn=None):
        if name not in s.fams: s.fams[name] = dict(el=[], color=color, fn=colorfn)
        return s.fams[name]

    def ball(s, f, co, R, bone, size=None, rot=None, kind='ELLIPSOID'):
        """R: visible radius. size: per-axis multipliers (ellipsoid)."""
        s.fams[f]['el'].append(dict(t=kind, co=Vector(co), r=R / K, size=Vector(size or (1, 1, 1)),
            rot=rot or Quaternion(), bone=bone))

    def cap(s, f, a, b, R, bone):
        a = Vector(a); b = Vector(b); d = b - a
        q = Vector((1, 0, 0)).rotation_difference(d.normalized())
        s.fams[f]['el'].append(dict(t='CAPSULE', co=(a + b) / 2, r=R / K, size=Vector((d.length / 2, 1, 1)),
            rot=q, bone=bone))

    def chain(s, f, pts, R0, R1, bones):
        for i in range(len(pts) - 1):
            r = R0 + (R1 - R0) * i / max(1, len(pts) - 2)
            s.cap(f, pts[i], pts[i+1], r, bones[min(i, len(bones)-1)])

    def mesh_ellipsoid(s, c, rx, ry, rz, color, bone, n=10, m=6, rot=None):
        V = []; F = []
        for j in range(m + 1):
            ph = -pi/2 + pi * j / m
            for i in range(n):
                th = 2*pi*i/n
                v = Vector((cos(ph)*cos(th)*rx, cos(ph)*sin(th)*ry, sin(ph)*rz))
                if rot: v = rot @ v
                V.append(Vector(c) + v)
        for j in range(m):
            for i in range(n):
                a = j*n + i; b = j*n + (i+1) % n
                F.append([a, b, b+n, a+n])
        s.rigid.append((V, F, [color]*len(F), bone))

    def mesh_tube(s, a, b, r0, r1, color, bone, n=8):
        a = Vector(a); b = Vector(b); d = b - a
        q = Vector((0, 0, 1)).rotation_difference(d.normalized())
        V = []; F = []
        for k, (z, r) in enumerate([(0, r0), (d.length, r1)]):
            for i in range(n):
                th = 2*pi*i/n
                V.append(a + q @ Vector((cos(th)*r, sin(th)*r, z)))
        for i in range(n):
            F.append([i, (i+1) % n, n + (i+1) % n, n + i])
        F.append(list(reversed(range(n)))); F.append(list(range(n, 2*n)))
        s.rigid.append((V, F, [color]*len(F), bone))

    def mesh_box(s, c, sx, sy, sz, color, bone, rot=None):
        V = []
        for z in (-1, 1):
            for y in (-1, 1):
                for x in (-1, 1):
                    v = Vector((x*sx, y*sy, z*sz))
                    V.append(Vector(c) + (rot @ v if rot else v))
        F = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
        s.rigid.append((V, F, [color]*6, bone))

    # ------------------------------------------------------------ face surface
    def head_front(s, x, dz, out=0.):
        rx, ry, rz = s.hr
        k = max(0., 1 - (x/rx)**2 - (dz/rz)**2)
        return Vector((x, -ry*math.sqrt(k) - out, s.zhc + dz))

    # ------------------------------------------------------------ skeleton layout
    def layout(s):
        m = s.m; sw = s.sw; zs = s.zs
        B = s.bones
        def bone(n, h, t, p=None): B[n] = (Vector(h), Vector(t), p)
        bone('root', (0, 0, 0), (0, 0, .2))
        bone('hips', (0, 0, s.zh), (0, 0, s.zh + .14), 'root')
        bone('spine', (0, 0, s.zh + .14), (0, 0, s.zc), 'hips')
        bone('chest', (0, 0, s.zc), (0, 0, s.zn), 'spine')
        bone('neck', (0, 0, s.zn), (0, 0, s.zhc - .07), 'chest')
        bone('head', (0, 0, s.zhc - .09), (0, 0, s.zhc + .2), 'neck')
        ua = .29 if m else .27; fa = .27 if m else .25
        for side, n in ((1, 'L'), (-1, 'R')):
            sh = Vector((side*sw, .01, zs))
            el = sh + Vector((side*.07, .03, -ua))
            wr = el + Vector((side*.035, -.04, -fa))
            tip = wr + Vector((side*.01, -.015, -.1 if m else -.085))
            bone('clav.'+n, (side*.04, 0, zs-.02), sh, 'chest')
            bone('upperarm.'+n, sh, el, 'clav.'+n)
            bone('forearm.'+n, el, wr, 'upperarm.'+n)
            bone('hand.'+n, wr, tip, 'forearm.'+n)
            bone('thigh.'+n, (side*.1, 0, s.zh-.04), (side*.11, -.01, .5), 'hips')
            bone('shin.'+n, (side*.11, -.01, .5), (side*.115, .01, .07), 'thigh.'+n)
        # Face bones point forward (-Y).
        for side, n in ((1, 'L'), (-1, 'R')):
            e = s.eye_pos(side)
            bone('eye.'+n, e, e + Vector((0, -.04, 0)), 'head')
            b = s.head_front(side*.047*s.fs, .055*s.fs, .004)
            bone('brow.'+n, b, b + Vector((0, -.04, 0)), 'head')
        mo = s.head_front(0, -.075*s.fs, .0)
        bone('jaw', mo, mo + Vector((0, -.04, 0)), 'head')

    def eye_pos(s, side):
        return s.head_front(side*.048*s.fs, .016*s.fs, -.006)

    # ------------------------------------------------------------ the body
    def build(s):
        L = s.L; m = s.m; sw = s.sw; B = s.bones
        skin = L['skin']; robe = L['robe']; robe2 = L['robe2']; trim = L['trim']; hair = L['hair']
        s.fam('skin', skin); s.fam('hair', hair); s.fam('gold', trim)
        hem = .14
        bands = L.get('bands', [])
        def robefn(co):
            for lo, hi, c in bands:
                if lo <= co.z < hi: return c
            if co.z < hem + .05 and not L.get('legs'): return trim
            return robe
        s.fam('robe', robe, robefn); s.fam('robe2', robe2)
        bare = L.get('bare')
        # Head: cranium, cheek and jaw. Men get a square, heavy jaw; women a small chin.
        rx, ry, rz = s.hr
        s.ball('skin', (0, 0, s.zhc), 1., 'head', (rx, ry, rz))
        if m:
            s.ball('skin', (0, -.02, s.zhc - .09), 1., 'head', (.14, .095, .085))
            s.ball('skin', (0, -.088, s.zhc - .135), 1., 'head', (.075, .05, .045))
        else:
            s.ball('skin', (0, -.02, s.zhc - .085), 1., 'head', (.105, .09, .08))
            s.ball('skin', (0, -.082, s.zhc - .122), 1., 'head', (.035, .03, .03))
        s.ball('skin', s.head_front(0, -.018*s.fs, -.012), 1., 'head', (.016, .02, .028) if not m else (.022, .026, .036))
        for side in (1, -1):
            s.ball('skin', (side*(rx + .004), .01, s.zhc - .01), 1., 'head', (.02, .035, .045))
        # Neck: thick column or long slender stem.
        s.cap('skin', (0, .005, s.zn - .04), (0, 0, s.zhc - .1), .085 if m else .056, 'neck')
        # Torso: a wedge for men (broad chest, narrow waist), long line for women.
        tor = 'skin' if bare else 'robe'
        if m:
            s.ball(tor, (0, 0, s.zc + .03), 1., 'chest', (sw*.95, .17, .2))
            for side in (1, -1):
                s.ball(tor, (side*(sw - .03), .01, s.zs - .03), 1., 'chest', (.11, .12, .1))
            s.ball(tor, (0, .005, s.zh + .16), 1., 'spine', (.15, .12, .15))
        else:
            s.ball(tor, (0, 0, s.zc + .02), 1., 'chest', (.15, .105, .15))
            for side in (1, -1):
                s.ball(tor, (side*(sw - .02), .01, s.zs - .03), 1., 'chest', (.065, .07, .06))
            s.ball(tor, (0, .005, s.zh + .17), 1., 'spine', (.118, .095, .14))
        # Waist and long robe falling to the floor, flared.
        s.ball('robe', (0, .01, s.zh), 1., 'hips', (.18 if m else .15, .14 if m else .12, .12))
        belt = L.get('belt', L['trim'])
        s.fam('belt', belt)
        s.ball('belt', (0, .005, s.zh + .07), 1., 'hips', (.17 if m else .135, .135 if m else .115, .03))
        if L.get('legs'):
            s.ball('robe', (0, .02, s.zh - .2), 1., 'hips', (.22, .18, .16))
            s.fam('legs', L['legs'])
            for side, n in ((1, 'L'), (-1, 'R')):
                s.cap('legs', (side*.1, 0, s.zh - .12), (side*.11, -.01, .5), .075, 'thigh.'+n)
                s.cap('legs', (side*.11, -.01, .5), (side*.115, .01, .1), .058, 'shin.'+n)
                s.ball('robe2', (side*.115, -.04, .07), 1., 'shin.'+n, (.065, .12, .07))
        else:
            s.ball('robe', (0, .02, .58), 1., 'hips', (.2 if m else .175, .17 if m else .15, .32))
            s.ball('robe', (0, .02, .13), 1., 'hips', (.29 if m else .26, .25 if m else .22, .12))
        # Arms: thick, strong limbs or slim ones; sleeves in robe.
        for side, n in ((1, 'L'), (-1, 'R')):
            sh, el, _ = B['upperarm.'+n]; _, wr, _ = B['forearm.'+n]; _, tip, _ = B['hand.'+n]
            sleeve = 'skin' if bare else 'robe'
            s.cap(sleeve, sh, el, .088 if m else .046, 'upperarm.'+n)
            if L['idle'] == 'sleeves':
                s.cap('robe', el, wr + Vector((0, 0, -.02)), .058, 'forearm.'+n)
                s.ball('robe', wr + Vector((0, 0, -.04)), 1., 'forearm.'+n, (.072, .068, .085))
            else:
                s.cap('skin' if (bare or m) else 'robe', el, wr, .072 if m else .038, 'forearm.'+n)
            # Big hands for men; slender for women.
            hs = 1.35 if m else 1.
            c = wr.lerp(tip, .45)
            s.ball('skin', c, 1., 'hand.'+n, (.032*hs, .022*hs, .045*hs))
            s.cap('skin', c + Vector((side*-.012, -.02, -.01)), c + Vector((side*-.01, -.035, -.045)), .011*hs, 'hand.'+n)
            if m and not bare:
                s.ball('robe2', el.lerp(wr, .55), 1., 'forearm.'+n, (.075, .075, .07))
        if not L.get('legs'):
            for side in (1, -1):
                s.ball('robe2', (side*.09, -.1, .04), 1., 'hips', (.055, .1, .04))
        s.costume()

    # ------------------------------------------------------------ faces
    def surf(s, x, dz, sink=0.):
        if s.bvh:
            hit = s.bvh.ray_cast(Vector((x, -1., s.zhc + dz)), Vector((0, 1, 0)))
            if hit[0] is not None and hit[0].y < .02: return hit[0] + Vector((0, sink, 0))
        return s.head_front(x, dz, -sink)

    def face(s):
        L = s.L; m = s.m; fs = s.fs
        for side, n in ((1, 'L'), (-1, 'R')):
            e = s.surf(side*.048*fs, .016*fs, .006)
            s.bones['eye.'+n] = (e, e + Vector((0, -.04, 0)), 'head')
            b = s.surf(side*.047*fs, .058*fs, -.002)
            s.bones['brow.'+n] = (b, b + Vector((0, -.04, 0)), 'head')
        mo = s.surf(0, -.078*fs, .0)
        s.bones['jaw'] = (mo, mo + Vector((0, -.04, 0)), 'head')
        ec = hexc(L['eyes']); white = hexc('f6efe6'); dark = hexc('2a1a1c'); hair = hexc(L['hair'], .9)
        lip = hexc('8a3a38' if m else 'a8404a')
        big = (1.25 if m else 1.55) * s.fs
        for side, n in ((1, 'L'), (-1, 'R')):
            e = s.bones['eye.'+n][0]
            s.mesh_ellipsoid(e, .021*big, .01, .016*big, white, 'eye.'+n, 10, 5)
            s.mesh_ellipsoid(e + Vector((0, -.008, 0)), .011*big, .005, .012*big, ec, 'eye.'+n, 8, 4)
            s.mesh_ellipsoid(e + Vector((0, -.012, 0)), .005*big, .003, .006*big, hexc('0c0a0a'), 'eye.'+n, 6, 3)
            s.mesh_ellipsoid(e + Vector((-side*.004, -.0145, .005)), .0025, .002, .0025, white, 'eye.'+n, 5, 3)
            if L.get('liner') or not m:
                s.mesh_ellipsoid(e + Vector((side*.004, -.006, .012*big)), .025*big, .006, .004, dark, 'eye.'+n, 8, 3)
                if L.get('liner'):
                    s.mesh_tube(e + Vector((side*.02, -.004, .004)), e + Vector((side*.04, .006, .012)), .003, .001, dark, 'head', 5)
            # Brows: heavy, low and straight for men; thin arches for women.
            b = s.bones['brow.'+n][0]
            if m:
                s.mesh_ellipsoid(b, .036, .01, .011, hair, 'brow.'+n, 8, 4, Quaternion((0, 1, 0), side*.12))
            else:
                s.mesh_ellipsoid(b + Vector((0, 0, .008)), .032, .006, .0055, hair, 'brow.'+n, 8, 4, Quaternion((0, 1, 0), -side*.2))
        mo = s.bones['jaw'][0] + Vector((0, -.002, 0))
        f = s.fs
        s.mesh_ellipsoid(mo, (.03 if m else .024)*f, .008, (.008 if m else .011)*f, lip, 'jaw', 10, 4)
        s.mesh_ellipsoid(mo + Vector((0, -.004, 0)), (.022 if m else .017)*f, .004, .003*f, hexc('3a1418'), 'jaw', 8, 3)

    # ------------------------------------------------------------ costumes
    def costume(s):
        L = s.L; m = s.m; st = L['style']; zt = s.zhc; rx, ry, rz = s.hr; B = s.bones
        g = 'gold'
        if st == 'nemes':
            # Straight black wig with blunt fringe, gold circlet and a coiled serpent.
            s.ball('hair', (0, .025, zt + .015), 1., 'head', (rx + .03, ry + .02, rz + .015))
            for side in (1, -1):
                s.ball('hair', (side*(rx + .01), .03, zt - .11), 1., 'head', (.045, .075, .14))
            s.ball('hair', (0, .07, zt - .1), 1., 'head', (.12, .05, .15))
            s.cap(g, (-rx - .02, -.02, zt + .07), (rx + .02, -.02, zt + .07), .012, 'head')
            s.ball(g, (0, -ry - .03, zt + .1), 1., 'head', (.012, .012, .03))
            s.ball(g, (0, -ry - .04, zt + .135), 1., 'head', (.018, .012, .016))
            s.ball(g, (0, -.02, s.zn - .03), 1., 'chest', (.15, .1, .05))   # broad collar
            s.ball('robe2', (0, -.015, s.zn - .06), 1., 'chest', (.17, .11, .04))
            s.ball(g, (0, .0, s.zh + .02), 1., 'hips', (.17, .14, .025))
        elif st == 'curls':
            for i in range(24):
                a = 2*pi*i/9; ring = i // 9
                r = (rx + .01) * (1 - .3*ring)
                s.ball('hair', (cos(a)*r, sin(a)*r*1.05 + .02, zt + .09 + ring*.045), .042, 'head')
            for side in (1, -1):
                s.ball('hair', (side*(rx + .005), .02, zt + .02), 1., 'head', (.03, .07, .06))
            s.cap(g, (-rx - .02, -.01, zt + .075), (rx + .02, -.01, zt + .075), .01, 'head')
            # Bronze cuirass, red cloak and pteruges.
            s.ball('robe2', (0, .14, s.zc - .1), 1., 'chest', (s.sw*.9, .06, .38))
            for side in (1, -1):
                s.ball('robe2', (side*(s.sw - .02), .03, s.zs + .01), 1., 'chest', (.09, .1, .06))
            for i in range(7):
                x = -.15 + .05*i
                s.ball(g, (x, -.11 if abs(x) < .1 else -.05, s.zh - .04), 1., 'hips', (.022, .02, .07))
        elif st == 'crown':
            s.ball('hair', (0, .02, zt + .03), 1., 'head', (rx + .01, ry + .01, rz - .02))
            s.ball(g, (0, .0, zt + .12), 1., 'head', (rx + .025, ry + .02, .05))
            for i in range(8):
                a = 2*pi*i/8
                s.ball(g, (cos(a)*(rx + .02), sin(a)*(ry + .015), zt + .175), 1., 'head', (.016, .016, .03))
            s.ball('robe2', (0, .03, zt + .16), 1., 'head', (rx - .01, ry - .01, .04))
            # Indigo overrobe with gold-edged opening.
            s.ball('robe2', (0, .04, .78), 1., 'chest', (.24, .18, .5))
            s.cap(g, (0, -.2, s.zh - .3), (0, -.17, s.zc + .1), .015, 'chest')
            for side in (1, -1):
                s.ball(g, (side*(s.sw + .07), -.0, s.zs - .45), 1., 'forearm.'+('L' if side > 0 else 'R'), (.05, .05, .03))
        elif st == 'braids':
            s.ball('hair', (0, .03, zt + .02), 1., 'head', (rx + .015, ry + .02, rz))
            for side, n in ((1, 'L'), (-1, 'R')):
                pts = [Vector((side*(rx - .01), .02, zt - .05)), Vector((side*(rx - .0), -.02, zt - .17)),
                       Vector((side*.1, -.07, s.zc + .02)), Vector((side*.09, -.1, s.zc - .12))]
                s.chain('hair', pts, .028, .02, ['head', 'neck', 'chest'])
                s.ball(g, pts[-1] + Vector((0, 0, -.02)), 1., 'chest', (.018, .018, .02))
            # Tall pointed felt cap with gold plaques, wrap-coat with fur trim.
            s.ball('robe2', (0, .02, zt + .1), 1., 'head', (rx + .02, ry + .02, .07))
            s.cap('robe2', (0, .03, zt + .12), (0, .08, zt + .32), .045, 'head')
            for i in range(5):
                a = -1 + .5*i
                s.ball(g, (sin(a)*(rx + .03), -cos(a)*(ry + .02), zt + .12), .016, 'head')
            s.cap('hair', (-.13, -.12, s.zc + .14), (.1, -.12, s.zh - .1), .035, 'chest')
            s.ball(g, (0, -.13, s.zh + .01), 1., 'hips', (.14, .06, .02))
        elif st == 'llauto':
            s.ball('hair', (0, .025, zt + .02), 1., 'head', (rx + .012, ry + .015, rz - .005))
            s.ball('hair', (0, .06, zt - .05), 1., 'head', (rx, .06, .08))
            s.cap('robe2', (-rx - .015, 0, zt + .05), (rx + .015, 0, zt + .05), .022, 'head')
            for i in range(5):  # red fringe over the brow
                s.cap('robe2', (-.04 + .02*i, -ry - .015, zt + .04), (-.04 + .02*i, -ry - .02, zt - .0), .007, 'head')
            for i in range(3):  # upright plumes
                s.cap(g, (-.025 + .025*i, -ry + .01, zt + .08), (-.04 + .04*i, -ry - .01, zt + .22), .012, 'head')
            for side in (1, -1):  # gold ear spools
                s.ball(g, (side*(rx + .02), .01, zt - .015), 1., 'head', (.01, .03, .03))
            # Tocapu tunic: gold field with red checkers.
            def tunic(co, base=L['robe'], alt=L['robe2'], tr=L['trim']):
                if co.z < .19: return tr
                if .7 < co.z < 1.05 and co.y < 0:
                    return alt if (int((co.x + 1) * 18) + int(co.z * 18)) % 2 else base
                return base
            s.fams['robe']['fn'] = tunic
            s.ball('robe2', (0, .12, s.zc - .2), 1., 'chest', (s.sw, .05, .45))  # cape
        elif st == 'phoenix':
            s.ball('hair', (0, .025, zt + .03), 1., 'head', (rx + .012, ry + .02, rz))
            s.ball('hair', (0, .04, zt + .17), 1., 'head', (.07, .06, .06))
            for side in (1, -1):
                s.ball('hair', (side*.085, .02, zt + .14), 1., 'head', (.05, .045, .05))
            s.ball(g, (0, -.02, zt + .2), 1., 'head', (.035, .02, .045))
            for side in (1, -1):
                s.cap(g, (side*.05, -.0, zt + .2), (side*.17, .02, zt + .26), .008, 'head')
                s.ball(g, (side*.175, .02, zt + .265), .015, 'head')
                s.cap(g, (side*.07, -.03, zt + .15), (side*.11, -.06, zt + .06), .005, 'head')
                s.ball('robe2', (side*.11, -.06, zt + .05), .012, 'head')
            # Gold collar band and wide sash.
            s.ball('robe2', (0, -.02, s.zn - .05), 1., 'chest', (.12, .09, .035))
            s.ball('robe2', (0, -.0, s.zh + .06), 1., 'hips', (.17, .14, .05))
            s.cap('robe2', (0, -.16, s.zh + .04), (0, -.21, .55), .03, 'hips')
        elif st == 'mahiole':
            s.ball('robe', (0, .02, zt + .075), 1., 'head', (rx + .02, ry + .02, rz - .045))
            s.cap('robe2', (0, -ry - .01, zt + .12), (0, ry + .05, zt + .09), .035, 'head')
            s.ball('robe2', (0, .0, zt + .17), 1., 'head', (.03, .15, .05))
            # Feather cloak: yellow with a red border, over bare shoulders.
            def cloak(co, base=L['robe'], alt=L['robe2']):
                return alt if co.z < .7 or abs(co.x) > .33 else base
            s.fam('cloak', L['robe'], cloak)
            s.ball('cloak', (0, .16, s.zc - .22), 1., 'chest', (s.sw + .02, .05, .48))
            for side in (1, -1):
                s.ball('cloak', (side*(s.sw - .02), .06, s.zs + .02), 1., 'chest', (.12, .12, .07))
            s.ball('robe2', (0, .0, s.zh - .05), 1., 'hips', (.22, .17, .1))  # malo wrap
            s.ball(g, (0, -.13, s.zn - .06), 1., 'chest', (.03, .02, .045))  # lei niho palaoa
            s.cap('hair', (-.06, -.11, s.zn - .02), (.06, -.11, s.zn - .02), .006, 'chest')
        elif st == 'helm':
            s.ball('hair', (0, .04, zt - .02), 1., 'head', (rx + .02, ry + .03, rz))
            s.ball('hair', (0, .09, zt - .2), 1., 'head', (.13, .05, .14))
            # Conical iron helm with nasal guard; no horns.
            s.ball('robe', (0, .01, zt + .06), 1., 'head', (rx + .02, ry + .02, .1))
            s.cap('robe', (0, .01, zt + .1), (0, .01, zt + .2), .04, 'head')
            s.cap('robe', (0, -ry - .03, zt + .08), (0, -ry - .035, zt + .0), .009, 'head')
            s.ball('robe2', (0, .14, s.zc - .2), 1., 'chest', (s.sw + .02, .06, .5))  # cloak
            for side in (1, -1):
                s.ball(g, (side*.15, -.15, s.zs - .03), .03, 'chest')  # brooches
            s.ball('robe2', (0, -.0, s.zh + .03), 1., 'hips', (.22, .17, .04))  # belt
            s.ball(g, (0, -.17, s.zh + .03), 1., 'hips', (.035, .015, .028))
        elif st == 'hood':
            s.ball('robe2', (0, .03, zt + .02), 1., 'head', (rx + .04, ry + .04, rz + .03))
            s.ball('robe2', (0, .06, s.zn - .02), 1., 'chest', (.2, .14, .08))
            s.ball('robe2', (0, .12, .8), 1., 'chest', (.3, .08, .6))
        elif st == 'hat':
            s.ball('hair', (0, .04, zt - .02), 1., 'head', (rx + .015, ry + .02, rz))
            s.ball('hair', (0, .09, zt - .14), 1., 'head', (.07, .05, .07))
            s.ball('robe2', (0, .02, zt + .12), 1., 'head', (.25, .25, .02))
            s.ball('robe2', (0, .02, zt + .16), 1., 'head', (.12, .12, .06))
            s.ball('robe', (0, .02, zt + .145), 1., 'head', (.125, .125, .015))
            s.ball('robe2', (0, -.0, s.zh + .04), 1., 'hips', (.18, .14, .04))
        # Beards: thick block for full, trimmed jawline for short.
        if L.get('beard') == 'full':
            s.ball('hair', (0, -.07, zt - .14), 1., 'head', (.12, .07, .11))
            s.ball('hair', (0, -.1, zt - .23), 1., 'head', (.08, .05, .08))
            s.cap('hair', (-.04, -ry - .005, zt - .05), (.04, -ry - .005, zt - .05), .014, 'head')
        elif L.get('beard') == 'short':
            s.ball('hair', (0, -.06, zt - .115), 1., 'head', (.11, .065, .055))
        s.props()

    def props(s):
        L = s.L; p = L['prop']; B = s.bones
        wood = hexc('6e4a2c'); metal = hexc('b8bcc4'); gold = hexc(L['trim']); red = hexc(L['robe2'])
        _, wr, _ = B['forearm.R']; _, tip, _ = B['hand.R']
        c = wr.lerp(tip, .45)
        if p in ('staff', 'scepter', 'spear'):
            top = 2.05 if p != 'scepter' else c.z + .35
            bot = .03 if p != 'scepter' else c.z - .12
            s.mesh_tube((c.x, c.y - .02, bot), (c.x, c.y - .02, top), .016 if p != 'scepter' else .013,
                .014, wood if p != 'scepter' else gold, 'hand.R')
            if p == 'staff':
                s.mesh_ellipsoid((c.x, c.y - .02, top + .03), .04, .04, .05, gold, 'hand.R', 8, 5)
            elif p == 'scepter':
                s.mesh_ellipsoid((c.x, c.y - .02, top + .03), .045, .045, .045, gold, 'hand.R', 8, 5)
            else:
                s.mesh_tube((c.x, c.y - .02, top), (c.x, c.y - .02, top + .2), .03, .002, metal, 'hand.R', 6)
        elif p == 'sword':
            _, wl, _ = B['forearm.L']
            hip = Vector((-.2, -.1, s.zh - .02))
            s.mesh_tube(hip, hip + Vector((-.05, .04, -.62)), .025, .02, hexc('5a3a24'), 'hips', 6)
            s.mesh_tube(hip, hip + Vector((.01, -.005, .14)), .012, .012, gold, 'hips', 6)
        elif p == 'axe':
            s.mesh_tube((c.x, c.y - .02, c.z - .55), (c.x, c.y - .02, c.z + .35), .016, .014, wood, 'hand.R')
            s.mesh_box((c.x - .07, c.y - .02, c.z + .3), .07, .012, .08, metal, 'hand.R')
        elif p == 'flail':
            s.mesh_tube((c.x, c.y - .03, c.z - .06), (c.x + .05, c.y - .2, c.z + .3), .01, .01, gold, 'hand.R', 6)
            for i in range(3):
                s.mesh_tube((c.x + .05, c.y - .2, c.z + .3), (c.x + .1 + .03*i, c.y - .22, c.z + .1), .008, .008,
                    red if i % 2 else gold, 'hand.R', 5)
        elif p == 'scroll':
            s.mesh_tube((c.x - .12, c.y - .05, c.z), (c.x + .12, c.y - .05, c.z), .03, .03, hexc('efe2c2'), 'hand.R', 8)

    # ------------------------------------------------------------ assembly
    def assemble(s):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        col = bpy.context.collection
        s.bvh = None
        V = []; Fc = []; Cl = []; W = []
        from mathutils.bvhtree import BVHTree
        dg = bpy.context.evaluated_depsgraph_get()
        for name, f in s.fams.items():
            if not f['el']: continue
            mb = bpy.data.metaballs.new(name)
            mb.resolution = .016
            mb.threshold = .6
            o = bpy.data.objects.new(name, mb)
            col.objects.link(o)
            for e in f['el']:
                me = mb.elements.new()
                me.type = e['t']; me.co = e['co']; me.radius = e['r']
                me.size_x, me.size_y, me.size_z = e['size']
                me.rotation = e['rot']
            dg.update()
            mesh = bpy.data.meshes.new_from_object(o.evaluated_get(dg))
            # Lighter mesh: decimate the metaball surface.
            mo = bpy.data.objects.new(name + 'M', mesh); col.objects.link(mo)
            dec = mo.modifiers.new('d', 'DECIMATE'); dec.ratio = .25
            dg.update()
            mesh2 = bpy.data.meshes.new_from_object(mo.evaluated_get(dg))
            base = len(V)
            for v in mesh2.vertices:
                V.append(v.co.copy())
                W.append(s.weights(v.co, f['el']))
            for poly in mesh2.polygons:
                Fc.append([base + i for i in poly.vertices])
                cen = sum((mesh2.vertices[i].co for i in poly.vertices), Vector()) / len(poly.vertices)
                h = f['fn'](cen) if f['fn'] else f['color']
                Cl.append(hexc(h, random.uniform(.985, 1.015)))
            if name == 'skin':
                s.bvh = BVHTree.FromPolygons([v.co.copy() for v in mesh2.vertices], [list(p.vertices) for p in mesh2.polygons])
            bpy.data.objects.remove(o); bpy.data.objects.remove(mo)
        s.face()
        arm_d = bpy.data.armatures.new(s.key + 'Rig')
        arm = bpy.data.objects.new(s.key, arm_d)
        col.objects.link(arm)
        bpy.context.view_layer.objects.active = arm
        arm.select_set(True)
        bpy.ops.object.mode_set(mode='EDIT')
        eb = {}
        for n, (h, t, p) in s.bones.items():
            b = arm_d.edit_bones.new(n); b.head = h; b.tail = t; b.roll = 0
            eb[n] = b
        for n, (h, t, p) in s.bones.items():
            if p: eb[n].parent = eb[p]; eb[n].use_connect = False
        bpy.ops.object.mode_set(mode='OBJECT')
        for verts, faces, colors, bone in s.rigid:
            base = len(V)
            for v in verts:
                V.append(Vector(v)); W.append({bone: 1.})
            for fa, cc in zip(faces, colors):
                Fc.append([base + i for i in fa]); Cl.append(cc)
        me = bpy.data.meshes.new(s.key + 'Body')
        me.from_pydata([tuple(v) for v in V], [], Fc)
        me.update()
        ca = me.color_attributes.new('Color', 'BYTE_COLOR', 'CORNER')
        for poly, c in zip(me.polygons, Cl):
            poly.use_smooth = True
            for li in poly.loop_indices: ca.data[li].color_srgb = c
        body = bpy.data.objects.new(s.key + 'Body', me)
        col.objects.link(body)
        body.parent = arm
        deform = [n for n in s.bones if n != 'root']
        for n in deform: body.vertex_groups.new(name=n)
        for i, w in enumerate(W):
            for b, x in w.items():
                body.vertex_groups[b].add([i], x, 'REPLACE')
        mod = body.modifiers.new('Rig', 'ARMATURE'); mod.object = arm
        mat = bpy.data.materials.new('Court'); mat.use_nodes = True
        nt = mat.node_tree; vc = nt.nodes.new('ShaderNodeVertexColor'); vc.layer_name = 'Color'
        bsdf = nt.nodes.get('Principled BSDF')
        nt.links.new(vc.outputs[0], bsdf.inputs['Base Color'])
        bsdf.inputs['Roughness'].default_value = .55
        me.materials.append(mat)
        s.arm = arm
        return arm

    def weights(s, co, els):
        acc = {}
        best = None; bd = 1e9
        for e in els:
            p = e['rot'].inverted() @ (co - e['co'])
            if e['t'] == 'CAPSULE':
                p = Vector((max(0., abs(p.x) - e['size'].x), p.y, p.z))
            else:
                p = Vector((p.x / e['size'].x, p.y / e['size'].y, p.z / e['size'].z))
            d = p.length / e['r']
            if d < bd: bd = d; best = e['bone']
            if d < 1:
                acc[e['bone']] = acc.get(e['bone'], 0.) + (1 - d*d) ** 3
        if not acc: return {best: 1.}
        top = sorted(acc.items(), key=lambda kv: -kv[1])[:4]
        t = sum(x for _, x in top)
        return {b: x / t for b, x in top if x / t > .02}

# ---------------------------------------------------------------- animation
def E(x=0, y=0, z=0):
    return Euler((x, y, z), 'XYZ').to_quaternion()

def mirror(v):  # (x,y,z) rotation for left side -> right side
    return (v[0], -v[1], -v[2])

def smooth(t):
    t = max(0., min(1., t)); return t*t*(3 - 2*t)

STANCES = {
 # Arm poses (upperarm, forearm, hand) as world-axis eulers, all written for the left arm and
 # mirrored for the right. X<0 raises forward; Y<0 swings out; after a forward bend, Z<0 turns inward.
 'poised':   dict(L=((-.1, -.15, 0), (-1.15, 0, -.7), (0, 0, 0)), R=((-.35, -.05, 0), (-1.45, 0, -.55), (.4, 0, 0))),
 'restless': dict(L=((.25, -.6, 0), (0, 1.75, 0), (0, 0, 0)), R=((-.05, -.05, 0), (-.25, 0, 0), (0, 0, 0))),
 'generous': dict(L=((-.2, -.12, 0), (-.75, 0, -.2), (0, 0, 0)), R=((-.2, -.08, 0), (-.8, 0, 0), (.95, 0, 0))),
 'crossed':  dict(L=((-.45, 0, 0), (-1.5, 0, -1.25), (0, 0, 0)), R=((-.4, 0, 0), (-1.42, 0, -1.1), (.3, 0, 0))),
 'stately':  dict(L=((.05, -.08, 0), (-.3, 0, 0), (0, 0, 0)), R=((-.15, -.18, 0), (-.85, 0, 0), (1., 0, 0))),
 'sleeves':  dict(L=((-.3, -.05, 0), (-1.3, 0, -.8), (0, 0, 0)), R=((-.3, -.05, 0), (-1.3, 0, -.8), (0, 0, 0))),
 'mighty':   dict(L=((.25, -.65, 0), (0, 1.8, 0), (0, 0, 0)), R=((-.2, -.15, 0), (-.95, 0, 0), (1.15, 0, 0))),
 'boisterous': dict(L=((.2, -.55, 0), (0, 1.65, 0), (0, 0, 0)), R=((.2, -.55, 0), (0, 1.65, 0), (0, 0, 0))),
}

def pose_at(fig, action, t, dur):
    """Return {bone: (quat_world_relative, scale, loc)} at time t in seconds."""
    L = fig.L; st = STANCES[L['idle']]; tempo = L['tempo']; m = fig.m
    P = {}
    def put(b, q, sc=None, lo=None):
        q0, s0, l0 = P.get(b, (Quaternion(), None, None))
        P[b] = (q @ q0 if q else q0, sc or s0, lo or l0)
    w = 2*pi/dur
    # Base stance arms.
    UL, FL, HL = st['L']; UR, FR, HR = st['R']
    arms = {'L': [list(UL), list(FL), list(HL)], 'R': [list(mirror(UR)), list(mirror(FR)), list(mirror(HR))]}
    # Breathing and weight shift, scaled by personality.
    br = sin(w*t*round(dur/3.2 + .5))
    sway = sin(w*t)
    spine = [.02*br, .03*sway*tempo, 0]; chest = [.015*br, 0, .02*sway]; head = [0, 0, 0]; neck = [0, 0, 0]
    hips = [0, .025*sway*tempo, .015*sway]
    jaw = 1.; jawx = 1.; brow = [0, 0, 0]; browz = 0.; eye = 1.
    def blink(c):
        nonlocal eye
        d = abs(t - c)
        if d < .09: eye = min(eye, .1 + d/.09*.9)
    # Head glance pattern (periodic in dur).
    head[2] += .18*sin(w*t + .6)*tempo
    head[0] += .05*sin(2*w*t)
    if action == 'Idle':
        for c in (dur*.27, dur*.81): blink(c)
        kind = L['idle']
        if kind == 'restless':
            spine[1] += .05*sin(2*w*t); head[2] += .15*sin(3*w*t)
            arms['R'][0][0] += -.15*sin(w*t)
        elif kind == 'poised':
            head[1] += .1*sin(w*t + 1.); arms['R'][1][0] += -.12*sin(w*t)
        elif kind == 'generous':
            arms['L'][0][1] += -.15*smooth(.5 + .5*sin(w*t)); arms['R'][0][1] += .15*smooth(.5 + .5*sin(w*t))
        elif kind == 'crossed':
            head[0] += -.05; head[2] += .12*sin(w*t*2)
            brow = [0, 0, 0]; browz = -.004
        elif kind == 'mighty':
            chest[0] += -.04*br; spine[0] += -.03
        elif kind == 'boisterous':
            spine[1] += .07*sway; head[1] += .08*sway; chest[2] += .05*sin(w*t*2)
        elif kind == 'sleeves':
            head[0] += -.03; neck[0] += .02*sin(w*t)
    elif action == 'Talk':
        blink(dur*.55)
        jaw = 1 + 1.6*max(0., sin(w*t*5)) * (.6 + .4*sin(w*t*2.3))
        jawx = 1. - .1*(jaw - 1)
        head[0] += .07*sin(w*t*3); head[2] += .1*sin(w*t*2)
        g = smooth(.5 + .5*sin(w*t*2))
        side = 'L' if L['prop'] else 'R'
        if L['idle'] == 'sleeves':
            neck[0] += .05*sin(w*t*2)
        elif L['idle'] == 'crossed':
            head[2] += .1*sin(w*t*3)
        else:
            arms[side][0][0] += -.45*g; arms[side][1][0] += -.5*g
            arms[side][0][1] += (-.25 if side == 'L' else .25)*g
            arms[side][2][2] += (.3 if side == 'L' else -.3)*g
        brow = [0, 0, 0]; browz = .004*sin(w*t*2)
    elif action == 'Greet':
        k = smooth(t/(dur*.3)) * (1 - smooth((t - dur*.7)/(dur*.3)))
        blink(dur*.85)
        kind = L['idle']
        if kind in ('sleeves', 'poised', 'stately', 'generous'):
            spine[0] += -.25*k; neck[0] += -.15*k; head[0] += -.12*k  # bow
            if kind == 'generous':
                arms['L'][0][1] += -.7*k; arms['R'][0][1] += .7*k; arms['L'][1][0] += .5*k; arms['R'][1][0] += .5*k
        elif kind in ('restless', 'mighty'):
            arms['R'] = [[-1.1*k + arms['R'][0][0]*(1-k), .1, 0], [-1.6*k, 0, (.9*k)], [0, 0, 0]]  # fist to chest
            head[0] += .08*k; chest[0] += -.05*k
        elif kind == 'crossed':
            head[0] += .25*k*sin(min(pi, t/dur*2*pi*1.5)); brow = [0, 0, 0]
        elif kind == 'boisterous':
            arms['R'] = [[-.3*k, .1 + 1.9*k, 0], [-.4*k, 0, .6*k*sin(w*t*4)], [0, 0, 0]]  # big wave
            spine[1] += .08*k; browz = .008*k; jaw = 1 + 1.2*k
        browz += .005*k
    elif action == 'Angry':
        k = smooth(t/(dur*.25)) * (1 - smooth((t - dur*.75)/(dur*.25)))
        brow = [0, .35*k, 0]; browz = -.006*k; eye = 1 - .25*k
        jaw = 1 + .5*k*(1 + sin(w*t*6)); jawx = 1 + .25*k
        spine[0] += -.12*k; head[0] += .1*k
        kind = L['idle']
        if kind in ('restless', 'boisterous', 'mighty'):
            arms['R'] = [[-1.2*k, .25*k, 0], [-.2*k, 0, .0], [0, 0, 0]]  # point / brandish
            spine[1] += -.1*k
        elif kind in ('sleeves', 'poised'):
            head[2] += .35*k; head[0] += -.15*k; spine[2] += .2*k  # cold turn away, chin up
        elif kind == 'crossed':
            arms['R'] = [[-1.5*k, .2, 0], [-.4*k, 0, 0], [0, 0, 0]]  # raise the axe
        else:
            arms['R'][0][0] += -.35*k*abs(sin(w*t*3)); head[2] += .2*k*sin(w*t*3)  # staff thump
    elif action == 'Pleased':
        k = smooth(t/(dur*.25)) * (1 - smooth((t - dur*.75)/(dur*.25)))
        browz = .008*k; jawx = 1 + .35*k; jaw = 1 + .3*k; eye = 1 - .3*k
        head[1] += .12*k*sin(w*t); head[0] += -.08*k*sin(w*t*2)
        kind = L['idle']
        if kind == 'boisterous':
            spine[0] += .12*k*sin(w*t*6); chest[0] += .08*k*sin(w*t*6); jaw = 1 + 1.5*k*abs(sin(w*t*6))  # belly laugh
        elif kind == 'generous':
            arms['R'] = [[-.6*k, .1, 0], [-1.7*k, 0, .9*k], [0, 0, 0]]  # hand to heart
        elif kind in ('restless', 'mighty'):
            spine[1] += .1*k*sin(w*t*3); arms['L'][0][1] += -.5*k
        else:
            head[0] += .1*k  # gracious nod
    P['hips'] = (E(*hips), None, None)
    P['spine'] = (E(*spine), None, None)
    P['chest'] = (E(*chest), None, None)
    P['neck'] = (E(*neck), None, None)
    P['head'] = (E(*head), None, None)
    for n in ('L', 'R'):
        u, f, h = arms[n]
        P['upperarm.'+n] = (E(*u), None, None)
        P['forearm.'+n] = (E(*f), None, None)
        P['hand.'+n] = (E(*h), None, None)
        P['eye.'+n] = (Quaternion(), (1, 1, max(.08, eye)), None)
        sgn = 1 if n == 'L' else -1
        P['brow.'+n] = (E(brow[0], sgn*brow[1], 0), None, (0, 0, browz))
    P['jaw'] = (Quaternion(), (jawx, 1, jaw), None)
    return P

ACTIONS = [('Idle', 4.8), ('Talk', 2.4), ('Greet', 2.2), ('Angry', 2.4), ('Pleased', 2.2)]

def animate(fig):
    arm = fig.arm
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode='POSE')
    rest = {b.name: b.matrix_local.to_quaternion() for b in arm.data.bones}
    for pb in arm.pose.bones: pb.rotation_mode = 'QUATERNION'
    arm.animation_data_create()
    for name, dur in ACTIONS:
        dur = dur / max(.6, min(1.4, fig.L['tempo'])) if name in ('Idle', 'Talk') else dur
        act = bpy.data.actions.new(name)
        act.use_fake_user = True
        arm.animation_data.action = act
        frames = int(dur*FPS)
        for fr in range(0, frames + 1, 2):
            P = pose_at(fig, name, fr / FPS, dur)
            for pb in arm.pose.bones:
                q, sc, lo = P.get(pb.name, (Quaternion(), None, None))
                r = rest[pb.name]
                pb.rotation_quaternion = r.inverted() @ q @ r
                pb.scale = sc or (1, 1, 1)
                pb.location = lo or (0, 0, 0)
                pb.keyframe_insert('rotation_quaternion', frame=fr + 1)
                if pb.name.startswith(('eye', 'jaw', 'brow')):
                    pb.keyframe_insert('scale', frame=fr + 1)
                    pb.keyframe_insert('location', frame=fr + 1)
        arm.animation_data.action = None
    bpy.ops.object.mode_set(mode='OBJECT')
    for pb in arm.pose.bones:
        pb.rotation_quaternion = Quaternion(); pb.scale = (1, 1, 1); pb.location = (0, 0, 0)

def export(fig):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, fig.key + '.glb')
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_yup=True,
        export_animations=True, export_animation_mode='ACTIONS', export_force_sampling=True,
        export_skins=True, export_vertex_color='MATERIAL', export_apply=False)
    print('wrote', path, os.path.getsize(path) // 1024, 'KB')

def main():
    keys = [a for a in sys.argv[1:] if a in LEADERS] or list(LEADERS)
    for k in keys:
        random.seed(hash(k) & 0xffff)
        f = Fig(k, LEADERS[k]); f.layout(); f.build(); f.assemble(); animate(f); export(f)

main()
