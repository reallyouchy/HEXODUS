"""The two sounds of src/opening.gd: python3 tools/bang.py writes audio/bang.ogg and audio/voyage.ogg. Needs numpy and ffmpeg."""
import os, subprocess
import numpy as np
SR = 44100
rng = np.random.default_rng(13)
here = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "audio")

def band(n, low, high, tilt=0.0):
    f = np.fft.rfftfreq(n, 1 / SR)
    s = np.fft.rfft(rng.standard_normal(n))
    s *= 1 / (1 + (low / np.maximum(f, 1)) ** 4) / (1 + (f / high) ** 4) * np.maximum(f, 20) ** tilt
    x = np.fft.irfft(s, n)
    return x / np.abs(x).max()

def sweep(freq): return np.sin(2 * np.pi * np.cumsum(freq) / SR)

def hall(x, long, wet, bright):
    n = int(long * SR)
    t = np.arange(n) / SR
    tail = band(n, 40, bright) * np.exp(-t * 5.2 / long)
    size = len(x) + n
    y = np.fft.irfft(np.fft.rfft(x, size) * np.fft.rfft(tail, size), size)[:len(x)]
    return x + wet * y / np.abs(y).max() * np.abs(x).max()

def save(name, left, right, end=1.5):
    out = np.stack([left, right], 1)
    n = int(end * SR)
    out[-n:] *= np.linspace(1, 0, n)[:, None] ** 2
    out = np.tanh(out / np.abs(out).max() * 1.5) * 0.93
    raw = (out * 32767).astype("<i2").tobytes()
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "s16le", "-ar", str(SR), "-ac", "2", "-i", "-", "-c:a", "libvorbis", "-q:a", "5", os.path.join(here, name)], input=raw, check=True)

def bang():
    n = int(8.5 * SR)
    t = np.arange(n) / SR
    hit = 0.9
    a = np.maximum(t - hit, 0)
    on = (t >= hit) * np.minimum(1, a * 400)
    sides = []
    for side in range(2):
        # The air is drawn in, and for a moment there is nothing.
        draw = (t < hit - 0.05) * (t / hit) ** 5 * (0.5 * band(n, 300, 5000) + 0.4 * sweep(60 + 500 * (t / hit) ** 4))
        crack = on * np.exp(-a * 9) * band(n, 60, 9000) * 1.1
        boom = on * np.exp(-a * 0.95) * sweep(24 + 95 * np.exp(-a * 5)) * 1.5
        deep = on * np.exp(-a * 0.6) * band(n, 18, 85, -0.4) * 1.1
        roar = on * np.exp(-a * 1.25) * band(n, 50, 650, -0.35) * (0.8 + 0.2 * np.sin(a * 9 + side)) * 0.95
        # The rush of everything flying apart, left and right differently.
        rush = on * (1 - np.exp(-a * 6)) * np.exp(-a * 0.85) * band(n, 700, 4200) * 0.26
        # Far off, the hum of a young universe.
        glow = sum(np.sin(2 * np.pi * f * (1 + 0.0015 * (side * 2 - 1)) * t + f) / (k + 2) for k, f in enumerate([55, 82.5, 110, 165, 220, 330]))
        glow *= on * np.clip((a - 0.7) / 2.2, 0, 1) * np.exp(-np.maximum(a - 3.5, 0) * 0.7) * 0.2
        sides.append(hall(draw * 0.5 + crack + boom + deep + roar + rush, 4.5, 0.4, 1800) + glow)
    save("bang.ogg", *sides, 2.0)

def voyage():
    n = int(8.4 * SR)
    t = np.arange(n) / SR
    past = 4.5
    sides = []
    for side in range(2):
        pan = np.clip(0.5 + (0.5 if side == 0 else -0.5) * np.tanh((t - past) * 2.2), 0.12, 1)
        swell = np.exp(-((t - past) / np.where(t < past, 1.35, 0.8)) ** 2)
        air = band(n, 120, 900) * swell * 0.7 + band(n, 900, 4200) * swell ** 3 * 0.35
        star = band(n, 25, 110, -0.3) * swell ** 0.7 * 0.9 + sweep(38 + 26 * swell) * swell * 0.7
        hum = sum(np.sin(2 * np.pi * f * (1 + 0.0012 * (side * 2 - 1)) * t) / (k + 2) for k, f in enumerate([65.4, 98, 130.8, 196, 261.6]))
        hum *= np.clip(t / 1.8, 0, 1) * 0.16
        fall = band(n, 200, 1500) * np.exp(-((t - 6.3) / 0.8) ** 2) * 0.2
        sides.append(hall(air * pan + star + fall, 3.0, 0.3, 2200) + hum)
    save("voyage.ogg", *sides)

bang()
voyage()
