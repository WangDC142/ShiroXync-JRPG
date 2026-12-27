from props import *
from land import *

def timber_bridge(g,x0,x1,z,w,y,fall,name='Span',watch=False):
 # Positive fall sags through the middle. Planks follow the same catenary approximation as feet.
 L=x1-x0;n=ceil(L/.283)
 def height(t):return y-fall*4*t*(1.-t)
 def at(t):return mix(x0,x1,t)
 with g.group('Bridges_'+name,((x0+x1)*.5,y,z),folder='Bridges',double=True):
  for j in range(n):
   a=j/n;b=(j+1)/n;t=(a+b)*.5;xx=at(t);yy=height(t)
   g.box(xx,yy-.083,z,L/n-.008,.165,w+g.r.uniform(.01,.15),'oak',g.r.choice(['cfa17c','d8b18b','ba916d','c9a37f','b09c83']))
   for s in [-1,1]:
    zz=z+s*w*.5
    g.beam((at(a),height(a)-.207,zz-.087*s),(at(b),height(b)-.207,zz-.087*s),.174,.166,'oak','9c785b')
    if j%2==1:g.cylinder(xx,yy,zz-s*.37,.037,.02,'metal','706354',sides=5)
  for s in [-1,1]:
   zz=z+s*(w*.5-.071)
   for t in [0.,1.]:
    x=at(t);g.box(x,y-.13,zz,.329,3.17,.325,'oak','9d8568')
    g.box(x,y+1.44,zz,.411,.164,.393,'metal','726455')
    for j in range(4):g.cylinder(x,y+.822+j*.075,zz,.217,.059,'canvas','c49d69',sides=8)
    if watch and s<0:
     g.box(x,y+1.735,zz,.133,.61,.139,'oak','af8563')
     g.card('lamp',x,y+1.77,zz+.047,.41,.731)
     g.glow(x,y+2.1,zz,3.57,1.37)
   for j in range(16):
    t=j/16;u=(j+1)/16
    for k in [.262,.952]:
     def pt(v):return (at(v),height(v)+k-.159*sin(pi*v*2.)**2,zz)
     g.beam(pt(t),pt(u),.077 if k>.4 else .051,.072 if k>.4 else .047,'canvas','ae8c60')
    if j%2==0 and j>0:g.box(at(t),height(t)+.392,zz,.084,1.14,.102,'oak','997254')
    elif j%2==1:g.beam((at(t),height(t),zz),pt(t),.04,.042,'canvas','8d734a')
   if abs(fall)<.2:
    for t in [.12,.88]:
     g.box(at(t),y-2.,zz,.262,4.02,.261,'oak','86705c')
     g.beam((at(t),y-1.65,zz),(at(t)+(.21*L if t<.5 else -.21*L),y-.206,zz),.189,.2,'oak','b39264')
  g.floor(x0,z-w/2+.217,x1,z+w/2-.217,y,y,'x','sling',sag=fall)
def dock(g,x0,z0,x1,z1,y,name='Landing',walk=True):
 with g.group('Pier_'+name,((x0+x1)*.5,y,(z0+z1)*.5),folder='Quays'):
  n=ceil((z1-z0)/.29)
  for j in range(n):
   g.box((x0+x1)/2,y-.071,mix(z0,z1,(j+.5)/n),x1-x0+g.r.uniform(-.004,.071),.142,(z1-z0)/n-.009,'oak',g.r.choice(['c4a785','c9a87b','b89473','b09578']))
  for side in [x0+.083,x1-.083]:
   for z in ([z1-.21] if walk else [z0+.2,z1-.21]):
    g.cylinder(side,y-2.6,z,.132,3.03,'oak','aa8969',sides=9)
    for j in range(3):g.cylinder(side,y+.207+.067*j,z,.151,.05,'canvas','b69668',sides=8)
    if walk:g.block(side,z,.25,.25)
  if walk:g.floor(x0,z0,x1,z1,y,kind='pier')
def skiff(g,x,y,z,a=-.13):
 with g.at(x,y,z,a),g.group('Pier_Skiff',role='boat',folder='Quays'):
  for s in [-1,1]:
   for i in range(8):
    def p(t,w,h):return (s*w*(max(0,sin(t*pi))**.54),h+.31*(2*t-1)**4,-2.1+t*4.2)
    a=i/8;b=(i+1)/8
    g.face([p(a,.45,-.16),p(b,.45,-.16),p(b,.751,.495),p(a,.751,.495)],'oak','b08d68')
    g.beam(p(a,.751,.50),p(b,.751,.50),.097,.096,'oak','d4ab76')
  g.box(0,.133,0,1.05,.134,2.91,'oak','7b624e')
  for dz in [-.83,0,.83]:g.box(0,.327,dz,1.283,.1,.315,'oak','c6a67e')
  g.beam((-.88,.47,-1.41),(.93,.612,.987),.08,.08,'oak','977752')
  g.beam((.93,.61,.987),(1.383,.686,1.63),.183,.067,'oak','c3a57e')
def gateway(g,x,y,z):
 with g.at(x,y,z),g.group('Town_EastGate',folder='Buildings'):
  for s in [-1,1]:
   zz=s*2.52
   g.block(0,zz,.76,.81)
   h=1.36 if s<0 else .85
   g.box(0,h*.5,zz,.65,h,.69,'wall','bdb6a7')
   for yy in [.13,h]:g.box(0,yy,zz,.84,.166,.83,'basalt','d5c6b1')
   g.box(0,h+.43,zz,.145,.83,.145,'oak','947456')
   g.card('lamp',0,h+.14,zz+.137,.387,.691)
   g.glow(0,h+.45,zz+.22,2.7,.94)
   g.box(0,h+.84,zz,.54,.12,.53,'slate','9f9090')
   if s<0:
    g.box(.57,1.57,zz,.114,3.14,.13,'oak','90775e')
    g.beam((.51,3.08,zz),(1.52,3.08,zz),.107,.12,'oak','bfa07b')
    g.card('standard',1.06,1.83,zz+.036,.79,1.21)
    g.box(-.57,1.12,zz+.47,1.43,.421,.126,'oak','af865f')
    for dy in [-.14,.14]:g.beam((-.56,1.12+dy,zz+.548),(-.28,1.12,zz+.548),.073,.06,'lime','ffdfa0')
def old_arch(g,x,y,z,a=0.,broken=False):
 with g.at(x,y,z,a),g.group('Ruins_Arch',(0,0,0),folder='Ruins',double=True):
  for s in [-1,1]:
   xx=2.15*s;g.block(xx,0,1.27,1.36)
   h=1.61 if broken and s==1 else 3.54
   g.box(xx,h*.5,0,.969,h,1.06,'wall','a7aaa6')
   for yy,ww in [(.12,1.51),(.426,1.27),(.638,1.1),(h-.28,1.255),(h,1.396)]:
    g.box(xx,yy,0,ww,.22,ww,'basalt','c5c4b5')
   g.card('ivy',xx,h-.87,.655,1.36,1.,'9fba97')
   if not (broken and s==1):
    g.card('lancet',xx,1.231,.561,.61,1.39,'b6d7d1')
    g.glow(xx,1.91,.741,2.868,1.62)
  n=17
  def pt(t,rad,z):return (rad*cos(t),3.57+rad*.87*sin(t),z)
  for i in range(n):
   if broken and i<10:continue
   a=i*pi/n+.002;b=(i+1)*pi/n-.002
   rr=2.65+(.19 if i==8 else 0.)
   for j in [-1,1]:
    q=[pt(a,1.63,j*.537),pt(a,rr,j*.537),pt(b,rr,j*.537),pt(b,1.63,j*.537)]
    if j==-1:q.reverse()
    g.face(q,'basalt',g.r.choice(['a6a696','a1a295','c7c6b9','bbb9a9']))
   g.face([pt(a,rr,.537),pt(a,rr,-.537),pt(b,rr,-.537),pt(b,rr,.537)],'moss','959f7f')
   g.face([pt(a,1.63,-.537),pt(a,1.63,.537),pt(b,1.63,.537),pt(b,1.63,-.537)],'wall','8b8e86')
  if not broken:
   g.card('rose',0,4.632,.592,1.18,1.18)
   g.card('ivy',-1.355,4.203,.601,1.771,1.18,'acc192')
   g.cylinder(0,5.92,0,.183,.39,'metal','b89a5f')
   g.ball(0,6.245,0,.232,'metal','e2b35d',8)
def cairn(g,x,y,z,h=1.3,lantern=True):
 with g.at(x,y,z),g.group('Shrines_Marker',folder='Ruins'):
  g.block(0,0,.80,.83)
  for yy,hh,w in [(.02,.21,.957),(.22,.14,.764),(.291,.872,.528),(1.063,.115,.691),(1.21,.173,.943)]:
   g.box(0,yy*h,0,w*h,hh*h,w*h,'basalt','b1b0a4' if yy<1 else 'd5c9ae')
  if lantern:
   g.card('lamp',0,1.223*h,.073,.489*h,.913*h)
   g.glow(0,1.695*h,.115,3.,1.41)
  g.card('ivy',0,.646*h,.437*h,.727*h,.601*h,'c9d1a2')

