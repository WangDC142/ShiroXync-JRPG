"""Carved terraces, stairs, frozen watercourse and two distinct spans."""
from layout import *
import random
rand=random.Random(71378)
def pick(lo,hi):return rand.uniform(lo,hi)
PALETTE.update(Powder=.92,HardSnow=.825,Fir=.22,Rock=.36,BlueRock=.27,Cliff=.46,Ice=.58,Hoar=.77,Path=.64,Kerb=.48,CutStone=.505,Arch=.615,Under=.27,Recess=.157,Timber=.32,Bark=.225,Metal=.21,Wire=.31,Bronze=.43,Copper=.47,Glow=.84,Fold=.68,Blossom=.69,Banner=.36,Etch=.51,Rope=.35,LightWood=.51,Slate=.24,Post=.32,Golden=.68)
land=Node('StreetWorks');district=Node('Village');woods=Node('Snowline')
ice=land.child('FrozenRiver');rock=land.child('Basalt');shore=land.child('SnowBanks')
bridge=land.child('ClockBridge');passbridge=land.child('CaravanBridge')
track=land.child('SnowRoads');decks=land.child('Terraces');stone=land.child('Masonry');fence=land.child('Parapets')
pav=land.child('BellCourt');edge=land.child('Coping')
build=land.child('Stairways')
blocks=[];paints=[];primary=[];side=[]
def circle_block(x,z,r,y=MAIN):blocks.append((P(x,z).buffer(r,quad_segs=8),y))
def block(x,z,w,d,y=MAIN):blocks.append((box(x-w*.5,z-d*.5,x+w*.5,z+d*.5),y))
def segment(a,b,w,y):blocks.append((L([a,b]).buffer(w*.5),y))
def vec(a,y):return (a[0],y,a[1])
def unit(a,b):
 dx=b[0]-a[0];dz=b[1]-a[1];l=math.hypot(dx,dz);return (dx/l,dz/l)
def ring(n,x,z,y,ri,ro,mat,count=48,start=0,span=2*pi):
 for i in range(count):
  a=start+i*span/count;b=start+(i+1)*span/count
  n.face(mat,[(x+r*cos(t),y,z+r*sin(t)) for t,r in [(a,ri),(b,ri),(b,ro),(a,ro)]])
def parts(g):
 if g.is_empty:return
 if g.geom_type=='Polygon':
  yield g
 elif hasattr(g,'geoms'):
  for p in g.geoms:yield from parts(p)
def top(n,g,y,mat):
 for p in parts(sh.make_valid(g)):
  if p.area<.00005:continue
  p=sh.remove_repeated_points(p,tolerance=.00006)
  for tri in sh.get_parts(sh.constrained_delaunay_triangles(p)):
   if tri.area<.00000004:continue
   w=list(tri.exterior.coords)[:-1]
   if tri.exterior.is_ccw:w.reverse()
   n.face(mat,[(x,y,z) for x,z in w])
def drift(o,x,y,z,w,h,d,m='Powder',sides=9):
 angle=pick(0,2*pi)
 a=[(cos(i*2*pi/sides+angle)*pick(.77,1.12)*w,sin(i*2*pi/sides+angle)*pick(.78,1.1)*d) for i in range(sides)]
 lower=[(x+u,y-h*.18,z+v) for u,v in a]
 center=(pick(-.19,.19)*w,pick(-.22,.22)*d)
 upper=[(x+center[0]+u*.52,y+pick(.62,.9)*h,z+center[1]+v*.53) for u,v in a]
 tip=(x+center[0],y+h,z+center[1])
 for i in range(sides):
  o.face(m,[lower[i-1],upper[i-1],upper[i]])
  o.face(m,[lower[i-1],upper[i],lower[i]])
  o.face(m,[upper[i-1],tip,upper[i]])
def boulder(n,x,y,z,w,h,d,snow=True):
 k=rand.randrange(5,9);angle=pick(-pi,pi)
 a=[(w*pick(.77,1.12)*cos(i*2*pi/k+angle),d*pick(.73,1.15)*sin(i*2*pi/k+angle)) for i in range(k)]
 b=[(x+u*.87,y-.34*h,z+v*.89) for u,v in a]
 mid=[(x+u,y+h*pick(.27,.65),z+v) for u,v in a]
 tx=pick(-.24,.24)*w;tz=pick(-.21,.21)*d
 c=[(x+tx+u*pick(.54,.81),y+h*pick(.72,.97),z+tz+v*pick(.52,.73)) for u,v in a]
 center=(x+tx,y+h,z+tz)
 for ring0,ring1 in [(b,mid),(mid,c)]:
  for i in range(k):
   m=rand.choice(['BlueRock','Cliff','Rock','Rock','Rock'])
   a0,a1=ring0[i-1],ring0[i];p,q=ring1[i-1],ring1[i]
   n.face(m,[a0,p,q]);n.face(m,[a0,q,a1])
 for i in range(k):n.face('HardSnow' if snow else 'Cliff',[c[i-1],center,c[i]])
 if snow:drift(n,x+tx,y+h*.829,z+tz,w*.79,h*.23,d*.78,'Powder',k+2)
def roundface(n,x,y,z,r,d,mat,sides=16):
 # axle along z
 n.prism([(x+r*cos(2*pi*j/sides),y+r*sin(2*pi*j/sides)) for j in range(sides)],z,d,mat)
def disk_ring(n,x,y,z,r,w,d,mat,num=28):
 for j in range(num):
  a=j*2*pi/num;b=(j+1)*2*pi/num
  n.prism([(x+rr*cos(t),y+rr*sin(t)) for t,rr in [(a,r-w),(b,r-w),(b,r),(a,r)]],z,d,mat)
def lamp(n,x,y,z,h=2.98,s=1):
 n.tube(x,y+.19*s,z,.216*s,.187*s,.38*s,'CutStone',8)
 n.tube(x,y+.43*s,z,.137*s,.086*s,.35*s,'Metal',8)
 n.tube(x,y+.34*s+h*.5,z,.062*s,.047*s,h-.59*s,'Metal',8)
 for k,r in [(-.46,.108),(-.25,.171),(.27,.243)]:
  n.tube(x,y+h+k*s,z,r*s,r*s,.075*s,'Bronze' if k==-.46 else 'Metal',8)
 n.tube(x,y+h,z,.129*s,.193*s,.455*s,'Glow',6)
 for j in range(4):
  a=pi*.25+j*pi/2;c=cos(a);v=sin(a)
  n.beam((x+.124*s*c,y+h-.22*s,z+.124*s*v),(x+.191*s*c,y+h+.23*s,z+.191*s*v),.028*s,.031*s,'Metal')
 n.tube(x,y+h+.398*s,z,.265*s,.052*s,.22*s,'Slate',8)
 n.tube(x,y+h+.453*s,z,.254*s,.046*s,.208*s,'Powder',8)
 n.tube(x,y+h+.584*s,z,.05*s,.028*s,.121*s,'Bronze',6)
def rail(n,a,b,y,h=.81,kind='Iron',spacing=1.72,snow=True,collision=False):
 length=math.dist(a,b);ct=max(1,math.ceil(length/spacing))
 for j in range(ct+1):
  t=j/ct;x=a[0]+(b[0]-a[0])*t;z=a[1]+(b[1]-a[1])*t
  n.box(x,y+h*.5,z,.124,h+.09,.124,kind,.006)
  n.box(x,y+h+.068,z,.184,.102,.184,'Powder' if snow else 'Bronze',.018)
  n.box(x,y+.104,z,.21,.208,.21,'Kerb',.016)
 for dy,w,d,m in [(h,.116,.125,kind),(.26,.088,.081,kind)]+([(h+.064,.047,.112,'Powder')] if snow else []):
  n.beam(vec(a,y+dy),vec(b,y+dy),w,d,m)
 if collision:segment(a,b,.15,y)
def cutline(x,z,X,Z,w):
 ux,uz=unit((x,z),(X,Z));return Polygon([(a-uz*t*w*.5,b+ux*t*w*.5) for a,b,t in [(x,z,-1),(x,z,1),(X,Z,1),(X,Z,-1)]])
def wall(n,a,b,lo,hi,joint=True):
 u=unit(a,b);d=math.dist(a,b)
 # shallow, staggered masonry courses make the rise legible from the fixed camera
 n.face('Under',[vec(a,lo),vec(a,hi),vec(b,hi),vec(b,lo)])
 n.face('Under',[vec(a,lo),vec(b,lo),vec(b,hi),vec(a,hi)])
 rows=max(1,round((hi-lo)/.574))
 if d>.25:
  for j in range(rows):
   left=0.;k=.84 if j%2 else 1.61
   while left<d-.042:
    right=min(d,left+pick(.88,1.25)*k)
    if d-right<.28:right=d
    v=lambda t:(a[0]+u[0]*t,lo+(j+.5)*(hi-lo)/rows,a[1]+u[1]*t)
    if right-left>.041:n.beam(v(left+.009),v(right-.009),(hi-lo)/rows-.021,.1+pick(0,.052),rand.choice(['CutStone','Kerb','CutStone','Cliff']))
    k=1.58;left=right
  n.beam(vec(a,hi-.094),vec(b,hi-.094),.205,.272,'Kerb')
  n.beam(vec(a,hi+.014),vec(b,hi+.014),.071,.315,'HardSnow')
def terrace():
 # The exact same polygon supplies paving, slab and navigation.
 for name,shape,y in levels:
  blockmesh=decks.child(name)
  vis=shape
  for _,s,h in levels:
   if h>y:vis=vis.difference(s)
  for key,x,z,X,Z,w,lo,hi,n,pad in flights:
   if abs(lo-y)<.01 or (key.startswith('Mill') and y==MAIN):vis=vis.difference(cutline(x,z,X,Z,w+.38))
  primary.append((vis,y))
  top(blockmesh,vis,y,'HardSnow')
  roadmask=sh.union_all([road(p,w) for h,p,w in paving if h==y]+[circle(x,z,r) for h,x,z,r in plazas if h==y])
  roadmask=sh.set_precision(roadmask,.002).intersection(vis)
  top(track,roadmask,y+.016,'Path')
  outer=roadmask.buffer(.17,quad_segs=3).difference(roadmask).intersection(vis)
  top(edge,outer,y+.013,'Kerb')
  if y==MAIN and name=='LowerWard':
   for x1,x2,z1,z2 in []:pass
  for p in parts(shape):
   outline=list(p.exterior.coords)
   for a,b in zip(outline,outline[1:]):
    if math.dist(a,b)<.08:continue
    # continuous foundations including the service faces under the banks
    lo=MAIN-.065 if y in (HIGH,WEST) else -.45
    if y==HIGH and (a[1]<-15 or b[1]<-15):lo=-.46
    if y==WEST and (a[1]<-10 or b[1]<-10):lo=-.46
    if y in (HIGH,WEST):
     blockmesh.face('BlueRock',[vec(a,-.53),vec(a,lo),vec(b,lo),vec(b,-.53)]) if lo>0 else None
    face=L([a,b])
    for key,x,z,X,Z,w,l,h,n,pad in flights:
     if abs(y-h)<.01:
      face=face.difference(cutline(x,z,X,Z,w+.03).buffer(.055,cap_style=3))
    for line in sh.get_parts(face):
     if line.length<.08:continue
     wall(stone,list(line.coords)[0],list(line.coords)[-1],lo,y)
 # snowbank parapets with gates for each level change
 for a,b,y in [
 ((-8.18,5.34),(-8.18,.3),MAIN),((-8.16,11.38),(-8.14,14),MAIN),((-8.14,14),(-6.75,18.62),MAIN),
 ((-7.84,-7.83),(-7.86,-9.93),MAIN),((-21.12,5.26),(-21.75,2.86),MAIN),((-21.05,11.62),(-23,14.6),MAIN),
 ((-23,14.6),(-23.62,18.82),MAIN),((-24.04,19.31),(-28.5,23.52),MAIN),
 ((-28.5,23.45),(-35,25.63),MAIN),((-35,25.63),(-42.44,23.8),MAIN),
 ((2.55,26.02),(-2.95,23.8),MAIN),((9.56,26.02),(15,24.35),MAIN),
 ((15,24.35),(21,25.35),MAIN),((21,25.35),(28,23.85),MAIN),
 ((28,23.85),(35,25.26),MAIN),((35,25.26),(42.82,23.91),MAIN),
 ((-5.65,40.95),(2.55,38.8),MAIN),((9.56,38.78),(17.9,39.93),MAIN),
 ((-8.1,-10.25),(1.66,-10.25),HIGH),((10.2,-10.7),(12,-9.96),HIGH),
 ((12,-9.96),(27.08,-10.15),HIGH),((32.2,-10.16),(35,-10.16),HIGH),((35,-10.16),(40.9,-12.12),HIGH),
 ((-9.73,-17),(-8.19,-10.38),HIGH),((-9.71,-17),(-9.71,-31),HIGH),
 ((-25.95,-8.56),(-38,-8.56),WEST),((-38,-8.56),(-43,-7.96),WEST),((-43,-7.96),(-49.32,-7.96),WEST),
 ((-21.17,-12.1),(-20.45,-18.23),WEST),((-20.45,-18.23),(-21.62,-25.67),WEST),
 ((-12.91,5.11),(-13,13.95),LOW),((-13,13.95),(-12.47,19.94),LOW),((-12.37,19.95),(-10.61,23.67),LOW),
 ((-12.24,-3.16),(-12.31,-9.32),LOW)]:
  rail(fence,a,b,y,.81 if y>1 else .72,'Timber' if y==LOW else 'Metal',2.02,True,True)
def steps():
 for key,x,z,X,Z,w,lo,hi,n,pad in flights:
  s=build.child(key)
  ux,uz=unit((x,z),(X,Z));length=math.hypot(X-x,Z-z);run=(length-pad)/n
  def point(t,j,h):return (x+t*ux-uz*j,h,z+t*uz+ux*j)
  riser=(hi-lo)/n
  for j in range(n):
   t=j*run+(pad if j>=n//2 else 0);d=run+(pad if j+1==n//2 else 0)
   y=lo+riser*(j+1)
   cx,_,cz=point(t+.5*d,0,0)
   s.box(cx,(y+lo-.2)*.5,cz,w+.34 if uz else d+.005,y-lo+.2,d+.005 if uz else w+.34,'Cliff')
   s.box(cx,y-.028,cz,w+.04 if uz else d+.019,.089,d+.019 if uz else w+.04,'Arch',.008)
   s.beam(point(t+.019,-w*.5,y+.019),point(t+.019,w*.5,y+.019),.018,.037,'Kerb')
   paints.append((cutline(*point(t,0,0)[::2],*point(t+d,0,0)[::2],w-.61),y))
  for side_sign in (-1,1):
   a=side_sign*(w/2+.062)
   for l,r,yl,yr in [(0,n//2*run,lo,(hi+lo)/2),(n//2*run,n//2*run+pad,(hi+lo)/2,(hi+lo)/2),(n//2*run+pad,length,(hi+lo)/2,hi)]:
    for k,ww,dd,c in [(.225,.382,.42,'Kerb'),(.458,.091,.52,'HardSnow'),(.95,.087,.124,'Metal')]:
     s.beam(point(l,a,yl+k),point(r,a,yr+k),ww,dd,c)
    ct=max(1,math.ceil((r-l)/1.86))
    for j in range(ct):
     t=j/ct
     s.box(*point(l+(r-l)*t,a,yl+(yr-yl)*t+.713),.089,.5,.089,'Metal')
   for t,y in [(0,lo),(length,hi)]:
    pos=point(t,a,y);s.box(pos[0],y+.464,pos[2],.58,1.03,.58,'CutStone',.042)
    s.box(pos[0],y+1.014,pos[2],.67,.15,.67,'Powder',.045)
    if key in ('BellFlight','GlassFlight','EastAscent'):lamp(s,pos[0],y+1.058,pos[2],2.12,.84)
   segment(point(0,a,0)[::2],point(length,a,0)[::2],.26,(hi+lo)/2)

def bridges():
 n=bridge;x0=-21.01;x1=-8.18;z=8.4;w=5.35;mid=(x0+x1)*.5
 def h(x):return MAIN+.42*(1-((x-mid)/((x1-x0)*.5))**2)
 # a true open stone arch and a second, shorter vault over the maintenance walk
 def soffit(x):
  if x<=-13.5:
   k=(x+17.25)/3.76;return 1.28+1.91*sqrt(max(0,1-k*k))
  if x<=-12.93:return .23
  k=(x+10.555)/2.391;return 2.59+.64*sqrt(max(0,1-k*k))
 for a,b,ct in [(x0,-13.5,31),(-13.5,-12.93,2),(-12.93,x1,23)]:
  for j in range(ct):
   x=a+(b-a)*j/ct;X=a+(b-a)*(j+1)/ct
   y=h(x);Y=h(X)
   f=soffit(x+.0001 if x==a else x)
   F=soffit(X-.0001 if X==b else X)
   if a==-13.5:f=F=.13
   n.prism([(x,f),(X,F),(X,Y-.16),(x,y-.16)],z,w-.08,'Cliff')
   n.prism([(x,y-.172),(X,Y-.172),(X,Y+.013),(x,y+.013)],z,w,'Arch')
   for k in [-1,1]:
    loc=z+k*w*.5
    n.prism([(x+.004,f),(X-.004,F),(X-.004,F+.28),(x+.004,f+.28)],loc,.21,'CutStone' if j%4 else 'Arch')
    n.beam((x,y+.076,loc),(X,Y+.076,loc),.193,.341,'Kerb')
    n.beam((x,y+.173,loc),(X,Y+.173,loc),.075,.357,'Powder')
   side.append((box(x,z-w/2+.4,X,z+w/2-.4),(y+Y)*.5))
 for xx in [-20.91,-13.23,-8.3]:
  n.box(xx,.63,z,.84,2.24,w+.34,'Cliff',.06)
  for k in [-1,1]:
   n.tube(xx,.53,z+k*(w*.5+.01),.56,.418,1.91,'CutStone',6)
   n.tube(xx,1.515,z+k*(w*.5+.01),.483,.445,.112,'Powder',6)
 for k in [-1,1]:
  loc=z+k*w*.5
  for i in range(11):
   x=x0+(x1-x0)*i/10
   n.box(x,h(x)+.566,loc,.153,.917,.153,'Metal',.012)
   if i in (0,5,10):
    n.box(x,h(x)+.462,loc,.53,1.067,.53,'CutStone',.035)
    n.box(x,h(x)+1.046,loc,.625,.14,.625,'Powder',.026)
    if k==-1:lamp(n,x,h(x)+1.09,loc,2.48,1.)
   if i:
    px=x-(x1-x0)/10
    for dy,th,mat in [(.94,.113,'Metal'),(.399,.072,'Metal'),(1.01,.054,'HardSnow')]:
     n.beam((px,h(px)+dy,loc),(x,h(x)+dy,loc),th,.114,mat)
    for s in [-1,1]:n.beam((px,h(px)+.664+.255*s,loc),(x,h(x)+.664-.255*s,loc),.041,.054,'Bronze')
  # hot water supply embedded under the edge of the stone deck
  for dz in [.18,.35]:
   n.beam((x0,3.406,loc+k*dz),(x1,3.406,loc+k*dz),.112,.12,'Copper')
 # southern crossing: wooden truss, covered rest bay at the north end
 n=passbridge
 a=26.065;b=38.735;x=6;w=6.48
 n.box(x,3.407,(a+b)/2,w,.312,b-a,'Timber')
 for j in range(41):
  z=a+(b-a)*(j+.5)/41
  n.box(x,3.562,z,w-.05,.105,(b-a)/41-.008,'LightWood' if j%6 else 'Wood')
 for k in [-1,1]:
  u=x+w*.5*k
  n.box(u,3.375,32.4,.34,.49,b-a+.21,'Bark')
  n.box(u,3.642,32.4,.395,.081,b-a+.29,'Powder',.017)
  for zz in [27.07,30.65,34.18,37.76]:
   n.tube(u,.663,zz,.37,.255,2.75,'Cliff',8)
   n.box(u,2.299,zz,.349,2.039,.379,'Timber')
   n.box(u,1.479,zz,.479,.18,.53,'Bronze')
   for r in (-1,1):n.beam((u,1.56,zz),(u,3.39,zz+r*1.54),.237,.268,'Timber')
  rail(n,(u,a),(u,b),MAIN,.94,'Timber',1.87)
  for j in range(7):
   z=a+(b-a)*j/7;r=a+(b-a)*(j+1)/7
   for sign in [-1,1]:n.beam((u,4.196+sign*.31,z),(u,4.196-sign*.31,r),.062,.085,'Timber')
  for zz in [a,b]:lamp(n,u,MAIN,zz,3.31,1.08)
  for zz in [27.45,29.5]:
   n.box(u,5.226,zz,.242,3.277,.242,'Timber',.016)
   n.beam((u,5.813,zz),(u-k*.936,6.78,zz),.174,.152,'Timber')
   n.box(u,4.18,zz,.301,.242,.31,'Bronze')
  for m,dy,wid in [('Slate',0.,.237),('Powder',.157,.156)]:
   n.beam((6,8.36+dy,28.48),(6+k*3.965,6.61+dy,28.48),wid,3.19,m)
  for zz in [26.884,30.085]:
   n.beam((6,8.315,zz),(6+k*3.95,6.563,zz),.205,.15,'Bark')
   n.beam((6,8.13,zz),(6+k*2.465,6.737,zz),.084,.1,'Bronze')
 n.box(6,6.756,28.48,6.699,.168,2.261,'Timber')
 n.box(6,8.481,28.48,.26,.211,3.384,'Powder',.045)
 n.beam((6,6.7,29.41),(6,6.19,29.41),.042,.047,'Metal')
 n.tube(6,6.056,29.41,.342,.19,.419,'Bronze',12)
 n.tube(6,5.843,29.41,.375,.348,.067,'Golden',12)
 n.tube(6,5.764,29.41,.068,.077,.158,'Metal',8)
 primary.append((box(3.2,a,8.8,b),3.613))
def court():
 # twelve hours, inlaid on the cardinal axis. The centre is a flush six-arm snowflake.
 for x,z,r,y,kind in [(6,9.35,6.68,MAIN,'Court'),(6,-14.31,3.39,HIGH,'Choir'),(-32.45,-13.48,2.58,WEST,'Garden')]:
  n=pav.child(kind);y+=.024
  for rr,sq,m in [(1.,.159,'CutStone'),(.941,.042,'Etch'),(.768,.052,'Etch'),(.31,.112,'Kerb'),(.27,.041,'Arch')]:
   ring(n,x,z,y,r*rr-sq,r*rr,m,80)
  for j in range(12):
   t=j*pi/6;u=cos(t);v=sin(t)
   point=lambda a,b:(x+u*a*r-v*b,y+.004,z+v*a*r+u*b)
   n.face('Kerb',[point(.804,0),point(.86,.125),point(.916,0),point(.86,-.125)])
   if j%2:continue
   n.beam(point(.05,0),point(.247,0),.009,.077,'Etch')
   for s in [-1,1]:n.beam(point(.144,0),point(.196,s*r*.046),.01,.059,'Etch')
def surface():
 terrace();steps();bridges();court()
 # Submerged ice edge. Scored hairlines on ice, never drawn across the road.
 ice.box(0,-.107,0,244,.21,244,'Ice')
 for i in range(340):
  x=pick(-26,47);z=pick(26.1,40.7)
  if i%2:x=pick(-21.2,-11.4);z=pick(-33,23)
  if i%5==0:
   t=pick(0,3.14159)
   for j in range(rand.randrange(3,8)):
    t+=pick(-.71,.71);l=pick(.275,1.36)
    X=x+cos(t)*l;Z=z+sin(t)*l
    ice.beam((x,.004,z),(X,.004,Z),.004,pick(.017,.052),'Hoar')
    if j%3==1:ice.beam((x,.004,z),(x-sin(t)*.56,.004,z+cos(t)*.56),.004,.022,'Hoar')
    x,z=X,Z
  else:
   drift(ice,x,-.011,z,pick(.156,.761),pick(.028,.067),pick(.11,.34),'Hoar',6)
