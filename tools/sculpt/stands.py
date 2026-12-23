"""What the pieces stand on. The top of each is at height zero."""
from kit import *

@piece
def stand_altar():
    # A holy table: dark carved wood, a white cloth with a gold border, a candle at either end.
    s = Piece((-2.0, -1.7, -1.05), (2.0, .62, 1.05), .017); W = '4a2a18 satin'; G = 'dca93f gold'; L = 'd2c8b4'
    s.box((0, -.08, 0), (1.85, .06, .92), W, r=.02); s.box((0, -.85, 0), (1.6, .7, .74), '3d2214 satin', r=.03); s.box((0, -1.6, 0), (1.75, .08, .86), W, r=.02)
    for i in range(5):
        x = (i - 2) * .62
        for q in (-1, 1): s.rod((x + q * .2, -1.4, .75), (x + q * .2, -.62, .75), .028, G)
        s.tube([(x + .2 * np.cos(t), -.62 + .26 * np.sin(t), .75) for t in np.linspace(0, np.pi, 12)], .028, G); s.box((x, -1.0, .74), (.17, .38, .02), '7a1f2a', r=.01); s.ring((x, -.95, .765), .085, .014, G); s.ball((x, -.95, .77), (.03, .03, .02), G)
    def cloth(x, y, z):
        f = .02 * np.sin(x * 13) * smooth(-.05, -.5, y) ; side = np.maximum(np.maximum(np.abs(x) - 1.3, np.abs(z - (.955 + f)) - .014), np.maximum(y - .012, -.52 - .05 * np.cos(x * 6) - y)); top = np.maximum(np.maximum(np.abs(x) - 1.3, np.abs(z) - .96), np.abs(y + .004) - .014); return np.minimum(side, top) * .8
    s.put(cloth, (-1.32, -.62, -1), (1.32, .03, 1.0), L)
    s.coat(lambda x, y, z, n, c, ao: np.where(((z > .9) & (np.abs(y + .42) < .03) & (np.abs(x) < 1.31))[:, None], tint(G), c))
    for x in np.linspace(-1.25, 1.25, 41): s.rod((x, -.54 - .05 * np.cos(x * 6), .955), (x, -.62 - .05 * np.cos(x * 6), .955), .012, G)
    s.box((0, -.27, .975), (.018, .1, .01), G, .01); s.box((0, -.24, .975), (.07, .018, .01), G, .01)
    for x in (-1.6, 1.6): s.lathe([(.12, 0), (.13, .02), (.06, .05), (.035, .09), (.05, .13), (.03, .17), (.045, .21), (.09, .23), (.09, .25)], G, p=(x, -.02, .2)); s.rod((x, .22, .2), (x, .48, .2), .04, 'f4ecd6 satin'); s.tube([(x, .5, .2), (x, .54, .2), (x, .59, .2)], [.012, .022, .004], 'ffd070')
    s.patina(.14, 4, 3, '22120a', .5); return s, 30000

@piece
def stand_museum():
    # A gallery plinth: stepped stone, a felt top, a brass label and a rail of small lamps.
    s = Piece((-1.7, -1.7, -1.7), (1.7, .05, 1.7), .021); B = 'c79d4b gold'
    s.lathe([(1.5, -.1), (1.52, -.08), (1.52, -.02), (1.5, 0)], '2f3a3e satin'); s.lathe([(1.4, -.012), (1.4, .002)], '123236')
    s.ring((0, -.1, 0), 1.5, .022, B, turn=(90, 0, 0)); s.lathe([(1.36, -1.55), (1.36, -.12)], '8f8c86 satin'); s.lathe([(1.48, -1.68), (1.48, -1.56), (1.4, -1.52)], '2f3a3e satin')
    for i in range(24): a = i * TAU / 24; s.box((1.365 * np.sin(a), -.85, 1.365 * np.cos(a)), (.012, .6, .012), '5f5d59', turn=(0, np.degrees(a), 0))
    with s.at((0, -.5, 1.4), (-14, 0, 0)):
        s.box((0, 0, .02), (.5, .2, .025), B, r=.015)
        for y, w in ((.09, .3), (.02, .38), (-.04, .36), (-.1, .22)): s.box((0, y, .048), (w, .014, .006), '4a3512')
    s.patina(.08, 4, 3, '1a1d20', .4); return s, 16000

@piece
def stand_column():
    # An Ionic column of Pentelic marble: fluted shaft, egg and dart, two pairs of scrolls.
    s = Piece((-1.15, -1.95, -.95), (1.15, .05, .95), .0145); M = 'e6dfd0 satin'
    s.box((0, -.05, 0), (.98, .05, .72), M, r=.025); s.box((0, -.135, 0), (.88, .035, .64), M, r=.02)
    def shaft(x, y, z): a = np.arctan2(z, x); r = np.hypot(x, z); return (r - (.6 + .03 * smooth(-.6, -1.9, y)) + .034 * np.abs(np.sin(a * 12)) ** .7) * .75
    s.put(lambda x, y, z: np.maximum(shaft(x, y, z), np.maximum(y + .5, -1.95 - y)), (-.7, -1.95, -.7), (.7, -.5, .7), M)
    s.lathe([(.6, -.52), (.63, -.48), (.6, -.45), (.66, -.38), (.68, -.3)], M)
    for i in range(24): a = i * TAU / 24; s.ball((.65 * np.cos(a), -.37, .65 * np.sin(a)), (.05, .07, .05), M, .008); s.rod((.67 * np.cos(a + .13), -.32, .67 * np.sin(a + .13)), (.64 * np.cos(a + .13), -.44, .64 * np.sin(a + .13)), .012, M, .005, .003)
    s.box((0, -.25, 0), (.86, .1, .58), M, r=.05)
    for q in (-1, 1):
        s.rod((q * .8, -.4, -.6), (q * .8, -.4, .6), .2, M, .03)
        for z in (-.62, .62):
            pts = [(q * (.8 + (.25 - .035 * t) * np.sin(t)), -.4 + (.25 - .035 * t) * np.cos(t), z) for t in np.linspace(0, 6.9, 60)]; s.tube([(0, -.15, z), *pts], .026, M, .008); s.ball((q * .8, -.4, z), .045, M, .005)
    s.rough(.004, 5); s.patina(.12, 3, 4, '6f6552', .55); return s, 26000
