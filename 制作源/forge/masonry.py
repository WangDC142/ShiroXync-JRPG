"""Windbell Crossing. Model library for cut stone, roof carpentry, and waterworks."""
from mesh import *
BROWN='b99883';CHARCOAL='635b5f';OCEAN='657f85';WARM='f9dbb1';BRASS='d7a059'
def cheek(g,x,y,z,w,d,h,rise,mat,cover,clr,trim,roof_tint='ffffff',gable=True,scale=1.):
 # Ridge along local Z. Slight kick at the eaves. Fascia, bargeboards and ridge caps are geometric.
 def roof_level(f):return h+rise*(1.-f)+.095*max(f-.67,0.)**2*14.
 for side in [-1,1]:
  if gable:
   zl=z+side*d*.5
   a=(x-w*.5,y+h,zl);b=(x+w*.5,y+h,zl);c=(x,y+h+rise,zl)
   if side<0:a,b=b,a
   g.face([a,b,c],mat,clr,[(0,1.1),(w/2.6,1.1),(w/5.2,1.1-rise/2.6)],ao=[.76,.76,.9])
  for k,(lo,hi) in enumerate([(0,.76),(.76,1.12)]):
   ha=roof_level(lo);hb=roof_level(hi);xa=x+side*w*.5*lo;xb=x+side*w*.5*hi
   zf=z+d*.5+.38*scale;zb=z-d*.5-.38*scale
   q=[(xa,y+ha,zb),(xa,y+ha,zf),(xb,y+hb,zf),(xb,y+hb,zb)]
   s=SIZE.get(cover,2.32);tl=hypot(w*.5,rise)/s
   uv=[(0,lo*tl),((d+.76*scale)/s,lo*tl),((d+.76*scale)/s,hi*tl),(0,hi*tl)]
   if side<0:q=q[::-1];uv=uv[::-1]
   g.face(q,cover,roof_tint,uv)
   for f in [zf,zb]:
    g.beam((xa,y+ha-.045,f),(xb,y+hb-.045,f),.188*scale,.155*scale,'oak',trim)
    g.beam((xa,y+ha+.04,f+(.015 if f==zf else -.015)),(xb,y+hb+.04,f+(.015 if f==zf else -.015)),.045,.16,'metal',BROWN)
   if k==1:
    g.box(xb,y+hb-.09,z,.13,.202*scale,zf-zb+.15,'oak',trim,bottom=True)
    g.box(xb+side*.05,y+hb+.015,z,.1,.065,zf-zb+.17,'metal',OCEAN)
    for j in range(int(d/.72)+1):
     zz=z-d*.48+j*d*.96/max(1,int(d/.72))
     g.beam((x+side*w*.465,y+h-.29,zz),(xb,y+hb-.12,zz),.123,.125,'oak',trim)
 g.box(x,y+h+rise+.041,z,.214,.175,d+.98*scale,cover,roof_tint,bottom=True)
 for dz in [-1,1]:
  g.ball(x,y+h+rise+.135,z+dz*(d/2+.42*scale),.117,'metal',BRASS,6,1.42)

def mullion(g,x,y,z,kind,w=1.2,h=1.38,balcony=False,flow='daisy',shadows=True):
 # Protruding sills and recessed glazing cast real shadows.
 g.box(x,y+h*.4,z+.018,w*.78,h*.75,.068,'oak','4c4545')
 g.card(kind,x,y,z+.066,w,h,base=.82)
 g.box(x,y+.04,z+.091,w*.94,.12,.24,'oak','bf9e80',bottom=True)
 if balcony:
  g.box(x,y-.03,z+.19,w*.82,.29,.265,'oak','b18b68',bottom=True)
  g.box(x,y+.085,z+.202,w*.86,.057,.315,'metal','a38563')
  for i in range(3):
   g.card(flow,x+(i-1)*w*.24,y+.036,z+.28,w*.4,.31+.07*(i%2),.96,lean=.08,flip=(i==1))
 if shadows and kind in ('shutter','lancet'):g.glow(x,y+h*.55,z+.21,2.3,.68)

def chimney(g,x,y,z,w,h):
 g.box(x,y+h*.5,z,w,h,w*.87,'wall','c8b5aa')
 g.box(x,y+h-.15,z,w+.08,.085,w*.87+.08,'basalt','978477')
 g.box(x,y+h+.02,z,w+.18,.19,w*.87+.18,'basalt','e0c3aa',bottom=True)
 for side in [-1,1]:
  g.cylinder(x+w*.22*side,y+h+.08,z,.13,.25,'tile','e6b493',sides=7)
  g.cylinder(x+w*.22*side,y+h+.3,z,.155,.047,'tile','cc987a',sides=7)
 g.info['smoke'].append([*g.pos((x,y+h+.34,z)),.4])

def bracket(g,x,y,z,sign='sheaf'):
 # Mortised oak bracket and a thick panel with a simple inlaid pictogram.
 g.box(x,y-.24,z,.173,.68,.24,'oak','89664e')
 g.box(x,y,z+.37,.142,.145,1.02,'oak','a68969')
 g.beam((x,y-.49,z),(x,y-.04,z+.56),.11,.114,'oak','907560')
 g.box(x,y-.018,z+.73,1.12,.124,.16,'oak','a68868')
 for s in [-1,1]:
  g.box(x+s*.34,y-.151,z+.73,.082,.26,.11,'metal','967452')
 with g.at(x,y-.6,z+.73):
  g.box(0,0,0,1.07,.745,.161,'oak','986e4e',bottom=True)
  for side in [-1,1]:g.box(0,side*.329,.066,1.106,.085,.107,'oak','cea165')
  def stroke(a,b,width=.062):
   g.beam((*a,.111),(*b,.111),width,.046,'plain','dcb774')
  if sign=='sheaf':
   stroke((0,-.235),(0,.216))
   for s in [-1,1]:
    for t in [-.09,.061]:stroke((0,t),(s*.176,t+.127),.081)
  else:
   g.box(-.051,-.02,.103,.306,.345,.048,'plain','d7b172')
   g.box(-.051,.17,.113,.389,.066,.061,'plain','e3c18a')
   for h in [-.099,.094]:stroke((.11,h),(.249,h))
   stroke((.249,-.116),(.249,.116))

def eave(g,x,y,z,w,depth,red=True,tilt=.49):
 n=max(5,round(w/.38))|1
 for i in range(n):
  a=x-w*.5+w*i/n;b=x-w*.5+w*(i+1)/n
  tint1=('a25040' if red else '42717a') if i%2==0 else 'd8c49e'
  for k in range(3):
   t=k/3;u=(k+1)/3
   p=[(a,y-tilt*t**.66,z+depth*t),(a,y-tilt*u**.66,z+depth*u),(b,y-tilt*u**.66,z+depth*u),(b,y-tilt*t**.66,z+depth*t)]
   g.face(p,'canvas',tint1,[(0,t),(.0,u),(w/n,u),(w/n,t)],ao=[.94,1.,1.,.94])
  g.face([(a,y-tilt-.146,z+depth),(b,y-tilt-.146,z+depth),(b,y-tilt,z+depth),(a,y-tilt,z+depth)],'canvas',tint1)
  for j in range(5):
   t=pi*j/5;u=pi*(j+1)/5
   c=(a+b)*.5
   g.face([(c,y-tilt-.14,z+depth),(c-cos(t)*w/n*.5,y-tilt-.14-sin(t)*.115,z+depth),(c-cos(u)*w/n*.5,y-tilt-.14-sin(u)*.115,z+depth)],'canvas',tint1)
 for i in [-1,1]:
  g.beam((x+i*w*.48,y-.65,z),(x+i*w*.48,y-tilt-.07,z+depth-.08),.08,.09,'oak','ba9d82')
 g.box(x,y-tilt-.03,z+depth-.045,w+.21,.073,.085,'oak','bc926a')

def cottage(g,name,x,y,z,w=5.35,d=4.48,h=3.8,rise=2.43,a=0.,red=False,style=0,sign='',smoke=True,block=True):
 with g.at(x,y,z,a),g.group('Houses_'+name,folder='Houses',double=True):
  cover='tile' if red else 'slate';t=['eee0c8','e3ded5','e1caaa','e9cfad','d3dfd8'][style%5]
  wood=['958578','969094','96816c','b28d73','888483'][style%5]
  rt=['bec5c8','d4bbb1','b1c5c5','c6ad9c','b7b4c4'][style%5]
  wh=1.09 if h<=4.7 else 2.51
  g.info.setdefault('houses',[]).append([x,z])
  if block:g.block(0,0,w+.23,d+.24)
  else:g.box(0,-1.32,0,w+.25,2.54,d+.25,'wall','a7a397')
  g.box(0,wh*.5-.18,0,w+.13,wh+.37,d+.13,'wall','cac2b9',.58)
  g.box(0,(h+wh)*.5,0,w,h-wh,d,'lime',t,.75)
  for yy,bh,ex in [(.18,.22,.245),(wh,.18,.21),(h-.16,.26,.2)]:
   g.box(0,yy,0,w+ex,bh,d+ex,'basalt' if yy<.5 else 'oak',wood,bottom=True)
  for s in [-1,1]:
   zz=s*(d/2+.055)
   for xx in [-w*.5,w*.5,-w*.193,w*.193]:
    g.box(xx,(h+wh)*.5,zz,.18,h-wh+.25,.19,'oak',wood,.71)
   for side in [-1,1]:
    xx=w/2*side
    g.beam((xx*.39,h-.24,zz),(xx*.87,h+rise*.115,zz),.11,.15,'oak',wood)
    g.beam((xx*.44,h-.2,zz),(xx*.72,h-.66,zz),.132,.14,'oak',wood)
    g.beam((xx,h-.85,zz),(xx*.74,h-.22,zz),.143,.12,'oak',wood)
    g.beam((xx*.1,h-.065,zz),(xx*.58,h+rise*.416,zz),.175,.168,'oak',wood)
    g.beam((xx*.57,h-.07,zz),(xx*.57,h+rise*.43,zz),.14,.146,'oak',wood)
    g.beam((xx*.20,h+rise*.7,zz),(xx*.20,h+rise*.1,zz),.144,.135,'oak',wood)
   g.box(0,h+rise*.501,zz,.15,rise*.964,.159,'oak',wood)
   g.box(0,h+rise*.39,zz,w*.62,.123,.152,'oak',wood)
   with g.at(s*(w/2+.039),0,0,s*pi/2):
    for xx in [-d*.322,0,d*.322]:g.box(xx,(h+wh)*.5,.025,.162,h-wh,.14,'oak',wood)
    if h>4.7:g.box(0,h-.58,.018,d,.085,.106,'oak',wood)
    for side in [-1,1]:
     if h>4.7:mullion(g,side*d*.21,.78,.05,'lancet',.82,1.31,False,shadows=False)
     mullion(g,side*d*.21,wh+.34,.05,'shutter',min(1.21,d*.31),1.,False,shadows=False)
  zf=d/2+.11
  g.card('door',0,.11,zf+.044,1.96,2.45,base=.66)
  if block:
   g.doorstep(0,.193,zf+.19,2.11,.71)
   g.doorstep(0,.094,zf+.54,2.35,.44)
  g.box(0,.078,zf+.19,2.11,.23,.71,'step','d0c5b6')
  g.box(0,.043,zf+.54,2.35,.102,.44,'wall','c1b5a8')
  for side in [-1,1]:
   xx=side*w*.335
   if h>4.7:
    mullion(g,xx,.83,zf,'lancet',.98,1.38,side>0,'lupine')
    mullion(g,xx,wh+.43,zf,'shutter',min(w*.256,1.54),1.16,side<0)
   else:mullion(g,xx,wh+.24,zf,'shutter' if style%2==0 else 'lancet',min(w*.257,1.42),1.26,True,'lupine' if red else 'daisy')
   if style%3==0 or side>0:
    g.card('ivy',w*.484*side,h-.73,zf+.112,.79,.85,.80,lean=-.074,flip=side<0)
  if h>4.7:mullion(g,0,wh+.45,zf+.03,'lancet',1.07,1.43,False)
  else:g.card('standard',0,2.55,zf+.138,.83,1.22,base=1.)
  g.card('rose' if style in [2,4] else 'lancet',0,h+.155,zf+.10,1.1,1.18)
  if sign:
   bracket(g,-w*.472,3.39,zf+.145,sign)
   if style==1 or h>4.7:eave(g,0,2.94,zf+.09,2.39,.725,red=red,tilt=.21)
  g.glow(0,2.22,zf+.43,2.43,1.1)
  cheek(g,0,0,0,w,d,h,rise,'lime',cover,t,wood,rt)
  if smoke:chimney(g,-w*.29 if style%2==0 else w*.28,h+.1,-d*.19,.67,rise*.86+.37)
  if style in [1,3,4]:
   # Timber-framed projecting dormer on both slopes.
   for s in [-1,1]:
    with g.at(s*w*.342,h+.16,d*.096,pi*.5*s):
     g.box(0,.47,0,1.43,.94,1.68,'lime',t)
     cheek(g,0,0,0,1.46,1.61,.95,.69,'lime',cover,t,wood,rt,scale=.59)
     g.card('lancet',0,.01,.847,.72,.976)
     g.box(0,.018,.83,1.59,.1,.17,'oak',wood)
  for side in [-1,1]:
   g.box(side*w*.5,wh*.5,zf,.41,wh,.31,'basalt','c6beb0')
   g.box(side*w*.5,wh,zf,.5,.15,.36,'wall','dbd3c4')

def tower(g,x,y,z,a=0.):
 with g.at(x,y,z,a),g.group('Houses_BellTower',folder='Houses',double=True):
  g.block(0,0,4.82,4.73)
  for side in [1,-1]:g.doorstep(0,.1895+side*.045,2.42-side*.189,2.64-side*.29,1.08)
  g.box(0,3.04,0,4.26,6.31,4.19,'wall','d1c9b7',.70)
  for y1,w,h in [(.20,4.74,.47),(2.93,4.52,.22),(3.22,4.48,.17),(6.,4.59,.33),(6.26,4.85,.17),(8.01,4.33,.28)]:
   g.box(0,y1,0,w,h,w,'basalt','d3c9bc',.77,bottom=True)
  for i in range(4):
   with g.at(0,0,0,i*pi/2):
    g.box(-1.99,3.03,2.07,.52,6.03,.46,'wall','bcb196')
    if i==0:
     g.card('door',0,.18,2.151,2.27,2.71)
     for s in [-1,1]:
      g.box(0,.11+s*.045,2.42-s*.189,2.64-s*.29,.159,1.08,'wall','dfccaa')
      g.card('standard',s*1.47,.91,2.22,.75,2.1)
    else:
     for s in [-1,1]:g.card('lancet',s*.85,.98,2.155,.963,1.72)
    g.card('dial' if i%2==0 else 'rose',0,3.49,2.159,2.31,2.31)
    g.box(-1.77,7.1,1.72,.33,1.71,.35,'oak','a0876f')
    g.beam((-1.82,7.03,1.72),(-.92,7.94,1.72),.193,.18,'oak','a58c75')
    g.beam((1.82,7.03,1.72),(.92,7.94,1.72),.193,.18,'oak','a58c75')
    for p in [-1,1]:g.box(p*1.54,4.61,2.116,.12,2.72,.12,'basalt','a19889')
    g.glow(0,4.38,2.31,2.8,.93)
  with g.group('Tower_BronzeBell',(0,7.88,.61),role='towerbell',folder='Houses'):
   g.cylinder(0,6.376,.61,.834,.125,'metal','f6b756',r2=.728,sides=18)
   g.cylinder(0,6.488,.61,.714,.777,'metal','cf8d47',r2=.434,sides=18)
   g.cylinder(0,6.619,.61,.679,.032,'metal','ffcb68',r2=.682,sides=18)
   g.cylinder(0,7.245,.61,.473,.21,'metal','e5af61',r2=.247,sides=18)
   g.cylinder(0,7.44,.61,.139,.473,'metal','976c3a')
   g.ball(0,6.336,.61,.127,'metal','916339',10)
  g.glow(.0,7.06,1.779,2.39,1.083,'fdb062')
  for i in range(4):
   with g.at(0,0,0,i*pi/2):
    g.face([(-2.54,7.91,2.54),(2.54,7.91,2.54),(1.62,8.79,1.62),(-1.62,8.79,1.62)],'slate','a9bec4',[(0,.6),(2.2,.6),(1.8,0),(.4,0)])
    g.face([(-1.62,8.79,1.62),(1.62,8.79,1.62),(0,12.55,0)],'slate','adc4c8',[(0,1.78),(1.55,1.78),(.775,0)])
    g.beam((-2.54,7.91,2.54),(-1.62,8.79,1.62),.127,.127,'metal','b69c64')
    g.beam((-1.62,8.79,1.62),(0,12.55,0),.111,.111,'metal','b69c64')
    g.beam((-2.54,7.9,2.54),(2.54,7.9,2.54),.14,.17,'oak','c2ac8a')
  g.cylinder(0,12.34,0,.054,1.21,'metal','d1ad67')
  g.ball(0,12.58,0,.246,'metal','ffce66',9)
  g.ball(0,13.55,0,.105,'metal','ffdd77',7)

def wheel(g,x,y,z,r=2.32,a=-.24,speed=-.275):
 with g.at(x,y,z,a):
  with g.group('Mill_Axle',folder='Waterworks'):
   g.pole((0,0,-2.2),(0,0,1.04),.184,mat='oak',col='9c7c5f',sides=12)
   for side in [-1,1]:
    g.beam((side*1.12,-r-.32,.89),(0,.12,.89),.25,.23,'oak','826c58')
   g.box(0,.09,.96,.66,.41,.45,'oak','76675b')
  with g.group('Mill_Wheel',axis=turn(Z,a),role='wheel',speed=speed,folder='Waterworks',double=True):
   for side in [-1,1]:
    zz=side*.42
    for i in range(24):
     t=i*tau/24;u=(i+1)*tau/24
     for rr,th,c in [(r-.102,.183,'b68c69'),(r*.71,.109,'a68163')]:
      g.beam((cos(t)*rr,sin(t)*rr,zz),(cos(u)*rr,sin(u)*rr,zz),th,.135,'oak',c)
     if i%3==0:
      g.beam((.07*cos(t),.07*sin(t),zz),(cos(t)*(r-.1),sin(t)*(r-.1),zz),.152,.128,'oak','c39876')
      g.pole((cos(t)*r*.72,sin(t)*r*.72,zz),(cos(t)*r*.72,sin(t)*r*.72,zz+.104),.064,mat='metal',col='c5a171',sides=6)
     if side==1:
      g.beam((cos(t)*(r-.25),sin(t)*(r-.25),0),(cos(t)*(r+.093),sin(t)*(r+.093),0),.11,1.06,'oak','9d7756')
   g.pole((0,0,-.78),(0,0,.78),.344,mat='oak',col='b88c60',sides=12)
   g.pole((0,0,.76),(0,0,.81),.362,mat='metal',col='775847',sides=12)

def arch_bridge(g,x0,x1,y,z,w=3.21,lift=.43,depth=2.1,name='Quay'):
 # The opening is an ellipse with solid spandrels and a second ring of voussoirs.
 L=x1-x0;cx=(x1+x0)*.5;r=L*.413;cnt=28
 def crown(u):return y+lift*sin(pi*u)
 def soffit(x):
  v=(x-cx)/r
  return y-depth+(depth+lift-.58)*sqrt(max(0,1.-v*v))
 with g.group('Bridges_'+name,(cx,y,z),folder='Bridges',double=True):
  for i in range(cnt):
   u=i/cnt;v=(i+1)/cnt;a=mix(x0,x1,u);b=mix(x0,x1,v);h=crown(u);j=crown(v)
   z0=z-w/2;z1=z+w/2
   p=[(a,h,z1),(b,j,z1),(b,j,z0),(a,h,z0)]
   g.face(p,'paving','ebded0',[(xx/2.7,zz/2.7) for xx,_,zz in p])
   ba=soffit(a);bb=soffit(b)
   g.face([(a,ba,z0),(b,bb,z0),(b,bb,z1),(a,ba,z1)],'wall','8a8888')
   for side in [-1,1]:
    zz=z+w*.5*side
    q=[(a,ba,zz),(b,bb,zz),(b,j+.055,zz),(a,h+.055,zz)]
    if side<0:q.reverse()
    g.face(q,'wall','bdbab1',[(xx/2.36,-yy/2.36) for xx,yy,_ in q],ao=[.65,.65,1,1] if side>0 else [1,1,.65,.65])
    g.beam((a,h+.095,zz),(b,j+.095,zz),.20,.27,'basalt','b5ac9c')
    if i%2==0:
     k=(i+2)/cnt
     g.beam((a,h+.223,zz),(mix(x0,x1,k)-.012,crown(k)+.223,zz),.147,.339,'wall',g.r.choice(['d6ccba','bbb6a7','dad1be','cbc8bc']))
  for side in [-1,1]:
   zz=z+w*.5*side
   for i in range(17):
    u=i*pi/17+.005;v=(i+1)*pi/17-.005
    def point(t,s):return (cx+(r+s)*cos(t),y-depth+(depth+lift-.59+s)*sin(t),zz+.046*side)
    p=[point(u,0),point(u,.345),point(v,.345),point(v,0)]
    if side<0:p.reverse()
    g.face(p,'wall',g.r.choice(['e7d3b9','c7b8a0','e2ceb6','d0c8b9']),[(.1,.2),(.3,.2),(.3,.42),(.1,.42)])
   for x in [x0+.19,x1-.19]:
    g.box(x,y+.294,zz,.44,.707,.465,'wall','d7c6ab')
    g.box(x,y+.701,zz,.519,.143,.535,'basalt','dbd1c2')
    g.ball(x,y+.862,zz,.147,'metal','ac8e61')
  g.floor(x0,z-w/2+.225,x1,z+w/2-.225,y,y,'x','arch',rise=lift)
