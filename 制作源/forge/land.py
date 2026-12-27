"""Stepped river terraces, vegetation, and the traversable surface description."""
from mesh import *
from masonry import BRASS, BROWN, CHARCOAL
def field(g,name,x0,z0,x1,z1,y,paint='path',walk=True,unit=.665,c='ffffff',rough=.016,base=None,custom=None):
 # Use an explicit second UV channel for the footpath / wild growth boundary.
 # Additional contact darkening is baked against adjacent props and ledge edges.
 nx=max(1,ceil((x1-x0)/unit));nz=max(1,ceil((z1-z0)/unit))
 pts=[];r=g.r; aabb=[]
 for cx,cz,w,h,t in g.info['blocks']:
  if cx+w+h<x0-3 or cx-w-h>x1+3 or cz+h+w<z0-3 or cz-h-w>z1+3:continue
  aabb.append((cx,cz,w,h,cos(t),sin(t)))
 for j in range(nz+1):
  for i in range(nx+1):
   x=mix(x0,x1,i/nx);z=mix(z0,z1,j/nz)
   if 0<i<nx and 0<j<nz:x+=r.uniform(-.16,.16)*unit;z+=r.uniform(-.16,.16)*unit
   dist=g.closest(x,z) if base is None else base
   rr=.125*sin(x*2.14+z*1.43)+.11*sin(z*3.2)+.22*sin(x*.91-z*.53)
   mix1=ramp(-.82,.69,dist+rr)
   edge=min(x-x0,x1-x,z-z0,z1-z)
   h=y+(r.uniform(-.34,1.)*rough*(.08+.92*mix1) if edge>.05 else 0.)
   occ=1.
   for xx,zz,w,d,t1,t2 in aabb:
    dx=x-xx;dz=z-zz
    a=max(0,abs(dx*t1-dz*t2)-w);b=max(0,abs(dx*t2+dz*t1)-d)
    if a<1.33 and b<1.33:occ=min(occ,.56+.44*ramp(-.065,1.24,hypot(a,b)))
   strength=sat(.95+.05*sin(x*.85-z*.45)+.025*sin(x*2.-z*2.1)+r.uniform(-.062,.06))
   if custom:
    h,mix1,occ=custom(x,z,h,mix1,occ)
   pts.append(((x,h,z),tint(c,strength),occ,(sat(mix1),0.)))
 with g.group('Land_'+name,((x0+x1)/2,y,(z0+z1)/2),folder='Terrain',noshadow=True):
  s=SIZE[paint]
  for j in range(nz):
   for i in range(nx):
    k=i+j*(nx+1)
    a=[pts[t] for t in (k+nx+1,k+nx+2,k+1,k)]
    g.face([v[0] for v in a],paint,[v[1] for v in a],[(p[0]/s,p[2]/s) for p,*_ in a],ao=[v[2] for v in a],blend=[v[3] for v in a])
 if walk:g.floor(x0,z0,x1,z1,y,kind='earth' if paint=='trail' else 'ground')

def rock(g,x,y,z,rx,ry,rz=None,col='c9c0b0',layers=3,count=7,mat='schist',moss=.28,block=False):
 r=g.r
 if rz is None:rz=rx*.78
 if block:g.block(x,z,rx*1.62,rz*1.61)
 a=r.random()
 rings=[];seed=[r.uniform(.83,1.14) for _ in range(count)]
 for j in range(layers+1):
  t=j/layers
  scale=mix(1.,.65,t**2.65)*(.74 if j==0 else 1.)
  if j==layers:scale*=r.uniform(.59,1.12)
  ring=[]
  for i in range(count):
   q=a+i*tau/count+r.uniform(-.08,.08);k=scale*seed[i]*r.uniform(.9,1.06)
   h=y+ry*(mix(-.19,.917,t)+r.uniform(-.103,.098))
   ring.append((x+rx*(cos(q)*k+.126*t),h,z+rz*(sin(q)*k-.05*t)))
  rings.append(ring)
 c=tint(col,r.uniform(.84,1.08))
 for j in range(layers):
  for i in range(count):
   k=(i+1)%count
   p=[rings[j][k],rings[j][i],rings[j+1][i],rings[j+1][k]]
   f=2.5
   uv=[((xx*.7+zz*.61)/f,-yy/f) for xx,yy,zz in p]
   if abs(uv[0][0]-uv[1][0])<.07:uv=[((xx*.67-zz*.78)/f,-yy/f) for xx,yy,zz in p]
   if g.key=='town' and x< -30:
    # Project along each face's horizontal tangent, including narrow side faces.
    dx=p[1][0]-p[0][0];dz=p[1][2]-p[0][2]
    span=max(.001,hypot(dx,dz))*f
    uv=[((xx*dx+zz*dz)/span,-yy/f) for xx,yy,zz in p]
   a0=mix(.52,.99,j/layers);a1=mix(.52,1.0,(j+1)/layers)
   kcol=tint(c,r.uniform(.91,1.05))
   g.face(p,mat,kcol,uv,ao=[a0,a0,a1,a1])
 top=(x+rx*.11,y+ry*.995,z-rz*.09)
 tmat='moss' if r.random()<moss else mat
 for i in range(count):
  p=[top,rings[-1][(i+1)%count],rings[-1][i]]
  g.face(p,tmat,tint(c,1.03 if tmat==mat else .96),[(xx/2.88,zz/2.88) for xx,yy,zz in p])

def tree(g,x,y,z,h,s='maple',block=True,detail=True,col=1.,anchored=False,plant=True):
 r=g.r
 if plant and block:g.block(x,z,.12*h+.13,.12*h+.13)
 if s=='wild':s=r.choice(['maple','ginkgo','fir','fir'])
 tone=tint(col,r.choice(['e0d8cc','c0baa7','e7dacd','b9bbb3','c9c5ac']))
 if s=='fir':tone=tint(col,r.choice(['c2cdce','b8c6c6','c6cdcc','bccecb','abb6b8']))
 flip=r.choice([True,False]);drift=r.uniform(-.12,.12)
 # Sample the same crown variations for cleared beds so removing a tree
 # does not reshuffle the ground cover or the rest of the seeded valley.
 roots=[r.random()*.51 for _ in range(4)] if s!='fir' and detail else []
 crowns=[(.36+.14*r.random(),r.uniform(.44,.58),r.uniform(.34,.44)) for _ in range(3)] if s=='maple' and detail else []
 w=h*(r.uniform(.54,.755) if s=='fir' else r.uniform(.83,1.086))
 if not plant:return
 if s!='fir' and detail:
  # A solid stem with exposed roots and branches into separate crowns.
  scale=h/6
  g.pole((x,y-.18,z),(x-h*.052,y+h*.28,z-.03),h*.053,h*.031,'oak','988474',8)
  g.pole((x-h*.052,y+h*.25,z-.03),(x+h*.05,y+h*.54,z-.34),h*.036,h*.014,'oak','ae9181',7)
  for i in range(4):
   t=i*tau/4+roots[i]
   g.pole((x+h*.108*cos(t),y-.06,z+h*.1*sin(t)),(x-.012*h,y+h*.12,z),.04*h,.018*h,'oak','867560',5)
  for i in range(5):
   t=i*tau/5;xx=x+h*.242*cos(t);zz=z+h*.166*sin(t)
   g.pole((x-h*.048,y+h*.28,z),(xx,y+.61*h,zz),h*.028,h*.009,'oak','9c8a77',6)
   if s=='maple' and (i%2==0):
    lift,width,height=crowns[i//2]
    g.card('crown',xx,y+h*lift,zz,h*width,h*height,tint(tone,.86),a=.52*cos(t),lean=.12*h,flip=i%3!=0)
   elif s=='ginkgo' and i%2==0:
    g.card('ginkgo',xx,y+h*.285,zz-.15,h*.51,h*.546,tone,a=.3*cos(t),lean=h*.045,flip=i==2,crop=.28)
  if not anchored:g.info['leaf'].append([x,y+.77*h,z,h*.44])
 elif detail:
  g.pole((x,y-.13,z),(x,y+h*.65,z-.04),h*.043,h*.011,'oak','937968',7)
  g.card('fir',x,y,z,h*.58,h*.95,tint(tone,.78),a=1.29+drift,lean=.04*h,flip=not flip,crop=.15)
 g.card(s,x,y-.038,z+.05,w,h,tone,a=drift,lean=h*.084,flip=flip,base=.73,crop=(.148 if s=='fir' else .26) if detail else 0.)
def shrub(g,x,y,z,s,what='briar',color=1.,solid=False):
 r=g.r
 if solid:g.block(x,z,s*.64,s*.45)
 f=r.uniform(.56,.87)
 h=s*f
 if what=='lupine':h*=1.19
 if what=='fern':h*=.86
 c=tint(color,r.choice(['d9d9c1','e1d6c5','c3ccb5','f1e6d4','d1d5c4']))
 if what in ('daisy','lupine'):c=tint(color,r.uniform(.9,1.04))
 g.card(what,x,y-.04,z,s,h,c,a=r.uniform(-.43,.39),lean=h*.32,flip=r.random()>.5,base=.62)
 if s>.63:
  g.card(what,x-.12*s,y-.02,z+.072*s,s*.86,h*.77,tint(c,.93),a=r.choice([-1.,1.])*r.uniform(.53,1.31),lean=h*.2,flip=True,base=.68)

def grass(g,x,y,z,size,ochre=False):
 r=g.r
 cc=r.choice(['a79852','908449','ac9458','909855','6e8141']) if ochre else r.choice(['929246','788446','858f45','99a455','697b33','778b4a'])
 for i in range(r.randint(3,6)):
  a=r.random()*tau;l=r.uniform(.65,1.36)*size
  w=.17*l;xx=x+cos(a)*l*.34;zz=z+sin(a)*l*.32
  g.face([(xx-w,y-.02,zz),(xx+w,y-.02,zz),(xx+cos(a)*l*.65,y+l,zz+sin(a)*l*.56)],'plain',[tint(cc,.6),tint(cc,.62),tint(cc,1.14)])
def scatter(g,name,rect,y,count=150,field_mode=False,margin=0.,exclusion=None,leaves=True):
 x0,z0,x1,z1=rect;r=g.r
 with g.group('Verge_'+name,((x0+x1)/2,y,(z0+z1)/2),folder='Understory',noshadow=True,distance=47.):
  for _ in range(count):
   x=r.uniform(x0,x1);z=r.uniform(z0,z1)
   dist=g.closest(x,z)
   if exclusion and exclusion(x,z):continue
   if dist<-.43+margin and r.random()>.054:continue
   if any(abs(x-bx)<w*.93 and abs(z-bz)<d*.93 for bx,bz,w,d,a in g.info['blocks'] if w>1.5):continue
   if dist>-.14+margin:
    t=r.random()
    if t<.26 and dist>.31:
     shrub(g,x,y,z,r.uniform(.38,1.4 if field_mode else 1.05),r.choice(['briar','briar','fern','fern','daisy','lupine']))
    elif t<.43:
     rock(g,x,y-.018,z,r.uniform(.086,.295),r.uniform(.07,.28),col='c1b8a6',layers=1,count=5,moss=.05)
    else:grass(g,x,y,z,r.uniform(.08,.28),r.random()<.23)
   if leaves:
    for _ in range(r.choice([1,2,3,4])):
     u=x+r.uniform(-.21,.21);v=z+r.uniform(-.22,.22);a=r.random()*tau;l=r.uniform(.041,.124)
     h=y+.028;dx=cos(a)*l;dz=sin(a)*l
     c=r.choice(['bf642a','dd912e','deaf49','8c5331','d98337','ae8038','a9361f','bca35b'])
     p=[(u-dx,h,v-dz),(u-dz*.51,h+.009,v+dx*.51),(u+dx,h+.014,v+dz),(u+dz*.54,h,v-dx*.54)]
     g.face(p,'plain',c)
def ivy(g,x,y,z,w,h,side=0,col=1.):
 g.card('ivy',x,y-h,z,w,h,col,a=side,lean=-.044,flip=(g.r.random()>.5),base=.78)
def wall(g,name,x0,z0,x1,z1,y,base,stone=True,cap=True,green=True,depth=.36):
 length=hypot(x1-x0,z1-z0);a=-atan2(z1-z0,x1-x0);r=g.r
 with g.at((x1+x0)*.5,0,(z1+z0)*.5,a),g.group('Walls_'+name,(0,y,0),folder='Retaining'):
  g.box(0,(y+base)*.5,0,length,y-base,depth,'wall' if stone else 'schist','bfc0b2' if stone else 'a19e96',.45)
  if cap:
   n=max(1,ceil(length/.735))
   for k in range(n):
    g.box(length*((k+.5)/n-.5),y+.038,0,length/n-.011,.166,depth+.18,'basalt' if stone else 'schist',r.choice(['c7c2ac','d6cbb2','aea997','bfb8a9']),.78)
  if green:
   for k in range(ceil(length*1.02)):
    x=r.uniform(-.486,.486)*length
    if r.random()<.53:ivy(g,x,y+.089,depth*.5+.11,r.uniform(.42,1.32),min(y-base+.1,r.uniform(.54,1.29)),col='b6bc9c')
    if not stone:rock(g,x,base-.28,depth*.42,r.uniform(.49,1.29),r.uniform(.8,1.22)*(y-base),r.uniform(.35,.98),col=r.choice(['9a998b','b2a59a','aaa8a0']),moss=.62)
def stairs(g,name,x,z_high,z_low,w,y0,y1,timber=False,rails=True):
 # z_high at the top. Nav height interpolates continuously and feet use the actual step level.
 n=max(4,round((y1-y0)/(.192 if timber else .18)));run=(z_low-z_high)/n;dh=(y1-y0)/n;r=g.r
 with g.group('Steps_'+name,(x,y0,z_low),folder='Stairs'):
  for i in range(n):
   z=z_low-(i+.5)*run;yy=y0+dh*(i+1)
   w0=w+.28*(1-i/n)
   if timber:
    g.box(x,yy-dh*.5,z,w0,dh,run,'wood','bb9674',.68)
   else:
    # Each tread shares its bevel and riser endpoints, with no coplanar trim.
    back=z-run*.5;front=z+run*.5;bevel=.035
    for j in range(3):
     a=x+w0*(j/3-.5);b=a+w0/3
     tone=r.choice(['d2c9bb','ccc4b5','cdc7ba','c8bfae'])
     g.flat(a,back,b,front-bevel,yy,'step',tone,2.83)
     for zl,yl,zh,yh,col in [(front,yy-bevel,front-bevel,yy,'dfd3bf'),(front,yy-dh,front,yy-bevel,'ada798')]:
      g.face([(a,yl,zl),(b,yl,zl),(b,yh,zh),(a,yh,zh)],'step',col,[(u/2.83,v/2.83) for u,v in [(a,-yl),(b,-yl),(b,-yh),(a,-yh)]])
   for sign in [-1,1]:
    xx=x+sign*(w*.5+.105)
    g.box(xx,(y0-.28+yy+.11)*.5,z,.30,yy-y0+.39,run,'oak' if timber else 'basalt','a19783' if not timber else '957457',.58)
  for sign in [-1,1]:
   xx=x+sign*(w*.5+.105)
   a=(xx,y0+.167,z_low);b=(xx,y1+.172,z_high)
   g.beam(a,b,.14,.37,'oak' if timber else 'wall','bfa477' if timber else 'd0c5aa',front=X)
   if rails:
    for j in [0,.52,1.]:
     k=mix(z_low,z_high,j);h=mix(y0,y1,j)
     g.box(xx,h+.491,k,.176,1.047,.176,'oak','9c8267')
     g.box(xx,h+1.03,k,.23,.088,.23,'metal','7c7760')
    g.beam((xx,y0+.94,z_low),(xx,y1+.94,z_high),.12,.118,'oak','bb986f')
    g.beam((xx,y0+.55,z_low),(xx,y1+.55,z_high),.07,.075,'oak','9b7b68')
  g.floor(x-w*.5+.115,z_high,x+w*.5-.115,z_low,y1,y0,'z','stairs',n=n,wood=timber)

def stream(g,name,x0,x1,z0,z1,y,curves=None,tint1='ffffff'):
 # Fine edge strips carry the foam mask. Interior is rendered with a reflected view of the bank.
 with g.group('Water_'+name,((x0+x1)/2,y,(z0+z1)/2),role='water',folder='Water'):
  n=ceil((z1-z0)/.45);points=[];cols=[]
  for j in range(n+1):
   z=mix(z0,z1,j/n)
   xl,xr=curves(z) if curves else (x0,x1)
   xx=[xl-.32,xl+.11,xl+.41,xl+1.04,(xl+xr)*.5,xr-1.04,xr-.41,xr-.11,xr+.32]
   points.append([(x,y,z) for x in xx]);cols.append([.83,.79,.46,.076,.0,.05,.44,.85,.82])
  for j in range(n):
   for i in range(8):
    p=[points[j+1][i],points[j+1][i+1],points[j][i+1],points[j][i]]
    g.face(p,'river',tint1,[(x*.3,z*.3) for x,y,z in p],ao=[cols[j+1][i],cols[j+1][i+1],cols[j][i+1],cols[j][i]])
def cascade(g,name,x,y,z,w,h):
 with g.group('Water_'+name,(x,y,z),role='cascade',folder='Water'):
  n=37 if w>1. else 11
  for i in range(n):
   a=i/n;b=(i+1)/n
   def q(t,u):
    lane=sin(19.*u+.7)+.39*sin(47.*u)
    return (x+(u-.5)*w*(1+.136*t)+.042*sin(46*u)+.066*t*sin(8*u),y+h*(1-t*t)+(.044*sin(16*u)+.033*sin(33*u))*(1.-t),z+1.049*t+(.053+.142*t)*lane+.127*t*sin(7.*u))
   for j in range(14):
    f=j/14;t=(j+1)/14
    g.face([q(t,a),q(t,b),q(f,b),q(f,a)],'fall',1.,[(a,t),(b,t),(b,f),(a,f)])
 g.info['mirrors'].append([x,y,z+1.1,w])
def hills(g,name,x0,x1,z,y,count=21):
 r=g.r
 with g.group('Backdrop_'+name,((x0+x1)*.5,y,z),folder='Horizon',noshadow=True):
  for i in range(count):
   x=mix(x0,x1,i/(count-1));d=r.uniform(2.2,5.6);z0=z+r.uniform(-2.54,2.54)
   h=r.uniform(3.6,10.44)
   rock(g,x,y-3.1,z0,d*1.7,h,d*1.1,col=r.choice(['87959a','8a9492','a3a9a1']),layers=3,count=8,moss=.27)
   for side in [-1,1]:
    tree(g,x+side*r.uniform(.21,2.24),y-2.+h*.75,z0+.75,r.uniform(4.,9.7),r.choice(['fir','fir','fir','ginkgo','maple']),False,False,'a8b3ae')
