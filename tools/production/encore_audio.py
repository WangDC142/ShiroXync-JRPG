"""Original stereo layers for the four finishers and the individual releases.
Run python -B tools/production/encore_audio.py [destination].
Only ground strikes that are always present belong in the long layers.
The shorter attacks are triggered by actual launch and contact markers.
"""
import numpy as np
from scipy import signal
import dragon_audio as s
from dragon_audio import begin, u, hit, layer, noise, basis, flap, bell, tinkle, boom, rumble, throat
s.rng = np.random.default_rng(6304811)
tau = 2*np.pi

def swell(at,d,f,gain,pan=0.,travel=0.):
    q=u(at,d)
    root=f*(1.+travel*q+.003*np.sin(s.t*tau*4.5))
    y=basis(root)
    z=np.sin(y)+.39*np.sin(2.002*y)+.14*np.sin(y*3.004+.217)+.09*np.sin(y*.5)
    layer(z*np.sin(np.pi*q)**1.13,gain,pan)
def charge(at,d,f,end,gain,pan=0.):
    q=u(at,d)
    phase=basis(f*(end/f)**q)
    wave=np.sin(phase)+.28*np.sin(phase*2.01)+.17*np.sin(.5*phase)
    layer(wave*np.sin(np.pi*q)**1.52,gain,pan)
def sparks(at,d,n,gain,pan):
    for j in range(n):
        a=at+d*float(s.rng.random())
        layer(noise(1835,6355)*hit(a,.021,.0003),gain*float(s.rng.uniform(.51,1.)),pan+s.rng.uniform(-.24,.24))
def crack(at,gain=1.,pan=0.):
    for f,p in [(1314,.91),(1494,.82),(2011,.73),(2706,.55),(3917,.33)]:
        layer(np.sin(tau*f*(s.t-at))*hit(at,.086,.0006),gain*.16*p,pan)
    layer(noise(417,6572)*hit(at,.061,.0006),gain,pan)

def render_ultimates():
    # The first crest plates lock into place. A second ringing overtone rises
    # above the ensemble, gives way to silence, then the winged sword drops.
    begin(3.205)
    bell(.047,293.66,.32,.51,.31)
    tinkle(.142,[587.33,880.,1174.66],.056,.193)
    flap(.27,.422,422.,.66,.37-u(.27,.422)*.61)
    swell(.534,1.55,146.83,.13,.08)
    swell(.91,1.158,220.,.12,-.05)
    charge(1.041,.553,141.,848.,.143,-.22)
    for j,f in enumerate([293.66,440.,587.33,880.,1174.66]):
        bell(1.352+.046*j,f,.161,.58,-.49+.111*j)
    rumble(1.68,1.391)
    flap(1.904,.54,738.,1.04,-.26)
    charge(2.081,.293,1092.,101.,.18,-.29)
    boom(2.328,1.14,.294,-.28)
    crack(2.339,.91,-.31)
    bell(2.328,146.83,.48,.451,-.19)
    tinkle(2.401,[1244.5,1174.66,880.,587.33,440.,293.66],.042,.134)
    sparks(2.338,.43,17,.318,-.18)
    s.write('aegis','aria_')

    # Four independently fired, live rail cues sit above the engine hum.
    # The fifth roar follows the tiger from right to left.
    begin(3.307)
    for n in range(4):
        at=.052+.066*n
        charge(at,.203,236.+63*n,960.+112*n,.131,.11+n*.123)
    q=u(.21,1.838)
    phase=basis(74.+36.*q+3.7*np.sin(q*28.))
    motor=np.sin(phase)+.26*np.sin(phase*3.008)+.17*np.sin(phase*4.97)
    layer(motor*np.sin(q*np.pi)*(.653+.31*np.cos(phase*.12)),.178,.27)
    sparks(1.52,.48,11,.36,.03)
    charge(1.52,.467,162.,1283.,.15,.3)
    charge(1.617,.438,307.,1943.,.066,-.3)
    throat(1.899,.981,112.,1.31,.46-u(1.89,.802)*.96)
    flap(1.977,.812,417.,1.08,.38-u(2.,.7)*.91)
    charge(2.124,.472,489.,57.,.276,-.04)
    boom(2.517,1.12,.247,-.25)
    for j in range(3):
        layer(noise(643,5659)*hit(2.514+j*.051,.073),.773,-.43+j*.124)
        charge(2.472+j*.057,.188,1781.-j*201.,273.,.117,-.29)
    sparks(2.621,.363,13,.44,-.19)
    s.write('hunt','aria_')

    # Gravity and glass. The first meteor only makes noise when it exists.
    begin(3.338)
    rumble(.03,3.1)
    for n,f in enumerate([146.83,220.,329.63,439.99,659.25]):
        swell(.063+n*.077,1.821,f,.092,-.32+.187*n)
        bell(.154+n*.069,f*2.,.133,.59,-.46+.201*n)
    for n in range(9):
        at=.586+n*.136
        bell(at,[1174.66,1318.51,1760.,2217.46][n%4],.053,.174,.53*np.cos(n*1.93))
    charge(1.503,.727,721.,177.,.169,-.26)
    charge(1.909,.538,217.,34.,.367,-.34)
    flap(1.744,.898,347.,1.24,-.12)
    boom(2.405,1.17,.384,-.38)
    boom(2.481,.71,.349,.11)
    bell(2.407,110.,.49,.537,-.28)
    tinkle(2.426,[659.26,880.,1174.66,1318.51,1760.,2349.32],.056,.17)
    sparks(2.441,.468,15,.32,-.07)
    s.write('luna','aria_')

    # A pitched, breathy choir, a pair of feather strokes and the bell of
    # the fountain opening. No sampled instruments, voices or game audio.
    begin(2.974)
    for n,f in enumerate([293.66,369.99,440.,587.33]):
        bell(.055+.109*n,f,.206,.568,.14*n)
        swell(.201+.079*n,1.804,f*.5,.118,-.41+.233*n)
        swell(.817+.053*n,1.943,f,.061,.27-.16*n)
    for at in [.569,.818,1.658]:
        flap(at,.516,627.,.482,.33)
        flap(at+.031,.453,1651.,.299,-.21)
    tinkle(1.011,[739.99,880.,1174.66,1479.97],.137,.139)
    charge(1.519,.477,213.,671.,.11,.13)
    boom(1.962,.347,.243,.17)
    for n,f in enumerate([293.66,440.,587.33,739.99,880.,1174.66]):
        bell(1.962+n*.018,f,.249,.496,.71-n*.21)
    for n,f in enumerate([1174.66,1479.97,1760.,2217.46,2349.32]):
        bell(2.136+.089*n,f,.079,.223,.74-.29*n)
    s.write('dawn','aria_')

def render_short():
    # The short, pitched releases only play from marker callbacks. Their
    # pitches vary per stroke while each actor retains a recognizable timbre.
    for name in ('cut','thrust','whirl','bullet','zap','spray','tether','needle','light','orbit','cloud','stone','wave','link','scan','beacon','screen','brace','steel','shell','static','dust','toll'):
        begin({'toll':.54,'wave':.49,'link':.421,'beacon':.463,'brace':.484,'dust':.438,'cloud':.39,'screen':.39}.get(name,.319))
        if name=='cut':
            flap(.0,.224,1179.,1.09,.21-u(0,.23)*.69);charge(.027,.164,1740.,344.,.157)
        elif name=='thrust':
            charge(.0,.178,233.,1364.,.222);flap(.006,.251,652.,1.38,.16-u(0,.23)*.57)
        elif name=='whirl':
            for n in range(2):flap(.0+.082*n,.208,1072.+651.*n,.926,.35*(1-2*n))
        elif name in ['bullet','spray']:
            for n in range(3 if name=='spray' else 1):
                at=.012+n*.033
                charge(at,.141,866.+183*n,91.,.38,.16+.145*n)
                layer(noise(541.,4870.)*hit(at,.049),.734,.28-.17*n)
        elif name=='zap':
            sparks(.0,.135,9,.77,.21);charge(.017,.179,1638.,245.,.266,.24)
            layer(noise(96.,367.)*hit(.008,.097),.63)
        elif name=='tether':
            charge(.007,.277,311.,1385.,.302,.12);sparks(.042,.156,7,.86,.13)
        elif name=='needle':
            charge(.0,.117,2349.,783.,.16,.34);bell(.022,1174.66,.19,.071,.127)
            layer(noise(1457,6627.)*hit(.038,.064),.79)
        elif name in ['light','orbit']:
            bell(.016,880. if name=='light' else 659.25,.229,.159,.14)
            flap(.0,.249,1973.,.596,.25-u(.0,.214)*.76)
            if name=='orbit':charge(.0,.223,340.,1327.,.114,-.23)
        elif name=='cloud':
            layer(noise(67.,462.)*hit(.021,.176),.99,-.17)
            sparks(.036,.232,9,.668,-.34);charge(.026,.26,142.,627.,.21)
        elif name=='stone':
            charge(.0,.287,683.,86.,.367,-.18);flap(.011,.279,463.,.861,-.02)
        elif name=='wave':
            flap(.0,.413,392.,.95,-.13);flap(.033,.377,1727.,.681,.08)
            bell(.125,587.33,.162,.191,-.17)
        elif name in ['link','scan','beacon','screen']:
            notes={'link':[440.,659.25,880.],'scan':[587.33,880.,1174.66],
                   'beacon':[293.66,440.,587.33,880.],'screen':[1174.66,739.99,1174.66]}[name]
            tinkle(.006,notes,.062,.19)
            swell(.0,.303,220.,.139,.0)
        elif name=='brace':
            bell(.013,220.,.32,.197);crack(.042,.58,.11);flap(.039,.283,352.,.763,.12)
        elif name=='steel':
            crack(.0,.97,-.25);boom(.0,.631,.093,-.18)
        elif name=='shell':
            boom(.0,.804,.115,-.26);layer(noise(511,2207)*hit(.0,.059),.775,-.17)
        elif name=='static':
            sparks(.0,.113,7,.78,-.22);boom(.0,.669,.087,-.24)
        elif name=='dust':
            bell(.005,587.33,.31,.163,-.27);boom(.0,.665,.147,-.29)
            tinkle(.036,[1174.66,880.,739.99],.024,.09)
        elif name=='toll':
            boom(.0,1.03,.207,-.29);sparks(.0,.199,13,.581,-.19)
            layer(noise(137,1651)*hit(.0,.141),.984,-.22)
        s.write(name,'note_',False)
    print('Short cues rendered',flush=True)
if __name__=='__main__':
    render_ultimates()
    render_short()
