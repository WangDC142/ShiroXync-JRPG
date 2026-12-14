"""Original short creature cues for Rime. Python 3, numpy and scipy.
Usage: python creature_audio.py [output directory]. All material synthesized here.
The first 0.24s lead up to a hit. Bear and dragon wind up for 0.31s.
Hit confirmation and the separate shield-break bus stay in the game mixer.
"""
from pathlib import Path
import sys
import numpy as np
from scipy import signal
from scipy.io import wavfile

OUT=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[2]/'audio'
OUT.mkdir(exist_ok=True,parents=True)
SR=48000
rng=np.random.default_rng(6051845)
t=np.arange(round(.86*SR))/SR
tau=2.*np.pi

def unit(y):
    return y/max(np.max(np.abs(y)),1.e-8)
def phase(freq):
    return tau*np.cumsum(freq+np.zeros_like(t))/SR
def pulse(at,attack=.009,release=.082):
    p=np.maximum(t-at,0)
    return unit((1-np.exp(-p/attack))*np.exp(-p/release))
def air(lo,hi):
    s=signal.butter(3,[lo,hi],fs=SR,btype='band',output='sos')
    return unit(signal.sosfilt(s,rng.normal(size=t.size)))
def ping(at,f,damp=.047):
    return np.sin((t-at)*f*tau)*pulse(at,.001,damp)
def sweep(at,length,low,high):
    q=np.clip((t-at)/length,0.,1.)
    return np.sin(phase(low*(high/low)**q))*np.sin(q*np.pi)**1.7
def pipe(at,f,size=.07):
    y=sum(w*ping(at,f*r,size/k) for r,w,k in [(1,.47,1),(2.273,.26,1.35),(3.876,.19,1.8),(5.09,.12,2.25)])
    return y
def rush(at,length,body):
    q=np.clip((t-at)/length,0.,1.)
    a=np.sin(q*np.pi)**1.74
    return unit(a*(air(body*.4,body*1.7)*(1.-q)+.75*air(body*1.6,min(11600,body*4.8))*q))
def growl(f,at,duration):
    # A gently irregular pulse train feeding resonant cavities in the throat.
    q=np.clip((t-at)/duration,0.,1.)
    irregular=air(14,48)
    pitch=f*(.83+.31*np.sin(q*np.pi*1.37)+.16*irregular)
    p=phase(pitch)
    raw=np.tanh(1.7*(np.sin(p)+.53*np.sin(p*2.007+.73)+.31*np.sin(p*3.08)))
    raw*=.66+.31*air(30,125)+.2*np.sin(p*.48)
    raw+=.54*air(80,2200)
    formants=sum(signal.lfilter(*signal.iirpeak(f*r,qv,fs=SR),raw)*w for r,qv,w in [(1.14,1.4,.70),(3.8,2.6,1.),(7.6,3.9,.53),(12.1,2.7,.21)])
    return unit(formants*np.sin(np.pi*q)**1.21)
def save(kind,y,duration,peak=.77):
    y=signal.sosfilt(signal.butter(2,43,fs=SR,btype='highpass',output='sos'),y)
    y=signal.sosfilt(signal.butter(2,11700,fs=SR,btype='lowpass',output='sos'),y)
    y=np.tanh(unit(y)*1.28)
    stereo=[]
    for spread in [-1,1]:
        # Short, unequal reflections, leaving a strong centre for small speakers.
        channel=y.copy()
        for dt,vol in [(.013+spread*.002,.097),(.032+spread*.004,.086),(.061-spread*.005,.047)]:
            i=round(dt*SR)
            channel[i:]+=vol*y[:-i]
        stereo.append(channel)
    stereo=np.stack(stereo,-1)[:round(SR*duration)]
    k=round(.065*SR)
    stereo[-k:]*=np.cos(np.linspace(0,np.pi/2,k))[:,None]**2
    stereo[:88]*=np.linspace(0,1,88)[:,None]
    stereo=peak*unit(stereo)
    assert np.isfinite(stereo).all() and np.max(abs(stereo))<.89 and np.max(abs(stereo[-1]))<1e-7
    wavfile.write(OUT/('foe_'+kind+'.wav'),SR,np.round(stereo*32767).astype('<i2'))
    print(kind,len(stereo)/SR,round(20*np.log10(np.sqrt(np.mean(stereo**2))),1),'dB RMS')

wolf=.82*growl(152,.002,.302)+.73*rush(.037,.209,996)+.43*air(2510,7540)*pulse(.174,.002,.067)
wolf+=.16*pipe(.045,1260)+.29*air(240,720)*pulse(.21,.002,.082)
save('wolf',wolf,.433)
bear=.93*growl(87,.001,.447)+.57*rush(.09,.259,531)+.31*sweep(.226,.241,148,51)
bear+=.44*air(78,330)*pulse(.299,.002,.128)+.23*pipe(.044,352,.095)
save('bear',bear,.714,.82)
mantis=.47*rush(.001,.14,1743)+.76*rush(.081,.185,1479)
for i in range(3):
    mantis+=pipe(.021+.077*i,1296+143*i,.12)*.41
    mantis+=.36*air(3189,9178)*pulse(.024+.077*i,.001,.022)
save('mantis',mantis,.416,.68)
stone=.34*growl(127,.009,.302)+.51*rush(.028,.221,681)
for i in range(9):
    at=.049+i*.022
    stone+=air(680+68*i,3041)*pulse(at,.0014,.042)*.5+pipe(at,293+97*(i%5),.059)*.155
save('gargoyle',stone,.469,.78)
arc=.18*sweep(.003,.126,510.,1365.)+.26*sweep(.104,.21,951.,183.)
for i in range(18):
    at=.072+rng.random()*.199
    arc+=.65*air(1029,8270)*pulse(at,.00021,.006)+.44*ping(at,rng.uniform(560,2112),.003)
arc+=.25*pipe(.212,772,.085)+.21*air(205,428)*pulse(.151,.003,.107)
save('jelly',arc,.446,.69)
shell=.47*rush(.001,.411,1728)+.37*air(80,481)*pulse(.056,.029,.142)
for i in range(8):
    shell+=pipe(.059+.023*i,797+92*i,.168)*(.25 if i%3 else .29)
save('tortoise',shell,.594,.72)
can=.52*pipe(.004,823,.068)+.64*air(802,9980)*pulse(.043,.004,.079)
for i in range(4):
    can+=.36*pipe(.052+i*.047,860+i*128,.107)+.15*sweep(.045,.14,411+i*37,270.)
save('vendor',can,.516,.73)
net=.3*rush(.031,.146,2319)
for i in range(4):
    net+=.32*sweep(.033+.016*i,.163,427.+i*62.,1024.+i*101.)+.26*pipe(.153+i*.019,823.+i*64.,.093)
net+=.58*air(1937,6910)*pulse(.179,.001,.04)
save('spider',net,.43,.66)
flame=.69*growl(97,.001,.482)+.8*rush(.083,.443,774)+.47*air(69,365)*pulse(.137,.062,.199)
flame+=air(1780,6100)*pulse(.164,.036,.107)*(.32+.196*air(24,112))
save('dragon',flame,.745,.81)
drain=.44*rush(.012,.462,981)
for i in range(4):
    drain+=.13*sweep(.007+.039*i,.349,229.+i*76.,753.+i*88.)+.13*pipe(.312+i*.016,437.+i*41.,.121)
save('drain',drain,.682,.66)
