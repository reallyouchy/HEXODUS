"""Tileable painterly detail textures for the terrain shader. python3 tools/textures.py
art/brush.png: R grass strokes, G rock cracks and strata, B soft dabs (all greyscale detail, 0.5 = neutral)."""
import numpy as np, os, zlib, struct
N=512
rng=np.random.default_rng(7)
def tile_noise(octaves,base):
    out=np.zeros((N,N))
    for o in range(octaves):
        f=base*2**o
        g=rng.standard_normal((f,f))
        F=np.fft.fft2(g)
        # upsample by zero-padding in frequency space keeps it tileable
        big=np.zeros((N,N),complex)
        h=f//2
        big[:h,:h]=F[:h,:h];big[:h,-h:]=F[:h,-h:];big[-h:,:h]=F[-h:,:h];big[-h:,-h:]=F[-h:,-h:]
        out+=np.real(np.fft.ifft2(big))/(1.6**o)
    out-=out.min();out/=out.max();return out
def strokes(n,length,width,angle_spread,seed):
    r=np.random.default_rng(seed)
    img=np.zeros((N,N))
    yy,xx=np.mgrid[0:N,0:N]
    for _ in range(n):
        cx,cy=r.uniform(0,N,2);a=r.normal(1.2,angle_spread);L=r.uniform(.5,1.)*length;v=r.uniform(-1,1)
        dx,dy=np.cos(a),np.sin(a)
        # wrapped distance to a short segment
        px=(xx-cx+N/2)%N-N/2;py=(yy-cy+N/2)%N-N/2
        t=np.clip(px*dx+py*dy,-L/2,L/2)
        d=np.hypot(px-t*dx,py-t*dy)
        img+=v*np.exp(-(d/width)**2)
    img-=img.min();img/=img.max();return img
grass=.55*strokes(1400,22,1.6,.25,1)+.45*tile_noise(4,8)
cr=tile_noise(5,4)
crack=1-np.exp(-(np.abs(tile_noise(3,6)-.5)/.03)**2)*.8
rock=.5*cr+.5*crack*(.6+.4*tile_noise(3,16))
dabs=.6*strokes(500,14,4,1.5,2)+.4*tile_noise(3,6)
img=np.stack([grass,rock,dabs],-1)
img=(img-img.mean(axis=(0,1)))/img.std(axis=(0,1))*.16+.5
img=np.clip(img*255,0,255).astype(np.uint8)
raw=b''.join(b'\x00'+img[y].tobytes() for y in range(N))
def chunk(t,d):return struct.pack('>I',len(d))+t+d+struct.pack('>I',zlib.crc32(t+d)&0xffffffff)
open(os.path.abspath('art/brush.png'),'wb').write(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',N,N,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(raw,9))+chunk(b'IEND',b''))
print('wrote art/brush.png')
