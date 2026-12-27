"""Continuous banks beyond the walking surfaces. Trails here are scenery only."""
from crossings import *

def distant(g,base):
 west=14. if g.key=="town" else 0.
 r=g.r
 def height(x,z):
  slope=max(x-30.,-x-30.-west,-z-27.,z-40.,0.)
  return base-3.74+min(11.,slope*.61)+min(1.,slope*.1)*(1.65*sin(.27*x+.11*z)+1.3*sin(.35*z-.09*x)+.49*sin(.51*x))
 field(g,'OuterValley',-94,-106,94,63,0,'trail',False,2.05,'93a187',base=2.,custom=lambda x,z,h,b,a:(height(x,z),1.,a))
 with g.group('Groves_RidgeBeyond',folder='Horizon',noshadow=True):
  for j in range(465):
   x=r.uniform(-68,68);z=r.uniform(-69,41)
   if z>21 or (abs(x)<37 and -34<z):continue
   if abs(x)>32 and 1<z<8:continue
   if x< -35.:x-=west
   tree(g,x,height(x,z)-.37,z,r.uniform(4.1,10.6),'wild',False,False,'a2b1a0')
  for s in [-1,1]:
   for i in range(45):
    x=s*r.uniform(35.7,43.);z=r.uniform(-32,23.)
    if 1<z<9 or z>16:continue
    if s<0:x-=west
    rock(g,x,-3.8,z,r.uniform(3.,5.),r.uniform(5.1,9.7),3.6,'8b9a86',layers=3,moss=.84)
 hills(g,'DistantRidge',-74.,74.,-51.,7.,36)
 if west:
  state=r.getstate()
  with g.group('West_Pine_Slope',(-51,1,4),folder='Horizon',double=True):
   for j in range(175):
    x=r.uniform(-61.,-47.);z=r.uniform(-21.,21.)
    y=height(x,z)
    tree(g,x,y-.53,z,r.uniform(3.9,8.4),'wild',False,False,'b5c0a6')
   for j in range(48):
    x=r.uniform(-48.,-42.);z=r.uniform(-6.,15.)
    y=-.12 if z<9.42 else -1.19
    tree(g,x,y-.48,z,r.uniform(3.1,6.92),'wild',False,False,'adb59a')
  r.setstate(state)

def verge(g,name,a,b,y,n,tall=False):
 r=g.r
 with g.group('Bank_'+name,folder='Groves',double=True):
  for i in range(n):
   t=(i+r.random()*.72)/n
   x=mix(a[0],b[0],t)+r.uniform(-.29,.29);z=mix(a[1],b[1],t)+r.uniform(-.29,.29)
   h=r.uniform(.66,1.59)*(1.87 if tall else 1.)
   rock(g,x,y-.31,z,r.uniform(.83,1.53),h,r.uniform(.78,1.25),col=r.choice(['b9b19a','959b86','adab97']),layers=2,moss=.73)
   shrub(g,x-.48,y,z+.58,r.uniform(.91,1.94),r.choice(['fern','briar','lupine']))
   shrub(g,x+.49,y,z-.61,r.uniform(.83,1.55),'briar')

def foothills(g,label,sign,y,start,end,opening=False):
 # Irregular foreground shoulders hide the join with the far valley.
 r=g.r
 with g.group('Thicket_'+label,folder='Horizon',double=True):
  for j in range(3):
   for i in range(int((end-start)/1.86)):
    z=start+1.86*i+r.uniform(-.51,.51)
    if opening and .4<z<9.53:continue
    x=sign*(29.13+2.53*j+.72*sin(z*.53)+r.uniform(-.48,.48))
    if label=='Orchard':x-=14.5
    h=y(z);size=r.uniform(1.32,2.46)
    rock(g,x,h-1.12,z,size,r.uniform(2.19,3.78),1.88,'909487',layers=3,moss=.76)
    shrub(g,x-sign*1.14,h,z+.28,1.74,'briar')
  for i in range(24):
   z=r.uniform(start,end)
   if opening and .2<z<9.9:continue
   x=sign*(26.16+r.uniform(-.26,.24))
   if label=='Orchard' and (z<.71 or z>8.91):continue
   if label=='Orchard':x-=14.5
   tree(g,x,y(z)-.11,z,r.uniform(2.46,5.56),'wild',False,False,'b3beab')

def town_banks(g,H,Q):
 r=g.r
 distant(g,0.)
 foothills(g,'Orchard',-1,lambda z:0. if z<9.42 else Q,-3.7,16.1)
 def edge(x,z,h,b,a):
  t=x-26.;axis=3.9+.048*t+.009*t*t
  return .016*t+.18*sin(t*.58)*ramp(0.,5.,t),ramp(1.05,2.26,abs(z-axis)+.15*sin(4*z+x)),a
 field(g,'PilgrimRoad',26.,-3.52,45.,11.42,0,'trail',False,.58,'d6c2a7',base=1.,custom=edge)
 verge(g,'QuayEnd',(-21.92,10.01),(-22.21,14.14),Q,5,True)
 verge(g,'QuayGrass',(-22.36,14.97),(-11.51,14.91),Q-.06,11)
 verge(g,'CliffReturn',(-31.7,10.88),(-22.34,11.49),Q,11,True)
 verge(g,'CliffShadow',(-32.51,10.6),(-24.37,14.94),Q,9,True)
 verge(g,'Orchard',(-39.27,2.63),(-39.51,8.39),0.,7)
 verge(g,'WestRidge',(-28.13,-14.06),(-28.34,-4.09),H,9,True)
 verge(g,'EastRidge',(23.89,-9.73),(25.36,-4.15),H,6,True)
 verge(g,'GateNorth',(25.21,.22),(39.68,1.31),0.,10)
 verge(g,'GateSouth',(27.23,8.14),(38.57,9.61),.0,11)
 with g.group('Wayside_Orchard',folder='Groves',double=True):
  for side in [-1,1]:
   fence(g,23.51,3.87+side*2.27,29.2,4.06+side*2.52,.016,.69,'timber')
   for j in range(22):
    x=23.71+j*.58;z=4.12+side*r.uniform(2.17,3.15)+max(x-27,0.)*.07
    shrub(g,x,.015+max(x-26.,0.)*.018,z,r.uniform(.63,1.22),r.choice(['lupine','briar','daisy']))
  for j in range(53):
   x=r.uniform(-29.89,-11.97);z=r.uniform(18.32,24.)
   tree(g,x,-1.12,z,r.uniform(1.63,3.02),'wild',False,False,'adb19c')
  for j in range(57):
   x=r.uniform(8.7,36.);z=r.uniform(13.76,24.4)
   tree(g,x,-.69,z,r.uniform(1.94,3.64),'wild',False,False,'a4b099')
  for x,z,h,y in [(-29.77,-6.16,7.51,H),(26.63,-1.39,4.21,0.),(29.71,-1.82,5.53,0.),(30.91,10.68,2.92,.0),(27.88,-5.33,4.28,H)]:
   tree(g,x,y-.08,z,h,'wild',False,False)
  for i in range(44):
   z=r.uniform(13.,28.)
   x=r.uniform(8.2,12.5)
   shrub(g,x,-.68,z,r.uniform(.85,2.03),r.choice(['briar','lupine','fern']))
  for j in range(41):
   x=r.uniform(-20.61,-11.5);z=r.uniform(13.94,14.46)
   shrub(g,x,Q-.06,z,r.uniform(.59,1.22),r.choice(['briar','daisy','fern']))

def gorge_banks(g,low,H,T,T0,T1,W,E):
 r=g.r
 distant(g,low)
 foothills(g,'Quarry',1,lambda z:T if z<T1 else H,-22.,16.42)
 foothills(g,'Forest',-1,lambda z:H if z<T0 else low,-18.,14.8,True)
 def edge(x,z,h,b,a):
  t=-27.-x
  return low+.05*t,ramp(1.,2.29,abs(z-5.91+.11*t)+.14*sin(x+z)),a
 field(g,'WestTrail',-44.,T0,-27.,15.46,low,'trail',False,.61,'cbbda3',base=1.,custom=edge)
 verge(g,'FirBend',(-24.71,.43),(-31.76,2.15),low,7)
 verge(g,'FordEdge',(-24.39,8.81),(-32.02,9.71),low,8)
 verge(g,'FordSouth',(-24.72,11.93),(-16.73,12.46),low,8)
 verge(g,'FordSouth',(-10.53,12.42),(W-.42,12.81),low,7)
 verge(g,'ForestWest',(-23.79,-10.71),(-23.91,-.91),H,10,True)
 verge(g,'ForestEast',(24.56,-10.),(24.43,4.72),H,13,True)
 verge(g,'CourtEast',(23.11,-20.1),(23.34,-10.82),T,9,True)
 verge(g,'RavineSouth',(E+.24,5.26),(9.717,5.331),H,4)
 verge(g,'RavineSouth',(15.839,5.47),(24.37,5.76),H,8)
 with g.group('DeepBanks',folder='Ravine'):
  for j in range(26):
   for x,h in [(W,low),(E,H)]:
    z=11.71+j*.704
    rock(g,x+r.uniform(-.33,.33),-1.83,z,1.15,h+1.975+r.uniform(.07,.56),1.29,'939886',moss=.73)
    shrub(g,x+(.52 if x>0 else -.57),h,z,1.34,'briar')
  for j in range(83):
   x=r.uniform(E+.6,31.);z=r.uniform(7.2,19.41)
   if abs(x-13.1)<2.401:continue
   shrub(g,x,H,z,r.uniform(.91,1.73),r.choice(['lupine','fern','briar']))
 with g.group('Wayside_Cliff',folder='Groves',double=True):
  for i in range(31):
   x=r.uniform(-39.,-28.4);z=r.choice([r.uniform(.09,1.29),r.uniform(10.52,15.1)])
   tree(g,x,low+.05*(-27-x)-.07,z,r.uniform(2.93,5.7),'wild',False,False)
