"""Snowbell. Frosted blue slate, log construction, cut granite and steam wrought copper."""
from province import *
ICE='e1f0ff';COP='e1ae64';SHADOW='737f93'
def rime(g,a,b,step=.285,depth=.42):
 L=lens(sub(a,b));cnt=max(2,int(L/step));rng=g.r
 g.beam(a,b,.114,.154,'powder','f4f9ff')
 for i in range(cnt):
  if rng.random()<.42:continue
  q=add(a,mul(sub(b,a),(i+rng.uniform(.23,.82))/cnt))
  d=rng.uniform(.21,1.18)*depth;w=rng.uniform(.047,.114)
  g.pole(q,add(q,(.018,-d,.036)),w,.009,'floe',ICE,5)
def cap(g,x,y,z,w,h,n=8):
 g.cylinder(x,y,z,w,.117,'ivory','e5e1cf',sides=n)
 g.cylinder(x,y+.111,z,w*1.04,h*.208,'scaleice','d9e5f7',w*.73,n)
 g.cylinder(x,y+h*.208+.106,z,w*.731,h*.792,'scaleice','b9cadc',.028,n)
 for i in range(n):
  t=tau*i/n
  g.beam((x+sin(t)*w*.73,y+h*.208+.106,z+cos(t)*w*.73),(x,y+h+.16,z),.057,.062,'metal',COP)
 g.ball(x,y+h+.143,z,min(.169,w*.177),'metal','edc071',8,1.42)
 g.cylinder(x,y+h+.121,z,.036,.569,'metal','d7bb7c',.014,7)
def threshold(g,z,w,first=.116,two=True):
 for i in range(2 if two else 1):
  h=(i+1)*first;d=.576-i*.305
  g.box(0,h*.5-.021,z+d,w-i*.183,h+.042,.551,'step','bbc8d5')
  g.doorstep(0,h,z+d,w-i*.183,.551)
def cottage_north(g,name,x,y,z,w=5.8,d=4.57,h=3.67,a=0.,index=0,walk=True):
 r=g.r;front=d*.5;rise=w*(.542+.047*(index%3));c='a5907d' if index%3 else '8793a2'
 with g.at(x,y,z,a),g.group('Cabin_'+name,folder='Houses',double=True):
  g.info.setdefault('houses',[]).append([x,z])
  if walk:g.block(0,0,w+.194,d+.16)
  else:g.box(0,-1.84,0,w+.19,3.69,d+.19,'granite','9299a5')
  g.box(0,.41,0,w+.081,1.031,d+.145,'granite','c3ced1')
  g.box(0,(h+.931)*.5,0,w,h-.91,d,'winlog' if index%3 else 'granite','e7dddd' if index%3 else 'dee5ef')
  for h1 in [.142,.934,h-.13]:
   g.box(0,h1,0,w+.266,.182,d+.277,'granite' if h1<.3 else 'oak',c,bottom=True)
  for s in [-1,1]:
   xx=w*.5*s
   g.box(xx,h*.5,front,.305,h+.24,.35,'oak','8c7467')
   for j in range(8):
    yy=1.084+j*(h-.989)/8
    g.pole((xx,yy,front-.254),(xx,yy,front+.242),.138,.138,'oak','a08269',8)
   g.card('frostwin',xx*.66,1.141,front+.127,w*.245,1.473)
   g.glow(xx*.66,1.964,front+.261,2.642,1.01)
   g.box(xx*.66,1.142,front+.189,w*.243,.119,.301,'powder','e1ecf2')
   if h>4.4:g.card('frostwin',xx*.526,3.116,front+.123,1.29,1.321)
   with g.at(xx,0,0,s*pi*.5):
    for j in [-1,1]:
     g.card('frostwin',j*d*.229,1.131,.105,1.26,1.352)
     g.glow(j*d*.229,1.79,.21,2.01,.62)
    g.box(0,1.514,.013,.171,2.994,.182,'oak','967358')
   for dz in [-1,1]:
    g.beam((xx*.857,h-.854,dz*front),(xx*1.122,h-.161,dz*(front+.33)),.184,.153,'oak','87664f')
  g.card('frostdoor',0,.124,front+.112,1.985,2.594)
  if walk:threshold(g,front+.063,2.29,.104)
  g.glow(0,2.037,front+.323,2.66,.912)
  cheek(g,0,0,0,w,d,h,rise,'winlog','scaleice','d9d4cc','93745f','e2edff',True,1.16)
  # Where snow falls off the steeper roof planes, stepped scalloped slate shows through.
  for s in [-1,1]:
   f=front+.539
   for dz in [-1,1]:
    g.beam((0,h+rise+.109,dz*f),(s*w*.546,h-.091,dz*f),.18,.251,'powder','f1f6ff')
   g.box(s*w*.557,h-.018,0,.197,.172,d+1.14,'powder','f4f6ff')
   rime(g,(s*w*.553,h-.106,-f),(s*w*.553,h-.106,f),.237,.714)
   g.box(s*w*.247,h+.557,front+.123,.093,1.114,.097,'oak','8b7264')
   g.beam((s*w*.491,h+.023,front+.113),(s*w*.069,h+rise*.793,front+.113),.168,.156,'cedar','b39168')
  g.card('clockface' if index in [2,5,8] else 'frostwin',0,h+.337,front+.178,1.493,1.509)
  g.box(0,h+.21,front+.154,w*.65,.165,.123,'oak','b09874')
  g.beam((-w*.323,h+.285,front+.181),(w*.323,h+.285,front+.181),.092,.1,'powder',ICE)
  if index%2==1:
   g.card('frostflag',-w*.446,1.526,front+.414,.838,1.591)
   g.beam((-w*.53,3.154,front+.396),(-w*.348,3.154,front+.396),.081,.081,'metal',COP)
  chimney(g,w*.313,h+.071,-.57,.75,rise*.876+.667)
  if index%2==0:
   for s in [-1,1]:
    g.pole((s*.86,2.385,front+.743),(0,3.082,front+.743),.092,.086,'oak','967555',6)
    g.face([(0,3.082,front+.037),(0,3.082,front+.81),(s*1.068,2.451,front+.81),(s*1.068,2.451,front+.037)],'powder',ICE)
    rime(g,(0,3.082,front+.833),(s*1.047,2.457,front+.833),.137,.24)
def cathedral(g,x,y,z):
 """A twin-spired basilica around an indexed rose window. Front plane at local z=0."""
 r=g.r
 with g.at(x,y,z),g.group('Cathedral_Nave',folder='Minster',double=True):
  g.info.setdefault('silhouette',[]).append(['church',x,z-5.163,5.54]);g.block(0,-5.163,15.07,10.693)
  g.box(0,3.533,-5.45,9.444,7.366,10.56,'ivory','e5e5df')
  cheek(g,0,0,-5.45,9.43,10.503,7.283,4.193,'ivory','scaleice','e4e5e8','b2b4b5','cfdfee')
  for yy,th,mat,clr in [(.321,.64,'granite','b0acaa'),(.702,.192,'ivory','e4e2df'),(3.952,.191,'granite','adad9f'),(7.288,.218,'ivory','e1dee2')]:
   g.box(0,yy,-5.496,10.09,th,10.95,mat,clr)
  for s in [-1,1]:
   for i in range(4):
    with g.at(4.709*s,0,-2.33-i*2.332,s*pi/2):
     g.card('glass',0,1.524,.069,1.582,4.264)
     g.box(1.073,2.833,.363,.479,5.76,.831,'ivory','b4bdcc')
     cap(g,1.073,5.706,.412,.397,1.565)
   g.beam((0,11.503,.257),(s*4.878,7.03,.257),.217,.319,'ivory','f5f2e5')
   g.beam((0,11.71,.22),(s*4.984,7.14,.22),.144,.361,'powder',ICE)
   xx=s*3.164
   g.box(xx,3.334,.048,.548,6.817,.802,'ivory','c7cccd')
   for yy in [.23,1.28,3.93,6.611]:
    g.box(xx,yy,.173,.764,.228,.937,'granite','ced1c9')
   g.card('glass',s*2.687,4.507,.139,.697,2.071)
   # Set narrow winter glass louvres into the two stone reveals above the nave.
   with g.at(s*1.488,8.114,.117):
    for i in range(5):
     a=mix(-.331,.331,i/5);b=mix(-.331,.331,(i+1)/5)
     def point(t):return (t,1.174-.569*abs(t/.331)**1.513,.057)
     g.face([(a,0,.057),(b,0,.057),point(b),point(a)],'starlead','c3d4e9',[(.5+a*.559,.837),(.5+b*.559,.837),(.5+b*.559,.837-point(b)[1]*.57),(.5+a*.559,.837-point(a)[1]*.57)])
     g.beam(point(a),point(b),.07,.09,'ivory','dce2db')
    for k in [-1,1]:
     g.beam((k*.348,-.03,.055),(k*.348,.615,.055),.071,.102,'ivory','e2eff3')
    g.box(0,-.021,.062,.856,.128,.137,'ivory','d3d1c3')
   cap(g,xx,6.756,.218,.414,1.905)
   g.card('frostflag',s*3.228,1.495,.711,1.,2.195)
  # Twin open belfries, bell cages, corner pinnacles and tapering copper ribs.
  for s in [-1,1]:
   with g.at(5.445*s,0,-1.409),g.group('Cathedral_Westwork',folder='Minster',double=True):
    g.box(0,4.286,0,3.557,8.627,3.41,'granite','c0cbe0')
    for yy,ww,d in [(.251,3.853,.532),(.795,3.84,.177),(3.878,3.839,.263),(4.084,3.947,.096),(7.217,3.912,.322),(7.514,3.84,.126),(8.638,3.892,.367),(11.049,3.942,.279)]:
     g.box(0,yy,0,ww,d,ww,'ivory','d5d5d5',bottom=True)
     g.box(0,yy+d*.46+.044,0,ww+.034,.103,ww+.041,'powder',ICE)
    for k in range(4):
     with g.at(0,0,0,k*pi/2):
      if k==0 or k%2==1:
       g.card('glass',0,1.065,1.826,1.502,2.519)
       g.glow(0,2.433,1.895,2.,.834)
       g.card('clockface' if s<0 and k==0 else 'sunrose',0,4.626,1.852,2.12,2.109)
       g.card('glass',0,7.622,1.837,.751,.938)
      g.box(-1.535,4.276,1.549,.517,8.712,.761,'ivory','becacf')
      g.box(-1.535,9.773,1.549,.461,2.412,.476,'ivory','e4e7e7')
      g.beam((-1.535,10.032,1.549),(-.697,10.922,1.549),.224,.244,'ivory','dee1df')
      g.beam((1.535,10.032,1.549),(.697,10.922,1.549),.224,.244,'ivory','dee1df')
      cap(g,-1.59,11.257,1.59,.394,1.631)
      rime(g,(-1.824,8.827,1.974),(1.824,8.827,1.974),.238,.556)
    cathedral_bell(g,s)
    cap(g,0,11.244,0,2.101,4.626)
  # Stone tracery and archivolt; the painted glass sits inside real mouldings.
  g.pole((0,6.135,-.021),(0,6.135,.111),1.937,1.937,'granite','727787',28)
  g.card('sunrose',0,4.381,.165,3.524,3.524)
  for i in range(32):
   a=tau*i/32;b=tau*(i+1)/32
   def pt(t,d=.0):return (cos(t)*(1.892+d),6.14+sin(t)*(1.892+d),.245)
   g.beam(pt(a),pt(b),.174,.147,'ivory','e8eee7')
   if i%4==0:g.ball(*pt(a,.079),.109,'metal',COP,7)
  for s in [-1,1]:
   for i in range(2):
    q=s*(1.63+i*.283)
    g.box(q,1.29,.299,.219,2.719,.341,'ivory','d2d8de')
    g.box(q,.371,.311,.412,.781,.521,'granite','9dabbc')
    def apex(t):return (q*cos(t*1.571),2.59+1.589*sin(t*1.571)+i*.221*t,.274)
    for j in range(8):g.beam(apex(j/8),apex((j+1)/8),.197,.269,'ivory','ebeadf')
  g.card('portal',0,.161,.237,3.293,3.997)
  threshold(g,.228,3.718,.112)
  g.glow(0,3.15,.65,4.751,1.366)
  g.glow(0,6.21,.551,3.698,1.241)
  g.card('clockface',0,8.61,.053,1.484,1.484)
  cap(g,0,11.314,-6.,1.13,4.183)
  g.cylinder(0,11.34,.132,.066,1.462,'metal',COP,sides=8)
  g.ball(0,12.56,.132,.212,'metal',COP,10)
  for i in range(8):
   t=tau*i/8;g.beam((0,12.56,.132),(.577*cos(t),12.56+.577*sin(t),.132),.063,.078,'metal',COP)


def pipe(g,nodes,radius=.163,color='ca9457',clamps=True):
 for a,b in zip(nodes,nodes[1:]):
  g.pole(a,b,radius,radius,'copper',color,10)
  g.ball(*a,radius*1.061,'copper',color,9)
  if clamps:
   v=unit(sub(b,a))
   for t in [.11,.83]:
    c=add(a,mul(sub(b,a),t))
    g.pole(c,add(c,mul(v,.091)),radius*1.237,radius*1.237,'metal','ada698',10)
 g.ball(*nodes[-1],radius*1.047,'copper',color,8)
def furnace(g,x,y,z):
 with g.at(x,y,z),g.group('The_Little_Sun',folder='Foundry',double=True):
  g.info.setdefault('silhouette',[]).append(['sun',x,z,3.09]);g.block(0,0,6.7,5.743)
  for yy,r,h,m,c,r2 in [(-.216,3.335,.441,'granite','b2b2ac',3.21),(.211,3.13,.377,'rivets','a69886',3.02),(.568,2.939,.134,'metal','daa763',2.96),(.687,2.632,3.857,'rivets','a29f9b',2.542),(4.51,2.744,.317,'metal','ad8856',2.747),(4.73,2.682,1.31,'copper','e9b97c',1.759),(6.02,1.733,.339,'rivets','ada38e',1.719),(6.33,1.583,.635,'copper','cf9661',.918),(6.934,1.114,.256,'metal','dbb776',1.092),(7.17,.898,.42,'rivets','afa38c',.857)]:
   g.cylinder(0,yy,0,r,h,m,c,r2,20)
  for i in range(16):
   with g.at(0,0,0,i*tau/16):
    g.box(0,2.563,2.575,.172,3.758,.227,'copper','eab877')
    g.beam((0,4.667,2.686),(0,6.119,1.755),.137,.167,'metal','d5a566')
    g.ball(0,4.611,2.726,.101,'metal','ebbe69',7)
    if i not in (0,1,15):
     for k in range(4):g.box(.413,1.844+.378*k,2.558,.493,.092,.096,'ember','fec65a')
  for s in [-1,1]:
   pipe(g,[(s*1.63,3.76,2.189),(s*2.31,4.54,2.189),(s*2.926,4.54,2.189),(s*3.296,4.134,2.189),(s*3.296,1.29,2.189),(s*3.78,.849,2.189),(s*4.99,.849,2.189),(s*5.397,.118,2.189),(s*5.397,-.341,2.189)],.239,'f0bb7f')
   g.block(s*4.239,2.174,2.699,.596)
   g.cylinder(s*2.04,3.56,-.966,.502,3.29,'rivets','9d907b',sides=12)
   for hh in [5.11,6.48,6.91]:
    g.cylinder(s*2.04,hh,-.966,.621,.176,'metal','d29b5c',sides=12)
   g.info['smoke'].append([x+s*2.04,y+7.066,z-.971,.642])
   g.card('pressure',s*2.436,1.522,2.46,.891,.89)
   g.card('cog',s*1.853,3.517,2.632,1.146,1.141)
   g.pole((s*2.998,.029,-1.281),(s*2.998,5.176,-1.281),.211,.221,'copper','d1a057',9)
   g.ball(s*2.998,5.22,-1.281,.254,'metal',COP,8)
  g.info['smoke'].append([x,y+7.583,z,.791])
  g.pole((0,2.678,2.173),(0,2.678,2.921),1.726,1.736,'metal','c1904a',32)
  g.pole((0,2.678,2.854),(0,2.678,3.027),1.52,1.519,'rivets','6e655a',32)
  g.pole((0,2.678,3.009),(0,2.678,3.103),1.306,1.306,'ember','c56723',32)
  g.glow(0,2.67,3.21,6.108,2.73,'ff7c27')
  for i in range(16):
   t=tau*i/16
   g.ball(1.604*cos(t),2.678+1.604*sin(t),2.954,.092,'metal',COP,8)
  with g.group('Foundry_SolarEscapement',(0,2.678,3.216),role='wheel',speed=.189,folder='Foundry',double=True):
   for i in range(12):
    t=tau*i/12
    a=(.52*cos(t),2.678+.52*sin(t),3.219)
    b=(1.332*cos(t+.376),2.678+1.332*sin(t+.376),3.197)
    g.beam(a,b,.131,.133,'metal','a66736')
   g.pole((0,2.678,3.147),(0,2.678,3.283),.644,.625,'copper','ae642e',18)
   g.pole((0,2.678,3.243),(0,2.678,3.317),.453,.421,'ember','e6ce67',16)
   g.card('cog',0,2.008,3.349,1.341,1.34)
def winter_garden(g,x,y,z):
 with g.at(x,y,z),g.group('Steam_Glasshouse',folder='Foundry',double=True):
  g.info.setdefault('silhouette',[]).append(['glass',x,z,3.1]);g.block(0,0,7.091,4.883)
  g.box(0,.368,0,6.947,.838,4.764,'granite','b6b7ad')
  g.box(0,1.699,0,6.728,1.964,4.547,'verdigris','b4cbba')
  for s in [-1,1]:
   for i in range(6):
    xx=-2.817+i*1.12
    g.card('glass',xx,.812,s*2.311,1.057,1.81,'c3e3bd')
    g.glow(xx,1.546,s*2.411,2.421,.96)
    g.box(xx-.557,1.752,s*2.302,.102,2.081,.124,'metal','a77b53')
   for k in range(12):
    shrub(g,-3.14+k*.569,.797,s*2.492,g.r.uniform(.416,.936),'fiddle')
  g.box(0,2.637,0,7.145,.187,4.88,'metal','b5975a')
  for j in range(8):
   a=pi*j/8;b=pi*(j+1)/8
   def crownpt(u,t):return (u,2.656+1.827*sin(t),2.393*cos(t))
   for k in range(7):
    xx=-3.462+k*.992
    g.face([crownpt(xx,a),crownpt(xx+.992,a),crownpt(xx+.992,b),crownpt(xx,b)],'floe','9abbb9')
    g.beam(crownpt(xx,a),crownpt(xx,b),.113,.113,'metal','a7834c')
   g.beam(crownpt(-3.51,a),crownpt(3.51,a),.084,.091,'metal','a89164')
   g.beam(crownpt(3.464,a),crownpt(3.464,b),.117,.117,'metal','ba8a43')
   for s in [-1,1]:g.face([(3.462*s,2.591,0),crownpt(3.462*s,a),crownpt(3.462*s,b)],'floe','bdcfcb')
  rime(g,(-3.54,2.745,2.457),(3.54,2.745,2.457),.22,.39)
  g.card('frostdoor',0,.148,2.601,1.64,2.314)
  threshold(g,2.494,2.144,.114)
  glasswork(g)



def clockworks(g,x,y,z,w,d,h,a,index):
 # Masonry repair guilds have a transverse roof, transparent clock showroom and a conical stair turret.
 with g.at(x,y,z,a),g.group('Guild_Roundhouse',folder='Houses',double=True):
  g.info.setdefault('houses',[]).append([x,z])
  g.block(0,0,w+.195,d+.15)
  s=1 if index in [2,4] else -1
  f=d*.5
  g.box(0,h*.5,0,w,h,d,'granite','b7c1cc')
  for hh in [.217,2.994,h-.143]:
   g.box(0,hh,0,w+.146,.231,d+.183,'ivory','c2bfae')
  with g.at(0,0,0,pi*.5):
   cheek(g,0,0,0,d,w,h,d*.49,'winlog','scaleice','d4d2cb','888581','b8c5d9',True,1.29)
  rime(g,(-w*.5-.45,h-.151,f*1.132),(w*.5+.45,h-.151,f*1.132),.18,.473)
  g.card('frostdoor',0,.151,f+.112,1.767,2.51)
  threshold(g,f+.091,2.05,.11)
  g.glow(0,1.92,f+.182,2.521,1.042)
  for k in range(2):
   xx=-s*(w*.222+k*w*.15)
   g.card('glass',xx,.942,f+.136,.706,1.79)
   g.glow(xx,1.66,f+.221,2.144,.664)
  if h>4.251:
   for k in [-1,0,1]:g.card('frostwin',k*w*.259,3.28,f+.177,1.321,1.33)
  # Set the rounded stair tower into the front corner rather than duplicating the gabled cottages.
  with g.at(s*w*.338,0,f-.336):
   radius=w*.209
   g.block(0,.18,radius*1.776,radius*1.66)
   g.cylinder(0,-.01,0,radius,h+1.33,'ivory','c1c1b7',sides=12)
   for hh in [.157,.673,2.73,h+1.13]:
    g.cylinder(0,hh,0,radius+.121,.204,'granite','b3c4dd',sides=12)
   for t in [-1,0,1]:
    with g.at(0,0,0,t*pi/3):
     g.card('glass',0,.968,radius+.015,radius*.944,1.359)
     g.glow(0,1.763,radius+.123,1.936,.73)
   g.card('clockface',0,h-.788,radius+.083,radius*1.44,radius*1.44)
   cap(g,0,h+1.336,0,radius*1.213,2.254)
   g.card('frostflag',0,.974,radius+.141,.793,1.392)
  chimney(g,-s*w*.341,h+.213,-.434,.581,2.512)
  for sign in [-1,1]:
   with g.at(sign*w*.5,0,0,sign*pi*.5):
    g.card('frostwin',0,1.25,.132,1.62,1.541)
    g.card('pressure',0,h+.161,.178,.936,.924)


def cathedral_bell(g,s):
 """Cast bronze bells have their own trunnions, yokes, clappers and concentric decoration."""
 z=.29
 g.box(0,10.862,z,2.733,.144,.418,'oak','866e54')
 for xs in [-1,1]:
  g.box(xs*.622,10.741,z,.163,.439,.344,'metal','d2a766')
  g.pole((xs*.626,10.602,z-.32),(xs*.626,10.602,z+.326),.126,.147,'metal','d7b16d',10)
 with g.group('Bell_Sunrise' if s<0 else 'Bell_Evening',(0,10.588,z),'bellswing',side=s,folder='Minster',double=True):
  g.box(0,10.584,z,1.351,.204,.252,'oak','a2784b')
  g.pole((0,10.588,z-.588),(0,10.588,z+.479),.109,.103,'metal','d6ad68',12)
  for xx in [-.237,.237]:
   g.cylinder(xx,10.195,z,.081,.36,'metal','edc985',.086,8)
  scale=.942 if s>0 else 1.
  for a,b,h,k,mat,tone in [(8.994,.821,.111,.849,'metal','e7ca85'),(9.105,.849,.069,.811,'copper','d4a461'),(9.174,.811,.163,.654,'metal','a28259'),(9.337,.654,.211,.558,'copper','b99362'),(9.548,.558,.519,.508,'copper','c7a771'),(10.067,.508,.113,.439,'metal','cfad67'),(10.18,.439,.098,.282,'metal','f2ca84')]:
   g.cylinder(0,a,z,b*scale,h,'metal' if a==9.548 else mat,tint(tone,1.17),k*scale,20)
  for h,r in [(9.06,.866),(9.323,.682),(9.464,.613),(9.922,.549),(9.988,.544)]:
   g.cylinder(0,h,z,r*scale,.04,'metal','efd084',r*scale,20)
  g.cylinder(0,8.896,z,.041,.278,'metal','b29758',.073,8)
  g.ball(0,8.956,z,.152,'metal','e8b85d',10,1.12)
  for j in range(8):
   with g.at(0,0,z,j*pi*.25):
    g.ball(0,9.747,.536*scale,.069,'metal','edce8d',7,1.817)
    g.beam((-.082,9.743,.54*scale),(.084,9.743,.54*scale),.049,.047,'metal','f9cd78')


def watch_inn(g,x,y,z,w,d,h,a):
 """The stopped watch. Guest bays cantilever over the warm brick ground floor."""
 with g.at(x,y,z,a),g.group('Inn_HearthBay',folder='Houses',double=True):
  g.info.setdefault('houses',[]).append([x,z])
  g.block(0,0,w+.156,d+.183)
  f=d*.5
  g.box(0,.14,0,w+.203,.563,d+.241,'granite','b8c6da')
  g.box(0,1.607,0,w,2.548,d,'ivory','beb7af')
  g.box(0,2.834,0,w+.472,.322,d+.436,'oak','a78269')
  g.box(0,3.769,0,w+.39,1.626,d+.387,'winlog','dcc7af')
  g.card('frostdoor',0,.165,f+.128,1.888,2.603)
  threshold(g,f+.076,2.181,.107)
  for s in [-1,1]:
   xx=s*(w*.5-.743)
   g.box(xx,.717,f+.131,1.007,.711,.456,'granite','bcc5d2')
   g.card('glass',xx,1.043,f+.223,1.025,1.497)
   g.glow(xx,1.763,f+.358,2.32,.956)
   g.box(s*(w*.5-.031),1.516,f+.116,.241,2.947,.268,'oak','a57857')
   g.beam((s*(w*.5-.071),1.65,f+.151),(s*(w*.5+.129),2.822,f+.924),.19,.173,'cedar','c29868')
   with g.at(w*.5*s,0,0,pi*.5*s):
    for j in [-1,1]:
     g.card('frostwin',j*.988,1.009,.128,1.192,1.439)
     g.card('frostwin',j*.988,3.154,.261,1.171,1.27)
     g.glow(j*.988,1.588,.238,1.913,.607)
  g.box(0,2.94,f+.539,w+.762,.246,1.258,'cedar','98734e',bottom=True)
  g.box(0,3.082,f+.561,w+.773,.103,1.205,'powder',ICE)
  for i in range(3):
   xx=(i-1)*1.634
   g.card('frostwin',xx,3.171,f+.272,1.418,1.287)
   g.glow(xx,3.731,f+.476,2.37,.973)
  for i in range(11):
   xx=(i-5)*.519
   g.box(xx,3.451,f+1.095,.115,.802,.127,'oak','a17148')
   if i%2==0:g.ball(xx,3.873,f+1.095,.091,'metal','d3ae72')
  g.box(0,3.79,f+1.095,5.392,.137,.123,'oak','cca16f')
  g.box(0,3.901,f+1.095,5.408,.083,.147,'powder',ICE)
  for s in [-1,1]:
   g.box(s*2.615,3.737,f+.702,.113,1.664,.162,'cedar','ac7f55')
   g.box(s*2.609,3.774,f+.636,.149,.143,.948,'cedar','a17452')
  # A steep hipped lower roof and flatter upper cap shed snow onto the overhanging balcony.
  courses=[(4.562,w*.5+.68,f+.96),(6.417,w*.5-.375,f-.486),(7.089,w*.5-1.026,.037)]
  for i in range(2):
   l,rx,rz=courses[i];t,ux,uz=courses[i+1]
   def edge(xx,zz,yy):
    return [(-xx,yy,zz),(xx,yy,zz),(xx,yy,-zz),(-xx,yy,-zz)]
   low=edge(rx,rz,l);high=edge(ux,uz,t)
   for k in range(4):
    j=(k+1)%4
    g.face([low[k],low[j],high[j],high[k]],'scaleice','b5c9ec',[(0,1.194),(2.27,1.194),(2.15,0),(.113,0)])
    g.beam(low[k],high[k],.155,.176,'powder',ICE)
    g.beam(low[k],low[j],.132,.181,'powder' if i else 'cedar',ICE if i else '926e53')
  rime(g,(-3.009,4.649,f+.968),(3.009,4.649,f+.968),.213,.4)
  g.box(0,7.097,0,2.86,.163,.184,'powder',ICE)
  # The pocket watch is recessed into a dormer, held by a bronze pendant crown.
  g.box(0,5.497,f+.258,1.985,1.959,1.336,'winlog','beada3')
  g.pole((0,5.571,f+.804),(0,5.571,f+1.018),.908,.889,'metal','d6ab65',22)
  g.card('clockface',0,4.745,f+1.043,1.652,1.651)
  g.ball(0,6.548,f+1.014,.165,'metal','f2ce8f',9,1.403)
  for s in [-1,1]:
   g.face([(0,7.082,f-.746),(0,7.082,f+1.207),(1.242*s,6.179,f+1.207),(1.242*s,6.179,f-.746)],'scaleice','d9e0e8')
   g.beam((0,7.094,f+1.231),(1.264*s,6.189,f+1.231),.169,.198,'powder',ICE)
   g.face([(0,7.037,f+.934),(1.231*s,6.133,f+.934),(0,6.175,f+.934)],'winlog','c1a48b')
  with palette(g,wall='granite',tile='copper'):
   chimney(g,-1.692,4.432,-.576,.697,3.334)
  g.glow(0,2.158,f+.496,2.261,.83)
  g.card('frostflag',-2.48,1.296,f+.617,.814,1.479)
  g.beam((-2.839,2.759,f+.609),(-1.954,2.759,f+.609),.093,.1,'metal',COP)



def glasswork(g):
 # A heated lean-to porch projects just beyond the ice. Tall vent louvres
 # exhaust the humid air so the round panes above the beds do not frost over.
 with g.group('Glasshouse_Heat_Exchange',folder='Foundry',double=True):
  g.box(0,4.454,.072,4.362,.196,1.001,'verdigris','afab7b')
  g.box(0,4.737,.076,4.169,.543,.874,'winlog','9b8e85')
  for i in range(5):
   xx=(i-2)*.819
   g.box(xx,4.738,.548,.718,.361,.084,'starlead','ccdae5')
   for dy in (-.109,.047):
    g.beam((xx-.359,4.726+dy,.591),(xx+.359,4.726+dy,.596),.059,.07,'metal','987549')
  g.box(0,5.036,.053,4.681,.171,1.379,'metal','a68354')
  g.box(0,5.179,.047,4.743,.157,1.422,'powder',ICE)
  for side in [-1,1]:
   # Water supply, return, valve wheel and copper pressure receiver.
   pipe(g,[(side*3.217,-.16,2.609),(side*3.217,.542,2.609),(side*1.096,.542,2.607),(side*1.096,2.564,2.602)],.08,'d3a26c')
   pipe(g,[(side*3.371,-.147,2.623),(side*3.371,2.555,2.549),(side*2.941,3.332,2.271)],.083,'cb9954')
   g.cylinder(side*3.307,.089,2.643,.262,.956,'copper','d39b55',.252,10)
   g.cylinder(side*3.307,1.016,2.643,.298,.123,'metal','bc9a61',.26,10)
   g.card('pressure',side*3.307,.936,2.922,.441,.458)
   g.block(side*3.306,2.575,.491,.527)
   g.glow(side*2.049,1.706,2.886,2.57,.684)
   # Snowbreak porch and triangular gable held by two cantilever brackets.
   g.beam((side*.986,1.997,2.488),(side*.978,2.727,3.193),.137,.142,'cedar','b88d62')
   g.box(side*.976,2.694,2.784,.121,.128,.868,'metal','bd954d')
   g.face([(0,3.597,3.359),(1.269*side,2.653,3.359),(1.269*side,2.653,1.429),(0,3.597,1.429)],'verdigris','a5c6b8',[(0,.715),(.7,.715),(.7,0),(0,0)])
   g.beam((0,3.599,3.38),(1.299*side,2.65,3.38),.158,.131,'powder',ICE)
   g.face([(0,2.692,3.237),(1.174*side,2.692,3.237),(0,3.498,3.237)],'starlead','d9dee8',[(.51,.67),(.51+.349*side,.67),(.51,.316)])
  g.box(0,2.675,3.291,2.377,.112,.124,'metal','bf9956')
  g.box(0,3.051,3.289,.09,.735,.071,'metal','b58b41')
  g.cylinder(0,3.489,3.068,.052,.637,'metal','cfbb77',.022,7)
  g.ball(0,4.153,3.066,.106,'metal','e0b76a',9)
  for xx in [-1.657,1.657]:
   g.cylinder(xx,5.164,0.,.171,.447,'copper','d7aa71',.147,8)
   g.cylinder(xx,5.49,0.,.223,.119,'metal','c99c5e',.209,9)
   g.info['smoke'].append([*g.pos((xx,5.613,0.)),.16])

