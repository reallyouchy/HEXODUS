"""One file with a taste of many themes: half the tune in the Late Middle age, then half the triumph in the Information age.
python3 tools/medley.py <file.mp3> <leader ...>, after tools/listen.gd -- compare <leader ...>."""
import json, os, sys
from concurrent.futures import ProcessPoolExecutor
import numpy as np
import listen
SR = 44100
def taste(who):
    out = []
    for age, section in ((8, 1), (11, 6)):
        song = json.load(open(f'build/anthem_{who}_{age}.json')); start = song['order'].index(section) * song['section'] - .03; long = song['section'] / 2; tail = 1.5
        song['notes'] = [[n[0] - start] + n[1:] for n in song['notes'] if start <= n[0] < start + long - .02]
        for n in song['notes']: n[1] = min(n[1], long - n[0])
        song['length'] = long + tail; song['order'] = [0]; song['section'] = long + tail; name = f'taste{who}'
        json.dump(song, open(f'build/anthem_{name}_{age}.json', 'w')); listen.mix((name, age)); x = np.fromfile(f'build/{name}_{age}.f32', '<f4').reshape(-1, 2).copy(); out.append(x)
        for f in (f'build/anthem_{name}_{age}.json', f'build/{name}_{age}.f32'): os.remove(f)
    a, b = out; t = int(1.5 * SR); y = np.zeros((len(a) + len(b) - t + SR // 3, 2), np.float32); a[-t:] *= np.linspace(1, 0, t)[:, None]; b[-t:] *= np.linspace(1, 0, t)[:, None]; y[:len(a)] += a; y[len(a) - t:len(a) - t + len(b)] += b
    return y
if __name__ == '__main__':
    out, who = sys.argv[1], sys.argv[2:]; at = 0; parts = []
    with ProcessPoolExecutor(4) as ex:
        for w, y in zip(who, ex.map(taste, who)): print(f'{int(at // 60)}:{int(at % 60):02d} {w}', flush=True); at += len(y) / SR; parts.append(y)
    sys.argv = ['', 'HEXODUS', os.path.dirname(out), '-']
    import subprocess
    x = np.concatenate(parts) * 10 ** (-3 / 20); a = np.abs(x); x = np.where(a > .8, np.sign(x) * (.8 + .19 * np.tanh((a - .8) / .19)), x).astype('<f4')
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'libmp3lame', '-b:a', '160k', '-metadata', 'title=HEXODUS leaders', out], input=x.tobytes(), check=True)
