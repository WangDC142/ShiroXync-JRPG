"""Curved timber walks and reed islands. Centre lines drive the map, decking and navigation."""
from province import *
import numpy as np
from island import terrace,edges
W=-.48

def smooth(nodes):
 p=np.array(nodes,dtype=float)
 for _ in range(3):
  a=.75*p[:-1]+.25*p[1:];b=.25*p[:-1]+.75*p[1:]
  p=np.vstack([p[0],np.stack((a,b),axis=1).reshape(-1,2),p[-1]])
 d=np.r_[0,np.cumsum(np.linalg.norm(np.diff(p,axis=0),axis=1))]
 steps=np.linspace(0,d[-1],round(d[-1]/.34)+1)
 return np.column_stack([np.interp(steps,d,v) for v in p.T])

def deck(g,key,nodes,width,plots):
 p=smooth(nodes);t=np.gradient(p,axis=0);t/=np.linalg.norm(t,axis=1)[:,None]
 n=np.column_stack((-t[:,1],t[:,0]))
 road(g,p[::4].tolist()+[p[-1].tolist()],width-.21)
 # Overlapping oriented strips use the existing bank interpolator, including on diagonals.
 for i in range(0,len(p)-1,4):
  j=min(i+4,len(p)-1);v=p[j]-p[i];v/=np.linalg.norm(v)
  q=np.array([-v[1],v[0]])*(width-.23)
  a=p[i]-.115*v;b=p[j]+.115*v
  poly=[a+q,a-q,b-q,b+q];rows=[]
  for z in sorted(set(round(float(pt[1]),6) for pt in poly)):
   xs=[]
   for (x0,z0),(x1,z1) in zip(poly,poly[1:]+poly[:1]):
    if min(z0,z1)-.000001<=z<=max(z0,z1)+.000001:
     if abs(z1-z0)<.000001:xs.extend([x0,x1])
     else:xs.append(x0+(x1-x0)*sat((z-z0)/(z1-z0)))
   if rows and z-rows[-1][0]<.00002:continue
   rows.append([z,float(min(xs)),float(max(xs))])
  g.floor(min(a[1] for a in rows),rows[0][0],max(a[2] for a in rows),rows[-1][0],.027,kind='pier',banks=rows,planks=True)
 r=g.r
 with g.group('Pier_'+key,folder='Quays',double=True):
  prev={}
  for i in range(len(p)-1):
   x,z=(p[i]+p[i+1])*.5
   # Cover the entire joint on oblique approaches. A centre-only test leaves
   # triangular water gaps at the outer corner of a board meeting a landing.
   if any(abs(x-u)+abs(n[i,0])*width<a-.19 and abs(z-v)+abs(n[i,1])*width<b-.19 for u,v,a,b in plots):
    prev.clear();continue
   side=width+r.uniform(-.045,.045);h=r.uniform(.022,.032)
   def pt(k,s,y=h):
    a,b=p[k]+n[k]*s+t[k]*(.006 if k==i else -.006)
    return (a,y,b)
   col=r.choice(['e2c8ac','f3dec2','d7c0a4','ead2b9','dec7a8','f6e3c4'])
   verts=[pt(i,-side),pt(i,side),pt(i+1,side),pt(i+1,-side)]
   u=r.random();v=r.random()
   g.face(verts,'oak',col,[(u,v),(u+side,v),(u+side,v+.16),(u,v+.16)])
   for a,b in zip(verts,verts[1:]+verts[:1]):
    g.face([a,(a[0],h-.15,a[2]),(b[0],h-.15,b[2]),b],'oak','977455')
   for sign in [-1,1]:
    a,y,b=pt(i,sign*(width-.19))
    if i%2==0:g.cylinder(a,h,b,.029,.014,'metal','74624a',sides=5)
    if i%7:continue
    if any(abs(a-u)<rx+.24 and abs(b-v)<rz+.24 for u,v,rx,rz in plots):prev.pop(sign,None);continue
    g.block(a,b,.214,.214)
    height=r.uniform(.56,.81)
    g.cylinder(a,-.94,b,.096,.94+height,'oak','956f51',.084,7)
    for level in [height-.17,height-.1]:g.cylinder(a,level,b,.107,.051,'woven','e1bf8a',sides=7)
    if i%28==14 and sign==1:
     g.cylinder(a,height,b,.086,.071,'metal','bc9e6e',sides=7)
     g.ball(a,height+.153,b,.091,'aether','dbf6bd',7,1.22)
     g.glow(a,height+.19,b,2.38,1.08)
    top=(a,height-.13,b)
    if sign in prev:
     start=prev[sign];last=start
     g.info.setdefault('ropes',[]).append([float(start[0]),float(start[2]),float(a),float(b)])
     for k in range(1,6):
      f=k/5;end=tuple(mix(l,m,f) for l,m in zip(start,top))
      end=(end[0],end[1]-.19*sin(pi*f),end[2])
      g.pole(last,end,.024,mat='woven',col='dfc59a',sides=4,cap=False);last=end
    prev[sign]=top
  # A pair of stringers under each run carries the ends of the boards.
  for k in range(0,len(p)-1,4):
   j=min(k+4,len(p)-1)
   for sign in [-1,1]:
    a,b=p[k]+n[k]*sign*(width-.27);u,v=p[j]+n[j]*sign*(width-.27)
    g.beam((a,-.19,b),(u,-.19,v),.135,.185,'oak','93745c')
 return p,width

def willow(g,x,z,s=1):
 r=g.r
 with g.group('Rain_Willow',folder='Groves',double=True),g.at(x,0,z):
  g.block(-.09*s,.02*s,1.63*s,1.57*s)
  g.info.setdefault('groves',[]).append([x,z,2.7*s,'green'])
  for i in range(8):
   a=i*tau/8
   g.pole((cos(a)*1.21*s,-.09,sin(a)*.91*s),(0,.97*s,0),.105*s,.297*s,'bark','9a805c',7)
  def limb(q):
   for a,b in zip(q,q[1:]):g.pole(tuple(v*s for v in a[:3]),tuple(v*s for v in b[:3]),a[3]*s,b[3]*s,'bark','977957',8)
  limb([(0,0,0,.51),(-.34,1.46,.04,.41),(.11,2.95,0,.32),(.72,4.16,0,.18),(.4,5.6,0,.06)])
  for i in range(13):
   a=i*2.4;d=r.uniform(2.25,4.24);h=5.86-d*.41+r.uniform(-.31,.78);u=cos(a);v=sin(a)
   limb([(-.19,2.19,0,.225),(u*d*.45,3.42,v*d*.45,.15),(u*d*.78,h+.19,v*d*.78,.09),(u*d,h,v*d,.034)])
   for j in range(13):
    ax=u*d+r.uniform(-.84,.84);az=v*d+r.uniform(-.83,.83);top=h+r.uniform(-.25,.56)
    length=r.uniform(1.22,3.02);col=r.choice(['bfd354','cfda66','9fb64e','e2db78','bdcb5c'])
    for k in range(4):
     b=k*.25;c=b+.25
     xx=ax+.32*sin(b*3.9+i);zz=az+.22*sin(b*5+j)
     g.card('ivy',xx*s,(top-length*c)*s,zz*s,r.uniform(.41,.86)*s,length*.39*s,col,r.uniform(-.65,.65),.09,flip=j%2==0)
    g.card('canopy',ax*s,(top-.74)*s,az*s,1.94*s,1.43*s,col,a)
def heron(g,x,z):
 g.info["mirrors"].append([x,W+.015,z,.37])
 with g.at(x,W,z):
  for j in [-1,1]:g.pole((.062*j,-.08,0),(.083*j,.53,.01),.018,mat='plain',col='514534',sides=4)
  g.ball(0,.57,0,.236,'plain','f4efe2',8,.61)
  for a,b in [((.12,.61,0),(.25,.78,0)),((.25,.78,0),(.17,.98,0)),((.17,.98,0),(.29,1.13,0))]:g.pole(a,b,.056,.042,'plain','fff9e8',6)
  g.ball(.305,1.13,0,.087,'plain','fffef2')
  g.pole((.37,1.133,0),(.65,1.102,0),.037,.003,'plain','e3a645',5)
  g.ball(.337,1.15,.071,.016,'plain','352a23',5)
def margin(g,name,rows,h=0):
 """Rounded banks use the same contour for foot placement and terrain."""
 terrace(g,name,rows,h)
 g.info.setdefault('reed_banks',[]).append(rows)
 r=g.r
 outline=[(l,z) for z,l,u in rows]+[(u,z) for z,l,u in rows[::-1]]
 with g.group('Marsh_Edge_'+name,folder='Terrain',double=True):
  for (x,z),(u,v) in zip(outline,outline[1:]+outline[:1]):
   d=hypot(x-u,z-v);nx=(v-z)/d;nz=(x-u)/d
   N=ceil(d/.62)
   for i in range(N):
    t=(i+.45)/N;a=mix(x,u,t);b=mix(z,v,t)
    if g.closest(a,b)<.29:continue
    size=r.uniform(.32,.87)
    rock(g,a+nx*.19,h-.31,b+nz*.19,size,r.uniform(.2,.57),size*.87,'a6a588',layers=2,moss=.48)
    if r.random()<.69:shrub(g,a-nx*.19,h-.07,b-nz*.19,r.uniform(.41,1.06),r.choice(['fern','fern','daisy','lupine']))
    if r.random()<.58:g.card('reedbed',a+nx*.66,W-.08,b+nz*.66,1.2,r.uniform(1.16,1.89),'eee5bd',r.uniform(-.48,.48))

def island(g,name,x,z,a,b,h=0):
 rows=[[z+b*t,x-a*f,x+a*f] for t,f in [(-1,.54),(-.71,.9),(-.16,1.013),(.36,.98),(.74,.87),(1,.58)]]
 margin(g,name,rows,h)

def outer_reeds(g,east):
 """Staggered reed islands with open channels to both ferries."""
 import random
 r=random.Random(4105 if east else 4106)
 for row in range(-79,46,9):
  with g.group('Outer_Plumes',folder='Groves',double=True,noshadow=True):
   for iz in range(10):
    for ix in range(148):
     x=-66+ix*.9+r.uniform(-.42,.42)
     z=row+.9*iz+r.uniform(-.42,.42)
     wave=1.65*sin(x*.33+z*.12)+1.21*cos(z*.48-x*.14)
     if east:
      if max(-z-21.8+wave,x-30.7-wave,-x-43+wave,z-23+wave)<0:continue
      if z<-18 and abs(x-21.8-5.6*sin((-z-23)*.19)-.39*(-z-23))<6.8+.47*wave:continue
      if x>25 and abs(z-2.85-2.9*sin((x-29)*.23))<3.45:continue
      if ((x-21)/9.1)**2+((z+23)/4.4)**2<1:continue
     else:
      if max(-z-33+wave,abs(x)-44+wave,z-31+wave)<0:continue
      # A tidal run behind the lookout turns back into the distant beds.
      if z<-32 and abs(z+37.8+2.42*sin(.21*x)+.8*sin(.47*x))<1.82+.64*cos(.35*x):continue
      if z>26 and abs(x+4.9-2.55*sin((z-21)*.31)+.24*(z-21))<3.95:continue
     if abs(z-3.86)<2.7 and 29<(-x if east else x)<45:continue
     mass=sin(.29*x+.21*z+sin(.39*z))+.71*cos(.49*z-.13*x)+.54*sin(.64*x-.32*z)
     if mass<-.62 or abs(z+42+3.3*sin(.22*x))<1.55:continue
     h=r.uniform(1.43,2.28)*(1+.12*mass)
     color=r.choice(['f4e1b8','e7daac','fff0cd','d9dfb3'])
     g.card('reedbed',x,W-.11,z,h*1.13,h,color,r.uniform(-.65,.65),.13,flip=r.random()<.5)

def mosaic(g,walks,plots,birds,boats):
 """Soft channels in a broad reed belt break into smaller bars toward open water."""
 r=g.r;east=g.key=='estuary'
 xx,zz=np.meshgrid(np.arange(-47,48,.68),np.arange(-34,33,.64))
 xx+=np.array([r.uniform(-.332,.332) for _ in xx.flat]).reshape(xx.shape)
 zz+=np.array([r.uniform(-.307,.307) for _ in zz.flat]).reshape(zz.shape)
 gap=np.full(xx.shape,100.)
 for line,w in walks:
  for a,b in line[::2]:gap=np.minimum(gap,np.hypot(xx-a,zz-b)-w)
 for u,v,a,b in plots:gap=np.minimum(gap,np.maximum(abs(xx-u)-a,abs(zz-v)-b))
 for rows in g.info.pop('reed_banks',[]):
  z,l,u=np.array(rows).T
  gap=np.minimum(gap,np.maximum.reduce([np.interp(zz,z,l)-xx,xx-np.interp(zz,z,u),z[0]-zz,zz-z[-1]]))
 for x,z,a,b in boats:gap=np.minimum(gap,(np.hypot((xx-x)/a,(zz-z)/b)-1)*2)
 # West ferry turning basin and the southbound bend.
 if not east:
  bend=-4.9+2.55*np.sin((zz-21.)*.31)-.24*(zz-21.)
  gap=np.minimum(gap,np.maximum(18.9-zz,abs(xx-bend)-3.42-.36*np.cos(zz*.93)))
  gap=np.minimum(gap,np.hypot(xx+5.4,zz-21.6)-3.91)
 for x,z in birds:gap=np.minimum(gap,np.hypot(xx-x,zz-z)-1.31)
 shoals=[]
 for row in range(0,len(xx),8):
  with g.group('Silver_Plumes',folder='Groves',double=True):
   for x,z,d in zip(xx[row:row+8].flat,zz[row:row+8].flat,gap[row:row+8].flat):
    if d<.22:continue
    drift=sin(.19*z+.15*x)+.61*sin(.41*z-.13*x)
    f=sin(x*.45+sin(z*.43)*1.52)+.81*cos(z*.62+x*.19)+.47*sin(x*.94-z*.39)
    if east:
     f-=max(0,(x+13)*.047)+max(0,-z-6)*.071
     if x>27+drift*4 or z< -26+drift*3:continue
     channel=abs(x-3.8*sin(.28*z)-6.4+.52*z)
    else:
     f+=.19
     channel=abs(x-3.8*sin(.28*z)-3.4-.45*z)
    if channel<1.91 or f<-.62 or d<.51:
     if r.random()<.15 and (not east or x<18):
      for _ in range(4):
       a=x+r.uniform(-.42,.42);b=z+r.uniform(-.38,.38);s=r.uniform(.064,.216)
       g.cylinder(a,W+.018,b,s,.016,'plain',r.choice(['899947','799052','acaf5a']),sides=7)
      if r.random()<.21:g.card('starlily',x,W+.027,z,.46,.35)
     continue
    scale=min(1.,.36+d*.43)*r.uniform(1.36,2.18)*(1+.114*f)
    color=r.choice(['ffe5af','fff1cd','ede7ac','e1e6b2','ffecd1'])
    g.card('reedbed',x,W-.09,z,scale*.92,scale,color,r.uniform(-.73,.73),.11,flip=sin(.43*x+z*.21)<-.69)
    if r.random()<.34:g.card('reedbed',x+.12,W-.07,z+.11,scale*.88,scale*.92,color,1.34,.06)
    if r.random()<.027 and abs(x)<33 and abs(z)<21:shoals.append([x,z,scale])
 outer_reeds(g,east)
 g.info['marsh']=shoals
 with g.group('White_Egrets',folder='Waterworks'):
  for x,z in birds:heron(g,x,z)

def deckyard(g,plots):
 for i,(x,z,a,b) in enumerate(plots):
  wharf(g,'Landing'+str(i),(x-a,z-b,x+a,z+b),0,posts=False)
  with g.group('Trestle',folder='Quays'):
   for side in [-1,1]:
    for end in [-1,1]:
     g.cylinder(x+side*(a-.18),-1.27,z+end*(b-.18),.116,1.31,'oak','9e7859',sides=8)

def approach(g,east):
 """Both halves share the straight boardwalk and lamp spacing at the crossing."""
 s=-1 if east else 1
 x,z=32.36*s,3.86
 a,b=sorted([s*29.1,s*43.6])
 wharf(g,'TwinSpan',(a,z-1.88,b,z+1.88),0,False,base=-1.28)
 g.floor(min(29.1*s,33.06*s),z-1.62,max(29.1*s,33.06*s),z+1.62,0,kind='pier')
 with g.group('Twin_Rails',folder='Quays',double=True):
  for t in [-1,1]:
   fence(g,a,z+t*1.77,b,z+t*1.77,0,.64,'rope',False)
   g.info.setdefault('ropes',[]).append([a,z+t*1.77,b,z+t*1.77])
 gate(g,'fen' if east else 'estuary',x,0,z,'W' if east else 'E',3.39)
 return (s*36.35,z,7.25,1.88)
