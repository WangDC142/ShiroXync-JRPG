"""Goosefall Trail. A shallow oxbow, two terraces, the falls and an old pilgrim way."""
from crossings import *

def build():
 g=World('passage',894543);r=g.r
 W=-3.567;E=5.616;low=.095;H=2.346;T=4.605;T0=-.541;T1=-10.123;water=-1.43
 g.info.update(title='望雁古道',subtitle='白榆河谷',water=water,spawn=[-20.167,5.654],bounds=[-23.51,-19.68,23.7,11.34],camera=[26.65,25.8,2.86])
 g.path([[-23.47,5.87],[-20.71,5.646],[-17.905,5.33],[-15.447,6.673],[-13.539,6.759],[-11.19,5.29],[-11.034,3.159],[-10.977,-1.22],[-10.032,-3.202],[-7.455,-3.43],[-3.64,-3.512],[5.528,-3.512],[9.471,-3.224],[11.725,-4.104],[12.862,-6.426],[12.81,-10.278],[12.68,-14.199],[13.202,-17.038]],1.351)
 g.path([[-12.196,6.06],[-9.686,5.381],[-7.442,5.281],[-5.361,6.227],[-5.147,8.58]],.844)
 g.path([[-10.84,-2.89],[-13.29,-3.892],[-15.054,-5.18],[-17.847,-5.372],[-19.892,-7.57]],.913)
 g.path([[-6.818,-3.39],[-6.631,-5.732],[-7.605,-7.553]],.731)
 g.path([[10.78,-3.52],[13.981,-2.432],[16.062,-.186],[19.271,.694],[21.278,.318]],1.226)
 g.path([[14.924,-1.99],[16.395,-4.585],[18.668,-6.085],[21.269,-6.599]],.817)
 g.path([[12.731,-12.814],[10.489,-13.88],[8.188,-14.723]],.877)
 g.path([[-13.571,6.621],[-13.506,8.24],[-13.51,10.807],[-13.441,16.428]],1.615)
 g.path([[10.775,-3.33],[12.148,-.03],[12.667,2.804],[12.767,4.18],[13.196,11.97]],1.587)
 g.path([[12.999,-14.84],[16.581,-14.355],[19.267,-15.181]],.72)
 stairs(g,'CedarFlight',-11.021,T0,4.177,3.193,low,H,True,True)
 stairs(g,'Pilgrims',12.857,T1,-5.687,3.14,H,T,False,False)
 timber_bridge(g,W-.238,E+.263,-3.51,2.948,H,.608,'Driftwood',True)
 # Raised banks are hand cut around two distinct routes.
 for i,(a,b) in enumerate([(-28.,-12.807),(-9.274,W)]):
  wall(g,'ForestStep',a,T0,b,T0,H,-.188,False,False,True,.62)
 for a,b in [(E,11.128),(14.611,28.541)]:
  wall(g,'PilgrimStep',a,T1,b,T1,T,H-.162,False,False,True,.62)
 for z0,z1,y in [(-27.,T0,H),(T0,32.,low)]:
  wall(g,'CanyonW',W,z1,W,z0,y,water-.32,False,False,True,.79)
 for z0,z1,y in [(-28.,T1,T),(T1,32.,H)]:
  wall(g,'CanyonE',E,z0,E,z1,y,water-.32,False,False,True,.84)
 wall(g,'Falls',W-.34,-12.29,E+.23,-12.29,4.28,water-.356,False,False,False,1.56)
 with g.group('Land_FallsCap',(1,4.2,-16.),folder='Terrain'):
  g.flat(W-.17,-29.,E+.24,-11.454,4.218,'schist','8a9790')
  for xx in [W-.109,E+.096]:
   for j in range(7):rock(g,xx,3.294,-13.4-j*1.661,1.798,r.uniform(1.012,3.22),1.843,col='8b9993',moss=.51)
 with g.group('Water_Headwaters',(1,4.31,-15.),role='water',folder='Water'):
  g.flat(-1.388,-30.,3.614,-11.275,4.306,'pool','a6c1bd')
 cascade(g,'WhiteRibbon',1.12,water+.01,-11.346,4.962,5.759)
 cascade(g,'SideRibbon',-1.879,water+.03,-11.37,.742,5.707)
 stream(g,'Gorge',W+.153,E-.152,-12.327,37.,water)
 with g.group('Rocks_Chasm',(1,-1.,-3.39),folder='Ravine'):
  for x_ in [W+.401,E-.401]:
   sign=1 if x_<0 else -1
   for i in range(38):
    z=-13.142+i*.715
    y=H if (x_<0 and z<T0) or (x_>0 and z>T1) else (low if x_<0 else T)
    w=r.uniform(.576,1.686)
    if abs(z+3.51)<1.873:w*=.44
    rock(g,x_+sign*r.uniform(.0,.43),water-.155,z,w,r.uniform(.33,.759)*(y+1.9),r.uniform(.74,1.746),col=r.choice(['97a39c','8e9795','9f9d93','819094','b2b1a0']),layers=3,moss=.27)
    if i%4==0 and abs(z+3.54)>1.33:shrub(g,x_+sign*.12,water+.23,z,.918,'fern','a6bca9')
  for xx in [-3.62,-3.11,-2.831,4.089,4.796,5.306]:
   rock(g,xx,-1.471,-11.228,1.309,r.uniform(5.63,7.44),1.296,col='86948d',layers=5,moss=.82)
   shrub(g,xx,4.16,-12.28,1.44,'fern')
  for j in range(14):
   for xx in [-1.632,3.862]:
    zz=-12.318-j*1.019
    rock(g,xx+r.uniform(-.41,.423),3.748,zz,r.uniform(.72,1.48),r.uniform(.91,1.995),1.728,col='97aaa2',layers=2,moss=.72)
    if j%2:shrub(g,xx,4.72,zz,1.3,'fern')
  for j in range(12):
   xx=r.uniform(-1.478,3.54);zz=r.uniform(-18.49,-11.569)
   rock(g,xx,4.053,zz,r.uniform(.15,.552),r.uniform(.213,.554),r.uniform(.351,.673),col='879387',layers=2,moss=.29)
  for i in range(14):
   x=r.uniform(-2.9,4.84);z=r.uniform(-10.158,-8.864)
   rock(g,x,water-.369,z,r.uniform(.341,.987),r.uniform(.444,.897),r.uniform(.287,.616),col='748580',layers=2,moss=.16)
 # Ruined masonry uses the same stone vocabulary as the village.
 old_arch(g,12.829,T,-16.108,.071,False)
 old_arch(g,-17.591,H,-8.242,-.25,True)
 old_arch(g,20.321,H,-2.742,-.197,True)
 for xx,zz,yy,h in [(-13.291,4.184,low,.91),(-8.788,4.16,low,.837),(10.756,-5.709,H,.976),(14.914,-5.76,H,.942),(10.197,-10.606,T,.83),(15.436,-10.894,T,.88),(-7.681,-6.518,H,1.18),(17.79,-3.868,H,1.08)]:
  cairn(g,xx,yy,zz,h,True)
 with g.group('Trail_Signs',(-11.,0.,5.73),folder='Trail'):
  signpost(g,-18.344,low,4.071,.161)
  signpost(g,-9.362,low,6.974,-.144)
  signpost(g,9.425,H,-1.551,.143)
  lamp(g,-21.592,low,4.016,1,False)
  lamp(g,-21.268,low,7.356,1,False)
  for a,b,c,d,h in [(-22.16,7.94,-17.681,7.637,low),(-16.511,8.325,-15.768,8.431,low),(-13.29,.273,-13.105,3.211,low),(-7.71,-.731,-4.19,-.836,H),(-3.89,-7.477,-3.889,-5.189,H),(-3.87,-1.981,-3.881,-.909,H),(6.17,-1.865,6.284,2.482,H),(6.071,-9.892,6.088,-5.067,H),(10.531,-9.124,10.65,-6.851,H),(7.06,-10.901,9.556,-10.76,T),(15.751,1.913,18.231,2.798,H)]:
   fence(g,a,b,c,d,h,.74,'rope')
  bench(g,-17.47,H,-9.59,-.097)
  for x0 in [-18.491]:barrel(g,x0,H,-6.701,.859,True)
  box_goods(g,-18.094,H,-7.415,.69,.677,.68,.24,True)
  for i in range(4):rock(g,16.646+.841*i,T-.086,-17.611,.64,.81+.712*r.random(),.899,'b4b2a4',layers=2,block=True)
 chest(g,'reedcache',-5.242,low,8.663,-.17)
 chest(g,'pilgrimcache',-20.115,H,-7.443,.144)
 chest(g,'bearcache',21.265,H,.271,-.183)
 chest(g,'ruincache',18.791,T,-14.81,-.237)
 # Big foliage masses sit behind the road, leaving silhouette gaps above the bridges.
 clusters=[
  ('Lower',[(-23.01,3.215,7.02,'fir'),(-19.195,2.888,6.173,'maple'),(-16.75,1.084,5.884,'fir'),(-15.341,2.262,4.62,'fir'),(-7.48,1.235,4.67,'ginkgo'),(-5.624,2.39,5.146,'fir'),(-21.597,9.388,2.619,'maple'),(-17.109,9.728,2.75,'fir'),(-10.47,9.737,2.939,'ginkgo'),(-8.175,8.986,2.857,'fir')],low),
  ('HighRoad',[(-5.731,-7.749,5.751,'fir'),(-8.746,-9.104,5.134,'maple'),(-11.829,-7.538,7.54,'fir'),(-21.527,-5.02,6.79,'fir'),(-19.237,-1.887,3.873,'fir'),(-15.224,-1.556,2.89,'maple')],H),
  ('EastRidge',[(7.669,-7.778,4.882,'fir'),(9.41,-8.514,4.32,'ginkgo'),(16.47,-8.138,6.103,'maple'),(18.369,-8.873,5.34,'fir'),(22.567,-7.062,7.277,'fir'),(7.45,1.652,2.88,'maple'),(11.711,1.818,2.212,'fir'),(14.852,2.733,2.551,'ginkgo'),(23.765,-4.735,4.614,'fir')],H),
  ('PilgrimCourt',[(7.256,-17.085,6.023,'maple'),(8.528,-12.498,3.638,'fir'),(15.69,-18.029,7.214,'fir'),(20.564,-13.909,6.45,'fir'),(6.263,-13.74,4.201,'fir'),(10.46,-18.776,6.486,'fir')],T)]
 for label,items,h in clusters:
  with g.group('Pines_'+label,(items[0][0],h,items[0][1]),folder='Groves',double=True):
   for x,z,size,kind in items:
    if z>6. and abs(x+13.51)<2.94:continue
    if z>0. and x>0. and abs(x-12.647)<2.741:continue
    if any(hypot(x-bx,z-bz)<max(bw,bd)+.73 for bx,bz,bw,bd,_ in g.info['blocks']):continue
    tree(g,x,h,z,size,kind,True,True,'ced7c7')
    for n in range(4):
     xx=x+r.uniform(-1.116,1.053);zz=z+r.uniform(-.763,.82)
     if g.closest(xx,zz)>.06:shrub(g,xx,h,zz,r.uniform(.71,1.68),r.choice(['briar','fern','fern','lupine']))

 # Irregular boulders give the two walks different contour and enclosure.
 with g.group('Rocks_Trails',folder='Ravine'):
  for rect,h,n in [((-23.47,.03,-4.,10.84),low,63),((-23.82,-11.76,-4.18,-.91),H,53),((6.161,-9.767,23.626,4.692),H,58),((6.467,-19.49,22.663,-10.64),T,41)]:
   for i in range(n):
    x=r.uniform(rect[0],rect[2]);z=r.uniform(rect[1],rect[3]);d=g.closest(x,z)
    if d<.95:continue
    if any(abs(x-mx)<1.39 and abs(z-mz)<1.69 for mx,mz in [(-11.021,3.91),(12.857,-5.983),(-5.241,8.663),(-20.115,-7.443),(21.26,.271),(18.79,-14.81)]):continue
    radius=min(r.uniform(.45,1.873),d*.83)
    if any(hypot(x-bx,z-bz)<max(bw,bd)+radius*1.27+.41 for bx,bz,bw,bd,_ in g.info['blocks']):continue
    height=r.uniform(.34,1.13)*radius
    if z>1.3:height=min(height,1.28)
    rock(g,x,h-.108,z,radius,height,radius*r.uniform(.65,1.271),r.choice(['b3b2a4','b4bab5','939f98','94988e','cebea8']),layers=r.choice([2,3]),block=radius>.625,moss=.48)
    if r.random()<.56:shrub(g,x-radius*.442,h,z+.425,r.uniform(.47,1.037),'fern')
  for j in range(21):
   xx=-26.+j*1.106
   rock(g,xx,H-.116,-11.77+r.uniform(-.731,.913),r.uniform(1.352,2.178),r.uniform(1.419,4.276),2.117,'919790',block=True,moss=.75)
  for j in range(16):
   xx=4.+j*1.364
   rock(g,xx,T-.23,-20.481+r.uniform(-.663,.285),1.841,r.uniform(2.3,4.16),r.uniform(1.45,2.3),'a3a092',block=True,moss=.59)
 for f in list(g.info['floors']):
  if f[7]=='stairs':
   for xx in [f[0]-.14,f[2]+.14]:g.block(xx,(f[1]+f[3])*.5,.241,f[3]-f[1]-.286)
 # The west path continues beyond the trigger, outside the chart.
 g.info['paths'][0][0].insert(0,[-27.,5.91])
 field(g,'Ford',-27.,T0,W,15.46,low,'trail',False,.529,'d1cabc',rough=.043)
 g.info['paths'][0][0].pop(0)
 field(g,'OldRoad',-28.21,-21.41,W,T0,H,'trail',False,.536,'d2cab9',rough=.048)
 field(g,'NorthBank',E,T1,29.19,10.189,H,'trail',False,.578,'c8c7b9',rough=.046)
 field(g,'Sanctum',E,-25.632,29.,T1,T,'path',False,.546,'c3beb6',rough=.033)
 g.floor(-23.474,T0,W-.46,10.91,low,kind='earth')
 g.floor(-22.605,-10.658,W-.435,T0,H,kind='earth')
 g.floor(E+.439,T1,23.116,4.08,H,kind='earth')
 g.floor(E+.439,-19.541,21.731,T1,T,kind='ground')
 # Enter the deck from within the shoulder of the bank, not beyond an invisible seam.
 g.floor(W-.61,-4.728,W+.031,-2.292,H,kind='pier')
 g.floor(E-.065,-4.728,E+.65,-2.292,H,kind='pier')
 with g.group('Land_GorgeDepth',folder='Terrain',noshadow=True):
  g.flat(28.95,-32.,43.,37.,H-.23,'moss','99a28a')
  g.flat(-45.,-27.,-28.19,T0,H-.205,'moss','899b87')
  g.flat(E,10.189,33.25,37.,H,'moss','9ea89c')
  g.flat(-32,-30,W,-21.4,H-.02,'moss','8aa092')
  g.flat(E,-36.16,33.2,-25.55,T-.08,'moss','93a79a')
  g.flat(-34.,-15.665,-27.,.0,.065,'moss','9aaa9c')
  g.flat(-44.,15.46,W,37.,low,'moss','acb3a6')
 for lab,rect,h in [('Reeds',(-25.657,.04,W-.59,12.76),low),('Wayside',(-23.647,-11.878,W-.529,-.717),H),('Hill',(E+.59,T1+.62,25.23,6.402),H),('OldHall',(E+.56,-19.875,23.62,T1-.61),T)]:
  scatter(g,lab,rect,h,635,True,margin=.079)
 with g.group('Groves_Foothills',(-4,1.,-15.),folder='Horizon',noshadow=True):
  for j in range(152):
   xx=r.uniform(-31.2,31.76);z=r.uniform(-29.7,-12.958)
   if xx>5.1 and z>-19.76:continue
   if -3.0<xx<4.22:continue
   h=H if xx<-3.781 else T
   tree(g,xx,h-.163,z,r.uniform(4.512,10.19),r.choice(['fir','fir','fir','fir','ginkgo','maple']),False,False,'a8bbb6')
  for j in range(71):
   west=j%2==0;x=r.uniform(-26,-3.79) if west else r.uniform(6.473,29.71);z=r.uniform(13.47,20.82) if west else r.uniform(8.46,14.68)
   if abs(x-(-13.461 if west else 13.077))<3.011:continue
   tree(g,x,low-.054 if west else H-.08,z,r.uniform(1.76,3.37),'wild',False,False,'9aada2')
  for j in range(22):
   x=r.choice([-25.5,26.12])+r.uniform(-.42,.52);z=r.uniform(-14.,9.68)
   if x<0 and 2.4<z<10.2:continue
   if x>0 or z<-9.81:continue
   tree(g,x,(H if z<T0 else low) if x<0 else (H if z>T1 else T),z,r.uniform(4.253,7.152),'wild',False,False,'a1b1a5')
 hills(g,'HighCountry',-35.64,36.11,-28.89,4.8,29)
 # New bell and its blue braid remain suspended from the arch until collected.
 with g.at(12.829,T+4.97,-15.995,.071):
  with g.group('Pilgrim_BlueBraid',role='braid',folder='Ruins',double=True):
   g.cylinder(0.,-2.427,.0,.043,2.576,'canvas','45729a',sides=8)
   for j in range(7):
    g.cylinder(0.,-2.396+j*.049,.0,.072,.028,'canvas','75a5c0' if j%2 else 'cfac67',sides=8)
   for d in [-1,1]:
    g.beam((0,-2.107,.014),(.28*d,-1.948,.022),.076,.049,'canvas','4b8aa2')
    g.beam((.28*d,-1.948,.022),(.33*d,-2.151,.019),.086,.042,'canvas','598eb4')
    g.beam((.33*d,-2.151,.019),(0,-2.107,.014),.089,.05,'canvas','40718d')
    g.beam((0,-2.107,.014),(.265*d,-2.514,.041),.095,.039,'canvas','5995b9')
  with g.group('Pilgrim_Handbell',role='smallbell',folder='Ruins',double=True):
   g.cylinder(0.,-2.564,0.,.055,.18,'metal','d9af5e',sides=12)
   g.ball(0.,-2.529,0.,.083,'metal','e3ac43',10)
   g.cylinder(0.,-2.923,0.,.254,.175,'metal','b6762e',r2=.174,sides=14)
   g.cylinder(0.,-2.748,0.,.174,.196,'metal','faca6a',r2=.129,sides=14)
   g.cylinder(0.,-2.963,0.,.279,.054,'metal','ffd678',r2=.258,sides=14)
   g.cylinder(0.,-2.811,0.,.217,.029,'metal','fee09b',r2=.211,sides=14)
   g.ball(0.,-2.999,0.,.076,'metal','faac42',10)
 # Rock spurs break the long top edge and split the current into separate channels.
 with g.group('Rocks_Cataract',(1.,3.,-11.),folder='Ravine'):
  for xx,zz,ry,rx in [(-2.535,-11.223,1.72,.68),(-1.538,-11.309,.863,.431),(-.811,-11.61,.79,.429),(1.945,-11.496,.908,.364),(3.488,-11.29,1.225,.62),(4.142,-11.148,1.52,.694)]:
   rock(g,xx,3.801,zz,rx,ry,rx*1.3,col='82918a',layers=3,moss=.52)
   if ry>.94:shrub(g,xx,4.618,zz-.127,1.071,'fern')
  for i in range(18):
   xx=r.uniform(-2.42,4.441);zz=r.uniform(-10.47,-9.29)
   rock(g,xx,-1.746,zz,r.uniform(.321,.69),r.uniform(.75,1.43),r.uniform(.39,.849),col='788982',layers=2,moss=.11)
 g.info['npcs']=[['poet','bard',-16.941,-5.897,H,1.562,'行吟诗人','front'],['sentry','guard',-19.277,4.448,low,1.595,'路哨','left']]
 g.info['events'] += [['west','exit',-22.665,low,5.812],['passmap','post',-18.344,low,4.071],['fork','post',9.425,H,-1.551],['river','post',-9.362,low,6.974],['pilgrim','shrine',12.829,T,-16.108],['falls','view',-7.681,H,-6.518],['reed','view',-5.614,low,9.271]]
 g.info['foes']=[['lantern','jelly',-7.456,low,5.426,1.36,['jelly','mantis']],['wolf','wolf',12.789,T,-13.617,1.63,['wolf','gargoyle']],['bear','bear',19.338,H,.714,2.46,['bear']]]
 for t in [('west','风铃渡',-22.75,5.85,low,'exit'),('falls','石帘瀑布',.94,-11.46,4.33,'water'),('arch','雁归门',12.855,-16.081,T,'bell'),('ford','芦苇滩',-5.557,8.026,low,'pier'),('bear','旧采石场',19.38,.72,H,'fight'),('poet','旅人营地',-18.08,-6.36,H,'shop')]:g.mark(*t)
 from fringe import gorge_banks
 gorge_banks(g,low,H,T,T0,T1,W,E)
 from province import gate
 gate(g,'root',-13.513,low,10.454,'S',3.587,True,'穿过疯长的蕨丛，向西南进入眠根幽谷？',(-17,-38))
 gate(g,'downs',12.708,H,3.615,'S',3.43,True,'顺着风犁的车辙去往丘陵？',(1,40))
 with g.group('Fork_Verges',folder='Groves'):
  for s in [-1,1]:
   for k in range(7):
    x=-13.48+s*r.uniform(2.46,3.78);z=10.79+k*.75
    shrub(g,x,low,z,r.uniform(1.22,2.21),r.choice(['aroid','fiddle','mushroom']))
    g.card('rye',12.81+s*r.uniform(2.36,3.38),H-.041,4.44+k*.681,1.52,1.413,'ffdf9f')

 g.write()
if __name__=='__main__':build()
