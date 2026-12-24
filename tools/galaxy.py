"""Bakes art/space/galaxy.webp, the plan of the home galaxy: light in RGB, dust in alpha.
art/galaxy.gdshader gives it depth. The arms follow src/galaxy.gd: angle = arm * 90 deg + 4.2 t."""
import sys, numpy as np
from PIL import Image
N = int(sys.argv[2]) if len(sys.argv) > 2 else 2048
rng = np.random.default_rng(11)
def noise(u, v, seed, pv):
    """Smooth value noise, periodic in v with period pv."""
    g = np.random.default_rng(seed).random((512, 512)).astype(np.float32)
    a, b = np.floor(u).astype(int), np.floor(v).astype(int)
    f, h = u - a, v - b
    f, h = f*f*(3-2*f), h*h*(3-2*h)
    q = lambda i, j: g[i % 512, (j % pv) % 512]
    return (q(a,b)*(1-f)+q(a+1,b)*f)*(1-h)+(q(a,b+1)*(1-f)+q(a+1,b+1)*f)*h
def fbm(u, v, seed, pv, n=6):
    s = 0; a = .5
    for k in range(n): s = s + a*noise(u*2**k, v*2**k, seed+k, pv*2**k); a *= .52
    return s
y, x = np.mgrid[0:N, 0:N].astype(np.float32)
x = (x+.5)/N*120-60; y = (y+.5)/N*120-60
r = np.hypot(x, y); t = r/48; a = np.arctan2(y, x)
w = (a - 4.2*t)                      # constant along an arm
turn = lambda k: (w/(2*np.pi)*k) % k
warp = fbm(r*.22, turn(8), 3, 8, 4)-.5
s = (w/(np.pi/2) + .5 + warp*.34) % 1.0 - .5     # -0.5..0.5 across an arm
flow = fbm(r*.30, turn(20), 20, 20, 7)
fine = fbm(r*1.1, turn(56), 40, 56, 5)
knots = fbm(r*2.0, turn(120), 60, 120, 4)
wide = .13+.05*t
arm = np.exp(-(s/wide)**2)
edge = 1/(1+np.exp((t-1.02-.22*(flow-.5))*13)); fade = np.exp(-t*1.25)
inner = 1/(1+np.exp(-(t-.12)*26))
lit = lambda q, lo, hi: np.clip((q-lo)/(hi-lo), 0, 1)**2*(3-2*np.clip((q-lo)/(hi-lo), 0, 1))
gas = arm*(.18+1.25*lit(flow, .34, .72))*(.45+1.1*lit(fine, .3, .7))*edge*inner
spur = np.exp(-(((s*2+.55*fine) % 1-.5)/.13)**2)*lit(flow, .42, .7)*edge*inner*.22
old = np.exp(-t*3.2)*.42*(.8+.4*flow)*edge
blue = np.array([.30,.52,1.0]); teal=np.array([.22,.78,.86]); violet=np.array([.62,.38,1.0]); gold=np.array([1.0,.74,.42]); pink=np.array([1.0,.22,.46])
hue = fbm(r*.16, turn(6), 80, 6, 3)[...,None]
cool = blue*(1-lit(hue,.5,.68))+teal*lit(hue,.5,.68); cool = cool*(1-lit(hue,.46,.32)*.8)+violet*lit(hue,.46,.32)*.8
warmth = np.clip(np.exp(-t*4.0)*1.5, 0, 1)[...,None]
col = (gas+spur)[...,None]*(cool*(1-warmth)+gold*warmth)*(.55+.9*fade[...,None]) + old[...,None]*gold*[1,.92,.85]
core = np.exp(-(s/.05)**2)*lit(knots,.5,.72)*gas
col += core[...,None]*np.array([.8,.9,1.0])*.9
# Star nurseries glow rose along the arms; young clusters sparkle.
for k in range(620):
    tt = .16+.84*rng.random()**.8; m = rng.integers(4); an = m*np.pi/2+4.2*tt+rng.normal(0,.085); rr = tt*48
    cx, cy = (np.cos(an)*rr+60)/120*N, (np.sin(an)*rr+60)/120*N; rad = (.12+.5*rng.random()**3.5)/120*N
    R = int(rad*5)+2; X, Y = int(cx), int(cy)
    if not (R < X < N-R and R < Y < N-R): continue
    yy, xx = np.mgrid[Y-R:Y+R, X-R:X+R]; d = np.hypot(xx-cx, yy-cy)/rad
    d = d*(.55+.95*knots[Y-R:Y+R, X-R:X+R])
    tint = pink if rng.random() < .62 else (np.array([.35,.95,.95]) if rng.random() < .5 else np.array([.7,.82,1.0]))
    col[Y-R:Y+R, X-R:X+R] += (np.exp(-d*d)*.75)[...,None]*tint*(.4+.6*rng.random())+(np.exp(-d*d*9)*.8)[...,None]
# Dust hugs the inner edge of each arm and frays outward in feathers.
lane = np.exp(-((s+.135)/.055)**2)*lit(flow+.35*fine,.36,.72)
fray = np.exp(-((s+.02)/.2)**2)*lit(fbm(r*.8,turn(40),100,40,6),.5,.68)*.75
dust = np.clip((lane*1.15+fray)*edge*(1-np.exp(-(t/.07)**2)), 0, 1)
rgb = 1-np.exp(-col*1.5)
out = np.dstack([rgb, dust]); out = (np.clip(out,0,1)**[.6,.6,.6,1]*255+rng.random((N,N,1))*.9).astype(np.uint8)
Image.fromarray(out,'RGBA').save(sys.argv[1], quality=90, alpha_quality=90, method=4, exact=True)
