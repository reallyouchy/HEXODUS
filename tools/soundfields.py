"""Original environmental loops and action Foley. Run from the project root.
All source samples are deterministic filtered noise or generated waveforms.
No input audio and no changes to music or existing recordings.
"""
import numpy as np
from scipy.signal import butter,sosfilt
import subprocess
rng=np.random.default_rng(7812)
rate=24000
duration=19
n=duration*rate
t=np.arange(n)/rate
tau=np.pi*2
def band(lo,hi):
    v=sosfilt(butter(3,[lo,hi],fs=rate,btype='band',output='sos'),rng.normal(size=n))
    return v/v.std()
def amp(cycles,phase=0):
    return .5+.5*np.sin(t*tau*cycles/duration+phase)
def hit(y,start,v):
    offset=int(rate*start)
    y[offset:offset+len(v)]+=v
def save(key,y,loop=True):
    if loop:
        # Overlap the tails using a constant-power fade across one second.
        a=np.linspace(0,np.pi/2,rate)
        y[:rate]=y[:rate]*np.sin(a)+y[-rate:]*np.cos(a)
        y=y[:-rate]
    y=np.tanh(y/(y.std()*3.6))*.74
    subprocess.run(['ffmpeg','-y','-loglevel','error','-f','s16le','-ar',str(rate),'-i','-','-c:a','libvorbis','-q:a','4','audio/'+key+'.ogg'],input=(y*32760).astype('<i2').tobytes(),check=True)
low=band(65,280)
air=band(330,950)
hiss=band(1700,6900)
rush=amp(4,.4+.52*amp(3))
save('tideline',(.48*low+.32*air)*(.47+.6*rush)+.32*hiss*(.076+.88*rush**3))
save('dunes',low*(.36+.41*amp(3))+.15*air*amp(5)+.085*hiss*amp(7)*amp(2))
save('ridgewind',low*.45+band(367,396)*(.04+.16*amp(3))+.14*air+.07*hiss*amp(5))
save('caldera',band(42,120)*(.48+.3*amp(4))+.09*low+.11*hiss*amp(3)**4)
y=low*.17+.31*air+band(950,4700)*.23
for j in range(690):
    x=t[:1412];f=rng.uniform(500,2450)
    hit(y,rng.uniform(0,18.9),rng.uniform(.22,1.07)*np.sin(tau*f*(x+x*x*2))*np.exp(-x*87))
save('brook',y)
y=.26*low+.12*air+.085*hiss
for j in range(411):
    x=t[:960];v=rng.normal(size=len(x))
    hit(y,rng.uniform(0,18.9),rng.uniform(.22,2.3)*v*np.exp(-x*rng.uniform(160,600)))
save('embers',y)
for key in ['reedbed','canopy','crickets','boreal']:
    y=low*.21+.125*air+.076*hiss*amp(11)
    for j in range(28 if key=='canopy' else 14):
        base=rng.uniform(.2,17.85)
        if key=='reedbed':
            x=t[:8800];v=np.sin(tau*419*x+4*np.sin(48*x))*np.sin(56*x)**8
        elif key=='crickets':
            x=t[:13900];v=.28*np.sin(tau*3801*x+3*np.sin(41*x))*np.sin(111*x)**6
        else:
            x=t[:rng.integers(3830,9238)]
            pitch=rng.uniform(1570,2900) if key=='canopy' else rng.uniform(1020,1840)
            v=np.sin(tau*(pitch*x+rng.uniform(-600,900)*x*x)+5*np.sin(76*x))*.62
        v*=np.sin(np.linspace(0,np.pi,len(x)))**2
        hit(y,base,v)
        hit(y,base+.265,v*.35)
    save(key,y)
for name,metal in [('workyard',False),('foundry',True)]:
    y=.27*low+.07*air
    for j in range(5):
        for k in range(3):
            x=t[:10000];sec=1+j*3.6+.49*k
            v=hiss[:len(x)]*np.exp(-x*184)
            for freq in ([674,1672,3241] if metal else [139,220,577]):
                v+=np.sin(x*tau*freq)*np.exp(-x*(12 if metal else 52))*.69
            hit(y,sec,v)
    save(name,y)
for name in ['footfall','brushwood','tentpeg']:
    y=np.zeros(rate)
    for sec in ([.04,.27] if name=='footfall' else [.03,.18,.39]):
        x=t[:6500];v=low[:len(x)]+hiss[:len(x)]*(.54 if name=='brushwood' else .13)
        if name=='tentpeg':v+=np.sin(tau*390*x)*1.5
        hit(y,sec,v*np.minimum(1.,x*240)*np.exp(-x*(21 if name=='brushwood' else 34)))
    save(name,y[:16800],False)
