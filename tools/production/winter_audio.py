"""Original soundtrack and effects for Frostbell. Requires numpy, scipy and the FFmpeg CLI.
python winter_audio.py [path-to-Godot-project/audio]
Everything is synthesized here. Nothing is sampled from the reference movie.
"""
from pathlib import Path
import sys
import numpy as np
from scipy import signal
import subprocess
r=np.random.default_rng(721211)
sr=44100
pi=np.pi
dest=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2]/'audio'
dest.mkdir(exist_ok=True,parents=True)
def tfor(d):return np.arange(int(round(d*sr)))/sr
def band(y,a,b):
    return signal.sosfilt(signal.butter(2,[a,b],fs=sr,output='sos',btype='bandpass'),y)
def note(m):return 440.*2**((m-69)/12)
def unit(x):return x/(1.e-7+np.max(abs(x)))
def envelope(t,hit,release,att=0):
    return (1.-np.exp(-t/hit))*np.exp(-t/release)*np.clip((t[-1]-t)/(.07+att),0.,1.)
def filename(name,arr,amp=.8,remove_dc=True):
    if remove_dc:arr=arr-np.mean(arr,axis=0)
    arr=np.asarray(arr,dtype='float64')
    arr=unit(arr)*amp
    subprocess.run(['ffmpeg','-nostdin','-loglevel','error','-y','-f','f32le','-ar',str(sr),'-ac',str(1 if arr.ndim==1 else arr.shape[1]),'-i','pipe:0','-c:a','libvorbis','-q:a','5',str(dest/(name+'.ogg'))],input=arr.astype('<f4').tobytes(),check=True)
    print(name,round(len(arr)/sr,3),round(20*np.log10(np.mean(arr**2)**.5),2),flush=True)
def bell(f,d=4.7,hard=.65):
    t=tfor(d)
    x=np.zeros(len(t))
    for i,(mul,w,life) in enumerate([(0.5,.181,.44),(1.,1.,.43),(1.0032,.45,.46),(1.199,.32,.31),(1.51,.175,.25),(2.003,.532,.32),(2.756,.201,.23),(3.262,.12,.17),(4.13,.13,.15),(5.43,.063,.114),(6.9,.04,.08)]):
        if f*mul>sr*.475:continue
        env=envelope(t,.0041,d*life*.64,.48)
        x+=np.sin(t*2*pi*f*mul)*w*env*(1. if i<3 else hard)
    x+=band(r.normal(0,1,len(t)),2400.,6800.)*envelope(t,.0008,.021)*.12*hard
    return unit(x)
def struck(m,d=4.25,style=0):
    f=note(m);t=tfor(d)
    y=np.zeros_like(t)
    e=[1.,.43,.22,.132,.093,.037,.026] if style==0 else [1.,.092,.042,.035,.011]
    tau=1.8*(440./f)**.35 if style==0 else .89
    for i,w in enumerate(e):
        n=i+1
        phase=f*n*2*pi*t*np.sqrt(1.+.000084*n*n)
        atk=.007+.001*n if style==0 else .003
        y+=w*(.648*np.sin(phase)+.352*np.sin(phase*1.00127))*envelope(t,atk,tau/(.865+n*.135),.31)
    if style==1:y+=.13*np.sin(2*pi*f*4.083*t)*envelope(t,.0023,.56)
    y+=band(r.normal(0,1,len(t)),586.,4300.)*envelope(t,.0013,.032)*.043
    return unit(y)
def air(m,d,reed=False):
    f=note(m);t=tfor(d)
    phase=2*pi*f*t
    slow=np.sin(2*pi*.319*t+.77*m)
    amp=.76+.076*slow+.109*np.sin(2*pi*.419*t+m)
    env=(np.sin(pi*np.minimum(1.,t/d))**.87)*amp
    wobble=.031*np.sin(2*pi*4.2*t+m)+.037*slow
    base=np.sin(phase+wobble)+.58*np.sin(phase*.9981+.36*wobble+1.241)+.38*np.sin(phase*1.0021+.67)
    base+=.294*np.sin(phase*2.0012)+.127*np.sin(3.*phase-.021*slow)
    if reed:base+=.23*np.sin(phase*2.)+.181*np.sin(phase*4.+wobble)+.043*np.sin(phase*6.-wobble)
    else:base+=.095*np.sin(phase*2.998+wobble)+.054*np.sin(phase*4.002+.026*slow)
    return base*env*.42
def layer(dst,src,t,level=1.,pan=0.):
    ix=int(round(t*sr))%len(dst)
    gains=np.sqrt([.5-.5*pan,.5+.5*pan])*level
    for j in range(2):
        n=min(len(dst)-ix,len(src))
        dst[ix:ix+n,j]+=src[:n]*gains[j]
        if n<len(src):dst[:len(src)-n,j]+=src[n:]*gains[j]
def chamber(data,decay,wet=.31,wrap=True):
    t=tfor(decay*1.6)
    for j in range(2):
        ir=band(r.normal(0,1,len(t)),145.,6100.)*np.exp(-5.75*t/decay)
        ir[:int(sr*.023)]=0.
        for delay,g in [(.026,.39),(.051,.236),(.075,.135)]:
            ir[int((delay+.003*j)*sr)]+=g*31.
        ir*=1./np.sqrt((ir**2).sum())
        out=signal.oaconvolve(data[:,j],ir,mode='full')
        n=len(data)
        if wrap and len(out)-n<n:out[:len(out)-n]+=out[n:]
        data[:,j]+=out[:n]*wet
    return data
def score():
    # Triple metre, two intertwined eight-bar phrases, then a variation.
    beat=60./66.; length=beat*96.
    beds=np.zeros((round(length*sr),2))
    keys=np.zeros_like(beds)
    choir=np.zeros_like(beds)
    chords=[(38,45,53,57,64),(34,41,53,57,62),(41,48,53,57,60),(36,43,52,55,62),
            (31,43,50,58,65),(38,45,53,57,65),(34,46,53,57,62),(33,45,52,55,61),
            (38,45,53,60,64),(36,43,52,57,62),(34,41,50,57,65),(41,48,52,57,60),
            (31,43,50,57,58),(34,46,53,57,62),(33,45,52,55,62),(38,45,52,53,57)]
    tune=[[69,None,72],[76,74,None],[69,None,67],[64,None,None],[65,67,69],[72,None,69],[65,None,62],[64,None,None],
          [69,72,76],[79,None,76],[77,76,74],[72,None,69],[70,None,67],[69,65,None],[64,61,64],[62,None,None]]
    for bar in range(32):
        start=bar*3*beat
        chord=chords[bar%16]
        for i,(m,g) in enumerate(zip(chord,[.285,.177,.136,.093,.077])):
            prog=start+(.033*i)-.38
            layer(beds,air(m,3*beat+1.84),prog,g,(-1)**i*.26)
            if i!=1:layer(choir,air(m+12*(i==0),3*beat+2.077,True),prog,g*.96,(-1)**(i+bar)*.396)
        pattern=([0,1,2,3,4,3],[0,2,3,4,2,1],[0,1,2,4,3,2],[0,1,3,2,4,1])[bar%4]
        for j,which in enumerate(pattern):
            if j==5 and bar%2==1:continue
            if bar in [7,15,31] and j>2:continue
            m=chord[which]+(12 if which==0 and bar%3==1 else 0)
            layer(keys,struck(m,3.8),start+(j*.5)*beat+r.uniform(-.011,.012),[.34,.16,.187,.156,.162,.101][j]*r.uniform(.9,1.07),-.197+j*.06)
        for j,m in enumerate(tune[bar%16]):
            if m is None:continue
            vol=[.438,.28,.334][j]
            mt=start+j*beat+.021+r.uniform(-.012,.019)
            layer(keys,struck(m,4.46),mt,vol,.128)
            if (j==0 and bar%2==0) or (bar>=16 and j==2):
                layer(keys,struck(m+12,3.1,1),mt+.041,.154 if bar>=16 else .123,-.41)
            if bar>=16 and j==0 and bar%4!=3:
                layer(choir,air(m,beat*3.9,True),mt-.1,.153,.178)
        if bar in [1,6,10,17,22,26,30]:
            layer(choir,bell(note(chord[4]+12),5.55,.29),start+beat*1.56,.083,-.36)
    main=chamber(beds+keys*.88,3.13,.337)
    filename("frost",main,.707)
    hall=chamber(beds*.56+choir*.945+keys*.54,5.39,.47)
    filename("choir",hall,.65)
def design():
    wind=np.zeros((sr*22,2))
    for i in range(2):
        t=tfor(25.)
        lfo=.56+.13*np.sin(2*pi*.173*t+i*.37)+.129*np.sin(2*pi*.083*t+.65*i)+.09*np.sin(2*pi*.4*t)
        y=unit(band(r.normal(size=len(t)),55.,315.))*lfo
        y+=unit(band(r.normal(size=len(t)),538.,3477.))*.19*lfo
        y+=unit(band(r.normal(size=len(t)),386.,478.))*(lfo**3)*.163
        env=np.clip(t/3.,0,1)*np.clip((25.-t)/3.,0.,1.)
        y*=env
        wind[:,i]=y[:len(wind)];wind[:len(y)-len(wind),i]+=y[len(wind):]
    filename("wind",wind,.31)
    fire=np.zeros((sr*10,2))
    for j in range(330):
        t=tfor(.101)
        z=band(r.normal(0.,1.,len(t)),214.,6983.)
        x=z*np.exp(-t/r.uniform(.0011,.012))
        layer(fire,x,r.uniform(0.,10.),r.uniform(.02,.82)**2,r.uniform(-.92,.92))
    for j in range(2):fire[:,j]+=unit(band(r.normal(size=len(fire)),85.,486.))*.26
    filename("fire",fire,.494)
    for name,d,mel in [('bell',6.72,[(0.,74,1.)]),('answer',10.2,[(0.,62,1.),(1.59,69,.72),(3.16,74,.613),(3.205,77,.268),(4.78,81,.24)]),('votive',3.18,[(0.,86,.79),(.108,93,.38)]),('talk',.78,[(0.,74,.71)]),('page',1.08,[(0.,74,.72),(.089,81,.42)]),('tick',.35,[(0.,81,.52)])]:
        out=np.zeros((int(d*sr),2))
        for a,m,v in mel:
            b=bell(note(m),min(d-a-.01,5.52),.758) if d>3. else struck(m,d-a-.031,1)
            layer(out,b,a,v,0.)
        out=chamber(out,min(d,3.3),.399,False)
        filename(name,out,.677 if d>4. else (.38 if d>2. else .229))
    t=tfor(1.29)
    door=unit(band(r.normal(size=len(t)),139.,634.))*envelope(t,.073,.103)
    for j in [.0,.277]:
        u=np.maximum(t-j,0.)
        door+=.6*envelope(u,.003,.059)*(np.cos(86.*u*2*pi)+.24*np.cos(383.*u*2*pi))
    door+=.088*np.sin(2*pi*(t*327.+2.48*np.sin(t*7.)))*envelope(t,.11,.168)
    filename("door",door,.45)
    for i in range(6):
        t=tfor(.58)
        x=r.normal(size=t.size)
        roll=[.061,.064,.042,.037,.047,.041][i]
        sole=unit(band(x,82.,460.))*envelope(t,.0015,roll)
        band1,band2=[(682,5930),(566,5420),(293,3170),(266,2760),(215,1580),(162,1366)][i]
        scuff=unit(band(r.normal(size=t.size),band1,band2))*envelope(t,.012,.049)
        if i<2:scuff+=unit(band(r.normal(size=t.size),3900.,7100.))*envelope(t,.033,.061)*.38
        tone=[86.,87.,109.,117.,138.,146.][i]
        low=np.sin(2*pi*t*tone)*envelope(t,.002,.044)
        y=sole*.55+low*(.16 if i>=2 else .072)+scuff*(.71 if i<2 else .295)
        filename('step'+str(i),y,.351)
if __name__=='__main__':
    design();score()
