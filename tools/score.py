"""Original modal score, sound effects and space texture. Run from project root."""
import numpy as np, subprocess
from PIL import Image, ImageDraw
from scipy.ndimage import gaussian_filter
rng=np.random.default_rng(1847)
def sky():
 w,h=2400,1350
 y,x=np.mgrid[:h,:w].astype('f')
 x=x/w-.721;y=y/h-.39
 def noise(n):
  return np.asarray(Image.fromarray(rng.standard_normal((n,2*n)).astype('f')).resize((w,h),Image.Resampling.BICUBIC))
 n=sum(noise(6*2**i)*.69**i for i in range(8))
 m=sum(noise(11*2**i)*.71**i for i in range(7))
 u=x*1.72-y*.44;v=x*.75+y*.901
 r=np.hypot(u,v*2.5)
 theta=np.arctan2(v*2.5,u)
 arms=(np.cos(3*theta+8*np.log(.051+r)+n*.82)+1.2)*.44
 haze=(.32+arms**2)*np.exp(-r*3.6)*np.exp(.41*m+.14*n)
 stars=Image.new('RGB',(w,h))
 d=ImageDraw.Draw(stars)
 for i in range(31000):
  a,b=rng.integers(w),rng.integers(h)
  l=rng.uniform()**6*170+10
  d.point((a,b),tuple(np.clip(np.array([.83,.92,1.1])*l,0,255).astype(int)))
 for i in range(420):
  a,b=rng.integers(w),rng.integers(h)
  col=[(195,225,255),(255,225,170),(130,182,255)][i%3]
  s=1 if i%13 else 2
  d.ellipse((a-s,b-s,a+s,b+s),col)
  if i%13==0:
   for j in range(-15,16):
    c=tuple(int(k*np.exp(-abs(j)*.23)) for k in col)
    d.point((a+j,b),c);d.point((a,b+j),c)
 dot=np.array(stars,dtype='f')
 blue=np.maximum(0,np.exp(.52*n)*np.exp(-np.abs(v+.12)*6))
 core=np.exp(-r*7.5)*np.exp(.18*m)
 base=np.dstack((4+38*haze+431*core+5*blue,9+88*haze+308*core+17*blue,22+135*haze+202*core+32*blue))
 base+=dot+gaussian_filter(dot,[3,3,0])*4
 Image.fromarray(np.uint8(np.clip(base,0,255))).save("art/firmament.jpg",quality=95,subsampling=0)
sky()
sr=24000
def write(name,x,vol=.8):
 x=x/np.max(np.abs(x))*vol
 subprocess.run(['ffmpeg','-loglevel','error','-y','-f','s16le','-ar',str(sr),'-i','-','-c:a','libvorbis','-q:a','5','audio/'+name+'.ogg'],input=(x*32500).astype('<i2').tobytes(),check=True)
def note(f,d,attack=.007,sustain=.28,metal=.2):
 t=np.arange(round(d*sr))/sr
 a=np.minimum(1,t/attack)*np.exp(-t/(d*sustain))*np.minimum(1,(d-t)*8/d)
 return a*sum((1 if i==1 else metal/i)*np.sin(2*np.pi*f*i*t+.14*np.sin(7*t)) for i in (1,2,3,5))
def music():
 data=np.zeros(sr*96)
 def play(at,p,d,level,att=.01):
  f=440*2**((p-69)/12)
  y=note(f,d,att,.32,.43)*level
  k=round(at*sr)
  data[np.arange(k,k+len(y))%len(data)]+=y
 for i,root in enumerate([38,34,41,36,38,34,31,33,38,41,34,36,31,34,36,33]):
  a=i*6
  third=3 if root in [38,31,33] else 4
  chord=[0,7,12,12+third,19,24,26,31]
  for j in range(5):
   play(a+.089*j,root+chord[j],11, .36-j*.046,2)
  for j in range(8):
   k=[2,4,3,5,6,3,4,1][(j+i//4)%8]
   if rng.random()<.75: play(a+j*.75,root+chord[k]+12,4,.15)
  if i%4!=0:
   for j in [0,2,3,5]:
    play(a+.75*j,root+chord[rng.integers(3,7)]+12,3,.13,.38)
  for j in [0,3,4.5]:
   play(a+j,26,1.1,.23)
 for delay,amp in [(.32,.3),(.61,.2),(.93,.19),(.07,.2)]:
  data+=np.roll(data,int(sr*delay))*amp
 write("orbits",data,.57)
music()
for name,chord,gap,dur in [('tap',[760,1140],.026,.16),('turn',[220,330,440],.105,1),('select',[392,586],.052,.33),('discover',[294,440,587,740,880],.115,1.6),('camp',[147,220,294,370],.085,1),('step',[125,105],.09,.17),('trade',[880,1320,1760],.062,.42),('battle',[78,122,66],.065,.56),('gather',[277,330,415],.062,.48),('dawn',[48,97,146,292,438],.16,4)]:
 y=np.zeros(int((dur+len(chord)*gap)*sr))
 for i,f in enumerate(chord):
  n=note(f,dur,metal=.5)
  if name in ['battle','step','dawn']: n+=rng.normal(size=len(n))*.54*np.exp(-np.linspace(0,8,len(n)))
  k=int(i*gap*sr);y[k:k+len(n)]+=n
 write(name,y,.65)
