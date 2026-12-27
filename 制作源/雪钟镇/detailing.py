"""Historic district furnishings, separated by use for edits and occlusion tests."""
from streets import *
def trunk(n,x,y,z,s=1.):
 def pt(a,b,c):return (x+a*s,y+b*s,z+c*s)
 def branch(a,b,r,material='Bark'):
  n.beam(pt(*a),pt(*b),r*s,r*s,material)
 branch((0,-.16,0),(-.15,1.9,0),.375)
 branch((-.15,1.9,0),(.3,3.32,-.15),.258)
 branch((.3,3.32,-.15),(-.19,4.83,.1),.177)
 for j in range(13):
  a=.33+j*2.4
  h=1.35+j*.241
  r=(.5+1.98*math.sin((j+2)*math.pi/17.))*pick(.79,1.13)
  u,v=cos(a),sin(a);x0=-.15 if j<4 else .22
  p0=(x0,h,.04)
  p1=(r*u*.47,h+.42,r*v*.42)
  p2=(r*u*.76,h+.93,r*v*.77)
  p3=(r*u,h+pick(1.01,1.62),r*v)
  branch(p0,p1,.135);branch(p1,p2,.101);branch(p2,p3,.058)
  for t in (p1,p2,p3):
   b=(t[0]+pick(-.47,.42),t[1]+pick(.19,.61),t[2]+pick(-.43,.43))
   branch(t,b,.036)
   if rand.random()>.16:
    cx,cy,cz=pt(*b);rad=pick(.067,.143)*s
    for m in range(5):
     a=m*2*pi/5;f=pick(.7,1.21)
     n.prism([(cx+rad*f*q*cos(t),cy+rad*f*q*sin(t)) for t,q in [(a-.73,.11),(a-.4,.9),(a,1.28),(a+.4,.93),(a+.73,.11)]],cz,.045,'Blossom' if j%3 else 'Fold')
    n.beam((cx,cy,cz),(cx+.031,cy-.246*s,cz),.023,.048,'Banner')
   if t==p1:
    mid=pt(*p2)
    n.beam(pt(t[0],t[1]+.071,t[2]),(mid[0],mid[1]+.054,mid[2]),.048,.073,'Powder')
def festival():
 n=district.child('PaperBlossoms')
 for x,z,s in [(-.12,13.25,1.18),(11.08,5.44,.89),(-27.91,4.57,.78),(-43.36,-10.71,.64),(16.06,-14.98,.76)]:
  y=MAIN if z>0 else WEST if x<0 else HIGH
  n.tube(x,y+.16,z,1.13*s,1.09*s,.32,'Kerb',10)
  n.tube(x,y+.333,z,1.15*s,1.19*s,.15,'Arch',10)
  n.tube(x,y+.439,z,1.094*s,1.087*s,.09,'Powder',10)
  trunk(n,x,y+.42,z,s);circle_block(x,z,1.14*s,y)
 for x,z,y,angle in [(3.62,3.31,MAIN,0),(8.38,3.31,MAIN,0),(-38.1,5.6,MAIN,.37),(3.49,42.14,MAIN,0),(8.54,42.14,MAIN,0),(2,-16.78,HIGH,0),(10,-16.78,HIGH,0),(-28.11,-15.11,WEST,.4)]:
  p=n.child('Pennant_'+str(len(n.kids)),(x,y,z),angle)
  p.tube(0,.18,0,.21,.18,.36,'CutStone',8)
  p.tube(0,1.96,0,.061,.036,3.62,'Metal',8)
  p.box(.279,3.48,0,.91,.067,.083,'Bronze')
  p.tube(0,3.81,0,.092,.012,.24,'Golden',8)
  p.prism([(.081,3.41),(.698,3.41),(.698,2.2),(.386,1.949),(.081,2.2)],0,.035,'Banner')
  for sign in [-1,1]:
   for j in range(3):
    u,v=cos(pi*j/3),sin(pi*j/3)
    p.beam((.386+.22*u,2.81+.22*v,.027*sign),(.386-.22*u,2.81-.22*v,.027*sign),.036,.028,'Powder')
   p.box(.389,3.25,.027*sign,.573,.042,.034,'Fold')
  circle_block(x,z,.18,y)
def waterwheel():
 # suspended on the service side of the ice, leaving a full walkway at the foot of the dam
 x=-14.28;y=2.02;z=-3.72
 n=district.child('StoppedWheel',(x,y,z))
 for dz in [-.477,.477]:
  disk_ring(n,0,0,dz,2.355,.287,.191,'Timber',32)
  disk_ring(n,0,0,dz,2.389,.049,.231,'Metal',32)
  disk_ring(n,0,0,dz,1.974,.079,.156,'Bronze',32)
  for i in range(12):
   a=i*pi/6+.09
   n.beam((.12*cos(a),.12*sin(a),dz),(2.225*cos(a),2.225*sin(a),dz),.149,.138,'Bark')
   roundface(n,2.195*cos(a),2.195*sin(a),dz,.074,.256,'Bronze',8)
  roundface(n,0,0,dz,.444,.44,'Timber',12)
 roundface(n,0,0,0,.208,3.29,'Metal',12)
 for i in range(24):
  a=pi*i/12+.09
  def p(t,d):return (t*cos(a)-d*sin(a),t*sin(a)+d*cos(a))
  n.prism([p(t,d) for t,d in [(2.15,-.066),(2.537,-.066),(2.537,.066),(2.15,.066)]],0,1.23,'LightWood')
  if sin(a)>.46:drift(n,2.438*cos(a),2.456*sin(a),0,.38,.19,.71)
 for k in [-1,1]:
  n.box(0,-1.1,k*1.079,.472,3.97,.413,'Timber')
  n.box(0,.923,k*1.079,.661,.12,.69,'Powder')
  for s in [-1,1]:n.beam((s*.928,-2.13,1.079*k),(0,-.03,1.079*k),.187,.239,'Bark')
 for i in range(22):
  a=pick(-pi,pi)
  if sin(a)>.79:continue
  n.tube(cos(a)*2.245,sin(a)*2.245-.271,.663,pick(.008,.017),pick(.032,.067),pick(.36,.849),'Hoar',6)
 # covered bypass flume, shut gate and drive housing
 w=district.child('HeadRace')
 w.box(-15.25,1.36,-9.68,2.72,2.93,5.04,'Cliff',.21)
 w.box(-15.25,2.91,-9.68,2.91,.243,5.24,'Powder',.055)
 for j in [-1,1]:w.box(-15.25+j*1.4,3.13,-8.11,.192,.512,8.12,'Timber')
 w.box(-15.25,2.97,-7.87,2.68,.18,7.92,'Hoar')
 for j in range(10):w.tube(-16.53+.293*j,2.47,-4.0,.014,.116,pick(.81,1.41),'Ice',6)
def furnace():
 n=district.child('LittleSun',(32.66,MAIN,13.27))
 n.tube(0,.214,0,2.43,2.33,.428,'Kerb',16)
 n.tube(0,.53,0,2.093,2.072,.214,'Arch',16)
 n.tube(0,1.496,0,1.578,1.436,1.783,'Bark',12)
 n.tube(0,2.922,0,1.411,1.282,1.556,'Glow',12)
 for j in range(12):
  a=2*pi*j/12
  u,v=cos(a),sin(a)
  n.beam((1.54*u,.669,1.54*v),(1.308*u,3.79,1.308*v),.133,.148,'Metal')
  n.beam((1.44*u,3.79,1.44*v),(.611*u,4.676,.611*v),.117,.143,'Copper')
  n.tube(1.859*u,.903,1.859*v,.124,.099,.672,'Metal',8)
 for y,r in [(.679,1.74),(1.912,1.626),(2.262,1.632),(3.651,1.488),(3.943,1.446),(4.646,.674),(5.42,.65)]:
  n.tube(0,y,0,r,r,.165,'Copper',16)
 n.tube(0,4.24,0,1.387,.561,.766,'Metal',16)
 n.tube(0,5.,0,.533,.523,.876,'Slate',16)
 n.tube(0,5.56,0,.784,.142,.226,'Powder',12)
 for j in range(4):
  a=j*pi/2;u,v=cos(a),sin(a)
  n.beam((1.215*u,1.44,1.215*v),(2.089*u,1.44,2.089*v),.331,.343,'Copper')
  n.tube(2.089*u,.784,2.089*v,.17,.17,1.554,'Copper')
  n.tube(2.089*u,1.212,2.089*v,.227,.227,.153,'Bronze')
 for dz in [1.57,1.673]:
  roundface(n,0,1.313,dz,.574 if dz<1.6 else .46,.137,'Bronze' if dz<1.6 else 'Enamel',16)
 disk_ring(n,0,1.319,1.759,.392,.048,.068,'Metal',16)
 n.beam((0,1.31,1.81),(.221,1.578,1.81),.047,.03,'Metal')
 circle_block(32.66,13.27,2.412)
 n=district.child('HeatMain')
 for points,Y in [([(34.56,14.62),(38,15.48),(40,15.48),(40,10.48),(44.14,10.48)],MAIN),([(-21.3,11.33),(-23.68,15.51)],MAIN),([(-25.76,-9.17),(-29.87,-9.17),(-36.3,-9.17),(-40,-9.32)],WEST),([(-26.84,-21.36),(-24.65,-21.36),(-24.65,-27.36),(-43.77,-27.36)],WEST),([(25.86,3.1),(25.86,-1.94),(24.95,-2.15)],MAIN)]:
  for a,b in zip(points,points[1:]):
   for dy in [.366,.59]:n.beam(vec(a,Y+dy),vec(b,Y+dy),.148,.148,'Copper')
   count=math.ceil(math.dist(a,b)/1.8)
   for j in range(count+1):
    x=a[0]+(b[0]-a[0])*j/count;z=a[1]+(b[1]-a[1])*j/count
    n.box(x,Y+.358,z,.115,.718,.21,'Metal')
    n.box(x,Y+.729,z,.21,.058,.25,'Powder')
   segment(a,b,.198,Y)
def bench(n,x,y,z,angle):
 s=n.child('Rest%02d'%len(n.kids),(x,y,z),angle)
 for j in range(3):s.box(0,.46,j*.175-.164,2.195,.099,.156,'LightWood',.012)
 for j in range(2):s.box(0,.719+j*.216,-.236,2.195,.183,.074,'Timber',.013)
 s.box(0,1.051,-.236,2.208,.065,.134,'Powder',.019)
 for k in [-1,1]:
  s.box(k*.846,.525,-.24,.104,1.035,.103,'Metal')
  s.box(k*.846,.212,.194,.105,.416,.11,'Metal')
  s.box(k*.846,.359,0,.114,.119,.641,'Metal')
  s.box(k*.846,.681,0,.112,.094,.56,'Bronze')
  s.box(k*.846,.519,.208,.076,.33,.088,'Metal')
 if angle==0:block(x,z,2.22,.682,y)
 else:block(x,z,.682,2.22,y)
def crate(o,x,y,z,u=1.,h=.82,d=.9):
 o.box(x,y+h*.5,z,u-.06,h-.046,d-.054,'Wood',.028)
 for k in [-1,1]:
  for v in [-1,1]:o.box(x+k*(u*.5-.047),y+h*.5,z+v*(d*.5-.047),.095,h,.092,'Timber')
  for yy in [.064,h-.064]:o.box(x,y+yy,z+k*d*.5,u,.111,.058,'Timber')
  o.beam((x-u*.4,y+.098,z+k*d*.5),(x+u*.4,y+h-.114,z+k*d*.5),.064,.047,'Oak')
def sled(n,x,y,z,a):
 s=n.child('Sledge%02d'%len(n.kids),(x,y,z),a)
 for k in [-1,1]:
  s.box(.622*k,.113,0,.119,.148,2.547,'Timber',.028)
  s.beam((k*.622,.117,-1.207),(k*.622,.542,-1.695),.127,.148,'Timber')
  for dz in [-.783,.82]:s.box(k*.622,.25,dz,.13,.353,.14,'Bark')
  s.box(k*.681,.602,-.085,.097,.235,2.235,'Timber',.02)
 for j in range(7):s.box(0,.412,-.987+j*.303,1.41,.087,.286,'LightWood')
 crate(s,0,.461,.44,1.16,.902,.844)
 for j in [-1,1]:
  s.tube(j*.301,.852,-.459,.288,.223,.794,'Fold',9)
  s.tube(j*.301,1.29,-.459,.102,.197,.137,'LightWood',8)
 for j in [-1,1]:s.box(.408*j,1.385,.454,.036,.037,.904,'Rope')
 block(x,z,1.77,3.28,y)

def towncraft():
 # mail drop, supply yard, hand bell, timekeeper's stalls and snow shovels
 n=district.child('WinterErrands')
 for x,z,f in [(14.11,18.866,MAIN),(-2.4,11.8,MAIN),(-39.32,5.69,MAIN),(11.61,48.64,MAIN),(-29.14,-15.07,WEST),(27.19,-15.81,HIGH)]:
  n.box(x,f+.44,z,.162,.912,.19,'Timber')
  n.box(x,f+1.116,z,.651,.626,.391,'Banner',.043)
  n.box(x,f+1.219,z+.194,.391,.058,.031,'Recess')
  n.box(x,f+1.023,z+.21,.243,.137,.029,'Fold')
  n.box(x,f+1.441,z,.727,.097,.478,'Bark',.012)
  n.box(x,f+1.52,z,.758,.087,.491,'Powder',.032)
  circle_block(x,z,.277,f)
 # Pine-lined stop with an open gate at the end of the playable approach.
 for x,z in [(6.64,60.27),(13.5,60.27)]:
  n.box(x,MAIN+1.881,z,.41,3.802,.408,'Timber',.037)
  n.box(x,MAIN+.426,z,.706,.886,.706,'Stone',.037)
  n.box(x,MAIN+3.881,z,.598,.237,.599,'Cap',.027)
  lamp(n,x,MAIN+3.92,z,1.16,.9)
  circle_block(x,z,.282)
 n.box(10.06,MAIN+3.3,60.27,7.109,.198,.372,'Timber')
 for k in range(15):
  x=6.91+k*.448;h=MAIN+3.21-.35*math.sin(pi*k/14.)
  n.box(x,h,60.29,.031,.467,.061,'Rope')
  n.tube(x,h-.224,60.29,.087,.045,.147,'Bronze',7)
 for x,z,y,a in [(-37.41,4.46,MAIN,.07),(21.846,3.122,MAIN,-.028),(-42.98,5.017,MAIN,.067),(-44.75,18.228,MAIN,-.21),(-26.148,-15.626,WEST,.21),(35.65,3.419,MAIN,0.),(1.77,46.246,MAIN,.16)]:
  r=n.child('Trade_%02d'%len(n.kids),(x,y,z),a)
  for sign in [-1,1]:
   r.box(sign*1.029,.473,0,.122,.95,.872,'Timber')
   r.box(sign*1.037,1.303,-.29,.091,2.064,.119,'Timber')
  for j in range(4):r.box(0,.932,-.339+j*.221,2.4,.081,.206,'LightWood')
  r.box(0,.48,.399,2.12,.745,.061,'Wood')
  for sign in [-1,1]:r.beam((sign*-1.018,.822,.449),(sign*1.018,.183,.449),.088,.053,'Timber')
  r.box(0,2.361,-.216,2.46,.117,.135,'Bark')
  for i in range(7):
   u=-1.118+.37*i
   r.beam((u,2.429,-.681),(u,2.264,.691),.067,.363,'Banner' if i%2==0 else 'Fold')
   r.box(u,2.168,.697,.36,.202,.051,'Banner' if i%2==0 else 'Fold',.029)
  drift(r,.32,2.366,-.241,.946,.109,.341)
  for j in [-1,0,1]:
   r.box(j*.663,1.041,.03,.615,.173,.584,'Timber',.019)
   for k in range(5):
    r.tube(j*.663+pick(-.218,.22),1.157,pick(-.14,.19),.083,.042,.171,'LightWood' if j%2 else 'Fold',7)
  block(x,z,2.389,1.078,y)
 # Backed by the stone walls, the wheel and its axle never cut the walkway.
 for x,z,y in [(-5.7,22.99,MAIN),(12.7,23.6,MAIN),(-47.12,9.91,MAIN),(-29.46,21.24,MAIN),(-29.14,-10.12,WEST),(26.83,-12.51,HIGH),(-5.44,-11.92,HIGH),(8.97,48.41,MAIN)]:
  if x==-5.7:continue
  n.tube(x,y+.432,z,.347,.384,.866,'Timber',12)
  for dy in [.127,.713]:n.tube(x,y+dy,z,.385,.392,.067,'Metal',12)
  drift(n,x,y+.877,z,.408,.083,.411)
  circle_block(x,z,.38,y)

def furnish():
 towncraft()
 festival();waterwheel();furnace()
 n=district.child('LanternPost')
 for y,points in [(MAIN,[(1.95,24.2),(10.05,24.2),(-4.57,5.72),(-4.57,11.27),(13.48,5.56),(22.49,5.6),(26.14,10.75),(36.91,5.69),(43.8,10.42),(-25.82,6.03),(-31.72,5.73),(-38.2,11.23),(-47.6,5.37),(1.85,47.34),(11.02,51.86),(21.52,22.31),(-29.9,18.36),(34.51,17.41)]),(HIGH,[(-.69,-16.98),(12.86,-16.82),(20.02,-15.89),(32.41,-16.06),(40.89,-14.96)]),(WEST,[(-36.02,-15.45),(-44.13,-15.42),(-48.58,-10.18)]),(LOW,[(-12.66,14.51),(-12.48,4.63),(-11.98,-1.05)])]:
  for x,z in points:lamp(n,x,y,z,2.927 if y!=LOW else 2.19);circle_block(x,z,.2,y)
 n=district.child('Provisioning')
 for x,z,y,a in [(10.63,50.26,MAIN,-.126),(2.794,54.02,MAIN,.189),(-29.81,13.93,MAIN,.048),(-46.43,15.57,MAIN,-.19),(-21.952,-18.4,WEST,.2)]:sled(n,x,y,z,a)
 for x,z,y in [(-.06,51.28,MAIN),(-7.63,50.19,MAIN),(-36.17,19.16,MAIN),(-36.95,19.16,MAIN),(-26.81,-17.26,WEST),(41.67,17.93,MAIN),(42.73,17.65,MAIN),(-25.09,12.4,MAIN)]:
  crate(n,x,y,z);block(x,z,1.08,1.,y)
 n=district.child('RestStops')
 for x,z,y,a in [(-.096,16.29,MAIN,pi/2),(10.79,13.62,MAIN,-pi/2),(-32.27,11.38,MAIN,0),(-40.77,5.62,MAIN,0),(20.6,5.11,MAIN,0),(14.14,-11.22,HIGH,0),(36.41,-11.53,HIGH,0),(-38.08,-10.4,WEST,0),(-9.21,16.13,LOW,-pi/2),(14.19,44.3,MAIN,0)]:bench(n,x,y,z,a)
