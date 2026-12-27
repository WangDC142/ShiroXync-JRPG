"""Place the relics on the existing walk mask. Metres, Godot X/Z. All maps
are numeric shader inputs, generated directly from the Terrain3D source."""
from pathlib import Path
import os, json, zlib, struct
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter, distance_transform_edt
from layout import LEGS, SPANS, STAIRS

root=Path(__file__).resolve().parents[2]
work=Path(os.environ["CAVE_WORK"])
scene=root/"地图/幽邃地窟/探索场景"
art=scene/"美术"; art.mkdir(exist_ok=True)
data=np.load(work/"relief.npz")
h,mask,d,deck,pit=[data[k] for k in ("h","mask","d","deck","pit")]
rng=np.random.default_rng(421796)
rand=rng.uniform
def png(name,p):
    a=np.ascontiguousarray(np.clip(p*255.+.5,0,255).astype('uint8'))
    H,W,C=a.shape
    def section(tag,buf):
        return struct.pack('>I',len(buf))+tag+buf+struct.pack('>I',zlib.crc32(tag+buf))
    raw=b''.join(b'\0'+row.tobytes() for row in a)
    (art/(name+'.png')).write_bytes(b'\x89PNG\r\n\x1a\n'+section(b'IHDR',struct.pack('>IIBBBBB',W,H,8,6 if C==4 else 2,0,0,0))+section(b'IDAT',zlib.compress(raw,6))+section(b'IEND',b''))

def blend(a,b,v):
    v=np.clip((v-a)/(b-a),0,1)
    return v*v*(3-2*v)
def noise(n):
    return map_coordinates(rng.normal(size=(n+5,n+5)),[z*n/128+1,x*n/128+1],order=3,mode='reflect')
def at(field,x,z):return float(map_coordinates(field,[[4*z],[4*x]],order=1,mode='nearest')[0])
z,x=np.mgrid[:512,:512]/4.
trav=np.full_like(x,100.)
classical=np.zeros_like(x)
for leg in LEGS:
    for (ax,az,ay,r),(bx,bz,by,r2) in zip(leg,leg[1:]):
        dx=bx-ax; dz=bz-az
        t=np.clip(((x-ax)*dx+(z-az)*dz)/(dx*dx+dz*dz),0,1)
        gap=np.hypot(x-ax-t*dx,z-az-t*dz)
        trav=np.minimum(gap,trav)
for ax,az,bx,bz,r,n in STAIRS:
    dx=bx-ax; dz=bz-az
    t=np.clip(((x-ax)*dx+(z-az)*dz)/(dx*dx+dz*dz),0,1)
    classical=np.maximum(classical,1-blend(r-.2,r+.4,np.hypot(x-ax-t*dx,z-az-t*dz)))
large=noise(18); fine=noise(82); detail=noise(195)
wear=1.-blend(.42,2.35,trav+.3*fine+.13*detail+.18*large)
wear*=.48+.52*blend(-1.45,.48,noise(28)+.36*fine)
# A broken processional ring inside the final hall.
circle=np.hypot((x-63)*.87,z-20.5)
wear=np.maximum(wear,(1.-blend(.6,1.6,abs(circle-5.75)+.18*fine))*.94)
wear=np.maximum(wear,1.-blend(1.55,2.8,np.hypot(x-57.75,z-57.75)+.2*fine))
moss=blend(-.54,1.13,.66*large+.55*fine+.22*detail+.33*blend(-4,-.5,d)-.6*wear)
moist=blend(-.3,1.1,noise(25)+.52*fine+.22*detail-.48*wear)*(.32+.68*blend(9,-5,h))
png("strata",np.stack([wear,moss,moist,classical],-1))
# Edge sites have a level footing and sit just outside the navigation mask.
dist=distance_transform_edt(~mask)*.25
margin=distance_transform_edt(mask)*.25
dz,dx=np.gradient(h,.25)
slope=np.hypot(dx,dz)
sites=(~mask)&(dist<=.81)&(d<.22)&(slope<.61)&(trav>1.8)&(deck< -90)&(z<102)&(z>10)
ix=np.argwhere(sites)
objs=[]; lamps=[]; disks=[]; spots=[]
def prop(name,x,y,z,scale=1.,angle=0.,sy=None,sz=None):
    objs.append([name,*[round(float(q),4) for q in (x,y,z,angle,scale,sy if sy!=None else scale,sz if sz!=None else scale)]])
def glow(x,y,z,span,color,power):
    lamps.append([x,y,z,span,color,power])
def busy(x,z,r):return any((a-x)**2+(b-z)**2<(c+r)**2 for a,b,c in disks)
def edge(a,b,r,maxhop=3.65):
    k=ix[:,1]*.25; v=ix[:,0]*.25
    score=(k-a)**2+(v-b)**2
    score+=2.0*np.maximum(0,r-dist[ix[:,0],ix[:,1]])**2
    for j in np.argsort(score)[:240]:
        x,z=k[j],v[j]
        if score[j]>maxhop**2:break
        if busy(x,z,r):continue
        if dist[round(z*4),round(x*4)]+.12<r:continue
        disks.append((x,z,r))
        return x,at(h,x,z),z
    return None
# Lanterns visibly mark the two alternative paths. Crossings preserve sightlines.
for i,(a,b) in enumerate([(57.4,96.5),(63.,97),(50.15,86.6),(57.1,81.6),(63.4,76.4),
 (44.8,73.4),(34.,72.1),(31.,62.),(34.3,51.6),(28.8,44.5),(35.6,31.3),(57.7,54.8),
 (80.,43.6),(71.,37.6),(58.1,33.4),(65.,27.3),(91.,57.6),(86.,70.8),(75.,76.4),
 (67.,66.),(49.,64.3),(41.1,54.),(55.,43.8),(74.7,55.3),(98.4,42.8),(103.,66.6),
 (59.,13.8),(67.,13.6),(23.,74.2),(103.,31.)]):
    hit=edge(a,b,.38)
    if not hit:continue
    px,py,pz=hit
    s=rand(.82,1.13); yaw=rand(-.7,.7)
    prop("Lantern",px,py-.12,pz,s,yaw)
    glow(px,py+1.55*s,pz,5.5*s,"gold",1.10)
    spots.append((px,py,pz))
# Distinct architectural landmarks. X/Z are fixed to the masonry, never to the camera.
for px,py,pz,scale,yaw in [(60,6.40,96.55,1.,-.015),(60.16,-3.55,37.84,1.13,-.04)]:
    prop("Lintel",px,py,pz,scale,yaw)
    for sign in [-1,1]:
        glow(px+sign*2.61*scale,py+2.62*scale,pz+.88,5.05,'gold',.92)
    glow(px,py+3.65*scale,pz+.28,4.1,'blue',.48)
# The bell is suspended above the slab. Two carved pylons and the two legs of
# the broken ring are outside the north chamber's playable edge.
prop("Reliquary",63,-7.06,14.75,1.04,0.)
glow(63,-3.88,16.68,9.7,'blue',1.48)
glow(63,-5.92,18.9,6.36,'gold',.56)
for side in [-1,1]:
    for x0,z0 in [(63+side*7.9,17.),(63+side*10.9,22.)]:
        hit=edge(x0,z0,.54,4.1)
        if hit:
            px,py,pz=hit
            prop('Monolith',px,py-.35,pz,rand(.91,1.39),rand(-.36,.36))
            glow(px,py+1.19,pz,4.95,'blue',.54)
for i,(ax,az,ay,bx,bz,by,r,rise) in enumerate(SPANS):
    length=np.hypot(bx-ax,bz-az);ux=(bx-ax)/length;uz=(bz-az)/length
    yaw=np.arctan2(-uz,ux)
    for f in [.135,.865]:
        t=np.clip((f-.135)/.73,0,1);y=ay+(by-ay)*t*t*(3.-2.*t)+rise*np.sin(np.pi*t)**2
        for sign in [-1,1]:
            px=ax+(bx-ax)*f-uz*(r+.24)*sign; pz=az+(bz-az)*f+ux*(r+.24)*sign
            prop("Beacon",px,y-.16,pz,.86,yaw)
            glow(px,y+.86,pz,4.64,'gold',.76 if sign<0 else .50)
    # Hanging verdigris links, broken ropes and trailing votive cloth.
    for j in range(2):
        sign=-1 if j==0 else 1
        prop('Fetters',ax+ux*length*.50-uz*(r+.63)*sign,(ay+by)*.5+rise-.28,az+uz*length*.50+ux*(r+.63)*sign,1.,yaw,1.,1.)
# In the clefts the strata are lined with fractured quartz and wet shelf fungi.
for k,(a,b) in enumerate([(63,93),(53,90),(60,83),(56,75),(77,69),(93,65),(90,60),(80,56),(72,48),
 (65,42),(58,39),(53,38),(45,44),(41,58),(47,62),(59,65),(70,72),(84,77),(100,72),(110,76),
 (109,28),(98,50),(83,43),(79,50),(56,55),(26,59),(29,67),(21,73),(15,84),(21,41),(32,37),
 (40,26),(53,21),(72,23),(54,31),(67,32),(48,79),(34,46),(82,63)]):
    hit=edge(a,b,.43,4.)
    if not hit:continue
    px,py,pz=hit;s=rand(.66,1.23)
    prop("Shard"+str(k%3),px,py-.19,pz,s,rand(-3.14,3.14))
    glow(px,py+.96*s,pz,5.8*s,"blue",rand(.59,.91))
for a,b in [(53,84),(62,94),(30,56),(33,76),(42,72),(59.1,54.5),(80.2,50.7),(93,58),(101,40),(70,44),(58,35),(43,49),(63,15),(107,24),(19,78),(39,26),(105,73)]:
    hit=edge(a,b,.54,4.75)
    if hit:
        px,py,pz=hit; prop('Monolith',px,py-.32,pz,rand(.75,1.18),rand(-.73,.48))
        glow(px,py+1.43,pz,3.9,'blue',.29)
# Small objects use a 0.22 m high verge; tall objects never take the walk lane.
verge=np.argwhere((margin<.82)&(dist<.72)&(trav>1.83)&(slope<.67)&(d<.31)&(z<103)&(classical<.1)&(deck<-99))
rng.shuffle(verge)
for iz,jx in verge:
    px=jx/4.;pz=iz/4.
    if busy(px,pz,.43):continue
    py=h[iz,jx];s=rand(.43,1.03)
    f=rand()
    if f<.20:
        name='Caps'+str(int(rng.integers(0,3)));s*=.9
        glow(px,py+.27,pz,2.35*s+.6,'mint',.48)
    elif f<.36:name='Spines';s*=.66
    elif f<.55:name='Fern'+str(int(rng.integers(0,2)))
    elif f<.65:name='Bones';s*=.84
    else:name='Talus'+str(int(rng.integers(0,3)))
    if margin[iz,jx]>.1:s*=.65
    prop(name,px,py-.065,pz,s,rand(-3.14,3.14))
    disks.append((px,pz,.46*s))
# Curtains of roots drape down the outside of exposed ledges.
fringe=np.argwhere((d>.07)&(d<.65)&(pit<-.47)&(slope>.55)&(slope<5.4)&(deck<-99)&(h>-8.4))
rng.shuffle(fringe); roots=[]
for iz,jx in fringe:
    px=jx/4.;pz=iz/4.
    if any((a-px)**2+(b-pz)**2<2.5**2 for a,b in roots):continue
    slopexz=np.array([-dx[iz,jx],-dz[iz,jx]]);slopexz/=np.linalg.norm(slopexz)
    py=h[iz,jx]
    if at(h,px+slopexz[0]*1.45,pz+slopexz[1]*1.45)>py-2.58:continue
    if abs(slopexz[1])<.30:continue
    roots.append((px,pz))
    prop('Veil'+str(len(roots)%3),px,py+.08,pz,rand(.61,1.34),np.arctan2(*slopexz),rand(.53,1.71),1.)
# Colour and occupancy of light is evaluated in world space. Separated in Y so
# the underpasses keep their own colour directly below a lit span.
colors={'gold':np.array([1.,.51,.197]),'blue':np.array([.17,.675,1.]),'mint':np.array([.22,1.,.74])}
size=256; layers=32
grid=np.zeros((layers,size,size,3),np.float32)
for px,py,pz,radius,col,power in lamps:
    xmin,xmax=max(0,int((px-radius)*2)),min(size,int((px+radius)*2)+2)
    zmin,zmax=max(0,int((pz-radius)*2)),min(size,int((pz+radius)*2)+2)
    yy,zz,xx=np.ogrid[:layers,zmin:zmax,xmin:xmax]
    dist2=((xx*.5-px)**2+(yy*1.25-15-py)**2+(zz*.5-pz)**2)/(radius**2)
    val=power*np.maximum(0,1-np.sqrt(dist2))**2.1/(1+3.9*dist2)
    grid[:,zmin:zmax,xmin:xmax]+=val[...,None]*colors[col]
grid=grid.reshape(4,8,size,size,3).transpose(0,2,1,3,4).reshape(4*size,8*size,3)
png("vigils",np.sqrt(grid/2.0))
# Store the placements separately, leaving the authored travel plan readable.
(scene/'场景配置/vestiges.json').write_text(json.dumps(objs,separators=(',',':')),encoding='utf-8')
from collections import Counter
print(len(objs),'props',len(lamps),'sources',Counter(o[0] for o in objs))
print('Lantern sites',np.array(spots).round(1).tolist()[:8])

