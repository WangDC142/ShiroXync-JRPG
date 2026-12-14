"""Render original stereo cues for the Echo Well. No samples needed.
Python 3 / NumPy / SciPy / FFmpeg. Run from any directory.
Keep impact positions in sync with scripts/dragon.gd. Both speeds are baked
so double speed sounds like the same creature and does not pitch up an octave.
"""
from pathlib import Path
import numpy as np
from scipy.io import wavfile
from scipy import signal
import subprocess, sys
OUT=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2]/'audio'
OUT.mkdir(exist_ok=True,parents=True)
rng=np.random.default_rng(62205243)
hz=48000
tau=2.*np.pi
def norm(x):
    return x/max(1.e-9,np.max(np.abs(x)))
def begin(seconds):
    global t, mix
    t=np.arange(round(seconds*hz))/hz
    mix=np.zeros((len(t),2))
def basis(f):
    return np.cumsum(np.broadcast_to(f,t.shape))*tau/hz
def noise(a,b):
    return norm(signal.sosfilt(signal.butter(3,(a,b),fs=hz,btype='bandpass',output='sos'),rng.normal(size=len(t))))
def u(at,d):
    return np.clip((t-at)/d,0.,1.)
def hit(at,release,attack=.0016):
    x=np.maximum(t-at,0.)
    return norm(np.exp(-x/release)*(-np.expm1(-x/attack)))
def layer(sound,gain,pan=0.):
    p=(np.clip(pan,-1.,1.)+1)*np.pi*.25
    mix[:,0]+=sound*gain*np.cos(p)
    mix[:,1]+=sound*gain*np.sin(p)
def bell(at,root,level,tail=.64,pan=0.):
    y=0
    for ratio,amplitude,d in [(1,.72,1.),(2.004,.4,.85),(2.731,.27,.62),(4.145,.25,.45),(5.431,.117,.28),(8.912,.066,.17)]:
        y+=np.sin(tau*root*ratio*(t-at))*amplitude*hit(at,tail*d,.0022)
    layer(y,level,pan)
    layer(noise(681,3812)*hit(at,.034),level*.89,pan)
def flap(at,d,low=220,level=.6,pan=0.):
    q=u(at,d)
    a=np.sin(np.pi*q)**1.56
    v=(noise(low*.46,low*1.92)+.62*noise(low*2.,low*4.2)+.32*noise(2311,6836))
    layer(v*a,level,pan)
    layer(np.sin(basis(162.-119.*q))*a,.18*level,pan)
def boom(at,level=1.,decay=.22,pan=0.):
    x=np.maximum(.0,t-at)
    pitch=39.+57.*np.exp(-x/.14)+180.*np.exp(-x/.012)
    y=(.72*np.sin(basis(pitch))+.41*np.sin(basis(pitch*1.69)))*hit(at,decay)
    layer(y,level,pan)
    layer((noise(58,305)+.48*noise(543,1177))*hit(at,.93*decay),level*1.34,pan)
    layer(noise(1307,5981)*hit(at,.048),level*.79,pan)
def throat(at,d,note,level,pan):
    q=u(at,d)
    trem=noise(18,37)
    pitch=note*(1.03+.27*np.sin(q*3.17)-.41*q+.13*trem)
    phase=basis(pitch)
    saw=np.tanh(1.7*(np.sin(phase)+.67*np.sin(2.012*phase+.4)+.56*np.sin(3.06*phase+.53)+.47*np.sin(4.03*phase)))
    saw*=1.+.35*np.sin(phase*.423)+.36*noise(14.,72.)
    saw+=noise(88.,1907)*.86
    y=sum(weight*signal.lfilter(*signal.iirpeak(root,Q,fs=hz),saw) for root,Q,weight in [(116,1.72,.68),(249,2.,1.26),(562,2.2,1.16),(1079.,3.4,.7),(1645.,2.1,.44)])
    env=np.sin(np.pi*q**.66)**1.18
    layer(norm(y)*env,level,pan)
    layer((noise(113,471)+noise(605,1341)*.43)*env,level*.58,pan)
def slices(at,pan,high):
    flap(at-.294,.43,836.,1.16,pan)
    q=u(at-.185,.27)
    layer(np.sin(basis(high*(1.-q*.79)))*np.sin(q*np.pi)**2,.18,pan)
    for j in range(3):
        p=at-.029+j*.033
        layer(noise(921+j*360,4776+j*865)*hit(p,.058),.74,pan-.12+j*.11)
    boom(at,.71,.14,pan)
def tinkle(at,pitches,step=.069,gain=.21):
    for j,f in enumerate(pitches):
        bell(at+j*step,f,gain,.21,(-1 if j%2 else 1)*.46)
def rumble(at,d):
    q=u(at,d)
    layer((noise(39.,113)+.64*noise(164.,377))*np.sin(np.pi*q)**1.06,.81)
def write(key,prefix="wyrm_",both=True):
    y=signal.sosfilt(signal.butter(2,[34.,12120.],fs=hz,btype='band',output='sos'),mix,axis=0)
    y=np.tanh(norm(y)*1.49)
    stereo=y.copy()
    for delta,gain in [(.022,.096),(.043,.099),(.081,.071),(.177,.051),(.234,.034),(.322,.023)]:
        i=round(delta*hz)
        stereo[i:]+=gain*y[:-i,::-1]
    stereo=norm(stereo)*.8
    fade=int(.094*hz)
    stereo[-fade:]*=np.cos(np.linspace(0.,np.pi/2,fade))[:,None]**2
    stereo[:160]*=np.linspace(.0,1.,160)[:,None]
    out=OUT/(prefix+key+'.wav')
    wavfile.write(out,hz,np.round(stereo*32767).astype('<i2'))
    if not both:return
    # Tempo preserving compression. Pad/trim to match the exact action clock.
    proc=subprocess.run(['ffmpeg','-v','error','-nostdin','-i',str(out),'-filter:a','atempo=2.0','-f','f32le','-'],capture_output=True,check=True)
    q=np.frombuffer(proc.stdout,dtype='<f4').reshape(-1,2)
    data=np.zeros((len(t)//2,2))
    n=min(len(q),len(data));data[:n]=q[:n]
    assert np.isfinite(data).all() and n>len(data)*.955
    data[-1800:]*=np.linspace(1.,.0,1800)[:,None]
    wavfile.write(OUT/(prefix+key+'_fast.wav'),hz,np.round(norm(data)*.8*32767).astype('<i2'))
    print(key,len(t)/hz,round(20*np.log10(np.sqrt(np.mean(stereo**2))),2),'dB RMS',flush=True)
if __name__=="__main__":
    begin(4.53)
    rumble(.0,4.4)
    bell(.049,146.83,.39,1.59,-.32)
    bell(.475,220.,.27,1.25,.24)
    for n,at in enumerate([.28,.892,1.523]):
        flap(at,.547,151.+n*26,1.39,-.82+n*.226)
        flap(at+.068,.365,854.,.42,-.52+n*.188)
    boom(2.05,.93,.292,-.28)
    tinkle(2.11,[932,740,587.33,440,369.99],.034,.127)
    throat(2.488,1.72,88.,1.76,-.25)
    throat(2.658,1.52,63.,.97,.11)
    bell(2.644,293.66,.33,1.17)
    write('entry')
    begin(1.64)
    flap(.0,.84,708,.69)
    for i,f in enumerate([293.66,440.,587.33,880.]):bell(.032+.119*i,f,.185,.57,.6-i*.38)
    boom(.56,.66,.255)
    throat(.35,1.08,127.,.69,-.22)
    write('shift')
    begin(2.14)
    throat(.0,.976,71.,1.06,-.37)
    boom(.32,.7,.39)
    flap(.44,1.51,346.,.74)
    tinkle(.453,[1174.66,987.77,880.,739.99,587.33,440.,293.66],.097,.19)
    bell(.87,146.83,.38,.91)
    write('defeat')
    begin(2.87)
    throat(.0,.82,81.,1.2,-.36)
    flap(.491,.63,243.,1.18,np.linspace(-.63,.59,len(t)))
    slices(1.13,.24,995.)
    throat(1.33,.715,118.,.81,.26)
    slices(1.89,.45,1341.)
    flap(2.11,.65,275.,1.,-.25)
    write('talon')
    begin(3.18)
    throat(.073,1.17,77.,1.4,-.48)
    rumble(.46,2.68)
    flap(.71,1.54,533.,1.03,np.linspace(-.37,.59,len(t)))
    q=u(.956,1.88)
    layer((noise(83,543)*1.49+noise(447,2481)+noise(1701,7344)*.43)*np.sin(q*np.pi)**.794,1.06)
    for j in range(28):
        a=1.14+rng.uniform(.0,1.43)
        layer(noise(1568.,6414.)*hit(a,.023,.00074),.31,rng.uniform(-.6,.6))
    boom(1.43,.71,.29,.24);boom(2.07,.88,.36,.36)
    write('breath')
    begin(3.16)
    flap(.0,.966,221.,1.32,-.37)
    for i,at in enumerate([1.24,1.71,2.24]):
        bell(.225+.182*i,[587.33,739.99,880.][i],.31,.486,-.42+.22*i)
        flap(at-.517,.566,1312.,1.12,-.61+u(at-.51,.52)*1.16)
        boom(at,.55,.113,.32)
        tinkle(at,[1479.98,1174.66,880.],.036,.193)
    flap(2.42,.554,184.,.78,-.27)
    write('prism')
    begin(3.12)
    rumble(.05,3.)
    throat(.056,1.17,97.,1.06,-.39)
    for i in range(12):
        a=.61+.105*i
        layer(noise(1880,9450)*hit(a,.022),.347,.4*(-1 if i%2 else 1))
        bell(a,360.+112.*i,.076,.081)
    flap(1.187,.72,1104.,.94)
    for a in [1.823,1.88,2.07,2.19]:
        layer(noise(1187,8580)*hit(a,.049,.00057),1.,rng.uniform(-.47,.54))
    boom(1.87,1.,.419,.22)
    boom(2.089,.65,.38,-.13)
    write('thunder')
    begin(3.31)
    flap(.008,.679,216.,1.51,-.48)
    for i,at in enumerate([1.33,2.12]):
        flap(at-.58,.61,437+123*i,1.22)
        boom(at,1.,.336,.184)
        for j in range(7):
            a=at+.028+.053*j
            layer(noise(179,1131)*hit(a,.087),.68,rng.uniform(-.51,.56))
            bell(a,391.+j*84.,.091,.086)
    write('quake')
    begin(4.69)
    rumble(.0,4.53)
    throat(.112,1.55,79.,1.21,-.39)
    for i,f in enumerate([146.83,220.,293.66,440.]):bell(.062+i*.431,f,.362,.99,-.3+i*.17)
    for j,at in enumerate([2.11,2.63,3.36]):
        flap(at-.78,.79,1017.-j*196.,1.41)
        boom(at,.59+j*.193,.164+j*.119,.24)
        tinkle(at,[880.,739.99,587.33,440.],.031,.12)
    bell(3.36,146.83,.5,.92)
    bell(3.496,293.66,.33,.76)
    write('midnight')
