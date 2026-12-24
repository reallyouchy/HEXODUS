#!/usr/bin/env python3
"""Paints the worlds, rings, star, Milky Way and galaxy of the space views. python3 tools/worlds.py [name...]
Everything is noise on the sphere itself, so nothing has a seam or a pinched pole."""
import sys
from pathlib import Path
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image
OUT = Path(__file__).resolve().parent.parent / "art/space"
W, H = 1024, 512


def sphere(w=W, h=H):
    lon = (np.arange(w) + 0.5) / w * 2 * np.pi
    lat = np.pi / 2 - (np.arange(h) + 0.5) / h * np.pi
    lo, la = np.meshgrid(lon, lat)
    return np.stack([np.cos(la) * np.cos(lo), np.sin(la), np.cos(la) * np.sin(lo)], -1).astype(np.float32)


def noise(p, seed):
    g = np.random.default_rng(seed).random((32, 32, 32), dtype=np.float32)
    i = np.floor(p).astype(np.int32)
    f = p - i
    f = f * f * f * (f * (f * 6 - 15) + 10)
    x, y, z = (i[..., k] & 31 for k in range(3))
    x1, y1, z1 = (x + 1) & 31, (y + 1) & 31, (z + 1) & 31
    fx, fy, fz = f[..., 0], f[..., 1], f[..., 2]
    a = g[x, y, z] * (1 - fx) + g[x1, y, z] * fx
    b = g[x, y1, z] * (1 - fx) + g[x1, y1, z] * fx
    c = g[x, y, z1] * (1 - fx) + g[x1, y, z1] * fx
    d = g[x, y1, z1] * (1 - fx) + g[x1, y1, z1] * fx
    return (a * (1 - fy) + b * fy) * (1 - fz) + (c * (1 - fy) + d * fy) * fz


def fbm(p, freq, octaves, seed, gain=0.52, ridge=False):
    s, a, t = 0, 1.0, 0
    for k in range(octaves):
        n = noise(p * freq + 13.7 * k, seed + k)
        if ridge: n = 1 - np.abs(n * 2 - 1)
        s, t = s + a * n, t + a
        a, freq = a * gain, freq * 2.03
    return s / t


def smooth(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def ramp(x, stops):
    xs = [s[0] for s in stops]
    cs = np.array([[int(s[1][i:i + 2], 16) for i in (0, 2, 4)] for s in stops], float) / 255
    return np.stack([np.interp(x, xs, cs[:, k]) for k in range(3)], -1)


def craters(p, n, seed, small=0.012, big=0.16, rays=0.0):
    rng = np.random.default_rng(seed)
    h = np.zeros(p.shape[:2], np.float32)
    lit = np.zeros_like(h)
    wob = fbm(p, 9, 3, seed + 50) - 0.5
    for _ in range(n):
        v = rng.normal(size=3); v /= np.linalg.norm(v)
        r = small * (big / small) ** (rng.random() ** 2.6)
        d = np.arccos(np.clip(p @ v.astype(np.float32), -1, 1)) / r * (1 + wob * 0.35)
        m = d < 2.4
        x = d[m]
        k = min(1.0, r * 14)
        h[m] += k * (np.where(x < 1, (x * x - 1) * 0.75, 0) + 0.42 * np.exp(-((x - 1) / 0.16) ** 2) + 0.12 * np.exp(-((x) / 0.16) ** 2) * (r > 0.05))
        lit[m] += k * (0.3 * np.exp(-((x - 1) / 0.2) ** 2) - 0.28 * (x < 0.9))
    if rays:
        for _ in range(7):
            v = rng.normal(size=3); v /= np.linalg.norm(v)
            d = np.arccos(np.clip(p @ v.astype(np.float32), -1, 1))
            u = np.cross(v, [0.3, 1, 0.2]); u /= np.linalg.norm(u)
            w = np.cross(v, u)
            a = np.arctan2(p @ w.astype(np.float32), p @ u.astype(np.float32))
            s = np.maximum(0, np.sin(a * 11 + 3 * np.sin(a * 5))) ** 4
            lit += rays * s * np.exp(-d * 5) + rays * 1.4 * np.exp(-(d / 0.03) ** 2)
    return h, lit


def save(name, rgb, q=90):
    Image.fromarray((np.clip(rgb, 0, 1) * 255 + 0.5).astype(np.uint8)).save(OUT / f"{name}.webp", quality=q, method=6)


def bump(name, h, k):
    """A normal map from height, narrowing with the circles of latitude."""
    lat = np.pi / 2 - (np.arange(h.shape[0]) + 0.5) / h.shape[0] * np.pi
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) / np.maximum(0.12, np.cos(lat))[:, None]
    dy = np.gradient(h, axis=0) * 2
    n = np.stack([-dx * k, dy * k, np.ones_like(h)], -1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    save(name + "_n", n * 0.5 + 0.5, 92)


def ember():
    p = sphere(); base = fbm(p, 3, 7, 1); h, lit = craters(p, 420, 2, rays=0.35)
    save("ember", ramp(base, [(0.25, "3b342e"), (0.45, "6b6157"), (0.6, "8c7f70"), (0.8, "b3a591")]) * (1 + lit)[..., None])
    bump("ember", h * 0.5 + base * 1.4, 5)


def moon():
    p = sphere(); base = fbm(p, 2.4, 7, 21); sea = smooth(0.53, 0.6, fbm(p, 1.35, 4, 31)) * smooth(-0.9, 0.2, p[..., 0] + 0.4)
    h, lit = craters(p, 480, 22, rays=0.5); h *= 1 - 0.75 * sea
    c = ramp(base, [(0.2, "77746f"), (0.5, "a5a19a"), (0.8, "cbc7be")]) * (1 - 0.45 * sea)[..., None]
    save("moon", c * (1 + lit * (1 - 0.6 * sea))[..., None]); bump("moon", h * 0.5 + base, 5)


def rust():
    p = sphere(); warp = p + 0.22 * np.stack([fbm(p, 3, 4, s) - 0.5 for s in (61, 62, 63)], -1)
    base = fbm(warp, 2.1, 8, 41); dark = smooth(0.5, 0.62, fbm(warp, 1.7, 6, 47))
    h, lit = craters(p, 240, 42); y = p[..., 1]
    c = ramp(base, [(0.2, "6e3319"), (0.42, "a4532a"), (0.58, "c57a45"), (0.8, "e2ab78")])
    c = c * (1 - 0.5 * dark)[..., None] + np.array([0.16, 0.1, 0.09]) * (0.3 * dark)[..., None]
    # One great canyon a little south of the equator, and three shield volcanoes beside it.
    lon = np.arctan2(p[..., 2], p[..., 0]); wig = (fbm(p, 6, 5, 71) - 0.5) * 0.25
    cut = np.exp(-((y + 0.12 + wig) / 0.022) ** 2) * smooth(1.15, 0.6, np.abs(lon - 0.5))
    c *= (1 - 0.55 * cut)[..., None]; h -= cut * 1.4
    for a, b in ((-0.75, 0.05), (-0.9, 0.2), (-0.6, -0.1), (-1.25, 0.33)):
        v = np.array([np.cos(b) * np.cos(a), np.sin(b), np.cos(b) * np.sin(a)], np.float32); d = np.arccos(np.clip(p @ v, -1, 1))
        h += 1.4 * np.exp(-(d / 0.075) ** 2) - 0.9 * (d < 0.014); c *= (1 + 0.16 * np.exp(-(d / 0.07) ** 2))[..., None]
    ice = smooth(0.955, 0.975, np.abs(y) + (base - 0.5) * 0.07 + 0.012 * (y > 0))[..., None]
    save("rust", c * (1 + 0.6 * lit)[..., None] * (1 - ice) + np.array([0.94, 0.93, 0.92]) * ice); bump("rust", h * 0.5 + base * 1.6, 5)


def veil():
    p = sphere(); y = p[..., 1]; a = 2.2 * np.abs(y)
    q = np.stack([p[..., 0] * np.cos(a) - p[..., 2] * np.sin(a), y * 3.2, p[..., 0] * np.sin(a) + p[..., 2] * np.cos(a)], -1)
    q = q + 0.5 * np.stack([fbm(q, 1.6, 4, s) - 0.5 for s in (81, 82, 83)], -1)
    n = fbm(q, 2.2, 8, 85)
    save("veil", ramp(n, [(0.25, "a8814c"), (0.42, "cba566"), (0.55, "e3c78f"), (0.7, "f3e4bd"), (0.85, "fdf6df")]))


def bands(seed, stops, turb, fine, spot=None):
    p = sphere(); y = p[..., 1]
    row = np.interp(np.arcsin(y), np.linspace(-1.6, 1.6, 90), np.convolve(np.random.default_rng(seed).random(92), [0.25, 0.5, 0.25], "valid"))
    stretch = np.stack([p[..., 0], y * 7, p[..., 2]], -1)
    w = np.stack([fbm(stretch, 1.6, 5, seed + k) - 0.5 for k in (1, 2, 3)], -1)
    eddy = fbm(stretch * np.array([1.2, 1.5, 1.2], np.float32) + 1.7 * w, 2.4, 8, seed + 9)
    lat = np.arcsin(np.clip(y + turb * (eddy - 0.5) * np.cos(np.arcsin(y)), -1, 1))
    row = np.interp(lat, np.linspace(-1.6, 1.6, 90), np.convolve(np.random.default_rng(seed).random(92), [0.25, 0.5, 0.25], "valid"))
    c = ramp(np.clip(row * 0.8 + 0.1 + fine * (eddy - 0.5), 0, 1), stops)
    if spot:
        a, b, r, col = spot; d = np.arctan2(p[..., 2], p[..., 0]) - a; e = (np.arcsin(y) - b) / 0.55
        rr = np.sqrt(d * d + e * e) / r; swirl = 0.5 + 0.5 * np.sin(rr * 16 + 3 * np.arctan2(e, d) + 5 * eddy)
        m = smooth(1.0, 0.75, rr)[..., None]; halo = np.exp(-((rr - 1.15) / 0.14) ** 2)[..., None]
        c = c * (1 - m) + (np.array(col) * (0.85 + 0.25 * swirl)[..., None]) * m; c = c * (1 - 0.4 * halo) + np.array([0.97, 0.93, 0.85]) * 0.4 * halo
    pole = smooth(0.75, 1.0, np.abs(y))[..., None]
    return c * (1 - 0.28 * pole)


def titanus(): save("titanus", bands(103, [(0, "7d4b2c"), (0.25, "b27a4c"), (0.45, "dcb98c"), (0.62, "f1e2c6"), (0.8, "e8cba0"), (1, "fbf4e4")], 0.13, 0.55, (0.9, -0.38, 0.2, (0.78, 0.36, 0.22))))
def ochre(): save("ochre", bands(141, [(0, "b8935c"), (0.3, "d3b27c"), (0.55, "e6cf9f"), (0.8, "f0e0ba"), (1, "faf0d6")], 0.03, 0.14))
def glacier(): save("glacier", bands(171, [(0, "7fc3cf"), (0.4, "9bd8df"), (0.7, "b4e6e8"), (1, "cff3f1")], 0.02, 0.07))
def rime():
    c = bands(191, [(0, "1c3c9a"), (0.3, "2d59c4"), (0.6, "4177dd"), (1, "72a6f2")], 0.06, 0.32, (2.2, -0.35, 0.13, (0.1, 0.2, 0.5)))
    p = sphere(); s = fbm(np.stack([p[..., 0], p[..., 1] * 11, p[..., 2]], -1), 2.4, 6, 199)
    save("rime", c + (0.5 * smooth(0.62, 0.78, s))[..., None])


def wanderer():
    p = sphere(); base = fbm(p, 2.6, 7, 211); h, lit = craters(p, 200, 212)
    c = ramp(base, [(0.25, "4a2f22"), (0.45, "9b7355"), (0.6, "cbb193"), (0.8, "ecdfcb")])
    v = np.array([0.9, 0.05, 0.43], np.float32); v /= np.linalg.norm(v); plain = smooth(0.62, 0.5, np.arccos(np.clip(p @ v, -1, 1)) + (base - 0.5) * 0.7)
    cell = fbm(p, 22, 2, 215, ridge=True)
    c = c * (1 - plain[..., None]) + (np.array([0.96, 0.92, 0.86]) * (0.93 + 0.1 * cell)[..., None]) * plain[..., None]
    save("wanderer", c * (1 + 0.6 * lit * (1 - plain))[..., None]); bump("wanderer", h * 0.4 * (1 - plain) + base * (1 - plain), 4)


def icemoon():
    p = sphere(); q = p + 0.16 * np.stack([fbm(p, 2.4, 4, s) - 0.5 for s in (231, 232, 233)], -1)
    crack = sum(smooth(0.93, 0.995, 1 - np.abs(noise(q * f + 5 * f, 240 + k) * 2 - 1)) for k, f in enumerate((3, 5, 8, 13)))
    base = fbm(p, 2, 6, 238)
    save("icemoon", ramp(base, [(0.3, "c9b79c"), (0.5, "e4dccd"), (0.7, "f6f5f0")]) * (1 - np.clip(crack, 0, 1.2) * 0.42)[..., None] * np.array([1, 0.93, 0.87])); bump("icemoon", -crack * 0.4 + base * 0.6, 4)


def sulfur():
    p = sphere(); base = fbm(p + 0.3 * (fbm(p, 3, 4, 250) - 0.5)[..., None], 2.6, 7, 251); h, lit = craters(p, 110, 252, 0.012, 0.06)
    save("sulfur", ramp(base, [(0.25, "8a4a1c"), (0.4, "c98d2c"), (0.52, "e6c653"), (0.68, "f3e79f"), (0.85, "f8f5df")]) * (1 - 0.7 * np.clip(-h, 0, 1))[..., None]); bump("sulfur", h * 0.3 + base, 4)


def sun():
    p = sphere(); q = p + 0.05 * np.stack([fbm(p, 7, 3, s) - 0.5 for s in (261, 262, 263)], -1)
    cell = 0.5 * fbm(q, 26, 3, 264, ridge=True) + 0.5 * fbm(q, 9, 5, 268, ridge=True); big = fbm(q, 3, 5, 275)
    spot = smooth(0.7, 0.76, fbm(q, 5, 3, 281)) * smooth(0.65, 0.35, np.abs(p[..., 1]))
    save("sun", ramp(np.clip(cell * 0.85 + big * 0.35 - 0.1, 0, 1), [(0.2, "a83a05"), (0.45, "f07c12"), (0.62, "ffb63a"), (0.8, "ffe9a0")]) * (1 - 0.8 * spot)[..., None])


def clouds():
    p = sphere(); q = p + 0.35 * np.stack([fbm(p, 2.2, 5, s) - 0.5 for s in (291, 292, 293)], -1)
    n = fbm(np.stack([q[..., 0], q[..., 1] * 1.7, q[..., 2]], -1), 3.2, 8, 295)
    save("clouds", np.repeat(smooth(0.5, 0.72, n)[..., None], 3, -1), 86)


def rings():
    rng = np.random.default_rng(301); n = 1024; x = np.linspace(0, 1, n)
    d = np.convolve(rng.random(n + 6), np.ones(7) / 7, "valid") * 0.5 + np.interp(x, np.linspace(0, 1, 50), rng.random(50)) * 0.5
    a = d * smooth(0.0, 0.25, x) * smooth(1.0, 0.97, x) * np.where((x > 0.60) & (x < 0.665), 0.05, 1) * np.where((x > 0.86) & (x < 0.872), 0.1, 1) * np.where(x < 0.25, 0.35, 1.25)
    c = ramp(np.clip(d * 0.8 + 0.2 * x, 0, 1), [(0, "8d7450"), (0.5, "cdb58b"), (1, "f2e6cc")])
    im = np.concatenate([c, np.clip(a * 1.25, 0, 1)[:, None]], 1)[None].repeat(8, 0)
    Image.fromarray((im * 255).astype(np.uint8), "RGBA").save(OUT / "rings.png")


def stars_on(img, count, seed, bright):
    h, w = img.shape[:2]; rng = np.random.default_rng(seed)
    z = rng.uniform(-1, 1, count); lon = rng.random(count) * w
    y = ((0.5 - np.arcsin(z) / np.pi) * h); mag = bright * rng.pareto(2.1, count) * 0.06 + 0.05
    warm = ramp(rng.random(count) ** 1.2, [(0, "9db8ff"), (0.35, "ffffff"), (0.7, "ffe9c8"), (1, "ffb980")])
    for big in (False, True):
        sel = (mag > 0.55) == big
        r = 3 if big else 1
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                yy = np.floor(y[sel]).astype(int) + dy; ok = (yy >= 0) & (yy < h)
                fall = np.exp(-((np.floor(y[sel]) + dy + 0.5 - y[sel]) ** 2 + (np.floor(lon[sel]) + dx + 0.5 - lon[sel]) ** 2) / (1.5 if big else 0.42))
                xx = (np.floor(lon[sel]).astype(int) + dx) % w
                np.add.at(img, (yy[ok], xx[ok]), (warm[sel] * (np.minimum(mag[sel], 1.6) * fall)[:, None])[ok])


def milkyway():
    w, h = 4096, 2048; p = sphere(w, h)
    # The band runs along a tilted great circle, with the bulge of the centre on one side.
    tilt = np.array([0.45, 0.83, 0.33], np.float32); tilt /= np.linalg.norm(tilt)
    mid = np.cross(tilt, [0, 1, 0]).astype(np.float32); mid /= np.linalg.norm(mid)
    b = np.arcsin(np.clip(p @ tilt, -1, 1)); core = np.arccos(np.clip(p @ mid, -1, 1))
    n = fbm(p, 3.0, 8, 311); m = fbm(p, 8.0, 7, 321); b2 = b + 0.14 * (n - 0.5)
    glow = np.exp(-(b2 / (0.13 + 0.09 * np.exp(-(core / 0.6) ** 2))) ** 2) * (0.35 + 0.85 * np.exp(-(core / 0.95) ** 2)) * (0.45 + 1.0 * m)
    lane = smooth(0.43, 0.6, fbm(p, 5.0, 8, 331, ridge=True) * 0.55 + fbm(p, 2.2, 6, 341) * 0.45) * np.exp(-((b2 - 0.012) / 0.075) ** 2)
    c = ramp(np.clip(np.exp(-(core / 0.7) ** 2) * 1.1 + 0.25 * (n - 0.5), 0, 1), [(0, "7f94c9"), (0.4, "b8abb8"), (1, "ffdcab")]) * (glow * (1 - 0.9 * lane))[..., None] * 1.25
    c += np.array([0.75, 0.16, 0.26]) * (0.42 * smooth(0.64, 0.8, fbm(p, 11, 5, 351)) * np.exp(-(b2 / 0.09) ** 2))[..., None]
    c += np.array([0.006, 0.009, 0.018])
    c = c.astype(np.float32)
    # Two small companion galaxies, off the band.
    for a, r in ((0.5, 0.055), (0.86, 0.03)):
        v = -tilt * np.sin(1.0) + (np.cos(a * 6) * mid + np.sin(a * 6) * np.cross(tilt, mid)) * np.cos(1.0); d = np.arccos(np.clip(p @ v.astype(np.float32), -1, 1))
        c += (np.array([0.5, 0.52, 0.62]) * (np.exp(-(d / r) ** 2) * (0.25 + 0.7 * m))[..., None]).astype(np.float32)
    stars_on(c, 60000, 361, 1.9)
    rng = np.random.default_rng(371); dust = (rng.random((h, w), np.float32) > 1 - 0.09 * np.clip(glow * (1 - lane), 0, 1)) * rng.random((h, w), np.float32) * 0.42
    c += dust[..., None] * np.array([1, 0.93, 0.85], np.float32)
    Image.fromarray((np.clip(c, 0, 1) ** 0.92 * 255).astype(np.uint8)).save(OUT / "milkyway.webp", quality=86, method=6)


def galaxy():
    """The home galaxy from above, its arms where src/galaxy.gd puts its systems."""
    n = 2048; ax = (np.arange(n) + 0.5) / n * 2 - 1; x, y = np.meshgrid(ax, ax); r = np.sqrt(x * x + y * y) * 60; a = np.arctan2(y, x)
    p = np.stack([x * 9, y * 9, np.zeros_like(x)], -1).astype(np.float32); f = fbm(p, 1.0, 8, 401); g = fbm(p, 3.1, 7, 411)
    t = r / 50; arm = np.zeros_like(r); lane = np.zeros_like(r)
    for k in range(4):
        d = np.angle(np.exp(1j * (a - (k * np.pi / 2 + t * 4.2) + 0.9 * (f - 0.5)))) ; w = 0.3 + 0.1 * t
        arm += np.exp(-(d / w) ** 2) * (1.0 if k % 2 == 0 else 0.72); lane += np.exp(-((d + 0.2) / 0.075) ** 2)
    disc = np.exp(-(r / 24) ** 1.35) * smooth(58, 42, r); bulge = np.exp(-(r / 5.2) ** 1.3)
    lit = disc * (0.16 + 1.15 * arm * (0.35 + 1.1 * g)) * (1 - 0.62 * np.clip(lane * (0.4 + f), 0, 1) * smooth(3, 9, r)) + 1.25 * bulge
    c = ramp(np.clip(1 - np.exp(-(r / 13) ** 1.6) + 0.35 * (arm - 0.5) * smooth(4, 12, r), 0, 1), [(0, "ffe0ab"), (0.4, "e9cdb0"), (0.7, "a9bdf0"), (1, "7fa2ff")]) * lit[..., None]
    hii = smooth(0.66, 0.78, fbm(p, 5, 5, 421)) * arm * disc; c += np.array([1.0, 0.25, 0.45]) * (1.1 * hii)[..., None]
    rng = np.random.default_rng(431); s = (rng.random((n, n)) > 1 - 0.05 * np.clip(lit, 0, 1)) * rng.random((n, n)) * 0.7; c += s[..., None]
    c = 1 - np.exp(-2.7 * c); al = np.clip(c.max(-1) * 1.25, 0, 1)
    Image.fromarray((np.concatenate([np.clip(c / np.maximum(al, 0.05)[..., None], 0, 1), al[..., None]], -1) * 255).astype(np.uint8), "RGBA").save(OUT / "galaxy.webp", quality=88, method=6)


ALL = {f.__name__: f for f in (ember, moon, rust, veil, titanus, ochre, glacier, rime, wanderer, icemoon, sulfur, sun, clouds, rings, milkyway, galaxy)}
def run(k): ALL[k](); return k
if __name__ == "__main__":
    OUT.mkdir(exist_ok=True)
    with ProcessPoolExecutor(3) as ex:
        for k in ex.map(run, sys.argv[1:] or ALL): print(k, flush=True)
