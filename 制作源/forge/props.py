"""Shop fittings, festival decorations, navigation landmarks and small interactive objects."""
from masonry import *
from land import shrub,ivy,rock,tree,grass
def fence(g,x0,z0,x1,z1,y,h=.84,mode='timber',block=True):
 L=hypot(x1-x0,z1-z0);cnt=max(1,round(L/1.75))
 with g.at((x1+x0)*.5,y,(z0+z1)*.5,-atan2(z1-z0,x1-x0)):
  if block:g.block(0,0,L+.22,.22)
  for j in range(cnt+1):
   x=mix(-L*.5,L*.5,j/cnt)
   if mode=='stone':
    g.box(x,h*.44,0,.28,h*.98,.28,'wall','c6c1b4')
    g.box(x,h*.968,0,.385,.151,.386,'basalt','d9ceb4')
    g.ball(x,h+ .142,0,.106,'metal','aa9568')
   elif mode=='rope':
    g.cylinder(x,-.04,0,.111,h+.148,'oak','aa8569',r2=.094,sides=8)
    for dy in [0,.055,.11]:g.cylinder(x,h-.15+dy,0,.117,.043,'canvas','a8936d',sides=8)
   else:
    g.box(x,h*.47,0,.169,h+.16,.172,'oak','9d795a')
    g.box(x,h+.085,0,.217,.068,.21,'metal','887564')
   if j<cnt:
    b=x+L/cnt
    if mode=='rope':
     for k in range(5):
      def f(t):return (mix(x,b,t),h-.083-.19*sin(pi*t),0.)
      g.beam(f(k/5),f((k+1)/5),.051,.051,'canvas','ae925f')
    elif mode=='stone':
     g.beam((x,h*.82,0),(b,h*.82,0),.117,.11,'metal','736c5d')
     g.beam((x,.184,0),(b,.184,0),.076,.084,'metal','625f57')
     for k in range(1,6):
      ax=mix(x,b,k/6)
      g.box(ax,h*.534,0,.044,h*.674,.041,'metal','544e4c')
      g.ball(ax,h*.86,0,.052,'metal','b09253',5,1.31)
    else:
     for off in [.235,h*.82]:g.box((x+b)/2,off,-.028,b-x,.113,.084,'oak','b39578')
     if j%2==1:g.beam((x,.263,.05),(b,h*.81,.05),.09,.066,'oak','927056')
def lamp(g,x,y,z,sign=1,stone=True,block=True):
 if block:g.block(x,z,.4,.4)
 g.box(x,y+.201,z,.427,.411,.427,'basalt' if stone else 'oak','928375')
 g.box(x,y+.424,z,.485,.106,.485,'wall','b7ab97')
 g.box(x,y+1.574,z,.143,2.35,.143,'oak','907660')
 for yy in [.54,.78,2.45,2.73]:g.box(x,y+yy,z,.194,.078,.194,'metal','b39351')
 g.box(x+sign*.26,y+2.61,z,.83,.113,.137,'oak','b28762')
 g.beam((x,y+2.21,z),(x+sign*.392,y+2.61,z),.079,.068,'metal','877350')
 g.ball(x,y+2.804,z,.102,'metal','bd945c',6,1.57)
 g.card('lamp',x+sign*.524,y+1.831,z+.018,.414,.771,base=.98)
 g.glow(x+sign*.525,y+2.104,z+.208,3.71,1.61)
def pennants(g,a,b,dip=.48,flags=13):
 def node(t):return (mix(a[0],b[0],t),mix(a[1],b[1],t)-dip*4*t*(1-t),mix(a[2],b[2],t))
 colors=['b34d36','458387','d59b44','f2dfb6','8e3a38','3e686b','d58740']
 for j in range(flags):
  at=node(j/flags);en=node((j+1)/flags)
  g.beam(at,en,.027,.022,'oak','86745e')
  p=node((j+.5)/flags);v=add(p,(.032,-g.r.uniform(.31,.48),.035))
  g.face([node((j+.12)/flags),v,node((j+.88)/flags)],'canvas',colors[j%7],[(0,0),(.5,1.),(1.,0)])
def barrel(g,x,y,z,size=1.,block=False,open_top=False):
 if block:g.block(x,z,size*.68,size*.66)
 with g.at(x,y,z,g.r.random()*.26):
  for j,(p,q,r,s) in enumerate([(0,.22,.322,.364),(.22,.65,.364,.369),(.65,.91,.369,.32)]):
   g.pole((0,p*size,0),(0,q*size,0),r*size,s*size,'oak','cfa478',12,not open_top and j==2)
  for k in [0,.178,.667,.846]:
   g.cylinder(0,k*size,0,(.345 if k<.1 or k>.8 else .387)*size,.059*size,'metal','5d5a56',sides=12)
  if open_top:g.cylinder(0,.792*size,0,.343*size,.026*size,'plain','29201b',sides=12)
  else:g.cylinder(0,.908*size,0,.273*size,.02*size,'oak','d5aa7a',sides=12)
def box_goods(g,x,y,z,w=.79,d=.7,h=.7,a=0.,block=False,fruit=''):
 with g.at(x,y,z,a):
  if block:g.block(0,0,w,d)
  g.box(0,h*.5,0,w,h,d,'oak','976c4c')
  for sy in [-1,1]:
   zz=d*.5*sy
   for sx in [-1,1]:g.box(sx*(w*.5-.036),h*.52,zz,.08,h*1.1,.092,'oak','cb9e69')
   for yy in [.063,h-.034]:g.box(0,yy,zz,w,.092,.09,'oak','dbb077')
   if not fruit:g.beam((-w*.425,h*.15,zz+sy*.018),(w*.435,h*.89,zz+sy*.018),.102,.07,'oak','d1a874')
  if fruit:
   g.box(0,h+.018,0,w-.083,.06,d-.046,'plain','62503a')
   c={'apple':['d7422e','a82e27','eb7960'],'lime':['91a640','b8bc47','718738'],'pear':['eeae37','d78b2a','ecc769'],'plum':['64526e','985480','463450']}[fruit]
   for j in range(3):
    for i in range(4):
     xx=(i-1.5)*w*.217;zz=(j-1)*d*.24
     g.ball(xx,h+.099+g.r.random()*.044,zz,.092,g.r.choice(['plain','canvas']),g.r.choice(c),6,1.04)
def shop(g,name,x,y,z,a=0.,red=True):
 with g.at(x,y,z,a),g.group('Market_'+name,folder='Market',double=True):
  g.block(0,0,3.32,1.75)
  for sx in [-1,1]:
   for dz in [-1,1]:
    h=2.56 if dz<0 else 2.06
    g.box(sx*1.477,h*.5,dz*.77,.11,h+.26,.126,'oak','b6875d')
    g.box(sx*1.477,h+.04,dz*.77,.164,.172,.163,'metal','b49363')
  eave(g,0,2.65,-.91,3.55,1.97,red,.57)
  g.box(0,.432,.434,3.17,.865,.79,'oak','b68a60')
  g.box(0,.86,.438,3.34,.11,.91,'oak','cd9a72')
  for v in [-1.46,-.7,.0,.7,1.46]:g.box(v,.44,.836,.082,.837,.093,'oak','ce9f73')
  for i,f in enumerate(['apple','pear','lime','plum'] if red else ['lime','plum','apple','pear']):box_goods(g,(i-1.5)*.756,.903,.451,.724,.678,.203,.025,fruit=f)
  for x0 in [-1.04,1.04]:
   g.card('lamp',x0,1.5,.96,.25,.48)
   g.glow(x0,1.7,1.23,1.89,.53)
  box_goods(g,1.01,0,-.436,.72,.63,.65,-.04,False)
def bench(g,x,y,z,a=0.,block=True):
 with g.at(x,y,z,a):
  if block:g.block(0,0,1.95,.71)
  for side in [-1,1]:
   for zz in [-.218,.218]:g.box(side*.781,.22,zz,.106,.48,.137,'oak','745644')
   g.beam((side*.78,.25,-.223),(side*.78,1.022,-.315),.097,.097,'oak','8f7056')
  for j in [-1,0,1]:g.box(0,.498,j*.188,2.,.095,.17,'oak',['a97e5b','bc946b','cb995f'][j+1])
  for yy in [.73,.947]:g.box(0,yy,-.296,2.,.163,.087,'oak','ae855d')
def chest(g,key,x,y,z,a=-.21):
 with g.at(x,y,z,a):
  with g.group('Treasures_'+key,role='chest',tag=key,folder='Treasures'):
   g.block(0,0,1.04,.74)
   g.box(0,.283,0,1.06,.56,.731,'oak','cf8660')
   for yy in [.045,.523]:g.box(0,yy,0,1.105,.078,.763,'metal','d39a43')
   for side in [-1,1]:
    for zz in [-.376,.376]:g.box(.405*side,.292,zz,.106,.489,.057,'metal','b69052')
   g.box(0,.474,.416,.258,.187,.053,'metal','f5be52')
   g.box(0,.483,.449,.067,.091,.023,'metal','40312b')
   g.cylinder(0,.539,0,.3,.042,'plain','533b2c',sides=8)
  with g.group('Treasures_'+key+'_lid',(0,.548,-.361),role='lid',tag=key,folder='Treasures'):
   g.box(0,.621,0,1.065,.15,.741,'oak','df9b60')
   g.box(0,.727,0,1.045,.123,.60,'oak','dc9664')
   for side in [-1,1]:
    g.box(.403*side,.705,0,.11,.185,.612,'metal','dcad53')
    g.box(.403*side,.637,0,.11,.157,.766,'metal','dcad53')
   g.box(0,.597,0,1.10,.066,.78,'metal','e5b85c')
  g.info['events'].append([key,'chest',*g.pos((0,0,0))])
def signpost(g,x,y,z,a=0.,block=True):
 with g.at(x,y,z,a):
  if block:g.block(0,0,.38,.35)
  g.box(0,.88,0,.142,1.827,.16,'oak','a67c58')
  g.ball(0,1.846,0,.107,'metal','c09c60',6)
  for s in [-1,1]:
   yy=1.234+s*.232
   g.box(s*.115,yy,.115,1.29,.338,.115,'oak','d4aa77')
   g.box(s*.092,yy,.179,.785,.058,.023,'canvas','f5e0a6')
   for d in [-1,1]:
    g.beam((s*.516,yy,.19),(s*.318,yy+d*.108,.19),.055,.021,'canvas','f3dfac')
   g.cylinder(s*.693,yy-.183,.115,.041,.057,'metal','9b7f45',sides=6)
def well(g,x,y,z):
 with g.at(x,y,z),g.group('Market_Well',folder='Market'):
  g.block(0,0,2.,1.8)
  for k in range(14):
   a=k*tau/14;b=(k+1)*tau/14
   for h,r,w,col in [(.332,.864,.696,'c1baa9'),(.746,.89,.185,'e3d3bb')]:
    g.beam((r*cos(a),h,r*sin(a)),(r*cos(b),h,r*sin(b)),w,.319,'wall',col,front=Y if w<.20 else (cos(a),0,sin(a)))
  g.cylinder(0,.326,0,.81,.241,'plain','304d55',sides=14)
  for side in [-1,1]:g.box(side*.899,1.295,0,.152,2.61,.196,'oak','a78567')
  g.pole((-.96,1.67,0),(1.22,1.67,0),.118,mat='oak',col='c0966e')
  g.pole((.24,.48,0),(.24,1.66,0),.025,mat='canvas',col='938158')
  cheek(g,0,0,0,2.32,1.41,2.48,.695,'lime','tile','e1cbab','bc9c7e','bc947a',scale=.63)
  barrel(g,1.27,0,.486,.64,True,True)
