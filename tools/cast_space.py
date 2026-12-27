"""The great people of the space ages who are human, and the five human governors there: each with a face, a dress and a place of work of their own.

They share the governors' ground for the last three ages (the dome, the hull, the hall of light) and what each calling keeps there.
The aliens among them are not here. They are built live by src/aliens.gd.
"""
from cast import *
from cast_governors import shell_, rockwall, do_baldric, do_chiyo, do_dario, do_esi, do_farouk, do_ingrid, do_joaquin, do_lucan, GLOWS, WHEN, FLOOR, SHOTS
AGE = dict(planetary=12, stellar=13, galactic=14); STEEL = 'c8d0d8'

# ---------------------------------------------------------------- cuts of the three ages
def coverall(s, c, seam, dark='30383e', stand=True):
    """Dome work dress: one piece, strapped at wrist and waist."""
    s.pants(mixc(c, '20282e', .12), boots=dark, top=s.knee - .1, d=.014); s.bodice(c, .016, neck=.075, sleeve=1.92, low=s.waist - .05, smooth=3)
    s.belt(s.waist - .02, .034, dark, .03, 'leather', STEEL); [s.cuff(n, 1.76, 1.9, seam, .024, 'cloth') for n in 'LR']; stand and s.stand(c, .04)
def longcoat(s, c, lining, inner, low=.5, vee=.32):
    s.pants(mixc(inner, '20242a', .5), boots='2a2c30', top=s.knee - .06); s.bodice(inner, .01, neck=.07, sleeve=0, low=s.waist - .1); s.stand(inner, .045); s.jacket(c, lining, low, vee, 1.86, .024, wide=.03, close=.06, lapw=.07)
def lightrobe(s, c, over, e, hem=.03):
    """Galactic dress: a long robe lit along its edges, a bright collar, a mantle."""
    s.gown_(c, e, 1.85, hem, .12, 18, .08, .02); s.t.neckband(s.neck.z - .02, s.neck.z + .055, .012, mixc(c, 'e8f0f8', .4), 'metal', .012, .045, split=.35); s.cape(over, .06, mixc(over, '000000', .3), 1.5, .16, e, folds=14); s.belt(s.waist, .03, STEEL, .026, 'metal', e); [s.cuff(n, 1.74, 1.88, STEEL, .02) for n in 'LR']
def stole(s, c, mark): 
    [s.t.ribbon([(q * 1.5, s.neck.z + .002), (q * .7, s.neck.z - .05), (q * .42, s.bust), (q * .4, s.waist), (q * .42, s.hip - .12)], .055, c, d=.036, bone='chest', n=24) for q in (1, -1)]; [s.pin(mark, q * .06, -.02, .011, 'gem') for q in (1, -1)]
def sashed(s, c, mark): s.t.ribbon([(1.3, s.sh.z + .01), (.8, s.bust + .03), (.05, s.ribs), (-.75, s.waist + .02)], .075, c, d=.036, folds=3); s.pin(mark, .075, .05, .015, 'gem')
def earstuds(s, c): s.earring_(c, .018)

# ---------------------------------------------------------------- who wears what
def ines(s, t):
    coverall(s, 'dfe2dc', 'c8642a'); s.jacket('a8543a', '7a3a28', s.hip - .06, .3, 1.4, .036, wide=.03, close=.05); s.pendant('b06a4a', .1, .014, chain='6a5040', gem='d88a5a'); s.hair('nape', '1a120e'); s.curls('1a120e', 460, .034); s.t.crown([(.03, .017), (.014, .02), (.0, .017)], 'c8642a', 'cloth'); s.glasses('d8dce0', .026)
def tomas(s, t):
    longcoat(s, '3a4a5a', 'b8c0c4', 'e8e0d0'); s.hair('mid', 'a8a49a', length=.18); t.beard('b4b0a6', .035, 1800); s.t.ribbon([(-1.9, s.neck.z + .006), (-.6, s.neck.z - .03), (.3, s.neck.z - .055), (1.9, s.neck.z + .006)], .05, 'c03a28', d=.034, bone='chest', folds=3); s.t.ribbon([(.35, s.neck.z - .05), (.45, s.bust), (.5, s.ribs)], .05, 'c03a28', d=.036, bone='chest', folds=2)
def suri(s, t):
    coverall(s, '2f5f6a', 'f0c8a0'); s.drape('d89a5a', 'f4e4c8', s.knee + .05, 1, True, .03); s.hair('long01', '120d0c'); s.t.ball((0, -.0 + s.eye.y - .012, s.eye.z + .052), (.0045, .003, .0045), 'c03a4a', 'gem', 'head', 8, 5); earstuds(s, 'e8c050'); s.t.neckband(s.neck.z - .02, s.neck.z + .02, .012, STEEL, 'metal')
def bao(s, t):
    coverall(s, 'c89a30', '3a3a34'); s.apron('4a3a2c', .2, s.knee + .05); s.hair('crop', '15110f'); t.beard('15110f', .012, 700, full=False); s.t.crown([(.05, .02), (.036, .024), (.022, .02)], '2a2c2e', 'leather'); [s.t.ball((q * .036, t.top.y - t.skull(0, t.brow + .035, t.top.y) - .02, t.brow + .038), (.029, .016, .022), 'e0a040', 'gem', 'head', 14, 10) for q in (1, -1)]
def mara(s, t):
    longcoat(s, '6a2a4a', 'e8b84a', '1f3a3a', .3); s.turban('e8a030', '8a2a4a', .026, .12, 7, .017); earstuds(s, 'e8c050'); s.beads(.085, lambda i: ('e8c050', 'c8e8f0', 'a83050')[i % 3], .011, 32, 'gem', drop=.03); s.belt(s.waist, .03, 'e8b84a', .036, 'cloth', 'f0d080')
def anselm(s, t):
    s.gown_('4a3a30', 'c8a468', 1.88, .04, .13, 15, .08, .03); s.cape('6a5442', .45, '3a2c22', 1.5, .12, 'c8a468'); s.belt(s.waist, .02, 'd8c8a0', .026, 'leather'); s.pendant(STEEL, .16, .02, chain='6a5040', gem='7ad0ff'); s.hair('thin', '8a8680'); t.beard('a09a92', .05, 2200, low=.01); s.shoes('2a1c14')
def listener(s, t):
    s.gown_('7a746a', None, 1.85, .05, .14, 18, .09, .05); s.veil('9a9284', s.sh.z - .12, 2.0, .014, trim='5a544a'); s.beads(.12, lambda i: ('4a4640', '8a7a6a', 'b8a890')[i % 3], .015, 26, 'bone', drop=.09); s.belt(s.waist, .02, '4a4238', .03, 'leather'); s.hair('thin', 'e4e0d8'); s.sandals('4a3a2a')
def leila(s, t):
    longcoat(s, '1f4a44', 'd8b868', 'f0e8d8', .3); s.veil('e8dcc4', s.sh.z - .05, 1.9, .008, trim='c8a050'); s.hair('side', '1a1210'); s.pin('d8b868', .1, .06, .014); s.cuff('L', 1.7, 1.78, 'd8b868', .03); s.cuff('R', 1.7, 1.78, 'd8b868', .03)
def wren(s, t):
    s.pants('1c2434', boots='14181e', top=s.knee - .04); s.bodice('24304a', .02, neck=.066, sleeve=1.9, low=s.waist - .05); s.jacket('24304a', '24304a', s.hip - .1, .06, 1.88, .028, close=.0); s.stand('24304a', .05, .01); s.pads('d8b050', 2); [s.cuff(n, z, z + .035, 'd8b050', .035, 'cloth') for n in 'LR' for z in (1.62, 1.7, 1.78)]; s.belt(s.waist, .035, '14181e', .036, 'leather', 'd8b050'); [s.pin(c, .07, .05 - .028 * i, .009) for i, c in enumerate(('d8b050', STEEL, 'c04a3a'))]
    s.hair('crop', 'b0783c'); t.beard('a8703a', .03, 1700); s.t.crown([(.078, .03, .8), (.07, .036, .98), (.036, .026), (.03, .02)], '1c2434', 'cloth', cap=True); s.t.crown([(.03, .022), (.004, .023)], 'd8b050', 'cloth'); s.t.tube([(sin(q) * .088, s.t.top.y - cos(q) * .125, s.t.brow + .002 - .012 * cos(q)) for q in np.linspace(-1., 1., 13)], .011, '14181e', 'leather', 'head', 8)
def yuki(s, t):
    coverall(s, 'e0e4e2', '2f8a8a', '3a4448'); s.jacket('c8783a', 'e8dcc0', s.waist - .02, .26, 1.86, .036, wide=.02); s.t.neckband(s.neck.z - .02, s.neck.z + .035, .03, 'e8dcc0', 'fur'); s.hair('bob', '1a1416'); s.visor(STEEL, '7ad0ff'); s.strap('4a3a2a', 1, .03, .03, '6a4a30')
def ndiaye(s, t):
    s.suit('d8ccb4', '8a4a2a', '6a5a48', .024, side='9a8468', seams=False); s.drape('8a4a2a', 'e0c080', s.knee, 1, True, .036); s.hair('crop', '14100e'); s.beads(.13, lambda i: ('e8dcc0', '2f7a8a', 'c8a040')[i % 3], .012, 34, 'gem', drop=.05); t.beard('14100e', .012, 1100)
def ivo(s, t):
    s.suit('3a4048', 'c8ccd0', '20242a', .024, side='2a3038', pack=False, seams=False); s.jacket('2a3240', '8a2a34', s.knee, .34, 1.86, .034, wide=.02, close=.05, lapw=.075); s.pendant('d8b868', .2, .03, chain='d8b868', gem='8ad0ff'); s.hair('side', 'd8d4cc'); t.beard('d8d4cc', .022, 1000, full=False); s.glasses('c0c4c8', .023)
def senna(s, t):
    s.suit('e4e6e4', '2f6ab0', 'e08a30', .026, side='2a3a5a', seams=False); s.jacket('5a4030', 'd8c8a8', s.waist, .28, 1.8, .034, wide=.04); s.hair('crop', '6a2f1c'); s.curls('7a3a20', 520, .045); earstuds(s, STEEL); s.t.ribbon([(-1.9, s.neck.z + .01), (0, s.neck.z - .05), (1.9, s.neck.z + .01)], 0.028, 'e08a30', d=.03, bone='chest', folds=2)
def osei(s, t):
    e = 'f0c860'; lightrobe(s, '7a2a1a', 'c88a20', e); s.wide('e8a828', '1a6a4a', .16); s.turban('c88a20', '1a6a4a', .03, .17, 8, .02); s.collar(.07, .15, lambda k, p: ('f0c860', '1a6a4a', 'a82a2a')[int(k * 90) % 3], .02, 'metal'); s.earring('f0c860', .018, .035)
def ilhan(s, t):
    e = 'f8e0a8'; lightrobe(s, 'e4e0d6', 'c8b890', e); s.hair('mid', '3a2c26', length=.2); t.beard('3a2c26', .06, 2300, low=.01); s.t.crown([(.016, .018), (.004, .02), (-.006, .018)], e, 'gem'); stole(s, '9a7a4a', e)
def amina(s, t):
    e = GLOWS[14]; lightrobe(s, '2a3a7a', '1a2450', e); sashed(s, 'd8a0b8', 'f8e8f0'); s.t.crown([(.052, .02), (.03, .026), (.01, .023)], STEEL, 'metal'); s.hair('bun', '17100d'); s.bun('17100d', .07, .1, .055); s.bun('17100d', .02, .15, .045); s.earring(e, .012, .03)
def juno(s, t):
    e = '9af0d0'; s.pants('1c3a40', boots='20303a', top=s.knee); s.tunic('2f6a6a', s.knee + .1, 1.85, e, .08, 0, .05, 14); s.cape('d8d0c0', s.knee, '8a8070', 1.5, .14, e, folds=12); s.belt(s.waist, .035, '5a4030', .03, 'leather', e); s.strap('5a4030', -1, .035, .034, '6a4a34'); s.t.neckband(s.neck.z - .02, s.neck.z + .05, .014, STEEL, 'metal', .012, .045, split=.35)
    s.hair('side', 'c8a878'); s.plait('c8a878', 1, .34, .016, True, STEEL); s.visor(STEEL, e)

def halima(s, t):
    coverall(s, '5a6a74', 'e8a030', '2a2e34'); s.jacket('d86a2a', 'f0e0c0', s.waist, .2, .5, .036, wide=.04); s.veil('2a4a5a', s.sh.z - .02, 2.1, .01, trim='e8a030'); s.pin('7ad0ff', .1, .05, .012, 'gem')
def cassius(s, t):
    s.suit('3a4450', 'c04a30', 'c8ccd0', .026, side='1c2228', seams=False); s.cape('7a2a24', s.knee, '2a1210', 1.4, .12); s.hair('crop', '4a4440'); s.jaw('5a5048', .012, 900)
    e = s.eye; P = [t.body.ray_cast(Vector((.05 + .004 * i, -.4, e.z + .035 - .02 * i)), Vector((0, 1, 0)))[0] for i in range(6)]; t.tube([q + Vector((0, .0006, 0)) for q in P if q], .0017, 'c88a74', 'leather', 'head', 5)
def ren(s, t):
    coverall(s, '4f7a4a', 'e8dcc0', '4a3a2a'); s.apron('8a6a44', .19, s.knee + .1); s.hair('mid', '1a1614', length=.16); s.brim('d8c088', .07, .12, .86, '4f7a4a'); s.t.ribbon([(-1.9, s.neck.z + .006), (0, s.neck.z - .05), (1.9, s.neck.z + .006)], .035, 'e8dcc0', d=.032, bone='chest', folds=2)
def ottoline(s, t):
    s.suit('dcdcd6', '3a3a5a', 'c8ccd0', .022, side='a8a8b0', pack=False, seams=False); s.cape('2a2a4a', .12, '8a7ab0', 1.7, .12, STEEL); s.wide('2a2a4a', 'c8ccd0', .13); s.hair('bun', 'c8c4c0'); s.bun('c8c4c0', .075, .08, .045); s.glasses('2a2a3a', .024); s.pendant(STEEL, .16, .018, chain=STEEL, gem='9ae0ff')
def kwame(s, t):
    e = 'f0a860'; lightrobe(s, '3a1f5a', 'd8782a', e); s.drape('f0c040', '3a1f5a', s.knee, 1, True, .04); s.hair('crop', '14100e'); t.beard('14100e', .018, 1300, full=False); s.t.crown([(.03, .018), (.0, .02)], 'f0c860', 'metal'); s.earring('f0c860', .01, .02)

def sanctum(s, f):
    """The Listener's cell: a hollow in a stone of the belt, open to the dark on one side."""
    rockwall(s, -4.4, -3.6, '6a625a'); rockwall(s, 4.6, -4.4, '5a544e'); s.rock(0, 3.6, -4.8, 5.6, 1.1, 1.6, '4a4640', ROCK, 12, .25); s.lathe(-1.9, 0, -2.2, [(.5, 0), (.42, .5), (.62, .56), (.6, .64)], '7a7268', STONE, 16); [s.cyl(-2.1 + .14 * i, .64, -2.1 - .1 * (i % 2), .03, .1 + .05 * (i % 3), 'f0e4c8', PLASTER, 8) for i in range(4)]; [s.blob(-2.1 + .14 * i, .78 + .05 * (i % 3), -2.1 - .1 * (i % 2), .03, 'ffd080', GLOW, 1.6, 7) for i in range(4)]
    s.tube([(2.2, 0, -2.6), (2.3, 1.8, -2.6), (1.9, 2.5, -2.5)], .05, 'b8a060', METAL) if hasattr(s, 'tube') else s.rod((2.2, 0, -2.6), (2.1, 2.4, -2.6), .05, 'b8a060', METAL, n=8); s.blob(1.95, 2.2, -2.45, .3, 'b8a060', METAL, 1.1, 16)
    [f.rock(x, y, z, k, k * .8, k, '7a7066', ROCK, 10, .25) for x, y, z, k in ((-11, 6, -30, 3.4), (7, 9, -38, 4.2), (15, 2, -44, 6.), (-3, 13, -52, 3.), (-20, -2, -48, 7.), (3, 1, -26, 1.4))]
DO = dict(Scientist=do_esi, Artist=do_joaquin, Engineer=do_chiyo, Merchant=do_dario, Prophet=do_lucan, Statesman=do_ingrid, Admiral=do_baldric, Navigator=do_farouk)
OLD, WARM = ('b89060', 'a89070', '7a8a4a'), ('c89868', 'b89878', '6a8a4a')
# name: age, calling, body, face, dress, cloths (for their set), work, what they hold, mood, doing, lines
W = {
 'Ines Okafor': ('planetary', 'Scientist', 'f A .4 maf b9785a brown 09 1a120e 1.69 .5 .5 .85', 'cb4 lf5 lu3 O4 es2 cf2', ines, ('c8642a', 'dfe2dc', '7a9ab0'), 'inspect', [('flask', 'L', 'b8866a', 'cfe4e8', True)], 'wry', 'holding a vial of moon dust to the light', ['Four billion years, and it fits in a cup.', 'You brought me a rock. Good. Bring me nine more.', 'I asked for a drill and you sent me a flag.']),
 'Tomas Reyk': ('planetary', 'Artist', 'm C .62 ocm e8b898 grey 06 b0aca2 1.83 .46 .44 .7', 'nl5 hn4 ch5 cn2 eb4 fh2 G2', tomas, ('c03a28', '3a4a5a', 'e8e0d0'), 'paint', [('palette', 'L'), ('brush', 'R', 'c03a28')], 'grave', 'laying one red line across a black canvas', ['There is no blue here. I had to stop missing it.', 'Stand in the light. No, the other light.', 'You want it cheerful. Then paint it yourself.']),
 'Suri Vale': ('planetary', 'Artist', 'f C.5+S.5 .24 ycf bc8660 darkbrown 06 120d0c 1.65 .44 .42 1.1', 'cb3 es5 lf5 lu3 T2 cn3 nt2', suri, ('d89a5a', '2f5f6a', 'f0c8a0'), 'play', [('lyre', 'L', 'c8d0d8', .34)], 'warm', 'trying a tune under the breath, the way it sounds inside a helmet', ['Hum it. Nobody can hear you out there but you.', 'They sang it on the ice run! All nine of them!', 'Silence is a note. You keep playing over it.']),
 'Bao Lindqvist': ('planetary', 'Engineer', 'm S.55+C.45 .36 ysm e0b890 brown 07 15110f 1.74 .68 .54 1.', 'cw4 cf3 nw2 S4 ep3 lt2', bao, ('c89a30', '3a3a34', 'e07a30'), 'measure', [('wrench', 'R')], 'proud', 'sighting along a rib of a ship that used to be two other ships', ['Every bolt in it has already been to orbit once.', 'It flies. I did not say it was pretty.', 'You want it by spring. Then do not touch it.']),
 'Mara Adeyemi': ('planetary', 'Merchant', 'f A .46 maf 8f5a40 darkbrown 10 14100e 1.73 .5 .6 .95', 'cf5 lf6 lu5 lw4 nw3 R4', mara, ('6a2a4a', 'e8a030', '2f8a8a'), 'weigh', [('orb', 'L', 'c8ecff', .05, 'e8c050', .1)], 'wry', 'weighing a lump of ice as if it were a jewel', ['Of course they live on ice. They do not live on clean ice.', 'For you, a price. For your friend, the real price.', 'You taxed the wells. Now watch them dig.']),
 'Brother Anselm Oyelaran': ('planetary', 'Prophet', 'm A .58 mam 7a4a34 darkbrown 07 8a8680 1.8 .56 .58 .7', 'nw4 lf5 lu4 cf3 fh3 O3 eb3', anselm, ('6a5442', 'c8a468', '7ad0ff'), 'bless', [('beads', 'L', 'c8a468')], 'warm', 'blessing an airlock and everyone about to use it', ['It was made to be loved. Begin with the dust.', 'Come in, all of you. The air is for everyone.', 'You mined the hill they pray on. Go and tell them why.']),
 'The Listener of the Belt': ('planetary', 'Prophet', 'f S .74 mcf d8b090 grey 03 e4e0d8 1.58 .36 .36 .55', 'ch6 eb5 cb5 nt2 lt4 cn3 ep3 fn2', listener, ('7a746a', '9a9284', 'ffd080'), 'pray', [], 'grave', 'listening, eyes half shut, to nothing at all', ['Nine years. It was not silent once.', 'Sit. You are louder than you think.', 'You speak so that you need not hear.']),
 'Leila Haddad': ('planetary', 'Statesman', 'f C.8+A.2 .44 mcf d8a47c brown 04 1a1210 1.7 .46 .46 .85', 'hn3 nl3 cb4 es3 lf3 O3 et2', leila, ('1f4a44', 'e8dcc4', 'd8b868'), 'write', [('slate', 'L'), ('pen', 'R')], 'warm', 'writing down what a miner has just said, word for word', ['I did not guess what they wanted. I asked.', 'It is signed by forty domes. You are the last.', 'You promised them water before you promised me peace.']),
 'Commodore Wren Castellan': ('planetary', 'Admiral', 'm C .5 mcm e0a888 blue 06 b0783c 1.82 .66 .56 .85', 'cw5 cp4 nl3 bd3 fh2 S3 er2', wren, ('24304a', 'd8b050', 'c04a3a'), 'watch', [('telescope', 'R', 'd8b050', '1c2434')], 'stern', 'counting a convoy home, one light at a time', ['Twelve went out. Twelve came back. Next question.', 'I do not argue. I explain why I am right.', 'Send them without escort, and sign your name to it.']),
 'Yuki Marsh': ('planetary', 'Navigator', 'f S .28 ysf ecc4a0 brown 01 1a1416 1.6 .46 .42 1.05', 'cb2 cf3 cn4 O4 nu3 es3 ep2', yuki, ('c8783a', '2f8a8a', 'e0e4e2'), 'point', [('slate', 'L', '1a2028', '7ad0ff')], 'proud', 'plotting a course by the edge of a shadow', ['When the moon goes dark, turn left.', 'We are not lost. That rock is lost.', 'You drew a straight line. Nothing out here is straight.']),
 'The Pilgrim Ndiaye': ('stellar', 'Prophet', 'm A .4 yam 5f3a2a darkbrown 09 14100e 1.9 .54 .4 .75', 'cb5 lf4 lu4 nw3 nk4 cp2 D2', ndiaye, ('8a4a2a', 'd8ccb4', '2f7a8a'), 'gaze', [('staff', 'R', -1.05, .7, '6b4426', .014, '9ae0ff')], 'warm', 'walking the length of the ship again, as on every day of the voyage', ['I have walked to eleven stars. My feet know it.', 'Walk with me. We are nearly at the bow.', 'You asked how far it is. Ask who it is for.']),
 'Chancellor Ivo Strand': ('stellar', 'Statesman', 'm C .66 ocm eec4a8 ice 02 d8d4cc 1.79 .44 .52 .7', 'nl5 np3 eb5 nd4 lt4 fh3 G3', ivo, ('2a3240', '8a2a34', 'd8b868'), 'read', [('sheet', 'L')], 'grave', 'reading a letter that was eleven years on the way', ['Eleven systems. I have written to all of them today.', 'Patience is faster than a fleet. It only looks slower.', 'You answered in anger. They will read it in nine years.']),
 'Pathfinder Senna Moreau': ('stellar', 'Navigator', 'f C.7+A.3 .33 yf2 d8a07c green 07 6a2f1c 1.75 .56 .46 1.', 'cb4 cp3 lf3 lw3 nu2 T2 es2', senna, ('2f6ab0', 'e08a30', 'e4e6e4'), 'signal', [('globe', 'L', '1c2c4c', .065, 'e08a30', 'd8dce4')], 'proud', 'turning a chart of the lanes to find the one nobody has drawn', ['It was not on any map. Now it is.', 'Two jumps and a long breath. Trust me.', 'I found you a road and you built a gate across it.']),
 'The House of Osei': ('galactic', 'Merchant', 'f A .6 maf 6a4230 darkbrown 10 2a2422 1.71 .5 .64 .7', 'cf5 lf5 lu4 nw4 nd3 es2 R3', osei, ('c88a20', '1a6a4a', 'a82a2a'), 'weigh', [('orb', 'R', 'f0c860', .05, 'f0c860', .12)], 'proud', 'closing the family book, which has no red in it', ['Four hundred ports, one name, no debts.', 'My grandmother sold to yours. She paid on time.', 'You broke a contract older than your flag.']),
 'Last Prophet Ilhan': ('galactic', 'Prophet', 'm C.8+S.2 .38 ycm d0a080 green 04 3a2c26 1.84 .5 .4 .7', 'hn3 nl4 cb4 ch3 es3 O3', ilhan, ('c8b890', 'e4e0d6', 'f8e0a8'), 'bless', [('orb', 'L', 'fff0c8', .045, 'e8d8a8', .16)], 'warm', 'holding an open hand up to the web of the galaxies', ['Look at it. A hand, and still open.', 'There is no last star. There is only the next door.', 'You closed your fist around a sky.']),
 'Speaker Amina Rho': ('galactic', 'Statesman', 'f A.6+S.4 .42 yaf a8704e brown 07 17100d 1.77 .48 .46 .85', 'cb5 lf4 es4 et3 nk4 cn2 D2', amina, ('2a3a7a', 'd8a0b8', 'b8f4ff'), 'conduct', [], 'warm', 'waiting for the last of nine species to find a chair that fits', ['Sit. We had one made for you.', 'Nine languages, and we agreed on lunch. It is a start.', 'You spoke first, longest, and about yourself.']),
 'Wayfarer Juno Bright': ('galactic', 'Navigator', 'f C .5 mcf ecb898 blue 11 c8a878 1.74 .54 .46 .95', 'cb4 nl2 eb3 lw4 lt2 cw2 S2', juno, ('2f6a6a', 'd8d0c0', '9af0d0'), 'scope', [('telescope', 'R', 'c8d0d8', '2f6a6a')], 'wry', 'marking the edge of a map, and then drawing past it', ['Past the edge? There is more edge.', 'I brought the maps back. You are welcome.', 'You stayed home and corrected my spelling.']),
}
# The governors keep one dress through all three ages, as they are met only out there.
V = {
 'Halima Voss': ('planetary', 'Engineer', 'f C.6+A.4 .42 mcf b8825c brown 04 1a1210 1.72 .54 .5 .9', 'cb4 nl3 lf4 cp3 es2 S2', halima, ('d86a2a', '5a6a74', '7ad0ff'), 'point', [('slate', 'L', '1a2028', 'e8a030')], 'stern', 'sending nine docks nine different orders without looking up', ['Dock four is clear. Now it is yours.', 'On time and under load. Tell the crews, not me.', 'You idled my cranes for a parade.']),
 'Cassius Thorne': ('stellar', 'Admiral', 'm C .54 mcm d8a484 grey 03 5a5048 1.88 .74 .54 .75', 'cw6 cp5 nl4 nw2 bd3 fh2 S4', cassius, ('7a2a24', '3a4450', 'c04a30'), 'watch', [('staff', 'R', -1.05, .7, 'a8b0b8', .015, 'ff8a60')], 'stern', 'watching the dark side of the station, as every night', ['Quiet out there. I do not trust it.', 'They came, they counted our guns, they left. Good.', 'You took my pickets for a trade fair.']),
 'Ren Ishikawa': ('planetary', 'Navigator', 'm S .36 ysm e4bc94 brown 07 1a1614 1.73 .5 .44 .9', 'cf2 cn2 lf3 O4 ep3 es2 nw2', ren, ('4f7a4a', '8a6a44', 'e8dcc0'), 'pour', [('bowl', 'L', 'a06a3c', .06, '7a9a4a')], 'warm', 'watering a row of beans that has never seen a sunrise', ['Smell that. Soil. We made it ourselves.', 'Three harvests! Take a tomato. Take two.', 'You turned off the lamps to save power. They died.']),
 'Ottoline Grey': ('stellar', 'Statesman', 'f C .64 mcf ecc8b0 ice 11 c8c4c0 1.68 .42 .46 .75', 'nl4 np3 ch4 eb4 lt4 cp2 G2', ottoline, ('2a2a4a', '8a7ab0', '9ae0ff'), 'read', [('sheet', 'L')], 'wry', 'striking the fourth clause from a very long decree', ['Short laws, long peace. Sit down.', 'Nobody has sued anybody in a month. I am almost bored.', 'I read what you signed. Did you?']),
 'Kwame Solari': ('galactic', 'Merchant', 'm A .4 yam 6a4430 darkbrown 09 14100e 1.82 .58 .5 1.05', 'nw3 lf5 lu4 cb4 cw3 lw4 R2', kwame, ('d8782a', '3a1f5a', 'f0c040'), 'weigh', [('orb', 'L', 'f0a860', .05, 'f0c860', .12)], 'warm', 'closing one bargain with each hand', ['Welcome! You are early, so the price is good.', 'They came from three galaxies for this market.', 'A tax on doors? People will stop knocking.']),
}
GESTS = [('R:open nod > R:heart', 'R:palm look > R:open > R:offer', 'R:hip shake > R:point lean', 'R:heart tilt > R:open'), ('R:heart bow', 'R:point look > R:palm > R:open', 'R:cross back > R:palm shake', 'R:wide > R:heart nod'), ('R:palm nod > R:open', 'R:chin tilt > R:point > R:palm', 'R:low down > R:point lean', 'R:heart bow > R:open')]
CUE = dict(Scientist=('tap', 'study'), Artist=('wood', 'market'), Engineer=('wood', 'works'), Merchant=('coin', 'market'), Prophet=('drip', 'court'), Statesman=('page', 'court'), Admiral=('step', 'works'), Navigator=('page', 'works'))
def key_(n, p='Sp'): return p + ''.join(w[:1].upper() + w[1:] for w in n.split())
for i, (name, row) in enumerate([*W.items(), *V.items()]):
    era, call, body, face, wear, cloth, work, held, mood, doing, lines = row[:11]; a = AGE[era]; g = dict(cloth=cloth, land=(OLD, WARM)[i % 2], side=1 if i % 2 else -1); fl = FLOOR[a]; cell = wear is listener; kind = 'void' if a > 12 or cell else WHEN[a][i % 3]
    light = hour(kind, floor=[0, '5a544c', '46413a', 26, .05] if cell else [0 if a == 12 else 1, fl[0], fl[1], fl[2], fl[3]], fx=('fireflies', 24) if a == 14 else ('dust', 40)); light['fx'] = list(light['fx']); rim = {13: '9ae0ff', 14: 'b8c8ff'}.get(a); rim and light['rim'].__setitem__(2, rim)
    if cell: light['flick'] = [[-1.9, 1.1, -2., 'ffc070', 2.4, 5]]
    side, fr, rise, lens, turn, lean_ = SHOTS[(i * 2 + 1) % 5]
    add(key_(name, 'Sg' if name in V else 'Sp'), name, P(body, face, L='belly', R='rest', hd=(0, .04, .06 if i % 2 else -.05)), (lambda s, t, w=wear: (w(s, t), setattr(s, 'makeup', dict(lip='a85a50', kohl=.3) if s.L['sex'] == 'f' and not w is listener else {}))[0]), work, GESTS[i % 3], sanctum if cell else (lambda s, f, a=a, g=g, c=call: (shell_(s, f, a, g), DO[c](s, f, a, g))), light, [side if name in V else -side, fr, rise, lens, turn, lean_],
        hold=held, mood=mood, cue=CUE[call][0], air='void' if cell or a > 12 else CUE[call][1], group='warden' if name in V else 'space', age=a, lite=1, lines=lines, costume='%s dress of an invented %s' % (era.capitalize(), 'governor' if name in V else call.lower()), scene=doing.capitalize(), beat='You find %s %s.' % (name, doing), source='An invented person of an age that has not come', about=doing.capitalize() + '.', known='Invented for this game.')
