"""The west weavers and the east seed-keepers do not build houses of the same kind.
One is an open workshop held up by a double wishbone of living sapwood. The other
holds its harvest in woven hulls, out of reach of the roots in the abandoned city.
"""
from bower import *

def hem(g,p,color='cb9a51',r=.056):
 strand(g,[(*q,r) for q in p],'metal',color,6,1)

def cloth(g,at,hor,vert,fabric,color,u=1.,v=1.,up=False):
 for i in range(hor):
  a=i/hor;b=(i+1)/hor
  for j in range(vert):
   c=j/vert;d=(j+1)/vert
   ps=[at(a,c),at(b,c),at(b,d),at(a,d)]
   uv=[(a*u,c*v),(b*u,c*v),(b*u,d*v),(a*u,d*v)]
   if up:ps.reverse();uv.reverse()
   g.face(ps,fabric,color,uv,ao=[.96,.96,.89,.89])

def arc(g,x,y,z,R,width,start,end,mat,col,n=28):
 # A band and its folded rim around a tall opening in the front of the loom.
 def p(i,o,D):return (x+sin(mix(start,end,i))*o,y+cos(mix(start,end,i))*o,z+D)
 for j in range(n):
  a=j/n;b=(j+1)/n
  g.face([p(a,R-width,0.),p(b,R-width,0.),p(b,R,0.),p(a,R,0.)],mat,col)
  g.face([p(a,R,-.131),p(a,R,0.),p(b,R,0.),p(b,R,-.131)],mat,tint(col,.77))
  g.face([p(a,R-width,-.131),p(b,R-width,-.131),p(b,R-width,0.),p(a,R-width,0.)],mat,tint(col,.63))

def spinning_frame(g,x,z):
 # A warp beam, heddles and cloth beam, staggered so they read from above.
 with g.at(x,.228,z),g.group('Moon_Heddles',folder='Guilds',double=True):
  for s in [-1,1]:
   g.beam((s*1.146,.05,.04),(s*1.146,2.375,-.533),.165,.16,'bark','ae8c5e')
   g.beam((s*1.146,.174,-1.104),(s*1.146,1.488,-.308),.095,.135,'silkwood','aa8158')
   g.beam((s*1.146,.0,.04),(s*1.146,.0,-1.096),.174,.308,'bark','9c7857')
   g.ball(s*1.146,2.396,-.543,.149,'metal','dba151',8)
  for y,d in [(2.186,-.47),(1.217,-.162),(.732,-.006)]:
   g.pole((-1.327,y,d),(1.327,y,d),.099,.099,'metal','be965a')
   for s in [-1,1]:
    g.ball(s*1.349,y,d,.143,'silkwood','ddaa64',8)
  for i in range(21):
   u=(i-10)*.093
   g.beam((u,2.189,-.479),(u,.793,-.028),.023 if i%5 else .041,.026,'canvas',['fff2bf','e3b26a','84dcd1','c9b5df','c1eee4'][i%5])
  def hanging(t,u):
   return ((t-.5)*1.947,.962-.931*u+.066*u*sin(t*6*pi),-.018+.29*sin(.725*pi*u)+.048*u*sin(4*pi*t))
  cloth(g,hanging,18,6,'brocade','f7f4eb')
  for y in (.73,.79):
   hem(g,[hanging(i/18.,y) for i in range(19)],'eed587',.017)
  with g.group('Moon_Silver_Shuttle',pivot=(0,1.354,-.087),role='shuttle',folder='Guilds',double=True):
   for s in [-1,1]:
    g.pole((.0,1.354,-.087),(s*.396,1.354,-.087),.092,.015,'metal','efc577',7)
   g.pole((-.112,1.354,-.087),(.119,1.354,-.087),.1,.1,'aether','baf3ce',8)

def moonloom(g,x,y,z):
 g.info.setdefault('silhouette',[]).append(['loom',x,z,3.72])
 with g.at(x,y,z),g.group('Moon_Selvage',folder='Guilds',double=True):
  g.block(0,.0,6.802,4.882)
  g.box(0,.067,.0,6.88,.276,4.939,'bark','c2aa87')
  g.box(0,.201,.0,6.94,.084,4.967,'woven','b89c6d')
  g.box(0,1.961,-2.168,6.14,3.635,.279,'silkwood','b7bf9e')
  for s in [-1,1]:
   # Canted, partially open side windows between buttress pairs.
   g.box(s*3.118,.73,-.026,.252,1.03,4.386,'woven','bb9763')
   g.box(s*3.104,1.26,.0,.326,.117,4.556,'metal','d1b06f')
   for v in [-1.86,-.114,1.756]:
    strand(g,[(s*3.216,.169,v,.21),(s*3.487,1.629,v,.116),(s*3.098,3.181,v,.144),(s*3.68,4.45,v-.035,.063)],'bark','ac8c55',8,4)
    g.card('budwin',s*3.126,1.198,v-.14,1.346,2.16,a=s*1.571)
   for j in range(3):
    g.card('budwin',s*(.58+j*.934),.882,-1.964,.82,2.388)
  # An open weave hall and a narrower, partitioned dyer's room are side by side.
  g.box(1.863,1.986,1.902,2.669,3.529,.371,'silkwood','c4c5af')
  for j in [-3.047,.484,3.087]:
   strand(g,[(j,.178,2.063,.221),(j+.096,1.33,2.07,.141),(j-.01,2.788,2.046,.121),(j-.108,3.407,2.054,.238)],'rootfire','d6c886',8,3)
  g.card('leafdoor',1.801,.182,2.163,1.916,2.668)
  for s in [-1,1]:
   strand(g,[(1.801+.896*s,.156,2.197,.096),(1.801+.966*s,1.791,2.185,.079),(1.801+.671*s,2.45,2.18,.06),(1.801,2.983,2.206,.04)],'metal','f0c984',6,3)
  g.box(1.802,.097,2.644,2.336,.194,.849,'silkwood','ad9d7a')
  g.doorstep(1.802,.194,2.644,2.336,.849)
  g.glow(1.79,1.957,2.52,3.4,.984)
  g.glow(-1.471,1.771,1.68,3.712,1.025)
  spinning_frame(g,-1.297,2.262)
  # Two outward swept wings surround a central bowed ridge. The seams are sewn to
  # the same vertices as the bowed lintel and hair-thin gold piping.
  def sheet(t,u):
   a=2*t-1;d=2*u-1
   return (a*(3.542+.536*d*d),3.46+1.577*(1.-abs(a))**2+.773*abs(a)**5+.526*d*d-.119*sin(t*6.*pi)**2-.337*u,2.956*d)
  cloth(g,sheet,36,12,'moonsilk','d3dfde',2.,1.,True)
  def lining(t,u):
   return add(sheet(t,.853+u*.147),(0.,.043,.008))
  cloth(g,lining,36,4,'brocade','eff8ec',3.,.63,True)
  for u in (.0,.853,1.):
   hem(g,[add(sheet(i/36.,u),(0,.03,0.)) for i in range(37)],'d8af58',.06 if u!=.853 else .036)
  for u in [.028,.521,.978]:
   strand(g,[(*add(sheet(i/36.,u),(0,-.207,0.)),.134) for i in range(37)],'bark','9f7958',7,1)
  for t in [0.,.167,.333,.5,.667,.833,1.]:
   hem(g,[add(sheet(t,i/12.),(0.,.037,0.)) for i in range(13)],'e4c16d',.061)
  for s in [-1,1]:
   for u in [0.,1.]:
    end=sheet((s+1)/2.,u)
    strand(g,[(3.156*s,.097,1.967*(u*2-1),.211),(3.683*s,1.858,2.377*(u*2-1),.162),(3.592*s,3.246,2.44*(u*2-1),.116),(*end,.104),(4.213*s,end[1]+.451,end[2]+.049,.024)],'metal','c5a952',7,3)
    teardrop(g,end[0],end[1]+.026,end[2],.116,.48)
    if u==1.:
     g.card('wisteria',end[0],end[1]-1.427,3.012,1.027,1.501)
     g.pole((end[0]-.287*s,end[1]-.062,3.031),(end[0]-.287*s,end[1]-.736,3.031),.02,.019,'metal','cd9e5a')
     teardrop(g,end[0]-.287*s,end[1]-1.011,3.031,.114,.326)
  # Moon emblem secured at both ends of the kingpost.
  g.beam((.0,3.016,2.452),(.0,4.645,2.452),.188,.151,'bark','b89768')
  arc(g,0.,3.764,2.527,.784,.158,.821,5.46,'metal','ebbd70',23)
  teardrop(g,0.,3.427,2.644,.162,.576)
  g.card('lotus',-2.956,1.352,2.557,.728,.977)
  for side in [-1,1]:
   g.card('aroid',side*3.18,.04,2.456,1.361,1.083,a=side*.34)


def seed_cradle(g,scale=1.):
 # A hanging spindle, closed against rain with a pleated flower calyx.
 def p(t,r,y):
  return mul((sin(t)*r,y,cos(t)*r),scale)
 n=18
 shape=[(-2.029,.047),(-1.671,.506),(-1.285,.768),(-.756,.826),(-.513,.757),(-.31,.548)]
 for j in range(n):
  a=j*tau/n;t=(j+1)*tau/n
  for i,((y,r),(v,w)) in enumerate(zip(shape,shape[1:])):
   g.face([p(a,r,y),p(t,r,y),p(t,w,v),p(a,w,v)],'basket','dbb87f',[(j*2/n,-y*.62),((j+1)*2/n,-y*.62),((j+1)*2/n,-v*.62),(j*2/n,-v*.62)])
  if j%3==0:
   strand(g,[(*p(a,r+.017,y),.041*scale) for y,r in shape],'metal','dbb76c',6,2)
 for i in range(6):
  a=i*pi/3.
  def at(u,v):
   spoke=a+(u-.5)*1.27
   rad=.086+.957*(v**.74)-.176*v*(abs(u-.5)*2.)**2
   h=-.064-.696*v+.23*(2.*u-1)**2*v
   return p(spoke,rad,h)
  cloth(g,at,6,6,'orchid','e8ddfb')
  hem(g,[at(u/6.,1.) for u in range(7)],'eec582',.039*scale)
 for Y,R in [(-1.52,.635),(-1.25,.806),(-.907,.838)]:
  hem(g,[p(j*tau/n,R,Y) for j in range(n+1)],'ae8e45',.051*scale)
 g.cylinder(0,-.19*scale,0,.118*scale,.319*scale,'metal','ceac66',.051*scale)
 teardrop(g,0,-2.31*scale,0,.101*scale,.378*scale,'aether','b9ecc4')

def seedkeepers(g,x,y,z):
 # The living bracket supports two rainproof upper storage bins, leaving room
 # below for a walk-up seed counter and a door to the keeper's private loft.
 g.info.setdefault('silhouette',[]).append(['cradles',x,z,2.41])
 with g.at(x,y,z),g.group('Keeper_Living_Antlers',folder='Guilds',double=True):
  g.block(0,0,4.046,3.691)
  g.box(0,.167,0,4.213,.36,3.779,'rootfire','a7bf92')
  g.box(0,.355,0,4.277,.107,3.819,'metal','cea45d')
  g.box(0,1.476,-1.389,3.809,2.424,.562,'silkwood','baa881')
  g.box(-.716,1.428,.098,2.099,2.606,3.326,'bark','ac8963')
  g.card('leafdoor',-.674,.183,1.821,1.864,2.282)
  g.box(-.692,.096,2.027,2.093,.192,.791,'silkwood','c8ac81')
  g.doorstep(-.692,.192,2.027,2.093,.791)
  g.card('budwin',1.038,.732,-1.082,1.366,1.723)
  g.glow(-.721,1.767,2.111,3.33,.94)
  for s in [-1,1]:
   for v in [-1.518,1.521]:
    strand(g,[(s*1.717,-.226,v,.264),(s*1.896,1.368,v-.103,.172),(s*1.766,2.224,v-.186,.19),(s*1.287,2.46,v-.416,.088)],'rootfire','cfad7e',9,3,.072)
    strand(g,[(s*1.827,1.71,v,.121),(s*2.197,2.312,v,.091),(s*2.707,2.476,v+.363,.026)],'metal','d3b067')
  # Seed and shoot samples set onto a low trading sill.
  g.box(1.14,.561,1.151,1.591,.987,1.236,'basket','ae8961')
  g.box(1.14,1.039,1.121,1.863,.113,1.471,'silkwood','c59760')
  for i in range(3):
   u=.597+i*.516
   g.cylinder(u,1.052,1.362,.166,.229,'basket','af7846',.216,8)
   shrub(g,u,1.264,1.302,.53,['starlily','fiddle','mushroom'][i])
  # Lower projecting eave slopes forward like a giant folded bract.
  def hood(t,u):
   a=2*t-1.
   return (a*(2.134+.484*u),2.857+.311*(1.-a*a)+.193*cos(a*pi*1.97)*u-.371*u,2.41*u-1.921*(1.-u)+.114*cos(a*pi*2.))
  cloth(g,hood,20,9,'leafroof','9dbf98',1.6,1.,True)
  hem(g,[hood(i/20.,1.) for i in range(21)],'eac571',.077)
  for t in [0.,.25,.5,.75,1.]:
   hem(g,[hood(t,i/9.) for i in range(10)],'dbbc76',.039)
  strand(g,[(0,.087,-.77,.74),(.093,2.283,-.49,.54),(-.157,3.017,-.63,.391),(-.285,4.857,-.523,.22),(.061,5.516,-.135,.141),(.26,5.846,-.041,.011)],'rootfire','c4ac8e',10,4,.088)
  for s in (-1,1):
   end=(s*1.391,5.638+(.353 if s==-1 else 0.),.407)
   strand(g,[(.086,2.94,-.467,.282),(.546*s,4.164,-.676,.193),(s*1.027,5.344,-.378,.154),(*end,.116),(s*1.83,end[1]+.12,.369,.071),(s*2.177,end[1]+.826,.334,.023)],'bark','a68b53',9,3)
   strand(g,[(.185*s,3.473,-.535,.116),(s*.446,5.018,-.607,.079),(*end,.057),(s*1.687,end[1]+.408,.336,.036)],'metal','d0b566')
   g.pole(end,(end[0],end[1]-.306,end[2]),.067,.044,'metal','dda465')
   with g.at(end[0],end[1]-.282,end[2]):
    seed_cradle(g,1.165 if s<0 else .932)
   g.card('wisteria',2.124*s,1.234,2.386,.762,1.164)
   g.glow(1.391*s,3.38,.624,2.19,.91,'bdf6df')
  teardrop(g,.26,5.571,-.071,.15,.692)
  g.card('aroid',-1.943,.0,1.883,1.206,1.374)

