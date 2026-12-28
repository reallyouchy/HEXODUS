"""Turns the ages mixed by tools/listen.py into files to listen to. python3 tools/reel.py Cleopatra <folder> 11 12: one file an age, the whole cycle.
python3 tools/reel.py Cleopatra <folder>: all fifteen ages in two files.
<leader>-15-ages-short.mp3: the tune and the triumph of every age. <leader>-15-ages-full.mp3: the whole cycle of every age, which runs into the next as it does in the game."""
import subprocess, sys
import numpy as np
SR = 44100; who, out = sys.argv[1], sys.argv[2]
AGES = ["Old Stone", "Middle Stone", "New Stone", "Copper", "Bronze", "Iron", "Early Middle", "High Middle", "Late Middle", "Early Modern", "Industrial", "Information", "Planetary", "Stellar", "Galactic"]
def ease(x):
    x = x * 10 ** (-3 / 20); a = np.abs(x); return np.where(a > .8, np.sign(x) * (.8 + .19 * np.tanh((a - .8) / .19)), x)
def save(name, x):
    subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ar', str(SR), '-ac', '2', '-i', '-', '-c:a', 'libmp3lame', '-b:a', '160k', '-metadata', f'title={who}, all fifteen ages', '-metadata', 'album=HEXODUS', f'{out}/{name}.mp3'], input=ease(x).astype('<f4').tobytes(), check=True)
if len(sys.argv) > 3:
    # The cycle, then the first bars again as they follow in the game, let go slowly so that the join can be heard.
    for a in map(int, sys.argv[3:]):
        x = np.fromfile(f'build/{who}_{a}.f32', '<f4').reshape(-1, 2); more = x[:12 * SR] * np.concatenate([np.ones(5 * SR), np.linspace(1, 0, 7 * SR) ** 1.5])[:, None]
        save(f'{who}-{a + 1}-{AGES[a].replace(" ", "-")}', np.concatenate([x, more]))
    sys.exit()
songs = [np.fromfile(f'build/{who}_{a}.f32', '<f4').reshape(-1, 2) for a in range(15)]
stamp = lambda n: f'{int(n / SR // 60)}:{int(n / SR % 60):02d}'
def window(n, i, o):
    w = np.ones(n, np.float32); w[:i] = np.linspace(0, 1, i) ** .5; w[-o:] = np.linspace(1, 0, o); return w[:, None]
fade = int(.12 * SR); gone = int(1.6 * SR); short = []; at = 0
for a, x in enumerate(songs):
    e = len(x) // 8; print(f'{stamp(at)} {AGES[a]}', end='  ')
    one = x[e:2 * e + fade] * window(e + fade, int(.02 * SR), fade); two = np.concatenate([x, x])[6 * e:7 * e + gone] * window(e + gone, fade, gone)
    y = np.zeros((2 * e + gone, 2), np.float32); y[:len(one)] += one; y[e:e + len(two)] += two; y = np.concatenate([y, np.zeros((int(.5 * SR), 2), np.float32)]); short.append(y); at += len(y)
print(); save(f'{who}-15-ages-short', np.concatenate(short)); at = 0
for a, x in enumerate(songs): print(f'{stamp(at)} {AGES[a]}', end='  '); at += len(x)
full = np.concatenate(songs); full[-SR * 3:] *= np.linspace(1, 0, SR * 3)[:, None]; print(); save(f'{who}-15-ages-full', full)
