"""Tileable ground detail for the terrain shader, made procedurally (no outside assets).
python3 tools/ground.py
art/ground_albedo.png  RGBA greyscale detail: R grass, G rock, B sand, A snow (0.5 = neutral)
art/ground_normal.png  RG grass normal xy, BA rock normal xy (0.5 = flat)"""
import numpy as np
from PIL import Image
N=1024
rng=np.random.default_rng(11)
def fnoise(base,octaves,falloff=1.7):
    out=np.zeros((N,N))
    for o in range(octaves):
        f=base*2**o
        g=rng.standard_normal((f,f))
        F=np.fft.fft2(g);big=np.zeros((N,N),complex);h=f//2
        big[:h,:h]=F[:h,:h];big[:h,-h:]=F[:h,-h:];big[-h:,:h]=F[-h:,:h];big[-h:,-h:]=F[-h:,-h:]
        out+=np.real(np.fft.ifft2(big))/(falloff**o)
    out-=out.min();return out/out.max()
def norm01(a):a=a-a.min();return a/a.max()
yy,xx=np.mgrid[0:N,0:N]/N
# Grass: many short blades leaning one way, clumps and bare patches.
blades=np.zeros((N,N))
for k in range(5):
    n=fnoise(64*2**(k%2),2)
    ang=.9+.25*k
    stripe=np.sin((xx*np.cos(ang)+yy*np.sin(ang))*N*(.9+.2*k)+n*14)
    blades+=np.maximum(stripe,0)**3*(.5+n)
grass_h=norm01(.45*norm01(blades)+.35*fnoise(8,4)+.2*fnoise(32,3))
grass_a=norm01(.55*grass_h+.45*fnoise(4,3))
# Rock: strata bands warped by noise, ridged cracks, lumps.
warp=fnoise(4,3)
strata=.5+.5*np.sin((yy+warp*.25)*2*np.pi*22)
ridged=1-np.abs(fnoise(6,5)*2-1)
def cells(count,seed):
    r=np.random.default_rng(seed);pts=r.uniform(0,1,(count,2))
    d1=np.full((N,N),9.);d2=np.full((N,N),9.)
    for px,py in pts:
        dx=np.abs(xx-px);dx=np.minimum(dx,1-dx);dy=np.abs(yy-py);dy=np.minimum(dy,1-dy)
        d=np.hypot(dx,dy*1.6)
        d2=np.where(d<d1,d1,np.minimum(d2,d));d1=np.minimum(d1,d)
    return d2-d1,d1
edge,_=cells(70,3)
edge2,_=cells(260,4)
cracks=np.exp(-(edge/.006)**2)*.8+np.exp(-(edge2/.003)**2)*.4
rock_h=norm01(.25*ridged+.1*strata+.3*fnoise(16,4)+.35*np.minimum(edge*12,1)-.4*cracks)
rock_a=norm01(.45*fnoise(16,4)+.2*ridged+.1*strata+.25*np.minimum(edge*10,1)+.15*fnoise(48,2)-.45*cracks)
# Sand: wind ripples. Snow: soft drifts.
rip=np.sin((xx*.8+yy*.6+fnoise(4,2)*.05)*2*np.pi*90)
sand_a=norm01(.35*rip+.65*fnoise(32,4))
snow_a=norm01(fnoise(6,4))
def to8(a,contrast=.16):
    a=(a-a.mean())/a.std()*contrast+.5
    return np.clip(a*255,0,255).astype(np.uint8)
alb=np.stack([to8(grass_a),to8(rock_a,.2),to8(sand_a,.1),to8(snow_a,.08)],-1)
Image.fromarray(alb,'RGBA').save('art/ground_albedo.png')
def normal_xy(h,strength):
    dx=(np.roll(h,-1,1)-np.roll(h,1,1))*strength
    dy=(np.roll(h,-1,0)-np.roll(h,1,0))*strength
    n=np.stack([-dx,-dy,np.ones_like(h)],-1);n/=np.linalg.norm(n,axis=-1,keepdims=True)
    return n[...,0],n[...,1]
gx,gy=normal_xy(grass_h,18)
rx,ry=normal_xy(rock_h,26)
nm=np.stack([gx,gy,rx,ry],-1)*.5+.5
Image.fromarray(np.clip(nm*255,0,255).astype(np.uint8),'RGBA').save('art/ground_normal.png')
print('wrote art/ground_albedo.png and art/ground_normal.png')
