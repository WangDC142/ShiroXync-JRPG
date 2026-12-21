"""Mirror Lake: stratified island, windward shore, pasture, distant coast and lake craft."""
from waterside import *
W=-1.12
M=2.36
H=5.21

def edges(rows,z):
 for (a,l,r),(b,u,v) in zip(rows,rows[1:]):
  if a<=z<=b:
   t=(z-a)/(b-a)
   return mix(l,u,t),mix(r,v,t)
 raise ValueError(z)

def terrace(g,name,rows,h):
 # A triangle strip per contour band. Mesh, clipped floor, and engraved chart use identical vertices.
 r=g.r;lo=min(p[1] for p in rows);hi=max(p[2] for p in rows)
 g.floor(lo,rows[0][0],hi,rows[-1][0],h,banks=rows)
 g.info['terrain'].append([name,lo,rows[0][0],hi,rows[-1][0],h,'lakepath'])
 n=ceil((hi-lo)/.43)
 with g.group('Land_'+name,folder='Terrain',noshadow=True):
  old=None
  for (a,l,rt),(b,u,v) in zip(rows,rows[1:]):
   nz=ceil((b-a)/.43)
   for j in range(0 if old is None else 1,nz+1):
    z=mix(a,b,j/nz);L=mix(l,u,j/nz);R=mix(rt,v,j/nz);line=[]
    for i in range(n+1):
     x=mix(L,R,i/n);d=g.closest(x,z)
     t=ramp(-.71,.57,d+.16*sin(x*1.7+z*2.2)+.19*cos(z*1.38-x*.92))
     ao=1.
     for xx,zz,w,k,ang in g.info['blocks']:
      dx=x-xx;dz=z-zz
      if abs(dx)+abs(dz)>w+k+3:continue
      p=max(0.,abs(dx*cos(ang)-dz*sin(ang))-w);q=max(0.,abs(dx*sin(ang)+dz*cos(ang))-k)
      ao=min(ao,.61+.39*ramp(.0,1.18,hypot(p,q)))
     line.append(((x,h+(r.uniform(-.007,.018)*t if i and i<n and j<nz else 0.),z),tint('c2c1b3',r.uniform(.91,1.)),ao,(t,0)))
    if old is not None:
     for i in range(n):
      p=[line[i],line[i+1],old[i+1],old[i]]
      g.face([v[0] for v in p],'lakepath',[v[1] for v in p],[(v[0][0]/3.41,v[0][2]/3.41) for v in p],ao=[v[2] for v in p],blend=[v[3] for v in p])
    old=line
  outline=[(p[1],p[0]) for p in rows]+[(p[2],p[0]) for p in rows[::-1]]
  for p,q in zip(outline,outline[1:]+outline[:1]):
   n=max(1,ceil(hypot(p[0]-q[0],p[1]-q[1])/.82))
   for i in range(n):
    x,z=mix(p[0],q[0],i/n),mix(p[1],q[1],i/n)
    u,v=mix(p[0],q[0],(i+1)/n),mix(p[1],q[1],(i+1)/n)
    g.face([(x,W-.52,z),(u,W-.52,v),(u,h,v),(x,h,z)],'schist','989781',[(i*.37,(h-W+.52)*.37),((i+1)*.37,(h-W+.52)*.37),((i+1)*.37,0.),(i*.37,0.)],ao=[.6,.6,.91,.91])
 with g.group('Meadow_'+name,folder='Groves',double=True):
  for _ in range(int((hi-lo)*(rows[-1][0]-rows[0][0])*1.85)):
   z=r.uniform(rows[0][0]+.16,rows[-1][0]-.16)
   l,u=edges(rows,z);x=r.uniform(l+.16,u-.16)
   if g.closest(x,z)<.18 or any(abs(x-a)<w+.31 and abs(z-b)<d+.34 for a,b,w,d,t in g.info['blocks']):continue
   if r.random()<.41:shrub(g,x,h,z,r.uniform(.41,.93),r.choice(['lupine','daisy','poppy','fern','daisy']))
   else:grass(g,x,h,z,r.uniform(.24,.51))

def rim(g,points,h,spread=1.):
 # Clockwise path in XZ with the water to the left in map space.
 r=g.r
 with g.group('Scalloped_Bank',folder='Waterworks',double=True):
  normals=[]
  for i,(x,z) in enumerate(points):
   a,b=points[max(0,i-1)];u,v=points[min(len(points)-1,i+1)]
   d=max(.001,hypot(u-a,v-b));normals.append(((b-v)/d,(u-a)/d))
  for idx,((x,z),(u,v)) in enumerate(zip(points,points[1:])):
   ln=hypot(u-x,v-z);n=ceil(ln/.57);nx=(z-v)/ln;nz=(u-x)/ln
   def strip(t):
    a=mix(x,u,t);b=mix(z,v,t)
    nx,nz=[mix(c,d,t) for c,d in zip(normals[idx],normals[idx+1])]
    breadth=spread*(1.33+.33*sin(a*1.65+b*.71)+.39*cos(b*1.94-a*.58)+.55*(h-W))
    return [(a+nx*l*breadth,Y,b+nz*l*breadth) for l,Y in [(0,h-.016),(.27,h-.14-.07*sin(a+b)),(.65,mix(h,W,.61)),(1.,W-.38)]]
   for i in range(n):
    p=strip(i/n);q=strip((i+1)/n)
    for k in range(3):
     face=[p[k],q[k],q[k+1],p[k+1]]
     g.face(face,'moss' if k==0 else 'schist',['bed188','b4b598','bdb8a7'][k],[(.36*(a*(u-x)/ln+b*(v-z)/ln),-.36*y) for a,y,b in face] if k else [(a*.34,b*.34) for a,y,b in face])
    a,y,b=strip((i+.47)/n)[1]
    if i%3!=0:shrub(g,a,y-.04,b,r.uniform(.56,1.16),r.choice(['daisy','lupine','fern','briar','poppy']))
    X,_,Z=p[-1];radius=r.uniform(.48,1.21)*spread
    rock(g,X,W-.22,Z,radius,r.uniform(.58,1.37)*(.74+.38*h+.36*spread),radius*.83,r.choice(['ada99e','97a29a','c4b597','899089']),2,moss=.35)
    if r.random()<.47:shrub(g,X+.39*nx,W-.089,Z+.39*nz,r.uniform(.65,1.33),'reedbed')
    if i%3==1:rock(g,X+nx*1.04,W-.27,Z+nz*1.04,.49,r.uniform(.28,.61),.55,'a7aa92',2,moss=.055)

def grand_maple(g,x,y,z):
 # One continuous leaning bole, exposed buttresses and individually forked boughs.
 r=g.r
 g.info.setdefault('groves',[]).append([x,z,2.7,'maple'])
 with g.at(x,y,z),g.group('First_Autumn_Maple',folder='Groves',double=True):
  g.block(.28,0,2.39,1.83)
  for i in range(9):
   t=tau*i/9
   g.pole((.22,1.44,0),(1.9*cos(t),-.13,1.47*sin(t)),.53,.109,'bark','9a7353',7)
  spine=[(0,-.16,0),(.58,1.85,.03),(1.52,3.24,.18),(1.94,5.02,-.12),(1.62,6.89,-.49)]
  for k,(a,b) in enumerate(zip(spine,spine[1:])):
   g.pole(a,b,.88-.151*k,.752-.154*k,'bark','91674f',10)
  for i in range(12):
   t=tau*i/12;L=4.57+.67*cos(i*2.71)
   a=spine[2 if i%3 else 1];b=(1.81+.56*L*cos(t),4.96+.62*sin(3*t),1.72*sin(t))
   c=(1.94+L*cos(t),5.87+.92*cos(t*3.+.63),L*.69*sin(t))
   g.pole(a,b,.28,.17,'bark','895e43',7);g.pole(b,c,.185,.072,'bark','9b7358',7)
   for j in range(2):
    tip=add(c,((j-.5)*1.72,1.01+.46*j,(.45-j)*1.096))
    g.pole(b,tip,.128,.038,'bark','886049',6)
    g.card('crown',tip[0],tip[1]-1.63,tip[2],r.uniform(3.0,4.92),r.uniform(2.7,3.74),r.choice(['ecbb83','ffad82','ebdfc2','e79e7c']),a=r.uniform(-.68,.68),lean=.57,flip=i%2==0)
   if i%2==0:g.info['leaf'].append([x+c[0],y+c[1]+.5,z+c[2],2.8])
  for j in range(7):
   g.card('crown',1.84+3.39*cos(j),6.16+1.25*sin(j*2.23),1.6*sin(j),5.3,3.97,'ffd3aa',a=.41*sin(j),lean=.51,flip=j%2==0)
  for j in range(13):
   a=j*.52;shrub(g,1.7*cos(a),0,1.19*sin(a),.77,'daisy' if j%2 else 'poppy')
  for j in range(3):
   xx=-2.01+j*1.16;yy=4.38+.17*j
   g.beam((xx,yy+1.29,.58),(xx,yy,.58),.032,.032,'oak','c49962')
   g.card('lakeflag',xx,yy-1.17,.59,.6,1.24)
   g.ball(xx,yy,.58,.091,'metal','ffd578')

def fold(g):
 with g.group('Hill_Pasture',folder='Market',double=True):
  for a,b,c,d in [(6.15,-11.56,12.59,-11.56),(12.59,-11.56,12.59,-15.14),(6.15,-11.56,6.15,-14.83),(6.15,-14.83,10.56,-14.83)]:
   fence(g,a,b,c,d,H,.76)
  for i,(x,z,a) in enumerate([(7.32,-12.24,.43),(9.5,-13.54,1.97),(11.29,-12.55,-.91),(8.09,-13.86,.08)]):
   with g.at(x,H,z,a):
    g.block(0,0,1.16,.62)
    for s in [-1,1]:
     for t in [-1,1]:g.cylinder(.32*s,0,.187*t,.05,.45,'oak','544134',sides=6)
     g.ball(.58,.61,.184*s,.123,'oak','4b3731',6,.64)
    for j in [-1,0,1]:g.ball(.24*j,.572,0,.364,'canvas','c5b59a',8,1.05)
    g.ball(.578,.562,0,.213,'oak','493831',8,1.19)
    g.ball(-.62,.61,0,.123,'canvas','bfab99',7)
    g.cylinder(.401,.39,0,.073,.106,'copper','e0a753',sides=7)


def ferry(g,x,z,angle,tag):
 # Two benches inside a canvas tilt. Scroll-cut prow, rudder, boarding side and signal.
 with g.at(x,W,z,angle),g.group('Packet_'+tag,folder='Quays',double=True,role='boat'):
  def start(t,d,s):
   f=(2*t-1)
   return (s*(.64+.51*d)*max(0.,sin(t*pi))**.37,-.29+d*1.15+.57*f**4,f*3.91)
  for s in [-1,1]:
   for i in range(18):
    a=i/18;b=(i+1)/18
    for k,(l,h,col) in enumerate([(0,.53,'845239'),(.53,.83,'b47b47'),(.83,.947,'367790'),(.947,1,'efbb72')]):
     g.face([start(a,l,s),start(b,l,s),start(b,h,s),start(a,h,s)],'cedar' if k<2 else 'canvas',col)
    g.face([start(a,.64,0),start(a,.64,s),start(b,.64,s),start(b,.64,0)],'oak','be9769')
    g.beam(start(a,1,s),start(b,1,s),.097,.104,'oak','e9ae65')
   g.box(.717*s,.683,.08,.361,.164,4.13,'oak','b17e45')
   for u in [-1.96,0,1.96]:
    g.cylinder(s*.93,.46,u,.052,1.596,'cedar','af734a',sides=7)
    g.beam((.93*s,1.51,u),(.5*s,2.24,u),.063,.073,'cedar','97643e')
   g.beam((.93*s,1.96,-2.17),(.93*s,1.96,2.17),.081,.091,'metal','e2ba76')
  def top(i,j):
   a=i*pi/12
   return (1.04*cos(a),1.982+.635*sin(a)-.038*sin(j*pi*.5)**2,-2.16+j*.27)
  for i in range(12):
   for j in range(16):
    c='397a89' if j in [0,15] else ('d99b53' if j in [1,14] else 'ffe4ac')
    g.face([top(i,j),top(i+1,j),top(i+1,j+1),top(i,j+1)],'sunsail',c)
  for j in [0,8,16]:
   for i in range(12):g.beam(top(i,j),top(i+1,j),.055,.059,'cedar','ae7048')
  g.cylinder(0,.63,-2.76,.058,3.14,'cedar','956344')
  g.card('sailflag',-.49,2.83,-2.76,1.,.926)
  g.beam((0,1.12,2.1),(-.468,.13,4.469),.096,.101,'oak','c59760')
  g.box(0,1.01,2.73,1.51,.136,.41,'cedar','b6845c')
  barrel(g,.41,.461,1.95,.72)
  g.card('lamp',0,1.62,-2.216,.31,.481)
  g.glow(0,1.78,-2.33,2.08,1.03)

def distant_shores(g):
 # Continuous banks, forested foothills and fractured snow line beyond the navigable lake.
 r=g.r
 with g.group('Four_Seasons_Rim',folder='Horizon',noshadow=True):
  # The far shore is outside the island's local fog. The lower edge is
  # submerged. Both the main camera and mirrored camera see the same bank.
  for i in range(84):
   def point(k,y):
    t=(k-42)*.033
    return (278.*sin(t),y,-147.+7.*(1.-cos(t)))
   a=i; b=i+1
   u=lambda k:.46+sin((k-42)*.033)*1.178
   g.face([point(a,W-3.13),point(b,W-3.13),point(b,W+68.49),point(a,W+68.49)],'lake_sky','ffffff',[(u(a),1.),(u(b),1.),(u(b),-1.8),(u(a),-1.8)])
 # Sandbars seen through clear blue water. A few isolated emergent outcrops break the reflections.
 with g.group('Skerries',folder='Waterworks',double=True):
  for x,z,k in [(-35,15,.93),(33,14,.83),(39,-16,.86),(41,-35,.89),(22,-38,1.37),(-26,29,.71),(33,29,.77),(-62,-25,1.48),(49,4,.85)]:
   for j in range(9):
    s=r.uniform(.27,1.21)*k;u=x+cos(j*2.41)*j*.453*k;v=z+sin(j*2.41)*j*.279*k
    rock(g,u,W-.426,v,s,s*.914,s*.97,'b5b29c',2,moss=.312)
   shrub(g,x+.4,W-.12,z+.18,.97,'reedbed')
 with g.group('Sheltered_Lilies',folder='Waterworks',double=True,noshadow=True):
  for a,b in [] if g.key=='chimes' else [(-18.5,14.1),(-2.17,15.92),(5.79,13.41),(-28.87,9.92),(29.66,8.316),(-19.26,-15.98),(19.4,-12.72)]:
   for i in range(14):
    x=a+r.uniform(-1.37,1.48);z=b+r.uniform(-.828,.91);q=r.uniform(.13,.31)
    with g.at(x,W+.027+.002*i,z,r.uniform(-pi,pi)):
     g.face([(-q,0,q),(q,0,q),(q,.011,-q),(-q,.011,-q)],'waterlily','e8eeb9',[(0,1),(1,1),(1,0),(0,0)])
 # The four wind lanes are entirely outside the playable coastline.
 for i,(x,z,s,a) in enumerate([(-71,-33,.97,.05),(43,-51,1.08,.11),(-68,-77,.74,-.21),(18,-94,.69,-.03),(-57,-2,.79,-.17),(52,1,.92,.17),(27,-47,.66,.19),(66,-24,.92,.26)]):
  travelboat(g,x,W,z,a,s,i%3==1)
  craft=next(reversed(g.groups.values()))
  craft['role']='sail'
  craft['options'].update(reach=8.+(i%3)*2.,phase=i*1.927,rate=.036+.005*i)
 for i,(x,y,z) in enumerate([(-35,13,-23),(28,3.6,20.8),(-19,5.8,34),(16,12,-40)]):
  with g.at(x,y,z),g.group('Migrants',folder='Horizon',role='gulls',phase=i*1.68,noshadow=True):
   for j in range(7 if i==0 else 4):
    with g.at(-j*1.33,.31*sin(j*1.95),.83*j+cos(j*3.42)*1.9,.27*sin(j)):
     g.ball(0,.0,0,.108,'plain','fff8da',6,.71)
     for s in [-1,1]:
      h=.28*sin(j*1.7)+.055
      g.face([(0,0,.16),(.37*s,h,.09),(.8*s,h+.112,-.19),(.314*s,h-.075,-.17)],'plain','fffae8')

def spring_run(g):
 # Water surfaces are separate from the reflecting lake plane. Each spill starts at the pool lip.
 for i,(a,b,y) in enumerate([(-9.,1.,M-.69),(1.,10.7,-.567)]):
  with g.group('Headwater_'+str(i),folder='Water',role='water'):
   for j in range(20):
    for k in range(12):
     g.flat(7.+k*.5,mix(a,b,j/20),7.5+k*.5,mix(a,b,(j+1)/20),y,'pool','9ae0f5',2.1)
  with g.group('Bedrock_'+str(i),folder='Waterworks',double=True):
   g.box(10,(W+y)*.5-.126,(a+b)*.5,5.98,y-W+.21,b-a,'schist','7c877b',top=False)
   for sign in [-1,1]:
    for j in range(16):
     x=10+sign*(2.56+.31*sin(j*1.91));z=mix(a,b,(j+.37)/16)
     rock(g,x,y-.239,z,g.r.uniform(.34,.79),g.r.uniform(.41,.89),.61,'aca68a',2,moss=.48)
     if j%3==1:shrub(g,x,y-.098,z,.89,'fern')
  end=(-.567 if i==0 else W)
  cascade(g,'ArchSpill'+str(i),10,end,b-.06,4.78,y-end)
 with g.group('Spring_Outlet',folder='Waterworks',double=True):
  for j in range(15):
   x=7.41+.379*j;z=-9.34+.22*sin(j)
   rock(g,x,H-.51,z,.64,g.r.uniform(.43,.93),.74,'939b89',2,moss=.69)
  g.box(10,H-.422,-8.96,3.36,.34,.62,'wall','998975')
  g.box(10,H-.21,-8.96,3.12,.14,.681,'pool','8cc1dd')
 cascade(g,'MapleSpring',10,M-.69,-8.78,2.98,H-.14-(M-.69))


def headland(g,name,x,z,rx,rz,high,trees):
 # Tapered outcrops with roots placed on the sampled grass cap. The projections
 # overlap the terrace only below grade. No blind paths through the tree line.
 r=g.r
 def pos(a,t):
  k=1.+.058*sin(5*a+.72)+.043*cos(9*a-.3)
  return (x+rx*cos(a)*k*t,W+high*(1.-1.11*t**3)+.12*sil(a,t),z+rz*sin(a)*k*t)
 def sil(a,t):return sin(a*5+t*3.5)*t
 def surface(u,v):
  a=atan2(v/rz,u/rx)
  t=hypot(u/rx,v/rz)/(1.+.058*sin(5*a+.72)+.043*cos(9*a-.3))
  return pos(a,t)[1]
 with g.group('Orchard_'+name,folder='Waterworks',double=True):
  for i in range(42):
   a=tau*i/42;b=tau*(i+1)/42
   for j in range(9):
    p=[pos(a,j/9),pos(b,j/9),pos(b,(j+1)/9),pos(a,(j+1)/9)]
    if j==0:p=p[1:]
    g.face(p,'moss' if j<6 else 'schist','c7c58e' if j<6 else 'b7b4a8',[(u*.34-.23*h,v*.34-.19*h) for u,h,v in p])
   u,y,v=pos(a,.908)
   rock(g,u,W-.36,v,r.uniform(.51,1.41),r.uniform(.75,1.68),r.uniform(.56,1.07),'b2b3a5',2,moss=.42)
   for m in range(4):
    u,y,v=pos(r.uniform(a,b),r.uniform(.23,.78))
    shrub(g,u,y-.076,v,r.uniform(.52,1.37),r.choice(['briar','lupine','daisy','poppy','fern']))
  for u,v,h,k in trees:
   tree(g,x+u,surface(u,v)-.055,z+v,h,k,False,True,'ffedce')
 g.info.setdefault('islets',[]).append([x,z,rx,rz])

def gardens(g):
 headland(g,'WestHazel',-27.08,-3.11,5.2,6.05,3.07,[(-2.48,.16,4.11,'maple'),(-.48,-.89,6.31,'ginkgo'),(.24,-2.8,5.91,'fir'),(.68,2.04,4.73,'maple'),(-2.17,2.27,3.19,'fir')])
 headland(g,'WestHem',-19.11,-10.97,5.92,4.17,4.34,[(-3.14,-1.09,5.66,'maple'),(-1.07,.18,6.1,'fir'),(.98,-1.04,4.95,'ginkgo')])
 headland(g,'HeronRock',30.62,6.17,3.84,4.71,2.13,[(.03,-1.88,4.66,'fir'),(1.48,.09,5.63,'ginkgo'),(.27,1.5,2.97,'maple')])
 headland(g,'AppleRock',19.41,-11.39,4.09,4.61,3.31,[(-.72,-1.66,6.21,'maple'),(1.03,-.39,4.81,'ginkgo'),(2.11,-1.71,4.78,'fir')])
 headland(g,'Alder',3.73,12.28,3.09,2.33,1.01,[(.79,.81,2.75,'maple')])
 with g.group('Water_Gardens',folder='Waterworks',double=True):
  for x,y,z,h,k in [(-22.6,0,10.12,2.06,'ginkgo'),(-16.87,0,11.25,2.23,'maple'),(-10.21,0,3.13,3.23,'ginkgo'),(3.64,0,5.4,2.4,'maple'),(16.2,M,-5.14,2.42,'maple'),(-9.67,M,-6.14,3.74,'maple'),(-4.77,M,-7.12,3.93,'ginkgo'),(-17.91,M,-3.07,2.13,'maple')]:
   tree(g,x,y,z,h,k,True,True,'f8debf')
  for x,y,z,L in [(-18.67,0,11.73,2.64),(-.06,0,12.12,1.53),(-13.05,M,.4,6.59),(-1.29,M,.445,4.89),(20.74,M,.35,4.74),(-1.41,H,-9.55,4.04),(14.05,H,-9.59,2.4),(4.46,0,11.43,1.3)]:
   for j in range(int(L*5)):
    u=x+g.r.uniform(-.5,.5)*L;v=z+g.r.uniform(-.24,.12)
    shrub(g,u,y,v,g.r.uniform(.48,.92),g.r.choice(['poppy','lupine','fern','daisy']))
  for k in range(21):
   for x0,z0,base in [(-18.17,12.54,W),(4.31,12.58,W),(25.24,10.42,W)]:
    x=x0+g.r.uniform(-1.47,1.37);z=z0+g.r.uniform(.21,1.15)
    rock(g,x,base-.24,z,g.r.uniform(.22,.51),g.r.uniform(.51,.94),g.r.uniform(.37,.71),'b7ae8b',2,moss=.39)
  for z,y in [(-8.54,M-.69),(.76,-.567),(10.68,W)]:
   for s in [-1,1]:
    for j in range(5):
     x=10+s*(2.13+g.r.uniform(-.417,.459))
     rock(g,x,y-.48,z+.43*j,g.r.uniform(.414,.884),g.r.uniform(.85,1.41)+(1.-j/5)*(.46 if y==W else 1.17),.788,'93977e',2,moss=.65)
    if y==W:
     rock(g,9.14,-1.54,11.59,.729,.898,.55,'99a49c',2,moss=.51)
     rock(g,10.83,-1.43,11.89,.55,.62,.53,'b0a396',2,moss=.21)

def watercraft_details(g):
 # Docks sit 23 cm above the rail of a packet. Shallow gangplanks reach over
 # the gap, stopping just inside the gunwale, in front of the cabin.
 with g.group('Packet_Stage',folder='Quays',double=True):
  for x,z,span in [(-5.37,19.3,.99),(28.71,-13.57,1.27),(-33.,5.81,-1.47)]:
   for i in range(7):
    g.beam((x,.023,z+(i-3)*.178),(x+span,-.22,z+(i-3)*.178),.169,.089,'cedar','d4ae7d')
   for j in [-1,1]:g.beam((x,.083,z+.595*j),(x+span,-.16,z+.595*j),.079,.12,'oak','b58e64')
  for x,z in [(-15.37,17.49),(-1.21,17.49),(-32.47,3.94),(25.25,-9.47)]:
   g.cylinder(x,0,z,.065,3.51,'cedar','ad7741')
   g.ball(x,3.53,z,.11,'metal','ffe19f')
   g.beam((x-.54,3.38,z),(x+.54,3.38,z),.068,.058,'oak','ab804e')
   g.card('lakeflag',x,1.63,z+.078,.91,1.8)
  for x,z in [(-9.92,17.73),(-5.03,17.74),(-15.49,14.37),(25.06,-11.16)]:
   g.cylinder(x,-.56,z,.136,1.01,'cedar','ad7544')
   for i in range(3):g.cylinder(x,.117+i*.076,z,.162,.066,'canvas','c19e71')
 # The blue silk streamer is held between the tower lintel and a true branch.
 with g.group('Maple_Weavers_Oath',folder='Houses',double=True):
  for j in range(24):
   def p(a,v):
    return (-3.92+5.28*a,H+4.66-.89*sin(a*pi)-.681*v+.23*a,-13.04+.226*sin(a*8.)-.2*v-.994*a)
   a=j/24;b=(j+1)/24
   g.face([p(a,1.),p(b,1.),p(b,0.),p(a,0.)],'heron','9cd9ff',[(a*1.94,.76),(b*1.94,.76),(b*1.94,.23),(a*1.94,.23)])
   for v in [0,1]:g.beam(p(a,v),p(b,v),.041,.032,'canvas','edcb7e')
   if j%4==1:g.ball(*p(a,1.076),.071,'copper','efb358',7,1.43)
  g.beam(p(1.,0.),(1.96,H+5.37,-15.49),.042,.045,'oak','b97941')
 # Lapstrake ribs connect the wheel-side control mill to its water race.
 with g.group('Mill_Spill_Header',folder='Waterworks',double=True):
  for i in range(17):
   a=13.01+i*.673;b=a+.671
   g.box((a+b)*.5,.54,10.052,.666,.25,.549,'cedar','99704f')
   for s in [-1,1]:
    g.box((a+b)*.5,.702,10.052+.261*s,.673,.254,.09,'oak','af7149')
   g.box((a+b)*.5,.69,10.05,.673,.105,.423,'seafoam','95c4c0')
   if i%3==0:g.box(a+.065,.32,10.03,.129,.832,.74,'metal','be8d56')
  g.block(18.78,10.064,11.49,.573)
  g.box(13.53,.624,9.915,.812,1.248,.978,'wall','c3bfa7')
  g.card('cog',13.53,.554,10.437,.595,.648)
  g.cylinder(13.53,1.23,9.91,.119,.472,'copper','dbab56')


def fish_counter(g,x,z):
 with g.at(x,0,z,.091),g.group('Market_Nine_Silver_Carp',folder='Market',double=True):
  g.block(0,.17,3.3,1.37)
  for s in [-1,1]:
   g.cylinder(s*1.57,0,-.45,.076,2.893,'cedar','a06a44')
   g.beam((s*1.57,1.75,-.45),(s*1.57,2.43,.919),.081,.1,'cedar','ab8358')
   g.beam((s*1.57,2.817,-.54),(s*1.57,2.32,1.036),.082,.098,'oak','b88555')
   g.ball(s*1.57,2.96,-.45,.123,'metal','dbb176')
  g.box(0,2.79,-.45,3.45,.121,.146,'oak','8e6343')
  for i in range(12):
   def sail(u,v):return (-1.74+3.48*u,2.821-.592*v-.127*sin(v*pi)+.038*sin(u*pi*9),-.57+v*1.71)
   a=i/12;b=(i+1)/12
   for j in range(4):
    g.face([sail(a,j/4),sail(b,j/4),sail(b,(j+1)/4),sail(a,(j+1)/4)],'heron','cae6da',[(a,j/4),(b,j/4),(b,(j+1)/4),(a,(j+1)/4)])
   g.face([sail(a,1.),sail(b,1.),add(sail(b,1.),(0,-.22,.027)),add(sail(a,1.),(0,-.22,.027))],'canvas','50889e' if i%2 else 'dbbd82')
  for i in [-1,0,1]:
   g.box(i*.961,.424,.281,.95,.826,1.,'cedar','b98358')
   box_goods(g,i*.961,.836,.31,.984,.985,.191,.0)
   for j in range(3):
    with g.at(i*.961+(j-1)*.291,1.073,.31,.053*sin(j+i)):
     g.pole((0,0,-.34),(0,0,.19),.049,.128,'metal','82a9b6',7)
     g.pole((0,0,.19),(0,0,.37),.128,.03,'metal','cbcfb4',7)
     g.face([(-.091,.01,-.43),(.092,.01,-.43),(0,.031,-.225)],'canvas','c67c5b')
     g.ball(-.054,.099,.202,.03,'cedar','473930',5)
  g.card('lamp',1.34,1.47,.85,.324,.574)
  g.glow(1.34,1.77,.943,2.46,1.17)

