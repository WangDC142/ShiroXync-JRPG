"""Five octagonal cedar galleries. Every little wind bell has its own hanging point."""
from island import *
APEX=9.62
TX=.26
TZ=-22.84
LEVELS=[(5.61,7.16,32),(9.39,6.03,29),(12.91,5.12,25),(16.17,4.27,22),(19.22,3.54,17)]
def windbell(g):
 # Shared indexed prototype, local origin at the eye of the suspension cord.
 with g.group('Thousand_Wind_Bells',folder='Belfry',role='windbell',double=True,noshadow=True,levels=LEVELS):
  g.pole((0,0,0),(0,-.265,0),.009,.009,'wind_bell','69402c',4)
  g.pole((0,-.19,0),(0,-.265,0),.024,.043,'wind_bell','ffd16d',7)
  for a,b,r,s,c in [(-.242,-.289,.039,.089,'fbe597'),(-.289,-.406,.089,.108,'edaf53'),(-.406,-.455,.108,.142,'cb7835'),(-.455,-.487,.142,.144,'ffe7a0')]:
   g.pole((0,a,0),(0,b,0),r,s,'wind_bell',c,8,False)
  g.pole((0,-.439,0),(0,-.668,0),.012,.011,'wind_bell','886342',4)
  g.ball(0,-.538,0,.044,'wind_bell','fbda72',5)
  g.face([(-.077,-1.096,.03),(.072,-1.04,.029),(.073,-.639,0),(-.073,-.639,0)],'wind_bell','ffffff',[(0,1),(1,1),(1,0),(0,0)])
  g.face([(-.074,-.742,.009),(.073,-.742,.009),(.073,-.699,.006),(-.074,-.699,.006)],'wind_bell','fcdc95')
 total=sum(n*8 for h,r,n in LEVELS)
 assert total==1000
 g.info['windbells']=dict(total=total,tiers=[n*8 for h,r,n in LEVELS],center=[TX,APEX,TZ])

def octagon(g,y0,y1,r0,r1,mat,col,cap=True):
 g.pole((0,y0,0),(0,y1,0),r0,r1,mat,col,8,cap)
def band(g,y,r,h,mat='cedar',tone='905332'):
 with g.at(0,0,0,pi/8):octagon(g,y,y+h,r,r,mat,tone)
def eaves(g,h,r,k):
 core=.408*r if k<4 else .173*r
 rise=1.37 if k<4 else 3.81
 for s in range(8):
  with g.at(0,0,0,s*pi/4.):
   def corner(t,f):
    radius=mix(r,core,f)
    y=h+rise*(f**1.58)+.29*(abs(t)**3)*(1.-f)**2
    return (.382683*radius*t,y,.92388*radius)
   for j in range(8):
    a=j*.25-1.;b=a+.25
    for i in range(5):
     f=i/5.;q=(i+1)/5.
     pts=[corner(a,f),corner(b,f),corner(b,q),corner(a,q)]
     g.face(pts,'slate' if k in [1,3] else 'lacquer',('93bcc1' if k in [1,3] else 'cf9975'),[(a*r*.19,1.-f),(b*r*.19,1.-f),(b*r*.19,1.-q),(a*r*.19,1.-q)])
     if j==0:g.beam(add(pts[0],(0,.047,0)),add(pts[3],(0,.047,0)),.116,.143,'metal','ffcf71')
    p=corner(a,0.);v=corner(b,0.)
    g.beam(p,v,.181,.221,'cedar','9c5438')
    g.beam(add(p,(0,.083,.064)),add(v,(0,.083,.064)),.071,.099,'metal','ffe092')
   pt=corner(-1.,0.)
   g.pole(pt,add(pt,(-.073,.44,.144)),.099,.035,'copper','edd381',7)
   g.ball(pt[0]-.073,pt[1]+.44,pt[2]+.144,.089,'metal','fce497',7)
   for u in [.066,.566]:
    rad=r-u
    g.beam((-.381*rad,h-.135,.92388*rad),(.381*rad,h-.135,.92388*rad),.083,.093,'cedar','a96a3e')
   for vx in [-.73,0,.73]:
    g.beam((r*.198*vx,h-1.21,r*.535),(r*.36*vx,h-.126,r*.891),.146,.15,'cedar','b27645')
   if s in (0,1,7):
    g.card('lamp',pt[0],h-.78,pt[2],.406,.692)
    g.glow(pt[0],h-.41,pt[2]+.07,2.04,1.1)
def tower(g):
 g.info.setdefault('silhouette',[]).append(['bells',TX,TZ,6.18])
 with g.at(TX,APEX,TZ):
  windbell(g)
  with g.group('Eight_Winds_Foundation',folder='Belfry',double=True):
   # The octagon is the intersection of two squares. Three nested squares follow its edges.
   for w,d in [(10.96,4.68),(9.18,8.31),(5.24,10.60)]:g.block(0,0,w,d)
   band(g,-.147,6.,.861,'granite','c3bca9')
   band(g,.672,6.12,.216,'fanset','e3cf9f')
   band(g,.874,5.15,3.21,'wash','f8efdb')
   band(g,3.82,5.48,.412,'cedar','804732')
   band(g,4.22,5.51,.136,'metal','c8974c')
   for side in range(8):
    with g.at(0,0,0,side*pi*.25):
     for s in [-1,1]:
      g.box(2.114*s,2.987,5.17,.32,5.29,.34,'cedar','905734')
      g.box(2.114*s,1.,5.17,.52,1.17,.54,'wall','c0b8a1')
      g.box(2.114*s,1.62,5.17,.452,.173,.49,'metal','e6ad52')
      g.beam((2.12*s,3.81,5.19),(1.25*s,5.18,5.26),.173,.18,'cedar','a36641')
      g.card('lakeflag',s*1.89,2.12,5.39,.757,2.76)
     g.box(0,5.21,5.21,4.47,.27,.274,'cedar','a7764f')
     if side:
      g.card('lakewin',0,1.34,4.84,2.66,1.99)
      g.glow(0,2.14,4.99,3.16,.921)
     else:
      g.box(0,2.21,4.92,2.46,3.31,.44,'cedar','663723')
      g.card('lakedoor',0,.864,5.18,2.36,3.07)
      for j in range(5):
       h=.174*(j+1);z=7.024-.35*j
       g.box(0,h*.5,z,4.08-.14*j,h,.358,'step','e3d4ad')
       g.doorstep(0,h,z,4.08-.14*j,.358)
      for s in [-1,1]:
       g.box(2.18*s,.46,6.22,.35,1.01,1.86,'granite','c5bba2')
       g.block(2.18*s,6.22,.35,1.86)
       g.cylinder(s*2.18,.89,6.91,.082,1.61,'cedar','8e5b45')
       g.card('lamp',2.18*s,1.66,7.,.576,.826)
       g.glow(s*2.18,2.11,7.05,3.67,1.43)
       g.ball(s*2.18,2.57,6.91,.112,'metal','ffdb74')
      g.cylinder(.0,1.12,5.82,.065,4.26,'canvas','42a1c8',sides=7)
      g.ball(0,1.36,5.82,.143,'copper','efb450')
      g.card('heron',0,.944,5.84,.32,.659)
  for k,(h,r,n) in enumerate(LEVELS):
   with g.group('Petal_Eaves_%02d'%(k+1),folder='Belfry',double=True):
    eaves(g,h,r,k)
    if k==4:continue
    top,R,_=LEVELS[k+1];radius=R*.706
    band(g,h+.597,radius+.361,.291,'cedar','a86a3b')
    band(g,h+.854,radius+.442,.117,'metal','e5b54e')
    band(g,h+.886,radius*.716,top-h-.681,'cedar','7e4730')
    for side in range(8):
     with g.at(0,0,0,side*pi/4):
      d=radius*.924;w=radius*.3827
      g.box(-w,(h+top)*.5,d,.241,top-h+.1,.241,'cedar','945738')
      g.box(-w,h+1.159,d,.292,.264,.303,'metal','cf9753')
      g.box(0,top-.38,d,w*2.09,.207,.207,'cedar','bd7643')
      for s in [-1,1]:
       g.beam((w*s,top-1.33,d),(w*.394*s,top-.351,d),.136,.124,'cedar','c78848')
      for j in range(7):g.box(w*(j-3)*.268,h+1.347,d+.21,.064,.877,.076,'cedar','b58053')
      g.box(0,h+1.71,d+.21,2.13*w,.099,.121,'metal','fac978')
      g.card('lakewin',0,h+1.284,d*.733,w*1.26,1.52)
      g.glow(0,h+2.03,d*.777,2.28,.875)
      if side==0 and k==0:
       g.pole((0,7.69,d+.11),(0,7.69,d+.52),1.282,1.307,'copper','d99e52',24)
       g.card('sunrose',0,6.463,d+.564,2.464,2.464)
  with g.group('Starling_Wind_Rose',folder='Belfry',double=True):
   for y,r,h,c in [(22.88,.625,.216,'cc8d43'),(23.04,.414,.37,'e4ac59'),(23.38,.168,2.46,'f9dc86')]:
    g.cylinder(0,y,0,r,h,'copper',c,r*.69,12)
   g.ball(0,23.77,0,.363,'metal','f7cc69',10)
   for i in range(32):
    def rim(j):return (1.04*cos(tau*j/32),25.33+1.04*sin(tau*j/32),0.)
    g.beam(rim(i),rim(i+1),.086,.083,'metal','ffda7e')
   g.beam((-1.81,25.33,0),(1.82,25.33,0),.107,.126,'metal','f7cd79')
   g.face([(1.22,24.913,0),(2.24,25.33,0),(1.22,25.74,0)],'metal','f9cd66')
   for i in range(3):
    x=-1.32-.311*i
    for s in [-1,1]:g.beam((x,25.33,0),(x-.36,25.33+.389*s,0),.109,.13,'metal','f7cb64')
   g.ball(0,26.46,0,.157,'metal','ffdc81',8,1.74)
   g.card('lamp',0,24.91,.12,.68,.899)
   g.glow(0,25.27,.19,3.36,1.64)

