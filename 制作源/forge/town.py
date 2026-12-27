"""Windbell Crossing. Two bridges join the clock terrace, mill, quay and orchard."""
from crossings import *
from academy import academy,court,X as SX,Z as SZ,YAW as SCHOOL_YAW,D as SCHOOL_DEPTH
def build():
 g=World('town',63019);r=g.r
 W=1.28;E=7.93;N=-3.52;H=1.69;Q=-.99
 g.info.update(title='风铃渡',subtitle='白榆河谷',water=-1.79,spawn=[-2.19,4.61],chart=[-6.65,.55,68.,44.685714],bounds=[-38.2,-13.91,24.857,14.742],camera=[25.8,24.5,2.8])
 # A continuous lower lane with two turnoffs. The high bridge closes the loop.
 g.path([[-36.83,4.74],[-33.34,4.68],[-30.55,4.64],[-26.75,4.89],[-23.1,4.8],[-15.,4.3],[-11.4,4.85],[-7.5,4.56],[-3.4,4.1],[1.4,3.92],[8.1,3.9],[12.2,4.17],[16.5,3.42],[20.7,3.78],[25.,3.9]],1.82)
 g.path([[-2.52,10.66],[-3.139,5.03],[-3.18,1.08],[-3.16,-3.66],[-3.87,-6.24],[-3.806,-8.49]],1.71)
 g.path([[-24.1,-7.58],[-21,-6.63],[-15.6,-6.55],[-10.84,-6.83],[-7.27,-7.09],[-3.69,-7.5],[1.26,-8.1],[8,-8.1],[12.6,-8.26],[15.17,-7.45],[16.03,-3.49],[16.19,4.1],[15.52,7.19]],1.57)
 g.path([[-16.83,3.53],[-16.46,-.7],[-16.41,-3.3],[-16.54,-7.32]],1.11)
 g.path([[-10.26,4.26],[-10.126,1.82],[-9.748,.756]],1.17)
 g.path([[10.62,4.06],[10.056,1.79],[10.17,.176]],1.47)
 g.path([[-20.85,4.58],[-20.85,2.03]],1.09)
 g.path([[-6.43,4.47],[-3.14,3.9],[-.45,3.78]],2.58)
 g.path([[11.,4.28],[10.58,6.22],[11.13,7.51]],1.2)
 g.path([[-12.71,4.33],[-14.38,5.31],[-15.63,7.05]],1.12)
 g.path([[-20.8,12.14],[-15.6,12.36],[-10.27,12.01],[-5.12,12.57],[-2.53,12.55]],1.26)
 # Keep the path and chart pin on the rotated entrance axis.
 def school_front(distance):
  return [SX+sin(SCHOOL_YAW)*distance,SZ+cos(SCHOOL_YAW)*distance]
 g.path([school_front(6.27),school_front(SCHOOL_DEPTH/2+.335)],1.49)
 # Separate silhouettes, doors and roof pitches; the river remains visible between the upper houses.
 cottage(g,'AmberInn',-10.02,.01,-2.477,6.34,5.46,4.96,2.79,.117,True,1,'tankard')
 cottage(g,'Orchard',-20.85,.013,-.415,4.23,4.22,3.335,2.46,0.,False,3,smoke=False)
 cottage(g,'Bakery',-13.327,H,-11.148,5.72,4.5,3.705,2.59,2.8*pi/180,False,0,'sheaf')
 cottage(g,'Books',-18.977,H,-13.81,4.67,4.28,4.464,2.477,.235,True,4,smoke=False)
 # The original clock terrace address is now a private dwelling.
 cottage(g,'Harmonium',-7.87,H,-12.41,5.27,5.01,4.34,2.75,-.011,False,2,smoke=False)
 tower(g,-3.71,H,-11.52,-.043)
 cottage(g,'Millhouse',10.66,.01,-2.981,6.1,5.12,4.07,2.533,-.153,False,4,'sheaf')
 cottage(g,'Gables',10.9,H,-12.79,5.53,4.8,4.38,2.56,.163,True,1,smoke=False)
 cottage(g,'Menders',18.68,H,-11.71,6.39,5.13,5.381,2.989,-.133,False,0,'tankard')
 cottage(g,'Waystation',20.77,.012,-1.138,4.34,3.99,3.591,2.1,-.099,True,3,smoke=False)
 # Buildings beyond the playable lanes provide parallax at the foot of the wooded ridge.
 for i,(x,z,yy) in enumerate([(-23.48,-10.86,H),(-20.,-20.,3.18),(-12.13,-18.41,3.08),(-3.,-21.5,2.46),(10.3,-20.,3.01),(16.81,-18.,3.41),(25.4,-14.5,2.74),(29.96,-9.33,1.7),(34.6,-4.58,H),(-31.25,-12.04,H)]):
  cottage(g,'FarRoof_%02d'%i,x,yy,z,5.91,4.36,4.69,2.538,r.uniform(-.25,.24),i%3==1,i%5,smoke=False,block=i==0)
 wheel(g,6.631,.455,-1.901,2.351,-.334)
 with g.group('Mill_Flume',(7,.3,-2.36),folder='Waterworks'):
  g.box(7.6,-.921,-3.842,2.41,1.9,2.09,'wall','c3baa6')
  g.box(6.665,.004,-4.025,2.489,.246,1.67,'oak','8b6c52')
  for s in [-1,1]:
   g.box(6.64,-.71,-4.022+s*.871,.216,2.6,.213,'oak','bf9369')
   g.box(6.23,.22,-4.022+s*.829,2.97,.26,.241,'oak','a18a69')
  barrel(g,8.836,.013,.258,.895,True)
  barrel(g,12.941,.014,.362,1.,True)
  shrub(g,13.446,.014,.752,.792,'fern')
  shrub(g,8.38,.043,.479,1.28,'daisy')
  shrub(g,13.74,.013,.347,1.12,'lupine')
 with g.group('Mill_Splash',(5.18,0,-4.04),role='cascade',folder='Waterworks'):
  for i in range(9):
   a=i/9;b=(i+1)/9
   def pt(t,v):return (4.849-.736*t+(v-.5)*.26+.019*sin(18*v),.112-1.92*t*t,-4.02+(v-.5)*1.41+.17*t)
   for j in range(4):
    e=j/4;f=(j+1)/4
    g.face([pt(e,a),pt(e,b),pt(f,b),pt(f,a)],'fall',1.,[(a,e),(b,e),(b,f),(a,f)])
 g.info['mirrors'].append([4.42,-1.745,-4.06,1.21])
 arch_bridge(g,W-.21,E+.21,.003,3.92,3.395,.417,2.244,'MillArch')
 timber_bridge(g,W-.23,E+.23,-8.10,2.964,H,.107,'Northwalk',True)
 stairs(g,'Belltower',-3.18,N,1.087,3.51,0,H,False,False)
 stairs(g,'Orchard',-16.419,N,.73,2.94,0,H,False,True)
 stairs(g,'EastLane',16.12,N,.871,3.09,0,H,False,True)
 stairs(g,'Boatmen',-2.531,9.419,12.009,2.99,Q,0,True,True)
 for x0,x1 in [(-32,-17.98),(-14.86,-5.04),(-1.302,W+.02),(E,14.49),(17.76,39)]:
  wall(g,'Terrace',x0,N,x1,N,H,-.145,True,True,True)
 wall(g,'Quay',-31,9.443,-4.142,9.443,0,-2.42)
 wall(g,'Quay',-.928,9.443,W,9.443,0,-2.42)
 # Order of wall endpoints determines the ivy side.
 for xx,side in [(W,1),(E,-1)]:
  for za,zb,hy in [(-28,N,H),(N,9.435,0),(9.435,32.,Q if xx==W else 0)]:
   limit=13.9 if side>0 and za>9. else zb
   wall(g,'Embankment',xx,limit if side>0 else za,xx,za if side>0 else limit,hy,-2.58,True,False,True,.42)
 stream(g,'Millrace',W,E,-34.,38.,-1.79)
 with g.group('Quays_Edges',(2,0,3),folder='Quays'):
  for xx,sign in [(W-.132,-1),(E+.132,1)]:
   for a,b,hy in [(-14.,-9.83,H),(-6.36,N,H),(N+.1,2.01,0.),(5.826,9.37,0.)]:
    if sign>0 and a==N+.1:continue
    fence(g,xx,a,xx,b,hy,.685,'stone')
   for zz,hy in [(1.88,0.),(5.979,0.),(-9.92,H)]:
    if sign>0 and zz==1.88:continue
    lamp(g,xx+.079*sign,hy,zz,-sign)
  for xx in [-5.32,-.969]:
   lamp(g,xx,.006,1.106,1 if xx< -3.1 else -1)
   shrub(g,xx+.085,.017,1.18,.996,'lupine')
  for xx in [-5.25,-1.11]:
   lamp(g,xx,H,-3.929,-1 if xx< -3 else 1)
  for xa,xb in [(-14.86,-12.28),(-7.72,-5.52),(-.899,1.),(12.67,14.336),(18.16,21.38)]:
   fence(g,xa,-3.729,xb,-3.729,H,.76,'timber')
  for xx,zz,ss in [(-.024,1.17,.82),(.464,-.51,1.22),(.144,.24,1.47),(-5.63,.404,.811),(-6.13,.217,1.24),(-4.952,1.41,.639),(-1.273,1.47,.757),(8.429,1.052,1.04),(8.933,1.17,.86),(8.534,6.08,1.15),(.705,6.464,1.25),(-.42,8.38,1.441)]:
   shrub(g,xx,.0,zz,ss,r.choice(['briar','daisy','fern','lupine']))
  for xx,zz in [(-.455,-.071),(13.21,7.46),(18.96,1.19)]:
   barrel(g,xx,0.,zz,r.uniform(.73,.97),True)
  fence(g,-23.35,9.237,-4.235,9.237,0,.69,'timber')
  fence(g,-.86,9.254,1.,9.254,.0,.64,'rope')
  fence(g,8.25,9.793,15.234,9.793,0.,.86,'rope')
  fence(g,15.234,9.793,23.68,9.793,.0,.7,'timber')
  fence(g,23.68,9.793,23.68,6.09,.0,.7,'timber')

  fence(g,-26.79,-3.69,-26.79,-13.88,H,.84,'timber')
  fence(g,-26.79,-3.69,-18.41,-3.69,H,.72,'timber')
  fence(g,22.22,-10.,22.22,-3.61,H,.74,'timber')
  fence(g,23.83,-3.35,23.83,1.95,0.,.75,'timber')
  signpost(g,9.428,0.,8.17,-.099)
  signpost(g,18.76,.006,5.663,-.23)
  signpost(g,-16.986,.0,6.726,.127)
  bench(g,-6.682,.0,7.572,-.114)
  bench(g,-10.313,H,-4.41,-.12)
  bench(g,11.592,0.,8.857,-.08)
  lamp(g,-11.39,0.,.963,1);lamp(g,14.094,0.,1.696,-1)
  shrub(g,19.85,.0,6.81,1.09)
 shop(g,'Windfalls',-7.416,0.,1.376,.033,True)
 shop(g,'Sundries',-13.243,.005,1.23,-.061,False)
 shop(g,'Pears',12.298,H,-4.985,-.059,True)
 with g.group('Market_Trim',(-8,2,-1),folder='Market',double=True):
  # Festive bunting hangs between architectural anchors, not across the player's face.
  pennants(g,(-7.174,3.922,-.299),(-5.288,H+2.75,-3.91),.461,7)
  pennants(g,(-5.314,H+2.65,-3.93),(-1.128,H+2.65,-3.91),.563,11)
  pennants(g,(-1.11,H+2.65,-3.91),(.98,2.73,1.884),.651,12)
  pennants(g,(12.91,3.04,-.042),(14.076,2.77,1.67),.317,6)
  for x,z,h in [(-12.249,-.126,.0),(-13.54,-.04,.0),(-9.068,-.035,.0),(-7.465,-.14,.0),(-1.3,-4.434,H),(-6.341,-7.961,H),(-1.442,-8.92,H),(8.97,-6.57,H)]:
   shrub(g,x,h,z,r.uniform(.72,1.42),r.choice(['briar','lupine','daisy']))
 well(g,-12.635,.0,6.946)
 gateway(g,24.65,0,3.87)
 dock(g,-5.16,12.,2.33,14.742,Q)
 skiff(g,3.35,-1.745,12.977,.017)
 with g.group('Pier_Supplies',(-3,Q,13.),folder='Quays'):
  for x,z in [(-6.03,10.09),(-10.42,10.15),(1.89,12.55)]:barrel(g,x,Q,z,.86,True)
  box_goods(g,1.785,Q,13.57,.896,.68,.72,-.083,True)
  for i in range(2):box_goods(g,-7.668+i*.817,Q,10.15,.76,.716,.691,r.uniform(-.09,.09),True)
 chest(g,'millcache',-17.637,H,-9.061,.123)
 chest(g,'quaycache',-8.91,Q,10.314,-.164)
 for name,items in {
  'Square':[(-.351,-1.47,3.592,'ginkgo'),(-16.49,8.47,2.762,'ginkgo'),(-10.066,8.783,3.101,'maple'),(.615,9.112,2.216,'maple')],
  'Orchard':[(-18.89,7.84,2.67,'maple'),(-19.453,8.41,3.26,'fir'),(-13.04,8.859,2.914,'maple')],
  'EastBank':[(9.428,8.17,2.711,'ginkgo'),(14.118,8.869,2.498,'maple'),(18.184,8.37,2.982,'fir'),(20.94,9.18,2.08,'maple')]
 }.items():
  with g.group('Trees_'+name,(items[0][0],0,items[0][1]),folder='Groves',double=True):
   for x,z,h,s in items:
    tree(g,x,0,z,h,s,plant=not (-20<x<-10 and z>7. or (x,z) in {(.615,9.112),(9.428,8.17)}))
    for j in range(4):shrub(g,x+r.uniform(-.91,.91),.021,z+r.uniform(-.58,.81),r.uniform(.52,1.33),r.choice(['briar','briar','fern','lupine']))
 with g.group('Trees_Churchyard',(0,H,-9),folder='Groves',double=True):
  for x,z,h,s in [(-.187,-5.34,4.27,'maple'),(9.324,-4.922,4.213,'ginkgo'),(21.32,-5.1,3.22,'fir')]:
   tree(g,x,H,z,h,s)
   shrub(g,x+.366,H,z+.451,1.484,'briar')
 # Reserve all stair edges before baking ground contact shade.
 for f in list(g.info['floors']):
  if f[7]=='stairs':
   for xx in [f[0]-.15,f[2]+.15]:g.block(xx,(f[1]+f[3])*.5,.225,f[3]-f[1]-.269)
 original_state=r.getstate()
 academy(g)
 court(g)
 field(g,'SchoolCourt',-41,N,-31,9.42,0,'path',False,.466,'d1c4b5')
 field(g,'SchoolBank',-41,-22,-32,N,H,'path',False,.614,'d6cec1')
 wall(g,'WestTerrace',-41,N,-32,N,H,-.145,True,True,True)
 wall(g,'WestQuay',-41,9.443,-31,9.443,0,-2.42)
 r.setstate(original_state)
 field(g,'Plaza',-31,N,W,9.42,0,'path',False,.466,'d1c4b5')
 field(g,'Chapel',-32,-22,W,N,H,'path',False,.614,'d6cec1')
 field(g,'East',E,N,26.,11.42,0,'eastroad',False,.548,'d8cdb9')
 field(g,'Overlook',E,-21.,39.,N,H,'path',False,.564,'d4c6b8')
 field(g,'Landing',-31.,9.42,W,13.96,Q-.014,'trail',False,.48,'cbbb9e',rough=.0)
 g.floor(-38.2,N,W-.153,9.42,0)
 g.floor(-26.81,-13.25,W-.159,N,H)
 # Close service alleys behind the stalls and the unusable strip behind the inn.
 for x,z,w,d in [(-13.87,-1.55,1.17,3.48),(-6.16,-1.4,1.38,3.93),(22.56,-3.07,1.92,.63),(18.27,-1.61,.52,3.76),(-22.17,-3.31,2.19,.49),(-18.44,-1.75,.45,3.02)]:
  g.block(x,z,w,d)
 g.floor(E+.132,N,23.68,9.822,0)
 g.floor(E+.132,-13.91,21.982,N,H)
 g.floor(-20.87,9.419,W-.171,13.91,Q-.014,kind='earth')
 # A narrow rectangle at each seam prevents stray half-centimetre steps.
 g.floor(20.817,2.087,24.857,5.675,.0)
 with g.group('Land_Lowland',folder='Terrain',noshadow=True):
  g.flat(-32.,-37.,1.29,-21.9,H-.09,'moss','a7ad99')
  g.flat(7.93,-35.,32.,-20.94,H-.12,'moss','adb19f')
  g.flat(-31,13.91,-11.164,29.,-1.04,'moss','c2c5ae')
  g.flat(E-.10,11.31,40.,39.,-.64,'moss','c2c4b2')
  g.box(21.42,-1.59,11.35,27.25,3.1,.32,'schist','89847b')
  g.box(-15.45,-2.33,13.853,33.51,2.55,.38,'schist','938c77')
  g.box(-11.141,-1.74,24.19,.6,1.05,20.63,'schist','8f9681')
  g.box(E+.02,-1.38,23.122,.41,1.55,23.71,'schist','a6a788')
  for n in range(51):
   xx=8.26+n*.555
   rock(g,xx,-.825,11.52+r.uniform(-.35,.73),r.uniform(.54,1.25),r.uniform(.82,1.61),r.uniform(.79,1.54),col='aaa99c',layers=2,moss=.64)
   shrub(g,xx,-.026,10.496+r.uniform(-.44,.48),r.uniform(.86,1.78),r.choice(['briar','lupine','fern']))
 for nm,l,hy in [('Square',(-18.48,N+.34,W-.31,9.257),0.),('Orchard',(-19.478,-12.927,W-.27,N-.21),H),('Road',(E+.2,N+.126,23.24,9.869),0.),('Ridge',(E+.23,-13.44,22.7,N-.236),H)]:
  scatter(g,nm,l,hy,436,False,margin=-.19)
 with g.group('Trees_Shore',(0,-1.79,13.),folder='Groves',double=True):
  for i in range(32):
   zz=r.uniform(-20.,17.4);xx=r.choice([W,E])+r.uniform(-.342,.342)
   if -6.17<zz<.6 and xx>4.:continue
   rock(g,xx,-1.949,zz,r.uniform(.34,.79),r.uniform(.43,1.12),col='818789',layers=2,moss=.17)
 with g.group('Trees_Skyline',(1,H,-17.),folder='Horizon',noshadow=True):
  for j in range(106):
   x=r.uniform(-31.,32.);z=r.uniform(-29.7,-14.12)
   if 1.2<x<7.9 and z>-24:continue
   if any(abs(x-u)<3.65 and abs(z-v)<3. for u,v in g.info.get('houses',[])):continue
   tree(g,x,H-.174,z,r.uniform(4.491,10.23),r.choice(['maple','ginkgo','fir','fir','fir']),False,False,'b5b8ac')
 hills(g,'West',-38.,41.,-29.,2.4,23)
 # A small weir and overhanging pine banks hide the seam with the distant ridge.
 with g.group('Weir_Foothills',(4.61,.17,-21.),folder='Horizon',double=True):
  for edge,d in [(W,1),(E,-1)]:
   for n in range(16):
    z=-14.357-n*.76;qw=r.uniform(.73,1.431);sz=r.uniform(2.37,4.41)
    rock(g,edge+d*r.uniform(.1,.75),-2.117,z,qw,sz,1.18,col='829287',layers=3,moss=.73)
    if n%3==0:tree(g,edge-d*r.uniform(.32,1.07),1.37,z,r.uniform(3.81,6.748),'fir',False,False,'93a699')
    elif n%2==1:shrub(g,edge+d*.84,.134,z,1.481,'fern')
  for i in range(12):
   x=1.167+i*.626;z=-21.336+r.uniform(-.63,.63)
   rock(g,x,-2.15,z,1.28,r.uniform(1.73,3.02),1.612,col='8a948a',layers=3,moss=.62)
   if i in [0,1,2,9,10,11]:
    rock(g,x,-2.2,z+.37,1.057,r.uniform(3.46,4.19),1.736,col='999988',layers=3,moss=.84)
    shrub(g,x,1.32,z-.46,1.13,'fern')
  for i in range(13):
   x=1.33+r.uniform(.0,6.51);z=r.uniform(-25.61,-22.979)
   rock(g,x,-1.6,z,1.219,r.uniform(3.6,5.112),1.983,col='809288',layers=3,moss=.67)
   shrub(g,x,1.94,z,1.86,'briar')
 cascade(g,'UpperWeir',4.335,-1.761,-21.59,3.72,2.548)
 with g.group('Water_UpperWeirPool',(4.14,.70,-22.),role='water',folder='Water'):
  g.flat(2.29,-25.98,6.301,-21.45,.769,'pool','aabbaf')
 # A sheltered harbour opens in front of the landing. The far shore frames the boat.
 stream(g,'Harbour',-11.18,W-.04,13.706,38.,-1.798)
 skiff(g,-8.254,-1.746,16.324,1.31)
 with g.group('Pier_Reedbanks',(-7.,-1.68,16.),folder='Quays',double=True):
  for j in range(15):
   xx=-10.51+j*.5;zz=14.015+r.uniform(-.18,.19)
   rock(g,xx,-1.941,zz,r.uniform(.32,.74),r.uniform(.24,.688),r.uniform(.39,.725),col='858475',layers=2,moss=.39)
   if j<10 and j%3==0:shrub(g,xx,-1.26,zz,r.uniform(.49,.84),'fern')
  for xx in [-9.61,-6.19,-2.85,-.714,.824]:
   if xx>=-5.:g.block(xx,14.635,.19,.19)
   g.cylinder(xx,-2.51,14.635,.101,2.017,'oak','9b8264')
   g.cylinder(xx,-.843,14.635,.121,.126,'canvas','cfb983')
  g.block(-1.01,14.686,3.79,.118)
  for x0,x1 in [(-9.61,-6.19),(-2.85,-.714),(-.714,.824)]:
   for i in range(9):
    def pt(k):return (mix(x0,x1,k),-.76-.224*sin(k*pi),14.635+.074*sin(k*pi))
    g.beam(pt(i/9),pt((i+1)/9),.039,.042,'canvas','b89c6c')
  for j in range(57):
   x=-11.161+r.uniform(-.597,.42);z=14.1+j*.316
   rock(g,x,-1.942,z,r.uniform(.54,1.13),r.uniform(.773,1.36),r.uniform(.52,.986),col='959983',layers=2,moss=.83)
   shrub(g,x-.157,-1.117,z,r.uniform(.74,1.23),'fern')
  for x,z,s in [(-9.6,18.63,3.28),(-12.24,17.12,3.28)]:
   rock(g,x,-2.24,z,s*.883,1.28,s*.774,col='9a957c',layers=2,moss=.79)
   shrub(g,x,-1.08,z,s*.41,'fern')
  for i in range(32):
   x=-10.67+r.uniform(-.487,1.22);z=r.uniform(13.98,18.011)
   grass(g,x,-1.804,z,r.uniform(.479,1.162),True)
 # Story positions are kept separate from generated art so the quest can be edited independently.
 g.info['npcs']=[
  ['linn','keeper',-4.338,2.461,0.,1.55,'琳恩','front'],
  ['turin','trader',-6.19,2.99,0.,1.652,'图林','front'],
  ['aya','child',.071,2.56,0.,1.194,'小杏','left'],
  ['moss','miller',-1.312,4.928,0.,1.594,'磨坊主','left'],
  ['greta','weaver',-8.987,-6.592,H,1.54,'织娘','front'],
  ['nico','bard',-5.518,-8.508,H,1.566,'守钟人','front'],
  ['ward','guard',19.575,2.468,0.,1.616,'巡路人','left'],
  ['otto','sailor',.261,13.285,Q,1.548,'船夫','left'],
  ['crop','weaver',-13.656,2.603,0.,1.51,'果农','front'],
  ['hugh','sailor',10.765,-6.8,H,1.622,'木匠','left']]
 g.info['events'] += [['east','exit',22.982,.0,3.867],['board','post',9.428,.0,8.17],['way','post',18.76,0.,5.663],['inn','inn',-9.687,0.,.68],['bell','bell',-3.71,H,-8.938],['well','well',-12.635,.0,6.946]]
 for t in [('clock','钟楼',-3.73,-10.369,H,'bell'),('inn','琥珀旅店',-10.02,-2.453,0.,'inn'),('quay','渡船码头',-1.28,13.64,Q,'pier'),('mill','水磨坊',10.93,-2.85,0.,'mill'),('mart','秋果市',-6.86,2.25,0.,'shop'),('training','演武场',19.51,2.49,0.,'fight'),('east','望雁古道',23.68,3.867,0.,'exit')]:g.mark(*t)
 g.info["marks"].extend([['home', '露娜家', -23.63, -8.03, 1.69, 'house'], ['herbal', '药草铺', -20.85, 2.368, 0, 'shop'], ['school', '魔法学舍', *school_front(SCHOOL_DEPTH/2+.673), 0., 'school'], ['smith', '武器修理铺', 18.25, -8.52, 1.69, 'shop'], ['bakery', '面包房', -13.327+sin(2.8*pi/180)*2.923, -11.148+cos(2.8*pi/180)*2.923, 1.69, 'shop']])
 g.info.setdefault("offsets",{}).update({'home': [9, -29], 'herbal': [-7, -33], 'school': [0, -39], 'smith': [0, -33], 'bakery': [-19, -25]})
 from fringe import town_banks
 town_banks(g,H,Q)
 from province import gate
 key=gate(g,'fen',-4.036,Q,14.267,'S',2.08,False,'搭船穿过芦苇荡，前往芦湾水径西岸？',(-82,-27),True)
 g.info['transits'][key]['landing']=[-3.94,12.876]
 with g.group('Pier_SailingBanner',folder='Quays'):
  g.cylinder(-5.04,Q,14.433,.056,2.35,'oak','997951')
  g.card('sailflag',-5.527,Q+1.13,14.451,.97,1.23)
  g.ball(-5.04,Q+2.38,14.433,.085,'metal','efbf60')
  g.glow(-5.017,Q+1.37,14.41,2.47,.91)

 from academy import woodland
 woodland(g)
 g.write()
if __name__=='__main__':build()
