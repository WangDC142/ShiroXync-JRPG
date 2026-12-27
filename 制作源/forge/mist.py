"""The forest exhales. Old aqueduct, winding wet trail, shattered piers and guide fires."""
from province import *

def aqueduct(g,x0,x1,z,base,top,num):
 with g.group('Pilgrim_Aqueduct',folder='Ruins',double=True):
  gap=(x1-x0)/num
  for i in range(num+1):
   x=x0+gap*i;h=top-base
   g.box(x,base+h*.5,z,1.17,h,1.483,'ivory','9baf9e')
   g.block(x,z,1.36,1.57)
   for yy,b in [(base+.21,1.76),(base+1.12,1.43),(top-2.38,1.54),(top-.51,1.678)]:
    g.box(x,yy,z,b,.305,b+.182,'basalt','a8b1a3')
   g.card('heartvine',x-.12,top-2.6,z+.963,1.14,2.1,'8c9c89')
   if i==num:break
   g.box(x+gap*.5,top-.121,z,gap+.033,.594,1.871,'wall','abbbb3')
   for sign in [-1,1]:
    zz=z+sign*.826
    g.box(x+gap*.5,top+.27,zz,gap,.292,.182,'basalt','bfc7b9')
    def at(t,w):return (x+gap*.5+(gap*.5-.533+w)*cos(t),top-2.45+(1.776+w)*sin(t),zz)
    for j in range(14):
     a=pi*j/14;b=pi*(j+1)/14
     g.face([at(a,0.),at(a,.44),at(b,.44),at(b,0.)],'ivory',ramp(.0,1.,.59+.03*(j%3)))
     g.face([at(a,.44),(at(a,.44)[0],top-.36,zz),(at(b,.44)[0],top-.36,zz),at(b,.44)],'wall','8e9f98')
    if sign==1:
     for j in range(5):
      xx=x+(j+.4)*gap/5;h1=g.r.uniform(.461,1.573)
      g.card('ivy',xx,top+.12-h1,zz+.147,.94,h1,'829d81',lean=.047)
def headwater(g,H):
 # The creek begins in a broken rock basin among the abandoned aqueduct piers.
 # Split the falls at a rib of mossy stone. Three different depths keep the
 # distant bridge readable when the camera is centred on the nearer crossing.
 keep=g.r
 g.r=random.Random(69371);r=g.r
 with g.group('Glacial_Cleft',folder='Ravine',double=True):
  for row in range(2):
   for i in range(11):
    x=-9.01+i*1.808+r.uniform(-.65,.45)
    z=-26.141-row*3.361+r.uniform(-1.11,.11)
    h=6.633+row*4.94+abs(x)*.319+r.uniform(-1.13,1.56)
    rock(g,x,-2.793,z,r.uniform(1.093,2.343),h,r.uniform(1.55,2.806),'778c86',layers=4,moss=.84)
  g.box(-.571,.271,-24.352,6.474,5.441,2.512,'schist','77978f')
  for s in (-1,1):
   for idx in range(9):
    d=-24.043+idx*1.021
    a=.281+s*(3.551+idx*.114)+r.uniform(-.32,.37)
    height=(7.32 if idx<3 else 4.471)-.338*idx+r.uniform(-.327,.743)
    rock(g,a,-2.448,d,r.uniform(1.217,2.411),height,1.567,'6e8579',layers=4,moss=.864)
    if idx<3:
     g.card('heartvine',a,1.613,d+.972,1.479,height-3.802,'819b84')
     shrub(g,a+.174,height-2.714,d,1.334,'fiddle')
  for x,y,z,u,v,w in [(-.017,-2.627,-23.763,.733,6.417,1.722),(-3.472,-2.758,-21.93,1.812,5.517,1.292),(2.71,-2.671,-22.76,.83,4.895,1.618),(-.601,-2.571,-20.451,1.084,1.762,1.046),(1.232,-2.661,-21.911,.864,.973,.719),(1.926,-2.483,-19.185,.812,1.059,.89),(-1.742,-2.621,-17.392,.843,.925,.739)]:
   rock(g,x,y,z,u,v,w,'78968c',layers=3,moss=.817)
  for i in range(17):
   t=r.uniform(0,tau)
   x=sin(t)*r.uniform(1.54,3.862);z=-20.181+cos(t)*2.686
   if abs(x)<1.24 or z<-21.:continue
   rock(g,x,-2.474,z,.473,r.uniform(.37,.91),.329,'829a88',layers=2,moss=.68)
  for x,y,z,h in [(-5.317,1.695,-21.873,8.763),(-3.58,3.921,-25.42,6.28),(.291,3.177,-26.01,5.71),(3.29,3.419,-25.73,8.227),(5.483,1.342,-23.62,9.54)]:
   g.card('lichenfir' if x<1.47 else 'snowfir',x,y,z,.709*h,h,'aeccc0',lean=.716)
  g.card('heartvine',-.141,1.918,-22.463,1.613,1.705,'bbccb8')
  for j in range(6):
   t=j/5.
   g.card('fiddle',-3.01+t*5.531,2.93,-22.95,.667,1.11,'99b8a5')
 cascade(g,'LaceFall',-1.368,-2.32,-22.954,1.711,5.335)
 cascade(g,'SplitFall',1.321,-2.32,-23.094,1.934,5.471)
 # Narrow rime slivers on the oldest stones above the snow road.
 with g.group('Frostline',folder='Ruins',double=True):
  for n in range(39):
   x=r.uniform(15.25,25.34);z=r.uniform(-29.168,-21.961)
   if g.closest(x,z)<.39:continue
   shrub(g,x,H-.04,z,r.uniform(.56,1.31),r.choice(['rime','rime','holly']))
  for x,z,h in [(15.881,-27.08,6.71),(23.329,-25.272,6.632),(16.027,-24.381,5.632),(22.853,-28.639,9.013)]:
   g.card('snowfir',x,H-.051,z,h*.683,h,'cadaec',lean=.541)
 g.r=keep

def build():
 g=make('mist',13091,-2.32,(-19.37,19.),26.72,24.34,1.6);r=g.r;H=1.716
 # The broken aqueduct carries snowmelt. Most of the eastern ravine is below the mist layer.
 road(g,[(-20.13,28.4),(-19.48,19.3),(-17.7,14.71),(-18.67,10.23),(-15.62,6.22),(-12.3,4.41),(-7.46,4.386),(-4.777,2.626),(-3.71,1.3),(4.97,1.3),(8.62,.44),(12.72,-2.33),(12.66,-7.435),(14.01,-10.771),(19.41,-13.22),(20.979,-15.832),(20.07,-20.36),(20.51,-28.1)],1.54)
 road(g,[(-18.669,10.1),(-22.32,5.584),(-24.62,1.75),(-24.15,-4.61),(-21.671,-9.23),(-18.54,-10.73),(-14.28,-10.27),(-8.062,-13.3),(-4.171,-14.1),(4.87,-14.1),(10.28,-12.81),(14.032,-10.79)],1.265)
 road(g,[(-12.31,4.37),(-10.19,.43),(-10.052,-5.154),(-13.96,-10.46)],1.119)
 road(g,[(7.77,.69),(12.76,3.72),(15.77,6.56),(21.59,6.1),(24.19,3.142),(24.12,-.43)],1.188)
 road(g,[(-20.65,-9.482),(-23.96,-14.46),(-28.479,-16.06)],.971)
 road(g,[(20.89,-15.87),(26.6,-14.14),(29.218,-10.32)],1.042)
 road(g,[(-17.91,14.86),(-13.07,16.391),(-7.213,14.521)],1.06)
 for name,x in [('Old',-24.24),('Pilgrim',-10.084),('Trail',12.661)]:
  stepway(g,name,x,-6.89,-2.284,3.173 if x<0 else 3.701,0,H,True)
 timber_bridge(g,-4.57,5.12,1.293,3.561,0,.55,'Raven',True)
 arch_bridge(g,-4.57,5.12,H,-14.118,3.306,.596,4.242,'Juniper')
 for s,left,right,hs in [(0,-39,-4.57,[(-24.24,3.173),(-10.084,3.173)]),(1,5.12,39.,[(12.661,3.701)])]:
  v0=left if s else -30.94;v1=right if not s else 31.11
  terrace_wall(g,left,right,-6.89,H,-.25,hs,False)
  for i,(z0,z1,y) in enumerate([(-31.,-6.89,H),(-6.89,29.,0)]):
   rect=(left,z0,right,z1)
   nav=(v0,max(z0,-21.736),v1,min(z1,21.72))
   patch(g,'Spruce'+str(i+s*2),rect,y,'pinepath','bdc6b9',4.427,'schist',nav)
 headwater(g,H)
 stream(g,'ColdThread',-4.57,5.12,-37,48,-2.32,tint1='96aec0')
 for x in [-4.37,4.91]:
  border(g,(x,-28.8,x,25.71),-2.11,'fir',m=1.45)
  for z0,z1,y in [(-25,-15.994,H),(-12.125,-6.97,H),(-6.38,-.941,0),(3.35,18.79,0)]:
   with g.group('Ravine_Railings',folder='Ravine'):
    xx=x+(-.34 if x<0 else .34)
    fence(g,xx,z0,xx,z1,y,.68,'rope')
 # The line of the arches winds back into the monumental conifers.
 aqueduct(g,-30.,-5.2,-18.65,H,7.285,4)
 aqueduct(g,6.11,16.41,-18.65,H,7.285,2)
 aqueduct(g,24.25,34.95,-18.65,H,7.285,2)
 old_arch(g,-17.91,0,11.673,.11,True)
 old_arch(g,20.1,H,-18.85,-.012)
 for x,y,z in [(-21.18,0,16.46),(-16.02,0,8.765),(-12.39,0,6.34),(-6.21,0,2.25),(7.22,0,-.88),(10.54,0,-2.16),(14.732,H,-7.277),(17.394,H,-14.264),(22.44,H,-15.721),(-14.36,H,-12.424),(-27.02,0,1.879),(-5.276,H,-12.26)]:
  ward(g,'FogLamp',x,y,z,.864,'547c74')
 # Dense trunks are positioned outside the paths before the low ferns are sown.
 keep=[(-24.24,-4.127,3.93),(-10.08,-4.1,3.55),(12.66,-4.33,3.93),(-27.73,-15.73,2.56),(28.35,-10.81,2.51),(24.28,.1,2.11),(-7.67,14.767,2.71),(-17.62,4.69,1.84)]
 for i,(a,b,c,d,y,n) in enumerate([(-30,-20.88,-5.66,-7.5,H,36),(6.16,-21.,30.72,-7.53,H,35),(-30.75,-6.12,-5.61,20.66,0,64),(6.16,-6.,30.3,20.74,0,63)]):
  rural(g,'MourningPines'+str(i),(a,b,c,d),y,'fir',n,1.03,keep,heights=(4.2,8.87))
  scatter_bank(g,(a,b,c,d),y,738,'fir',.14,keep,1.18)
 for box,h,skip in [((-31.,-22.,-4.63,-22.),H,[]),((5.24,-22,31,-22),H,[(20,-22,3.5)]),((-31,-22,-31,-6.89),H,[]),((31,-22,31,-6.89),H,[]),((-31,-6.89,-31,22.),0,[]),((31,-6.89,31,22.),0,[]),((-31,22.,-4.63,22.),0,[(-19.48,22.,3.5)]),((5.16,21.78,31.,21.78),0,[])]:
  border(g,box,h,'fir',skip,1.271)
 for s in [-1,1]:
  forest(g,'DeepWood',(-38. if s<0 else 6.,-30,-5.23 if s<0 else 38.,-21.847),H,112,'fir',(5.27,11.7),[(20.21,-24.11,3.288)],gap=1.576)
  forest(g,'FarWood',(-38. if s<0 else 6.,21.834,-5.188 if s<0 else 38.,28.1),0,89,'fir',(2.7,5.64),[(-19.4,22.,4.35)],gap=1.2)
 backdrop(g,'fir',-3.2,-27.,26.,-36,36,[(20,-27,4.8)])
 with g.group('LostObservatory',folder='Ruins',double=True):
  for x,z,h in [(22.466,1.186,1.684),(26.28,.716,2.31),(25.37,-1.39,.81),(26.57,-3.67,3.9),(22.492,-2.79,2.02)]:
   g.cylinder(x,0,z,.521,h,'ivory','909d8c',.466,sides=8)
   g.cylinder(x,h-.071,z,.675,.269,'wall','9dada1',sides=8)
   g.block(x,z,1.07,1.05)
   g.card('heartvine',x,h-.868,z+.601,.992,1.057)
  bench(g,-27.32,H,-11.22,.13)
  signpost(g,-19.931,0,8.26,.08)
  for a,b in [(-11.86,-8.02),(-16.9,-12.76),(-24.648,-11.588),(19.33,-10.7),(26.29,-12.66)]:shrub(g,a,H,b,1.56,'mushroom')
 gate(g,'col',-19.61,0,21.156,'S',3.692)
 gate(g,'snow',20.144,H,-21.157,'N',3.38,False,'穿过覆霜的门廊，去听北境的钟声？')
 person(g,'mist_whistle','guard','引路人 · 伊萨',-16.313,5.1,0,['雾是两年前从沟里升起来的。再也没散过。','桥那头的苍蓝色灯，一直通到雪线。看不清就听听我的哨音。'])
 visit(g,'mist_junction','post',-19.931,0,8.26,'面向山口的刻字','东边的吊桥较近。西边从废水道下穿过，可抵达北面的石桥。')
 visit(g,'mist_stone','stone',-16.88,H,-17.962,'石渠残文','「让冰水自行下山，别等山下的孩子上来挑水。」')
 stash(g,'mist_chime',-27.883,H,-15.77,'苔纹护镜',62)
 stash(g,'mist_blue',24.331,0,-.259,'雾灯芯',81)
 stash(g,'mist_spruce',-7.86,0,14.787,'松脂火绒',49)
 foe(g,'mist_wolf','wolf','青苔覆甲的孤狼',15.817,0,5.07,1.66,['wolf','mantis'],'一道冷光从雾里慢慢亮起。狼背上的铜管结满了霜。',86)
 foe(g,'mist_moth','gargoyle','石渠的守望者',-22.8,H,-14.12,1.93,['gargoyle'],'它的翅膀上刻着水流的方向，已经认不出行人了。',69)
 point(g,'mist_gate','霜门',20.061,-18.37,H,'point',-59,24)
 point(g,'mist_brook','雾溪吊桥',.27,1.31,0,'pier')
 point(g,'mist_arc','旧引水渠',-16.88,-18.41,H)
 point(g,'mist_veil','沉钟遗址',24.196,.932)
 check(g)
if __name__=='__main__':build()
