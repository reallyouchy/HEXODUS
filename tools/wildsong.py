"""Original loops for places with a voice of their own: rain forest, floodplain and sea cliffs.
Everything is generated here from noise and waveforms; no recording goes in. Run from the project root.
"""
import subprocess
import numpy as np
rng = np.random.default_rng(3271)
rate, duration = 24000, 25
n = rate * duration
t = np.arange(n) / rate
tau = 2 * np.pi

def band(lo, hi):
    f = np.fft.rfftfreq(n, 1 / rate)
    s = np.fft.rfft(rng.normal(size=n)) / (1 + ((np.maximum(lo - f, 0) + np.maximum(f - hi, 0)) / (0.25 * lo + 40)) ** 4)
    v = np.fft.irfft(s, n)
    return v / v.std()

def swell(k, p=0.0): return 0.5 + 0.5 * np.sin(tau * k * t / duration + p)
def hit(y, at, v):
    i = int(at * rate)
    v = v[:max(0, n - i)]
    y[i:i + len(v)] += v
def bell(m, a=0.15): return np.minimum(1, np.minimum(np.linspace(0, 1 / a, m), np.linspace(1 / a, 0, m)))
def tone(hz): return np.sin(tau * np.cumsum(hz) / rate)
def times(count): return np.sort(rng.uniform(0.3, duration - 3.0, count))

def save(key, y):
    a = np.linspace(0, np.pi / 2, rate)
    y[:rate] = y[:rate] * np.sin(a) + y[-rate:] * np.cos(a)
    y = np.tanh(y[:-rate] / (y.std() * 3.6)) * 0.74
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(rate), '-ac', '1', '-i', '-', '-c:a', 'libvorbis', '-q:a', '4', 'audio/' + key + '.ogg'], input=(y * 32760).astype('<i2').tobytes(), check=True)

def macaw(gain):
    m = int(rate * rng.uniform(0.28, 0.5)); x = np.linspace(0, 1, m)
    base = rng.uniform(520, 700) * (1 + 0.35 * np.sin(np.pi * x)) * (1 + 0.05 * np.sin(tau * 38 * x))
    v = sum(tone(base * k) / k ** 0.6 for k in range(1, 8)) * (0.6 + 0.4 * rng.normal(size=m).clip(-1, 1))
    return gain * v * bell(m) * 0.35

def piha(gain):
    # Two soft notes and then the shout that carries across the forest.
    parts = []
    for lo, hi, sec, g in [(1700, 1900, .16, .3), (0, 0, .1, 0), (1700, 1950, .16, .35), (0, 0, .1, 0), (1900, 3500, .24, 1.), (3300, 1700, .42, 1.)]:
        m = int(rate * sec); parts.append(g * tone(np.linspace(lo, hi, m)) * bell(m, .2) if g else np.zeros(m))
    return gain * np.concatenate(parts)

def howler(gain):
    m = rate * 4; x = np.arange(m) / rate
    f = 210 + 70 * np.sin(np.pi * x / 4) + 14 * np.sin(tau * 5.3 * x)
    v = sum(tone(f * k) * a for k, a in [(1, .5), (2, 1), (3, .8), (4, .5), (5, .25)])
    return gain * v * (.55 + .45 * rng.normal(size=m).clip(-1.5, 1.5)) * np.sin(np.pi * x / 4) ** 1.5 * .35

def frog(hz, gain, pulses):
    m = int(rate * .05); x = np.arange(m) / rate
    one = np.sin(tau * hz * x) * bell(m, .2)
    return gain * np.concatenate([np.concatenate([one, np.zeros(m)]) for _ in range(pulses)])

def cry(lo, hi, sec, gain, rough=.0):
    m = int(rate * sec); x = np.linspace(0, 1, m)
    f = lo + (hi - lo) * np.sin(np.pi * x) ** .7
    return gain * (tone(f) + .5 * tone(2 * f) + .22 * tone(3 * f)) * bell(m) * (1 + rough * rng.normal(size=m))

low, air, leaves = band(70, 260), band(320, 900), band(1800, 6200)
y = .22 * low + .12 * air + .09 * leaves * swell(5)
y += .11 * band(4300, 5200) * (.5 + .5 * np.sin(tau * 31 * t)) * swell(3, 1.) ** 2
for at in times(9):
    for k in range(rng.integers(1, 4)): hit(y, at + k * rng.uniform(.38, .6), macaw(rng.uniform(.25, .9)))
for at in times(5): hit(y, at, piha(rng.uniform(.25, .7)))
for at in times(2): hit(y, at, howler(rng.uniform(.35, .6)))
for at in times(16): hit(y, at, frog(rng.uniform(1100, 2500), rng.uniform(.1, .3), rng.integers(3, 9)))
for at in times(22):
    m = int(rate * rng.uniform(.08, .22)); a = rng.uniform(2300, 4200)
    for k in range(rng.integers(2, 6)): hit(y, at + k * .17, rng.uniform(.1, .34) * tone(np.linspace(a, a * rng.uniform(.7, 1.3), m)) * bell(m, .3))
save('rainforest', y)

y = .2 * low + .13 * air + .13 * band(1500, 5200) * swell(4) ** 2
for at in times(60): hit(y, at, frog(rng.choice([1850, 2050, 2300, 2600]), rng.uniform(.06, .24), rng.integers(1, 4)))
for at in times(3):
    # A hippopotamus: one long grunt and several short ones after it.
    for k in range(5):
        m = int(rate * (.7 if k == 0 else .24)); f = np.linspace(105, 78, m)
        v = sum(tone(f * h) / h ** .5 for h in range(1, 9)) * bell(m) * (.7 + .3 * np.sign(np.sin(tau * 27 * np.arange(m) / rate)))
        hit(y, at + (0 if k == 0 else .55 + k * .34), .42 * v * .45)
for at in times(3):
    # The fish eagle throws back its head.
    for k, (a, b, sec) in enumerate([(1700, 2500, .5), (1500, 2050, .28), (1450, 1900, .25), (1400, 1750, .24)]): hit(y, at + [0, .58, .92, 1.24][k], cry(a, b, sec, .42, .1))
save('floodplain', y)

rush = swell(4, .4 + .5 * np.sin(tau * 3 * t / duration))
y = (.4 * low + .24 * air) * (.4 + .6 * rush) + .24 * band(1700, 6500) * (.06 + .9 * rush ** 3)
for at in times(13):
    g_ = rng.uniform(.12, .55); a = rng.uniform(820, 1150)
    for k in range(rng.integers(2, 7)): hit(y, at + k * rng.uniform(.28, .36), cry(a, a * rng.uniform(1.35, 1.6), rng.uniform(.2, .34), g_ * (1 - .08 * k), .12))
for at in times(12): hit(y, at, cry(2500, 3100, .16, rng.uniform(.05, .18)))
save('seabirds', y)
