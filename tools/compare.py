"""Holds every theme against the others: loudness, length, parts at once, notes that grate and tunes too alike. After tools/listen.gd -- <every leader>:
python3 tools/compare.py. A star marks what stands out from the rest."""
import glob, json, os, re, sys
from concurrent.futures import ProcessPoolExecutor
import numpy as np
AGES = (0, 5, 8, 11, 14)
def power():
    import listen
    out = {}
    for name, notes in listen.pack().items():
        for k, (x, extra) in notes.items(): out[f'{name}/{k}'] = (float((x[:32000] ** 2).mean()) if name != 'kit' else float((x ** 2).sum() / 32000), extra, len(x) / 32000)
    json.dump(out, open('build/power.json', 'w'))
def look(who):
    P = json.load(open('build/power.json')); keys = {}
    for k in P: a, b = k.split('/'); keys.setdefault(a, []).append(b)
    row = [who]
    for age in AGES:
        song = json.load(open(f'build/anthem_{who}_{age}.json')); sec = song['section']; many = len(song['order']); e = np.zeros(many); heard = [set() for _ in range(many * 4)]; tune = []
        for n in song['notes']:
            t, long, name, note, db = n[:5]; s = min(int(t / sec), many - 1)
            if name in keys['kit']: p, extra, _ = P['kit/' + name]; e[s] += p * 10 ** ((db + extra) / 10)
            else:
                k = min(keys[name], key=lambda q: abs(int(q) - note)); p, back, size = P[f'{name}/{k}']; e[s] += p * 10 ** (db / 10) * (long + .2 if back else min(long + .2, 1)); 
                if long > .3 and db > -19: tune.append((t, t + long, round(note)))
            heard[min(int((t + .1) / sec * 4), many * 4 - 1)].add(name)
        tune.sort(); grate = 0
        for i, a in enumerate(tune):
            for b in tune[i + 1:]:
                if b[0] >= a[1]: break
                if abs(a[2] - b[2]) % 12 in (1, 11): grate += max(0, min(a[1], b[1]) - b[0] - .3)
        lv = 10 * np.log10(e / sec + 1e-9); row += [round(10 * np.log10(e.sum() / song['length'] + 1e-9), 1), round(float(lv.max() - lv.min()), 1), max(map(len, heard)), round(float(np.median([len(h) for h in heard]))), round(grate / song['length'], 2)]
    return row + [round(song['length'])]
if __name__ == '__main__':
    sys.path.insert(0, 'tools'); os.path.exists('build/power.json') or power()
    names = sorted({re.match(r'build/anthem_(.+)_\d+\.json', f)[1] for f in glob.glob('build/anthem_*_14.json')} - {'T'})
    with ProcessPoolExecutor(4) as ex: rows = list(ex.map(look, names))
    M = np.array([r[1:] for r in rows], float); mid = np.median(M, 0)
    for j, a in enumerate(AGES):
        print(f'age {a}: median loudness {mid[j * 5]:.1f}, span {mid[j * 5 + 1]:.1f}, most at once {mid[j * 5 + 2]:.0f}, usual {mid[j * 5 + 3]:.0f}, grating {mid[j * 5 + 4]:.2f} | standing out:', '  '.join(f"{r[0]} {'/'.join(str(v) for v in r[1 + j * 5:6 + j * 5])}" for r, m in zip(rows, M) if abs(m[j * 5] - mid[j * 5]) > 2.5 or m[j * 5 + 1] > mid[j * 5 + 1] + 5 or m[j * 5 + 4] > max(.35, mid[j * 5 + 4] * 2)))
    print('lengths', int(M[:, -1].min()), 'to', int(M[:, -1].max()))
    book = {}
    for f in ('src/anthem_book.gd', 'src/anthem_book_2.gd', 'src/anthem_book_3.gd'):
        if os.path.exists(f):
            for k, a, b in re.findall(r'"(\w+)": \{\s*"root".*?"a": "(.*?)",\s*"b": "(.*?)"\}', open(f).read(), re.S): book[k] = [(int(w[0]) + 7 * (w.count("'") - w.count(','))) for w in a.replace('|', '').split() if w[0] != '-'][:14]
    from difflib import SequenceMatcher
    N = list(book); near = sorted(((SequenceMatcher(None, book[a], book[b]).ratio(), a, b) for i, a in enumerate(N) for b in N[i + 1:]), reverse=True); print(len(N), 'tunes; most alike', [(round(r, 2), a, b) for r, a, b in near[:8]])
