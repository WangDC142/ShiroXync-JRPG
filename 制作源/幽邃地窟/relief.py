"""Bake fixed, quarter-metre Terrain3D terraces. Draw the upper spans separately.
Run from the Godot root as described in README.md.
"""
from pathlib import Path
import json, os
import numpy as np
from scipy.ndimage import gaussian_filter, map_coordinates, label, minimum_filter1d
from layout import LEGS, ROOMS, CUTS, SPANS, STAIRS
from formations import build
from crossings import build_spans

root=Path(__file__).resolve().parents[2]
out=Path(os.environ['CAVE_WORK'])
out.mkdir(exist_ok=True,parents=True)
rng=np.random.default_rng(8472)
z,x=np.mgrid[:512,:512]/4.
def smooth(a,b,v):
    t=np.clip((v-a)/(b-a),0,1)
    return t*t*(3-2*t)
def noise(scale):
    n=int(132/scale)+5
    return map_coordinates(rng.normal(size=(n,n)),[z/scale+1,x/scale+1],order=3,mode='reflect')
large=noise(6.9); mid=noise(2.35); small=noise(.89)
u=x+.32*noise(3.7)+.115*noise(1.2)
v=z+.35*noise(4.6)+.115*noise(1.12)
def ellipse(a,b,rx,rz):
    return (np.hypot((u-a)/rx,(v-b)/rz)-1)*min(rx,rz)
def axes(ax,az,bx,bz):
    dx,dz=bx-ax,bz-az
    length=np.hypot(dx,dz)
    return ((x-ax)*dx+(z-az)*dz)/length, ((z-az)*dx-(x-ax)*dz)/length, length

# Blend adjoining ramps only inside their own ledge. A distant shelf on the
# opposite side of a cleft must never pull a walkable surface up or down.
d=np.full_like(x,100.)
mass=np.zeros_like(x)
elevation=np.zeros_like(x)
def merge(s,y,k):
    global d, mass, elevation
    d=np.minimum(d,s)-np.maximum(k-np.abs(d-s),0)**2/(4*k)
    weight=np.exp(-np.maximum(-2.,s)*2.9)
    mass+=weight
    elevation+=weight*y
for leg in LEGS:
    for (ax,az,ay,ar),(bx,bz,by,br) in zip(leg,leg[1:]):
        dx,dz=bx-ax,bz-az
        t=np.clip(((u-ax)*dx+(v-az)*dz)/(dx*dx+dz*dz),0,1)
        s=np.hypot(u-ax-t*dx,v-az-t*dz)-ar-(br-ar)*t
        q=np.clip(((x-ax)*dx+(z-az)*dz)/(dx*dx+dz*dz),0,1)
        merge(s,ay+(by-ay)*q,.75)
for a,b,y,rx,rz in ROOMS:
    merge(ellipse(a,b,rx,rz),y,1.12)
floor=elevation/np.maximum(mass,1.e-100)
for r in CUTS:d=np.maximum(d,-ellipse(*r))
d=np.maximum(d,1.43-np.hypot(u-np.clip(u,65.7,73.),v-30.28))
for ax,az,bx,bz,r,n in STAIRS:
    along,side,length=axes(ax,az,bx,bz)
    # Carve shoulders wide enough to hold the ends of every step.
    bed=np.hypot(np.maximum(0,np.maximum(-along,along-length)),side)-r-.74
    d=np.minimum(d,bed)
d=gaussian_filter(d,.86)
# Broaden the western terraces and cut two shallow rings in the final bowl.
arena=np.hypot((x-63)*.81,z-20.5)
bowl=-7.15+.43*smooth(5.8,7.25,arena)+.61*smooth(8.43,10.38,arena)
mix=smooth(25,31,z)
floor+= (bowl-floor)*(1-mix)*(1-smooth(10.5,12.65,arena))
floor=gaussian_filter(floor,1.85)
floor+=(.044*large+.019*mid+.006*small)*smooth(-4.,-.35,d)
floor=floor*smooth(103,97,z)+6.45*smooth(97,103,z)
# Stair beds are continuous ramps. Individual treads rise above the bed by at
# most one riser. The edges fade back into the uncut, natural shoulder.
# Leave a turning landing between the transverse stair and the final descent.
junction=-2.8+3.74*np.clip((x-63.75)/7.25,0,1)-3.8*np.clip((32.25-z)/6.5,0,1)
weight=smooth(53,58,x)*smooth(76,71,x)*smooth(23.5,25.75,z)*smooth(38.6,36.4,z)
weight*=1-smooth(63.5,67,x)*smooth(31.8,28.9,z)
floor+=weight*(junction-floor)
flights=[]
for ax,az,bx,bz,r,n in STAIRS:
    along,side,length=axes(ax,az,bx,bz)
    y0=floor[round(az*4),round(ax*4)];y1=floor[round(bz*4),round(bx*4)]
    t=np.clip(along/length,0,1)
    blend=(1-smooth(r-.04,r+.94,abs(side)))*smooth(-1.12,0,along)*smooth(length+1.12,length,along)
    floor+=blend*(y0+(y1-y0)*t-floor)
    flights.append((ax,az,y0,bx,bz,y1,r,n))
# A bridge always meets a level patch. End faces extend into solid stone.
for ax,az,ay,bx,bz,by,r,rise in SPANS:
    along,side,length=axes(ax,az,bx,bz)
    for t,y in [(along,ay),(length-along,by)]:
        root_weight=(1-smooth(r+.17,r+1.12,abs(side)))*smooth(-1.65,-.36,t)*smooth(3.65,2.18,t)
        floor+=root_weight*(y-floor)
# Limit the grade on walkable shoulders. Diffuse along the shelf only;
# sampling across a fissure would pull an adjacent high terrace downhill.
for _ in range(25):
    delta=np.zeros_like(floor)
    for axis in (0,1):
        a=np.roll(floor,1,axis)-floor
        flow=(a-np.clip(a,-.145,.145))*.24*((d<-.05)&(np.roll(d,1,axis)<-.05))
        delta+=flow-np.roll(flow,-1,axis)
    floor+=delta
# Inside the caldera, the terrain falls away into dark slots between the
# exposed tiers. Outside it a broken rim climbs into an unlit ceiling.
pit=np.minimum.reduce([ellipse(59,56,33,22.25),ellipse(52,60,21,19),
                       ellipse(38.8,45,9.5,14),ellipse(86,54,11.2,15.25),
                       ellipse(79,70,9.8,8.9),ellipse(98.5,71.9,8.,7.4),
                       ellipse(38,83,10.,7.2),ellipse(80.7,31,9.6,8.4)])
chasm=1-smooth(-1.18,1.48,pit)
rise=np.clip(7.5+1.64*large+.63*mid+.16*small,3.7,11.6)
wall=rise*smooth(.06,3.4+.47*large.clip(-1,1),d)
wall+=(.23*np.sin(d*3.25+mid)+.085*np.sin(d*7.5+large)+.11*small)*smooth(.13,.93,d)
# Cap only the outside rim in front of the player. These limits are
# baked once, and never depend on a moving camera or the player's position.
near=minimum_filter1d(np.where(d<-.15,floor,100.),size=13,axis=1)
limit=np.minimum.accumulate(near-.625*z,axis=0)+.625*z+.12
wall=np.minimum(wall,np.maximum(.04,limit-floor))
# Exposed edges have a shallow limestone bevel, then a much steeper drop.
drop=smooth(.08,2.05+.21*mid.clip(-1,1),d)
h=floor+wall*(1-chasm)+chasm*(-18.4+1.46*large+.71*mid-floor)*drop
h+=np.clip((d-.64)*.4,0,1)*.06*small
h=gaussian_filter(h,.54)
# Trim tiny projections of the terrain through a bridge. Only touch the
# abutments, never the lower path under the arch.
for ax,az,ay,bx,bz,by,r,rise in SPANS:
    along,side,length=axes(ax,az,bx,bz)
    t=np.clip((along/length-.135)/.73,0,1)
    cap=ay+(by-ay)*t*t*(3.-2.*t)+rise*np.sin(t*np.pi)**2-.017
    h=np.where((along>=-.19)&(along<=length+.19)&(abs(side)<=r+.52),np.minimum(h,cap),h)
# Project the overhead rock onto the ground. Only limits which reach to the
# walker's head close the path. Space below every arch remains passable.
mask=(d<-.43)&(z<105.1)
stone,contact=build(x,z,d,pit,floor,h,out)
mask &= ~stone
cc,n=label(mask)
home=cc[398,240];island=cc[231,231]
assert home and island and home!=island, ('ledge separation',home,island)
print('components',home,island,sorted(np.bincount(cc.ravel()))[-9:])
mask &= (cc==home)|(cc==island)
deck=build_spans(x,z,h,mask,flights,out)
# Every independent rock shelf needs a connection. Validate both height and
# horizontal clearance on the paths, including bridge roots and their underpasses.
for leg in LEGS:
    for a,b in zip(leg,leg[1:]):
        for t in np.linspace(0,1,71):
            xx,zz=np.rint(4*((1-t)*np.array(a[:2])+t*np.array(b[:2]))).astype(int)
            assert mask[zz,xx], ('blocked route',xx/4,zz/4,a,b)
            assert abs(h[zz,xx]-a[2]*(1-t)-b[2]*t)<1.7,('wrong level',xx/4,zz/4,h[zz,xx])
for axis in [0,1]:
    grad=np.abs(h-np.roll(h,1,axis))
    grad[~(mask&np.roll(mask,1,axis))]=0
    zz,xx=np.unravel_index(grad.argmax(),grad.shape)
    print('max adjacent rise',round(grad.max(),3),'at',xx/4,zz/4,'cells over .25m',int((grad>.25).sum()))
    assert grad.max()<.42
occlusion=np.maximum(0,gaussian_filter(h,5)-h)*.29+np.maximum(0,gaussian_filter(h,15)-h)*.115
occlusion+=.50*gaussian_filter(contact.astype(float),3.3)+.18*gaussian_filter(contact.astype(float),10)
occlusion+=.14*gaussian_filter(((deck>-99)&(deck>h+3)).astype(float),5.)
value=np.clip(.975-occlusion-.13*smooth(-1.6,.05,d)+.016*large,.32,1)
roof=1-.95*smooth(.46,4.7,d)*(1-chasm)
rgb=np.stack((value,roof,.12+.85*smooth(-10,15,floor),np.ones_like(x)),axis=-1)
(rgb*255).astype(np.uint8).tofile(out/'ambient.rgba')
h.astype('<f4').tofile(out/'cavern.rf')
(mask.astype(np.uint8)*255).tofile(out/'floor.r8')
print('walkable ground',round(mask.sum()/16),'m2; elevation',round(h[mask].min(),2),round(h[mask].max(),2))
np.savez(out/'relief.npz',h=h,d=d,pit=pit,floor=floor,mask=mask,deck=deck)
(out/'legs.json').write_text(json.dumps(LEGS))
(root/'测试/hollow_legs.json').write_text(json.dumps(LEGS),encoding='utf8')
# Coordinates, glyphs and height bands all come from the same walk masks.
from chart import draw_chart
draw_chart(root,x,z,h,mask,deck,d,pit,arena)
plan_file=root/'地图/幽邃地窟/探索场景/场景配置/hollow.json'
plan=json.loads(plan_file.read_text(encoding='utf-8-sig'))
plan['spans']=SPANS
for entry in plan['marks']:
    ix,iz=[round(q*4) for q in entry[2:4]]
    assert mask[iz,ix], ('marker off terrain',entry)
    entry[4]=round(float(h[iz,ix]),3)
plan_file.write_text(json.dumps(plan,ensure_ascii=False,indent=1)+'\n',encoding='utf8')
