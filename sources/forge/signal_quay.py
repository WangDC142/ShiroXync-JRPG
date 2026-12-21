"""Whitesail's roof infrastructure above the old flood line.
All deck levels fixed in metres. The signal gallery projects over the old customs office.
"""
from maritime import *

def shade_roof(g,x,y,z,rx,rz,h,capx,capz,mat='searoof',tint='c5d5c0',hip=True):
 def ring(w,d,k):
  return [(x-w,y+k,z+d),(x+w,y+k,z+d),(x+w,y+k,z-d),(x-w,y+k,z-d)]
 low=ring(rx,rz,0.);top=ring(capx,capz,h)
 for k in range(4):
  j=(k+1)%4
  L=max(.5,lens(sub(low[k],low[j]))/2.7)
  # Project along the eave. The sheet seams keep their pitch across both triangles of a trapezoid.
  inset=(L-lens(sub(top[k],top[j]))/2.7)*.5
  length=hypot(h,rz-capz if k%2==0 else rx-capx)/2.13
  g.face([low[k],low[j],top[j],top[k]],mat,tint,[(0,length),(L,length),(L-inset,0),(inset,0)])
  if hip:g.beam(low[k],top[k],.087,.082,'metal',BRASS)
  g.beam(low[k],low[j],.147,.139,'cedar','a18864')
 g.flat(x-capx,z-capz,x+capx,z+capz,y+h,mat,tint)

def harbour_signal(g,x,y,z):
 """Signal office. A tapered two-storey pilot house on the old quay, with bridge wings and a semaphore mast."""
 with g.at(x,y,z),g.group('Tide_Signal_Office',folder='Houses',double=True):
  g.info.setdefault('houses',[]).append([x,z])
  g.block(0,0,5.587,4.382)
  g.box(0,.211,0,5.587,.579,4.346,'granite','a7a6a2')
  g.box(0,1.72,0,5.336,2.554,4.181,'saltbrick','d5bca4')
  g.card('hatch',0,.164,2.197,1.886,2.471)
  threshold(g,2.168,2.23,.111)
  g.glow(0,1.46,2.494,2.61,.81)
  for s in [-1,1]:
   g.card('cabinlight',1.742*s,1.153,2.167,1.216,1.215)
   with g.at(s*1.813,0,2.128):sea_frieze(g,1.154,.538,.0,3,.402)
   g.box(s*2.558,1.648,2.123,.263,2.917,.263,'ivory','cbbeaa')
   g.box(s*1.157,1.727,2.134,.152,2.51,.182,'cedar','987e54')
   with g.at(2.664*s,0,0,s*pi*.5):
    for i in [-1,1]:
     g.card('seawin',i*.957,1.161,.168,1.575,1.312)
     g.beam((i*1.622,1.971,.046),(i*1.622,3.174,.716),.166,.154,'cedar','94765b')
    g.glow(0,1.737,.173,2.22,.72)
   # Forward-projecting wing brackets end high enough to walk underneath.
   for xx in [1.004,2.444]:
    g.beam((s*xx,2.141,2.028),(s*xx,3.179,2.912),.152,.145,'cedar','926846')
  g.box(0,3.039,0,6.057,.236,4.785,'ivory','cdbf9c')
  g.box(0,3.223,.164,6.982,.192,5.643,'hull','c8bdad',bottom=True)
  g.box(0,3.364,.164,7.041,.088,5.713,'metal','ca9661')
  # The upper glazed pilot room has chamfered corners.
  ring=[(-1.841,1.82),(1.841,1.82),(2.572,1.085),(2.572,-1.353),(1.834,-1.94),(-1.834,-1.94),(-2.572,-1.353),(-2.572,1.085)]
  for k,(a,b) in enumerate(ring):
   c,d=ring[(k+1)%8];L=hypot(c-a,d-b)
   with g.at((a+c)*.5,3.328,(b+d)*.5,-atan2(d-b,c-a)):
    g.box(0,1.227,0,L+.02,2.451,.16,'hull','c2dae2')
    g.box(0,.451,.09,L+.076,.257,.219,'ivory','e0d4ae')
    g.box(0,2.253,.091,L+.083,.159,.203,'metal',BRASS)
    g.box(-L*.5,1.262,.062,.117,2.503,.225,'cedar','846048')
    if L>1.44:
     n=2 if L>3.21 else 1
     for i in range(n):
      xx=L*((i+.5)/n-.5)
      g.card('seawin',xx,.642,.144,L/n*.91,1.485)
      g.glow(xx,1.411,.273,2.031,.846)
    else:g.card('cabinlight',0,1.012,.147,.799,.802)
  for i in range(13):
   v=mix(-3.381,3.381,i/12)
   g.cylinder(v,3.35,2.927,.043,.881,'metal','916b54',sides=6)
  for h in [3.734,4.194]:
   g.box(0,h,2.912,6.873,.064,.07,'metal',BRASS)
   for s in [-1,1]:g.box(s*3.4,h,.118,.075,.069,5.601,'metal',BRASS)
  for s in [-1,1]:
   for i in range(8):g.cylinder(s*3.401,3.357,2.319-i*.708,.044,.811,'metal','907349',sides=6)
   g.card('buoy',s*2.41,3.17,3.011,.964,.958)
  g.card('sailflag',0,2.937,3.037,.887,1.233)
  shade_roof(g,0,5.814,0,3.174,2.37,1.236,1.57,.803)
  g.box(0,7.121,0,3.214,.161,1.708,'metal',BRASS)
  for s in [-1,1]:
   g.cylinder(1.241*s,7.139,0,.132,1.423,'metal','80543d',.079,8)
   g.beam((1.241*s,7.812,0),(0,9.285,0),.049,.056,'canvas','bf9d6e')
  g.cylinder(0,7.084,0,.119,3.189,'cedar','e1b480',.067,8)
  g.box(0,9.312,0,3.472,.137,.14,'cedar','dbb775')
  g.card('sailflag',0,8.036,.184,.883,1.358)
  for s in [-1,1]:
   g.pole((s*1.356,8.731,0),(s*1.356,9.373,0),.079,.08,'metal',BRASS)
   g.ball(s*1.356,8.637,0,.282,'canvas','d3472e' if s>0 else 'f4dc98',8)
  g.ball(0,10.275,0,.162,'metal','ffcf81',8)

def old_quarter(g,x,y,z,w,d,h,kind,theta=.0):
 """The flooded merchant crescent. Tide levels stay at world zero across all façades."""
 with g.at(x,y,z,theta),g.group('Arcade_Above_Tide',folder='OldTown',double=True):
  f=d*.5
  k=kind%5
  base=['ivory','saltbrick','hull','saltbrick','granite'][k]
  colour=['cdbea3','c69476','9cacbc','bd967f','c3bbb4'][k]
  g.box(0,h*.5,0,w,h,d,base,colour)
  for level in range(1,4):
   yy=h-2.76*(level-1)
   if yy<-.01:continue
   g.box(0,yy-.067,0,w+.194,.199,d+.187,'rivets' if k in [2,4] else 'ivory','b6ac98')
   for u,depth,angle,span in [(0,f,0,w),(-.5*w,0,-pi*.5,d),(.5*w,0,pi*.5,d)]:
    with g.at(u,yy,depth,angle):
     n=max(2,int(span/1.769))
     for i in range(n):
      xx=span*((i+.5)/n-.5)
      if k==2 and i%2==1:
       g.card('porthole',xx,-1.811,.166,1.145,1.145)
      else:
       g.card('darkglass',xx,-2.221,.156,span/n*.805,1.671)
       g.box(xx,-2.267,.16,span/n*.851,.129,.289,'granite','aaa692')
  if k in (1,2,3):
   shade_roof(g,0,h,0,w*.548,f+.285,h*.176+.323,w*(.427 if k==3 else .237),f*(.213 if k==2 else .551),'searoof' if k!=2 else 'verdigris','a2bcb8')
   for sign in [-1,1]:
    g.box(sign*w*.271,h+.493,f*.892,1.289,1.21,1.365,base,colour)
    g.card('porthole',sign*w*.271,h+.177,f*.892+.701,.917,.912)
    shade_roof(g,sign*w*.271,h+1.141,f*.892,.836,.872,.524,.064,.514)
   if k==1:
    g.box(w*.334,h+.73,-.77,.853,3.34,.778,'saltbrick','bb937f')
    g.box(w*.334,h+2.391,-.77,.955,.247,.862,'granite','b4aaa2')
  elif k==4:
   # A drowned bathhouse with a ribbed verdigris dome and roof lantern.
   rr=min(w,d)*.527
   g.cylinder(0,h-.12,0,rr,.843,'ivory','b6bfba',rr,16)
   g.cylinder(0,h+.656,0,rr*1.054,.216,'metal',BRASS,rr*1.054,16)
   for i in range(16):
    def point(t,angle):
     return (rr*cos(t)*cos(angle),h+.868+rr*sin(t),rr*cos(t)*sin(angle))
    for j in range(6):
     a=j*pi*.069;b=(j+1)*pi*.069
     u=i*pi*.125;v=u+pi*.125
     g.face([point(a,u),point(b,u),point(b,v),point(a,v)],'verdigris','9ed0bd')
     if i%2==0:g.beam(point(a,u),point(b,u),.092,.087,'metal',BRASS)
   g.cylinder(0,h+.83+rr*.964,0,rr*.278,1.114,'hull','b7c3b8',rr*.267,8)
   g.cylinder(0,h+1.925+rr*.964,0,rr*.382,.861,'searoof','9ab296',.044,8)
  else:
   shade_roof(g,0,h,0,w*.53,f+.19,.481,w*.439,f*.799,'verdigris')
   g.box(-w*.282,h+1.18,0,w*.33,2.813,d*.678,'saltbrick','d2b59c')
   g.card('darkglass',-w*.282,h+.614,d*.349,1.881,1.534)
   shade_roof(g,-w*.282,h+2.61,0,w*.223,d*.401,1.174,w*.098,.117)
   for i in range(3):
    xx=(.082+i*.131)*w
    g.cylinder(xx,h+.281,0,.228,2.633,'rivets','77736e',.206,10)
    g.cylinder(xx,h+2.767,0,.266,.26,'copper','ae7b5b',sides=10)
  for side in [-1,1]:
   g.cylinder(side*(w*.5-.178),-.22,f+.152,.092,h+.285,'copper','ae7659',sides=8)


def flooded_roof(g,x,y,z,w,d,i):
 """Six former houses. Roof ruins sit inside the same footprint that boat hulls test."""
 with g.at(x,y,z),g.group('Chimneys_Above_Water',folder='OldTown',double=True):
  if i in (1,3,5):
   # Near surface skylight with tilted vents, a collapsed truss and a warning ring.
   shade_roof(g,0,.026,0,w*.517,d*.516,1.21 if i==3 else .787,w*.406,d*.239,'verdigris','7ea0a1')
   H=1.215 if i==3 else .791
   g.box(0,H+.344,0,w*.736,.699,d*.444,'hull','a4b9bf')
   for s in [-1,1]:
    g.card('darkglass',s*w*.174,H+.019,d*.238,w*.286,.639)
    g.box(0,H+.685,s*d*.247,w*.839,.146,.151,'cedar','876449')
   shade_roof(g,0,H+.692,0,w*.424,d*.276,.178 if i==5 else .456,w*.345,.021,'searoof','8cbeb8')
   if i==1:
    g.cylinder(1.605,H-.377,-.417,.091,2.221,'cedar','936841',sides=8)
    g.card('buoy',1.605,H+.993,-.256,.843,.87)
   return
  cheek(g,0,0,0,w-.462,d-.375,.171,1.733,'saltbrick','searoof','d29b7f','886d57','90b0aa',scale=.67)
  g.card('porthole',0,.282,d*.5-.094,1.071,1.032)
  g.cylinder(w*.252,1.096,-.319,.211,1.436,'rivets','897569',sides=9)
  g.cylinder(w*.252,2.468,-.319,.252,.158,'copper','c6915c',sides=9)
  if i==0:
   g.box(-w*.264,1.187,.278,1.43,1.773,1.641,'hull','91a1b7')
   g.card('darkglass',-w*.264,1.093,1.11,1.246,.823)
   shade_roof(g,-w*.264,2.031,.278,.943,1.116,.644,.059,.883,'searoof','8abaa1')
   g.card('ivy',w*.298,.176,d*.523,1.876,.711,'8b9b68')



def sea_frieze(g,span,base,depth,tiles=4,height=.41):
 """A single row of hand-painted wave tiles, aligned to the glazing beads."""
 g.face([(-span*.5,base,depth),(span*.5,base,depth),(span*.5,base+height,depth),(-span*.5,base+height,depth)],'waveglaze','fff7da',[(0,.667),(tiles/3.,.667),(tiles/3.,.334),(0,.334)])
 for yy in [base,base+height]:
  g.box(0,yy,depth-.011,span+.031,.044,.063,'metal',BRASS)

def roof_hostel(g,x,y,z):
 """A salvaged ferry deckhouse moved onto the exchange. Quarter-round wings,
 riveted rubbing strakes and a half-deck instead of a warehouse barrel vault."""
 g.info.setdefault('houses',[]).append([x,z])
 g.info.setdefault('silhouette',[]).append(['steamerinn',x,z,2.931])
 with g.at(x,y,z),g.group('Ferry_Roof_Inn',folder='Houses',double=True):
  # Keep the old quay stair and the dry strip across the front of the inn.
  g.block(0,0,5.99,3.939)
  def outline(rx,rz,r,cy=0.):
   p=[]
   for sx,sz,b in [(1,1,0),(1,-1,pi*.5),(-1,-1,pi),(-1,1,pi*1.5)]:
    for k in range(5):
     a=b+pi*.125*k
     p.append((sx*(rx-r)+r*sin(a),cy+sz*(rz-r)+r*cos(a)))
   return p
  def layer(rx,rz,r,cy,lo,hi,mat,tone,cap=False,detail=False):
   loop=outline(rx,rz,r,cy)
   for j,(a,b) in enumerate(loop):
    c,d=loop[(j+1)%len(loop)]
    length=hypot(c-a,d-b)
    g.face([(a,lo,b),(c,lo,d),(c,hi,d),(a,hi,b)],mat,tone,[(0,(hi-lo)/2.31),(length/2.31,(hi-lo)/2.31),(length/2.31,0),(0,0)],ao=[.71,.71,1.,1.])
    if cap:
     face=[(0,hi,cy),(a,hi,b),(c,hi,d)]
     g.face(face,mat,tone,[(xx/2.31,zz/2.31) for xx,_,zz in face])
    if detail and j%5 in (0,4):
     g.cylinder(a,lo,b,.066,hi-lo,'copper','ba8e57',sides=7)
   return loop
  layer(2.963,1.948,.831,0,-.079,.43,'granite','b3b4ae')
  layer(2.858,1.881,.804,0,.345,2.852,'ivory','ebe2bc',detail=True)
  for yy,rr,mat,tone in [(.433,.003,'hull','889ba1'),(.963,-.044,'metal',BRASS),(2.645,-.023,'cedar','936043'),(2.844,.094,'hull','708d95')]:
   layer(2.939+rr,1.966+rr,.867,0,yy,yy+(.154 if yy!=.963 else .072),mat,tone,cap=yy>2.8)
  for s in [-1,1]:
   g.card('cabinlight',1.483*s,1.194,1.967,1.109,1.116)
   g.glow(s*1.512,1.736,2.192,2.621,.776)
   with g.at(s*1.537,0,1.902):sea_frieze(g,1.061,.573,0.,3,.369)
   with g.at(2.871*s,.0,0.,s*pi*.5):
    sea_frieze(g,2.014,.573,.037,5,.369)
    for xx in [-.523,.523]:g.card('cabinlight',xx,1.27,.048,.894,.899)
   with g.at(s*2.592,0,1.639,s*pi*.25):
    g.card('buoy',0,1.18,.083,.8,.804)
    g.box(0,2.009,.052,.792,.087,.091,'cedar','a7734b')
   g.box(s*.909,1.578,1.971,.125,2.568,.173,'cedar','905f42')
   g.box(s*.902,2.152,2.09,.202,.086,.263,'metal',BRASS)
   g.card('lamp',s*.919,1.698,2.223,.333,.474)
  g.card('hatch',0,.164,1.998,1.743,2.271)
  g.glow(0,1.623,2.341,2.746,.76)
  threshold(g,1.947,2.12,.105)
  # A curved storm canopy projects from the deck. Tie rods touch only the walls.
  def awning(u,v):
   return ((u-.5)*(4.647-.893*v),2.986-.405*v-.124*sin(pi*v)+.204*(2*u-1)**2,1.956+.946*v+.226*sin(pi*u)*v)
  for i in range(10):
   a=i*.1;b=a+.1
   tone='b54c3c' if i in (0,1,4,5,8,9) else 'f0dbaf'
   for j in range(5):
    t=j/5.;u=t+.2
    g.face([awning(a,u),awning(b,u),awning(b,t),awning(a,t)],'canvas',tone,[(a*3,u),(b*3,u),(b*3,t),(a*3,t)])
   p=awning(a,1);q=awning(b,1)
   g.face([add(p,(0,-.139,0)),add(q,(0,-.139,0)),q,p],'canvas',tone)
   g.beam(p,q,.045,.049,'metal','c79a65')
  for s in [-1,1]:
   g.beam((s*1.963,2.021,1.893),awning(1 if s>0 else 0,1),.064,.063,'metal',BRASS)
  # A smaller sleeping cabin sits aft with a raised cupola over the skylight.
  layer(2.081,1.228,.629,-.322,2.951,4.535,'hull','a6bdc2',detail=True)
  layer(2.156,1.297,.692,-.323,3.166,3.289,'ivory','e6d8b1')
  layer(2.34,1.442,.811,-.322,4.467,4.646,'cedar','b28657',cap=True)
  layer(2.281,1.433,.791,-.321,4.634,4.726,'searoof','c0e1cc',cap=True)
  layer(1.667,.619,.399,-.317,4.71,4.976,'verdigris','a0bfaa',cap=True)
  g.box(0,4.993,-.297,2.648,.062,.84,'metal',BRASS)
  for i in range(3):
   xx=(i-1)*.963
   g.card('seawin',xx,3.321,.984,.923,1.067)
   if i!=1:g.glow(xx,3.809,1.124,1.987,.518)
  for s in [-1,1]:
   with g.at(2.092*s,0,-.321,s*pi/2):
    g.card('cabinlight',0,3.366,.06,.93,.936)
   # Pair of swan-neck ventilators salvaged from the old engine room.
   xx=s*1.744
   g.cylinder(xx,4.71,-.557,.156,.821,'ivory','e1ccb2',sides=10)
   a=(xx,5.52,-.557)
   for j in range(4):
    ang=pi*(j+1)*.125
    b=(xx,5.52+.247*sin(ang),-.557+.247*(1-cos(ang)))
    g.pole(a,b,.156,.164,'ivory','ddcba2',9);a=b
   g.pole(a,(xx,5.768,-.057),.162,.259,'copper','d09562',11)
   g.pole((xx,5.768,-.063),(xx,5.768,-.032),.192,.196,'plain','5e352d',11)
  # Narrow guard rail, ladder and projecting mast pennant.
  for i in range(10):
   xx=mix(-2.46,2.46,i/9.)
   g.cylinder(xx,2.981,1.695,.031,.612,'metal','a27f5e',sides=6)
  for hh in [3.249,3.562]:
   g.box(0,hh,1.695,4.984,.056,.052,'metal',BRASS)
   for s in [-1,1]:g.beam((s*2.46,hh,1.695),(s*2.846,hh,.955),.056,.056,'metal',BRASS)
  for s in [-1,1]:
   g.cylinder(s*2.846,2.981,.955,.041,.611,'metal',BRASS,sides=7)
  g.cylinder(0,4.985,.018,.074,1.551,'cedar','d4b07a',.054,8)
  g.box(0,6.321,.019,1.276,.086,.101,'metal',BRASS)
  g.card('sailflag',0,5.116,.093,.874,1.19)
  for s in [-1,1]:g.beam((0,6.29,.011),(s*1.248,5.011,.024),.036,.039,'canvas','c69461')
  g.ball(0,6.547,.019,.112,'metal','e7af56')

