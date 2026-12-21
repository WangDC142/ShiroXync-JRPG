"""Snowbell. A heated town huddles above its icebound river and the twin towers."""
from winter import *
def build():
 g=make('snow',81307,-4.26,(1.,18.),29.76,25.1,1.84);r=g.r;H=2.19;A=-16.39;B=-9.31
 g.info.update(vista=[.2,-7.26,23.46,6.08],vista_zoom=.484,toll=[.33,H+9.,-12.7])
 road(g,[(.44,29.),(1.,19.),(-.45,14.576),(.164,8.672),(.16,2.48),(.16,-5.03),(.16,-10.71)],2.11)
 road(g,[(-29.13,9.22),(-24.64,8.649),(-20.67,6.551),(-16.39,6.613),(-9.31,6.613),(-6.75,6.71),(-3.,7.95),(0.,8.21),(5.21,7.62),(10.05,6.53),(14.76,6.91),(21.15,6.232),(25.73,7.487),(29.4,8.88)],1.881)
 road(g,[(-29.07,-7.29),(-22.65,-7.37),(-16.39,-8.131),(-9.31,-8.131),(-4.76,-7.94),(.39,-7.363),(7.34,-7.94),(14.3,-7.76),(22.59,-7.213),(29.8,-8.19)],1.54)
 road(g,[(-21.84,6.78),(-22.986,1.54),(-22.98,-4.073),(-22.42,-8.28),(-22.06,-13.46)],1.386)
 road(g,[(21.12,6.73),(21.38,2.92),(21.46,-4.123),(22.49,-7.39),(22.12,-12.77)],1.592)
 road(g,[(14.42,6.796),(14.29,3.761)],1.673)
 road(g,[(.06,14.6),(5.632,15.22),(12.26,14.31),(19.248,15.16),(25.375,13.12),(28.71,8.67)],1.11)
 road(g,[(-5.372,6.97),(-4.713,3.969)],1.14)
 road(g,[(7.33,7.67),(6.453,3.443)],1.231)
 road(g,[(-21.62,6.63),(-24.74,12.41),(-29.44,15.68)],1.125)
 road(g,[(14.122,-7.68),(14.4,-13.41)],1.216)
 road(g,[(-26.57,-7.73),(-27.42,-12.93)],1.14)
 for name,x,width in [('Apse',.17,5.106),('West',-22.966,3.423),('East',21.468,3.649)]:
  stepway(g,name,x,-4.012,1.414,width,0.,H,False)
 # The river split precedes every land panel and all nav data.
 with palette(g,wall='granite',basalt='ivory',paving='rainset'):
  arch_bridge(g,A,B,0,6.613,3.874,.491,1.941,'Sleigh')
  arch_bridge(g,A,B,H,-8.131,3.491,.47,4.231,'Reliquary')
  for left,right,holes in [(-39,A,[(-22.966,3.423)]),(B,36.,[(.17,5.106),(21.468,3.649)])]:
   terrace_wall(g,left,right,-4.012,H,-.177,holes)
  for side,s in [(A,-1),(B,1)]:
   for z0,z1,y in [(-30,-4.011,H),(-4.011,34.,0)]:
    wall(g,'Cutwater',side,z0,side,z1,y,-2.481,True,False,False,.281)
 with g.group('Frozen_Spires',folder='Waterworks',double=True):
  g.flat(A-.112,-39.,B+.127,41.,-1.41,'floe','b9dcf4')
  for x in [A,B]:
   for j in range(78):
    zz=-29+j*.749;y=H if zz<-4.012 else 0;hz=r.uniform(.46,1.44)
    rock(g,x+r.uniform(-.41,.36),-1.646,zz,hz,hz*.703,.77,'a2c4d4',layers=2,mat='floe',moss=0)
    if min(abs(zz+8.13),abs(zz-6.613))<2.21:continue
    if j%2==0:
     xx=x+(.21 if x==A else -.21)
     g.cylinder(xx,y-r.uniform(.67,1.31),zz,.012,1.06,'floe',ICE,.167,6)
     rock(g,x,y-.157,zz,.624,r.uniform(.29,.74),.83,'dfebf5',layers=2,mat='powder',moss=0.)
  for zz in [3.341,1.19,-.39,-15.65,13.2,17.19,-12.64]:
   xx=r.uniform(A+1.,B-1.)
   rock(g,xx,-1.497,zz,1.24,.256,.731,'deeefa',mat='powder',layers=2,moss=.0)
  for j in range(24):
   xx=r.uniform(A+1.43,B-1.33)
   g.cylinder(xx,-1.546,r.uniform(-22.82,-20.2),r.uniform(.33,.712),r.uniform(2.13,5.37),'floe','c8dcec',.164,7)
 cathedral(g,.15,H,-11.75)
 furnace(g,14.337,0.,-.44)
 winter_garden(g,-23.9,H,-16.15)
 for i,(x,y,z,w,d,h,a) in enumerate([(-5.646,0,-.017,4.741,4.238,3.785,.006),(6.425,0,.081,4.73,4.249,3.38,-.068),(27.315,0,-.107,6.245,4.651,5.122,-.108),(-28.13,0,.012,5.426,4.42,3.693,.176),(13.84,H,-16.221,6.109,4.382,4.921,.126),(21.888,H,-16.42,4.96,4.577,3.761,-.099),(28.07,H,-13.846,4.921,4.063,3.494,-.205),(-29.937,H,-15.151,4.17,3.916,4.266,.198),(26.85,0,17.391,5.752,4.466,3.39,-.163),(-28.632,0,12.296,4.767,3.781,3.42,.213)]):
  if i==1:watch_inn(g,x,y,z,w,d,h,a)
  elif i in [0,2,4,9]:clockworks(g,x,y,z,w,d,h,a,i)
  else:cottage_north(g,'Clockmakers'+str(i),x,y,z,w,d,h,a,i)
 for i,(x,z) in enumerate([(-34.72,-19.48),(-28.23,-24.82),(-20.71,-24.49),(10.661,-26.07),(17.96,-24.667),(25.56,-23.75),(33.55,-21.52),(35.92,-9.111),(35.46,2.54),(-36.16,-4.72)]):
  cottage_north(g,'Slope',x,H+1.47 if z<-8 else .24,z,5.8,4.75,4.02,r.uniform(-.22,.23),i,False)
 with g.group('Iron_ThermalMains',folder='Foundry'):
  # Supply and return are exposed by the north parapet but do not cross any stair or doorway.
  for yy in [.66,1.14]:
   pipe(g,[(17.551,.74,-.968),(18.09,yy,-1.492),(18.096,yy,-3.378),(19.039,yy,-3.444)],.196,'df966b')
   for left,right in [(-38.,-25.16),(-20.891,-16.62),(-9.12,-2.86),(3.22,19.14),(23.77,37.)]:
    pipe(g,[(left,yy,-3.58),(right,yy,-3.58)],.163,'eca875')
    for k in range(ceil((right-left)/1.8)):
     x=left+k*1.8
     g.pole((x-.041,yy,-3.58),(x+.059,yy,-3.58),.206,.206,'metal','787b76',10)
  for x,z in [(-6.22,-4.32),(10.32,-4.51),(23.616,-4.632),(-26.51,-4.7)]:
   g.block(x,z,.824,.71)
   g.cylinder(x,H-.12,z,.354,1.891,'copper','de966a',sides=10)
   g.cylinder(x,H+1.66,z,.491,.128,'metal','a7a289')
   g.card('pressure',x,H+.652,z+.41,.544,.526)
   g.info['smoke'].append([x,H+1.84,z,.31])
  for xx,y,zz,sign in [(-2.907,0,1.936,1),(3.142,0,1.914,-1),(-2.928,H,-4.47,1),(3.174,H,-4.47,-1),(-23.96,0,4.42,1),(19.221,0,2.61,1),(-16.83,0,4.32,1),(-8.901,0,4.341,1),(-16.77,H,-5.88,1),(-8.86,H,-5.847,1),(2.715,0,14.97,-1),(-2.36,0,14.39,1)]:
   lamp(g,xx,y,zz,sign)
   g.box(xx,y+2.707,zz,.802,.091,.158,'powder',ICE)
  for xx,y,a,b in [(A-.168,H,-17.81,-10.1),(B+.179,H,-17.81,-10.1),(A-.168,0,-3.54,4.28),(B+.179,0,-3.53,4.27),(A-.168,0,8.872,21.36),(B+.179,0,8.872,21.36)]:
   fence(g,xx,a,xx,b,y,.811,'stone')
  for a,b in [(-31.2,-25.24),(-20.98,-16.81),(-8.86,-2.758),(3.216,19.14),(23.73,31.81)]:
   fence(g,a,-4.381,b,-4.381,H,.798,'stone')
  for point_x,point_z in [(-5.18,-8.826),(5.576,-8.826),(10.49,4.148),(-19.55,13.656),(22.53,10.52)]:bench(g,point_x,H if point_z<0 else 0.,point_z,.076)
 # The outdoor rink is lower than the bridges and never masquerades as a street.
 for i,(left,right,j,k) in enumerate([(-39.,A,-32.2,A),(B,39.,B,32.414)]):
  for high,z0,z1,y in [(True,-31.,-4.012,H),(False,-4.012,35.,0)]:
   nav=(j,max(z0,-21.58),k,min(z1,21.525))
   ground(g,'Rime'+str(i)+str(high),(left,z0,right,z1),y,'snowpath','c3ccd9',nav,.028,.613)
   scatter_bank(g,nav,y,397,'snow',.503,scale=.924)
   with g.group('Drifts',folder='Terrain',double=True):
    for j2 in range(124):
     xx=r.uniform(nav[0],nav[2]);zz=r.uniform(nav[1],nav[3])
     if g.closest(xx,zz)<.86 or any(abs(xx-a)<h+.66 and abs(zz-b)<d+.93 for a,b,h,d,_ in g.info['blocks']):continue
     rock(g,xx,y-.163,zz,r.uniform(.52,1.56),r.uniform(.226,.54),r.uniform(.5,1.09),'e6f0fd',layers=2,mat='powder',moss=.0)
 grove(g,'BellSpruce',[(-30.8,0,4.49,5.142,'snowfir'),(-18.95,0,1.131,6.6,'snowfir'),(-18.18,0,15.32,4.59,'snowfir'),(-6.36,0,13.276,4.26,'snowfir'),(18.75,0,11.647,3.216,'snowfir'),(31.33,0,12.286,5.11,'snowfir'),(-7.879,H,-12.43,4.934,'snowfir'),(9.257,H,-11.46,4.231,'snowfir'),(18.339,H,-12.76,5.11,'snowfir'),(-17.997,H,-16.17,5.932,'snowfir'),(31.662,H,-9.73,5.664,'snowfir')],'snow')
 for box,y in [((-32.91,-22.,A,-22.),H),((B,-22.,32.91,-22.),H),((-32.61,21.9,A,21.9),0.),((B,21.9,33.,21.9),0.),((-32.82,-21.1,-32.82,-4.),H),((33.,-21.1,33.,-4.),H),((-32.8,-3.9,-32.8,21.8),0.),((33.,-4.,33.,21.8),0.)]:
  border(g,box,y,'snow',[(.852,22.,3.653)],1.362)
 forest(g,'NorthPastures',(-39.,-33.42,37.,-22.63),H,79,'snow',(5.,10.6),gap=2.1)
 for lo,hi in [(-36.,-16.4),(-8.81,36.)]:forest(g,'BelowTheFalls',(lo,22.04,hi,31.),0,58,'snow',(2.45,5.32),[(.9,22.,4.639)],avoid=1.145,gap=1.462)
 backdrop(g,'snow',-3.3,-30.51,31.,-39.,39.)
 gate(g,'mist',.937,0,20.954,'S',3.97,True,'准备穿过山下的永雾林吗？')
 person(g,'snow_priest','scholar','调钟师 · 伊莱',-2.331,-10.14,H,['冬日庆典的最后一夜，六座钟楼同时慢了一拍。','从那一拍起，镇上的钟走过了两年零四十天。季节却留在原地。'])
 person(g,'snow_hearth','keeper','炉心技师 · 洛娅',17.165,4.47,0,['「小太阳」把热水送进四条铜管。你能听见它们的心跳吗？','最细的那条通到温室。哪怕车间停机，幼苗也得活着。'],'left')
 person(g,'snow_garden','weaver','守苗人 · 叶琳',-22.163,-12.107,H,'泥土松动了。再添一桶融雪，明早就能发芽。')
 person(g,'snow_tinker','burgher','发条商 · 佩尔',-5.155,4.231,0,'路远，带些耐冻的药草吧。','front',1.6,'trade')
 person(g,'snow_kid','page','帕克',-18.43,7.912,0,'爷爷说，以前桥底下有会动的水。那上面还能走船呢！','left',1.14)
 person(g,'snow_post','guard','热管巡检',22.971,-5.86,H,'烟囱没冒烟也别慌。东边三家接的是地炉的管子。')
 visit(g,'snow_bell','stone',.18,H,-11.192,'长夜大教堂',['积雪压弯了钟绳，几片冰晶落在你的手心。','要为还在路上的人敲响报时钟吗？'],'ring')
 visit(g,'snow_condensation','post',-24.104,H,-13.487,'暖水温室',['门上结的是水珠。隔着两层玻璃，能看见一排嫩绿色的蚕豆芽。','每只花盆上都贴着一张旧钟表店的修理单，写的却是移栽的日期。'])
 visit(g,'snow_sun','stone',14.337,0,3.056,'魔力供暖炉「小太阳」','检修札记上写着一排姓名。最后一行只有一枚小手印，旁边写着「负责送热汤」。')
 visit(g,'snow_bed','inn',6.317,0,2.662,'停摆的怀表','一楼有一间靠炉子的空房。要在这里歇一晚吗？','shelter')
 stash(g,'snow_seed',-30.034,0,17.406,'温室花种',78)
 stash(g,'snow_gear',29.332,H,-7.577,'银质擒纵轮',96)
 point(g,'snow_minster','长夜大教堂',.15,-13.97,H,'bell',0,-38)
 point(g,'snow_glasshouse','暖水温室',-23.9,-16.74,H,'point',0,-30)
 point(g,'snow_sun','小太阳',14.34,1.64,0,'mill',-6,-41)
 point(g,'snow_clock','修表街',-26.61,5.88)
 point(g,'snow_river','封冻河',-12.87,12.79)
 check(g)
if __name__=='__main__':build()
