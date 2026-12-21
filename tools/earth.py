"""Bake the real Earth into art/earth.png for the Earth map (true start locations).

Sources (all baked offline; nothing is downloaded at run time):
  Coast and lakes   GSHHS-derived 2.5' land/sea/lake mask shipped with basemap-data (LGPL)
  Relief and depth  NOAA ETOPO1 colour relief (public domain), read back to metres along its colour ramp
  Climate zones     Beck et al. 2018 Koppen-Geiger map as packaged by kgcpy (CC BY 4.0 / BSD)
  Forest cover      NASA Blue Marble Next Generation (public domain), greenness per cell
Authored here: ice-sheet heights, volcanic arcs and active faults.

art/earth.png, 720 x 360 equirectangular (0.5 degree):
  R  land share of the cell (lakes are not land)
  G  elevation: 0-255 maps to -1..1 game units (0 = sea level at 127.5)
  B  geology bits x30: 1 volcanic, 2 active fault
art/earth_climate.png, same grid:
  R  Koppen zone number x7 (1 Af ... 31 ET, 32 ocean)
  G  lake share of the cell
  B  forest cover 0-255

Run: python3 -I tools/earth.py BASEMAP_DATA_DIR KGCPY_DIR
"""
import sys, os, zlib, struct
import numpy as np

W, H = 720, 360
lats = 90 - (np.arange(H) + .5) * 180 / H
lons = -180 + (np.arange(W) + .5) * 360 / W
LON, LAT = np.meshgrid(lons, lats)

from PIL import Image
Image.MAX_IMAGE_PIXELS = None

def masks(basemap):
    import gzip
    raw = gzip.decompress(open(os.path.join(basemap, 'lsmask_2.5min_h.bin'), 'rb').read())
    m = np.frombuffer(raw, np.uint8).reshape(4320, 8640)[::-1]  # 0 ocean, 1 land, 2 lake; north up
    k = 4320 // H
    cells = m.reshape(H, k, W, k)
    return (cells == 1).mean((1, 3)), (cells == 2).mean((1, 3))

LAND_RAMP = [(0, (51, 105, 0)), (30, (56, 161, 68)), (100, (80, 187, 93)), (180, (119, 207, 120)), (300, (175, 210, 140)),
 (500, (234, 197, 156)), (1000, (213, 170, 76)), (1500, (182, 147, 35)), (2000, (148, 129, 20)), (2500, (112, 92, 14)),
 (3500, (100, 68, 28)), (4200, (110, 80, 60)), (4900, (137, 123, 120)), (6000, (200, 195, 195))]
SEA_RAMP = [(-30, (180, 222, 245)), (-150, (150, 222, 243)), (-400, (99, 223, 238)), (-1500, (58, 190, 237)), (-2500, (41, 170, 232)),
 (-3200, (31, 144, 210)), (-4000, (19, 112, 228)), (-5500, (7, 62, 201)), (-7000, (7, 25, 150)), (-9500, (7, 0, 97))]

def read_ramp(img, ramp, weight):
    hs, cs = [], []
    for (h1, c1), (h2, c2) in zip(ramp[:-1], ramp[1:]):
        for t in np.linspace(0, 1, 25, endpoint=False):
            hs.append(h1 + (h2 - h1) * t); cs.append([a + (b - a) * t for a, b in zip(c1, c2)])
    hs.append(ramp[-1][0]); cs.append(list(ramp[-1][1]))
    hs = np.array(hs); cs = np.array(cs, float)
    def feat(c):
        s = c.sum(-1, keepdims=True) + 1
        return np.concatenate([c / s, s / 765 * weight], -1)
    f = feat(img).reshape(-1, 4); r = feat(cs)
    best = np.zeros(len(f)); bd = np.full(len(f), 1e9)
    for k in range(len(r)):
        d = ((f - r[k]) ** 2).sum(1); m = d < bd; bd[m] = d[m]; best[m] = hs[k]
    return best.reshape(img.shape[:2])

def relief(basemap):
    """Metres from the ETOPO1 colour relief, read at 0.25 degree and averaged to the grid."""
    e = np.asarray(Image.open(os.path.join(basemap, 'etopo1.jpg')).convert('RGB').resize((W * 2, H * 2), Image.BOX)).astype(float)
    up = read_ramp(e, LAND_RAMP, .25)
    down = read_ramp(e, SEA_RAMP, .6)
    return up.reshape(H, 2, W, 2).mean((1, 3)), down.reshape(H, 2, W, 2).mean((1, 3))

def climate(kgc, basemap):
    k = np.asarray(Image.open(os.path.join(kgc, 'kmz_int_reshape.png')))
    f = k.shape[0] // H
    cells = k[:H * f, :W * f].reshape(H, f, W, f).transpose(0, 2, 1, 3).reshape(H, W, f * f)
    zone = np.zeros((H, W), np.uint8)
    land_codes = np.where((cells >= 1) & (cells <= 31), cells, 0)
    for y in range(H):
        for x in range(W):
            v = land_codes[y, x]; v = v[v > 0]
            zone[y, x] = np.bincount(v).argmax() if v.size else 32
    b = np.asarray(Image.open(os.path.join(basemap, 'bmng.jpg')).convert('RGB').resize((W, H), Image.BOX)).astype(float)
    r, g, bl = b[..., 0], b[..., 1], b[..., 2]
    lum = (r + g + bl) / 3
    forest = np.clip((g - r) / 40. + (60. - lum) / 50., 0, 1)
    return zone, forest

def dist_to_line(pts, width):
    """Gaussian falloff from a lat/lon polyline, distance in degrees on the sphere (approx)."""
    best = np.full(LAT.shape, 1e9)
    for (a1, o1), (a2, o2) in zip(pts[:-1], pts[1:]):
        o2 = o1 + ((o2 - o1 + 180) % 360 - 180)
        steps = max(2, int(np.hypot(a2 - a1, o2 - o1) / .4))
        for t in np.linspace(0, 1, steps):
            la = a1 + (a2 - a1) * t; lo = o1 + (o2 - o1) * t
            dlo = (LON - lo + 180) % 360 - 180
            d = np.hypot(LAT - la, dlo * np.cos(np.radians(la)))
            best = np.minimum(best, d)
    return np.exp(-(best / width) ** 2)

def blob(la, lo, rla, rlo, power=2.):
    dlo = (LON - lo + 180) % 360 - 180
    r = np.sqrt(((LAT - la) / rla) ** 2 + (dlo / rlo) ** 2)
    return np.clip(1 - r ** power, 0, 1)

VOLCANIC = [
 [(11, -73), (0, -78), (-15, -72), (-30, -69.5), (-46, -73)], [(19, -104), (19, -97), (15, -91), (10, -84)],
 [(49, -122), (41, -122)], [(52, -178), (54, -160), (58, -153)], [(51, 157), (56, 160)], [(31, 131), (36, 138), (43, 143)],
 [(18, 121), (8, 125)], [(5, 95), (-7, 108), (-8, 120)], [(-37, 176), (-39, 175.5)], [(64, -22), (65, -16)],
 [(12, 41), (2, 37), (-3, 37)], [(37.7, 15), (40.8, 14.4)], [(19.5, -155.5), (21, -157)], [(44.5, -110.5), (44.4, -110.6)],
 [(17, -62), (13, -61)],
]
FAULTS = [
 [(35.5, 72), (30, 81), (28, 96)], [(37, 45), (29, 52)], [(40, 27), (39.5, 40), (38, 44)], [(44, 7), (47.3, 14)],
 [(40, -124), (34, -117), (32, -115)], [(41, 48.5), (43.5, 40)],
]

def main(basemap, kgc):
    land, lake = masks(basemap)
    is_land = land > .5
    up, down = relief(basemap)
    km = np.where(is_land, np.clip(up, 0, 5500) / 1000. + .05, 0)
    # Ice sheets read as white on the relief; give them their own domes.
    ant = np.clip((-LAT - 64) / 12, 0, 1)
    km = np.where(is_land & (LAT < -60), 1.6 + 2.0 * ant, km)
    green_ice = blob(73, -41, 9, 14, 2)
    km = np.where(is_land & (green_ice > 0) & (up > 5000), green_ice * 2.8 + .4, km)
    depth = np.clip(-down, 30, 9500) / 1000.
    elev = np.where(is_land, .02 + km * .11, -.04 - depth * .09)
    elev = np.clip(elev, -.99, .99)
    geo = np.zeros((H, W), np.uint8)
    for pts in VOLCANIC: geo |= (dist_to_line(pts, 1.6) > .35).astype(np.uint8) * 1
    for pts in FAULTS + VOLCANIC: geo |= (dist_to_line(pts, 2.2) > .3).astype(np.uint8) * 2
    img = np.stack([np.round(land * 255), np.round((elev + 1) * 127.5), geo.astype(float) * 30], -1).astype(np.uint8)
    write_png(os.path.abspath('art/earth.png'), img)
    zone, forest = climate(kgc, basemap)
    cli = np.stack([zone.astype(float) * 7, np.round(lake * 255), np.round(forest * 255)], -1).astype(np.uint8)
    write_png(os.path.abspath('art/earth_climate.png'), cli)
    print('wrote art/earth.png and art/earth_climate.png, land share', round(float(is_land.mean()), 3))

def write_png(path, img):
    h, w, _ = img.shape
    raw = b''.join(b'\x00' + img[y].tobytes() for y in range(h))
    def chunk(t, d): return struct.pack('>I', len(d)) + t + d + struct.pack('>I', zlib.crc32(t + d) & 0xffffffff)
    data = b'\x89PNG\r\n\x1a\n' + chunk(b'IHDR', struct.pack('>IIBBBBB', w, h, 8, 2, 0, 0, 0)) + chunk(b'IDAT', zlib.compress(raw, 9)) + chunk(b'IEND', b'')
    open(path, 'wb').write(data)

main(sys.argv[1], sys.argv[2])
