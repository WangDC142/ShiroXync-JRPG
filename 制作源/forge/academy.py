"""The Watercourse school. A cross-gabled lecture hall with two reading galleries."""
from crossings import *
X,Z=-30.55,-.81
YAW=0.
W,D=2*5.27,5.01
WOOD='9c7a68'
PLASTER='eadfc5'
GILT='ffc574'

def academy(g):
 with g.at(X,0,Z,YAW),g.group('Houses_Watercourse',folder='Houses',double=True):
  g.info['houses'].append([X,Z])
  g.block(0,0,W+.23,D+.24)
  g.box(0,.31,0,W+.12,.91,D+.12,'wall','cbc4b7')
  g.box(0,2.29,0,W,3.14,D,'lime',PLASTER)
  # Terminate the lateral eaves at the projecting gable, clear of the rose.
  for s in [-1,1]:
   with g.at(s*3.41,0,0,s*pi/2):
    cheek(g,0,0,0,D,3.72,3.82,2.13,'lime','tidetile',PLASTER,WOOD,'c1c9c3',scale=.91)
  g.box(0,4.33,.11,3.74,1.22,D-.03,'lime',PLASTER)
  cheek(g,0,0,.11,3.76,D-.03,4.92,2.67,'lime','tidetile',PLASTER,WOOD,'b2bdc4',scale=.95)
  f=D/2
  for y,h,m,c in [(.16,.25,'basalt','b7aea2'),(.82,.16,'oak',WOOD),(3.59,.21,'oak',WOOD)]:
   g.box(0,y,0,W+.21,h,D+.21,m,c,bottom=True)
  for s in [-1,1]:
   for x in [1.84,2.42,3.82,5.22]:
    g.box(s*x,1.98,f+.075,.17,3.76,.19,'oak',WOOD)
    g.box(s*x,.55,f+.11,.29,.95,.25,'wall','d8c8aa')
    g.box(s*x,1.04,f+.12,.33,.106,.28,'basalt','e6d3a5')
    g.box(s*x,3.44,f+.09,.29,.27,.29,'oak','af8d68')
   for x in [3.12,4.52]:
    mullion(g,s*x,1.04,f+.11,'tideglass',1.21,2.37)
    g.glow(s*x,2.02,f+.27,2.16,.78)
    for t in [-1,1]:
     g.beam((s*x+t*.63,2.96,f+.16),(s*x+t*.24,3.55,f+.16),.081,.107,'oak',WOOD)
    g.box(s*x,.933,f+.17,1.33,.095,.39,'basalt','e4d5bd')
   with g.at(s*W/2,0,0,s*pi/2):
    for dx in [-1.42,0,1.42]:
     mullion(g,dx,1.07,.09,'tideglass',1.13,2.28)
    g.card('tiderose',0,3.92,.16,1.19,1.19)
   if s==1:
    for y in [3.24,4.91]:g.box(0,y,f+.15,3.71,.147,.21,'oak',WOOD)
   g.box(s*1.8,4.23,f+.13,.22,1.72,.23,'oak',WOOD)
   g.beam((s*1.78,4.95,f+.18),(s*.31,6.98,f+.18),.186,.155,'oak',WOOD)
   g.beam((s*.15,4.96,f+.21),(s*1.76,4.05,f+.21),.138,.127,'oak',WOOD)
   # Small matching dormers pick out the ends of the long roof.
   with g.at(s*3.84,0,1.41):
    g.box(0,4.18,0,1.49,1.02,1.57,'lime',PLASTER)
    cheek(g,0,0,0,1.53,1.59,4.61,.99,'lime','tidetile',PLASTER,WOOD,'bdc9cd',scale=.66)
    g.card('tiderose',0,4.014,.864,1.02,1.02)
    g.box(0,4.03,.836,1.62,.12,.244,'oak',WOOD)
   for j in range(4):
    g.card('ivy',s*(5.22-j*.27),3.05-.19*cos(j*1.2),f+.278,.61,.84,.87,lean=-.04,flip=s<0)
   for j in range(5):
    g.card('lupine' if j%2==0 else 'fern',s*(2.72+j*.56),.025,f+.36,.79,.68+.11*sin(j),lean=-.083)
   g.box(s*3.86,.144,f+.28,2.89,.267,.49,'wall','d7be98')
   g.block(s*3.86,f+.3,2.89,.49)
  # Recessed rose and an open brass armillary above the ridge.
  g.card('tiderose',0,3.39,f+.335,2.14,2.14,base=1.)
  g.glow(0,4.38,f+.42,2.86,1.21)
  g.box(0,6.39,f+.16,.139,2.16,.18,'oak',WOOD)
  for s in [-1,1]:
   g.beam((s*1.29,5.19,f+.165),(0,6.13,f+.165),.118,.12,'oak',WOOD)
   g.box(s*.81,5.67,f+.147,.117,1.17,.147,'oak',WOOD)
  g.ball(0,6.15,f+.267,.108,'metal',GILT,8,1.5)
  for k in range(3):
   g.cylinder(0,7.56+k*.17,1.39,.206-k*.052,.203,'metal',GILT,sides=8)
  for tilt in [0.,1.09]:
   def orbit(t):
    return (.675*cos(t)*cos(tilt),8.58+.675*sin(t),1.39+.675*cos(t)*sin(tilt))
   for i in range(28):g.pole(orbit(tau*i/28),orbit(tau*(i+1)/28),.042,mat='metal',col=GILT,sides=6)
  g.ball(0,8.58,1.39,.216,'aether','81e8e2',10,1.24)
  g.pole((-.83,8.29,1.39),(.83,8.87,1.39),.038,mat='metal',col=GILT)
  for s in [-1,1]:g.ball(s*.83,8.58+s*.29,1.39,.084,'metal',GILT)
  g.cylinder(0,9.21,1.39,.095,.32,'metal',GILT,r2=.001)
  g.card('door',0,.11,f+.154,1.96,2.45,base=.66)
  for y,dz,w,d in [(.19,.30,2.39,.71),(.095,.65,2.76,.44)]:
   g.box(0,y*.5,f+dz,w,y,d,'step','dbcab4')
   g.doorstep(0,y,f+dz,w,d)
  g.glow(0,2.19,f+.45,2.69,1.15)

def court(g):
 with g.group('Academy_Garden',(X,0,4.6),folder='Groves',double=True):
  fence(g,-38.2,-3.41,-38.2,9.24,0,.87,'timber')
  fence(g,-38.2,9.24,-23.35,9.24,0,.69,'timber')
  for x,z,h,k in [(-37.1,1.48,4.26,'fir'),(-36.63,7.79,3.56,'maple'),(-24.3,7.98,2.95,'ginkgo'),(-24.1,-1.38,3.08,'maple')]:
   tree(g,x,0,z,h,k,plant=x!=-24.3)
   for j in range(7):
    shrub(g,x+.73*cos(j),0,z+.61*sin(j),.96,['briar','lupine','fern'][j%3])
  for x in [-34.82,-26.56]:
   bench(g,x,0,7.63,pi)
   lamp(g,x-1.45,0,7.72,1)
  for i in range(29):
   shrub(g,-37.85+i*.485,.01,8.87+.13*sin(i),.65+.23*cos(i),['briar','daisy','fern'][i%3])
  for j in range(13):
   rock(g,-39.7,-.58,j-3.3,1.29,1.24+.52*sin(j),1.19,moss=.76)
   shrub(g,-38.96,0,j-3.1,.98,'briar')
 # Extend the wooded skyline across the western terrace and screen its cut edge.
 with g.group('Academy_Ridge',(-39,1,-9),folder='Horizon',double=True):
  g.flat(-51,-34,-32,-21.94,1.53,'moss','939b88')
  g.flat(-51,-22,-41,-3.52,1.57,'moss','aca994')
  for i in range(36):
   x=-46.5+(i%12)*1.51+g.r.uniform(-.46,.46)
   z=-6.32-5.38*(i//12)+g.r.uniform(-1.34,1.34)
   if x>-34.55 and z>-14.:continue
   tree(g,x,1.46,z,g.r.uniform(4.45,8.86),'wild',False,False,'adbeaf')
  for i in range(23):
   x=-47.2+i*.96
   tree(g,x,1.45,-23.+g.r.uniform(-2.,2.),g.r.uniform(6.9,11.3),'wild',False,False,'96aaa6')
  for i in range(12):
   rock(g,-40.3+.68*cos(i*1.7),.44,-3.7-i*1.21,2.26,2.9+sin(i),2.07,moss=.72)
  for i in range(14):
   tree(g,-40.76+g.r.uniform(-.78,.78),-.21,-3.11+i*.94,g.r.uniform(3.62,5.93),'wild',False,False,'bbbc99')

def woodland(g):
 # The southern slope joins the landing at x=-31 and runs beneath the stone wall.
 # Ground cover follows this same height function, independent of the camera.
 r=g.r
 def ground(x,z):
  u=ramp(0.,3.4,-31.-x)
  toe=ramp(9.43,12.8,z)
  ridge=.43*sin(.88*x+.32*z)+.23*sin(1.47*z-.32*x)+.11*cos(1.97*x-.68*z)
  return -1.004-.036*ramp(13.6,13.96,z)+u*(.14+toe*(ridge-.067*(z-10.))+.20*cos(x*1.6))
 def bank(x,z,h,b,a):
  grain=.52+.23*sin(.9*x+.59*z)+.18*cos(1.72*z-.46*x)+.07*sin(3.6*x)
  return ground(x,z),ramp(.19,.71,grain),a*(.77+.16*grain)
 field(g,'WestWood',-51.,9.42,-31.,29.,0,'trail',False,.46,'a7ad94',base=1.,custom=bank)
 with g.group('Academy_Woodland',(-38,-1,15),folder='Groves',double=True):
  # Broken shelves of schist descending from either side of a fern-filled hollow.
  for xx,zz,n,scale in [(-41,10.6,8,1.05),(-37.2,11.1,5,.51),(-33,12.25,6,.79),(-39,15.1,8,1.04),(-34.2,16.9,6,.85),(-43,18,8,1.32)]:
   for j in range(n):
    x=xx+r.uniform(-1.86,1.86);z=zz+r.uniform(-.88,1.27)
    size=scale*r.uniform(.48,1.28)
    rock(g,x,ground(x,z)-.16*size,z,size,size*r.uniform(.74,1.44),size*.8,'b3b3a2',layers=2,moss=.71)
  for x,z,h,k in [(-42.3,11.4,5.2,'fir'),(-40.5,12.5,3.71,'maple'),(-38.7,15.2,3.87,'fir'),(-36.6,16.1,3.22,'ginkgo'),(-33.3,14.9,2.85,'maple'),(-31.4,16.3,3.86,'fir'),(-29.6,15.1,2.98,'ginkgo')]:
   tree(g,x,ground(x,z)-.13,z,h,k,False,True,'cec8b7',True)
  for j in range(68):
   x=r.uniform(-48,-30.4);z=r.uniform(18.7,28.2)
   tree(g,x,ground(x,z)-.23,z,r.uniform(2.9,5.3),'wild',False,False,'abae92')
  for i in range(210):
   x=r.uniform(-44.,-30.75);z=r.uniform(9.87,18.6)
   size=r.uniform(.56,1.39)
   k=r.choice(['fern','briar','fern','lupine','daisy','briar'])
   shrub(g,x,ground(x,z)-.051,z,size,k,'dbd9b9')
  for i in range(205):
   x=r.uniform(-43.,-31.);z=r.uniform(9.71,18.3)
   y=ground(x,z)
   if i%4:grass(g,x,y,z,r.uniform(.14,.37),i%5==0)
   else:rock(g,x,y-.04,z,r.uniform(.16,.42),r.uniform(.14,.33),col='bfb5a0',layers=1,count=5,moss=.35)
  for i in range(18):
   x=-40.85+i*.56
   shrub(g,x,ground(x,9.85)-.03,9.85,.86+.25*sin(i),'fern' if i%3 else 'briar')
