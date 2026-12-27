"""Rebuild the decorative ground layer only, independently of collision and water masks."""
import json, re, sys
from pathlib import Path
import numpy as np
from scipy.ndimage import distance_transform_edt as edt, zoom, map_coordinates
import shapely as sh
from shapely.geometry import Point, LineString, box
src=Path(__file__).resolve().parent
town=src.parents[1]/'地图/风铃渡/双溪镇'
cache=src/'中间数据'
plan=json.loads((cache/'layout.json').read_text('utf8'))
N=2048
X,Z=np.meshgrid((np.arange(N,dtype='f')-1024)/16,(np.arange(N,dtype='f')-1024)/16)
M=np.fromfile(cache/'街区.raw','u1').reshape(N,N,4)
H=np.fromfile(cache/'高度.raw','<f4').reshape(1024,1024)
rng=np.random.default_rng(44019)
def noise(size):
 return zoom(rng.standard_normal((size,size)).astype('f'),N/size,order=1)
def sm(u):
 a=np.clip(u,0,1)
 return a*a*(3-2*a)
def mask(objects):
 obj=sh.union_all(objects)
 sh.prepare(obj)
 return sh.intersects_xy(obj,X,Z)
def distance(m):
 return edt(m).astype('f')/16
def sdf(objs):
 m=mask(objs)
 return distance(m)-distance(~m)
def route(rad,*pts):
 return LineString(pts).buffer(rad,quad_segs=8)
def disk(x,z,r):
 return Point(x,z).buffer(r,quad_segs=40)
# The bell square, bridge approaches, shop streets, and two market courts.
high=[
 disk(0,3.2,5.24),route(1.96,(0,-14),(0,3.2),(0,13.65),(1,14.85),(8,15)),
 route(1.72,(-8,-12),(-3,-12),(0,-11),(3,-9),(8.5,-9)),
 box(-2.98,-14,2.98,-9.7),route(1.12,(0,12.4),(0,18.2)),
 route(1.62,(-16,-12),(-20,-12),(-20,-1),(-19.9,4),(-19.9,10),(-20.3,19.2),(-19,27)),
 route(1.41,(-20,-12),(-20.8,-16),(-21,-22),(-21.7,-26)),
 route(1.72,(-23,-16),(-34,-15.45),(-39.6,-15.3)),
 route(1.66,(-34.5,-21),(-34,-16),(-34,-9)),
 route(1.81,(-34,-6.1),(-34,1),(-33.65,9.6),(-33.45,15),(-32,22.9)),
 route(1.55,(-43,9.1),(-34,9.65),(-27,9.6),(-16.8,10)),
 route(1.31,(-38.6,1),(-34,.8),(-27,-.34),(-20,-1)),
 route(1.18,(-37,20.2),(-32,20.3),(-20.2,20.35)),
 route(1.64,(-32,26.1),(-32.3,32.7)),route(1.27,(-38,29.7),(-32,29),(-22.1,27.3)),
 route(1.83,(16.5,-9),(22,-9.1),(28,-9),(34,-9.1),(41.5,-8.3)),
 route(1.92,(28,-13.6),(28,-9.3)),route(1.64,(21.25,-9.1),(21,2.85),(21.9,15),(23.8,23.7)),
 route(1.55,(21,2.43),(28,2.55),(35,2.54),(41.5,3.33)),
 route(1.81,(17,15),(24.6,15),(31.5,14.64),(42.4,15.17)),
 route(1.54,(42.5,-8.4),(42.11,.6),(42,8.3),(42,16.2),(43.2,23.5)),
 route(1.41,(24.5,25.8),(31.4,25.87),(36.6,24.87),(43.3,25.8)),
 route(1.15,(28,-22),(35.9,-22.12),(42.73,-23.4)),route(1.35,(28,-22),(21,-22),(21,-12))]
# Secondary footpaths keep a broken line of old cobbles under packed earth.
low=[route(.95,(0,10.3),(-5.7,10.1)), route(1,(-43.92,-19),(-44,-16),(-39,-15.55)),
 route(.94,(-44,-16),(-45,-13),(-44.8,-10),(-39,-9.7)),route(.84,(-39.8,.7),(-43.4,1),(-43.7,8.9)),
 route(1,(-42.1,16),(-42.1,19.5),(-38,20),(-33,20.2)),route(1,(-51,0),(-43.5,1)),
 route(1,(-39.8,29.6),(-39,32)),route(.9,(-20.3,1.3),(-15.75,.36)),
 route(1.07,(42,-8.28),(47.2,-8),(51,-8.5)),route(1.02,(42,3),(46.3,3.8),(51,2.6)),
 route(1.13,(42,15),(46,15.45),(51,17)),route(.86,(35,-2.1),(34.86,2.8))]
# Shape the two landings of each crossing. No edits to the deck, grades, or nav grid.
keep=[];cross=[]
for link in plan['links']:
 x,y,z=link['start']; u,v,w=link['end'];rad=link['width']/2
 cross.append(route(rad+.16,(x,z),(u,w)))
 for a,b,dx,dz in [(x,z,x-u,z-w),(u,w,u-x,w-z)]:
  step=1/np.hypot(dx,dz)
  v=route(rad-.16,(a,b),(a+dx*step*.45,b+dz*step*.45))
  high.append(v);keep.append(v)
houses=[];porch=[];gardens=[];access=[]
for lot in plan['lots']:
 x,y,z=lot['anchor'];k=lot['id']
 for l,b,r,f in lot['slabs']:houses.append(box(x+l,z+b,x+r,z+f))
 for a,_,b in lot['doors']:
  w=1.24 if k in ['P03','P06','P09','P12','P15'] else .94
  end={'P01':-21.9,'P02':-23.5,'P03':-16,'P04':-16,'P05':.95,'P06':9.9,'P08':19.4,'P09':-11.5,'P11':2.4,'P12':14.8,'P13':15.4,'P14':-7.9,'P15':25.2,'P16':20.4}[k]
  access.append(route(w,(a,b-.18),(a,end)))
  porch.append(box(a-w-.25,b-.26,a+w+.25,b+1.8))
  if k in ['P03','P12']:porch.append(box(a-1.46,b-.1,a+1.46,b+3.34))
# Formal, planted forecourt with a clear axis to the star over the doorway.
academy=box(24.96,-25.32,31.04,-17.86)
porch+=[academy,box(-2.58,-14.2,2.58,-11.4)]
for x in (22.36,33.64):
 gardens += [box(x-2.22,-24.78,x+2.22,-23.58),box(x-1.9,-19.55,x+1.9,-18.53)]
for x,z,w,h in [(-29.55,7.55,1.27,.45),(-21.92,7.75,1.22,.54),(32.3,22.95,1.38,.52),(40.85,22.95,1.45,.52),(-4.3,-4.4,1.,1.62),(4.1,-4.58,.94,1.53)]:
 gardens.append(box(x-w,z-h,x+w,z+h).buffer(.26))
props=[];benches=[]
for item in (town/'街区/街具.tscn').read_text('utf8').split('[node name="')[1:]:
 if 'metadata/footprint' not in item:continue
 x,y,z=map(float,re.search(r'Transform3D\((.*?)\)',item)[1].split(',')[-3:])
 a,b=map(float,re.search(r'footprint = Vector2\((.*?)\)',item)[1].split(','))
 if a==0:continue
 props.append(box(x-a/2,z-b/2,x+a/2,z+b/2))
 if '长椅' in item:
  benches.append(props[-1].buffer(.30))
 if '条篷' in item:
  low.append(box(x-a/2-.4,z-.48,x+a/2+.4,z+1.69))
cards=json.loads((town/'街区/植被.tres').read_text('utf8').split('metadata/cards = ')[1])
trees=[disk(x,z,.46) for k,x,y,z,h,_ in cards if h>3]
macro=noise(34); broad=noise(85); mid=noise(214);fine=noise(576);speck=noise(1440)
rag=.19*broad+.11*mid+.072*fine+.057*speck
road=sdf(high);side=sdf(low);door=sdf(access);formal=sdf(porch);seat=sdf(benches)
garden=sdf(gardens);tree=distance(~mask(trees));house=distance(~mask(houses));prop=distance(~mask(props))
landing=sdf(keep);r=np.hypot(X,Z-3.2)
old=M[:,:,0]>125
used=sm((1.18-distance(~old))/.96)
town=np.maximum(road,door)
town=np.minimum(town,np.minimum(tree-.51,-garden))
town=np.maximum(town,np.maximum(door-.03,landing))
stable=np.maximum(formal,5.12-r)
lane=town+rag
wear=sm((lane+.29)/.62)
# Allow grass tufts in the joints and pockets of soil in worn cobbles, without a uniform grey fade.
erosion=sm((.85-town)*.85+.24*macro+.29*mid+.18*fine+.14*speck)
stone=wear*(1.-.83*erosion)
stone=np.maximum(stone,sm((side+rag+.26)/.56)*sm(.26+.25*broad+.28*mid+.21*fine+.16*speck))
stone=np.maximum(stone,sm((door+rag*.49+.15)/.43)*.94)
stone=np.maximum(stone,sm((landing+.19+rag*.38)/.44)*.98)
soil=sm((np.maximum.reduce([town,side,seat,formal])+rag+.94+.17*macro)/.88)
soil=np.maximum(soil,used*sm(.24+.26*macro+.17*mid+.14*fine)*.83)
soil=np.maximum(soil,sm((.57-tree+rag)/.57)*.73)
soil*=1.-.88*sm((garden+.18+rag*.45)/.4)
stone*=1.-sm((garden+.16+rag*.52)/.45)
flag=sm((formal+.1+rag*.19)/.22)
stone=np.maximum(stone,sm((stable+.12)/.18))
ao=(.66+.34*sm(house/1.18))*(.68+.32*sm(prop/.59))*(.73+.27*sm(tree/1.31))
ao*=np.clip(.89+.055*macro+.041*broad+.025*mid,.66,1.)
ao*=1.-.12*sm((.4-np.abs(town+.19)+rag*.5)/.46)
ao*=1.-.12*sm((.41-np.abs(garden)+rag*.64)/.43)
data=np.stack([stone,soil,flag,ao],axis=-1)
data[M[:,:,3]>0]=[0,0,0,.9]
np.rint(np.clip(data,0,1)*255).astype('uint8').tofile(cache/'街巷铺装.raw')
visible=(M[:,:,3]==0)&(house>.1)&(np.abs(X)<50)&(Z<33)&(Z>-34)
for tag,test in [('街区',visible),('河心',visible&(np.abs(X)<8)&(Z<19)&(Z>-14)),('学舍',visible&(np.abs(X-28)<9)&(Z<-18)&(Z>-25))]:
 print(tag,'hard paving old/new',round(old[test].mean(),3),round((stone[test]>.5).mean(),3))
# Small nonblocking planting pockets. Only use stable ground, away from crossings and doors.
safe=(house>.25)&(prop>.19)&(tree>.17)&(door<-.12)&(formal<-.16)&(stone<.24)&(M[:,:,3]==0)&(distance(M[:,:,3]==0)>.56)&(distance(~mask(cross))>.15)&(r>5.12)&(Z>-31)&(Z<32)&(np.abs(X)<49)
bed=safe&(garden>-.02)
margin=safe&((np.abs(town+.8)<.54)|(np.abs(side+.7)<.42)|(house<.79)|(prop<.64))
picked=[]
def clump(m,n,group):
 coords=np.argwhere(m)
 for j in rng.choice(len(coords),min(n,len(coords)),replace=False):
  i,k=coords[j]
  for _ in range(rng.integers(3,7) if group else rng.integers(2,5)):
   a,b=np.rint(rng.normal([i,k], [3.4,6.4])).astype(int)
   if not safe[a,b]:continue
   x,z=float(X[a,b]),float(Z[a,b])
   if any((x-v[1])**2+(z-v[3])**2<.073 for v in picked):continue
   y,xh=z*4+512,x*4+512
   rh=H[int(y):int(y)+2,int(xh):int(xh)+2]
   if rh.min()<1.4 or rh.max()-rh.min()>.17:continue
   level=float(map_coordinates(H,[[y],[xh]],order=1)[0])
   kind=str(rng.choice(['fern','briar','daisy','lupine'],p=[.22,.16,.35,.27] if group else [.45,.33,.16,.06]))
   h=rng.uniform(.42,.76) if group else rng.uniform(.24,.52)
   if kind=='lupine':h*=1.16
   picked.append([kind,x,round(level-.015,3),z,round(h,3),False])
clump(bed,160,True);clump(margin,265,False)
print('Street flowers and groundcover',len(picked))
(town_dir:=src.parents[1]/'地图/风铃渡/双溪镇/街区/街边花草.tres').write_text('[gd_resource type="Resource" format=3]\n\n[resource]\nmetadata/cards = '+json.dumps(picked,ensure_ascii=False)+'\n','utf8')
if len(sys.argv)>1:
 from PIL import Image
 c=np.array([86,115,58])+(np.array([153,112,73])-[86,115,58])*soil[:,:,None]
 c+=(np.array([197,171,141])-c)*stone[:,:,None]
 c+=(np.array([180,195,212])-c)*flag[:,:,None]
 c[house==0]=[74,46,38];c[M[:,:,3]>0]=[42,70,89]
 for k,x,y,z,h,_ in picked:
  a,b=round(z*16+1024),round(x*16+1024);c[a-2:a+3,b-2:b+3]=[240,203,100]
 Image.fromarray((c*ao[:,:,None]).astype('uint8')).crop((144,304,1904,1744)).resize((1320,1080)).save(Path(sys.argv[1])/'街巷分布.png')
