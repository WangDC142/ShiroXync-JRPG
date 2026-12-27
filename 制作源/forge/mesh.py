"""Small offline architectural modelling kit. Metres, Y up, Z toward the viewer.
The runtime never has to generate geometry. Every assembly becomes an editable
MeshInstance3D with its own origin and shared materials in a regular Godot scene.
"""
from resource_paths import SCENE_DIRS
from math import pi,tau,sin,cos,sqrt,atan2,hypot,floor,ceil
from contextlib import contextmanager
from collections import defaultdict
import os, struct, json, random
from pathlib import Path
import numpy as np
from array import array

HERE=Path(__file__).resolve().parent
ROOT=HERE.parent.parent
CACHE=Path(os.environ.get('WIND_FORGE',str(HERE/'.cache')))
CACHE.mkdir(parents=True,exist_ok=True)

def add(a,b):return (a[0]+b[0],a[1]+b[1],a[2]+b[2])
def sub(a,b):return (a[0]-b[0],a[1]-b[1],a[2]-b[2])
def mul(a,s):return (a[0]*s,a[1]*s,a[2]*s)
def cross(a,b):return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def dot(a,b):return a[0]*b[0]+a[1]*b[1]+a[2]*b[2]
def lens(a):return sqrt(dot(a,a))
def unit(a):return mul(a,1./max(1.e-8,lens(a)))
def mix(a,b,t):return a*(1-t)+b*t
def sat(v):return max(0,min(1,v))
def ramp(a,b,v):
 t=sat((v-a)/(b-a));return t*t*(3-2*t)
def rgb(c):
 if isinstance(c,str):return tuple(int(c[i:i+2],16)/255 for i in (0,2,4))
 if isinstance(c,(float,int)):return (c,c,c)
 return c
def tint(c,b):return tuple(min(1,f*g) for f,g in zip(rgb(c),rgb(b)))
def turn(v,a):return (v[0]*cos(a)+v[2]*sin(a),v[1],-v[0]*sin(a)+v[2]*cos(a))
def yt(x,y,z):return (x,y,z)
X=(1,0,0);Y=(0,1,0);Z=(0,0,1)
SIZE={'eastroad':3.,'setts':3.2,'wall':2.12,'lime':2.6,'slate':2.22,'tile':2.02,'oak':2.15,'moss':2.8,'schist':3.0,'soil':3.1,'rock':2.7,'path':3.,'trail':3.,'wood':1.9,'canvas':1.25,'plain':1.,'metal':2.15,'shingle':2.4,'basalt':1.95,'paving':2.6,'wheat':2.8,'path_snow':3.}
SIZE.update(powder=4.9,floe=7.21,rainset=3.5,bark=3.36,duff=3.54,straw=3.4,verdigris=2.4,ivory=3.13,rivets=2.25,grovepath=3.04,pinepath=3.16,goldpath=3.47,snowpath=3.26,seapath=3.1,tileice=2.45)
SIZE.update(lacquer=2.33,wash=3.16,cedar=2.27,scaleice=2.44,granite=3.24,winlog=2.71,searoof=3.13,saltbrick=2.83,hull=2.64,thatch=3.47,barnwood=2.63,adobe=3.8,leafroof=3.51,silkwood=3.11,rootfire=4.16,woven=2.44,fanset=3.14,copper=2.41,lakepath=3.41)
SIZE.update(brocade=2.17,moonsilk=3.8,orchid=2.21,basket=2.24,heron=3.2,sackcloth=2.61,starlead=2.7,waveglaze=2.415,sheafwood=2.3)
class Batch:
 def __init__(self):
  self.data=array('f');self.idx=array('i')
 def add(self,points,normal,tangent,uv,col,uv2):
  k=len(self.data)//18
  for i,v in enumerate(points):
   self.data.extend((*v,*normal,*tangent,*uv[i],*col[i],*uv2[i]))
  self.idx.extend((k,k+2,k+1))
  if len(points)==4:self.idx.extend((k,k+3,k+2))
 def write(self,file,pivot,lights):
  buf=np.asarray(self.data,dtype='<f4').reshape(-1,18)
  # UV2.y stores the cutaway exemption plus a continuous, baked lamp term.
  if lights:
   xyz=buf[:,:3];lo=xyz.min(axis=0);hi=xyz.max(axis=0)
   light=np.zeros(len(buf),dtype=np.float32)
   for x,y,z,r,power,_ in lights:
    pos=np.array((x,y,z),dtype=np.float32)
    radius=r*1.32
    if np.any(pos+radius<lo) or np.any(pos-radius>hi):continue
    delta=xyz-pos
    falloff=np.maximum(0.,1.-np.einsum('ij,ij->i',delta,delta)/(radius*radius))
    light+=falloff*falloff*power
   buf[:,17]+=.43*(1.-np.exp(-light))
  buf[:,:3]-=np.asarray(pivot,dtype='<f4')
  file.write(struct.pack('<II',len(buf),len(self.idx)))
  for s,e in [(0,3),(3,6),(6,10),(10,12),(12,16),(16,18)]:
   file.write(buf[:,s:e].tobytes())
  file.write(self.idx.tobytes())

class World:
 def __init__(self,key,seed=13):
  self.key=key; self.r=random.Random(seed)
  self.groups={};self.g=None;self.offset=(0,0,0);self.angle=0.
  self.info=dict(key=key,floors=[],blocks=[],lights=[],smoke=[],leaf=[],marks=[],npcs=[],events=[],paths=[],mirrors=[],water=-1.7)
  self.serial=defaultdict(int)
 def unique(self,tag):
  self.serial[tag]+=1
  return tag if self.serial[tag]==1 else tag+'_%02d'%self.serial[tag]
 @contextmanager
 def group(self,name,pivot=None,role='static',**opts):
  prev=self.g
  k=self.unique(name)
  self.g=dict(name=k,pivot=self.pos(pivot or (0,0,0)),role=role,options=opts,surfaces=defaultdict(Batch))
  self.groups[k]=self.g
  yield self.g
  self.g=prev
 @contextmanager
 def at(self,x,y,z,a=0):
  oa,off=self.angle,self.offset
  self.offset=self.pos((x,y,z));self.angle+=a
  yield
  self.offset=off;self.angle=oa
 def pos(self,v):return add(self.offset,turn(v,self.angle))
 def face(self,p,mat='oak',col=1.,uv=None,n=None,ao=None,blend=None):
  mat=getattr(self,'palette',{}).get(mat,mat)
  pts=[self.pos(v) for v in p]
  v1=sub(pts[1],pts[0]);v2=sub(pts[-1],pts[0])
  if lens(cross(v1,v2))<.0000001:return
  m=len(p)
  norm=unit(cross(v1,v2)) if n is None else unit(turn(n,self.angle))
  if uv is None:
   f=SIZE.get(mat,2.5);w=lens(v1)/f;h=lens(v2)/f
   uv=[(0,h),(w,h),(w,0),(0,0)] if m==4 else [(0,h),(w,h),(w*.5,0)]
  a,b=uv[1][0]-uv[0][0],uv[1][1]-uv[0][1]
  c,d=uv[-1][0]-uv[0][0],uv[-1][1]-uv[0][1]
  det=a*d-b*c
  if abs(det)>.0000001:
   tan=unit(mul(sub(mul(v1,d),mul(v2,b)),1./det))
   sec=unit(mul(sub(mul(v2,a),mul(v1,c)),1./det))
   sign=-1. if dot(cross(norm,tan),sec)<0 else 1.
  else:tan=unit(v1);sign=1.
  colors=col if isinstance(col,list) else [col]*m
  ao=ao if isinstance(ao,(list,tuple)) else [ao if ao is not None else 1.]*m
  cols=[(*rgb(colors[j])[:3],sat(ao[j])) for j in range(m)]
  uv2=blend if isinstance(blend,list) else [(blend or 0.,0.)]*m
  if self.g['name'].startswith(('Bridges_','Pier_','Steps_')):uv2=[(q[0],1.) for q in uv2]
  self.g['surfaces'][mat].add(pts,norm,(*tan,sign),uv,cols,uv2)
 def flat(self,x0,z0,x1,z1,y,mat='setts',col=1.,size=None,ao=None,add_y=0.):
  s=size or SIZE.get(mat,2.4)
  pts=[(x0,y,z1),(x1,y,z1),(x1,y+add_y,z0),(x0,y+add_y,z0)]
  self.face(pts,mat,col,[(x/s,z/s) for x,_,z in pts],ao=ao)
 def box(self,x,y,z,w,h,d,mat='oak',col=1.,lower=.84,top=True,bottom=False):
  # A solid positioned at its centre. Texture origin is continuous across a wall.
  x0,x1=x-w*.5,x+w*.5;y0,y1=y-h*.5,y+h*.5;z0,z1=z-d*.5,z+d*.5
  s=SIZE.get(mat,2.5)
  for a,b in [((x0,z1),(x1,z1)),((x1,z0),(x0,z0)),((x1,z1),(x1,z0)),((x0,z0),(x0,z1))]:
   pts=[(a[0],y0,a[1]),(b[0],y0,b[1]),(b[0],y1,b[1]),(a[0],y1,a[1])]
   sign=1 if a[1]==z1 and b[1]==z1 or a[0]==x0 and b[0]==x0 else -1
   if h>max(w,d)*2. and mat in ('oak','wood'):
    uv=[(-v[1]/s,((v[0]+v[2])*sign)/s) for v in pts]
   else:uv=[((v[0]+v[2])*sign/s,-v[1]/s) for v in pts]
   self.face(pts,mat,col,uv,ao=[lower,lower,1.,1.])
  if top:self.flat(x0,z0,x1,z1,y1,mat,col,s)
  if bottom:self.face([(x0,y0,z0),(x1,y0,z0),(x1,y0,z1),(x0,y0,z1)],mat,col)
 def beam(self,a,b,w,h=None,mat='oak',col=1.,front=Z):
  h=h if h is not None else w
  axis=unit(sub(b,a));l=lens(sub(b,a));s=SIZE.get(mat,2.3)
  if l<.0001:return
  if abs(dot(axis,front))>.982:front=Y if abs(axis[1])<.98 else X
  u=mul(unit(cross(front,axis)),w*.5);v=mul(unit(cross(axis,u)),h*.5)
  ring=[sub(mul(u,-1),v),sub(u,v),add(u,v),sub(v,u)]
  for i,t in enumerate(ring):
   j=ring[(i+1)%4]
   points=[add(a,j),add(b,j),add(b,t),add(a,t)]
   off=(a[1]+a[0]*.137)/s
   uv=[(.01,off),(l/s,off),(l/s,off+w/s),(.01,off+w/s)]
   self.face(points,mat,col,uv)
  self.face([add(b,t) for t in ring],mat,col)
  self.face([add(a,t) for t in ring[::-1]],mat,col)
 def pole(self,a,b,r,r2=None,mat='oak',col=1.,sides=9,cap=True):
  r2=r if r2 is None else r2
  axis=unit(sub(b,a));f=Y if abs(axis[1])<.95 else X
  u=unit(cross(f,axis));v=unit(cross(axis,u))
  ring=[add(mul(u,cos(tau*i/sides)),mul(v,sin(tau*i/sides))) for i in range(sides)]
  aa=[add(a,mul(q,r)) for q in ring];bb=[add(b,mul(q,r2)) for q in ring]
  s=SIZE.get(mat,2);l=lens(sub(b,a))
  for i in range(sides):
   j=(i+1)%sides;t=i*tau*r/s;d=(i+1)*tau*r/s
   if r2>.001:self.face([aa[i],aa[j],bb[j],bb[i]],mat,col,[(t,l/s),(d,l/s),(d,0),(t,0)],ao=[.77,.77,1.,1.])
   else:self.face([aa[i],aa[j],b],mat,col,[(t,l/s),(d,l/s),((d+t)/2,0)])
   if cap and r2>.001:self.face([b,bb[i],bb[j]],mat,col,[(.5,.5),(.5+.5*cos(tau*i/sides),.5+.5*sin(tau*i/sides)),(.5+.5*cos(tau*j/sides),.5+.5*sin(tau*j/sides))])
 def cylinder(self,x,y,z,r,h,mat='oak',col=1.,r2=None,sides=10):
  self.pole((x,y,z),(x,y+h,z),r,r2,mat,col,sides)
 def card(self,mat,x,y,z,w,h,col=1.,a=0.,lean=0.,flip=False,base=.85,style=0.,crop=0.):
  # y is the bottom anchor, the four points are real world vertices.
  y+=h*crop;h*=1.-crop;lean*=1.-crop
  dx=cos(a)*w*.5;dz=-sin(a)*w*.5
  v=[(x-dx,y,z-dz),(x+dx,y,z+dz),(x+dx,y+h,z+dz-lean),(x-dx,y+h,z-dz-lean)]
  a,b=(1.,0.) if flip else (0.,1.)
  self.face(v,mat,col,[(a,1.-crop),(b,1.-crop),(b,0),(a,0)],ao=[base,base,1,1],blend=style)
 def ball(self,x,y,z,r,mat='plain',col=1.,sides=7,squash=1):
  self.pole((x,y-r*squash,z),(x,y+.07*r,z),r*.53,r,mat,col,sides,False)
  self.pole((x,y+.07*r,z),(x,y+r*squash,z),r,r*.46,mat,col,sides,True)
 def floor(self,x0,z0,x1,z1,y,y1=None,axis='z',kind='ground',**o):
  # Rectangles share exactly the same edges as their visible counterparts.
  self.info['floors'].append([x0,z0,x1,z1,y,y if y1 is None else y1,axis,kind,o])
 def block(self,x,z,w,d,extra=.0):
  xx,_,zz=self.pos((x,0,z)); self.info['blocks'].append([xx,zz,w*.5+extra,d*.5+extra,self.angle])
 def doorstep(self,x,top,z,w,d):
  xx,yy,zz=self.pos((x,top,z))
  self.info.setdefault('thresholds',[]).append([xx,zz,w*.5,d*.5,self.angle,yy])
 def glow(self,x,y,z,size=2.3,energy=1.0,color='ffb459'):
  self.info['lights'].append([*self.pos((x,y,z)),size,energy,color])
 def mark(self,id,name,x,z,y=0.,kind='point'):
  self.info['marks'].append([id,name,x,z,y,kind])
 def path(self,pts,width):
  self.info['paths'].append([pts,width])
 def closest(self,x,z,paths=None):
  best=1e6
  for path,w in paths or self.info['paths']:
   for (a,b),(c,d) in zip(path,path[1:]):
    t=sat(((x-a)*(c-a)+(z-b)*(d-b))/max(.00001,(c-a)**2+(d-b)**2))
    best=min(best,hypot(x-mix(a,c,t),z-mix(b,d,t))-w)
  return best
 def roofline(self):
  """Conservative one metre canopy heights for the local, unobstructed camera.
  Include solid façades even when no vertices fall inside a given cell.
  """
  import base64
  heights=np.zeros((100,120),dtype=np.uint8)
  skip={'lakepath','path','trail','soil','setts','moss','eastroad','grovepath','pinepath','snowpath','seapath','goldpath','powder','floe','duff','straw'}
  for group in self.groups.values():
   if group['role'] in ('water','cascade','pilot') or group['name'].startswith(('Bridges_','Pier_','Steps_')):continue
   if group['role']=='skip':
    # Project the swept box under every cable chord the trolley can traverse.
    # The base mesh only describes one phase along this span.
    opt=group['options'];wire=opt['wire'];finish=len(wire)-1
    for j,(a,b) in enumerate(zip(wire,wire[1:])):
     if j+1<opt['near']*finish or j>(1.-opt['near'])*finish:continue
     l=max(0,floor(min(a[0],b[0])-1.05)+60);r=min(120,floor(max(a[0],b[0])+1.05)+61)
     k=max(0,floor(min(a[2],b[2])-.73)+40);t=min(100,floor(max(a[2],b[2])+.73)+41)
     if r>l and t>k:
      patch=heights[k:t,l:r]
      np.maximum(patch,min(255,max(0,ceil((max(a[1],b[1])+4.22)*8.))),out=patch)
    continue
   for name,batch in group['surfaces'].items():
    if name in skip or not batch.idx:continue
    buf=np.asarray(batch.data,dtype='<f4').reshape(-1,18)
    p=buf[np.asarray(batch.idx,dtype='<i4').reshape(-1,3),:3]
    lo=np.floor(p.min(axis=1)).astype(int)
    hi=np.floor(p.max(axis=1)).astype(int)
    h=np.clip(np.ceil((p[:,:,1].max(axis=1)+4.)*8.),0,255).astype(np.uint8)
    x0=(lo[:,0]+60).clip(0,119); x1=(hi[:,0]+60).clip(0,119)
    z0=(lo[:,2]+40).clip(0,99); z1=(hi[:,2]+40).clip(0,99)
    if group['role']=='wheel':
     heights[z0.min():z1.max()+1,x0.min():x1.max()+1]=np.maximum(heights[z0.min():z1.max()+1,x0.min():x1.max()+1],h.max())
     continue
    # Accumulate the many small faces in batches, then fill the few broad ones.
    for dz in range(3):
     for dx in range(3):
      q=((x1-x0)>=dx)&((z1-z0)>=dz)
      if not q.any():continue
      np.maximum.at(heights,(z0[q]+dz,x0[q]+dx),h[q])
    for i in np.flatnonzero((x1-x0>=3)|(z1-z0>=3)):
     patch=heights[z0[i]:z1[i]+1,x0[i]:x1[i]+1]
     np.maximum(patch,h[i],out=patch)
  self.info['roofline']=base64.b64encode(heights.tobytes()).decode('ascii')
 def write(self):
  if self.key not in ['arena','study'] and not self.key.startswith('fight_'):self.roofline()
  def pack(x):
   if type(x) is float:return round(x,5)
   if isinstance(x,dict):return {k:pack(v) for k,v in x.items()}
   if isinstance(x,(list,tuple)):return [pack(v) for v in x]
   return x
  desc=[];tri=0;surfaces=0
  with (CACHE/(self.key+'.bin')).open('wb') as file:
   for g in self.groups.values():
    if not g['surfaces']:continue
    e={k:v for k,v in g.items() if k!='surfaces'};e['materials']=[]
    for mat,batch in g['surfaces'].items():
     if not batch.data:continue
     e['materials'].append(mat);batch.write(file,g['pivot'],self.info['lights'] if g['role']=='static' else []);tri+=len(batch.idx)//3;surfaces+=1
    desc.append(e)
  (CACHE/(self.key+'.json')).write_text(json.dumps(pack(desc),ensure_ascii=False),encoding='utf8')
  (ROOT/SCENE_DIRS[self.key]/(self.key+'.json')).write_text(json.dumps(pack(self.info),ensure_ascii=False,indent=1),encoding='utf8')
  print(self.key, len(desc),'assemblies',surfaces,'surfaces',tri,'tris',len(self.info['blocks']),'colliders',flush=True)
