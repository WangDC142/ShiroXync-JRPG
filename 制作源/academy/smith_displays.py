"""Smith-only service rack and goose-guard showcase. All dimensions are local metres."""
from build import node,groups,export,box,line,q
from math import sin,cos,tau,pi,sqrt
from smith_station import join,cap
def roundrect(x,y,z,w,d,b):
 a=w/2;v=d/2
 return [(x+u,y,z+r) for u,r in [(a,v-b),(a-b,v),(-a+b,v),(-a,v-b),(-a,-v+b),(-a+b,-v),(a-b,-v),(a,-v+b)]]
oak='73442f'; dark='482c25'; light='955f3c'; brass='be9050'; bronze='946434'; iron='45424a'; blue='273b4b'
def block(x,y,z,w,h,d,c=oak,t=10,b=.014):
 if min(w,h,d)<.055:
  box(x,y,z,w,h,d,c,t)
  return
 b=min(b,h*.32,w*.2,d*.2)
 rings=[roundrect(x,y+v,z,w-2*r,d-2*r,b*1.24) for v,r in [(-h/2,b),(-h/2+b,0),(h/2-b,0),(h/2,b)]]
 cap(rings[0],c,t)
 for a,k in zip(rings,rings[1:]):join(a,k,c,t)
 cap(rings[-1],c,t)
def peg(x,y,z,r,l,c=brass):
 rings=[[(x+u*cos(i*tau/8),y+u*sin(i*tau/8),v) for i in range(8)] for u,v in [(r,z),(.91*r,z+l)]]
 join(*rings,c,13);cap(rings[-1],c,13)
def cabinet(w,d,h,front):
 z=d*.5
 for s in [-1,1]:
  for k in [-1,1]:
   x=s*(w*.5-.147);v=k*(z-.136)
   block(x,.116,v,.172,.222,.165,dark,12)
   block(x,.044,v,.18,.074,.176,iron,1)
  block(s*(w*.5-.146),h*.49,0,.143,h-.154,d-.167,oak,12)
 block(0,.151,0,w-.127,.106,d-.118,dark)
 block(0,(h+.058)*.5,0,w-.337,h-.262,d-.223,'38241f')
 # Recessed panels and paired pulls. The lower repair bench has three shallow drawers.
 count=2 if front else 3
 width=(w-.426)/count
 for i in range(count):
  x=width*(i-(count-1)*.5);y=(h+.064)*.5
  block(x,y,z-.092,width-.023,h-.317,.073,'593627')
  block(x,y,z-.054,width-.115,h-.395,.024,'69412e' if front else '755039')
  if front:
   for s in [-1,1]:
    box(x+s*(width/2-.094),y,z-.031,.048,h-.383,.041,'84553a',12)
  block(x,y+.013,z-.032,.251,.078,.03,iron,1,.009)
  for s in [-1,1]:peg(x+s*.087,y+.013,z-.021,.021,.048)
  line((x-.089,y+.013,z+.027),(x+.089,y+.013,z+.027),.018,brass,13,8)
 block(0,h-.119,0,w-.066,.057,d-.055,dark)
 block(0,h-.056,0,w,.112,d,light,10,.019)
def mapping(base,a,b,c):
 return lambda x,y=0.,z=0.:tuple(base[i]+x*a[i]+y*b[i]+z*c[i] for i in range(3))
def profile(p,rows,t=1,n=10):
 prev=None
 for x,w,h,c in rows:
  a=[p(x,w*cos(i*tau/n),h*sin(i*tau/n)) for i in range(n)]
  if prev:join(prev,a,c,t)
  else:cap(a,c,t)
  prev=a
 cap(a,c,t)
def ribbon(p,path,w,c,t=13):
 for a,b in zip(path,path[1:]):line(p(*a),p(*b),w,c,t,7)
def blade(p,L,w,bright):
 # Raised central ridge, two separately tempered planes and a narrow ground edge.
 rows=[(.0,1),(.135,1.035),(.226,.918),(.71,.791),(.846,.677),(.946,.338),(1.,.009)]
 for s in [-1,1]:
  for k in [-1,1]:
   for (a,A),(b,B) in zip(rows,rows[1:]):
    def v(x,r,u,h):return p(x*L,s*u*w*r,k*h*w*r)
    tone=(('a6bac2' if s>0 else '61768b') if bright else ('8596a2' if s>0 else '4e5b67'))
    q(v(a,A,0,.324),v(a,A,.845,.076),v(b,B,.845,.076),v(b,B,0,.324),tone,1)
    q(v(a,A,.845,.076),v(a,A,1,0),v(b,B,1,0),v(b,B,.845,.076),'c3c7bb' if bright else '939999',1)
 # A small brass flight mark set just beyond the ricasso.
 if bright:
  for s in [-1,1]:
   q(p(.262,0,.05),p(.206,s*.052,.035),p(.119,s*.094,.02),p(.218,s*.018,.046),'c5924e',13)
   q(p(.258,0,.052),p(.226,s*.019,.048),p(.174,s*.014,.049),p(.207,0,.052),'b07b36',13)
  ribbon(p,[(.219,0,.051),(.29,0,.052),(.316,.009,.05),(.344,0,.049)],.009,'c69750')
def grip(p,l,c,hero=False):
 profile(p,[(-l,.056,.053,c),(-l+.077,.071,.059,c),(-.156,.064,.057,c),(-.055,.081,.069,c)],11)
 n=8 if hero else 6
 for i in range(n):
  x=-l+.074+(l-.204)*i/n
  profile(p,[(x,.069,.059,c),(x+.011,.073,.063,'a35533' if hero else '754c38'),(x+.022,.069,.059,c)],11)
 profile(p,[(-l-.088,.051,.047,bronze),(-l-.053,.093,.076,brass),(-l+.012,.094,.082,bronze),(-l+.05,.069,.06,brass)],13,8)
 profile(p,[(-.128,.074,.063,bronze),(-.103,.081,.069,brass),(-.057,.082,.07,bronze)],13)
def goose(p):
 # Swept wing quillons, stepped trailing feathers and a blue enamel boss.
 for s in [-1,1]:
  outline=[(-.093,.012),(-.094,.127),(-.019,.223),(.116,.331),(.226,.368),(.14,.248),(.18,.246),(.08,.152),(.118,.144),(.018,.071),(.034,.012)]
  a=[p(x,y*s,.051) for x,y in outline];b=[p(x,y*s,-.051) for x,y in outline]
  join(a,b,bronze,13)
  for j in range(len(a)):
   m=p(.004,s*.119,.084)
   q(a[j-1],a[j],m,m,'ce9e54' if j<6 else 'a57335',13)
   q(b[j],b[j-1],p(0,s*.119,-.06),p(0,s*.119,-.06),bronze,13)
  ribbon(p,[(.013,.097*s,.087),(.048,.184*s,.078),(.146,.308*s,.063)],.009,'e5bc72')
 for z,r,c in [(.078,.108,bronze),(.097,.087,'e0b766'),(.109,.064,'1d5268')]:
  a=[p(-.021+r*cos(i*pi/4),r*sin(i*pi/4),z) for i in range(8)]
  join([p(-.021+r*cos(i*pi/4),r*sin(i*pi/4),z-.03) for i in range(8)],a,c,13)
  cap(a,c,13)
def scabbard(p,L,w,c):
 profile(p,[(0,w,.061,c),(.12*L,w,.061,c),(.78*L,w*.817,.053,c),(.943*L,w*.553,.037,c),(L,.017,.012,c)],11,12)
 for x,r in [(.015,1.068),(.176,1.024),(.778,.894)]:
  profile(p,[(x*L,r*w,.067,bronze),(x*L+.034,r*w,.067,brass)],13)
 profile(p,[(.91*L,w*.735,.051,bronze),(.967*L,w*.456,.034,bronze),(L+.014,.018,.016,brass)],13)
def front():
 node('Right_Display',4.73,0,1.67,(2.99,1.53))
 cabinet(2.99,1.53,.673,True)
 block(0,.685,-.008,2.77,.024,1.318,blue,4,.008)
 for z in [-.61,.598]:box(0,.698,z,2.69,.002,.014,'a27b4b',13)
 # Blade climbs gently toward the right. The cradles meet its lower bevel.
 a=.121;p=mapping((-.61,1.064,.027),(cos(a),sin(a),0),(-sin(a),cos(a),0),(0,0,1))
 blade(p,1.706,.135,True);grip(p,.526,'813b2b',True);goose(p)
 for u,r in [(-.317,.52),(1.225,.786)]:
  x,y,z=p(u,-r*.135)
  block(x,.728,z,.312,.062,.388,dark)
  block(x,(y+.745)/2,z,.116,y-.745,.154,oak,12)
  block(x,y-.018,z,.164,.043,.233,'633829',11,.008)
  if u<0:block(x-.068,y+.014,z,.038,.097,.116,'553027',11,.008)
  for k in [-1,1]:
   block(x,y+.021,z+k*.092,.123,.119,.041,bronze,13,.008)
   block(x,y+.063,z+k*.083,.095,.052,.023,'552d24',11,.006)
 # Companion sheath rests flat on the front of the baize.
 p=mapping((.683,.763,.423),(-1,0,0),(0,0,1),(0,1,0))
 scabbard(p,1.498,.099,'703627');grip(p,.369,'49322b')
 profile(p,[(-.058,.139,.061,bronze),(-.016,.145,.064,brass)],13)
 for x in [-.524,.412]:
  block(x,.703,.423,.082,.014,.169,'542f23',11,.003)
def rear():
 node('Rear_Sideboard',4.5,0,-4.05,(3.35,1.21))
 cabinet(3.35,1.21,.631,False)
 block(0,.674,.152,3.119,.086,.411,dark)
 for s in [-1,1]:
  x=s*1.463
  block(x,1.108,.013,.114,.948,.166,oak,12)
  block(x,.716,.045,.174,.167,.615,'60402e')
  line((x,.737,.345),(x,1.127,.077),.041,bronze,13,7)
  block(x,1.55,.013,.139,.081,.177,iron,1)
 block(0,1.366,-.018,3.002,.154,.113,oak)
 # Separate toe sockets and leather-lined forks, leaving the centre of the window open.
 for i,(x,L,angle,w) in enumerate([(-1.126,1.207,.079,.103),(.59,1.536,-.105,.124),(1.177,1.096,.055,.091)]):
  bottom=.732
  axis=(sin(angle),-cos(angle),0)
  base=(x-L*sin(angle),bottom+L*cos(angle),.154)
  p=mapping(base,axis,(cos(angle),sin(angle),0),(0,0,1))
  if i==1:blade(p,L,w,False)
  else:scabbard(p,L,w,'53322c' if i==0 else '293641')
  grip(p,[.42,.517,.378][i],'55362b' if i!=1 else '603827')
  width=[.202,.259,.179][i]
  for s in [-1,1]:
   ribbon(p,[(-.022,0,0),(-.017,s*width*.69,0),(.044,s*width,0)],.033,'967346' if i==0 else '585257',13 if i==0 else 1)
  block(x,.744,.154,.277,.058,.24,iron,1)
  block(x,.775,.154,.192,.01,.133,'382a23',11,.003)
  for s in [-1,1]:block(x+s*.103,.812,.154,.039,.107,.19,oak,12,.007)
  u=x-(1.386-bottom)*sin(angle)/cos(angle)
  for s in [-1,1]:
   block(u+s*(w+.026),1.368,.124,.052,.078,.221,bronze,13,.008)
   block(u+s*(w+.026),1.396,.221,.059,.115,.059,'714632',11,.012)
  block(u,1.373,.226,2*w+.038,.056,.025,'633e2c',11,.007)
  peg(u+w+.022,1.387,.253,.019,.012)
def displays():
 for k in list(groups):
  if k.startswith(('Short_','Blade_')) or k in ('Stand_Front','Stand_Back'):del groups[k]
 front();rear()
if __name__=='__main__':
 displays();export()

