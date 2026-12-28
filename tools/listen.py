"""Mixes a theme written by tools/listen.gd into sound, with the same samples, seats and hall the game uses.
python3 tools/listen.py Cleopatra [age ...]: build/<leader>_<age>.wav, one whole cycle each, joined end to start."""
import json, os, subprocess, sys, wave
from concurrent.futures import ProcessPoolExecutor
import numpy as np
SR = 44100
def pack():
    band = {}
    for name in os.listdir('build/band'):
        band[name] = {}
        for f in os.listdir('build/band/' + name):
            a, b = f[:-4].rsplit('_', 1); x = np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', f'build/band/{name}/{f}', '-f', 'f32le', '-'], capture_output=True).stdout, '<f4')
            band[name][a if name == 'kit' else int(a)] = (x, float(b))
    return band
def mix(args):
    who, age = args; band = np.load('build/band.npy', allow_pickle=True).item(); song = json.load(open(f'build/anthem_{who}_{age}.json')); n = int(song['length'] * SR); dry = np.zeros((2, n), np.float32); parts = {}
    for t, long, name, note, db, slide, rise, tail, *_ in song['notes']:
        kit = name in band['kit']; pan = song['pans'][int(song['seats'].get(name, 2))]
        if kit: x, extra = band['kit'][name]; rate = 32000 / SR; db += extra; count = int(len(x) / rate) - 2; pos = np.arange(count) * rate; env = np.ones(count, np.float32)
        else:
            pack = band[name]; key = min(pack, key=lambda k: abs(k - note)); x, back = pack[key]; rate = 32000 / SR * 2 ** ((note - key) / 12); count = int((long + tail) * SR); pos = np.arange(count) * rate
            if slide: g = np.clip(np.arange(count) / (.09 * SR), 0, 1); pos = np.cumsum(rate * 2 ** (slide * (1 - g) / 12))
            if back:
                a = int(back * 32000); over = pos >= len(x) - 1; pos[over] = a + (pos[over] - a) % (len(x) - 1 - a)
            else: count = min(count, int(np.searchsorted(pos, len(x) - 1))); pos = pos[:count]
            env = np.ones(count, np.float32); hold = int(long * SR)
            if count > hold: env[hold:] = np.clip(1 - np.arange(count - hold) / (tail * SR), 0, 1) ** 2
            if rise: r = min(int(rise * SR), count); env[:r] *= np.linspace(.1, 1, r)
        s = np.interp(pos, np.arange(len(x)), x).astype(np.float32) * env * 10 ** (db / 20); parts[name] = parts.get(name, 0) + float((s ** 2).sum()); i = int(t * SR) % n
        while len(s):
            c = min(len(s), n - i); dry[0, i:i + c] += s[:c] * min(1, 1 - pan); dry[1, i:i + c] += s[:c] * min(1, 1 + pan); s = s[c:]; i = 0
    h = np.fromfile('build/hall.f32', '<f4').reshape(-1, 2).T * 2; k = int(np.argmax(np.abs(h[0]) > .01)); h = h[:, k:]
    wet = np.stack([np.fft.irfft(np.fft.rfft(dry[c]) * np.fft.rfft(np.pad(h[c], (0, max(0, n - h.shape[1])))[:n]), n) for c in (0, 1)]).astype('<f4')
    wet.T.tofile(f'build/{who}_{age}.f32'); eight = int(song['section'] * SR)
    level = [20 * np.log10(np.sqrt((wet[:, i * eight:(i + 1) * eight] ** 2).mean()) + 1e-9) for i in range(len(song['order']))]; top = sum(parts.values())
    return f"{age:2d} peak {np.abs(wet).max():.2f} sections {' '.join(f'{v:.0f}' for v in level)}  " + ' '.join(f'{k}:{10 * np.log10(v / top):.0f}' for k, v in sorted(parts.items(), key=lambda p: -p[1])[:14])
if __name__ == '__main__':
    who = sys.argv[1]; ages = [int(a) for a in sys.argv[2:]] or range(15); (os.path.exists('build/band.npy') or np.save('build/band.npy', pack(), allow_pickle=True))
    with ProcessPoolExecutor(4) as ex:
        for r in ex.map(mix, [(who, a) for a in ages]): print(r)
