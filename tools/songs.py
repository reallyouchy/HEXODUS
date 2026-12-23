"""The tunes of the great musical works, played from their scores. All of them are in the public domain.
Run from the project root: python3 tools/songs.py [name ...]"""
import sys, os
import numpy as np
sys.path.insert(0, os.path.dirname(__file__))
import music as M
SR = M.SR

def tone(f, n): return np.arange(n) / SR
def piano(f, dur):
    n = int((dur + .5) * SR); t = tone(f, n); d = 2.2 + f / 500
    x = sum(a * np.sin(2 * np.pi * f * k * (1 + .0004 * k * k) * t) * np.exp(-t * d * (.6 + .3 * k)) for k, a in ((1, 1), (2, .5), (3, .28), (4, .16), (5, .09), (6, .05)))
    r = int(.35 * SR); x[-r:] *= np.linspace(1, 0, r); x[:60] *= np.linspace(0, 1, 60); return x
def organ(f, dur):
    n = int((dur + .12) * SR); t = tone(f, n)
    x = sum(a * np.sin(2 * np.pi * f * k * t + .3 * k) for k, a in ((.5, .35), (1, 1), (2, .7), (3, .35), (4, .5), (6, .18), (8, .25)) if f * k < SR * .45)
    return x * .5 * M.env(n, .02, .02, .95, .1)
def strings(f, dur): return M.strings(f, dur, 3400)
def low(f, dur): return M.strings(f, dur, 1900)
def pluck(f, dur):
    n = int(.5 * SR); t = tone(f, n); return sum(np.sin(2 * np.pi * f * k * t) / k ** 1.4 * np.exp(-t * (9 + 4 * k)) for k in range(1, 6))
def celesta(f, dur):
    n = int(1.4 * SR); t = tone(f, n); return (np.sin(2 * np.pi * f * t) * np.exp(-t * 4) + .35 * np.sin(2 * np.pi * f * 4 * t) * np.exp(-t * 11) + .1 * np.sin(2 * np.pi * f * 2 * t) * np.exp(-t * 6)) * .8
def oboe(f, dur):
    n = int((dur + .1) * SR); t = tone(f, n); v = 2 * np.pi * np.cumsum(f * (1 + .005 * np.sin(2 * np.pi * 5.2 * t) * np.minimum(1, t * 3))) / SR
    x = sum(a * np.sin(k * v) for k, a in ((1, .5), (2, .8), (3, 1), (4, .6), (5, .35), (6, .2), (7, .12)) if f * k < SR * .45)
    return x * .42 * M.env(n, .04, .1, .85, .1)

def render(name, parts, beat, mix=.25, gain=.75):
    """parts: [voice, volume, [(when, length, note or notes)]] in beats."""
    end = max(at + d for _, _, notes in parts for at, d, _ in notes) * beat + 1.2
    x = np.zeros(int(end * SR) + SR)
    for voice, vol, notes in parts:
        for at, d, ns in notes:
            for m in (ns if isinstance(ns, (tuple, list)) else (ns,)):
                s = voice(M.hz(m), max(.1, d * beat)) * vol; i = int(at * beat * SR); n = min(len(s), len(x) - i); x[i:i + n] += s[:n]
    x = M.reverb(x, 2.2, mix); f = int(1.2 * SR); x[-f:] *= np.linspace(1, 0, f)
    M.write(name, M.master(x, gain))

def line(at, seq):
    """[(note or None, length), ...] laid end to end."""
    out = []
    for m, d in seq:
        if m is not None: out.append((at, d, m))
        at += d
    return out
def arp(at, notes, step=1, hold=2.2): return [(at + i * step, hold, m) for i, m in enumerate(notes)]

def elise():
    am, e = (45, 52, 57), (40, 52, 56); head = [(76, 1), (75, 1), (76, 1), (75, 1), (76, 1), (71, 1), (74, 1), (72, 1)]
    a = head + [(69, 3), (60, 1), (64, 1), (69, 1), (71, 3), (64, 1), (68, 1), (71, 1), (72, 3), (64, 1)] + head + [(69, 3), (60, 1), (64, 1), (69, 1), (71, 3), (64, 1), (72, 1), (71, 1), (69, 3)]
    b = [(71, 1), (72, 1), (74, 1), (76, 3), (67, 1), (77, 1), (76, 1), (74, 3), (65, 1), (76, 1), (74, 1), (72, 3), (64, 1), (74, 1), (72, 1), (71, 3), (64, 1), (76, 1), (64, 1)]
    c = head + [(69, 3), (60, 1), (64, 1), (69, 1), (71, 3), (64, 1), (72, 1), (71, 1), (69, 5)]
    lh = [(8, am), (14, e), (20, am), (32, am), (38, e), (44, am), (50, (48, 55, 60)), (56, (43, 55, 59)), (62, am), (68, (40, 52, 64))]
    t = 47 + sum(d for _, d in b); lh += [(t + 8, am), (t + 14, e), (t + 20, am)]
    render('work_elise', [(piano, .8, line(0, a) + line(47, b) + line(t, c)), (piano, .55, [n for at, ch in lh for n in arp(at, ch)])], .19, .22)

def fifth():
    q = []
    def motif(at, m, end, hold, octaves=(0,)):
        for o in octaves: q.extend([(at + i, .8, m + o) for i in (1, 2, 3)] + [(at + 4, hold, end + o)])
    motif(0, 67, 63, 5, (0, -12, -24)); motif(10, 65, 62, 8, (0, -12, -24))
    t = 22
    for low_, mid, top, a, b, c in ((67, 68, 75, 63, 67, 72), (67, 68, 77, 62, 67, 74)):
        motif(t, low_, a, 11, (0, -12)); motif(t + 4, mid, b, 7); motif(t + 8, top, c, 4); t += 16
    q += line(t + 1, [(79, 1), (79, 1), (77, 1), (75, 4), (None, 1), (79, 1), (79, 1), (77, 1), (75, 4), (None, 1), (79, 1), (79, 1), (77, 1), (75, 2), (72, 2)])
    q += [(t + 4, 4, (48, 60)), (t + 12, 4, (48, 60)), (t + 20, 2, (48, 60)), (t + 22, 2, (44, 56)), (t + 24, 9, (43, 55, 62, 71, 79))]
    render('work_fifth', [(strings, .5, q)], .17, .3)

def nacht():
    t = [(67, 1), (None, .5), (62, .5), (67, 1), (None, .5), (62, .5), (67, .5), (62, .5), (67, .5), (71, .5), (74, 1), (None, 1), (72, 1), (None, .5), (69, .5), (72, 1), (None, .5), (69, .5), (72, .5), (69, .5), (66, .5), (69, .5), (62, 1), (None, 1)]
    m = [(67, .5), (None, .5), (67, 1.5), (71, .5), (69, .5), (67, .5), (67, .5), (66, .5), (66, 1.5), (69, .5), (72, .5), (66, .5), (69, .5), (67, .5), (67, 1.5), (71, .5), (69, .5), (67, .5), (67, .5), (66, .5), (66, 1), (74, 1), (74, 1), (67, 3)]
    bass = [(16 + i * .5, .4, 55 if (i // 8) % 2 == 0 else 54) for i in range(32)]; inner = [(16 + i * .5, .4, (59, 62) if (i // 8) % 2 == 0 else (60, 62)) for i in range(32)]
    render('work_nacht', [(strings, .55, line(0, t) + line(16, m)), (strings, .3, [(a, d, n - 12) for a, d, n in line(0, t)] + inner), (low, .4, bass + [(32, 3, (43, 55))])], .42, .25)

def turca():
    r = [(71, 1), (69, 1), (68, 1), (69, 1), (72, 2), (None, 2), (74, 1), (72, 1), (71, 1), (72, 1), (76, 2), (None, 2), (77, 1), (76, 1), (75, 1), (76, 1), (83, 1), (81, 1), (80, 1), (81, 1), (83, 1), (81, 1), (80, 1), (81, 1), (84, 4), (81, 2), (84, 2)]
    e = [((79, 83), 2), ((78, 81), 2), ((76, 79), 2), ((78, 81), 2)] * 2 + [((79, 83), 2), ((78, 81), 2), ((76, 79), 2), ((75, 78), 2), (76, 4)]
    one = line(0, r) + line(36, e); l = []
    for b in range(4): l += [(4 + b * 8, 1.6, 57)] + [(4 + b * 8 + i, 1.4, (60, 64)) for i in (2, 4, 6)]
    for b in range(2): l += [(36 + b * 8, 1.6, 52)] + [(36 + b * 8 + i, 1.4, (55, 59)) for i in (2, 4, 6)]
    l += [(52, 1.6, 48), (54, 1.6, 45), (56, 1.6, 47), (58, 1.6, 47), (60, 3, (40, 52))]
    render('work_turca', [(piano, .7, one + [(a + 64, d, n) for a, d, n in one]), (piano, .45, l + [(a + 64, d, n) for a, d, n in l])], .115, .15)

def spring():
    a = [(76, 1), (80, 1), (80, 1), (80, 1), (78, .5), (76, .5), (83, 3), (83, .5), (81, .5), (80, 1), (80, 1), (80, 1), (78, .5), (76, .5), (83, 3), (83, .5), (81, .5), (80, 1), (81, .5), (83, .5), (81, 1), (80, 1), (78, 1), (75, 1), (71, 1)]
    n = sum(d for _, d in a); lh = []
    for s in (0, n): lh += [(s + 1 + i, .8, (52 if i < 16 or i > 19 else 47, 64, 68) if i < 18 else (47, 63, 66)) for i in range(int(n - 1))]
    end = line(2 * n, [(76, 1), (80, 1), (78, 1), (76, 4)])
    render('work_spring', [(strings, .55, line(0, a)), (strings, .3, line(n, a)), (strings, .55, end), (low, .22, lh + [(2 * n + 2, 1, (47, 63, 66)), (2 * n + 3, 4, (40, 52, 64, 68))])], .27, .25)

def toccata():
    q = []
    for at, o in ((0, 0), (17, -12)): q += [(at + a, d, (m + o, m + o - 12)) for a, d, m in line(0, [(81, .5), (79, .5), (81, 5), (None, 1), (79, .5), (77, .5), (76, .5), (74, .5), (73, 1.6), (74, 4)])]
    q += [(a, d, (m - 24, m - 36)) for a, d, m in line(34, [(81, .5), (79, .5), (81, 5), (None, 1), (79, .5), (77, .5), (76, .5), (74, .5), (73, 1.6), (74, 3)])]
    q += [(49, 14, (38, 26))] + [(50 + i * 1.1, 8 - i * 1.1, m) for i, m in enumerate((49, 52, 55, 58, 61, 64))] + [(58.5, 1.5, (62, 57, 65)), (60, 6, (50, 57, 62, 66)), (60, 6, (38, 26))]
    render('work_toccata', [(organ, .5, q)], .27, .5)

def nocturne():
    m = [(70, 1), (79, 4), (77, 1), (79, 1), (77, 3), (75, 2), (70, 1), (79, 2), (72, 1), (84, 2), (79, 1), (82, 3), (80, 2), (79, 1), (77, 3), (79, 2), (74, 1), (75, 3), (72, 3), (70, 1), (86, 1), (84, 1), (82, .5), (80, .5), (79, .5), (80, .5), (72, .5), (74, .5), (75, 5)]
    ch = [(39, (55, 63), (58, 67)), (39, (55, 63), (58, 67)), (38, (56, 62), (58, 65)), (39, (55, 63), (58, 67)), (40, (55, 60), (58, 64)), (36, (55, 60), (58, 64)), (41, (56, 60), (60, 65)), (41, (56, 60), (60, 65)),
          (34, (56, 62), (58, 65)), (43, (55, 59), (59, 65)), (36, (55, 60), (60, 63)), (45, (54, 60), (60, 63)), (34, (56, 62), (58, 65)), (34, (56, 62), (58, 65)), (39, (55, 63), (58, 67)), (39, (55, 63), (58, 67))]
    render('work_nocturne', [(piano, .85, line(0, m)), (piano, .38, [(1 + i * 3 + j, 1.6, c[j]) for i, c in enumerate(ch) for j in range(3)])], .34, .32)

def swan():
    a = [(78, 4), (71, 1), (73, 1), (74, 1), (76, 1), (78, 3), (74, 1), (78, 3), (74, 1), (78, 3), (71, 1), (74, 1), (71, 1), (67, 1), (74, 1), (71, 7), (None, 1)]
    bar = [(59, 62, 66), (59, 62, 66), (59, 62, 66), (59, 62, 66), (59, 62, 66), (55, 59, 62), (59, 62, 66), (59, 62, 66)]
    pad = [(s * 32 + i * 4, 4, c) for s in (0, 1) for i, c in enumerate(bar)]; harp = [(s * 32 + i * 4 + k * .5, 2, (c[0] - 12, c[0], c[1], c[2], c[0] + 12, c[2], c[1], c[0])[k]) for s in (0, 1) for i, c in enumerate(bar) for k in range(8)]
    render('work_swan', [(oboe, .7, line(0, a)), (strings, .5, line(32, a) + [(x, d, n - 12) for x, d, n in line(32, a)]), (strings, .14, pad), (pluck, .3, harp), (low, .3, [(32 + i * 8, 7, 35) for i in range(4)])], .27, .4)

def plum():
    m = [(91, .5), (88, .5), (91, 1), (90, 1), (87, 1), (88, 1), (86, .5), (86, .5), (86, 1), (85, .5), (85, .5), (85, 1), (84, .5), (84, .5), (84, 1), (83, .5), (88, .5), (84, .5), (88, .5), (83, 1)]
    n = sum(d for _, d in m); intro = [(i * 1.0, .4, 52 if i % 2 == 0 else (55, 59)) for i in range(8)]
    bass = intro + [(8 + i, .4, 52 if i % 2 == 0 else (55, 59, 64)) for i in range(int(2 * n) + 2)]
    render('work_plum', [(celesta, .8, line(7, m) + line(7 + n + 2, [(a - 0, b) for a, b in m]) + [(7 + 2 * n + 3, 2, (76, 88))]), (pluck, .5, bass)], .33, .3)

def clair():
    t = [(2, 7, (77, 80)), (9, 5, (73, 77)), (14, 1, (72, 75)), (15, 1, (73, 77)), (16, 8, (72, 75)), (24, 1, (70, 73)), (25, 1, (72, 75)), (26, 1, (70, 73)), (27, 2, (73, 77)), (29, 5, (70, 73)), (34, 1, (68, 72)), (35, 1, (70, 73)), (36, 7, (68, 72)), (43, 1, (66, 70)), (44, 1, (68, 72)), (45, 1, (66, 70)), (46, 2, (70, 73)), (48, 2, (66, 70)), (50, 9, (65, 68)), (59, 8, (68, 73, 77, 80))]
    l = [(0, 9, (53, 56)), (9, 9, (52, 55, 58)), (18, 9, (51, 56, 60)), (27, 9, (50, 53, 59)), (36, 9, (49, 53, 56)), (45, 6, (48, 51, 54)), (51, 8, (49, 53, 56)), (59, 8, (37, 49, 56))]
    render('work_clair', [(piano, .7, t), (piano, .45, l)], .36, .45)

def entertainer():
    head = [(62, 1), (63, 1), (64, 1), (72, 2), (64, 1), (72, 2), (64, 1), (72, 6)]
    m = head + [((72, 84), 1), ((74, 86), 1), ((75, 87), 1), ((76, 88), 1), ((72, 84), 1), ((74, 86), 1), ((76, 88), 2), ((71, 83), 1), ((74, 86), 2), ((72, 84), 6)] + head + [(None, 1), ((69, 81), 1), ((67, 79), 1), ((66, 78), 1), ((69, 81), 1), ((72, 84), 1), ((76, 88), 2), ((74, 86), 1), ((72, 84), 1), ((69, 81), 1), ((74, 86), 6)]
    c, f, g, d7 = (48, (55, 60, 64)), (41, (57, 60, 65)), (43, (55, 59, 65)), (50, (57, 60, 66)); l = []
    for i, b in enumerate([c, c, f, f, c, g, c, c, c, c, f, f, d7, d7, g, g]): l += [(2 + i * 4, 1.6, (b[0], b[0] - 12)), (4 + i * 4, 1.4, b[1])]
    render('work_entertainer', [(piano, .75, line(0, m)), (piano, .38, l), (piano, .7, [(66, 2, (48, 60, 64, 67, 72))])], .16, .14)

if __name__ == '__main__':
    every = dict(elise=elise, fifth=fifth, nacht=nacht, turca=turca, spring=spring, toccata=toccata, nocturne=nocturne, swan=swan, plum=plum, clair=clair, entertainer=entertainer)
    for k in sys.argv[1:] or every: every[k](); print(k)
