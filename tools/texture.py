"""How many instruments are heard in every two bars of the cycle, section by section, against all the age has: python3 tools/texture.py Cleopatra"""
import json, sys
for age in range(15):
    song = json.load(open(f'build/anthem_{sys.argv[1]}_{age}.json')); two = song['section'] / 4; many = len(song['order']); heard = [set() for _ in range(many * 4)]
    for n in song['notes']:
        for i in range(int((n[0] + .1) // two), int((n[0] + max(n[1] - .1, .1)) // two) + 1): heard[i % (many * 4)].add(n[2])
    every = len(set().union(*heard)); print(f'{age:2d} of {every:2d}: ' + ' | '.join(' '.join(f'{len(h):2d}' for h in heard[s * 4:s * 4 + 4]) for s in range(many)))
