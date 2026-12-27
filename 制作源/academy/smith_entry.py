"""Smith entry: the receiving and dispatch sides retain the four old footprints."""
from build import node,groups,export,box,line,q
from smith_displays import block,peg,join,cap
from math import sin,cos,pi,tau
iron='484448'; edge='73665b'; oak='8e5734'; dark='583627'; saddle='693627'
def barrel():
 node('Cask_L',-6.31,0,3.96,(1.,1.))
 n=16
 def pt(k,r,y):return r*cos(tau*k/n),y,r*sin(tau*k/n)
 def ring(y,r):return [pt(i,r,y) for i in range(n)]
 def radius(y):return .403+.068*(1.-abs(2*y-1.))+.012*y
 for i in range(n):
  a=i+.009;b=i+.991
  c=['78462d','895736','75412b','965f36','855034'][i%5]
  path=[(.403,0),(.477,.5),(.415,1.),(.404,1.012),(.354,1.012),(.345,1.),(.407,.5),(.335,.055)]
  for j,((r,y),(R,Y)) in enumerate(zip(path,path[1:])):
   q(pt(a,r,y),pt(b,r,y),pt(b,R,Y),pt(a,R,Y),c if j<2 else ('b27b4b' if j<5 else '533425'),12)
  for k in [a,b]:
   for j in [0,1]:
    q(pt(k,*path[j]),pt(k,*path[j+1]),pt(k,*path[6-j]),pt(k,*path[7-j]),'46291e',12)
 cap(ring(.055,.343),'37231f',10)
 for y in [.113,.765,.916]:
  for v,V,r,R,c in [(0,.009,-.004,.014,edge),(.009,.069,.014,.014,iron),(.069,.078,.014,-.004,'73665d')]:
   join(ring(y+v,radius(y+v)+r),ring(y+V,radius(y+V)+R),c,1)
  for i in [2,5,8]:
   x,Y,z=pt(i,radius(y+.04)+.009,y+.04)
   peg(x,Y,z,.017,.012,'786951')
 # Three unfinished handles, wedged against the inside lip.
 for j,(x,z,H,dx,dz) in enumerate([(-.102,-.063,1.797,-.163,-.021),(.073,-.142,1.516,.087,-.092),(.083,.128,1.321,.156,.019)]):
  c=['b27d4c','c79962','aa7040'][j]
  old=None
  for h,r in [(.055,.064),(.68,.057),(H-.166,.064),(H-.131,.073),(H-.02,.071),(H,.057)]:
   a=[(x+h*dx+.0+r*cos(k*tau/10),h,z+h*dz+r*sin(k*tau/10)) for k in range(10)]
   if old:join(old,a,c if h<H else 'd1a569',12)
   old=a
  cap(old,'c49761',10)
def stock():
 node('Tub_L',-5.34,0,4.19,(1.,1.))
 block(0,.077,0,.918,.126,.811,dark)
 for s in [-1,1]:
  block(s*.415,.267,0,.073,.523,.81,oak,12)
  for y in [.175,.38]:
   block(0,y,s*.396,.874,.185,.059,'845130',10)
  for k in [-1,1]:
   block(s*.416,.266,k*.407,.079,.403,.058,iron,1)
   if k>0:
    for y in [.136,.411]:peg(s*.416,y,.436,.015,.012,edge)
 for i in range(3):
  z=(i-1)*.222
  block(.009,.245,z,.692,.21,.2,'525157',1,.017)
  block(-.019+i*.019,.421,z,.617-i*.029,.142,.177,['777478','625e5b','807e7b'][i],1,.019)
def delivery():
 node('Cask_R',6.31,0,3.96,(1.,1.))
 # A low ash trestle. The shield sits in a padded channel against two raked braces.
 for s in [-1,1]:
  x=.269*s
  block(x,.061,0,.124,.122,.843,dark)
  block(x,.16,.167,.157,.115,.37,oak,10)
  block(x,.236,.295,.143,.125,.067,'683826',11)
  line((x,.129,.089),(x,1.17,-.162),.057,'724830',12,8)
  line((x,.11,-.33),(x,.746,-.057),.042,dark,12,8)
 block(0,.934,-.081,.748,.131,.112,'603b2c',10)
 block(0,.221,.172,.729,.045,.175,'5a3326',11)
 node("Delivery_Shield",6.31,0,3.96)
 # Segmented, gently bowed travel buckler. Split russet and blue boards, iron rim.
 def p(x,y,d=0):return x,.7225+y,.085-.221*y+d
 def ring(r,d):return [p(r*cos(i*tau/32),r*sin(i*tau/32),d) for i in range(32)]
 for r,R,v,V,c in [(.479,.479,-.068,.019,'403e41'),(.479,.464,.019,.043,'877565'),(.464,.423,.043,.048,'5c5652'),(.423,.411,.048,.033,'9d805a')]:
  join(ring(r,v),ring(R,V),c,1)
 cap(ring(.479,-.068),'51382b',10)
 a=ring(.415,.033);b=ring(.158,.078)
 for k in range(32):
  q(a[k-1],a[k],b[k],b[k-1],'853e2e' if k in range(5,13) else '314657',4)
 for r,R,v,V,c in [(.168,.158,.076,.1,iron),(.158,.129,.1,.115,edge),(.129,.102,.115,.161,'464852'),(.102,.059,.161,.19,'696467')]:
  join(ring(r,v),ring(R,V),c,1)
 cap(ring(.059,.19),'756c63',1)
 for i in range(8):
  a=(i+.5)*tau/8
  peg(*p(.446*cos(a),.446*sin(a),.041),.016,.014,'a08258')
def chest():
 node('Tub_R',5.34,0,4.19,(1.,1.))
 for s in [-1,1]:
  block(s*.311,.049,0,.106,.096,.704,dark)
 block(0,.255,0,.879,.376,.733,'75452d')
 block(0,.453,0,.907,.063,.753,iron,1)
 block(0,.512,0,.92,.085,.76,'945c39')
 for s in [-1,1]:
  x=.306*s
  block(x,.565,0,.083,.023,.782,saddle,11)
  for k in [-1,1]:block(x,.319,k*.38,.082,.51,.029,saddle,11)
  block(x,.384,.401,.102,.092,.021,'987448',1)
  block(x,.382,.414,.066,.054,.013,dark,11)
 block(0,.429,.396,.111,.122,.037,iron,1)
 peg(0,.431,.414,.022,.024,'997549')
 # A soft canvas fold, with a loose corner draped over the near edge.
 for j in range(2):
  block(-.006,.58+j*.04,.039,.473,.042,.582,'3e5261' if j else '304251',4,.014)
 def cloth(i,k):
  u=i/12;v=k/16
  x=-.231+.441*u+.041*v
  z=-.228+.771*v
  y=.660+.012*cos(10.*u+.7*v)+.008*cos(17.*u+v)
  if z>.302:
   t=(z-.302)/.241
   y-=.187*t**1.74
   z=.302+.129*(1-(1-t)**3)+.011*sin(10*u)*t
  return x,y,z
 for i in range(12):
  for k in range(16):
   q(cloth(i,k),cloth(i+1,k),cloth(i+1,k+1),cloth(i,k+1),'536a78' if i in [1,10] else '354e60',4)
 for k in range(16):
  for u in [0,12]:
   line(cloth(u,k),cloth(u,k+1),.007,'526576',4,5)

def entry():
 for k in ['Buckler_-1','Buckler_1']:groups.pop(k,None)
 barrel();stock();delivery();chest()
if __name__=='__main__':
 entry();export()
