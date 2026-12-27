"""Living architecture of the Viridian Court.
Frames follow their centre-lines without flipping. Leaves grow from a ring of
ribs, and bridges and galleries use the exact profile walked by the player.
"""
from province import *

def smooth(nodes,n=4):
 pts=[]
 for i in range(len(nodes)-1):
  a,b,c,d=nodes[max(i-1,0)],nodes[i],nodes[i+1],nodes[min(i+2,len(nodes)-1)]
  for j in range(n):
   t=j/n
   pts.append(tuple(.5*(2*v+(-u+w)*t+(2*u-5*v+4*w-s)*t*t+(-u+3*v-3*w+s)*t*t*t) for u,v,w,s in zip(a,b,c,d)))
 pts.append(nodes[-1])
 return pts

def strand(g,pts,mat='bark',col='ad9785',sides=7,steps=3,flute=0.,cap=False):
 line=smooth(pts,steps) if steps>1 else pts
 s=SIZE.get(mat,2.12);u=None;ring=None;travel=0.;around=max(.16,pts[0][3]*tau/s)
 for i,p in enumerate(line):
  axis=unit(sub(line[min(len(line)-1,i+1)],line[max(i-1,0)]))
  if u is None:u=unit(cross(X if abs(axis[0])<.91 else Z,axis))
  else:u=unit(sub(u,mul(axis,dot(axis,u))))
  v=unit(cross(axis,u))
  def side(j):
   a=j*tau/sides
   rad=max(.004,p[3])*(1.+flute*(.34*sin(3*a+i*.51)+.65*cos(5*a-i*.23)))
   return add(p,mul(add(mul(u,cos(a)),mul(v,sin(a))),rad))
  new=[side(j) for j in range(sides)]
  if ring:
   f=travel;travel+=lens(sub(p,line[i-1]))/s
   for j in range(sides):
    k=(j+1)%sides;ll=around*j/sides;rr=around*(j+1)/sides
    g.face([ring[j],ring[k],new[k],new[j]],mat,col,[(ll,-f),(rr,-f),(rr,-travel),(ll,-travel)],ao=[.89,.89,.99,.99])
  ring=new
 if cap:
  for j in range(sides):g.face([p[:3],ring[j],ring[(j+1)%sides]],mat,col)
def teardrop(g,x,y,z,r,h,mat='aether',col='bafce5'):
 with g.at(x,y,z):
  for y0,y1,r0,r1 in [(0,.17,.034,.77),(.17,.45,.77,1.),(.45,.77,1.,.59),(.77,1.,.59,.026)]:
   g.cylinder(0,h*y0,0,r*r0,(y1-y0)*h,mat,col,r*r1,8)

def crest(g,x,y,z,w,shade='d6ebce',drape=True):
 r=g.r
 for j in [-1,1,0]:
  h=w*r.uniform(.455,.624)
  g.card('canopy' if j!=1 else 'copse',x+w*j*.232,y-h*(.36 if j else .08),z-w*j*.059,w*r.uniform(.702,.953),h,shade,a=.36*j+r.uniform(-.18,.18),lean=h*.19,flip=j==1,base=.57)
 if drape:
  for i in [-1,1]:
   f=w*r.uniform(.226,.39)
   g.card('wisteria' if r.random()<.38 else 'heartvine',x+w*i*.275,y-f+.13*w,z+w*.073,w*r.uniform(.177,.279),f,shade,lean=f*.075,flip=i==1)
def titan(g,tag,x,y,z,radius,height,mark=False,drift=.27,lit=True,shadow=True,roots=True):
 """The fluted central bole, horizontal limbs, buttresses and attached canopy."""
 r=g.r;w=radius;h=height
 with g.at(x,y,z),g.group('Greatwood_'+tag,folder='Forest',double=True,noshadow=not shadow):
  if mark:
   g.block(0,0,w*1.92,w*1.89)
   g.info['crests'].append([x,z,1.08*w])
  knots=[(0,-.74,0,w*1.43),(-.13*w,.14*h,.21*w,w*1.037),(.19*w,.33*h,-.12*w,w*.891),(drift*w,.55*h,0,w*.753),((drift-.27)*w,.76*h,-.3*w,w*.592),(drift*w,.96*h,-.46*w,w*.316)]
  strand(g,knots,'rootfire' if lit else 'bark','b1bb92' if lit else '8b9a7b',14,4,.179)
  if roots:
   for i in range(7):
    a=tau*(i+r.uniform(-.21,.21))/7.
    L=r.uniform(1.7,2.89)*w
    with g.at(0,0,0,a):
     strand(g,[(0,h*.291,w*.053,w*.474),(.08*w,h*.126,w*.69,w*.47),(.23*w,.53*w,.61*L,w*.313),(-.1*w,.11*w,L,.118*w),(-.31*w,-.29*w,L*1.17,w*.026)],'bark' if i%3 else 'rootfire','82906b',9,3,.126)
  for i in range(6):
   a=tau*i/6.+r.uniform(-.24,.26);xx=cos(a);zz=sin(a)
   length=r.uniform(.232,.35)*h
   Y=(.46+.068*i)*h
   # Keep the living canopy above the sightline between the upper walks
   # and their eaves. Low branches still frame the garden from behind.
   if g.key=='crown' and tag.startswith('Main'):
    if tag in ('Main5','Main6'):
     length*=.56
     Y+=.192*h
    elif zz>0.:
     length*=.785
     Y+=.132*h
    elif i==0:
     Y+=.072*h
   end=((drift-.19)*w+length*xx,Y+.143*h,length*zz)
   strand(g,[((drift-.105)*w,Y-.134*h,0,w*.425),((drift-.25)*w+length*.32*xx,Y+.022*h,.376*length*zz,w*.334),((drift-.25)*w+length*.827*xx,Y+.058*h,.733*length*zz,w*.175),(*end,.049*w)],'bark' if i%2 else 'rootfire','8a9f78',8,3,.14)
   crest(g,*end,h*r.uniform(.292,.44),r.choice(['b0c1a6','95bb98','afce90','9face0' if i==4 else 'a3bfa4']))
  crest(g,knots[-1][0],h*.913,-.5*w,h*.52,'c8ddab',False)
def jungle(g,rect,y,n,keep=(),height=(2.7,6.1),separation=3.,clear=1.19):
 a,b,c,d=rect;r=g.r;sites=[]
 for j in range(n*22):
  if len(sites)>=n:break
  x=r.uniform(a,c);z=r.uniform(b,d)
  if g.closest(x,z)<clear:continue
  if any(hypot(x-p,z-q)<w for p,q,w in keep):continue
  if any(hypot(x-u,z-v)<separation for u,v in sites):continue
  if any(abs(x-u)<rx+1.16 and abs(z-v)<rz+1.05 for u,v,rx,rz,t in g.info['blocks']):continue
  h=r.uniform(*height)
  if any(g.closest(x-.057*l,z-l)<.5 for l in (h*.71,h*1.13,h*1.63)):h=min(h,3.68)
  sites.append((x,z))
  g.info.setdefault('groves',[]).append([x,z,h*.207,'green'])
  with g.at(x,y,z,r.uniform(-.4,.4)),g.group('Fanwood',folder='Forest',double=True):
   g.block(0,0,h*.117,h*.111)
   strand(g,[(0,-.147,0,.079*h),(-.079*h,.288*h,0,.055*h),(.055*h,.713*h,-.064*h,.025*h)],'bark','998e77',8,3,.14)
   for s in [-1,1]:
    g.pole((-.07*h,.29*h,0),(.26*h*s,.59*h,-.039*h),.041*h,.014*h,'bark','7b8471')
   crest(g,0,h*.616,0,h*.773,'cddac0',j%3==0)
   for k in range(4):plant(g,sin(k*1.56)*.503,.0,cos(k*1.56)*.46,r.uniform(.69,1.31),'green')
 return sites

def tendon(g,tag,knots,roots=True):
 """Low walls and archways use the same tapered, bent grammar as the high canopy."""
 with g.group('Thrashing_'+tag,folder='Ruins',double=True):
  strand(g,knots,'rootfire','bec59c',12,4,.139)
  line=smooth(knots,4)
  for s in [-1,1]:
   rope=[]
   for j,(x,y,z,r) in enumerate(line):
    ph=j*.312+s*.517
    rope.append((x+cos(ph)*r*.75*s,y+r*.674*sin(ph),z+r*(.682 if s>0 else -.71),r*.202))
   strand(g,rope,'bark','888c60',6,1)
  for j,(x,y,z,r) in enumerate(line[::2]):
   if roots and y+r>.16 and j%3!=0:plant(g,x,y+.81*r,z,.65+r*.62,'green')
   if j%3==0:g.card('heartvine',x,y-1.376*r,z+.88*r,1.54*r,1.73*r,'b8c89e',lean=.062*r)
  if roots:
   for x,y,z,r in line[::2]:
    if y+r>.34 and y-r<1.47:g.block(x,z,r*1.69,r*1.644)

def roundhouse(g,name,x,y,z,r,door=True,grand=False,yaw=0.,variant=0,ruin=False):
 """Seed pod. A shell of heartwood held by bowed structural staves.
 The roof is two or three whorls of spoon-shaped overlapping leaves."""
 shade=['badeb0','f8ceb5','d6dabe','b5d6d5'][variant%4]
 with g.at(x,y,z,yaw),g.group('Flower_'+name,folder='Homes',double=True):
  H=4.88 if grand else mix(3.03,3.71,variant%3*.5);q=r*.93
  if ruin:H*=.78
  if door:
   g.block(0,-.04,1.408*r,1.48*r)
   g.block(0,0,1.826*r,.915*r)
   g.block(0,0,1.01*r,1.826*r)
   g.info.setdefault('buds',[]).append([x,z,r,grand])
  def loc(a,rad,h):return (rad*sin(a),h,rad*cos(a))
  def band(h0,h1,a,b,mat,c,n=28):
   for i in range(n):
    t=i*tau/n;v=(i+1)*tau/n;s=SIZE.get(mat,2.38)
    u0=i*tau*max(a,b)/n/s;u1=(i+1)*tau*max(a,b)/n/s
    g.face([loc(t,a,h0),loc(v,a,h0),loc(v,b,h1),loc(t,b,h1)],mat,c,[(u0,-h0/s),(u1,-h0/s),(u1,-h1/s),(u0,-h1/s)],ao=[.813,.813,1.,1.])
  profile=[(-.129,.856),(.074,.967),(.32,.99),(.64,.926),(.48*H,1.),(.76*H,.928),(H,.751)]
  for i,((a,w),(b,v)) in enumerate(zip(profile,profile[1:])):
   mat=['bark','rootfire','bark','silkwood','silkwood','silkwood'][i]
   band(a,b,w*q,v*q,mat,'9ea17c' if ruin else shade)
  for h,rad,k,m in [(.34,.985,.132,'metal'),(.67,.968,.089,'bark'),(H*.857,.944,.092,'metal')]:
   band(h,h+k,rad*q,(rad-.018)*q,m,'c69b55' if m=='metal' else '847655')
  nw=12 if grand else 10
  for j in range(nw):
   ang=tau/nw*(j+.5);w=q
   strand(g,[(*loc(ang,w,.124),.163),(*loc(ang,.975*w,.8),.107),(*loc(ang,.995*w,.505*H),.077),(*loc(ang,1.027*w,.813*H),.125),(*loc(ang,1.029*w,.838*H),.096)],'bark','8c6544',7,3)
   strand(g,[(*loc(ang,1.057*w,.228),.057),(*loc(ang,1.033*w,H*.517),.038),(*loc(ang,1.025*w,.829*H),.058)],'metal','f6c56a',5,3)
   if j==0 or ruin and j%3:continue
   ang=j*tau/nw
   with g.at(0.,0.,0.,ang):
    wi=min(1.207,q*.464);hh=min(H*.62,2.312)
    g.card('budwin',0,.78,q+.038,wi,hh,'a2c7ad' if ruin else 'fff7e5')
    g.beam((-wi*.56,.736,q+.014),(wi*.56,.736,q+.014),.094,.213,'metal','b68845')
    if j%2 and door:g.glow(0,1.42,q+.16,2.84,1.1)
  def petals(base,rad,rise,n,off,tone,flare=0.):
   # Sculpted convex leaf panels. Width is measured in radians and tapers at the hem.
   def pt(j,t,u):
    a=(j+off+u*.515)*tau/n
    foot=abs(u)**1.7*(1.-t)**3
    k=(1.-t)
    d=rad*(.036+.95*k**1.596+.078*sin(pi*t)+.056*(1-u*u)*k-.162*foot)
    d+=flare*sin(pi*t)**2
    h=base+rise*t+.395*foot-.207*(1.-u*u)*k*k
    return (d*sin(a),h,d*cos(a))
   for j in range(n):
    C=tint(tone,.87+.119*((j+variant)%3)/2)
    for i in range(6):
     t=i/6;T=(i+1)/6
     for m in range(4):
      u=m*.5-1.;U=u+.5
      g.face([pt(j,t,u),pt(j,t,U),pt(j,T,U),pt(j,T,u)],'leafroof',C,[(.5+u*.48,1-t),(.5+U*.48,1-t),(.5+U*.48,1-T),(.5+u*.48,1-T)],ao=[.86,.86,.998,.998])
    for side in [-1,1]:
     strand(g,[(*pt(j,t,side),.041 if grand else .032) for t in (0,.18,.4,.75,1.)],'metal','d6ba69',5,1)
     strand(g,[(*pt(j,0,u*side),.071) for u in (0,.36,.74,1.)],'metal','b0924e',5,1)
    if j%3==1:
     x0,y0,z0=pt(j,0,0)
     g.card('wisteria' if j%2 else 'heartvine',x0,y0-.72,z0,.804,.853,'e4dbb0',a=tau*(j+off)/n)
   band(base+rise-.073,base+rise+.162,rad*.069,rad*.037,'metal','c49452')
  if grand:
   petals(H*.86,r*1.294,2.63,12,.5,'c0d29c')
   band(H+1.,H+2.682,r*.513,r*.371,'rootfire','c5ece0')
   for j in range(9):
    a=j*tau/9
    with g.at(0,0,0,a):
     g.card('budwin',0,H+1.064,r*.509,1.166,1.96)
     strand(g,[(-.802,H+.96,r*.48,.106),(-.74,H+2.4,r*.485,.077),(0,H+3.551,r*.417,.045)],'metal','e1c86f')
   petals(H+2.717,r*.714,3.47,9,.5,'aac9c2',.28)
   cap=H+6.183
  else:
   rise=2.5+variant*.27
   petals(H-.178,r*1.228,rise,9 if variant%2 else 8,.5,'b2d59d' if variant%2 else 'c7dcb5',.296 if variant%2 else 0.)
   if variant%3!=1:petals(H+rise*.421,r*.721,rise*.744,7,0.,'c6d6a0',.12)
   cap=H+rise*(1.165 if variant%3!=1 else 1.)-.178
  teardrop(g,0,cap-.058,0,.245 if grand else .143,1.43 if grand else .76)
  for s in [-1,1]:
   strand(g,[(0,cap-.33,0,.096),(.293*s,cap+.235,0,.084),(.332*s,cap+.558,0,.053),(.146*s,cap+.855,0,.013)],'metal','d6af55')
  F=q+.162
  w=2.767 if grand else 1.98;h=3.497 if grand else 2.47
  g.card('leafdoor',0,.165,F,w,h,'c2c8a8' if ruin else 'ffffea')
  for s in [-1,1]:
   strand(g,[(s*w*.47,.08,F-.134,.153),(s*w*.466,h*.483,F-.163,.121),(s*w*.337,h*.848,F-.139,.094),(0,h*1.104,F-.147,.063)],'metal','bc9344',7,4)
  if door:
   g.box(0,.087,F+.296,w+.424,.174,.777,'silkwood','a79778',.74)
   g.doorstep(0,.174,F+.296,w+.424,.777)
   g.glow(0,1.764,F+.39,3.72,1.04)
   for s in [-1,1]:
    g.card('starlily' if s<0 else 'aroid',s*(w*.5+.58),.0,F-.167,1.139,1.087,a=s*.237)
  if grand:
   g.card('rosette',0,3.179,F+.093,1.034,1.034)
   for s in [-1,1]:
    x0=s*2.313
    g.card('leafflag',x0,1.063,F-.719,1.372,2.53)
    g.beam((x0-.77,3.62,F-.722),(x0+.77,3.62,F-.722),.09,.093,'metal','cea461')


def vine_span(g,name,x0,x1,y,z,w,sag=.387):
 """Braided living runners carry a tread of woven cane, with a trailing orchid hem."""
 L=x1-x0;n=ceil(L/.47)
 def line(t,dz=0.,h=0.):return (mix(x0,x1,t),y-4*t*(1.-t)*sag+h,z+dz)
 with g.group('Bridges_'+name,folder='Bridges',double=True):
  for i in range(n):
   a=i/n;b=(i+1)/n
   pts=[line(a,w*.5),line(b,w*.5),line(b,-w*.5),line(a,-w*.5)]
   g.face(pts,'woven','d7c597',[(x/2.56,d/2.56) for x,v,d in pts])
   for s in [-1,1]:
    dz=s*w*.49
    g.beam(line(a,dz,-.107),line(b,dz,-.107),.152,.295,'bark','93805b')
    if i%2==0:
     g.beam(line(a,dz),line(a,dz*.724,.0),.035,.073,'silkwood','bea070')
   if i%5==1:
    x,v,d=line((a+b)*.5,w*.506)
    h=g.r.uniform(.7,1.434)
    g.card('wisteria' if i%3 else 'heartvine',x,v-h-.07,d+.073,1.226,h+.086,'d0daa9',lean=.06)
  for s in [-1,1]:
   dz=s*(w*.5-.026)
   for j in range(3):
    strand(g,[(*line(i/36,dz+.076*sin(1.047*i+j*2.094),-.23+.074*cos(1.047*i+j*2.094)),.101) for i in range(37)],'bark' if j else 'rootfire','a0a471',6,1)
   for h in [.44,.97]:
    strand(g,[(*line(i/24,dz,h+.071*cos(i*pi/6.)),.043 if h<.6 else .064) for i in range(25)],'silkwood','cea65e',6,1)
   for i in range(7):
    x,v,d=line(i/6,dz)
    top=1.54 if i in (0,6) else .97
    g.pole((x,v-.272,d),(x,v+top,d),.084,.048,'bark','968a59')
    if i in (0,6):
     teardrop(g,x,v+top-.12,d,.135,.436)
     g.glow(x,v+top,d,2.34,.95,'66ffe7')
    if i<6:
     for k in [-1,1]:
      strand(g,[(*line((i+t)/6,dz,.54+k*(.413*cos(t*pi))),.032) for t in (0.,.26,.5,.74,1.)],'metal','b69055',5,1)
  g.floor(x0,z-w*.5+.15,x1,z+w*.5-.15,y,y,'x','sling',sag=sag)
def ribbon(g,x,z,X,Z,y,h=.84):
 L=hypot(X-x,Z-z);n=max(1,round(L/1.94))
 def loc(t,dy):return (mix(x,X,t),y+dy,mix(z,Z,t))
 for i in range(n+1):
  a,b,c=loc(i/n,.0)
  g.pole((a,b-.31,c),(a,b+h+.053,c),.076,.058,'bark','756b41',6)
  g.ball(a,b+h+.073,c,.104,'metal','dabe6b',6)
  if i<n:
   for s in [-1,1]:
    strand(g,[(*loc((i+u)/n,h*(.47+s*(.325*cos(u*pi)))),.031) for u in (0.,.33,.657,1.)],'metal','bfac65',5,1)
 g.beam(loc(0,h),loc(1,h),.107,.095,'silkwood','bca676')
 g.block((x+X)/2,(z+Z)/2,abs(X-x)+.067,abs(Z-z)+.067)

def gallery(g,tag,box,y,gaps=(),leg=True,nav=True):
 """Rectangular walking core on buttresses, corner lobes and a golden outer rail."""
 x,z,X,Z=box;r=g.r;mx=(x+X)/2;mz=(z+Z)/2
 if nav:
  g.floor(*box,y,kind='ground')
  g.info.setdefault('decks',[]).append([x,z,X,Z,y])
 with g.group('Pier_'+tag,folder='Branches',double=True):
  # Broad, staggered ivory floor boards with inlaid cane borders.
  n=ceil((Z-z)/.649)
  for i in range(n):
   low=mix(z,Z,i/n);high=mix(z,Z,(i+1)/n)
   j=0;a=x
   while a<X-.02:
    b=min(X,a+(3.12 if j==0 and i%2 else 5.36))
    if X-b<.533:b=X
    # Sample the dew lamps along each long board, retaining one stain and
    # a continuous grain per board, including at the internal vertices.
    stain=r.choice(['9d8264','9e8a71','ad9879','ac9071'])
    cuts=max(1,ceil((b-a)/.65))
    for k in range(cuts):
     left,right=mix(a,b,k/cuts),mix(a,b,(k+1)/cuts)
     q=[(left,y,high),(right,y,high),(right,y,low),(left,y,low)]
     g.face(q,'silkwood',stain,[(u/6.17+i*.291,v/5.04+i*.078) for u,_,v in q],ao=[.892,.892,1.,1.])
    j+=1;a=b
  g.box(mx,y-.426,mz,X-x,.812,Z-z,'rootfire','90af88',.6,False,True)
  for j,(side,a,b,c,d) in enumerate([('N',x,z,X,z),('S',x,Z,X,Z),('W',x,z,x,Z),('E',X,z,X,Z)]):
   horizontal=j<2;L=hypot(c-a,d-b);axis=a if horizontal else b
   breaks=sorted([(p-w*.5-.10,p+w*.5+.10) for k,p,w in gaps if k==side])
   for f,t in zip([axis]+[v for u,v in breaks],[u for u,v in breaks]+[axis+L]):
    if t-f<.21:continue
    aa,bb,cc,dd=(f,b,t,d) if horizontal else (a,f,c,t)
    if nav:ribbon(g,aa,bb,cc,dd,y,.721 if side=='S' else .877)
    for i in range(max(1,round((t-f)/1.513))):
     l=(i+.5)/max(1,round((t-f)/1.513))
     u=mix(aa,cc,l);v=mix(bb,dd,l);s=r.uniform(.93,2.04)
     g.card(r.choice(['wisteria','heartvine','heartvine']),u+(.099 if side=='E' else -.091),y-s+.066,v+(.115 if side=='S' else -.092),s*1.337,s,'c2dbad',a=0. if horizontal else pi/2,lean=.074,flip=i%2==0)
     if i%3==0 and nav:plant(g,u,y,v,r.uniform(.654,1.117),'green')
   for dy,sz,m,c1 in [(-.109,.186,'metal','cba964'),(-.392,.283,'bark','c9bc81'),(-.694,.085,'silkwood','d8a850')]:
    g.beam((a,y+dy,b),(c,y+dy,d),sz,sz,m,c1)
  if leg:
   for sx in [-1,1]:
    for sz in [-1,1]:
     a=mx+sx*(X-x)*.417;b=mz+sz*(Z-z)*.403
     strand(g,[(mx,-12.93,mz,2.71),(mx+sx*.894,-7.45,mz+sz*.916,1.974),(mix(mx,a,.461),y-3.97,mix(mz,b,.527),1.27),(a,y-.492,b,.642)],'rootfire','669a73',10,3,.171)
     g.pole((a,y-.97,b),(a,y-.78,b),.986,.98,'metal','d5a35a',10)
def petal_inlay(g,x,y,z,r):
 with g.at(x,y+.012,z),g.group('Pier_Lotus',folder='Branches'):
  for i in range(48):
   def pt(j,rad):return (rad*sin(tau*j/48),0,rad*cos(tau*j/48))
   for a,b,m,c in [(1.,.935,'metal','d4ad60'),(.935,.85,'rootfire','72b697'),(.85,.812,'metal','af8439'),(.812,0.,'woven','938660')]:
    ps=[pt(i,a*r),pt(i+1,a*r),pt(i+1,b*r),pt(i,b*r)]
    if b==0.:ps=ps[:3]
    g.face(ps[::-1],m,c,[(a/2.7,b/2.7) for a,_,b in ps[::-1]])
  for i in range(12):
   with g.at(0,.008,0,i*tau/12):
    for s in [-1,1]:
     g.face([(0,0,.106*r),(.114*r*s,0,.398*r),(0,0,.786*r)],'metal','cba15b' if s==1 else 'ecd385')
def budlight(g,name,x,y,z,h=2.21,block=True):
 with g.at(x,y,z),g.group('Dewlamp_'+name,folder='Lanterns',double=True):
  if block:g.block(0,0,.43,.46)
  g.cylinder(0,-.181,0,.266,.596,'rootfire','ae985d',.177,8)
  for s in [-1,1]:
   strand(g,[(s*.132,.107,0,.107),(-s*.087,.426*h,0,.064),(s*.144,.748*h,0,.049),(s*.298,.817*h,0,.038),(.0,h,0,.029)],'metal','dbb25f',6,3)
  g.card('lotus',0,h*.621,.074,.75,.802)
  teardrop(g,0,h-.022,0,.104,.374)
  g.glow(0,.81*h,0,2.864,1.25,'9ff5c6')
  plant(g,.115,.0,.072,.772,'green')
def helix(g,x,y,z,r,h,turns=1.14,low=-6.1):
 with g.at(x,y,z),g.group('Spiral_Nursery',folder='Homes',double=True):
  n=ceil(61*turns)
  def p(t,R,dy):
   a=t*tau*turns-.55
   return (sin(a)*R,low+dy+h*t,cos(a)*R)
  for i in range(n):
   a=i/n;b=(i+1)/n
   g.face([p(a,r,0),p(b,r,0),p(b,r-.96,0),p(a,r-.96,0)],'silkwood','ac926a')
   g.beam(p(a,r,-.11),p(b,r,-.11),.132,.226,'bark','716044')
   if i%4==0:g.pole(p(a,r,-.28),p(a,r,.773),.057,.046,'metal','c39552',6)
   if i%7==1 or i==0:
    g.pole(p(a,.46*r,-1.576),p(a,r-.23,-.189),.178,.079,'bark','7b7453',7)
    g.beam(p(a,.423*r,-.19),p(a,r+.111,-.19),.173,.19,'bark','877252')
   if i==0:
    g.pole(p(a,r-.06,.0),p(a,r-.06,1.33),.091,.059,'metal','bd954e',7)
    teardrop(g,*p(a,r-.06,1.327),.123,.4)
   g.beam(p(a,r,.73),p(b,r,.73),.073,.072,'metal','d9bb77')
   if i%9==0:
    u,w,v=p(a,r+.08,.106)
    g.card('heartvine',u,w-1.554,v,1.42,1.6)



def waterheart(g,name,x,y,z,r=1.,rooted=True):
 """A carved bowl with six upward-curled translucent sepals and a suspended seed."""
 with g.at(x,y,z),g.group('Cistern_'+name,folder='Shrines',double=True):
  if rooted:g.block(0,0,1.97*r,1.841*r)
  for h,w,d,W,m,c in [(0,1.21,.163,1.18,'bark','838372'),(.163,1.189,.106,.882,'metal','e2b75d'),(.268,.775,.396,.455,'rootfire','91b287'),(.653,.488,.35,1.078,'silkwood','c8b683'),(1.0,1.124,.137,1.103,'metal','d5ba7d'),(1.138,1.02,.033,1.013,'aether','c0f9ee')]:
   g.cylinder(0,h*r,0,r*w,d*r,m,c,W*r,16)
  for j in range(8):
   with g.at(0,0,0,j*tau/8.):
    h=1.46 if j%2 else 1.319
    nodes=[(0.,.67,.506),(-.236,1.017,.875),(-.246,1.302,1.09),(.0,h+.133,1.289),(.246,1.302,1.09),(.236,1.017,.875)]
    for m in range(6):
     a,b=nodes[m],nodes[(m+1)%6]
     g.face([mul(a,r),mul(b,r),mul((0,1.213,1.15),r)],'leafroof','b7ddaa')
     g.beam(mul(a,r),mul(b,r),.039*r,.039*r,'metal','e1c76b')
  with g.group('Dew_Drop',pivot=(0,1.68*r,0),role='dewdrop',folder='Shrines',double=True):
   teardrop(g,0,1.31*r,0,.274*r,1.29*r)
  if rooted:
   for k in range(2):
    with g.group('Dew_Echo',pivot=(0,1.183*r,0),role='dewecho',delay=k*.436,folder='Shrines',double=True,noshadow=True):
     for j in range(36):
      def tip(i,d):return (r*d*sin(tau*i/36),r*1.183,r*d*cos(tau*i/36))
      g.face([tip(j,.87),tip(j+1,.87),tip(j+1,.943),tip(j,.943)],'aether','b8f7d7')
  for i in range(3):
   with g.at(0,0,0,i*tau/3.):
    strand(g,[(.0,.828*r,.678*r,.056*r),(.0,1.47*r,.558*r,.047*r),(.0,2.137*r,.394*r,.043*r),(.0,2.993*r,.017*r,.021*r)],'metal','d2af54')
  g.glow(0,1.57*r,0,3.17,1.34,'79eecc')
def bloom(g,x,y,z,scale=1.,hue='e39aaa',block=False):
 with g.at(x,y,z),g.group('Magnolia',folder='Flora',double=True):
  if block:g.block(0.,0.,scale*1.26,scale*1.136)
  g.cylinder(0,-.082,0,scale*.44,scale*.256,'rootfire','a2b18b',.29*scale,10)
  for i in range(2):
   n=9 if i==0 else 7
   for j in range(n):
    with g.at(0,0,0,tau*(j+.416*i)/n):
     def p(t,w):
      W=.286*(sin(pi*t)**.6+.023)*w
      return mul((W,.091+.43*t-.122*sin(pi*t)+.061*w*w+.37*t*i,.052+.869*t-.192*t*i+.063*sin(pi*t)),scale)
     for k in range(5):
      t=k/5;u=(k+1)/5
      for l in [-1,0]:
       g.face([p(t,l),p(t,l+1),p(u,l+1),p(u,l)],'silkwood',[tint(hue,.72+t*.32),tint(hue,.72+t*.32),tint(hue,.81+u*.3),tint(hue,.81+u*.3)])
  for j in range(6):
   a=j*tau/6
   xx=sin(a)*scale*.192;zz=cos(a)*scale*.192
   g.pole((0,0,0),(xx,scale*.594,zz),.021*scale,.029*scale,'metal','d5b355',5)
   g.ball(xx,scale*.637,zz,.06*scale,'aether','deb979',6)
  for s in [-1,1]:
   shrub(g,s*scale*.672,.0,-.36*scale,1.443*scale,'aroid')
def veil(g,name,x,y,z,w,h):
 """Side awnings are loose leaves stretched between three living spars."""
 with g.at(x,y,z),g.group('Stall_'+name,folder='Guilds',double=True):
  def pos(t,u):
   return ((t-.5)*w*(1.-.22*u),h+.341*sin(pi*t)+.722*u-.253*(1.-u)*sin(pi*t*4)**2,1.322-u*2.541)
  for i in range(14):
   a=i/14.;b=(i+1)/14.
   for j in range(4):
    c=j/4.;d=c+.25
    g.face([pos(a,c),pos(b,c),pos(b,d),pos(a,d)],'leafroof','c1e0c5' if i%4<2 else '789c9c',[(a,c),(b,c),(b,d),(a,d)])
   g.beam(pos(a,0),pos(b,0),.067,.071,'metal','dba759')
  for s in [-1,1]:
   end=pos((s+1)/2.,0.)
   strand(g,[(.36*w*s,0,-.48,.13),(.42*w*s,1.4,-.439,.083),(*pos((s+1)/2.,1.),.067)],'bark','8f805a')
   g.beam((.42*w*s,1.4,-.439),end,.081,.082,'silkwood','bdb472')
   g.beam(pos((s+1)/2.,1.),end,.081,.082,'silkwood','bdb472')
   g.card('leafflag',s*(w*.5-.36),h-1.111,1.431,.626,1.23)
  g.box(0,.429,0,w-.52,.843,1.007,'woven','b1996a')
  g.box(0,.876,0,w-.31,.101,1.249,'silkwood','c69663')
  g.block(0,0,w-.384,1.189)
  for j in range(7):
   x0=(j-3)*(w-.878)/7
   g.cylinder(x0,.931,0,.221,.188,'bark','947355',.249,8)
   shrub(g,x0,1.06,0,.641,g.r.choice(['starlily','mushroom','fiddle','lupine']))

