"""Smith wall trophy. Coordinates of mounting hardware are in room space."""
from build import node,box,line,q,export
from smith_displays import block,peg,join,cap,mapping,profile
from math import sin,cos,tau,pi,hypot
iron='423f41'; bronze='946638'; brass='c29653'; gold='d3ad68'
def back():
 node('Armory',0,3.246,-4.51)
 # Rails stand clear of the diagonal timbers behind the boards.
 for y in [-1.51,1.51]:
  for x in [-1.82,0,1.82]:
   box(x,y,-.31,.244,.21,.36,'4a3027',10)
  block(0,y,-.106,4.295,.195,.101,'533729',10)
 box(0,0,-.067,4.32,3.64,.035,'392722',10)
 for i,c in enumerate(['684231','714734','744936','69402f','704534','6e4836','72432f','6b4232','704433']):
  block((i-4)*.464,0,-.007,.458,3.585,.091,c,12,.009)
 for s in [-1,1]:
  block(s*2.142,0,.012,.149,3.826,.187,'51352c',12)
  block(0,s*1.839,.012,4.138,.148,.185,'59392c',10)
  for k in [-1,1]:
   x=s*2.141;y=k*1.839
   box(x,y-k*.081,.116,.117,.274,.023,iron,1)
   box(x-s*.166,y,.116,.217,.109,.023,iron,1)
   peg(x,y-k*.155,.126,.023,.014,bronze)
   peg(x-s*.208,y,.126,.023,.014,bronze)
 # Two horizontal cleats outside the sword crossing carry the shield.
 for y in [-.48,1.014]:
  block(0,y,.299,.41,.131,.53,iron,1)
  block(0,y,.572,.519,.16,.047,bronze,1)
def sword(s):
 node('Greatsword_'+str(s),s*1.13,2.36,-4.218)
 # Each sword has an independent depth plane, including at the crossing.
 z=.073*s
 p=mapping((s*.009,.025,z),(-s*.756,.65458,0),(.65458,s*.756,0),(0,0,1))
 for x in [.32,2.985]:
  a,b,c=p(x)
  block(a,b,-.253+.024,.233,.199,.056,'423b38',1)
  for k in [-1,1]:
   w=.174 if x<1 else .124
   u,v,_=p(x,k*w)
   line((a,b,-.222),(u,v,-.195),.033,iron,1,7)
   line((u,v,-.199),(u,v,c+.016),.027,iron,1,7)
   tip=p(x,k*(w-.052),.041)
   line((u,v,c+.016),tip,.024,bronze,13,7)
   peg(tip[0],tip[1],tip[2]-.017,.024,.033,'b28348')
 # Four ground planes and a narrow cutting bevel.
 for k in [-1,1]:
  for j in [-1,1]:
   rows=[(.0,.164),(.23,.164),(.37,.151),(2.74,.12),(3.122,.098),(3.36,.065),(3.637,.001)]
   for (a,r),(b,R) in zip(rows,rows[1:]):
    def v(u,w,f,h):return p(u,k*w*f,j*w*h)
    q(v(a,r,0,.305),v(a,r,.852,.063),v(b,R,.852,.063),v(b,R,0,.305),'93a5b1' if k*s>0 else '596979',1)
    q(v(a,r,.852,.063),v(a,r,1,0),v(b,R,1,0),v(b,R,.852,.063),'b9bdba',1)
  pts=[(-.061,.012),(-.071,.193),(-.042,.356),(.048,.542),(.117,.553),(.105,.469),(.039,.321),(.041,.193),(.083,.024)]
  front=[p(x,k*y,.058) for x,y in pts];rear=[p(x,k*y,-.058) for x,y in pts]
  join(front,rear,bronze,13)
  for i in range(len(pts)):
   for a,d,c in [(front,.078,'b6874c'),(rear,-.059,bronze)]:
    m=p(.0,k*.215,d)
    q(a[i-1],a[i],m,m,c if i not in [2,3,4] else gold,13)
 profile(p,[(-.793,.071,.067,'512a21'),(-.662,.078,.073,'683225'),(-.269,.067,.065,'623529'),(-.126,.083,.077,'5a3024')],11,12)
 # One continuous overlapping leather ribbon, ends tucked into the collars.
 def wrap(t,shift):
  x=-.768+.072*t+shift
  r=.076+.011*min(1.,abs(x+.398)*3.9)
  return p(x,r*cos(t*tau),r*.969*sin(t*tau))
 for i in range(8*14):
  t=i/14;u=(i+1)/14
  for a,b,c in [(0,.06,'84402d'),(.06,.072,'512a23')]:
   q(wrap(t,a),wrap(t,b),wrap(u,b),wrap(u,a),c,11)
 profile(p,[(-.933,.052,.05,bronze),(-.895,.116,.1,brass),(-.823,.127,.113,'936339'),(-.772,.102,.089,bronze),(-.741,.089,.084,brass)],13,10)
 profile(p,[(-.184,.087,.081,bronze),(-.161,.099,.092,brass),(-.082,.095,.089,bronze),(.04,.112,.098,brass)],13)
 for r,d,c in [(.119,.077,bronze),(.094,.094,brass),(.072,.107,'753429')]:
  a=[p(r*cos(tau*i/8),r*sin(tau*i/8),d) for i in range(8)]
  join([p(r*cos(tau*i/8),r*sin(tau*i/8),d-.037) for i in range(8)],a,c,13)
  cap(a,c,13)
def crest():
 node('Crest',0,3.51,-3.89)
 # Shallow crowned shield with a rolled brass rim.
 outline=[(0,1.05),(.38,.994),(.77,.915),(.934,.798),(.921,.326),(.886,-.066),(.824,-.302),(.694,-.539),(.493,-.766),(.236,-.963),(0,-1.124)]
 outline+= [(-x,y) for x,y in outline[-2:0:-1]]
 def ring(r,z):return [(x*r,y*r,z) for x,y in outline]
 layers=[(1,-.049,'573a29'),(1,.017,'80552f'),(.98,.043,'d5ad64'),(.922,.046,'ae7f40'),(.902,.027,'805429'),(.865,.036,'1d2b3b'),(.837,.044,'3b5261'),(.53,.108,'273e53'),(.17,.143,'2d455a')]
 for (r,z,_),(R,Z,c) in zip(layers,layers[1:]):join(ring(r,z),ring(R,Z),c,13 if r>.91 else 4)
 cap(ring(.17,.143),'2d455a',4);cap(ring(1,-.049),'452c25',10)
 for i in [0,3,5,8,10,12,15,17]:
  x,y=outline[i];peg(.951*x,.951*y,.042,.024,.015,'9e733c')
 # A forged hammer between two swept wings. Relief follows the shield crown.
 def relief(poly,c,top=.018):
  def pt(x,y,d):return x,y,.155-.109*(x*x+y*y)+d
  a=[pt(x,y,-.062) for x,y in poly];b=[pt(x,y,top) for x,y in poly]
  join(a,b,'78512d',13);cap(b,c,13)
 for s in [-1,1]:
  for j,(u,v,w,h) in enumerate([(.118,.051,.724,.498),(.139,-.139,.634,.183),(.146,-.329,.494,-.123)]):
   relief([(s*u,v),(s*(u+.117),v+.112),(s*w,h),(s*(w-.092),h-.134),(s*(u+.051),v-.062)],['cba25c','b88b4c','aa7742'][j])
 # Broad striking face, tapered peen and bound handle.
 relief([(-.063,.471),(.063,.471),(.079,-.549),(-.079,-.549)],'aa743d',.024)
 relief([(-.109,-.482),(.109,-.482),(.086,-.587),(0,-.643),(-.086,-.587)],'d5ad67',.039)
 relief([(-.409,.556),(-.156,.549),(.208,.523),(.371,.411),(.417,.299),(.186,.358),(-.167,.337),(-.409,.312)],'dfba71',.052)
 relief([(-.435,.575),(-.359,.575),(-.359,.296),(-.435,.296)],'be8a45',.064)
 relief([(-.091,.554),(.084,.551),(.084,.331),(-.091,.331)],'986234',.067)
 peg(0,.441,.2,.034,.014,'e2ba73')
def trophy():
 back();sword(-1);sword(1);crest()
if __name__=='__main__':
 trophy();export()
