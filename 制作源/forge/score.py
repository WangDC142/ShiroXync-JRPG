"""Original procedural chamber score. No samples, soundfonts or network input.
Two related 6/8 arrangements, hand-entered phrases, plucked strings, soft reeds,
bowed fifths and struck bronze. The tail is folded into the start for looping.
"""
from resource_paths import BEDS, TRACKS
import numpy as np
from scipy import signal
from pathlib import Path
import subprocess
import sys
D=Path(__file__).resolve().parents[2]/'声音'
D.mkdir(exist_ok=True)
R=32000
rng=np.random.default_rng(716529)
def hz(k):return 440.*2.**((k-69)/12.)
def time(s):return np.arange(round(s*R),dtype=np.float32)/R
def env(t,a,d,b=0.):
 return (1.-np.exp(-t/max(.0006,a)))*np.exp(-t/max(.02,d))*(1.-np.exp(-np.maximum(0.,t[-1]-t)/max(.012,b)))
def sine(ph):return np.sin(2*np.pi*ph)
def rngband(t,lo,hi):
 x=rng.standard_normal(len(t));s=signal.butter(2,[lo,hi],btype='bandpass',fs=R,output='sos')
 return signal.sosfilt(s,x).astype(np.float32)
def voice(k,d,kind):
 f=hz(k);t=time(d)
 if kind=='harp':
  phase=f*t+.014*(1.-np.exp(-t*20.))
  y=sine(phase)+.275*sine(phase*2.001)*np.exp(-t*2.65)+.192*sine(phase*3.001)*np.exp(-t*2.86)+.085*sine(phase*4.01)*np.exp(-t*3.616)+.045*sine(phase*6.03)*np.exp(-t*6.217)
  return y*env(t,.004,.726 if k<63 else .528,.13)+rngband(t,1400,4130)*env(t,.001,.016)*.094
 if kind=='reed':
  v=.023*sine(t*4.631)*np.minimum(1.,t*2.0)+.014*sine(t*.75)
  ph=f*t+v
  y=sine(ph)+.211*sine(ph*2.)+.154*sine(ph*3.0)+.057*sine(ph*4)+.022*sine(ph*6.0)
  return (y+rngband(t,1000,4800)*.037)*env(t,.079,2.29,.113)*(.949+.033*sine(t*4.431))
 if kind=='bow':
  y=0.
  for drift,p in [(.99883,.396),(1.0013,.766),(1.0,.049)]:
   ph=f*t*drift+.028*sine(t*(4.31+p))+.014*sine(t*.87+p)
   for n,a in enumerate([.63,.306,.177,.081,.045,.022,.019,.011],1):y+=a*sine(n*ph+p*3.67)
  return y*.59*env(t,.351,5.8,.28)
 if kind=='bass':
  ph=f*t
  return (.79*sine(ph)+.314*sine(ph*2.)+.166*sine(ph*3.)+.053*sine(ph*4.0))*env(t,.045,1.494,.17)
 if kind=='bell':
  return bronze(f,t)
def bronze(f,t):
 y=np.zeros(len(t),dtype='f')
 for ratio,amp,decay in [(.5,.29,1.86),(1.,.8,2.21),(1.002,.294,1.42),(1.191,.107,.81),(1.499,.14,1.79),(2.011,.236,1.21),(2.661,.104,.491),(3.027,.167,.58),(3.998,.087,.273),(5.616,.046,.21)]:
  if ratio*f>R*.414:continue
  y+=amp*sine(f*ratio*t)*env(t,.0044,decay,.233)
 return y
def put(dst,sig,when,gain,pan=.0,loop=True):
 first=int(round(when*R));n=len(dst);i=0
 channels=np.array([np.sqrt(.5-.5*pan),np.sqrt(.5+.5*pan)],dtype='f')
 while i<len(sig):
  at=(first+i)%n if loop else first+i
  if at>=n:break
  k=min(n-at,len(sig)-i)
  dst[at:at+k]+=sig[i:i+k,None]*channels*gain
  i+=k
def room(song,loop=True):
 n=len(song)
 for ear in range(2):
  ir=np.zeros(round(1.958*R));t=np.arange(len(ir))/R
  ir[:]=rng.standard_normal(len(t))*.00553*np.exp(-t*3.71)*np.minimum(1.,t*31.)
  ir=signal.sosfilt(signal.butter(2,5050,btype='low',fs=R,output='sos'),ir)
  for a,x in [(0.027,.082),(.071,.061),(.128,.036),(.216,.028),(.369,.021)]:
   ir[round(R*(a+.0126*ear))]+=x
  ir[0]=.93
  z=signal.fftconvolve(song[:,ear],ir)
  song[:,ear]=z[:n]
  if loop:song[:len(z)-n,ear]+=z[n:]
 return song
def write(s,nm,peak):
 s=s/max(.000001,np.max(np.abs(s)))*peak
 a=np.asarray(s,dtype='<f4',order='C')
 channels=1 if a.ndim==1 else a.shape[1]
 subprocess.run(['ffmpeg','-loglevel','error','-nostdin','-y','-f','f32le','-ar',str(R),'-ac',str(channels),'-i','pipe:0','-c:a','libvorbis','-q:a','5.5',str(D/('脚步声' if nm in ('grass','stone','wood','wet_step','snow_step') else '环境音' if nm in BEDS else '背景音乐' if nm in TRACKS else '交互音效')/(nm+'.ogg'))],input=a.tobytes(),check=True)
 print(nm,round(len(s)/R,1),'sec',flush=True)
def score(wild=False):
 # Bars alternate a short answering figure and a held end note.
 dt=.34615 if not wild else .36629
 bars=32;length=round(R*dt*6*bars);song=np.zeros((length,2),'f')
 changes=[(50,57,62,66,69),(45,57,61,64,69),(47,54,59,62,66),(42,54,57,61,66),(43,55,59,62,67),(50,54,57,62,66),(40,52,55,59,62),(45,52,57,61,64),
 (47,54,59,62,66),(42,54,57,61,66),(43,55,59,62,67),(50,54,57,62,66),(43,55,59,62,67),(40,52,55,59,64),(45,52,57,62,64),(45,52,57,61,64)]
 words=[
 [(66,2),(69,1),(71,2),(74,1)],[(73,3),(69,2),(None,1)],[(66,2),(64,1),(62,2),(59,1)],[(61,4),(None,2)],
 [(59,1),(62,1),(67,1),(69,2),(71,1)],[(69,3),(66,2),(62,1)],[(64,2),(67,1),(66,2),(64,1)],[(61,4),(None,2)],
 [(62,2),(66,1),(71,2),(73,1)],[(69,4),(66,1),(64,1)],[(62,2),(59,1),(55,2),(59,1)],[(62,4),(None,2)],
 [(67,2),(66,1),(64,2),(62,1)],[(59,2),(62,1),(64,2),(67,1)],[(69,2),(66,1),(64,2),(62,1)],[(61,4),(None,2)]]
 for bar in range(bars):
  i=(bar+(8 if wild else 0))%16
  ch=changes[i];when=bar*6*dt;offset=-2 if wild else 0
  def note(k,t,len_,kind,amp,pan):
   if k is None:return
   put(song,voice(k+offset,len_*dt,kind),when+t*dt+rng.uniform(-.007,.008),amp*rng.uniform(.921,1.033),pan)
  note(ch[0]-12,0,6.5,'bass',.172 if not wild else .146,.0)
  for j in [1,2,3]:
   if wild and j==2 and bar%4<2:continue
   note(ch[j]-(12 if j==1 else 0),-.34+j*.064,7.53,'bow',.086 if not wild else .112,[0,-.51,.41,-.11][j])
  seq=[1,2,3,4,3,2] if bar%2==0 else [1,3,4,2,3,4]
  if bar%4==3:seq=[1,2,3,4,2,1]
  for j,index in enumerate(seq):
   if wild and (j in [1,4] or (bar%4==0 and j==5)):continue
   note(ch[index]+(12 if bar>=16 and j in [2,4] and not wild else 0),j,4.59,'harp',.138 if j in [0,3] else .090,-.323)
  pos=.0
  for k,l in words[i]:
   if k is not None:
    if wild:
     if (bar//4)%2==0 and pos>2 and l==1:pos+=l;continue
     note(k+(12 if bar%8 in [6,7] else 0),pos,l+1.12,'harp',.205,.33)
     if l>=2 and bar%4!=0:note(k-12,pos+.05,l+.98,'reed',.088,.22)
    else:
     note(k,pos,l+.47,'reed',.132,.257)
     if bar>=16 or l>=3:note(k+12,pos+.033,4.51,'harp',.079,.419)
   pos+=l
  if bar in [0,8,16,24,28]:note(ch[4]+12,.0,10.,'bell',.038,.39)
  if bar%4==3:note(ch[4],4.06,4.68,'harp',.096,.204)
 write(room(song),'alder' if wild else 'mill_song',.64)
def effects():
 for nm,hz0,sec in [('bell',528.,4.93),('song',792.,5.336),('night',1056.,2.011),('loot',880.,1.437),('quest',660.,1.81)]:
  out=np.zeros((round(R*sec),2),'f')
  for i,ratio in enumerate([1.,1.5,2.] if nm in ['loot','quest','night','song'] else [1.]):
   put(out,bronze(hz0*ratio,time(sec-i*.114)),i*(.096 if nm!='song' else .25),.481**(i*.696),-.12+i*.094,False)
  write(room(out,False),nm,.782)
 for nm,high in [('stone',2.69),('wood',1.62),('grass',4.53)]:
  t=time(.221)
  y=(rngband(t,99,high*1000)*env(t,.002,.029)+.44*rngband(t,166,1044)*env(t,.0024,.056))
  y+=.293*sine(t*(119.-t*266.))*env(t,.003,.026)
  if nm=='wood':y+=.183*sine(t*304.)*env(t,.002,.056)
  write(y,nm,.594)
 t=time(18.)
 wind=np.zeros((len(t),2),'f')
 for j in range(2):
  wind[:,j]=rngband(t,190,1064)*(.37+.088*sine(t/9.)+.072*sine(t/3.+j*.1))+rngband(t,1430,6750)*.039
  for at in ([2.63,3.04,8.63,9.85,15.56] if j else [2.58,3.07,8.62,9.832,15.51]):
   u=time(.266)
   f0=rng.uniform(1733,2410)
   v=sine(f0*u+466.*u*u+1.127*sine(6.*u))*env(u,.043,.077,.059)*.127
   wind[int(at*R):int(at*R)+len(u),j]+=v
 write(wind,'treetops',.64)
if __name__=='__main__':
 effects();score();score(True)
