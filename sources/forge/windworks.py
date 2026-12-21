"""Field hydraulic works. Curved canvas vanes drive a chain pump, not a grain mill."""
from province import *
from math import exp

def pump(g,x,y,z,conduit=True):
 # The three timbers of the open cap carry a vertical shaft and link to a bucket chain.
 with g.at(x,y,z):
  g.block(0,0,4.105,4.11)
  g.info.setdefault('silhouette',[]).append(['scoop',x,z,2.339])
  with g.group('ScrewPump_Headworks',folder='Windworks',double=True):
   g.cylinder(0,-.52,0,2.499,1.022,'wall','a38e6a',2.376,12)
   g.cylinder(0,.49,0,2.41,.19,'basalt','d7c19b',2.419,12)
   g.cylinder(0,.668,0,2.332,1.368,'adobe','f3daa5',1.898,12)
   g.cylinder(0,1.983,0,2.233,.336,'cedar','ae7956',2.213,12)
   g.cylinder(0,2.308,0,2.318,.134,'metal','cb9954',2.235,12)
   for i in range(6):
    with g.at(0,0,0,i*pi/3):
     g.beam((0,.41,2.32),(0,2.115,1.996),.216,.269,'oak','8f5b39')
     g.beam((0,2.224,1.807),(0,5.293,1.132),.263,.267,'cedar','995635')
     g.beam((0,2.462,1.715),(1.066,5.213,.577),.119,.143,'cedar','c5844d')
     g.beam((0,2.462,1.719),(-1.066,5.215,.577),.112,.148,'cedar','bb824a')
     g.cylinder(0,2.409,1.787,.224,.273,'metal','d49d5d',.213,8)
     g.beam((0,4.481,1.306),(0,5.22,2.188),.148,.191,'oak','b67546')
     g.beam((0,2.444,2.133),(0,3.269,2.133),.081,.086,'metal','ac764b')
     g.beam((0,3.231,2.133),(1.847,3.231,1.066),.084,.073,'cedar','d69857')
   g.cylinder(0,2.314,0,.369,3.451,'metal','83513d',.351,12)
   for h in [2.63,4.821]:
    g.cylinder(0,h,0,.746,.21,'metal','bf8842',.744,14)
    for i in range(12):
     with g.at(0,0,0,i*tau/12):g.box(0,h+.096,.746,.157,.164,.177,'metal','dec177')
   g.cylinder(0,5.179,0,2.437,.188,'cedar','8e5e3b',2.469,12)
   g.cylinder(0,5.363,0,2.578,.621,'copper','ba905f',1.061,12)
   g.cylinder(0,5.352,0,2.602,.077,'metal','d8ac6c',2.424,12)
   for i in range(12):
    t=tau*i/12
    g.beam((2.593*cos(t),5.363,2.593*sin(t)),(1.067*cos(t),6.012,1.067*sin(t)),.064,.073,'metal','b78a42')
   g.cylinder(0,5.983,0,1.074,.204,'metal','daa557',.955,12)
   g.pole((0,1.523,1.883),(0,1.523,2.485),.72,.733,'metal','76543f',14)
   g.card('pressure',0,.842,2.51,1.408,1.409)
   for s in [-1,1]:
    g.pole((s*.88,.3,2.181),(s*.88,2.582,2.181),.126,.105,'copper','e1ad68',10)
    g.pole((s*.88,2.582,2.181),(s*.88,2.582,1.12),.108,.108,'copper','cc9955',10)
    g.card('farmflag',s*1.677,1.08,1.845,.82,1.223)
    g.glow(s*1.284,2.303,1.948,2.083,.64)
   g.box(0,.04,2.549,2.417,.157,.829,'step','cfb17d')
   g.doorstep(0,.119,2.549,2.417,.829)
  with g.group('ScrewPump_Cloth',(0,6.184,0),'windshaft',folder='Windworks',speed=.416,double=True):
   g.cylinder(0,6.044,0,.177,5.015,'oak','8b533b',.117,10)
   for h in [6.33,10.325]:
    g.cylinder(0,h,0,.584,.24,'metal','ce8951',.486,12)
   g.cylinder(0,10.789,0,.425,.604,'metal','ecc06a',.067,10)
   g.card('farmflag',.546,10.609,0,1.175,1.258)
   # Wrapped, convex fabric with a curved belly, double selvage and two madder-dyed bands.
   for i in range(4):
    def node(t,f,slit=0.):
     ang=i*pi*.5-.226+t*.802+f*.113
     rad=.638+2.257*t+.368*sin(t*pi)+.129*sin(f*pi)+slit
     return (rad*cos(ang),6.489+f*3.941-.073*sin(pi*t),rad*sin(ang))
    for f in [0.,1.]:
     g.beam((0,6.489+3.941*f,0),node(0,f),.137,.133,'cedar','c9894a')
    for k in range(7):
     a=k/7.;b=(k+1)/7.
     for lo,hi,mat,col in [(0.,.081,'canvas','b64931'),(.081,.674,'sunsail','ffe7b4'),(.674,.806,'canvas','b9432d'),(.806,.869,'sunsail','f5d88e'),(.869,.915,'canvas','a74628'),(.915,1.,'sunsail','ffe1a7')]:
      g.face([node(a,lo),node(b,lo),node(b,hi),node(a,hi)],mat,col,[(a,1-lo),(b,1-lo),(b,1-hi),(a,1-hi)])
     for f in [0.,1.]:g.beam(node(a,f),node(b,f),.082,.09,'cedar','965533')
     if k in [0,3,6]:g.beam(node(a,0,.022),node(a,1,.022),.056,.07,'cedar','b87842')
    g.beam(node(1.,0.),node(1.,1.),.072,.076,'cedar','915839')
 if not conduit:return
 # Water intake ends behind the tower. Hoops are aligned to the conduit axis.
 with g.group('ScrewPump_Conduit',folder='Windworks',double=True):
  for a,b in [((x,y+.923,z-1.174),(x,y+.923,z-2.615)),((x,y+.923,z-2.615),(4.32,y+.923,z-2.615)),((4.32,y+.923,z-2.615),(4.32,-.943,z-2.615))]:
   g.pole(a,b,.265,.264,'copper','bb854c',12)
   L=lens(sub(a,b))
   for j in range(ceil(L/1.76)+1):
    t=j/ceil(L/1.76)
    p=add(a,mul(sub(b,a),t))
    g.pole(add(p,mul(unit(sub(b,a)),-.072)),add(p,mul(unit(sub(b,a)),.072)),.334,.334,'metal','765c44',10)
  for xx in [5.335,8.372,11.385]:
   g.box(xx,y+.422,z-2.615,.579,.894,.744,'wall','bf9c77')
  g.block(8.889,z-2.615,8.975,.691)

def washgate(g,level):
 # Retaining wall: three descending flumes and a geared portcullis over the central sluice.
 x=.89;z=-24.326
 with g.at(x,level,z),g.group('Crown_Sluice',folder='Windworks',double=True):
  g.box(0,-.939,-.92,11.44,4.838,1.875,'wall','baa98a')
  g.box(0,1.368,-.67,12.02,.31,1.932,'basalt','e5c998')
  for i,s in enumerate([-1,0,1]):
   xx=s*2.607
   g.box(xx,-.61,.084,2.289,3.641,.286,'oak','68563e')
   for j in range(4):g.box(xx,.091+j*.316,.275,2.197,.291,.15,'cedar','977454')
   for h in [.215,1.105]:g.box(xx,h,.352,2.352,.146,.117,'metal','695940')
   g.box(xx,-.019,.379,2.198,.147,.522,'basalt','baa777')
   g.card('cog',xx,.321,.461,.737,.747)
   g.cylinder(xx,1.37,-.136,.086,1.155,'metal','aa7442',.105,9)
   g.card('cog',xx,2.03,.173,.921,.914)
  for xx in (-5.144,-3.89,-1.279,1.279,3.89,5.144):
   k=1. if abs(xx)<4. else 1.33
   g.box(xx,-.112,.009,.642*k,5.924,.987,'wall','c6bfa5')
   g.box(xx,1.437,.191,.892*k,.393,1.291,'basalt','d6bf92')
   g.box(xx,2.831,.111,.814*k,.21,1.201,'basalt','ead3a9')
   g.box(xx,3.01,.111,.581*k,.167,.801,'metal','996442')
  for zz in (.063,-1.31):
   g.box(0,2.216,zz,10.64,.256,.22,'cedar','a37449')
   g.box(0,2.513,zz,10.746,.125,.219,'oak','a57d51')
  for s in [-1,1]:
   for i in range(4):
    with g.at(s*(6.237+i*1.45),0,-.68-.213*i):
     g.box(0,.694,0,1.61,1.968-i*.174,1.697,'wall','b8a987')
     g.box(0,1.663-i*.087,0,1.634,.187,1.809,'basalt','ccad89')
   g.card('farmflag',4.536*s,.333,.783,.779,1.418)
   g.glow(4.43*s,1.736,.626,2.483,.68)
 for i in (-1,0,1):cascade(g,'HarrowHead',x+2.558*i,-.761,z+.48,1.733 if i else 2.018,level+.834)

def folded_hills(g):
 # The west ridge is a wooded saddle. Wheat starts on the far side of the feeder canal.
 def height(x,z):
  f=sat((-z-23.91)/14.)
  a=max(0.,-z-27.)
  col=sin(.156*x+.211*z)+.773*cos(.284*x-.087*z)
  ridge=1.+.62*cos(x*.098+z*.23)
  cut=1.-.892*exp(-((x+22.77)*.158)**2)
  return 1.974+f*(2.214+1.38*col+ridge*3.76*cut)+.131*a
 def fartrail(z):
  return -22.4+.061*(z+24.)+2.89*sin((z+24.)*.16)*ramp(.0,5.,-z-24.)
 def grass(x,z,h,b,a):
  d=abs(x-fartrail(z))-1.727+.14*sin(x*.63+z*1.384)
  return height(x,z),ramp(-.59,.46,d),.966
 field(g,'FoldedUplands',-74.,-69.721,74.,-24.15,1.73,'trail',False,.828,'d0c39d',base=1.03,custom=grass)
 with g.group('Hill_Contour',folder='Groves',double=True):
  for i in range(95):
   xx=-22.36+g.r.choice([-1,1])*g.r.uniform(2.233,5.18)
   zz=g.r.uniform(-34.73,-24.19)
   xx+=fartrail(zz)+22.36
   plant(g,xx,height(xx,zz)-.053,zz,g.r.uniform(.6,1.237),'fen')
 forest(g,'LarchPickets',(-67.,-43.1,-4.68,-24.88),height,221,'fen',(4.386,9.98),[(fartrail(v),v,3.369) for v in [-24,-27,-30,-33,-36,-39]],gap=1.721)
 forest(g,'CanalWalk',(-13.61,-47.,8.76,-29.63),height,46,'fen',(3.371,6.13),gap=1.794)
 forest(g,'GoldenSpur',(9.721,-44.73,59.,-27.106),height,66,'gold',(2.917,6.373),gap=1.86)
 from harvest import fieldcrop,field_skirts
 fieldcrop(g,'HighOats',(3.432,-44.21,57.36,-24.298),height,.914,far=True)
 field_skirts(g)
 washgate(g,1.974)
 backdrop(g,'autumn',-3.49,-47.263,34.271,-49,49,side=False)

