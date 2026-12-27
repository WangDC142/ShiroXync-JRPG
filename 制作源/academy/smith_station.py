"""Five replacement meshes for the smith's anvil bay, in metres."""
from build import node,box,q,line,export,groups
from math import pi,tau,cos,sin
from random import Random
iron='49494c'; steel='777a7c'; band='474446'; edge='a7a4a0'
def join(a,b,c,t=1):
 for i in range(len(a)):q(a[i-1],b[i-1],b[i],a[i],c,t)
def cap(a,c,t=1):
 for i in range(1,len(a)-1):q(a[0],a[i],a[i+1],a[i+1],c,t)
def roundrect(x,y,z,w,d,r):
 return [(x+s*(w*.5-r)+r*cos(k*pi/8),y,z+v*(d*.5-r)+r*sin(k*pi/8)) for j,(s,v) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]) for k in range(j*4,j*4+5)]
def loft(rows):
 last=None
 # Interpolate the waist only, keeping the bevels on the face and base crisp.
 smooth=[]
 for i,row in enumerate(rows):
  smooth.append(row)
  if 4<=i<11:
   A,B,C,D=rows[i-1:i+3]
   for j in range(1,4):
    t=j/4
    vals=[b+.5*t*(c-a+t*(2*a-5*b+4*c-d+t*(3*b-a-3*c+d))) for a,b,c,d in zip(A[:5],B[:5],C[:5],D[:5])]
    smooth.append((*vals,'444348'))
 for y,x,w,d,r,c in smooth:
  a=roundrect(x,y,0,w,d,r)
  if last:join(last,a,c)
  else:cap(a,c)
  last=a
 return last
def stud(x,y,z,r,l,c=steel):
 a=[(x+r*cos(i*tau/8),y+r*sin(i*tau/8),z) for i in range(8)]
 b=[(x+.83*r*cos(i*tau/8),y+.83*r*sin(i*tau/8),z+l) for i in range(8)]
 join(a,b,c);cap(b,c)
def rod(a,b,r,c=iron,t=1):
 line(a,b,r,c,t,8)
def anvil():
 node('Anvil',-4.23,.8,1.69)
 # A splayed foot rises to a concave throat and a short heel.
 face=loft([(-.145,0,1.11,.76,.086,iron),(-.129,0,1.144,.787,.094,steel),
 (-.061,0,1.13,.778,.098,'454144'),(-.036,0,1.089,.727,.109,'625d59'),
 (-.008,-.017,.894,.632,.12,iron),(.058,-.034,.692,.498,.136,'403e43'),
 (.14,-.046,.581,.423,.148,'3d3c41'),(.224,-.047,.571,.407,.143,'3b3b40'),
 (.286,-.043,.627,.436,.12,'414145'),(.338,-.036,.768,.48,.085,iron),
 (.38,-.021,.941,.522,.071,iron),(.429,.028,1.171,.572,.051,iron),
 (.467,.069,1.363,.59,.039,'505054'),(.492,.076,1.382,.594,.035,'45464a'),
 (.563,.076,1.382,.594,.035,'525359'),(.572,.076,1.388,.601,.034,'66676b'),
 (.624,.076,1.388,.601,.034,'656568'),(.638,.076,1.363,.576,.026,edge)])
 hole=roundrect(.604,.638,0,.103,.103,.007)
 join(face,hole,'7e8081')
 well=roundrect(.604,.478,0,.098,.098,.006)
 join(hole,well,'27262a');cap(well,'141418')
 # Elliptical forged horn, tangent line just below the hardened face.
 last=None
 for x,r,h,top in [(-.569,.284,.112,.595),(-.64,.29,.122,.593),(-.73,.272,.127,.594),(-.855,.228,.112,.591),(-1.01,.166,.092,.589),(-1.168,.102,.069,.587),(-1.295,.048,.038,.584),(-1.339,.019,.019,.576),(-1.35,.007,.008,.569)]:
  a=[(x,top-h+h*cos(i*tau/32),r*sin(i*tau/32)) for i in range(32)]
  if last:join(last,a,'64676c')
  last=a
 cap(a,'737477')
 # Four holdfasts wrap the foot and seat in the end grain.
 for s in [-1,1]:
  for v in [-1,1]:
   x=.323*s
   box(x,-.103,v*.432,.113,.112,.065,band,1)
   box(x,-.046,v*.395,.113,.041,.131,'655c53',1)
   box(x,-.141,v*.457,.123,.03,.081,iron,1)
   stud(x,-.099,v*.464,.023,v*.012)
 # Set the horn back from the end of the block, leaving clearance on the left approach.
 faces=groups['Anvil'][2]
 def fit(x):return .055+.84*x+.205*max(0.,-.615-x)
 for i,(pts,*data) in enumerate(faces):
  faces[i]=(tuple((fit(x),y,z) for x,y,z in pts),*data)
def stump():
 node('Anvil_Stump',-4.23,0,1.69,(2.21,1.17))
 # Hewn oak section, elliptic to stay within the short collision axis.
 def ring(y,r):
  return [(.746*r*cos(i*tau/24),y,.568*r*sin(i*tau/24)) for i in range(24)]
 for y,Y,r,R,c,t in [(0,.036,.994,1.023,'68412d',10),(.036,.616,1.023,.99,'875337',10),(.616,.655,.99,.954,'a7754b',10)]:
  join(ring(y,r),ring(Y,R),c,t)
 cap(ring(.655,.954),'99653e',13)
 for y,r in [(.094,1.023),(.514,1.001)]:
  for a,b,u,v,c in [(0,.009,0,.016,steel),(.009,.074,.016,.016,band),(.074,.083,.016,0,'71685d')]:
   join(ring(y+a,r+u),ring(y+b,r+v),c)
  for i in [-1,0,1]:
   stud(.374*i,y+.041,.568*(r+.016)*(.866 if i else 1.)-.009,.022,.022,'7e7162')
def hammer(origin,scale,hand,axis,up,peen=False):
 # Local x follows the handle, z follows the striking axis.
 def p(x,y,z):return tuple(origin[i]+scale*(x*hand[i]+y*up[i]+z*axis[i]) for i in range(3))
 def ring(z,w,h):
  b=min(w,h)*.245
  return [p(x,y,z) for x,y in [(-w+b,h),(w-b,h),(w,h-b),(w,-h+b),(w-b,-h),(-w+b,-h),(-w,-h+b),(-w,h-b)]]
 prev=None
 for z,w,h,c in [(-.268,.043 if peen else .109,.086,'8c8782'),(-.25,.056 if peen else .124,.103,steel),(-.117,.109,.113,iron),(-.081,.13,.122,'59575a'),(.076,.13,.122,'4c494b'),(.128,.116,.108,iron),(.213,.132,.114,'5d5c60'),(.236,.132,.114,steel),(.249,.119,.104,edge)]:
  a=ring(z,w,h)
  if prev:join(prev,a,c)
  else:cap(a,c)
  prev=a
 cap(a,'8d8a87')
 prev=None
 for x,r,y in [(-.145,.05,0),(-.126,.055,0),(.154,.052,0),(.21,.045,-.006),(.57,.041,-.038),(.82,.052,-.062),(.86,.057,-.065),(.876,.046,-.065)]:
  a=[p(x,y+1.02*r*cos(k*tau/10),r*.79*sin(k*tau/10)) for k in range(10)]
  if prev:join(prev,a,'a16a40',12)
  else:cap(a,'c3905b',12)
  prev=a
 cap(a,'885133',12)
 # Iron ferrule and a seated wedge at the exposed eye.
 for x,X,r,R in [(.129,.141,.067,.065),(.141,.173,.065,.054)]:
  join(*[[p(u,v*cos(i*tau/12),v*.85*sin(i*tau/12)) for i in range(12)] for u,v in [(x,r),(X,R)]],'645c56')
 rod(p(-.147,-.031,0),p(-.147,.032,0),.007,'393538')
def tools():
 node('Repair_Hammer',-4.18,1.73,1.66)
 a=.143
 hammer((-.288,-.192,-.024),.82,(cos(a),0,sin(a)),(-sin(a),0,cos(a)),(0,1,0),True)
 # A freshly shaved replacement haft. The floor cut is level and the
 # stave touches the front arris of the iron at y=1.424.
 def centre(h):return .614+.191*(1.424-h),h-1.73,.3925+.098*(1.424-h)
 def pt(h,r,a):
  x,y,z=centre(h)
  return x+r*cos(a),y,z+r*sin(a)
 grain=['d5ab73','e4c48f','d6ac70','c69b62','d7b37c','ecc58e','d9b37c','d6a86f','e8c597','c79c64']
 prev=None
 for h,r,twist in [(-.0005,.049,0),(.016,.062,0),(.113,.062,.012),(.678,.057,.041),(1.224,.059,.021),(1.424,.062,.0),(1.502,.059,.019),(1.862,.059,.019),(1.936,.056,.024),(1.961,.045,.026)]:
  a=[pt(h,r,k*tau/10-pi/10+twist) for k in range(10)]
  if prev:
   for i in range(10):
    q(prev[i-1],a[i-1],a[i],prev[i],grain[i] if h<1.96 else 'efd29f',10)
  else:cap(a,'b38a59',10)
  prev=a
 cap(a,'d5b37b',10)
 # A continuous strap with bevelled edges; the last turn is still loose.
 def wrap(t,v,r):return pt(1.516+.043*t+v,r,.5*pi+tau*t)
 for j in range(7*16):
  a=j/16;b=(j+1)/16
  for v,V,r,R,c in [(-.021,-.016,.055,.067,'44291f'),(-.016,.015,.067,.068,'72432b'),(.015,.021,.068,.055,'a36b43')]:
   q(wrap(a,v,r),wrap(a,V,R),wrap(b,V,R),wrap(b,v,r),c,1)
 # The tongue leaves the last turn tangentially, folds over and hangs free.
 x,y,z=wrap(7,0,.0675)
 last=None
 for dx,dy,dz,u,v in [(0,0,0,0,.019),(-.041,.004,.002,.003,.018),(-.079,-.006,.007,-.008,.016),(-.105,-.045,.012,-.016,.008),(-.116,-.104,.015,-.017,.002),(-.113,-.148,.022,-.014,-.003),(-.106,-.164,.023,-.008,-.004)]:
  a=[(x+dx+s*u,y+dy+s*v,z+dz+k) for s,k in [(1,0),(-1,0),(-1,-.007),(1,-.007)]]
  if last:join(last,a,'885235')
  last=a
 cap(a,'b77b50')
def tub():
 node('Water_Tub',-6.17,0,.317,(1.41,1.41))
 rng=Random(573)
 n=20
 def pt(i,r,y):return (r*cos(i*tau/n),y,r*sin(i*tau/n))
 for i in range(n):
  y=.956+rng.uniform(-.009,.008);c=rng.choice(['895537','774931','845034','94603d','855235'])
  lo=i+.009;hi=i+.991
  for (a,u),(b,v),col in [((.589,.003),(.691,y-.014),c),((.691,y-.014),(.681,y),'b78051'),((.681,y),(.622,y),'ac754b'),((.622,y),(.613,y-.014),'92633e'),((.613,y-.014),(.579,.641),'593824')]:
   q(pt(lo,a,u),pt(lo,b,v),pt(hi,b,v),pt(hi,a,u),col,10)
  for k in [lo,hi]:q(pt(k,.589,.003),pt(k,.691,y-.014),pt(k,.613,y-.014),pt(k,.521,.003),'51301f',10)
 # Dark rebates behind the stave joints stop light leaking through.
 join([pt(i,.578,.006) for i in range(n)],[pt(i,.663,.927) for i in range(n)],'3c2921',10)
 for y in [.114,.71]:
  r=.589+.109*y
  for h,H,u,v,c in [(0,.012,0,.022,'6d6259'),(.012,.082,.022,.03,band),(.082,.094,.03,.014,steel)]:
   join([pt(i,r+u,y+h) for i in range(n)],[pt(i,r+v,y+H) for i in range(n)],c)
  stud(0,y+.047,r+.018,.025,.025)
 cap([pt(i,.606,.813) for i in range(n)],'34505a',11)
def rail():
 node('Tool_Rail',-6.855,2.04,.349,None,pi/2)
 # Span the two actual window jambs; tools hang clear of the sill.
 box(.169,.369,-.112,2.694,.148,.138,'76472e',10)
 for s in [-1,1]:
  x=.169+s*1.151
  box(x,.369,-.206,.124,.257,.234,band,1)
  box(x,.369,-.037,.13,.167,.034,iron,1)
  stud(x,.369,-.018,.032,.025,'967d60')
 for x,size in [(-.592,.94),(.88,.814)]:
  for s in [-1,1]:
   u=x+s*.127
   rod((u,.391,-.061),(u,.391,.207),.024)
   rod((u,.39,.207),(u,.463,.207),.023)
  hammer((x,.415+.112*size,.095),size,(0,-1,0),(1,0,0),(0,0,1),x>0)
 x=.137
 for s in [-1,1]:
  rod((x+s*.082,.423,-.052),(x+s*.082,.423,.198),.023)
  rod((x+s*.082,.423,.197),(x+s*.082,.487,.197),.023)
  pts=[(x+s*.127,-.444,.119),(x+s*.114,-.268,.117),(x+s*.055,.234,.119),(x,.392,.116+s*.016),(x-s*.12,.495,.115),(x-s*.112,.611,.118),(x-s*.044,.679,.117)]
  for a,b in zip(pts,pts[1:]):rod(a,b,.026,'504e4c')
 stud(x,.392,.069,.052,.094,'867361')
def station():
 stump();anvil();tools();tub();rail()
if __name__=='__main__':
 station();export()
