"""Whitesail. Salt brick bonded to iron, iron to ships' timbers. The old street is 6.4 m down."""
from province import *
from winter import pipe,threshold
SEA='46848c';BRASS='d7a568';STEEL='676e76';WHITE='ded4bc'
def sea_block(g,box):
 g.info['boatblocks'].append(list(box))
def waterhouse(g,name,x,z,w,d,roof_y,walk=True,flood=-6.42,kind=0):
 """Two or three actually modelled storeys below the flood gauge. The roof is a public square."""
 u=x+w;v=z+d;cx=x+w*.5;cz=z+d*.5
 with g.group('Warehouse_'+name,folder='OldTown',double=True):
  g.box(cx,(flood+roof_y)*.5,cz,w,roof_y-flood,d,'saltbrick' if kind%2==0 else 'hull','cfb8a3',top=False)
  for yy in [flood+.22,flood+2.97,flood+5.77,roof_y-.24]:
   if yy>roof_y:continue
   g.box(cx,yy,cz,w+.24,.27,d+.22,'granite' if kind%2==0 else 'rivets','9b9191',bottom=True)
  for side,(ox,oz,angle,L) in enumerate([(cx,v,0.,w),(u,cz,pi*.5,d),(cx,z,pi,w),(x,cz,-pi*.5,d)]):
   with g.at(ox,0,oz,angle):
    cnt=max(2,round(L/2.793))
    for i in range(cnt):
     xx=L*((i+.5)/cnt-.5)
     if side==0 and i==cnt//2:g.card('hatch',xx,flood+.146,.139,1.716,2.401)
     else:g.card('darkglass',xx,flood+.891,.119,1.849,1.58)
     g.card('darkglass',xx,flood+3.612,.108,1.831,1.564)
     g.card('porthole',xx,roof_y-1.565,.117,.89,.896)
     g.box(xx,roof_y-.195,.07,L/cnt-.047,.266,.362,'granite','9aa7a3')
     for h in [.884,1.244]:
      g.box(xx-L/cnt*.418,roof_y-h,.074,.093,.332,.124,'rivets','797579')
    for sign in [-1,1]:
     g.box((L*.5-.115)*sign,(roof_y+flood)*.5,.081,.252,roof_y-flood,.213,'rivets','b39f8b')
    # seaweed on the old lintels, discoloured stone line at the most recent high water.
    for j in range(int(L)):
     if g.r.random()<.52:
      yy=g.r.uniform(.42,.87)
      g.card('ivy',g.r.uniform(-L*.485,L*.485),.022,.197,.685,yy,'709274',lean=-.097,flip=j%2==0)
  if walk:
   g.floor(x,z,u,v,roof_y)
   # The light bake samples vertices. A single roof quad only sees corner
   # lamps, turning the whole street blue even under a working lantern.
   # Maintain the exact bounds and world-space stone UVs across each cut.
   nx,nz=ceil(w/.60),ceil(d/.60)
   for j in range(nz):
    for i in range(nx):
     g.flat(mix(x,u,i/nx),mix(z,v,j/nz),mix(x,u,(i+1)/nx),mix(z,v,(j+1)/nz),roof_y,'seapath','d1c5b7',3.145)
   g.info['terrain'].append([name,x,z,u,v,roof_y,'seapath'])
  else:g.flat(x,z,u,v,roof_y,'rainset','c1b5ac')
 sea_block(g,(x-.21,z-.21,u+.21,v+.21))
 g.info.setdefault('floodline',[]).append([name,x,z,u,v,flood,roof_y])
def harbormaster(g,name,x,y,z,w,d,h,style=0,walk=True):
 """Narrow merchant houses with Dutch step gables, crane beams and tin mansards."""
 g.info.setdefault('houses',[]).append([x,z])
 f=d*.5
 with g.at(x,y,z),g.group('Chandlery_'+name,folder='Houses',double=True):
  if walk:g.block(0,0,w+.19,d+.17)
  g.box(0,h*.5,0,w,h,d,'saltbrick' if style%3!=2 else 'hull','d1b7ac')
  g.box(0,.233,0,w+.18,.481,d+.149,'granite','a6a9a1')
  for yy in [2.886,h-.113]:g.box(0,yy,0,w+.261,.221,d+.197,'ivory' if style%2==0 else 'rivets','afa18c')
  for s in [-1,1]:
   g.card('cabinlight' if walk else 'porthole',w*.331*s,1.234,f+.088,w*.219,w*.219)
   g.box(s*(w*.5-.061),h*.5,f+.092,.241,h,.256,'ivory','c3b5a1')
   g.cylinder(s*(w*.5-.186),.126,f+.308,.069,h-.239,'copper',BRASS,sides=6)
   with g.at(s*w*.5,0,0,pi*.5*s):
    for xx in [-d*.222,d*.222]:
     g.card('seawin' if walk else 'darkglass',xx,.911,.089,d*.38,1.461)
     if h>4.563:g.card('seawin' if walk else 'darkglass',xx,3.344,.089,d*.38,1.465)
  if h>4.56:
   for j in [-1,1]:
    g.card('seawin' if walk else 'darkglass',j*w*.201,3.219,f+.14,w*.36,1.541)
    g.box(j*w*.201,3.193,f+.174,w*.381,.127,.273,'ivory','b0a894')
    g.glow(j*w*.201,3.894,f+.31,2.487,.787)
  g.card('hatch',0,.164,f+.134,1.786,2.277)
  if walk:threshold(g,f+.063,2.12,.105)
  g.glow(0,1.76,f+.47,2.5,1.088)
  if style%3==1:
   # Shallow curved corrugated workshop shed with steel hoops.
   for j in range(12):
    def q(t,depth):return ((w*.5+.259)*cos(pi*t),h+1.617*sin(pi*t),depth)
    t=j/12;b=(j+1)/12
    g.face([q(t,f+.249),q(b,f+.249),q(b,-f-.254),q(t,-f-.254)],'searoof','a6d0ca',[(w*t*.64,1.47),(w*b*.64,1.47),(w*b*.64,0),(w*t*.64,0)])
    for zz in [-f-.199,f+.183]:
     g.face([(0,h-.041,zz),q(t,zz),q(b,zz)],'hull','b8cdcc')
     g.beam(q(t,zz+.102),q(b,zz+.102),.111,.147,'metal',BRASS)
   g.card('cabinlight' if walk else 'porthole',0,h+.189,f+.226,1.032,1.022)
  else:
   cheek(g,0,0,0,w,d,h,2.506,'saltbrick','searoof','c6a698','96805f','9ebeb7',scale=.53)
   for j in range(5):
    ww=(w+.214)*(1.-.17*j)
    g.box(0,h+.546*j+.227,f+.187,ww,.586,.373,'saltbrick','d4ac9c')
    g.box(0,h+.546*j+.502,f+.187,ww+.149,.123,.51,'ivory','c9c4ad')
   g.card('cabinlight' if walk else 'porthole',0,h+.464,f+.475,1.191,1.192)
   g.beam((0,h+2.03,f-.238),(0,h+2.032,f+1.518),.155,.203,'oak','846349')
   g.beam((0,h+1.438,f+.351),(0,h+2.,f+1.049),.109,.121,'oak','8d6d51')
   g.cylinder(0,h+1.024,f+1.421,.042,1.077,'metal',BRASS,sides=7)
   g.card('cog',0,h+1.849,f+1.492,.452,.451)
  # Cast iron sign bracket and a steamer vent on the flat party wall.
  g.card('sailflag',-w*.408,1.319,f+.508,.811,1.487)
  g.box(-w*.408,2.861,f+.471,1.02,.114,.162,'metal',BRASS)
  g.cylinder(w*.266,h,-d*.236,.183,2.216,'rivets','958273',sides=9)
  g.cylinder(w*.266,h+2.124,-d*.236,.31,.146,'metal',BRASS,sides=9)
def sea_light(g,x,y,z,blue=True,solid=True):
 if solid:g.block(x,z,.459,.457)
 with g.at(x,y,z):
  for h,r,l,mat,c in [(0,.267,.33,'rivets',STEEL),(.337,.128,1.821,'metal','768080'),(.66,.17,.088,'copper',BRASS),(1.79,.217,.122,'metal',BRASS),(2.03,.292,.136,'metal','604c39'),(2.599,.352,.098,'metal','73573e')]:
   g.cylinder(0,h,0,r,l,mat,c,sides=8)
  g.cylinder(0,2.686,0,.353,.259,'searoof',SEA,.066,8)
  g.card('lamp',0,2.034,.01,.467,.76)
  g.glow(0,2.361,.044,2.74,1.173)
  for s in [-1,1]:g.box(s*.207,2.371,0,.045,.494,.045,'metal','6d593c')
def quay(g,key,label,x,z,y=2.16):
 # Shore landing is down a flight from the roofs. Every pier is separate from the boat navigation mesh.
 bottom=.52;stair=3.71;end=z+stair+2.041
 stepway(g,'Berth_'+key,x,z,z+stair,3.18,bottom,y,True)
 wharf(g,key,(x-1.891,z+stair,x+1.891,end),bottom)
 sea_block(g,(x-1.889,z,x+1.889,end+.046))
 with g.group('Berth_Flags',folder='Quays'):
  g.cylinder(x-1.754,bottom,end-.235,.081,2.965,'oak','a48a69',sides=8)
  g.block(x-1.754,end-.235,.196,.211)
  g.box(x-2.13,bottom+2.766,end-.235,1.027,.087,.091,'metal','dbab6e')
  g.card('sailflag',x-2.173,bottom+1.398,end-.225,.878,1.348)
  g.card('buoy',x+1.387,bottom+.437,end-.228,.691,.701)
  sea_light(g,x+1.687,bottom,end-.243)
  g.cylinder(x-1.754,bottom+2.867,end-.235,.109,.124,'aether','74edf3',sides=7)
 shore=[x,end-.801];wet=[x,end+2.061]
 g.info['quays'].append(dict(key=key,title=label,shore=shore,wet=wet,heading=pi))
 visit(g,key,'quay',x,bottom,end-.653,label,'蓝旗上的绳子拴着一条平底小船。','board')
 point(g,key,label,x,end-.716,bottom,'pier',66,2)
def patrol(g):
 """A controllable 3.42 m clinker-built skiff. Local -Z is its bow."""
 with g.group('Boat_Player',role='pilot',folder='Quays',double=True):
  for side in [-1,1]:
   def p(t,w,y):return (side*w*max(0.,sin(pi*t))**.537,y+(.237 if t<.5 else .176)*(2*t-1)**4,-1.712+3.424*t)
   for j in range(14):
    a=j/14;b=(j+1)/14
    for lo,hi,u,v,material,tone in [(-.142,.182,.381,.566,'hull','947e6d'),(.182,.419,.566,.691,'hull','a3c2bf'),(.419,.516,.691,.698,'canvas','ecd6aa')]:
     g.face([p(a,u,lo),p(b,u,lo),p(b,v,hi),p(a,v,hi)],material,tone)
    g.beam(p(a,.691,.516),p(b,.691,.516),.082,.097,'cedar','bc8863')
    g.face([p(a,0,.215),p(b,0,.215),p(b,.587,.215),p(a,.587,.215)],'cedar','926448')
   g.beam((side*.271,.467,-.822),(side*.976,.427,.671),.056,.07,'oak','d6b689')
   g.beam((side*.976,.427,.671),(side*1.182,.357,1.181),.138,.053,'oak','b69360')
  for zz in [-.762,0,.788]:
   g.box(0,.344,zz,1.099 if zz else 1.263,.117,.293,'cedar','cfad7e')
  g.cylinder(0,.519,1.345,.059,.88,'oak','bd915b',sides=7)
  g.card('sailflag',.212,.768,1.354,.468,.611)
  g.cylinder(0,.527,-1.348,.118,.219,'aether','b9eaec',sides=8)


def lighthouse(g,x,y,z):
 with g.at(x,y,z),g.group('Signal_Light',folder='Signal',double=True):
  g.info.setdefault('silhouette',[]).append(['beacon',x,z,2.49]);g.block(0,0,4.746,4.738)
  for h,H,r0,r1,s,c in [(-.34,.73,2.68,2.464,'granite','a4a6aa'),(.39,.273,2.561,2.521,'ivory','cec6b4'),(.637,2.84,2.361,2.13,'ivory','e3d7c1'),(3.46,1.339,2.137,2.011,'saltbrick','dd7763'),(4.787,2.257,2.014,1.836,'ivory','dfd6c6'),(6.991,1.269,1.834,1.716,'saltbrick','d47259'),(8.232,1.338,1.713,1.616,'ivory','ebe8d8'),(9.52,.432,1.716,2.317,'granite','afaeb1'),(9.928,.226,2.348,2.349,'rivets','bf995e'),(10.151,.292,1.659,1.671,'ivory','ddd7c6'),(12.674,.252,1.836,1.798,'metal',BRASS),(12.871,1.262,1.814,.513,'searoof','8bb9b6'),(14.121,.239,.646,.576,'copper',BRASS)]:
   g.cylinder(0,h,0,r0,H,s,c,r1,24)
  g.card('hatch',0,.151,2.43,1.969,2.877)
  threshold(g,2.399,2.472,.113)
  for i in range(16):
   t=tau*i/16;u=tau*(i+1)/16
   def at(t,r,h):return (r*cos(t),h,r*sin(t))
   g.pole(at(t,2.13,10.14),at(t,2.13,11.03),.053,mat='metal',col='906d4b',sides=6)
   for h in [10.49,11.024]:g.beam(at(t,2.13,h),at(u,2.13,h),.043,.047,'metal','d39e62')
   if i%2==0:
    g.pole(at(t,1.439,10.245),at(t,1.439,12.768),.09,mat='metal',col=STEEL,sides=8)
    g.beam(at(t,1.781,12.879),at(t,.501,14.122),.091,.103,'metal','c2a16c')
   if i%4==0:
    with g.at(0,0,0,t):
     for yy,zz in [(5.318,2.021),(8.404,1.752)]:g.card('cabinlight',0,yy,zz,.937,.944)
  g.cylinder(0,10.573,0,.764,1.937,'fresnel','bfd8ce',.773,12)
  for j in range(5):g.cylinder(0,10.571+j*.402,0,.787,.038,'metal',BRASS,sides=12)
  g.glow(0,11.478,.519,5.5,2.081)
  g.cylinder(0,14.251,0,.07,1.585,'copper',BRASS,sides=8)
  g.card('sailflag',-.611,14.386,.019,1.141,1.328)
def steamer(g,x,y,z,a,scale=1.,tag='Steamer'):
 with g.at(x,y,z,a),g.group('Ship_'+tag,role='boat',folder='Shipping',double=True):
  # Segmented flare gives both the deck and hull their own sheer, instead of a solid rectangle.
  L=9.355*scale
  for side in [-1,1]:
   def p(t,width,hh):
    amp=(max(.0001,sin(t*pi))**.346)
    return ((t*2.-1.)*L,(hh+.83*(2*t-1)**4)*scale,amp*width*side*scale)
   for i in range(23):
    t=i/23;u=(i+1)/23
    for w,b,h,m,c,k in [(1.3,2.322,-.33,'rivets','9a765e',.58),(2.322,2.62,.58,'hull','82a6b8',1.837),(2.62,2.612,1.837,'ivory','dcceae',2.05)]:
     g.face([p(t,w,h),p(u,w,h),p(u,b,k),p(t,b,k)],m,c)
    g.face([p(t,0.,1.99),p(u,0.,1.99),p(u,2.639,1.99),p(t,2.639,1.99)],'cedar','c19e6e')
    g.beam(p(t,2.623,2.083),p(u,2.623,2.083),.139,.139,'oak','ae8862')
    g.beam(p(t,2.587,2.934),p(u,2.587,2.934),.068,.071,'metal','b18c56')
    g.beam(p(t,2.587,2.049),p(t,2.587,2.941),.063,.068,'metal','b8985f')
    if i%2==1:
     a0,b0,c0=p((i+.45)/23,2.56,.867)
     g.card('porthole',a0,b0,c0,.607*scale,.607*scale)
  for i in [-1,1]:
   xx=i*2.641*scale
   g.box(xx,3.101*scale,0,5.232*scale,2.258*scale,3.79*scale,'wash','ddd7c6')
   g.box(xx,4.259*scale,0,5.491*scale,.227*scale,4.131*scale,'verdigris','a0c0b8')
   for j in [-1,0,1]:g.card('seawin',xx+j*1.633*scale,2.789*scale,1.931*scale,1.328*scale,1.122*scale)
   g.cylinder(i*1.78*scale,4.367*scale,0,.731*scale,3.224*scale,'rivets','77828a',sides=12)
   for k in [4.433,6.172,7.434]:g.cylinder(i*1.78*scale,k*scale,0,.791*scale,.234*scale,'copper','ea965b',sides=12)
   g.info['smoke'].append([*g.pos((i*1.78*scale,7.658*scale,0)),.951])
   g.cylinder(i*6.333*scale,1.961*scale,0,.124*scale,6.939*scale,'oak','a67755',.081*scale)
   g.beam((i*6.333*scale,8.831*scale,0),(i*8.88*scale,3.261*scale,0),.041,.041,'canvas','c9ab86')
   g.card('sailflag',i*6.333*scale-.546*scale,7.186*scale,.033,1.081*scale,1.46*scale)
  g.beam((-6.326*scale,8.861*scale,0),(6.326*scale,8.861*scale,0),.036,.036,'metal','918573')
  g.card('cog',0,.103,2.781*scale,3.99*scale,3.991*scale)
def davit(g,x,y,z,s=1):
 with g.at(x,y,z),g.group('Crane_Quay',folder='Shipping',double=True):
  g.block(0,0,1.367,1.33)
  g.cylinder(0,-.078,0,.821,.53,'granite','929da4')
  g.cylinder(0,.441,0,.582,4.06,'rivets','8e8070',.329)
  for p in [-1,1]:
   g.beam((0,2.483,p*.18),(s*4.632,5.263,p*.18),.217,.198,'copper','c4905f')
   g.beam((0,4.361,p*.18),(s*4.651,5.284,p*.18),.158,.158,'metal',BRASS)
  g.card('cog',0,2.959,.566,1.526,1.528)
  g.card('cog',s*4.484,4.859,.277,.813,.809)
  for k in [-1,1]:g.cylinder(s*4.511,1.907,k*.09,.032,3.321,'metal','746758',sides=5)
  g.ball(s*4.522,1.943,0,.192,'metal',BRASS)
  g.card('buoy',s*4.516,1.241,.084,.724,.726)
def floodmarks(g,x,y,z):
 with g.at(x,y,z),g.group('FloodGauge',folder='OldTown'):
  g.cylinder(0,-6.67,0,.164,9.49,'rivets',STEEL,sides=8)
  g.box(0,-1.87,0,.432,9.41,.231,'wash','e4d9b9')
  for i in range(18):
   g.box(0,-6.42+.5*i,.121,.401,.213,.069,'canvas','ac3030' if i%2 else '383b38')
  g.box(0,2.569,0,.991,.697,.27,'hull','b0cecd')
  g.card('pressure',0,2.18,.184,.802,.797)
  g.block(0,0,.411,.423)

