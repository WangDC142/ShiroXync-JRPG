"""The northern saddle. A switchback trail crosses the high winch used by the coal trains."""
from province import *
def gantry(g,x,y,z,span=1.):
 with g.at(x,y,z),g.group('Highline_Pylon',folder='Cableway',double=True):
  for s in [-1,1]:
   g.block(1.072*s,0,.821,.91)
   g.box(1.072*s,.46,0,.82,.93,.836,'basalt','afa899')
   g.beam((1.072*s,.44,0),(.53*s,6.023,0),.36,.378,'oak','987c65')
   g.beam((1.02*s,1.059,.073),(-.746*s,3.42,.085),.136,.14,'metal','ac946a')
   g.beam((.73*s,3.47,.087),(-.48*s,5.873,.09),.147,.14,'oak','998067')
   for h in [1.062,3.493,5.93]:
    g.box(0,h,0,2.741-.155*h,.161,.571,'oak','99785c')
   g.beam((.61*s,4.94,0),(1.71*s,6.03,0),.169,.152,'oak','a18867')
   g.card('cog',s*.84,5.807,.369,.98,.97)
  g.box(0,6.078,0,4.31,.33,.6,'rivets','aa957a')
  g.box(0,6.35,0,4.51,.19,.753,'powder','ecf2f9')
  g.card('pressure',0,3.517,.344,1.14,1.14)
  g.card('standard',0,1.694,.321,.88,1.57)
def aerial(g):
 pylons=[(-40.9,2.06,-8.32),(-22.5,2.06,-7.42),(-4.41,2.06,-9.23),(11.91,4.11,-13.63),(29.31,4.11,-17.64),(43.8,6.,-21.)]
 for x,y,z in pylons:gantry(g,x,y,z)
 with g.group('Highline_Cable',folder='Cableway',double=True):
  for i,(p,q) in enumerate(zip(pylons,pylons[1:])):
   def node(t,d):
    return (mix(p[0],q[0],t),mix(p[1],q[1],t)+6.487-.851*sin(t*pi),mix(p[2],q[2],t)+d)
   for side in [-1,1]:
    for n in range(22):g.beam(node(n/22.,side*.31),node((n+1)/22.,side*.31),.043,.044,'metal','5e584c')
   if i in [1,2,3]:
    # One loaded trolley shuttles between adjacent receiving stages. The
    # suspension point samples the exact same 22 chords as the steel cable.
    phase={1:2.497,2:3.821,3:1.165}[i]
    speed=.196+.008*i
    near=.138
    start=.5+(.5-near)*cos(phase)
    route=[node(k/22.,0.) for k in range(23)]
    x,y,z=node(start,0.)
    with g.at(x,y,z),g.group('Highline_Skip',role='skip',folder='Cableway',double=True,wire=route,near=near,phase=phase,speed=speed):
     for s in [-1,1]:
      g.beam((0,.045,s*.291),(0,-1.19,s*.561),.078,.078,'metal','897459')
      g.pole((0,-.013,s*.243),(0,-.013,s*.432),.113,.113,'metal','926d40',9)
      g.card('cog',0,-.121,s*.462,.277,.277)
      g.pole((-.124,.0,s*.307),(.124,.0,s*.307),.051,.051,'metal','dcaf66',7)
      g.beam((-.724,-1.51,s*.53),(0,-1.,s*.48),.089,.086,'metal','9d875f')
      g.beam((.724,-1.51,s*.53),(0,-1.,s*.48),.089,.086,'metal','9d875f')
     g.box(0,-1.683,0,1.726,.682,.971,'rivets','b6704e')
     for h in [-1.99,-1.39]:g.box(0,h,0,1.87,.113,1.1,'metal','635f55')
     for s in [-1,1]:
      g.box(.694*s,-1.673,.539,.084,.622,.073,'metal','d2a063')
     g.box(0,-1.707,.526,.843,.222,.065,'sackcloth','e4cba1')
     for j in range(7):rock(g,g.r.uniform(-.66,.66),-1.433,g.r.uniform(-.281,.281),.394,.46,.283,'54555d',layers=2,moss=.0)
def build():
 g=make('col',61159,-4.16,(-9.3,18.62),27.7,26.93,1.742);r=g.r;H=2.06;T=4.11
 road(g,[(-10.12,27.8),(-9.3,19.84),(-9.7,15.5),(-7.33,12.3),(-2.86,11.72),(3.61,12.17),(8.54,9.3),(8.69,3.14),(7.85,1.213),(5.266,-1.53),(-.78,-2.39),(-5.62,-1.74),(-12.1,-3.81),(-18.56,-4.36),(-25.6,-2.88),(-40.5,-2.91)],1.735)
 road(g,[(-13.52,-3.79),(-12.54,-7.04),(-12.277,-11.82),(-9.34,-14.36),(-5.17,-15.14),(.72,-15.61),(5.13,-18.08),(4.96,-28.3)],1.657)
 road(g,[(5.981,-.356),(13.554,-1.872),(19.81,-4.17),(20.73,-8.96),(20.42,-13.391),(17.21,-16.77),(9.9,-18.44),(5.12,-18.1)],1.277)
 road(g,[(-9.52,15.683),(-16.81,13.96),(-22.58,15.87),(-26.95,14.3)],1.124)
 road(g,[(8.12,10.22),(16.17,11.79),(23.824,11.78),(27.92,8.39)],1.228)
 road(g,[(-12.19,-11.41),(-20.73,-13.86),(-26.12,-13.51)],1.063)
 stepway(g,'CoalSlope',8.55,3.,8.23,3.552,0,H,False)
 stepway(g,'North',-12.31,-11.49,-6.87,3.64,H,T,True)
 stepway(g,'Winch',20.54,-11.49,-6.87,3.31,H,T,False)
 terrace_wall(g,-36,35,3.,H,-.54,[(8.55,3.552)],False)
 terrace_wall(g,-36,34,-11.49,T,H-.51,[(-12.31,3.64),(20.54,3.31)],False)
 aerial(g)
 cottage(g,'Relay',-28.38,H,-8.292,5.35,4.54,3.58,2.66,.084,True,4,'tankard')
 with palette(g,slate='tileice',tile='tileice',daisy='rime',ivy='holly'):
  cottage(g,'TollHouse',-3.97,T,-20.21,5.12,4.528,3.65,2.67,.118,False,3)
 old_arch(g,5.075,T,-19.52,-.028)
 gateway(g,-30.18,H,-2.986)
 ward(g,'North',2.82,T,-17.18,1.13)
 ward(g,'South',-7.44,0,15.13,1.037)
 ward(g,'West',-26.2,H,-.694,.87)
 with g.group('Windbreak',folder='Roads'):
  for a,b,c,d,y in [(-26.89,2.59,6.366,2.59,H),(10.683,2.62,27.43,2.62,H),(-24.19,-11.875,-14.523,-11.875,T),(-10.3,-11.881,9.81,-11.881,T),(13.5,-11.84,18.45,-11.84,T),(22.643,-11.92,27.51,-11.92,T),(-15.31,16.431,-11.738,17.54,0.)]:
   fence(g,a,b,c,d,y,.773,'rope')
  for xx,yy,zz in [(6.361,0,8.457),(10.631,0,8.477),(-14.42,H,-6.66),(-10.12,H,-6.613),(22.48,H,-6.57),(18.5,H,-6.58)]:lamp(g,xx,yy,zz,1,False)
  signpost(g,-10.01,H,-4.652)
  bench(g,-15.763,H,-6.663,.041)
  barrel(g,-25.487,H,-5.371,.81,True)
 # Keep the snowline sharply legible, below it the last two honey-coloured maples survive.
 for name,box,y,paint,nav,tone in [
  ('CopperStep',(-37,3,37,29.),0,'trail',(-30.1,3.,30.23,21.71),'d5c9b7'),
  ('OldTariff',(-44,-11.49,37.,3.),H,'pinepath',(-32.91,-11.49,30.23,3.),'d3cabb'),
  ('SnowLine',(-37,-29.7,37,-11.49),T,'snowpath',(-30.1,-21.81,30.23,-11.49),'dbe6f2')]:
  ground(g,name,box,y,paint,tone,nav,unit=.63)
  extra=[(8.55,5.62,3.92),(-12.31,-9.14,3.63),(20.54,-9.13,3.23),(-26.48,14.,2.81),(27.22,8.9,3.22),(-26.23,-13.61,2.377)]
  if y:
   # Keep spruce tops and crossing branches out of each carriage envelope.
   for p,q in zip([(-22.5,-7.42),(-4.41,-9.23),(11.91,-13.63)],[(-4.41,-9.23),(11.91,-13.63),(29.31,-17.64)]):
    extra.extend([(mix(p[0],q[0],n/8.),mix(p[1],q[1],n/8.),2.114) for n in range(9)])
  rural(g,name,nav,y,'snow' if y==T else 'fir',17 if y==H else 21,2.18,extra,heights=(3.71,6.38) if y else (2.678,5.188))
  scatter_bank(g,nav,y,496,'snow' if y==T else 'fir',.18,extra)
 for box,h,m,style,keep in [((-31,21.61,31,21.61),0,1.61,'fir',[(-9.47,21.61,3.)]),((-31.,3.106,-31.,21.1),0,1.72,'fir',[]),((30.53,3.22,30.53,21),0,1.79,'fir',[]),((-32.99,-10.92,-32.99,2.81),H,1.66,'fir',[(-32.99,-2.91,3.63)]),((30.5,-10.62,30.5,2.82),H,1.67,'snow',[]),((-31,-22.347,31,-22.347),T,1.697,'snow',[(5.01,-22.34,3.64)]),((-30.12,-21.67,-30.12,-11.96),T,1.811,'snow',[]),((30.24,-21.67,30.24,-11.82),T,1.715,'snow',[])]:
  border(g,box,h,style,keep,m,taller=(h==T))
 forest(g,'ColdFront',(-33,-30.14,34,-22.71),T,67,'snow',(5.,10.6),[(5,-23,5.)],avoid=1.01,gap=1.7)
 forest(g,'Beeches',(-32,22.1,32,29),0,65,'fir',(2.17,4.58),[(-9.23,22.6,3.33)])
 backdrop(g,'snow',-.71,-26,25,-38,37,[(5.,-28,4.7),(-38,-3,4.8)])
 gate(g,'lake',-9.36,0,21.04,'S',3.55)
 gate(g,'mist',4.947,T,-21.21,'N',3.39,False,'山那边起雾了。沿青灯进入雾松林道？')
 gate(g,'levee',-32.23,H,-2.948,'W',3.483,False)
 person(g,'col_wagon','burgher','炭商 · 岳叔',-17.44,-5.927,H,['矿篓往北送炭，空篓往回带信。','你看脚下的雪线，又比上个月低了两丈。'])
 person(g,'col_ward','guard','山口哨兵',2.886,-16.13,T,'北边常年起雾。两盏灯同时看不清时，就停下来听水声。')
 visit(g,'col_stone','post',-10.01,H,-4.652,'三岔口','西去潮痕海堤，向南返回镜湖乡。翻过雪线便是雾松林道。')
 visit(g,'col_inn','inn',-28.11,H,-5.86,'夹山驿','煤篓走到半山腰还得歇一歇呢。进来烤烤手？','shelter')
 stash(g,'col_slate',-26.21,T,-13.593,'旧运煤牌',63)
 stash(g,'col_ash',-26.71,0,14.41,'铜叶罗盘',49)
 foe(g,'col_guardian','gargoyle','失控的山路石像',25.68,0,10.16,1.965,['gargoyle','mantis'],'路石缓缓抬起头，破裂的铜线喷出几粒火星。',74)
 point(g,'col_winch','煤索驿',-21.85,-7.06,H,'mill')
 point(g,'col_marker','雪线石门',5.07,-18.73,T,'point',-76,27)
 point(g,'col_view','南坡望台',18.11,11.63)
 check(g)
if __name__=='__main__':build()
