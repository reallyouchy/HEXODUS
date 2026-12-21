"""Continuous field recordings synthesized from noise and frequency sweeps."""
import numpy as np,subprocess
from scipy.signal import butter,sosfilt
r=np.random.default_rng(41)
rate=24000
n=rate*18
t=np.arange(n)/rate
def band(lo,hi):
 return sosfilt(butter(3,[lo,hi],fs=rate,btype='band',output='sos'),r.normal(size=n))
def write(name,y):
 y/=max(abs(y))
 y*=np.minimum(1,np.minimum(t,18-t)*10)
 subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(rate),'-i','-','-c:a','libvorbis','-q:a','3','audio/'+name+'.ogg'],input=(y*29400).astype('<i2').tobytes(),check=True)
wind=band(60,580)*(.3+.05*np.sin(np.pi*t/3)+.14*np.sin(2*np.pi*t/9))+.03*band(760,2600)
for k in range(19):
 a=r.uniform(1,17)
 x=t[:rate//2]
 pulse=.09*np.sin(6.283*(x*r.uniform(1610,2390)+x*x*2150)+3*np.sin(x*85))*np.sin(2*np.pi*x)**4
 i=round(a*rate)
 wind[i:i+len(x)]+=pulse
write('meadow',wind)
rain=band(70,680)+.68*band(1240,6400)
for k in range(500):
 i=r.integers(300,n-1400)
 rain[i:i+1200]+=r.normal(size=1200)*np.exp(-t[:1200]*124)
write('showers',rain)
