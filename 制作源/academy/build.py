"""Windford academy. Run from project root, then bake.gd. Units are metres."""
import math,random,struct,sys
from pathlib import Path
from math import sin,cos,pi,sqrt,tau
import numpy as np
import json,os
os.environ['WIND_FORGE']=sys.argv[1]
sys.path.insert(0,str(Path(__file__).resolve().parents[1]/'forge'))
from mesh import World,SIZE,rgb
R=random.Random(731)
out=Path(sys.argv[1])
groups={}
walls=[]
V=np.array
wood='98532c'; dark='512d20'; trim='bd753d'; gold='edaf50'; brass='b16b2c'; ink='25202a'; blue='1c416a'; paper='ffdfa0'
def node(name,x=0,y=0,z=0,hit=None,rot=0):
 global buf,pos,angle
 pos=(x,y,z);angle=rot;buf=[]
 groups[name]=(pos,angle,buf,hit)
def q(a,b,c,d,col,t=0,uv=(1,1),ao=1):
 u,v=uv
 buf.append(((a,b,c,d),col,t,u,v,ao))
def box(x,y,z,w,h,d,col=wood,t=0,ao=1):
 a=x-w/2;b=x+w/2;i=y-h/2;j=y+h/2;k=z-d/2;l=z+d/2
 q((a,j,l),(a,i,l),(b,i,l),(b,j,l),col,t,(w,h),ao)
 q((b,j,k),(b,i,k),(a,i,k),(a,j,k),col,t,(w,h),ao)
 q((a,j,k),(a,j,l),(b,j,l),(b,j,k),col,t,(w,d),ao)
 q((a,i,l),(a,i,k),(b,i,k),(b,i,l),col,t,(w,d),ao)
 q((b,j,l),(b,i,l),(b,i,k),(b,j,k),col,t,(d,h),ao)
 q((a,j,k),(a,i,k),(a,i,l),(a,j,l),col,t,(d,h),ao)
def cyl(x,y,z,r,h,col,t=0,n=12,top=None):
 if top is None:top=r
 for i in range(n):
  a=tau*i/n;b=tau*(i+1)/n
  p=(x+top*cos(a),y+h/2,z+top*sin(a));s=(x+top*cos(b),y+h/2,z+top*sin(b))
  u=(x+r*cos(a),y-h/2,z+r*sin(a));v=(x+r*cos(b),y-h/2,z+r*sin(b))
  q(p,s,v,u,col,t,(tau*r/n,h));q(p,(x,y+h/2,z),s,s,col,t,(r,r));q(v,(x,y-h/2,z),u,u,col,t,(r,r))
def line(a,b,r,col=gold,t=3,n=6):
 a=V(a);b=V(b);v=b-a;l=np.linalg.norm(v)
 if l<1e-6:return
 v=v/l;u=np.cross(v,[0,0,1] if abs(v[2])<.92 else [1,0,0]);u=u*r/np.linalg.norm(u);w=np.cross(v,u)
 p=u
 for i in range(1,n+1):
  s=u*cos(tau*i/n)+w*sin(tau*i/n)
  q(a+p,a+s,b+s,b+p,col,t,(r*tau/n,l));p=s
def path(points,r,col=gold,t=3,n=5):
 for a,b in zip(points,points[1:]):line(a,b,r,col,t,n)
def circle(x,y,z,r,width,col=gold,t=3,flat=False,ratio=1,tilt=0,N=48):
 pts=[]
 for i in range(N+1):
  a=tau*i/N;u=r*cos(a);v=r*ratio*sin(a)
  X=u*cos(tilt)-v*sin(tilt);Y=u*sin(tilt)+v*cos(tilt)
  pts.append((x+X,y,z+Y) if flat else (x+X,y+Y,z))
 path(pts,width,col,t)
def star(x,y,z,r,col=gold,flat=False,t=3):
 def p(i):
  a=pi*i/8;d=r*(.41 if i%2 else 1)
  return (x+d*sin(a),y,z+d*cos(a)) if flat else (x+d*sin(a),y+d*cos(a),z)
 for i in range(16):q((x,y,z),p(i),p(i+1),p(i+1),col if i%2 else 'ffe19a',t)
def ornate(x,y,z,r,flat=False):
 circle(x,y,z,r,.017,gold,3,flat)
 for i in range(8):
  a=i*pi/4;d=r*.61
  circle(x+d*cos(a),y if flat else y+d*sin(a),z+d*sin(a) if flat else z,r*.38,.014,gold,3,flat,.42,a,18)
 star(x,y,z,r*.235,gold,flat)
def frame(x,y,z,w,h,r,colour=wood,t=0):
 for s in (-1,1):
  box(x+s*w/2,y,z,r,h+r,r,colour,t)
  box(x,y+s*h/2,z,w,r,r,colour,t)
def ivy(x,y,z,w,h,kind=8):
 q((x-w/2,y,z),(x-w/2,y-h,z),(x+w/2,y-h,z),(x+w/2,y,z),'ffffff',kind)
def pot(x,y,z,s):
 cyl(x,y+.18*s,z,.23*s,.36*s,'817353',2,12,.32*s)
 cyl(x,y+.34*s,z,.34*s,.08*s,gold,3)
 for i in range(3):ivy(x+(i-1)*.157*s,y+s*(1.22-.13*abs(i-1)),z+i*.042,.51*s,.91*s,9)
def book(x,y,z,w,d,h,c):
 box(x,y+h/2,z,w,h,d,paper,1)
 for j in [0,h]:box(x,y+j,z,w+.04,.028,d+.04,c,4)
 box(x-w/2,y+h/2,z,.043,h,d+.04,c,4)
 for i in (-1,1):
  box(x+i*w*.339,y+h*.5,z+d*.5+.011,.024,h+.015,.027,brass,3)
 for j in range(1,4):box(x,y+j*h*.24,z+d*.5+.004,w,.007,.006,'bd9261',1)
 for i in (-1,1):box(x+i*w*.34,y+h+.016,z,.022,.008,d,gold,3)
def openbook(x,y,z,w,d):
 for s in [-1,1]:
  box(x+s*w*.25,y+.025,z,w*.51,.063,d+.07,'742e20')
  for i in range(3):
   a=x+s*.012;b=x+s*w*(.508-.016*i);h=y+.064+i*.014
   q((a,h,z-d/2),(a,h,z+d/2),(b,h+.047,z+d/2),(b,h+.047,z-d/2),paper,1,(w,d))
   box(b,h+.03,z,.014,.042,d,'e4ad5d',1)
  for i in range(8):
   k=z+d*(i-3.5)*.101
   line((x+s*.059,y+.108,k),(x+s*w*R.uniform(.28,.429),y+.135,k),.008,'886345',1,4)
 box(x,y+.084,z+d*.32,.032,.009,d*.63,'a12d1d',4)
def school_volume(x,y,z,w,d,style):
 # Preserve the old book's random stream for the rest of the room.
 for _ in range(16):R.random()
 half=.47*w
 # Fold, shoulder, crown, fore-edge. The writing span is also used by copy_quills.gd.
 shape=[(0.,.061),(.045,.092),(.112,.12),(.19,.133),(.44,.125),(.72,.107),(1.,.092)]
 def height(u):
  return float(np.interp(u,*zip(*shape)))
 eased(x,y+.015,z,w,.038,d+.051,'703124',.008,.024)
 box(x,y+.043,z,.042,.029,d+.033,'532a21',4)
 for side in [-1,1]:
  def point(u,v,h):return (x+side*u*half,y+h,z+v*d)
  def surface(a,b,c,e,tone,ao=1.):
   if side<0:a,b,c,e=e,c,b,a
   q(a,b,c,e,tone,1,ao=ao)
  for (a,h),(b,k) in zip(shape,shape[1:]):
   tone='b49a73' if b<.05 else ('d9c59e' if b<.12 else 'ecd9b1')
   if style=='copy' and a>=.19:
    # Inlay the active stroke flush with the page. Pen and ink share these edge vertices.
    def bands(u):
     v=.074+.009*(u-.19)
     r=.006*(1.-.38*(u-.19)/.66)
     return [point(u,t,height(u)) for t in (-.5,v-r,v+r,.5)]
    left=bands(a)
    for end in ([.85,b] if a<.85<b else [b]):
     right=bands(end)
     for row in range(3):
      surface(left[row],left[row+1],right[row+1],right[row],'465963' if row==1 and end<=.85 else tone)
     left=right
   else:
    surface(point(a,-.5,h),point(a,.5,h),point(b,.5,k),point(b,-.5,k),tone)
   # Solid signatures with an inset shadow beneath the top leaf.
   for edge in [-.5,.5]:
    for low,high,col in [(0.,.73,'bf9c69'),(.73,.81,'99734b'),(.81,1.,'d7bb89')]:
     def cut(u,v,t):return point(u,edge,.034+(v-.034)*t)
     pts=[cut(a,h,high),cut(a,h,low),cut(b,k,low),cut(b,k,high)]
     if edge<0:pts.reverse()
     surface(*pts,col)
  for lo,hi,col in [(.034,.076,'bf9c69'),(.076,.081,'99734b'),(.081,.092,'d7bb89')]:
   surface(point(1.,.5,hi),point(1.,.5,lo),point(1.,-.5,lo),point(1.,-.5,hi),col)
  def mark(u,v):return point(u,v,height(u)+.0018)
  def note(a,b,v,thick=.007,c='71503c'):
   cuts=[a]+[u for u,_ in shape if a<u<b]+[b]
   for l,r in zip(cuts,cuts[1:]):
    def edge(u,t):return mark(u,v+.009*(u-a)+t*thick*(1.-.38*(u-a)/(b-a)))
    surface(edge(l,-1),edge(l,1),edge(r,1),edge(r,-1),c)
  def stroke(pts,col='405d61',width=.006):
   closed=math.dist(pts[0],pts[-1])<1e-6
   if closed:pts=pts[:-1]
   scale=V([half,d])
   offsets=window_miters(V(pts)*scale,closed)*width/scale
   pairs=[(mark(u-du,v-dv),mark(u+du,v+dv)) for (u,v),(du,dv) in zip(pts,offsets)]
   if closed:pairs.append(pairs[0])
   for (a,b),(c,e) in zip(pairs,pairs[1:]):surface(a,b,e,c,col)
  diagram=(style=='lesson' and side==1) or (style=='reader' and side==-1)
  if diagram:
   # A forked current and two survey marks, related to the chalkboard diagram.
   note(.19,.62,-.363,.012,'8b4931')
   for j in range(2):
    stroke([(.18+i*.0235,-.064+.103*sin(i*.195)+j*.069) for i in range(31)])
   if style=='lesson':
    stroke([(.414,.031),(.458,-.018),(.51,-.107),(.574,-.198),(.62,-.228),(.67,-.235),(.72,-.23),(.77,-.211)])
   else:
    stroke([(.414,.1),(.509,.147),(.62,.176),(.71,.15),(.798,.085)])
   for u,v in [(.414,.031),(.778,-.16)]:
    stroke([(u+.045*cos(tau*i/10),v+.035*sin(tau*i/10)) for i in range(11)],'8e5233',.005)
   note(.19,.52,.278);note(.57,.81,.28);note(.19,.64,.353)
  else:
   rng=random.Random(840+side+{'lesson':31,'reader':18,'copy':0}[style])
   for j,v in enumerate([-.366,-.237,-.153,.072,.231,.314]):
    if j==4 and side<0:continue
    if j==3 and style=='copy':continue
    start=.164+rng.uniform(.0,.052);stop=rng.uniform(.59,.9)
    if j==0:
     note(start,.51+rng.uniform(-.08,.15),v,.012,'884930')
    else:
     split=rng.uniform(.34,.49)
     note(start,split,v);note(split+.049,stop,v+rng.uniform(-.007,.007))
   if style!='copy':note(.29,.76,-.069,.006,'526065')
 # A narrow cloth bookmark follows the valley and folds down the front edge.
 for v,h,b,k in [(.216,.077,.501,.077),(.501,.077,.541,.034),(.541,.034,.59,.007)]:
  q((x-.012,y+h,z+d*v),(x-.012,y+k,z+d*b),(x+.012,y+k,z+d*b),(x+.012,y+h,z+d*v),'943829',4)

def school_inkwell():
 # Desk surface is 4 mm below the manuscript origin.
 x=1.078;z=.127
 cyl(x,.001,z,.153,.01,'4f3226',1,12)
 cyl(x,.087,z,.136,.162,'182d42',4,12,.105)
 cyl(x,.034,z,.135,.016,'ad8241',3,12)
 # Hollow brass rim with the ink just below its inner edge.
 def rim(i,r,h):return (x+r*cos(tau*i/12),h,z+r*sin(tau*i/12))
 for i in range(12):
  for r,h,t,k,c in [(.109,.166,.109,.189,'ba8944'),(.109,.189,.078,.189,'cda15d'),(.078,.189,.078,.172,'65421f')]:
   q(rim(i,t,k),rim(i,r,h),rim(i+1,r,h),rim(i+1,t,k),c,3)
  q(rim(i,.078,.172),(x,.172,z),rim(i+1,.078,.172),rim(i+1,.078,.172),'142434',4)

def plankfloor():
 node('Floor_Oak')
 box(0,-.174,0,15.6,.21,10.2,'301c16')
 for i in range(25):
  z=-4.8+i*.4;x=-7.64
  while x<7.63:
   w=min(7.64-x,R.uniform(2.3,4.6))
   box(x+w/2,-.049,z,w-.008,.098,.394,R.choice(['a56238','ae683e','995532','a86136','a05b35']))
   if w>.22:
    for s in [-1,1]:cyl(x+.082,.001,z+s*.118,.014,.005,dark,3,6)
   x+=w
 node('Entry_Apron',0,0,5.01)
 box(0,-.15,2.5,18,.26,5,'5c3726')
 for i in range(13):box(0,-.06,.2+i*.4,17.9,.10,.392,'73442b')
 node('Threshold',0,0,4.81)
 box(0,.008,0,1.88,.035,.38,dark)
 for z in [-.16,.16]:box(0,.031,z,1.89,.014,.025,gold,3)
 for s in [-1,1]:line((0,.045,.105),(s*.27,.045,-.067),.024,'ffcf68',6)
def shell(school=False):
 plankfloor()
 node('Rear_Wall',0,0,-5.12)
 box(0,2.813,0,15.6,5.626,.24,'e0b486',1)
 box(0,.53,.139,15.4,1.06,.114,'a19383',2)
 for y in [.09,1.08,5.49,6.23]:
  if school and y==6.23:continue # The gable already has its own tie beam.
  if school and y==5.49:
   for s in [-1,1]:box(s*4.377,y,.205,6.284,.135,.21,dark)
  else:box(0,y,.205,15.6 if y<5.6 else 11.53,.135,.21,dark)
 for x in [-7.35,-5.83,-2.53,2.53,5.83,7.35]:
  high=(7.965-.348*abs(x) if abs(x)<5 else 5.49) if school else 8.09-.34*abs(x)
  box(x,(high+1.08)/2,.19,.232,high-1.08,.24,dark)
  box(x-.06,(high+1.08)/2,.315,.024,high-1.08,.015,trim)
  for y in [1.25,5.481]:box(x,y,.22,.31,.18,.31,wood)
 if school:
  # Build both braces in rear-wall coordinates before switching to a side-wall pivot.
  for side in [-1,1]:
   line((side*2.53,6.25,.298),(side*1.238,7.514,.439),.129,dark,0,4)
 bays=[-4.68,-2.68,-1.03,1.349,2.68,4.84]
 for s in [-1,1]:
  for x,y,u,v in [] if school else [(2.49,2.96,3.59,4.14),(2.47,5.85,1.24,6.92),(5.83,3.65,7.39,5.32),(5.81,5.76,4.66,6.50),(2.47,4.55,1.1,3.23)]:
   line((s*x,y,.191),(s*u,v,.191),.128,dark,0,4)
  node('SideWall_'+str(s),s*7.7,0,0)
  box(0,2.815,0,.22,5.63,10.3,'d8ae84',1)
  box(-s*.121,.62,0,.15,1.23,10.3,'918875',2)
  for y in [.12,1.22,4.79,5.28]:box(-s*.2,y,0,.26,.18,10.38,dark)
  if school:
   box(-s*.266,5.454,0,.486,.414,10.356,dark)
   box(-s*.254,4.992,0,.295,.318,10.364,dark)
   box(-s*.014,5.614,0,.332,.112,10.356,dark)
   box(-s*.098,2.79,5.128,.405,5.58,.15,dark)
  for z in bays if school else [-4.74,-2.68,.0,2.68,4.86]:
   box(-s*.22,2.7,z,.32,5.4,.32,dark)
   for y in [.28,1.15,4.63]:box(-s*.22,y,z,.43,.24,.44,wood)
  node('Truss_'+str(s))
  if school:
   # Continuous purlin under the eaves. Each knee bears on it and its own upright.
   box(s*5.714,6.131,0,.292,.339,10.215,dark)
   for z in bays:
    line((s*7.45,3.792,z),(s*5.715,6.133,z),.173,dark,0,4)
    box(s*7.325,3.944,z,.369,.216,.384,wood)
  for z in [] if school else [-4.58,-2.65,-.05,2.68,4.81]:
   line((s*7.42,3.698,z),(s*5.834,5.88,z),.194,dark,0,4)
   line((s*7.42,3.56,z+.057),(s*5.834,5.742,z+.057),.052,wood,0,4)
   box(s*7.217,4.137,z,.492,.189,.494,trim)
  box(s*7.235,5.079,0,.354,.311,10.214,dark)
  box(s*7.382,5.409,0,.756,.428,10.32,dark)
  node('Ceiling_Return_'+str(s))
  for k in range(5):
   x=5.62+.46*k
   q((s*x,8.22-.34*x,-5.22),(s*x,8.22-.34*x,5.07),(s*(x+.46),8.22-.34*(x+.46),5.07),(s*(x+.46),8.22-.34*(x+.46),-5.22),dark)
  if not school:box(s*5.68,6.277,0,.186,.17,10.164,dark)
  node('Roof_Slope_'+str(s))
  for k in range(22):
   x=k*.36
   q((s*x,8.445-.34*x,-5.35),(s*x,8.445-.34*x,5.3),(s*(x+.358),8.445-.34*(x+.358),5.3),(s*(x+.358),8.445-.34*(x+.358),-5.35),'633921',0,(10.65,.36))
  for z in bays if school else [-4.69,-2.6,.1,2.76,4.9]:
   line((s*7.66,5.4,z),(0,8.02,z),.234,dark,0,4)
   if school:continue
   line((s*7.48,3.88,z),(s*5.68,5.97,z),.205,wood,0,4)
   line((s*7.48,3.81,z+.126),(s*5.68,5.9,z+.126),.036,trim,0)
   box(s*7.19,4.55,z,.655,.26,.46,wood)
   box(s*7.19,4.68,z,.69,.048,.49,brass,3)
 node('Rear_Gable',0,0,-5.064)
 q((-7.87,5.577,.01),(7.87,5.577,.01),(0,8.298,.01),(0,8.298,.01),'d8ae84',1)
 for s in [-1,1]:
  line((s*7.57,5.305,.513),(0,7.936,.513),.207,dark,0,4)
  line((s*7.57,5.165,.588),(0,7.796,.588),.049,trim,0,4)
  for k in range(13):
   x=k*.61
   q((s*x,8.278-.34*x,-.012),(s*x,8.278-.34*x,1.194),(s*(x+.61),8.278-.34*(x+.61),1.194),(s*(x+.61),8.278-.34*(x+.61),-.012),'573729')
 if school:box(0,7.978,.496,.248,.368,.402,dark)
 box(0,6.275,.261,11.434 if school else 11.212,.216,.208,dark)
 box(0,6.166,.306,11.212,.053,.229,trim)
 node('Roof_Ridge')
 box(0,8.401,0,.32,.216,10.813,dark)
 for s in [-1,1]:
  line((s*7.931,5.688,5.262),(0,8.412,5.262),.142,wood,0,4)
  box(s*7.91,5.644,0,.181,.21,10.77,wood)

def window_miters(points,closed):
 # Intersection of adjacent offset lines, shared by both spans at each joint.
 edges=np.diff(np.vstack((points,points[0])) if closed else points,axis=0)
 tangents=edges/np.linalg.norm(edges,axis=1)[:,None]
 normals=np.column_stack((-tangents[:,1],tangents[:,0]))
 a=np.roll(normals,1,axis=0) if closed else np.vstack((normals[0],normals))
 b=normals if closed else np.vstack((normals,normals[-1]))
 return (a+b)/(1+(a*b).sum(axis=1)[:,None])

def window_sweep(points,z,r,col,t,n=5,closed=True,offset=0):
 points=V(points)
 miters=window_miters(points,closed)
 rings=[]
 for point,m in zip(points,miters):
  rings.append([(*point_xy,z+r*sin(tau*k/n)) for k in range(n)
                for point_xy in [point+(offset+r*cos(tau*k/n))*m]])
 distance=0.
 for i in range(len(points) if closed else len(points)-1):
  j=(i+1)%len(points)
  end=distance+math.dist(points[i],points[j])
  for k in range(n):
   l=(k+1)%n
   q(rings[i][k],rings[i][l],rings[j][l],rings[j][k],col,t,((distance,end),tau*r*k/n))
  distance=end

def fit_depth(depth_at):
 # Only reshape the current module's joinery. Its pivot and floorplan stay fixed.
 for i,(pts,c,t,u,v,ao) in enumerate(buf):
  buf[i]=([(x,y,depth_at(y,z)) for x,y,z in pts],c,t,u,v,ao)

def lancet(name,x,z,rot=0):
 node(name,x,1.27,z,None,rot)
 # One apex and one springing point per jamb. All mouldings follow the same arch.
 outline=V([(-.927,0)]+[(s*.927*(1-(i/14)**2),2.36+1.21*i/14)
            for s,indices in [(-1,range(15)),(1,range(13,-1,-1))] for i in indices]+[(.927,0)])
 for offset,depth,th,c,t in [(0.,.0,.132,dark,0),(-.065,.082,.046,trim,0),(-.131,.093,.026,gold,3)]:
  window_sweep(outline,depth,th,c,t,8,False,offset)
 glass=outline-.087*window_miters(outline,False)
 rows=[(.84,2.36*j/14) for j in range(14)]+[(-a,b) for a,b in glass[1:16]]
 for (r,y0),(s,y1) in zip(rows,rows[1:]):
  a=(-r,y0,.02);b=(-s,y1,.02);c=(s,y1,.02);d=(r,y0,.02)
  if abs(s)<1e-8:q(a,b,d,d,'43c3d4',5)
  else:q(a,b,c,d,'43c3d4',5)
 # Clip each lead to the glazing polygon, with the ends seated inside the rebate.
 for sign in [-1,1]:
  for j in range(-2,8):
   hits=[]
   for a,b in zip(glass,np.roll(glass,-1,axis=0)):
    u,v=[p[1]-sign*1.28*p[0]-.64*j for p in (a,b)]
    if u*v<=0 and abs(u-v)>1e-9:hits.append(a+(b-a)*u/(u-v))
   if len(hits)>=2:line((*hits[0],.073),(*hits[-1],.073),.021,'805233',3)
 # Carry the pots on the sill itself. The side windows retain their shallow reveal.
 front=.337 if rot==0 else .285
 top=.13 if rot==0 else .112
 rear=-.064 if rot==0 else -.35
 box(0,-.006,(front-.025+rear)/2,2.11,.144,front-.025-rear,wood)
 box(0,(.066+top)/2,(front+rear-.015)/2,2.17,top-.066,front-rear+.015,trim)
 if rot==0:
  # Seat the rear glazing just inside the plaster reveal, clear of the walkway.
  fit_depth(lambda y,z:z-.31)

def rose():
 node('Rose_Window',0,4.55,-4.74)
 for i in range(96):
  a=tau*i/96;b=tau*(i+1)/96
  q((0,0,0),(1.444*sin(a),1.444*cos(a),0),(1.444*sin(b),1.444*cos(b),0),(0,0,0),'24c3c6',5)
 for r,w,c,t in [(1.532,.105,dark,0),(1.456,.045,brass,3),(1.41,.033,'ffda72',6),(1.31,.047,blue,4),(1.283,.021,gold,6),(.444,.041,gold,6)]:
  window_sweep([(r*cos(tau*k/80),r*sin(tau*k/80)) for k in range(80)],.058,w,c,t)
 for i in range(8):
  a=tau*i/8
  pts=[]
  for j in range(33):
   b=tau*j/32;u=.844+.436*cos(b);v=.269*sin(b)
   pts.append((cos(a)*u-sin(a)*v,sin(a)*u+cos(a)*v,.086))
  loop=[(x,y) for x,y,z in pts[:-1]]
  window_sweep(loop,.086,.049,'155154',4)
  window_sweep(loop,.126,.022,'ffdc85',6)
  line((1.29*cos(a),1.29*sin(a),.091),(1.44*cos(a),1.44*sin(a),.091),.025,gold)
 star(0,0,.14,.386,'ffe27b',False,6)
def board():
 node('Blackboard',0,1.967,-4.665)
 box(0,0,0,4.05,1.967,.151,'263331',1)
 # Stiles meet the rails end-on. The tray is the lower rail.
 for s in [-1,1]:
  box(2.0395*s,.076,.09,.176,1.965,.176,wood)
  box(1.958*s,.008,.171,.029,1.858,.029,trim)
  box(1.46*s,-1.461,0,.19,1.012,.25,dark)
  box(1.46*s,-1.111,.013,.232,.115,.277,wood)
  for e in [-1,1]:
   h=.982 if e>0 else -.995
   z=.193 if e>0 else .353
   box(2.026*s,h,z,.217,.205 if e>0 else .123,.064,brass,3)
   star(2.026*s,h,z+.034,.075 if e>0 else .051)
 box(0,.9945,.09,3.903,.176,.176,wood)
 box(0,.926,.171,3.887,.029,.029,trim)
 box(0,-.995,.169,4.344,.13,.424,wood)
 # Five flat sides and a resting facet; the bottom coincides with the tray.
 for j,(cx,cz,length,angle) in enumerate([(-1.735,.294,.159,-.113),(-1.54,.282,.128,.178),(-1.363,.298,.097,-.072)]):
  def stick(end,i):
   a=tau*(i+.5)/6
   u=end*length*.5;v=.021*sin(a)
   return (cx+u*cos(angle)-v*sin(angle),-.909+.021*cos(a)/cos(pi/6),cz+v*cos(angle)+u*sin(angle))
  for i in range(6):
   c=['e7dbc1','99c5c0','d7b476'][j]
   q(stick(-1,i),stick(-1,i+1),stick(1,i+1),stick(1,i),c,1)
  for e in [-1,1]:
   for i in [1,3]:q(stick(e,0),stick(e,i),stick(e,i+1),stick(e,i+2),c,1)
 # Flat chalk ribbons follow the slate. A little pressure variation keeps the curves legible.
 rng=random.Random(416)
 def chalk(pts,width,tone,layer=0):
  pts=V(pts);normals=window_miters(pts,False);pairs=[]
  for i,(pt,n) in enumerate(zip(pts,normals)):
   t=i/(len(pts)-1)
   w=width*(.81+.14*sin(13*t+.6)+rng.uniform(-.085,.088))*(.66 if i in (0,len(pts)-1) else 1.)
   pt=pt+n*rng.uniform(-.0026,.0026)
   pairs.append([(*(pt+n*w*k),.0765+layer*.0007) for k in [-1,1]])
  for (a,b),(c,d) in zip(pairs,pairs[1:]):q(a,c,d,b,tone,1,ao=rng.uniform(.88,1.))
 def current(t):
  return (-1.54+2.10*t,.19+.211*sin(6.04*t-1.37)+.052*t)
 for i in [0,1]:
  pts=[(x,y-i*(.174+.017*cos(t*9.))) for t in np.linspace(0.,1.,51) for x,y in [current(t)]]
  chalk(pts,.019 if not i else .015,'d6d2b7' if not i else 'a6caca')
  x,y=pts[-1]
  chalk([(x-.121,y+.098),(x+.014,y),(x-.152,y-.048)],.016,'ddd1a5',1)
 # The tributary forks above the teacher, leaving the lower centre clear.
 def curve(a,b,c,d):
  return [tuple((1-t)**3*V(a)+3*(1-t)**2*t*V(b)+3*(1-t)*t*t*V(c)+t**3*V(d)) for t in np.linspace(0,1,27)]
 chalk(curve(current(.304),(-.664,.663),(-.47,.782),(.018,.63)),.016,'a6caca',1)
 for k,t in enumerate([.304,.826]):
  x,y=current(t)
  chalk([(x+.083*cos(a),y+.084*sin(a)) for a in np.linspace(.28,tau+.24,20)],.016,'e4b973',2)
 chalk(curve((-1.423,-.429),(-1.11,-.61),(-.825,-.19),(-1.154,-.244)),.013,'b8bea9')
 chalk(curve((-1.154,-.244),(-1.317,-.251),(-1.268,-.414),(-1.148,-.358)),.012,'b8bea9',1)

def banner(x):
 node('Pennant_'+('L' if x<0 else 'R'),x,4.373,-4.53)
 box(0,0,0,.856,2.48,.054,'162f5c',4)
 q((-.428,-1.23,0),(.0,-1.61,0),(.428,-1.23,0),(.428,-1.23,0),'193764',4)
 for s in [-1,1]:
  box(s*.383,0,.036,.019,2.48,.014,gold,3)
  line((s*.403,-1.211,.043),(0,-1.56,.043),.019,gold)
 for y in [-1.172,1.209]:box(0,y,.05,.87,.072,.037,gold,3)
 line((-.579,1.28,0),(.579,1.28,0),.051,brass)
 ornate(0,-.04,.055,.34)
def eased(x,y,z,w,h,d,c,r=.023,corner=.046):
 # Eight-sided perimeter, one bevel per edge. The top datum stays y+h/2.
 def rim(v,inset):
  a=w*.5-inset;b=d*.5-inset;k=min(corner-.5*inset,a*.66,b*.66)
  return [(x+u,v,z+t) for u,t in [(-a+k,b),(a-k,b),(a,b-k),(a,-b+k),(a-k,-b),(-a+k,-b),(-a,-b+k),(-a,b-k)]]
 lo=y-.5*h;hi=y+.5*h
 rings=[rim(lo,r*.63),rim(lo+r*.63,0),rim(hi-r,0),rim(hi,r)]
 for lower,upper in zip(rings,rings[1:]):
  for j in range(8):
   k=(j+1)%8
   q(upper[j],lower[j],lower[k],upper[k],c)
 for ring in [rings[-1],rings[0][::-1]]:
  for j in [1,3,5]:q(ring[0],ring[j],ring[j+1],ring[j+2],c)
def joinery_leg(x,z):
 def ring(y,a):
  k=.016
  return [(x+u,y,z+v) for u,v in [(-a+k,a),(a-k,a),(a,a-k),(a,-a+k),(a-k,-a),(-a+k,-a),(-a,-a+k),(-a,a-k)]]
 foot=ring(.008,.083)
 for y,r in [(.104,.083),(.133,.067),(.555,.078),(.598,.098),(.901,.098)]:
  shoulder=ring(y,r)
  for j in range(8):
   k=(j+1)%8;q(shoulder[j],foot[j],foot[k],shoulder[k],dark)
  foot=shoulder
def writing_table():
 for side in [-1,1]:
  for f in [-1,1]:joinery_leg(side*1.312,f*.371)
  box(side*1.312,.268,0,.098,.098,.688,wood)
  box(side*1.312,.738,0,.137,.283,.677,wood)
  # The apron is recessed behind the stiles, with end-grain tenons at the shoulders.
  box(0,.762,side*.381,2.461,.246,.111,wood)
  for end in [-1,1]:
   box(end*1.312,.749,side*.47,.084,.089,.021,wood)
   box(end*1.409,.761,side*.371,.026,.099,.074,wood)
 box(0,.268,0,2.663,.088,.086,dark)
 box(0,.903,0,2.959,.083,.973,dark)
 eased(0,.976,0,3.095,.108,1.103,'ac6a3e',.022,.054)
def cabinet_door(x,hand):
 # The panel is set back into a single mortised frame, not a second frame on a box.
 def rect(w,h,z):return [(x-w,.479+h,z),(x-w,.479-h,z),(x+w,.479-h,z),(x+w,.479+h,z)]
 rings=[rect(.546,.361,.289),rect(.546,.361,.362),rect(.524,.339,.387),
        rect(.433,.253,.387),rect(.407,.227,.356),rect(.399,.219,.327),rect(.359,.179,.35)]
 for idx,(outer,inner) in enumerate(zip(rings,rings[1:])):
  for j in range(4):
   k=(j+1)%4
   q(outer[j],outer[k],inner[k],inner[j],dark if idx in [0,4] else wood,0,ao=.79 if idx==4 else 1.)
 q(*rings[-1],wood,0,ao=.91)
 # Small turned pull, socket and stem. Axis is perpendicular to the door.
 u=x-hand*.479
 def band(z,r):return [(u+r*cos(j*pi/4),.486+r*sin(j*pi/4),z) for j in range(8)]
 prev=band(.382,.061)
 for z,r,c in [(.402,.062,'765234'),(.417,.027,'976c40'),(.453,.026,'895930'),(.473,.054,'b8874b'),(.501,.043,'bd935c')]:
  nxt=band(z,r)
  for j in range(8):
   k=(j+1)%8;q(prev[j],prev[k],nxt[k],nxt[j],c,3)
  prev=nxt
 for j in [1,3,5]:q(prev[0],prev[j],prev[j+1],prev[j+2],'af7b44',3)
def foyer_cabinet():
 box(0,.484,-.031,2.347,.812,.603,dark)
 eased(0,.986,0,2.59,.133,.789,'aa673a',.029,.073)
 eased(0,.093,0,2.421,.136,.682,dark,.02,.05)
 for s in [-1,1]:
  box(s*1.171,.46,0,.121,.906,.691,dark)
  cabinet_door(s*.561,s)
 box(0,.887,.01,2.391,.092,.682,dark)


def desk(x,z,i):
 node('Desk_'+str(i),x,0,z,(3.02,1.065))
 writing_table()
 node('Manuscript_'+str(i),x,1.034,z)
 if i==3:school_volume(0,0,.069,1.101,.665,'copy')
 else:openbook(.0,0,.069,1.101,.665)
 book(-1.014,.026,-.013,.508,.63,.088,['713731','35575c','872e26','215571'][i])
 if i<2:book(-1.033,.151,0,.49,.584,.075,'455c46')
 if i==3:school_inkwell()
 if i!=3:
  line((1.078,.18,.127),(1.37,.78,.106),.015,paper,1)
  for s in [-1,1]:
   for j in range(12):
    a=j/12;b=(j+1)/12
    def pt(k,w):return (1.132+k*.24+w*.11*sin(pi*k),.294+.473*k-w*.057*sin(pi*k),.117)
    q(pt(a,0),pt(a,s*.88),pt(b,s),pt(b,0),'fff4ce' if s<0 else 'ddae64',1)
 for k in [-1,1]:
  node('Stool_'+str(i)+'_'+str(k),x+.674*k,0,z+.92,(.643,.643))
  stool(i,k)

stool_angles={}
def stool(i,k):
 # Rotate the joinery only. Floorplan and seat centres remain axis-aligned.
 yaw=math.radians([(-3,0),(2,-5),(0,4),(-4,2)][i][int(k>0)])
 stool_angles[f"Stool_{i}_{k}"]=yaw
 def turn(x,y,z):return (x*cos(yaw)-z*sin(yaw),y,z*cos(yaw)+x*sin(yaw))
 # Octagonal feet stand flat; shoulders tenon into the underside of the rail.
 for sx in (-1,1):
  for sz in (-1,1):
   def leg_ring(y,span,r):
    a=.72*r
    return [turn(sx*span+u,y,sz*span+v) for u,v in [(-a,r),(a,r),(r,a),(r,-a),(a,-r),(-a,-r),(-r,-a),(-r,a)]]
   foot=leg_ring(0.,.208,.051)
   for h,span,r in [(.357,.162,.044),(.396,.158,.057),(.477,.15,.057)]:
    upper=leg_ring(h,span,r)
    for j in range(8):
     n=(j+1)%8
     q(upper[j],foot[j],foot[n],upper[n],wood,0)
    foot=upper
 for side in [-1,1]:
  for axis in [0,1]:
   a,b=[turn(t,.203,side*.181) if axis else turn(side*.181,.203,t) for t in (-.18,.18)]
   line(a,b,.024,wood,0,6)
 # Continuous turned seat rail and a single narrow welt.
 def ring(r,y):
  return [turn(r*cos(j*tau/24),y,r*sin(j*tau/24)) for j in range(24)]
 bottom=ring(.293,.451)
 for j in range(24):
  q(bottom[j],bottom[(j+1)%24],(0,.451,0),(0,.451,0),dark)
 for radius,y,col,t in [(.32,.464,dark,0),(.32,.531,wood,0),(.31,.547,wood,0),
                        (.319,.585,'213954',4),(.32,.597,'b59251',3),
                        (.316,.605,'315686',4),(.305,.647,'365c86',4),(.277,.679,'385f88',4),
                        (.219,.697,'385f88',4),(.125,.708,'385f88',4)]:
  upper=ring(radius,y)
  for j in range(24):
   n=(j+1)%24
   if t==0:
    q(upper[n],bottom[n],bottom[j],upper[j],col,t,(((j+1)*tau*.32/24,j*tau*.32/24),-y))
   else:q(upper[j],upper[n],bottom[n],bottom[j],col,t)
  bottom=upper
 for j in range(24):
  q(bottom[(j+1)%24],bottom[j],(0,.711,0),(0,.711,0),'385f88',4)

def carpet():
 node('Carpet',0,.012,1.077)
 # The weave is flush with the top face; no extra geometry through the boot shadows.
 box(0,-.0005,0,3.22,.023,5.77,'143961',4)
 pts,c,_,u,v,ao=buf[2]
 buf[2]=(pts,c,15,u,v,ao)
 rng=random.Random(324)
 for side in [-1,1]:
  # Keep the existing variation stream for the rest of the room.
  for i in range(73):
   length=R.uniform(.13,.178)
   x=(i-36)*.043+rng.uniform(-.004,.004)
   sweep=.011*sin(i*.69)+rng.uniform(-.008,.008)
   end=2.949+.5*length
   def tuft(x0,z,h,w):
    return [(x0+j*w,h-.012,side*z) for j in [-1,1]]
   def strip(a,b,tone):
    pts=[a[0],b[0],b[1],a[1]]
    if side<0:pts.reverse()
    q(*pts,tone,4)
   root=tuft(x,2.882,.016,.018)
   knot=tuft(x+sweep*.25,2.924,.009,.014)
   strip(root,knot,'143961')
   for j in [-1,1]:
    tip=tuft(x+sweep+j*.010,end-rng.uniform(0,.024),.002,rng.uniform(.005,.009))
    strip(tuft(x+sweep*.25+j*.007,2.924,.009,.007),tip,'143961')
    strip(tip,[(a,-.012,z) for a,y,z in tip],'143961')

def leaf_fold(root,delta,width,tone,twist=0.):
 # Fold a six-sided blade about its midrib. Each leaf shares its first vertex with the stem.
 a=V(root);v=V(delta);b=a+v
 edge=np.cross(v,[0.,0.,1.]);edge/=max(.0001,np.linalg.norm(edge))
 ridge=np.cross(edge,v);ridge/=max(.0001,np.linalg.norm(ridge))
 side=width*(cos(twist)*edge+sin(twist)*ridge)
 c=a+v*.435+ridge*.031
 l=a+v*.267+side*.97;r=a+v*.267-side*.97
 m=a+v*.59+side*.789;n=a+v*.59-side*.789
 q(a,l,m,c,tone,14,ao=.93);q(c,m,b,b,tone,14,ao=.96)
 q(a,c,n,r,tone,14,ao=.82);q(c,b,n,n,tone,14,ao=.86)

def sprig(points,seed,size=1.):
 rng=random.Random(seed)
 path(points,.013*size,'4d6037',1,3)
 for j,p in enumerate(points):
  k=1.-j/len(points)
  sides=[-1,1] if j<2 or (j%4==2 and k>.37) else [(-1)**(j+seed)]
  for sign in sides:
   h=size*(.126+.139*k)*rng.uniform(.89,1.21)
   colour=rng.choice(['607c44','536e40','6d864c','779059','567449','87a05a'])
   leaf_fold(p,(sign*h*rng.uniform(.43,.98),-h*rng.uniform(.45,1.03),rng.uniform(.021,.117)),h*.349,colour,rng.uniform(-.65,.64))

def school_pot(x,y,z,r):
 cyl(x,y+r*.411,z,r*.69,r*.822,'936342',1,10,r*.951)
 cyl(x,y+r*.82,z,r,r*.151,'b38458',1,10)
 cyl(x,y+r*.906,z,r*.863,.012,'3b3023',1,10)
 return y+r*.917

def shelf_vine(name):
 idx=['LRear','RRear','L0','R0','L1','R1'].index(name)
 if idx in [2,5]:return
 x=[.625,-.674,0.,.78,-.727,0.][idx]
 # Keep the pot foot inside the new lip and trail the stems over it.
 base=.018 if idx<2 else -.081
 if idx>=2:x*=.84
 y=school_pot(x,3.585,base,.238)
 for i in range(5):
  a=i*2.4+idx
  leaf_fold((x,y,base),(.293*cos(a),.134+.073*sin(a*3.),.204*sin(a)),.093,'759157' if i%2 else '506f45',a*.19)
 for j in range(2):
  d=(-1 if j==0 else 1)
  pts=[(x,y,base),(x+.09*d,y+.059,base+.164),(x+.147*d,3.671,base+.268)]
  count=[6,5,4,3,5,3][idx] if j==0 else [3,2,3,5,2,3][idx]
  for k in range(count):
   u=x+d*(.16+.048*k)+.068*sin(k*1.32+idx)
   pts.append((u,3.548-k*.152,base+.287+.035*cos(k*.923+idx)))
  sprig(pts,313+idx*7+j,.877 if j==0 else .732)

def corner_climber(s):
 # Ascend from the same pot on the rear bookcase, then curl along the lintel.
 plant_x=s*6.29+(.625 if s<0 else -.674)
 x=plant_x-s*5.884
 pts=[(x,-1.985,.145),(x*.89,-1.733,.029),(x*.557,-1.446,-.156),(.011,-1.188,-.267),(-.064*s,-.89,-.249),(.057*s,-.622,-.274),(.011,-.396,-.213),(-.163*s,-.282,-.161),(-.394*s,-.249,-.158),(-.55*s,-.313,-.111)]
 if s==1:pts=pts[:-1]
 sprig(pts,171+int(s),1.01)
 fork=[pts[4],(-.214*s,-.803,-.19),(-.341*s,-.619,-.121),(-.503*s,-.596,-.063)]
 if s>0:fork.extend([(-.579,-.692,-.045),(-.632,-.847,-.026)])
 sprig(fork,319+int(s),.891)
 branch=[pts[6],(.214*s,-.303,-.172),(.431*s,-.279,-.138),(.601*s,-.366,-.063),(.701*s,-.531,.008),(.621*s,-.671,.051)]
 if s<0:branch.extend([(-.57,-.857,.073),(-.464,-1.057,.105)])
 sprig(branch,816+int(s),.976)
 for k in [3,5,7]:
  a=pts[k];d=1 if k==5 else -1
  leaf_fold(a,(d*.266,.171,.09),.111,'718b50',d*.527)

def sill_garden(s):
 x=.086*s;z=.141

 y=school_pot(x,-.007,z,.209)
 rng=random.Random(956+int(s))
 for j in range(10):
  a=j*2.4
  leaf_fold((x,y,z),(.276*cos(a),rng.uniform(.152,.357),.143*sin(a)),.063,rng.choice(['587448','718c58','516e4a']),a*.22)
 for j in range(5 if s<0 else 4):
  a=j*2.4+s*.63
  u=x+cos(a)*(.203 if j else .029);v=z+.119*sin(a)
  h=y+rng.uniform(.475,.683)+(.122 if not j else 0.)
  line((x,y,z),(u,h,v),.014,'607947',1,4)
  # Three folded petals per tier, tied to the inclined stem rather than a free-floating cone.
  for k in range(5):
   t=1.-(.21-k*.051)/(h-y);w=.072-.007*k
   root=(x+(u-x)*t,y+(h-y)*t,z+(v-z)*t)
   for l in range(3):
    ang=l*tau/3+k*1.27
    cu=cos(ang);sv=sin(ang)
    def petal(r,height,a):return (root[0]+w*(cu*r-sv*a),root[1]+w*height,root[2]+w*(sv*r+cu*a))
    c=['735486','81609b','9676b0','ac8ebf','c4a4cb'][k]
    q(root,petal(.55,.54,-.66),petal(1.,1.32,0.),petal(.55,.64,.66),c,14)
 for j in range(2):
  d=s*(1. if j==0 else -.46)
  pts=[(x,y,z),(x+.105*d,y+.051,.248),(x+.233*d,.128,.361),(x+.318*d,.021,.419)]
  for k in range((5 if s>0 else 4) if j==0 else 2):
   pts.append((x+d*(.36+.059*k)+.047*sin(k*1.32+s),-.128-.141*k,.431+.037*cos(k*.793)))
  sprig(pts,971+j*4+int(s),.679 if j==0 else .531)
 # Shallow wall planter: the roots sit in front of the leading, stems trail past the lip.
 fit_depth(lambda y,z:-.289+.45*(z-.141))
 for k in [-1,1]:line((x+k*.253,-.19,-.22),(x+k*.253,-.455,-.568),.039,dark,0,4)


def shelf(name,x,z,rot,academy=False):
 if academy:return school_shelf(name,x,z,rot)
 node('Bookcase_'+name,x,0,z,(.81,2.48) if rot else (2.48,.81),rot)
 box(0,1.744,-.329,2.469,3.491,.138,'38211b')
 for s in [-1,1]:
  box(1.198*s,1.73,0,.142,3.481,.793,dark)
  box(1.189*s,1.78,.399,.079,3.534,.109,trim)
  box(s*.548,.423,.287,1.078,.674,.093,wood)
  frame(s*.544,.437,.349,.876,.512,.048,dark)
  box(.135*s,.463,.409,.076,.064,.081,gold,3)
 for j,y in enumerate([.085,.829,1.466,2.11,2.742,3.414,3.53]):
  box(0,y,0,2.58 if j in [0,6] else 2.433,.11,.817,wood)
  box(0,y+.043,.417,2.546,.046,.049,trim)
  if j not in [1,2,3,4]:continue
  X=-1.106
  while X<.98:
   w=R.uniform(.097,.197);h=R.uniform(.348,.532);Z=R.uniform(.181,.272)
   c=R.choice(['772d22','2e5052','1a394f','935321','703832','524232','26405e','86662c'])
   box(X+w/2,y+.058+h/2,Z-.208,w-.009,h,.413,c,4)
   for u in [.077,h-.079]:box(X+w/2,y+.058+u,Z+.004,w*.88,.021,.017,'d19951',3)
   if R.random()<.6:box(X+w/2,y+.057+h*.637,Z+.009,w*.634,.071,.02,'d1a366',1)
   X+=w
 ivy(-.785,3.731,.493,1.23,1.67)
 ivy(.874,3.68,.469,.76,1.044)
 for i in range(3):book(.4,3.636+i*.144,.02,.663,.56,.112,['793623','204956','8c4823'][i])

def school_stack(x,y,z,count,width,depth):
 # Cover undersides sit exactly on the board or on the preceding cover.
 for i in range(count):
  w=width-.035*i
  h=.127+.008*i
  cx=x+.022*i
  c=['663532','354e63'][i]
  box(cx,y+h*.5,z,w-.018,h-.028,depth-.025,'c7ad83',1)
  for dy in [.007,h-.007]:box(cx,y+dy,z,w,.014,depth,c,4)
  box(cx-w*.5+.011,y+h*.5,z,.022,h-.028,depth,c,4)
  y+=h

def school_row(name,j,y,ceiling,half,front):
 # Reuse the seeded stock, without changing random choices elsewhere in the room.
 stock=[]
 x=-1.106
 while x<.98:
  w=R.uniform(.097,.197);h=R.uniform(.348,.532);z=R.uniform(.181,.272)
  c=R.choice(['772d22','2e5052','1a394f','935321','703832','524232','26405e','86662c'])
  stock.append((w,min(h,ceiling-y-.018),z,c,R.random()<.6))
  x+=w
 index=['LRear','RRear','L0','R0','L1','R1'].index(name)
 rng=random.Random(1577+index*17+j)
 slot=(j+[0,2,1,3,2,0][index])%4
 left=-half+.023
 right=half-.023
 lean=-1
 if slot==0:
  cx=[-.14,.035,.154,-.087,.071,-.186][index]
  school_stack(cx,y,front-.286,2,.433,.309)
  intervals=[(left,cx-.251),(cx+.267,right)]
 elif slot==2:
  lean=len(stock)//2
  intervals=[(left,right)]
 else:
  intervals=[(left,right-rng.uniform(.022,.144))]
 cur=0
 for lo,hi in intervals:
  x=lo
  while cur<len(stock):
   width,h,z,c,label=stock[cur]
   w=width*.86
   tilt=0.
   if cur==lean and x+w+.12+stock[cur+1][0]*.86<=hi:
    h=min(h,stock[cur+1][1]-.012)
    tilt=.216
   # Rotate the entire bound volume about its bottom outer corner. The upper corner
   # bears on the following upright volume, with the bottom edge clear of the shelf.
   span=w*cos(tilt)+h*sin(tilt)
   if x+span>hi:break
   depth=front-.103+(z-.226)*.57
   if cur==lean+1:depth=max(depth,front-.096)
   start=len(buf)
   box(w*.5,h*.5,depth-.154,w,h,.308,c,4)
   variant=rng.randrange(5)
   if variant in (0,2,4):
    box(w*.5,h-.062,depth+.002,w*.92,.012,.006,'a77c49',3)
   if variant in (0,3):
    box(w*.5,.049,depth+.002,w*.92,.014,.006,'9e7848',3)
   if label or variant==1:
    box(w*.5,h*rng.uniform(.51,.713),depth+.002,w*.65,rng.uniform(.043,.082),.006,'bca175' if variant!=1 else '946344',1)
   for n in range(start,len(buf)):
    pts,color,t,u,v,ao=buf[n]
    buf[n]=([(x+a*cos(tilt)+b*sin(tilt),y+(w-a)*sin(tilt)+b*cos(tilt),d) for a,b,d in pts],color,t,u,v,ao)
   x+=span+(0. if tilt else rng.uniform(.005,.014))
   cur+=1

def school_shelf(name,x,z,rot):
 node('Bookcase_'+name,x,0,z,(.81,2.48) if rot else (2.48,.81),rot)
 side=1 if x>0 else -1
 # Set the window jamb clear of the end panel, preserving the collision pivot.
 centre=.14*side if not rot else (-.136 if name.endswith('0') else .101)*side
 half=1.122 if not rot else (1.098 if name.endswith('0') else 1.136)
 front=.198 if not rot else .099
 back=-.478
 inside=half-.124
 depth=front-back
 box(0,1.788,back+.034,2*inside,3.355,.068,'38211b')
 box(0,.015,(front+back)/2,2*half-.049,.03,depth-.059,dark)
 for sign in [-1,1]:
  box(sign*(half-.062),1.80275,(front+back)/2,.124,3.3255,depth,dark)
  box(sign*(half-.056),1.80275,front+.012,.079,3.3255,.024,trim)
  cx=sign*inside*.5
  w=inside-.024
  box(cx,.457,front-.083,w,.624,.081,wood)
  for edge in [-1,1]:
   box(cx+edge*(w-.117)/2,.457,front-.022,.041,.538,.041,dark)
   box(cx,.457+edge*.2485,front-.022,w-.158,.041,.041,dark)
  knob=sign*.109
  line((knob,.461,front-.051),(knob,.461,front+.012),.022,brass,3,8)
  box(knob,.461,front+.016,.056,.051,.034,'b68a4e',3)
 levels=[.085,.829,1.466,2.11,2.742,3.424]
 for j,y in enumerate(levels):
  thick=.11 if j==0 else .083
  width=2*inside if j else 2*half+.018
  box(0,y,(front+back+.068)/2,width,thick,depth-.068,wood)
  box(0,y+.004,front+.009,width,.044,.018,trim)
  if j in [1,2,3,4]:school_row(name,j,y+thick/2,levels[j+1]-.0415,inside,front)
 # One mitred cap over the posts. Keep the top datum for the climbers.
 eased(0,3.52525,(front+back)/2,2*half+.066,.1195,depth+.066,wood,.014,.029)
 for i,(pts,c,t,u,v,ao) in enumerate(buf):
  buf[i]=([(a+centre,b,d) for a,b,d in pts],c,t,u,v,ao)
 shelf_vine(name)
 count={'LRear':0,'RRear':2,'L0':1,'R0':0,'L1':0,'R1':2}[name]
 school_stack(-.281 if name=='R1' else .377,3.585,(front+back)/2,count,.646,.457)

def lantern(name,x,y,z):
 node('Lantern_'+name,x,y,z)
 if name!='Reader':line((0,.535,0),(0,8.01-.34*abs(x)-y,0),.022,brass)
 for i in range(0 if name=='Reader' else 4):circle(0,.642+i*.157,0,.069,.013,brass,3,False,1.4,0,12)
 cyl(0,0,0,.251,.62,'ffcc60',7,8,.27)
 for h,r in [(-.367,.215),(-.303,.309),(.303,.306),(.393,.234),(.481,.104)]:
  cyl(0,h,0,r,.082,dark,3,8,r*.86)
  cyl(0,h+.022,0,r+.01,.026,gold,3,8)
 for i in range(8):
  a=tau*i/8
  line((.256*cos(a),-.311,.256*sin(a)),(.275*cos(a),.303,.275*sin(a)),.024,brass)
 cyl(0,-.463,0,.028,.183,gold,3,8,.134)
def school_lantern(name,x,y,z):
 # Keep the same pivot as the old pendant, including the reading lamp on the vanity.
 node('Lantern_'+name,x,y,z)
 reader=name=='Reader'
 if reader:
  base=1.0525-y
  cyl(0,base+.024,0,.243,.048,'392b25',3,12,.234)
  cyl(0,base+.062,0,.221,.031,'926337',3,12,.167)
  cyl(0,base+.101,0,.139,.063,'563623',3,10,.119)
 else:
  # The front socket follows the soffit pitch. The rear plate overlaps the adjacent purlin.
  front=name.endswith('Front')
  end=(8.22-.34*abs(x) if front else 5.9615)-y
  if front:
   mark=len(buf)
   box(0,end-.021,0,.284,.078,.253,dark)
   for i in range(mark,len(buf)):
    pts,c,t,u,v,ao=buf[i]
    buf[i]=([(a,b-.34*a*(1 if x>0 else -1),d) for a,b,d in pts],c,t,u,v,ao)
  else:box(.079*(1 if x>0 else -1),end-.028,0,.362,.089,.211,dark)
  cyl(0,end-.078,0,.075,.061,'87542b',3,8,.117)
  cyl(0,(end-.094+1.129)/2,0,.019,end-.094-1.129,'82532e',3,7)
  for i in range(4):
   pts=[]
   for j in range(13):
    a=j*pi/6;u=.053*cos(a);b=.611+i*.155+.096*sin(a)
    pts.append((u,b,0) if i%2==0 else (0,b,u))
   path(pts,.013,'aa7643',3,5)
  cyl(0,.529,0,.036,.069,'916139',3,8)
  cyl(0,-.461,0,.038,.168,'bf884e',3,8,.118)
 # Recess the amber panes inside a dark octagonal frame.
 cyl(0,0,0,.247,.594,'ffcc60',7,8,.266)
 for h,r,k,d,c in [(-.387,.157,.245,.074,'51321f'),(-.333,.251,.308,.052,'70432b'),(-.297,.309,.303,.028,'b68447'),(-.269,.275,.274,.035,'633b24'),(.276,.283,.288,.038,'593520'),(.312,.321,.315,.036,'b17d43'),(.362,.311,.235,.071,'613921'),(.415,.238,.231,.039,'976738'),(.466,.212,.092,.073,'513322')]:
  cyl(0,h,0,r,d,c,3,8,k)
 for i in range(8):
  a=tau*i/8
  line((.256*cos(a),-.292,.256*sin(a)),(.275*cos(a),.307,.275*sin(a)),.021,'84532e',3,6)

def lectern():
 node('Lectern',1.669,0,-3.559,(1.365,.914))
 eased(0,.101,0,1.28,.198,.866,dark,.036,.076)
 eased(0,.235,0,1.143,.087,.762,wood,.018,.056)
 eased(0,.746,0,1.031,.98,.626,wood,.017,.052)
 eased(0,1.232,0,1.21,.121,.789,dark,.024,.058)
 eased(0,1.358,0,1.39,.133,.924,'ac6a3d',.028,.068)
 for s in [-1,1]:
  eased(s*.451,.739,.326,.121,.971,.143,dark,.015,.027)
  box(s*.45,1.153,.327,.157,.094,.167,wood)
 box(0,.98,.484,.637,.9,.043,blue,4)
 ornate(0,.835,.519,.238)
 school_volume(0,1.429,0,1.064,.721,'lesson')
 # Set back the reading slope and the cloth above the existing foot.
 fit_depth(lambda y,z:.82*z-.089)
 node('Floating_Leaf',1.105,2.31,-4.30)
 # A folded autumn leaf with a curved midrib; the separate orbit passes in front and behind.
 def leaf_pt(t,side=0.,height=0.):
  w=.148*max(0.,sin(pi*t))**.76*(1.12-.24*t)
  v=w*side
  return (-.164+.35*t+.048*sin(pi*t)+v*.791,-.17+.431*t-v*.612,
          .035*sin(pi*t)-abs(v)*.35+height)
 for side in [-1,1]:
  for i in range(16):
   a=i/16;b=(i+1)/16
   def edge(t):return leaf_pt(t,side*(1. if round(t*16)%2 else .895))
   color=(['ac3919','cb4817','df671d','e7882c'] if side<0 else ['8c2b17','ad3616','c74a18','d75c19'])[i//4]
   if i==0:q(leaf_pt(a),edge(b),leaf_pt(b),leaf_pt(b),color,6)
   else:q(leaf_pt(a),edge(a),edge(b),leaf_pt(b),color,6)
  for t in [.19,.36,.53,.69]:
   path([leaf_pt(t,0,.004),leaf_pt(t+.084,.39*side,.005),leaf_pt(t+.151,.77*side,.005)],.0039,'ed9b44',6,4)
 path([(-.242,-.264,.002),(-.211,-.214,.003)]+[leaf_pt(i/16,0.,.005) for i in range(17)],.006,'efaa53',6,5)
 start=len(buf)
 window_sweep([(.325*cos(tau*k/48),.211*sin(tau*k/48)) for k in range(48)],0,.009,'cb924a',6)
 for i in range(start,len(buf)):
  pts,c,t,u,v,ao=buf[i]
  def orbit(x,y,z):
   h=y*.535-z*.845
   return (x*.957-h*.29,x*.29+h*.957,y*.845+z*.535)
  buf[i]=([orbit(*pt) for pt in pts],c,t,u,v,ao)
def globe():
 node('Armillary_Base',-5.067,0,-3.994,(1.18,1.17))
 for h,r,d,c in [(.091,.584,.178,dark),(.683,.469,1.054,wood),(1.236,.594,.112,trim),(1.311,.436,.115,brass),(1.523,.104,.377,gold)]:
  cyl(0,h,0,r,d,c,0 if h<1.31 else 3,10)
 node('Armillary_Rings',-5.067,2.328,-3.994)
 for r,b,a in [(.76,1,0),(.695,.404,1.32),(.84,.275,.337),(.718,.741,-.52)]:
  circle(0,0,0,r,.043,brass,3,False,b,a)
  circle(0,0,.021,r-.019,.016,'ffcf68',3,False,b,a)
 line((-.23,-.854,0),(.23,.854,0),.04,gold)
 cyl(0,0,0,.149,.238,gold,3)
 for j in range(24):
  a=tau*j/24;line((.71*cos(a),.71*sin(a),.069),(.778*cos(a),.778*sin(a),.069),.014,'ffde85',6)
def turn_papers(start,x,z,a):
 for i in range(start,len(buf)):
  pts,c,t,u,v,ao=buf[i]
  buf[i]=([(x+(X-x)*cos(a)-(Z-z)*sin(a),Y,z+(X-x)*sin(a)+(Z-z)*cos(a)) for X,Y,Z in pts],c,t,u,v,ao)

def folio(x,y,z,w,d,angle,colour):
 start=len(buf)
 box(x+.009,y+.002,z+.009,w+.032,.004,d+.025,'513223',1,.72)
 box(x,y+.012,z,w,.016,d,colour,1)
 turn_papers(start,x,z,angle)

def practice():
 folio(-.386,0,-.073,.89,.661,-.118,'c7ac79')
 start=len(buf)
 folio(-.251,.023,.016,.966,.729,0,'e9d1a1')
 for j,(z,end) in enumerate([(-.193,-.325),(-.068,-.177),(.014,-.233),(.165,-.286)]):
  for a,b in [(-.631,-.47),(-.423,end)]:
   q((a,.045,z),(a,.045,z+.011),(b,.045,z+.016),(b,.045,z+.008),'72513a',1)
 circle(.017,.047,.006,.123,.012,'596460',1,True,N=16)
 star(.018,.048,.008,.106,'686555',True,1)
 turn_papers(start,-.251,.016,.087)
 cyl(.806,.012,-.127,.157,.022,'4a2c22',1)
 cyl(.806,.119,-.127,.139,.202,'263648',4,10,.107)
 for h in [.046,.214]:cyl(.806,h,-.127,.122,.024,'b58644',3)
 line((.313,.039,.311),(.994,.039,.111),.017,'c49454',1)
 for k in [-1,1]:
  q((.545,.043,.239),(.855,.055,.149+k*.093),(1.119,.044,.064),(.545,.043,.239),'f6dab0' if k<0 else 'be9966',1)

def study_desks():
 # Rebuild just the three non-interactive groups after the seeded classroom is complete.
 for i in range(3):
  key='Manuscript_'+str(i)
  p=groups[key][0]
  node(key,*p)
  if i==2:practice()
  if i==0:
   box(-.969,.005,-.044,.793,.011,.707,'502d1f',1,.72)
   book(-.983,.026,-.053,.706,.647,.119,'3c5752')
   start=len(buf)
   book(-.939,.176,-.041,.622,.538,.091,'743e30')
   turn_papers(start,-.939,-.041,.109)
  if i==1:
   start=len(buf)
   box(.257,.006,.025,1.331,.013,.827,'512f21',1,.73)
   school_volume(.247,.017,.012,1.253,.714,'reader')
   turn_papers(start,.247,.012,-.071)
   line((-.602,.034,-.321),(-.741,.034,.193),.024,'826345',1)
   circle(-.748,.044,.248,.058,.012,brass,3,True,N=12)

def atlas():
 # A linen-backed celestial chart with turned ends, mounted on the existing cabinet.
 folio(.264,1.053,0,1.684,.651,-.042,'b89c6e')
 box(.286,1.084,.002,1.55,.023,.606,'354f59',4)
 for s in [-1,1]:
  line((.286+s*.775,1.117,-.339),(.286+s*.775,1.117,.339),.055,'dbc08c',1,10)
  for k in [-1,1]:
   line((.286+s*.775,1.117,k*.324),(.286+s*.775,1.117,k*.367),.039,brass,3)
  line((-.429,1.102,.267*s),(1.002,1.102,.267*s),.009,'caad72',1,4)
 for r in [.12,.225]:circle(.154,1.107,0,r,.009,'dec38c',1,True,N=24)
 star(.154,1.112,0,.107,'d6bc84',True,1)
 pts=[(.448,1.111,-.084),(.612,1.111,.091),(.792,1.111,.032),(.927,1.111,-.153)]
 path(pts,.009,'adbbab',1,4)
 for p in pts:star(*p,.052,'e0c58d',True,1)
 cyl(-.897,1.067,.025,.207,.024,'4d3020',1)
 cyl(-.897,1.124,.025,.181,.094,brass,3,16)
 cyl(-.897,1.175,.025,.146,.015,'344751',4,16)
 star(-.897,1.186,.026,.114,gold,True)


def build():
 shell(school=True);rose();board();lectern();globe();carpet()
 for s in [-1,1]:
  tag='L' if s<0 else 'R'
  banner(s*2.551);lancet('Tall_Window_'+tag,s*4.123,-4.653)
  node('Sill_Flowers_'+tag,s*3.645,1.407,-4.451)
  sill_garden(s)
  node('Corner_Vine_'+tag,s*5.884,5.79,-4.333)
  corner_climber(s)
  shelf(tag+'Rear',s*6.29,-4.281,0,True)
  for j,z in enumerate([-1.953,2.36]):shelf(tag+str(j),s*7.01,z,-s*pi/2,True)
  lancet('Side_Window_'+tag,s*7.33,.159,-s*pi/2)
  school_lantern(tag+'Rear',s*5.55,4.257,-2.974)
  school_lantern(tag+'Front',s*6.244,3.921,1.904)
  for j,z in enumerate([-1.432,1.603]):desk(s*3.582,z,j*2+int(s>0))
  node('Entrance_Table_'+tag,s*5.589,0,4.689,(2.493,.627))
  foyer_cabinet()
  if s<0:atlas()
  else:
   box(-.755,1.058,0,.921,.01,.691,'4c2e20',1,.71)
   for j in range(3):book(-.768+.024*j,1.078+.158*j,.019*(j-1),.839-.041*j,.623,.129,['823d2c','294345','284268'][j])
   school_lantern('Reader',s*5.58,1.546,4.735)
 study_desks()

def export():
 scene=World('school_interior')
 palette=['cedar','lime','granite','metal','canvas','moonsilk','plain','plain','ivy','lupine','granite','plain','plain','plain','plain','canvas']
 records=[]
 lamps=[(*pos,3.35,2.1,None) for name,(pos,rot,faces,hit) in groups.items() if name.startswith('Lantern')]
 for name,(pos,rot,faces,hit) in groups.items():
  with scene.at(*pos,rot),scene.group(name,hit=hit) as g:
   for pts,col,t,w,h,ao in faces:
    mat=palette[t]
    if t==0 and col==dark:mat='oak'
    if t==4 and name=='Carpet':mat='canvas'
    if t==1 and col not in ('d8ae84','e0b486'):mat='plain'
    if t==2 and name not in ('Rear_Wall','SideWall_1','SideWall_-1'):mat='metal'
    color=rgb(col)
    if t==0:
     color=tuple(min(1,v*k) for v,k in zip(color,(1.63,1.97,2.43))) if mat=='cedar' else (.947,.824,.786)
    if t==1 and mat=='lime':color=(1.,.94,.85)
    if t==2:color=(1.,.905,.79)
    if t==3:color=tuple(min(1,c*1.21) for c in color)
    if t in (4,15) and name=='Carpet':color=(.13,.29,.49)
    scale=SIZE.get(mat,2.5)
    uv=[(0,0),(0,1),(1,1),(1,0)]
    if isinstance(w,tuple):
     # Longitudinal grain across the shared sections of a window sweep.
     start,end=w
     edge=math.dist(pts[0],pts[1])
     uv=[(u/scale,v/scale) for u,v in [(start,h),(start,h+edge),(end,h+edge),(end,h)]]
    elif t not in (8,9):
     a,b,c,d=pts
     u=math.dist(a,d);v=math.dist(a,b)
     off=(a[0]+a[2]*.33)/scale;row=(a[2]-a[1])/scale
     if max(abs(b[1]-a[1]),abs(d[1]-a[1]))<.00001 and t==0:
      uv=[(x/scale,z/scale) for x,y,z in pts]
     else:
      uv=[(off+u*i/scale,row+v*j/scale) for i,j in uv]
      if t==0 and v>u*2:uv=[(y,x) for x,y in uv]
    if name.startswith('Stool_') and t==4:
     # One continuous weave across the crown, independent of radial tessellation.
     uv=[(x/scale,z/scale) for x,y,z in pts]
    if tuple(pts[2])==tuple(pts[3]):pts=pts[:3];uv=uv[:3]
    if tuple(pts[0])==tuple(pts[-1]):pts=pts[:3];uv=uv[:3]
    shade=[ao*min(1.,.72+.38*max(0,y+pos[1])) for x,y,z in pts]
    if name in ['Floor_Oak','Carpet','Threshold']:shade=[1.]*len(pts)
    blend=[(float(t),0.)]*len(pts)
    scene.face(pts,mat,color,uv,ao=shade,blend=blend)
    if name.startswith('Stool_') and t==4:
     # Bake smooth normals on the upholstery only, keeping the timber arrises crisp.
     batch=g['surfaces'][mat]
     for j,(x,y,z) in enumerate(pts):
      a=float(np.interp(y,[.605,.647,.679,.697,.708,.711],[1.48,1.14,.56,.202,.075,0.]))
      f=sin(a)/max(.001,math.hypot(x,z))
      base=len(batch.data)-18*(len(pts)-j)
      for k,v in enumerate((x*f,cos(a),z*f)):batch.data[base+3+k]=v
 with (out/'modules.bin').open('wb') as f:
  for name,g in scene.groups.items():
   records.append(dict(name=name,pos=g['pivot'],hit=g['options']['hit'],materials=list(g['surfaces'])))
   if name in stool_angles:records[-1]['foot_angle']=stool_angles[name]
   for batch in g['surfaces'].values():batch.write(f,g['pivot'],lamps)
 (out/'modules.json').write_text(json.dumps(records))
 print(len(records),'modules',sorted(set(m for e in records for m in e['materials'])))
if __name__=='__main__':
 build()
 export()


