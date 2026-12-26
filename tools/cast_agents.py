"""Twelve agents, each the same person in three looks: a cloak, a coat and a suit.

An agent keeps face, build and trade from Writing to the last age. The look says when they work, and the place behind
them is where such a person would wait for you: a loft, a quay, a back room, always after dark. Their names in the game
come from src/agents.gd, so nothing here gives one away.
"""
from cast import *
from cast_governors import dress, TOOL, KIT, GLOWS, OAK, scar
import numpy as np
ERA = (7, 10, 13)
WHENS = ('cloak', 'coat', 'suit')
NIGHTS = (('night', 'lamp', 'dusk'), ('night', 'lamp', 'mist'), ('void', 'void', 'void'))
W, M_ = 'c0c8d0', '4a545e'

# ---------------------------------------------------------------- the two places everything happens: outside, and inside
def street(s, f, e, side=1):
    if e == 0:
        town(f, 15, -30, 30, -19, ('6a6258', '7a7060', '5c564e'), ('4a3a34', '5a4238'), (3, 6)); church(f, 9 * side, -38, 1.1, '5a5a60', '34383e'); [f.box(x, 1.6 + (i % 3) * .8, -13.6, .5, .7, .1, 'ffc060', GLOW) for i, x in enumerate((-15, -11, -6.5, 5, 10, 14))]
    elif e == 1:
        skyline(f, 24, -46, 46, -34, (8, 22), ('343c48', '3e4652', '2c343e'), 'ffd890', glowing=.4); [f.cyl(x, 0, -44, 1.2, 24, '3a3436', STONE, 12) for x in (-20, -13, 17)]; [(s.rod((x, 0, -5.2), (x, 3.0, -5.2), .05, '20262c', METAL, n=7), s.blob(x, 3.1, -5.2, .17, 'ffd890', GLOW, 1.2, 10)) for x in (-3.4, 3.8)]
    else:
        stars(f, 90); planet(f, -20 * side, 6, -62, 15, '5a4a6a', '8a6a5a', 'c8b8c0'); torus(f, 13 * side, 9, -46, 8, .7, W, .9, .3, lit='9ae0ff', spokes=6); [s.rod((x, 0, -5), (x * .82, 4.6, -5.3), .09, M_, METAL, n=8) for x in (-4.8, -2.4, 2.4, 4.8)]; s.box(0, 0, -5, 10.5, .5, .5, M_, METAL)
def indoors(s, f, e, wall=None):
    if e == 0: room(s, 8.6, 3.5, 4.8, wall or '5e5448', '3a2a1e', [(2.5, 1.2, .8, 1.4)], 4, '3a4c78', code=STONE); candle(s, -2.9, 1.2, -4.); f.box(0, 0, -16, 40, .1, 10, '2a3040', PLASTER)
    elif e == 1: room(s, 9., 3.7, 4.8, wall or '4c5450', '3a2a22', [(-2.5, 1.0, 1.2, 1.9)], 0, '5a6a88', dado='34281f'); s.rod((1.4, 3.7, -1.6), (1.4, 2.75, -1.6), .01, '1a1614', METAL, n=4); s.lathe(1.4, 2.6, -1.6, [(.26, 0), (.06, .16)], '2a4a3a', METAL, 18); s.blob(1.4, 2.6, -1.6, .07, 'ffe0a0', GLOW, 1, 8)
    else:
        [s.box(q * 4.2, 0, -4.8, 2.4, 4.2, .6, M_, METAL) for q in (-1, 1)]; s.box(0, 3.5, -4.8, 9, .9, .7, M_, METAL); s.box(0, 0, -4.8, 7, .8, .6, M_, METAL); [s.box(q * 2.9, .9 + .5 * i, -4.45, .12, .3, .04, 'ffb060' if i % 2 else '9ae0ff', GLOW) for q in (-1, 1) for i in range(5)]; stars(f, 80); planet(f, 9, 5, -50, 9, '3a5a7a', '7a8a6a')
def table_(s, e, w=1.5, z=.8, h=.8):
    if e == 0: s.box(0, h - .06, z, w, .06, .56, '5a3c26', WOOD); [s.rod((x * w * .42, 0, z + b * .2), (x * w * .4, h - .05, z + b * .2), .035, '4a3020', WOOD, n=6) for x in (-1, 1) for b in (-1, 1)]
    elif e == 1: desk(s, 0, z, w, .56, h, '4a3022')
    else: s.box(0, 0, z, w * .3, h - .08, .3, '5a646e', METAL); s.box(0, h - .08, z, w, .07, .56, W, METAL); s.box(0, h - .012, z, w * .9, .012, .46, '10222c', GLASSY if 'GLASSY' in globals() else METAL)
    return h
def light_(s, e, x, y, z):
    if e == 0: candle(s, x, y, z)
    elif e == 1: s.cyl(x, y, z, .07, .02, 'b8a060', METAL, 14); s.rod((x, y, z), (x, y + .26, z), .008, 'b8a060', METAL, n=6); s.lathe(x, y + .22, z, [(.11, 0), (.05, .1)], '2f5a48', METAL, 16); s.blob(x, y + .23, z, .04, 'ffe8b0', GLOW, 1, 8)
    else: s.box(x, y, z, .05, .2, .05, '9ae0ff', GLOW)

# ---------------------------------------------------------------- where each of them waits
def do_odile(s, f, e, g):  # behind the stage, with the hall still lit
    indoors(s, f, e, ('5a3a38', '5a3038', None)[e]); c = ('8a2a34', 'a02a3a', '6a3a8a')[e]
    [s.loft([(q * (2.0 + .22 * i), 0, -2.6 - .06 * (i % 2)), (q * (1.95 + .2 * i), 1.8, -2.6), (q * (1.7 + .24 * i), 3.4, -2.6)], [(.14, .07), (.13, .06), (.12, .05)], mix(c, '000000', .16 * (i % 2)), PLASTER, 8) for q in (-1, 1) for i in range(7)]; s.box(0, 3.3, -2.6, 7.4, .3, .2, c, PLASTER); s.box(0, 0, -4.2, 3.4, .35, .8, '5a3c26' if e < 2 else M_, WOOD); [s.blob(-1.4 + .4 * i, .42, -3.75, .05, 'ffe0a0', GLOW, 1, 7) for i in range(8)]
def do_renko(s, f, e, g):  # the end of a street of embassies
    street(s, f, e); [s.box(q * 4.4, 0, -4.4 + .4 * (q > 0), 2.6, 4.6, 1.2, ('5a5248', '4a4448', M_)[e], STONE) for q in (-1, 1)]; [lantern(s, q * 2.9, 2.3, -3.7, .12, 'ffcf80' if e < 2 else '9ae0ff') for q in (-1, 1)]; [s.box(q * 4.2, 1.2, -3.76 + .4 * (q > 0), .7, 1.2, .04, 'e8b060', GLOW) for q in (-1, 1)]; s.box(0, -.0, -3, 5, .02, 4, '3a3a40', STONE)
def do_tamsin(s, f, e, g):  # a bench of seals and inks
    indoors(s, f, e); h = table_(s, e, 1.7); light_(s, e, -.62, h, .78); papers(s, .15, h + .005, .82, 7, 'efe2c4' if e < 2 else 'c8e8f0', .3, .24); [s.lathe(.5 + .1 * i, h, .72, [(.028, 0), (.03, .05), (.014, .07)], c, METAL if i % 2 else PLASTER, 10) for i, c in enumerate(('a01c22', '2a3a6a', '1a1614'))]; shelf(s, -2.4, -3.8, 1.7, 2.4, kind='scrolls' if e == 0 else 'boxes'); shelf(s, 2.6, -4., 1.5, 2.4, kind='books'); [s.box(-1.2 + .55 * i, 2.35 - .05 * (i % 2), -3.4, .34, .44, .012, 'f0e6cc', PLASTER) for i in range(5)]; s.rod((-1.6, 2.8, -3.4), (1.4, 2.8, -3.4), .008, '8a7a60', PLASTER, n=4)
def do_idris(s, f, e, g):  # a quay without lamps
    if e < 2:
        f.box(0, -.1, -18, 100, .06, 26, '1a3040', METAL); boat(f, -5, -12, 7 + 3 * e, 1.7, 1.1, '3a2a20', yaw=.25, sail=('5a5a60' if e == 0 else None), mast=5., y=-.1, rise=1.2); [s.rod((x, -.2, -2.8), (x, .9, -2.8), .11, '3a2c22', WOOD, n=8) for x in (-3.2, -1.6, 1.8, 3.4)]; [barrel(s, x, z, .8) for x, z in ((2.3, -1.6), (2.9, -2.0))]; crate(s, -2.4, -1.9, .6); s.rod((-1.6, .75, -2.8), (1.8, .7, -2.8), .02, '8a7a58', WOOD, n=5); hills(f, -60, 9, '1e2a34'); [f.blob(x, 1.4, -44, .2, 'ffc870', GLOW, 1, 6) for x in range(-24, 28, 6)]
    else: street(s, f, 2, -1); f.loft([(-13, 3.4, -18), (-9, 3.2, -18), (-3, 3.4, -18), (.5, 3.9, -18)], [(.2, .2), (1.3, .9), (1.5, 1.1), (.2, .2)], '3a444e', METAL, 14); [f.blob(-13.4, 3.4, -18, .5, 'ffa050', GLOW, 1, 9)]; [crate(s, x, -2., .6, y, col='6a7680') for x, y in ((2.2, 0), (2.9, 0), (2.5, .5))]
def do_vesna(s, f, e, g):  # an apothecary's back room
    indoors(s, f, e, ('4e5648', '3e4a44', None)[e]); h = table_(s, e, 1.6); light_(s, e, .62, h, .8); [s.lathe(-.6 + .17 * i, h, .8 + .05 * (i % 2), [(.04, 0), (.052, .06), (.018, .11), (.024, .15)], c, GLOW if i == 2 else METAL if e else PLASTER, 12) for i, c in enumerate(('4a7a5a', '7a3a5a', '9ad060', 'c8a050', '3a4a7a'))]; shelf(s, -2.5, -3.6, 1.8, 2.6, kind='jars'); shelf(s, 2.5, -3.8, 1.6, 2.6, kind='jars'); e < 2 and [[s.rod((-1.2 + .4 * i, 3.1, -2.4), (-1.2 + .4 * i, 2.5, -2.4), .006, '7a6a4a', PLASTER, n=4), s.blob(-1.2 + .4 * i, 2.45, -2.4, .13, ('5a7a4a', '8a6a8a', '7a8a4a')[i % 3], LEAF, 1.6, 7)] for i in range(7)]
def do_kofi(s, f, e, g):  # a high road with a long way still to go
    street(s, f, e, -1); 
    if e < 2: hills(f, -64, 15, '2a3444'); s.rod((-1.9, 0, -2.4), (-1.9, 2.3, -2.4), .06, '4a3626', WOOD, n=7); [s.box(-1.9 + q * .42, 1.9 - .3 * i, -2.36, .9, .2, .05, '7a6040', WOOD, yaw=.15 * q) for i, q in enumerate((1, -1))]; [s.box(x, 0, -3.2, 1.3, .7, .5, '5a564e', STONE) for x in (1.8, 3.2, 4.6)]; [s.rock(x, -.1, -2.6, .3, .25, .3, '5a564e', ROCK, 7) for x in (-2.8, 1.2)]
    else: [f.blob(6 * sin(i * .5), 2 + i * .35, -14 - 2.4 * i, .16, '9ae0ff', GLOW, 1, 6) for i in range(18)]; s.cyl(-2.4, 0, -2.4, .4, 1.1, M_, METAL, 14); s.box(-2.4, 1.1, -2.4, .6, .4, .1, '9ae0ff', GLOW)
def do_marisol(s, f, e, g):  # a dressing room full of other people
    indoors(s, f, e, ('5a4a50', '6a4a4a', None)[e]); s.box(-1.9, .5, -3.4, 1.2, 1.9, .06, '9ab0c0', METAL); [s.blob(-1.9 + q * .68, .7 + .4 * i, -3.34, .055, 'ffe8b0', GLOW, 1, 8) for q in (-1, 1) for i in range(5)]; s.rod((.9, 2.0, -3.0), (3.6, 2.0, -3.0), .02, 'b8a060', METAL, n=6); [s.loft([(1.1 + .38 * i, .5, -3.), (1.1 + .38 * i, 1.4, -3.), (1.1 + .38 * i, 1.95, -3.)], [(.16, .08), (.14, .07), (.05, .03)], c, PLASTER, 8) for i, c in enumerate(('a02a34', '2a4a7a', 'd8b050', '3a6a4a', '7a4a8a', 'e8dcc8', '2a2424'))]; [s.blob(-.35 + .42 * i, 2.5, -4.3, .15, c, PLASTER, 1.3, 12) for i, c in enumerate(('e8dcc0', 'c8503a', 'd8b050', '4a5a7a'))]
def do_bartek(s, f, e, g):  # a cellar with one very good door
    indoors(s, f, e, ('545250', '4a4a4c', None)[e]); s.cyl(0, 0, 0, .001, .001, 'ffffff', PLASTER, 4); torus(s, -1.9, 1.7, -3.7, 1.05, .13, ('6a6e74', 'b8a060', W)[e], pi / 2, 0, 30, METAL, spokes=6); s.blob(-1.9, 1.7, -3.7, .2, 'c8a858', METAL, 1, 14); s.box(-1.9, .3, -4.1, 2.7, 2.9, .3, '3e444c', METAL); [s.blob(-1.9 + 1.28 * cos(a), 1.72 + 1.28 * sin(a), -3.92, .06, '9aa2aa', METAL, 1, 8) for a in ring(12)]; h = table_(s, e, 1.5); light_(s, e, .6, h, .8); [s.rod((-.5 + .1 * i, h + .01, .72), (-.5 + .1 * i, h + .015, .92), .007, 'c8a858', METAL, n=5) for i in range(7)]
def do_nurit(s, f, e, g):  # a loft of pigeons, or what came after them
    street(s, f, e)
    if e < 2: [s.box(q * 3.1, 0, -3.2, 1.7, 2.7, .7, '6a5238', WOOD) for q in (-1, 1)]; [(s.box(q * 3.1 - .55 + .55 * i, .35 + .75 * j, -2.84, .4, .5, .03, '1a1410', WOOD), (i + j) % 2 and bird(s, q * 3.1 - .55 + .55 * i, .5 + .75 * j, -2.7, .28, ('c8ccd0', '8a9098', 'e8e4dc')[(i + j + (q > 0)) % 3], q * .8)) for q in (-1, 1) for i in range(3) for j in range(3)]; bird(s, -1.2, 2.6, -2., .4, 'f0f0ec', .5); bird(s, 1.3, 3.0, -3., .4, 'c8ccd0', -.7); s.gable(0, 3.6, -3.4, 9, 1.2, 1.4, '4a3a30', TILE)
    else: [screen(s, q * 2.6, 1. + 1.0 * j, -3.4, 1.4, .8, ('7ad0ff', '80e0a0')[j], yaw=-q * .3) for q in (-1, 1) for j in range(2)]; s.lathe(0, 0, -9, [(.3, 0), (.2, 3), (.1, 4)], W, METAL, 10); f.dome(0, 4.5, -10, 2.6, 1., W, METAL, 24, 5)
def do_hale(s, f, e, g):  # the wrong side of a wall
    street(s, f, e, -1); c = ('6a645a', '4e4a4c', M_)[e]; s.box(3.2, 0, -3.4, 3.6, 3.1, .8, c, STONE); e < 2 and [s.box(1.7 + .7 * i, 3.1, -3.4, .4, .4, .8, c, STONE) for i in range(5)]; [s.rod((-2.2 + .5 * i, 0, -3.0), (-2.2 + .5 * i, 1.4, -3.0), .02, '5a5a5a', METAL, n=5) for i in range(5)] if e else fire_(s, -2.2, -2.2, .7); [sack(s, x, z, .28, y, '7a6c50') for x, y, z in ((1.9, 0, -2.3), (2.5, 0, -2.2), (2.2, .42, -2.25))]
def do_yun(s, f, e, g):  # a tower that sees every window
    street(s, f, e); m = ('b88c48', 'd0a850', W)[e]; s.cyl(0, 0, -3.6, 4.6, .5, ('5a564e', '4a464a', M_)[e], STONE, 30); [s.rod((4 * cos(a), .5, -3.6 + 1.2 * sin(a)), (4 * cos(a), 1.3, -3.6 + 1.2 * sin(a)), .03, m, METAL, n=5) for a in np.linspace(pi, tau, 13)]; [s.rod((-1.9, 1.3, -2.4), (-1.9 + .3 * cos(a), .5, -2.4 + .3 * sin(a)), .025, '5a3c26' if e < 2 else W, WOOD, n=5) for a in (0, 2.1, 4.2)]; s.rod((-1.5, 1.15, -2.2), (-2.5, 1.85, -2.9), .09, m, METAL, .13, 14); f.blob(12, 19, -70, 3.2, 'f0ecd8', GLOW, 1, 20)
def do_zahir(s, f, e, g):  # the steps where nobody looks down
    street(s, f, e); c = ('6a6256', '565258', M_)[e]; [s.box(0, .0, -3.0 - .5 * i, 7.4 - .2 * i, .22 * (i + 1), .6, mix(c, '000000', .08 * (i % 2)), STONE) for i in range(5)]; [column(s, x, 1.1, -5., .3, 3.2, mix(c, 'ffffff', .1), 16) for x in (-2.8, -1.1, 1.1, 2.8)] if e < 2 else None; s.lathe(1.2, 0, -.9, [(.09, 0), (.14, .06), (.13, .07)], 'a06a3c', PLASTER, 12); [s.cyl(1.17 + .04 * i, .05, -.9 + .03 * (i % 2), .025, .012, 'd8b050', METAL, 8) for i in range(3)]

# ---------------------------------------------------------------- what they put on so as not to be seen
def cover(s, t, e, g):
    A, B, C = g['cloth']; how = g['cover'][e]; dark = mixc(B, '14161c', .45)
    if how == 'hood': s.hood(dark); s.cape(dark, .14, B, 1.9, .14, TOOL[7])
    elif how == 'cloak': s.cape(dark, .1, C, 1.8, .15, TOOL[7])
    elif how == 'brim': s.brim(dark, .11, .075, .94, C, dip=.012)
    elif how == 'cap': s.cap(dark, .055, mixc(dark, '000000', .3))
    elif how == 'veil': s.veil(dark, None, 1.95, .008, trim=C)
    elif how == 'scarf': s.t.ribbon([(-1.9, s.neck.z + .012), (-1.0, s.neck.z), (-.35, s.neck.z - .03), (.35, s.neck.z - .035), (1.0, s.neck.z), (1.9, s.neck.z + .012)], .06, C, d=.034, bone='chest', folds=3)
    elif how == 'visor': s.visor(W, 'ffb060')
    elif how == 'cape': s.cape(dark, .3, C, 1.6, .12, W)
def garb(name, e):
    g = G[name]; a = ERA[e]
    def wear(s, t):
        if e < 2: dress(s, t, a, g)
        else: A, B, C = g['cloth']; s.suit(mixc(mixc(A, B, .35), '20262e', .3), C, W, .014, side=mixc(B, '14181e', .3), pack=False, seams=False); s.belt(s.waist, .03, '1c2026', .022, 'leather', W); s.t.ribbon([(1.2, s.sh.z + .01), (.9, s.bust), (.75, s.waist + .03)], .04, C, d=.03, bone='chest')
        g['hair'](s, t, e); cover(s, t, e, g); setattr(s, 'makeup', dict(lip='a85a50', kohl=.35) if s.L['sex'] == 'f' else {})
    return wear
def plain(cut, dye): return lambda s, t, e: s.hair(cut, dye)
def bearded(cut, dye, L=.03, n=1500, full=True): return lambda s, t, e: (s.hair(cut, dye), t.beard(dye, L, n, full=full))
SHOTS = [(.36, 1.46, -1., 30, 18, 0.), (.37, 1.42, -2., 31, 15, .02), (.35, 1.5, -1.5, 29, 21, 0.), (.38, 1.38, -1., 32, 14, .02)]
G = dict(
 Odile=dict(p=('f C .34 ycf f0cab0 green 06 2a1a16 1.72 .44 .42 .8', 'cb4 es3 lf4 nt2 cn2 et2'), cloth=('7a1f34', '241a24', 'd8b050'), cut='court', work='gaze', mood='warm', cue='fire', air='court', side=1, do=do_odile, cover=('cloak', 'scarf', 'cape'), hold=([('mask', 'L')], [('fan', 'L')], [('mask', 'L', 'c0c8d0', '6a3a8a')]), hair=lambda s, t, e: (s.hair('bun', '2a1a16'), s.bun('2a1a16', .08, .075, .045)), lines=['They talk in front of singers. They always have.', 'I left by the kitchen, with the menu.', 'Someone in this room sold my name.']),
 Renko=dict(p=('m S .5 msm e0b48c brown 07 3a3634 1.74 .52 .48 .75', 'cf2 fh2 eb3 nl2 cp2'), cloth=('3a4048', '20262e', 'd89a40'), cut='work', work='signal', mood='stern', cue='step', air='night', side=-1, do=do_renko, cover=('hood', 'cap', 'visor'), hold=([('lamp', 'R')], [('lamp', 'R', 'b8a060')], [('lamp', 'R', 'c0c8d0', '9ae0ff')]), hair=plain('crop', '3a3634'), lines=['I light the street, so I know who walks it.', 'Nobody came in. I counted twice.', 'Put that lamp out. Now.']),
 Tamsin=dict(p=('f C .42 mcf f2ccb8 blue 11 a8502a 1.66 .44 .46 .9', 'nu3 cf3 lt2 cn3 cw2'), cloth=('4a5a3a', '3a2a22', 'b83a2a'), cut='work', work='write', mood='wry', cue='page', air='court', side=1, do=do_tamsin, cover=('none', 'none', 'none'), hold=([('quill', 'R'), ('seal', 'L')], [('pen', 'R'), ('sheet', 'L')], [('pen', 'R', 'c0c8d0'), ('slate', 'L')]), hair=lambda s, t, e: (s.hair('nape', 'a8502a'), s.glasses('b8a060' if e < 2 else 'c0c8d0')), lines=['Which king would you like it signed by?', 'The seal is better than the original. Hold it up.', 'You breathed on the ink.']),
 Idris=dict(p=('m A .4 yam 6a4430 darkbrown 09 14100e 1.86 .68 .5 .95', 'nw3 lf4 cw3 cb3 lu3'), cloth=('1f4a5a', '2a2018', 'e0a030'), cut='armed', work='haul', mood='proud', cue='water', air='harbour', side=-1, do=do_idris, cover=('cloak', 'cap', 'cape'), hold=([('coil', 'L')], [('coil', 'L')], [('wrench', 'R')]), hair=lambda s, t, e: (s.hair('crop', '14100e'), t.beard('14100e', .014, 1200, full=False)), lines=['No lamps, no names. Step where I step.', 'We passed two patrols. One waved.', 'You were followed. Get in the boat.']),
 Vesna=dict(p=('f C .66 mcf eec8b4 grey 02 d0ccc8 1.64 .4 .44 .65', 'nl4 cb5 lt4 eb4 np2 cn2'), cloth=('26242c', '3a2a3a', '7a9a50'), cut='robe', work='stir', mood='grave', cue='drip', air='court', side=1, do=do_vesna, cover=('veil', 'veil', 'hood'), hold=([('flask', 'L')], [('flask', 'L')], [('flask', 'L', '9ad060', 'cfe4e8', True)]), hair=lambda s, t, e: (s.hair('bun', 'd0ccc8'), s.bun('d0ccc8', .07, .08, .04)), lines=['It tastes of nothing. That is the difficult part.', 'They slept through all of it.', 'Do not touch that glass.']),
 Kofi=dict(p=('m A .22 yam 7a4e36 brown 09 17110e 1.8 .5 .38 1.15', 'lf3 nw2 cb3 ch3 lw2'), cloth=('a8642a', '3a4030', 'e8dcc0'), cut='work', work='watch', mood='warm', cue='step', air='peaks', side=-1, do=do_kofi, cover=('cloak', 'cap', 'cape'), hold=([('scroll', 'L')], [('sheet', 'L')], [('slate', 'L')]), hair=lambda s, t, e: (s.hair('crop', '17110e'), s.curls('17110e', 380, .034)), lines=['Two borders before breakfast. What next?', 'I read it only to keep it safe in my head.', 'They changed the guard and nobody told me.']),
 Marisol=dict(p=('f C.6+S.25+A.15 .29 yf2 d09a74 brown 03 1a1210 1.7 .46 .44 1.1', 'cb3 es4 lf5 lw3 nt2'), cloth=('b8455a', '2a2a3a', 'e8b84a'), cut='court', work='play', mood='wry', cue='wood', air='market', side=1, do=do_marisol, cover=('scarf', 'brim', 'cape'), hold=([('mask', 'R', 'f0e8d8', '2a2a3a')], [('mask', 'R')], [('mask', 'R', 'c0c8d0', 'ffb060')]), hair=lambda s, t, e: s.hair('mid', '1a1210', length=.2) if e != 1 else s.hair('bob', '1a1210'), lines=['Yesterday I was your cook. You sent back the soup.', 'They applauded, and I left with the plans.', 'Stop using my real voice.']),
 Bartek=dict(p=('m C .58 ocm e4b498 hazel 07 9a948c 1.78 .6 .6 .7', 'nl3 nw3 cf4 cw4 fh2 G2'), cloth=('5a4a38', '2e2a2a', 'c8a858'), cut='work', work='inspect', mood='stern', cue='tap', air='works', side=-1, do=do_bartek, cover=('none', 'cap', 'none'), hold=([('key', 'R')], [('key', 'R')], [('key', 'R', 'c0c8d0')]), hair=lambda s, t, e: (s.hair('thin', '9a948c'), t.beard('9a948c', .05, 2000)), lines=['A lock is an opinion. I disagree.', 'Eleven doors, and I closed them all behind me.', 'You said it was the old model.']),
 Nurit=dict(p=('f C.7+A.3 .47 mcf c88c64 darkbrown 04 241a16 1.68 .46 .5 .8', 'nl3 hn2 lf3 O3 eb3'), cloth=('5a5a7a', '3a3448', 'd8d0c0'), cut='work', work='read', mood='grave', cue='page', air='peaks', side=1, do=do_nurit, cover=('hood', 'scarf', 'none'), hold=([('scroll', 'L')], [('sheet', 'L')], [('slate', 'L', '1a2028', '80e0a0')]), hair=lambda s, t, e: s.hair('nape' if e < 2 else 'bun', '241a16'), lines=['Every seventh word. The rest is weather.', 'The grey one flew all night. Feed her first.', 'This was opened before it reached me.']),
 Hale=dict(p=('m C .38 mcm dca888 ice 06 7a5a3c 1.84 .74 .5 .85', 'cw5 cp3 bd3 nw2 fh2 G2'), cloth=('4a4a3a', '2a2622', '8a3a2a'), cut='armed', work='brace', mood='stern', cue='step', air='works', side=-1, do=do_hale, cover=('hood', 'brim', 'visor'), hold=([('axe', 'R')], [('torch', 'R')], [('staff', 'R', -.6, .4, 'a8b0b8', .015, 'ff8a60')]), hair=lambda s, t, e: (s.hair('side', '7a5a3c'), t.beard('7a5a3c', .012, 1500), scar(s, t)), lines=['I know that wall. I used to guard it.', 'It burned longer than I promised.', 'You want clean hands? Send someone else.']),
 Yun=dict(p=('f S .3 ysf eec8a4 brown 01 14100f 1.63 .42 .42 .95', 'cb3 nt3 cn4 O3 es2'), cloth=('2a3a6a', '1e2230', 'c8d0e0'), cut='robe', work='scope', mood='proud', cue='tap', air='peaks', side=1, do=do_yun, cover=('cloak', 'scarf', 'none'), hold=([('telescope', 'R')], [('telescope', 'R')], [('telescope', 'R', 'c0c8d0', '2a3a6a')]), hair=lambda s, t, e: s.hair('bob' if e else 'bun', '14100f'), lines=['Third window, second candle. They are meeting again.', 'I had a year of their evenings. Here.', 'You waved. Never wave.']),
 Zahir=dict(p=('m C.75+A.25 .7 ocm b8805a darkbrown 07 d8d4cc 1.72 .42 .4 .6', 'nl5 hn4 ch5 cb4 lt2 eb5'), cloth=('6a5a48', '4a4038', '8a6a3a'), cut='robe', work='still', mood='wry', cue='drip', air='court', side=-1, do=do_zahir, cover=('hood', 'scarf', 'hood'), hold=([('bowl', 'L')], [('cup', 'L', 'a8a8a0')], [('bowl', 'L', 'c0c8d0')]), hair=lambda s, t, e: (s.hair('mid', 'd8d4cc'), t.beard('d8d4cc', .1, 2400, low=.02)), lines=['They step over me and go on talking.', 'By spring the whole market will say it, and think it theirs.', 'You gave me gold. A beggar cannot spend gold.']),
)
GESTS = [('R:palm nod > R:heart', 'R:chin tilt > R:point > R:palm', 'R:low look > R:point lean', 'R:heart nod > R:open'), ('R:heart bow', 'R:palm look > R:open lean > R:palm look2', 'R:cross back > R:point shake', 'R:open tilt > R:heart'), ('R:open nod', 'R:point look2 > R:chin > R:open', 'R:fist lean > R:low shake', 'R:heart bow > R:open')]
for i, (name, g) in enumerate(G.items()):
    for e in range(3):
        a = ERA[e]; fl = (('4a443c', '38322c', 14, .12), ('3e3a3a', '2a2628', 9, .3), ('4a545e', '323a44', 8, .5))[e]; light = hour(NIGHTS[e][i % 3], floor=[0 if e == 0 else 1, *fl], fx=['dust', 34]); inside = g['do'] in (do_odile, do_tamsin, do_vesna, do_marisol, do_bartek)
        if inside and e < 2: light = hour('lamp', floor=[0 if e == 0 else 1, *fl], fx=['dust', 40], exp=1.32, amb=['b89c84', .85], thick=.004)
        light['flick'] = [[-.9 * g['side'], 1.2, .9, 'ffb870' if e < 2 else '9ad8ff', 1.7, 4]]; light['rim'][2] = ('ffb070', 'ffd0a0', '9ae0ff')[e] if inside else ('a0c0f0', 'ffd8a0', '9ae0ff')[e]
        side, fr, rise, lens, turn, lean_ = SHOTS[(i + e) % 4]
        add('Ag%s%d' % (name, e), name, P(*g['p'], L='belly', R='rest', hd=(0, .04, .06 * g['side'])), garb(name, e), g['work'], GESTS[(i + e) % 3], (lambda s, f, e=e, g=g: g['do'](s, f, e, g)), light, [side * g['side'], fr, rise, lens, turn * g['side'], lean_],
            hold=g['hold'][e], mood=g['mood'], cue=g['cue'], air=g['air'] if e < 2 else 'void', group='agent', age=a, lite=1, lines=g['lines'], costume='What an agent wears so as to be forgotten: a %s' % WHENS[e], scene='A place to wait after dark', beat='', source='An invented person')
