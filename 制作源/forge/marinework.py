"""Life on the upper harbour. Salvaged cutters give the pilots a roof and spars."""
from maritime import *
from signal_quay import sea_frieze

def sailors_hall(g,x,y,z):
 """The nave is a salvaged cutter turned keel upward over a battered stone plinth."""
 g.info.setdefault('houses',[]).append([x,z])
 w=5.24;d=4.17;f=d/2
 with g.at(x,y,z),g.group('Pilots_InvertedCutter',folder='Houses',double=True):
  g.block(0,0,w+.166,d+.197)
  for yy,hh,ww,dd,m,c in [(.19,.55,w+.14,d+.153,'granite','b4a9a1'),(1.911,3.1,w,d,'hull','99a7ac'),(.59,.17,w+.085,d+.101,'oak','c88c5d'),(3.423,.31,w+.318,d+.34,'cedar','b67f4e')]:
   g.box(0,yy,0,ww,hh,dd,m,c)
  for s in [-1,1]:
   for dz in [-f,0,f]:
    g.box(s*2.604,1.994,dz,.254,3.267,.268,'cedar','94654a')
    for yh in [.679,2.961]:g.box(s*2.604,yh,dz,.276,.182,.292,'metal',BRASS)
   with g.at(s*2.646,0,0,s*pi/2):
    for xx in [-.992,.992]:g.card('seawin',xx,.915,.082,1.46,1.775)
   g.card('seawin',s*1.78,.972,f+.155,1.257,1.747)
   with g.at(s*1.772,0,f+.092):sea_frieze(g,1.437,.443,.0,4,.372)
   g.box(s*1.78,.899,f+.153,1.404,.131,.376,'ivory','c6bc9e')
   g.glow(s*1.766,1.807,f+.293,2.426,.696)
   g.box(s*.962,1.853,f+.166,.202,3.07,.272,'cedar','c29564')
   g.beam((s*.941,2.465,f+.168),(s*1.926,3.411,f+.168),.167,.152,'cedar','c8925e')
   g.box(s*.91,1.978,f+.338,.304,.069,.313,'metal','b59a71')
   g.card('lamp',s*.958,2.026,f+.337,.327,.496)
  g.card('hatch',0,.197,f+.128,1.709,2.518)
  threshold(g,f+.073,2.087,.106)
  g.card('buoy',0,2.588,f+.167,.784,.827)
  g.glow(0,2.22,f+.52,2.94,.872)
  # Upswept stem and stern. Zinc battens follow each curved rib.
  def q(k,t,s):
   bend=(abs(t*2-1))**3
   return (s*2.995*(1.-.968*k**1.79)*(1.-.071*bend),3.503+2.576*k+.51*bend*(.25+k),mix(-2.562,2.61,t)+(t*2-1)*.416*k)
  for s in [-1,1]:
   for i in range(6):
    a=i/6;b=(i+1)/6
    for j in range(8):
     ta=j/8;tb=(j+1)/8
     g.face([q(a,ta,s),q(a,tb,s),q(b,tb,s),q(b,ta,s)],'searoof','87b4b0' if i%2 else 'a2ccc1',[(ta*2.3,1-a),(tb*2.3,1-a),(tb*2.3,1-b),(ta*2.3,1-b)])
     if i in [0,4]:g.beam(q(a,ta,s),q(a,tb,s),.107,.108,'metal',BRASS)
    for tt in [0,.25,.5,.75,1.]:
     g.beam(q(a,tt,s),q(b,tt,s),.133,.146,'cedar' if tt in [0,1] else 'metal','c1a36f')
    for t in [0,1]:
     ca=q(a,t,s);cb=q(b,t,s)
     g.face([(0,*ca[1:]),ca,cb,(0,*cb[1:])],'hull','cbb7a4',[(0,1-a),(ca[0]*.32,1-a),(cb[0]*.32,1-b),(0,1-b)])
  for k in range(8):
   a=q(1,k/8,1);b=q(1,(k+1)/8,1)
   g.beam((0,*a[1:]),(0,*b[1:]),.278,.241,'cedar','d2a16c')
  for s in [-1,1]:
   g.beam((s*2.888,3.627,2.651),(0,6.643,3.103),.113,.119,'metal','d0a673')
   # Oars above the memorial roundel.
   g.beam((s*1.81,3.818,2.836),(-s*1.026,5.662,3.012),.078,.074,'cedar','d1a064')
   g.beam((s*1.977,3.725,2.838),(s*1.424,4.091,2.91),.216,.086,'cedar','e7ca89')
  g.card('cabinlight',0,3.816,3.043,1.566,1.563)
  g.box(0,6.706,3.046,.14,1.41,.144,'metal','cda25f')
  g.box(0,7.195,3.046,1.322,.099,.134,'metal','e4b65e')
  g.card('sailflag',0,6.117,3.135,.71,1.067)

def rainshade(g,x,y,z,w,d,color='b34a38',angle=0.,stall=False):
 """A ridged sail under tension, with sewn eyelets and a low drip rail."""
 with g.at(x,y,z,angle),g.group('Oilcloth_Relief',folder='Quays',double=True):
  for s in [-1,1]:
   xx=s*(w*.5-.197)
   for k in [-1,1]:
    zz=k*(d*.5-.122)
    g.cylinder(xx,0,zz,.068,2.679,'oak','9b7256',sides=8)
    g.cylinder(xx,2.386,zz,.094,.257,'canvas','d3bd95',sides=8)
    g.ball(xx,2.677,zz,.096,'metal',BRASS)
    g.block(xx,zz,.18,.18)
    g.beam((xx,1.866,zz),(xx-s*.526,2.461,zz),.088,.095,'cedar','b18d66')
   g.beam((xx,2.392,-d*.5),(xx,2.39,d*.5),.106,.106,'oak','a7885e')
  def c(u,v):
   return ((u-.5)*w,2.501+.857*(1.-abs(v*2.-1.))**1.48-.168*sin(pi*u)+.037*cos(16*pi*u),d*(v-.5))
  for i in range(8):
   a=i/8;b=(i+1)/8
   tone=color if i in [1,2,5,6] else 'ebdcb7'
   for j in range(8):
    p=j/8;q=(j+1)/8
    g.face([c(a,q),c(b,q),c(b,p),c(a,p)],'canvas',tone,[(a*3,q*2),(b*3,q*2),(b*3,p*2),(a*3,p*2)])
    if i in [0,7]:
     g.beam(c(0 if i==0 else 1,p),c(0 if i==0 else 1,q),.044,.05,'canvas','dcb37b')
   for k in [0,1]:
    p=c(a,k);q=c(b,k)
    g.face([p,q,add(q,(0,-.155,0)),add(p,(0,-.155,0))],'canvas',tone)
    g.face([add(p,(0,-.153,0)),add(q,(0,-.153,0)),add(mul(add(p,q),.5),(0,-.251,0))],'canvas',tone)
    g.beam(p,q,.054,.051,'canvas','c4ae89')
  g.beam((-w*.509,3.141,0),(w*.509,3.141,0),.103,.097,'oak','bba584')
  if stall:
   g.box(-.04,.474,.376,w-.551,.812,.715,'cedar','9d6c49')
   g.box(-.04,.893,.376,w-.354,.13,.794,'oak','bd996a')
   g.block(-.04,.376,w-.39,.789)
   for xx in [-1.,.638]:
    for i in range(3):
     g.box(xx+.279*(i%2),1.067+.19*(i//2),.392,.284,.198,.391,'canvas','ba7946' if xx<0 else 'ded7b8')
     g.box(xx+.279*(i%2),1.07+.19*(i//2),.395,.044,.202,.397,'canvas','765642')
   g.card('pressure',0,.977,.724,.493,.483)
  else:
   for i in [-1,0,1]:
    xx=(w*.5-.751)*i
    g.block(xx,.0,.894,.952)
    for j in range(2 if i==1 else 1):
     g.box(xx,.341+j*.59,0,.847,.591,.875,'canvas',['6b968f','b58c57','d5bf90'][i+1],bottom=True)
     for s in [-1,1]:
      g.box(xx+s*.259,.347+j*.59,0,.054,.598,.889,'canvas','745a41')
     g.card('sailflag',xx,.134+j*.59,.447,.276,.383)
  g.card('lamp',-w*.385,1.753,d*.5,.394,.575)
  g.glow(-w*.384,2.022,d*.5,2.817,.922)


def pumpset(g,x,y,z,angle=0.):
 """Reciprocating bilge pump on a mortised wooden pallet, leather belt and pressure gauge."""
 with g.at(x,y,z,angle),g.group('Salvage_Pump',folder='Quays',double=True):
  g.block(0,.0,3.094,1.827)
  for i in range(7):g.box(-1.34+.445*i,.096,0,.427,.214,1.737,'cedar','9b7452')
  g.box(-.021,.366,.0,2.873,.277,1.316,'rivets','697177')
  for dx in [-.926,-.276]:
   for h,r,hh,m,c in [(.487,.254,1.387,'copper','d68b4b'),(.538,.325,.144,'rivets','897d6c'),(1.12,.29,.09,'metal','c3b48e'),(1.791,.311,.179,'metal','aaa187'),(1.956,.093,.389,'metal','d4bb91')]:
    g.cylinder(dx,h,-.191,r,hh,m,c,sides=10)
  g.beam((-1.331,2.396,-.191),(.653,2.238,-.191),.209,.184,'metal','a99a85')
  g.beam((.629,2.291,-.19),(.924,.728,-.07),.138,.105,'copper','d79b6a')
  for k in range(18):
   def p(t):return (.682+.695*cos(t),1.208+.695*sin(t),.586)
   g.beam(p(k*tau/18),p((k+1)*tau/18),.115,.127,'metal','c68b4f')
   if k%3==0:g.beam((.682,1.208,.586),p(k*tau/18),.103,.124,'metal','8e8370')
  g.pole((.682,1.208,-.509),(.682,1.208,.724),.176,mat='rivets',col='b89166',sides=9)
  pipe(g,[(-.911,.871,-.146),(-1.434,.871,-.142),(-1.444,.865,.532),(-1.444,.558,.641),(-1.44,.544,1.316),(-1.44,-2.496,1.316)],.133,'b87349')
  pipe(g,[(-.28,1.52,-.182),(-.27,1.528,.236),(-.272,2.159,.246)],.086,'d4a05c')
  g.card('pressure',-.287,1.711,.396,.641,.626)
  g.info['smoke'].append([*g.pos((-1.327,1.396,-.451)),.246])
  g.cylinder(-1.338,.711,-.452,.119,.687,'rivets','999083',sides=7)
def ropecoil(g,x,y,z,r=.49):
 for j in range(3):
  for i in range(13):
   def p(t):return (x+(r-.082*j)*cos(t),y+.064+.013*cos(3*t+j),z+(r-.087*j)*sin(t))
   g.beam(p(i*tau/13),p((i+1)*tau/13),.079,.079,'canvas','caba8d')
def wet_quays(g,H):
 # Retain broad open routes to stairs, gangways and all four moorings.
 rainshade(g,33.83,H,4.294,4.526,2.397,'bd7253',-.006,True)
 rainshade(g,4.688,H,4.987,4.692,2.287,'4b8884',.041,False)
 rainshade(g,-20.244,H,-2.027,3.781,2.287,'bd7751',.037,False)
 pumpset(g,31.83,H,15.256)
 with g.group('Levee_Guide',folder='Quays',double=True):
  for x in [32.43,35.76,39.22,42.39,45.6,48.82,52.04,55.21,58.43]:
   for s in [-1,1]:
    zz=8.347+s*2.087
    g.cylinder(x,H-.203,zz,.157,1.356,'cedar','ab7552',sides=9)
    g.cylinder(x,H+.864,zz,.171,.139,'canvas','e4d8b9',sides=9)
    g.cylinder(x,H+1.122,zz,.18,.133,'metal',BRASS,sides=8)
    if x<34:g.block(x,zz,.341,.344)
    if x>33:
     p=(x-3.255,H+.952,zz)
     g.beam(p,(x,H+.943,zz),.098,.081,'canvas','d4c299')
  for s in [-1,1]:
   zz=8.347+s*1.996
   g.box(45.624,H+.034,zz,26.89,.073,.198,'ivory','c0b293')
  for i in range(22):
   g.box(33.264+1.201*i,H+.013,8.347,1.138,.035,3.684,'rainset','9ba5ab')
  for i in [0,1,2]:
   with g.at(25.415+i*.803,H,15.823,.079*i):
    box_goods(g,0,0,0,.74,.71,.695,.047,True)
    if i==0:box_goods(g,.087,.695,0,.601,.612,.492,.164)
 pumpset(g,-7.36,H,-20.689,.04)
 with g.group('Hawsers_and_Scuppers',folder='Quays',double=True):
  for x,z in [(5.637,11.24),(-4.713,10.784),(-21.524,5.127),(-8.883,-13.018),(23.338,13.828),(25.034,15.503),(12.391,-11.563),(22.938,-11.796)]:ropecoil(g,x,H,z,.395)
  for x,z in [(-5.721,12.13),(6.527,12.13),(-21.558,6.83),(-15.179,-10.93),(11.146,-10.38),(20.42,-10.38),(21.738,16.61)]:
   # Roof parapet drains, gathered after the second winter inundation.
   pipe(g,[(x,H-.184,z+.091),(x,H-.184,z+.514),(x,H-1.526,z+.514),(x,.559,z+.927)],.104,'c1855b')
  for x,z in [(28.563,16.534),(30.61,16.534),(-26.719,6.837),(-19.203,6.837),(-16.389,-10.899),(4.861,12.14)]:
   for i in range(5):
    x0=x+i*.346-.735
    g.beam((x0,H-.247,z+.269),(x0+.671,H-1.129,z+.301),.037,.036,'canvas','b4926c')
    g.beam((x0+.671,H-.247,z+.26),(x0,H-1.129,z+.292),.037,.036,'canvas','ad916f')
   for yy in [H-.247,H-1.127]:
    g.beam((x-.735,yy,z+.284),(x+1.326,yy,z+.284),.052,.062,'canvas','b4a37e')
  for x,z in [(30.678,3.134),(-18.301,-19.19),(7.091,5.749),(-20.452,-.197)]:
   for i in range(2):
    h=1.15 if i==0 else .72
    g.cylinder(x+.45*i,H-.051,z,.19,h,'rivets','707a80',sides=10)
    g.cylinder(x+.45*i,H+h-.217,z,.242,.123,'copper','b38a5d',sides=9)
    g.cylinder(x+.45*i,H+h-.09,z,.224,.132,'searoof','629697',.102,9)
    g.block(x+.45*i,z,.332,.34)
  # Re-use a ship's spar to keep signal flags clear of the smoke on the watch roof.
  for x,z in [(-18.707,-20.98),(-7.219,-21.379)]:
   g.cylinder(x,H,z,.119,4.498,'cedar','8e7256',sides=9);g.block(x,z,.289,.289)
   g.cylinder(x,H+4.46,z,.133,.217,'metal',BRASS,sides=8)
  for i in range(18):
   def q(t):return (mix(-18.707,-7.219,t),H+4.436-.966*sin(pi*t),mix(-20.98,-21.379,t))
   g.beam(q(i/18),q((i+1)/18),.049,.041,'canvas','b89a78')
   if i%3==1:
    x,y,z=q(i/18);g.card('sailflag',x,y-1.06,z,.629,1.043,'e4d9be' if i%2 else 'b2d5cf')

