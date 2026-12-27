"""The repair shop intake desk, ledger, strongbox and tool bench."""
from build import node,groups,export,box,line,q
from smith_displays import block,peg,join,cap,roundrect
from math import sin,cos,pi,tau
from random import Random
iron='403e40'; tin='797573'; aged='a47845'; dark='513226'; oak='78452d'; honey='96603e'; ink='674635'
def desk(w,d,h,main):
 z=d/2
 # Shouldered corner posts, recessed rails, tenons and a separate solid top.
 for s in [-1,1]:
  for k in [-1,1]:
   x=s*(w/2-.137);v=k*(z-.122)
   block(x,(h-.116)/2,v,.177,h-.116,.162,oak,12)
   block(x,.061,v,.187,.111,.177,iron,1)
   block(x,.148,v,.186,.069,.17,'643927')
  block(s*(w/2-.139),h/2,0,.111,h-.29,d-.292,'653923',12)
  for y in [.222,h-.244]:
   block(s*(w/2-.113),y,0,.103,.107,d-.179,honey)
   box(s*(w/2-.137),y,z-.035,.081,.064,.038,'9e704e',12)
  block(0,.211,s*(z-.129),w-.305,.133,.14,oak)
  block(0,h-.215,s*(z-.128),w-.292,.128,.144,dark)
 block(0,h/2,-.022,w-.354,h-.279,d-.341,'422b24')
 # Three framed bays on the service side. Leave the thumb recesses in shadow.
 count=3 if main else 4
 step=(w-.42)/count
 for i in range(count):
  x=step*(i-(count-1)*.5)
  if i:
   block(x-step*.5,h*.493,z-.106,.103,h-.449,.098,oak,12)
  c='304453' if main and i==1 else ('6d402c' if i%2 else '75442e')
  block(x,h*.49,z-.125,step-.091,h-.512,.062,c,4 if main and i==1 else 12)
  for s in [-1,1]:
   block(x,h*.49+s*(h-.558)*.5,z-.081,step-.083,.042,.043,'895238')
  if main and i==1:
   for s in [-1,1]:
    box(x+s*(step/2-.105),h*.49,z-.081,.045,h-.586,.041,honey,12)
  else:
   y=h*.61
   block(x,y,z-.081,.252,.077,.037,iron,1)
   for s in [-1,1]:peg(x+s*.092,y,z-.067,.023,.048,aged)
   line((x-.094,y,z-.019),(x+.094,y,z-.019),.017,'ae8755',13,9)
 for j,c in enumerate(['855137','935c3a','8b5336']):
  block(0,h-.072,(j-1)*d/3,w,.144,d/3-.003,c,10,.013)
 for s in [-1,1]:
  x=s*(w/2-.105)
  block(x,h-.103,z+.001,.207,.079,.026,iron,1)
  block(s*(w/2+.001),h-.103,z-.117,.027,.079,.245,iron,1)
  for u in [-.064,.064]:peg(x+u,h-.103,z+.012,.015,.011)
  block(s*(w/2-.141),h-.241,z-.029,.083,.216,.025,iron,1)
  peg(s*(w/2-.141),h-.309,z-.017,.015,.01)
def counter():
 node('Service_Counter',.56,0,-1.15,(4.78,1.17))
 desk(4.78,1.17,1.09,True)
 block(-.066,1.099,-.012,1.409,.018,.808,'823e2e',11,.008)
 for s in [-1,1]:
  box(-.066,1.109,-.012+s*.368,1.337,.002,.008,'b1774b',11)
  box(-.066+s*.669,1.109,-.012,.008,.002,.742,'b1774b',11)
 node("Steel_Billets",.56,0,-1.15)
 # Three tapered steel billets on a hide offcut. Both lower bars carry the top one.
 block(1.017,1.102,-.023,.749,.024,.629,'4e3329',11,.012)
 for j,(x,y,z,w,c) in enumerate([(.997,1.114,-.168,.625,'6e7379'),(1.031,1.114,.103,.598,'777c82'),(1.012,1.23,-.032,.56,'898985')]):
  rings=[roundrect(x,y+t,z,w-2*r,.239-2*r,.026) for t,r in [(0,.009),(.012,0),(.104,.024),(.116,.038)]]
  for i in range(3):join(rings[i],rings[i+1],c if i<2 else 'a0a19d',1)
  cap(rings[-1],c,1)
  # Shallow maker's stamp.
  for s in [-1,1]:
   line((x-.172,y+.117,z+s*.026),(x-.141,y+.117,z),.0037,iron,1,5)
def book():
 node('Ledger',-.75,1.092,-1.19)
 rng=Random(41)
 block(0,.015,0,1.102,.034,.741,'653326',11)
 block(0,.029,0,.079,.055,.766,'7c3927',11)
 def page(s,u,v,h=0):
  return (s*(.013+.503*u),.078+.047*sin(pi*(u**.71))-.011*u+.006*v*v+h,v*.335)
 for s in [-1,1]:
  for i in range(18):
   a=i/18;b=(i+1)/18
   for j in range(4):
    v=-1+.5*j
    q(page(s,a,v),page(s,a,v+.5),page(s,b,v+.5),page(s,b,v),'e2cd9e',6)
   for v in [-1,1]:
    A=page(s,a,v);B=page(s,b,v)
    q(A,B,(B[0],.032,B[2]),(A[0],.032,A[2]),'bc996c',6)
  for u in [0.,1.]:
   for j in range(4):
    v=-1+.5*j;A=page(s,u,v);B=page(s,u,v+.5)
    q(A,B,(B[0],.032,B[2]),(A[0],.032,A[2]),'b6986c',6)
  for y in [.042,.053]:
   box(s*.267,y,.336,.49,.002,.002,'98794d',6)
  for y in [.043,.054]:
   box(s*.517,y,0,.004,.003,.663,'8f7752',6)
  def stroke(x,X,v,width,col):
   N=max(1,int((X-x)*26))
   for k in range(N):
    u=x+(X-x)*k/N;U=x+(X-x)*(k+1)/N
    q(page(s,u,v,.003),page(s,U,v,.003),page(s,U,v+width,.003),page(s,u,v+width,.003),col,6)
  stroke(.091,.913,-.688,.013,'a3603c')
  stroke(.126,.437,-.819,.033,'80402d')
  for j in range(4 if s<0 else 3):
   v=-.476+j*.306+rng.uniform(-.018,.018)
   # A few tally strokes at the page margin, with checked-off repairs.
   for m in range(1+(j+(1 if s>0 else 0))%3):
    u=.091+.032*m if s>0 else .896-.032*m
    q(page(s,u,v-.034,.003),page(s,u+.012,v-.034,.003),page(s,u+.023,v+.04,.003),page(s,u+.011,v+.04,.003),ink,6)
   u=.244
   for k in range(rng.randint(2,4)):
    X=min(.71,u+rng.uniform(.065,.174))
    if X-u<.021:break
    stroke(u,X,v+rng.uniform(-.02,.017),rng.uniform(.019,.037),ink)
    u=X+rng.uniform(.027,.052)
   if j!=2:
    u=.811 if s>0 else .102
    for a,b,U,V in [(u,v,u+.027,v+.037),(u+.027,v+.037,u+.085,v-.052)]:
     q(page(s,a,b,.003),page(s,a,b+.021,.003),page(s,U,V+.021,.003),page(s,U,V,.003),'953c2a',6)
  if s>0:
   for v in [.691,.741]:stroke(.662,.902,v,.014,'974735')
 # Cloth bookmark exits the binding and drapes to the desktop.
 q((-.014,.079,.242),(.013,.079,.242),(.02,.079,.376),(-.014,.079,.376),'943722',11)
 q((-.014,.079,.376),(.02,.079,.376),(.039,.003,.419),(.006,.003,.419),'873225',11)
def cash():
 node('Cash_Box',2.39,1.09,-1.24)
 block(0,.035,0,.713,.07,.535,dark)
 block(0,.177,0,.679,.236,.498,oak)
 block(0,.285,0,.699,.036,.521,iron,1)
 block(0,.317,0,.712,.044,.543,'855032')
 # Rear knuckles seat the lid against the box rim.
 for s in [-1,1]:
  line((s*.224-.06,.298,-.275),(s*.224+.06,.298,-.275),.024,aged,13,8)
 # Crown of the lid, with straps following the curvature.
 def pt(x,a,e=0):return x,.338+(.094+e)*cos(a),(.269+e)*sin(a)
 for i in range(12):
  a=-pi/2+i*pi/12;b=a+pi/12
  q(pt(-.353,a),pt(.353,a),pt(.353,b),pt(-.353,b),'945b39',10)
  for s in [-1,1]:
   x=.224*s
   q(pt(x-.029,a,.008),pt(x+.029,a,.008),pt(x+.029,b,.008),pt(x-.029,b,.008),'514847',1)
   q(pt(.353*s,a),pt(.353*s,b),(.353*s,.337,0),(.353*s,.337,0),dark,10)
 for s in [-1,1]:
  x=.224*s
  for k in [-1,1]:
   box(x,.191,k*.262,.057,.296,.031,iron,1)
  for y in [.094,.251,.315]:peg(x,y,.274,.012,.009)
  block(.344*s,.176,0,.021,.069,.174,iron,1)
  for k in [-1,1]:line((.343*s,.178,k*.061),(.384*s,.151,k*.061),.013,aged,13)
  line((.384*s,.151,-.061),(.384*s,.151,.061),.014,aged,13)
 block(0,.231,.267,.129,.157,.035,'ad7943',13,.012)
 line((-.068,.306,.294),(.068,.306,.294),.018,'c09757',13,9)
 peg(0,.229,.284,.017,.008,'352d29')
 box(0,.208,.291,.015,.032,.005,'352d29',1)
def bench():
 node('Toolbench',0,0,-4.06,(4.12,1.25))
 desk(4.12,1.25,1.03,False)
 node("Repair_Tools",0,0,-4.06)
 # One actual pair of pivoted repair tongs and a hafted file, clear of the clerk.
 block(-1.268,1.04,.02,1.247,.02,.741,'513633',11)
 for s in [-1,1]:
  pts=[(-1.796,1.073,.181+s*.087),(-1.633,1.073,.18+s*.082),(-1.287,1.073,.17+s*.057),(-1.158,1.098+.017*s,.17),(-1.071,1.076,.17-s*.071),(-.968,1.074,.17-s*.062),(-.904,1.073,.17-s*.023)]
  for a,b in zip(pts,pts[1:]):line(a,b,.023,'535053',1,8)
 line((-1.158,1.057,.17),(-1.158,1.143,.17),.043,'92683d',13,9)
 block(-1.181,1.062,-.144,.692,.024,.088,'757779',1)
 line((-1.781,1.091,-.144),(-1.494,1.091,-.144),.041,'945332',10,9)
 line((-1.556,1.091,-.144),(-1.493,1.091,-.144),.045,aged,13,9)
def intake():
 for k in list(groups):
  if k.startswith(('Tongs_','Ingot_')):del groups[k]
 counter();bench();book();cash()
if __name__=='__main__':
 intake();export()
