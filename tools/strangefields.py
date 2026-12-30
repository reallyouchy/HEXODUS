"""Loops of sound for the worlds of other stars and for the great maps of space, made from nothing but numbers.
python3 tools/strangefields.py   writes audio/<name>.ogg (needs numpy and ffmpeg)"""
import subprocess
import numpy as np
R = 24000

def band(n, lo, hi, seed, tilt=1.0):
    "Noise between two pitches. It comes from a ring of frequencies, so it loops without a seam."
    g = np.random.default_rng(seed)
    f = np.fft.rfftfreq(n, 1 / R)
    a = np.exp(-((np.log2(np.maximum(f, 1) / np.sqrt(lo * hi)) / (np.log2(hi / lo) / 2 + 1e-6)) ** 4)) / np.maximum(f, 20) ** (tilt / 2)
    x = np.fft.irfft(a * np.exp(2j * np.pi * g.random(len(f))), n)
    return x / np.sqrt(np.mean(x ** 2))

def slow(n, turns, seed, deep=1.0):
    g = np.random.default_rng(seed)
    t = np.arange(n) / n
    x = sum(np.sin(2 * np.pi * (k * t + g.random())) / k ** 0.5 for k in range(1, turns + 1))
    x = (x - x.min()) / (x.max() - x.min())
    return 1 - deep + deep * x

def tone(n, hz, seed, wob=0.0):
    "A pitch that closes on itself at the end of the loop."
    k = round(hz * n / R)
    return np.sin(2 * np.pi * k * np.arange(n) / n + wob * np.sin(2 * np.pi * (3 + seed % 5) * np.arange(n) / n) + seed)

def put(x, y, at):
    i = (int(at * R) + np.arange(len(y))) % len(x)
    np.add.at(x, i, y)

def call(long, path, seed, buzz=0.0, breath=0.05):
    "One voice: a pitch that follows a path, with a throat behind it."
    n = int(long * R)
    t = np.linspace(0, 1, n)
    hz = np.interp(t, np.linspace(0, 1, len(path)), path)
    ph = 2 * np.pi * np.cumsum(hz) / R
    y = np.sin(ph) + 0.35 * np.sin(2 * ph + 0.4) + 0.14 * np.sin(3.01 * ph)
    if buzz: y *= 1 - buzz * 0.5 * (1 + np.sin(2 * np.pi * (18 + seed % 23) * long * t))
    y += breath * band(n, 500, 3000, seed)
    return y * np.sin(np.pi * t ** 0.7) ** 1.5

def far(x, seed, wet=0.35, tail=1.4):
    "Air and distance."
    m = int(tail * R)
    ir = np.random.default_rng(seed).standard_normal(m) * np.exp(-np.arange(m) / R * 4.2 / tail)
    ir /= np.sqrt(np.sum(ir ** 2))
    pad = np.zeros(len(x)); pad[:m] = ir
    return x * (1 - wet) + wet * np.fft.irfft(np.fft.rfft(x) * np.fft.rfft(pad), len(x))

def many(n, count, seed, make):
    g = np.random.default_rng(seed)
    x = np.zeros(n)
    for k in range(count): put(x, make(g, k), g.random() * n / R)
    return x

def write(name, x, loud=0.13):
    x = x - x.mean()
    x = np.tanh(x / np.sqrt(np.mean(x ** 2)) * loud * 1.1)
    x *= min(1.0, 0.89 / np.abs(x).max())
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-", "-c:a", "libvorbis", "-q:a", "2", "audio/%s.ogg" % name], input=x.astype("<f4").tobytes(), check=True)

n = 22 * R
# Woods: slow hollow callers answering one another over a rustle that breathes.
def caller(g, k):
    base = [196, 247, 294, 370][k % 4] * g.uniform(0.96, 1.04)
    return call(g.uniform(0.7, 1.7), [base, base * 1.5, base * 1.33, base * 0.8], k, 0.0) * g.uniform(0.3, 1.0)
def tick(g, k): return call(0.09, [g.uniform(1500, 2600)] * 2, k, 0.6, 0.3) * g.uniform(0.1, 0.3)
write("strange_woods", 0.32 * band(n, 300, 2400, 1, 1.4) * slow(n, 9, 2) + far(many(n, 26, 3, caller) * 0.9 + many(n, 150, 4, tick), 5))
# Fens: bubbles, throats and a deep drone under them.
def bubble(g, k):
    f = g.uniform(220, 760)
    return call(g.uniform(0.05, 0.16), [f, f * 1.9], k, 0.0, 0.0) * g.uniform(0.2, 0.8)
def throat(g, k): return call(g.uniform(0.5, 1.1), [92, 138, 104], k, 0.9, 0.1) * g.uniform(0.4, 0.9)
write("strange_fen", 0.3 * band(n, 110, 700, 11, 1.6) * slow(n, 6, 12) + far(many(n, 170, 13, bubble) * 0.7 + many(n, 17, 14, throat), 15, 0.28))
# Open country: wind through hollow stems, each with a note of its own.
x = 0.7 * band(n, 140, 900, 21, 1.5) * slow(n, 7, 22)
for k, f in enumerate([174, 220, 261, 329, 392, 523]): x += 0.75 * band(n, f * 0.985, f * 1.015, 30 + k, 0.0) * slow(n, 5 + k, 40 + k) ** 3
write("strange_plains", far(x, 23, 0.3))
# Dry and frozen country: crust that rings as it warms and cools.
def ring(g, k):
    m = int(g.uniform(0.9, 2.2) * R); t = np.arange(m) / R; f = g.uniform(700, 2100)
    return sum(np.sin(2 * np.pi * f * h * t) * np.exp(-t * (2.5 + 2 * h)) / h for h in [1, 2.76, 5.4]) * g.uniform(0.1, 0.5)
write("strange_crust", 0.5 * band(n, 90, 520, 51, 1.7) * slow(n, 6, 52) + far(many(n, 44, 53, ring), 54, 0.5, 2.2))
# Shores: a heavier sea, with singers a long way out.
def singer(g, k):
    b = g.uniform(110, 190)
    return call(g.uniform(2.0, 4.0), [b, b * 1.25, b * 1.12, b * 1.7, b], k, 0.0, 0.02) * g.uniform(0.3, 0.8)
surf = band(n, 120, 1500, 61, 1.5) * (0.25 + 0.75 * np.clip(np.sin(2 * np.pi * 4 * np.arange(n) / n), 0, 1) ** 1.6) + 0.4 * band(n, 80, 400, 62) * slow(n, 5, 63)
write("strange_shore", 0.7 * surf + far(many(n, 9, 64, singer), 65, 0.6, 2.6))
# The three maps of space: no two of them hum alike.
n = 28 * R
def drone(notes, seed, hiss):
    x = hiss * band(n, 60, 380, seed, 1.8) * slow(n, 4, seed + 1)
    for k, f in enumerate(notes): x += (tone(n, f, k, 0.7) + 0.6 * tone(n, f * 1.004, k + 2, 0.5)) * slow(n, 3 + k, seed + 5 + k, 0.85) / (1 + 0.5 * k)
    return x
write("void_stars", far(drone([55, 82.5, 110, 164.8, 220, 329.6], 71, 0.6), 72, 0.4, 2.6), 0.11)
def pulse(g, k): return call(3.2, [41, 40, 38], k, 0.0, 0.0) * 0.8
write("void_web", far(drone([36.7, 55, 73.4, 98, 146.8], 81, 1.1) + many(n, 5, 82, pulse), 83, 0.5, 3.0), 0.12)
