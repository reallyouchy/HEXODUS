"""Where two notes a half step (or its octaves) apart sound together for long, by pair of instruments: python3 tools/clashes.py Cleopatra 14"""
import json, sys
from collections import Counter
who, age = sys.argv[1], sys.argv[2]; song = json.load(open(f'build/anthem_{who}_{age}.json')); kit = 'tek ka dum riq zill taiko tom crash gong swell snare bass_drum e_kick e_clap e_hat e_open'.split()
notes = [(n[0], n[0] + n[1], n[2], round(n[3]), n[4]) for n in song['notes'] if n[2] not in kit and n[1] > .25]; seen = Counter(); where = Counter(); total = 0; sec = song['length'] / 8
for i, a in enumerate(notes):
    for b in notes[i + 1:]:
        if b[0] >= a[1]: break
        over = min(a[1], b[1]) - b[0]
        if over > .3 and abs(a[3] - b[3]) % 12 in (1, 11) and min(a[4], b[4]) > -19: total += over; seen[' '.join(sorted((a[2], b[2])))] += over; where[f"{int(b[0] // sec)}.{int(b[0] % sec / sec * 8)}"] += over
print(who, age, f'{total:.0f}s', [(k, round(v, 1)) for k, v in seen.most_common(14)]); print('  ', [(k, round(v, 1)) for k, v in where.most_common(16)])
