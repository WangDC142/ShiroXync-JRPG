"""Valewheat. Lime adobe under generous reed thatch, high red threshing barns, stilt granaries."""
from province import *

def fieldcrop(g,name,box,y,density=.69,clear=.27,keep=(),limit=None,wind=0,far=False):
 """Fine borders and broad bowed rows. Two thirds of each clump belong to the next row."""
 x,z,u,v=box;r=g.r
 with g.group('Grain_'+name,folder='Fields',double=True,noshadow=far):
  rows=max(1,ceil((v-z)/density))
  cols=max(1,ceil((u-x)/(.802*density)))
  for i in range(rows):
   z0=mix(z,v,(i+.5)/rows)
   for k in range(cols):
    xx=mix(x,u,(k+.3+(i%2)*.316)/cols)+r.uniform(-.169,.169)
    zz=z0+.102*sin(xx*1.46)+.167*sin(xx*.397+wind)+r.uniform(-.094,.094)
    if limit and not limit(xx,zz):continue
    dist=99 if far else g.closest(xx,zz)
    if dist<clear:continue
    if any((xx-a)**2+(zz-b)**2<radius**2 for a,b,radius in keep):continue
    if not far and any(abs(xx-a)<w+.363 and abs(zz-b)<h+.307 for a,b,w,h,t in g.info['blocks']):continue
    s=.85+.136*sin(xx*.408+zz*.36+wind)+.071*cos(zz*1.39+xx*.951)
    h=s*r.uniform(1.02,1.461)*(1. if far else .74+.26*ramp(.01,.87,dist))
    h*=1.136 if far else 1.
    color=r.choice(['ffe7a0','f7d185','f5de8c','ffe9ab','f9cb77'])
    if i%6==0 and not far:color='efd385'
    mat='oats' if r.random()<.36 else 'rye'
    floor_y=y(xx,zz) if callable(y) else y
    g.card(mat,xx,floor_y-.081,zz,r.uniform(1.06,1.511)*(1.64 if far else 1.),h,color,a=r.uniform(-.534,.518),lean=.056+h*.12,flip=r.random()>.47,base=.63)
    if not far and r.random()<.023:g.card('poppy',xx-.203,floor_y+.142,zz+.249,.89,.783,'ffd4ad')
 g.info.setdefault('crops',[]).append([*box,far])
def strawroll(g,x,y,z,r=.834,a=.0,pyramid=False):
 with g.at(x,y,z,a):
  g.block(0,0,2*r,1.66*r)
  g.pole((0,r,-.751*r),(0,r,.75*r),r,r,'thatch','e8bb68',14)
  for zz in [-.429,.429]:
   g.pole((0,r,zz*r),(0,r,(zz+.093)*r),1.01*r,1.01*r,'canvas','927346',14,False)
  for j in range(3):
   rr=r*(.899-j*.246)
   for k in range(14):
    def point(t):return (rr*cos(t),r+rr*sin(t),r*.754)
    g.beam(point(k*tau/14),point((k+1)*tau/14),.049,.039,'straw','b58c49')
def stack(g,x,y,z,r=.91):
 g.block(x,z,1.711*r,1.711*r)
 g.cylinder(x,y-.063,z,1.113*r,1.062*r,'thatch','d5ad62',.903*r,12)
 g.cylinder(x,y+.99*r,z,.998*r,1.524*r,'thatch','ebcb7c',.167*r,12)
 g.cylinder(x,y+.91*r,z,1.057*r,.092*r,'canvas','856335',sides=12)
 g.cylinder(x,y+2.3*r,z,.077*r,.612*r,'oak','a58457',sides=7)
def roundhut(g,name,x,y,z,r=2.695,h=3.21,a=.0,style=0,walk=True):
 """Thick round adobe walls, flared thatch bell skirt, copper smoke vent, lattice openings."""
 with g.at(x,y,z,a),g.group('Hearth_'+name,folder='Homesteads',double=True):
  g.info.setdefault('houses',[]).append([x,z])
  if walk:
   g.info.setdefault('silhouette',[]).append(['hut',x,z,r])
   g.block(0,0,r*1.554,r*1.554)
   for i in range(12):
    t=i*tau/12
    with g.at(sin(t)*(r-.258),0,cos(t)*(r-.258),t):g.block(0,0,r*.544,.654)
  else:g.cylinder(0,-1.831,0,r,1.859,'wall','baa589',sides=16)
  g.cylinder(0,-.087,0,r+.102,.76,'wall','bbaf94',sides=16)
  g.cylinder(0,.583,0,r,h-.54,'adobe','f3e4ba',r*.947,16)
  for hh in [.639,h-.058]:g.cylinder(0,hh,0,r+.053,.148,'cedar','895934',sides=16)
  for j in range(12):
   with g.at(0,0,0,tau*j/12):
    g.box(r*.254,h*.51,r*.956,.147,h,.142,'cedar','955d39')
    g.beam((r*.254,h-.654,r*.924),(r*.254,h+.071,r*1.157),.148,.169,'cedar','9c633e')
    if j in [2,4,8,10]:
     g.card('farmwin',0,1.151,r+.044,1.431,1.312)
     g.box(0,1.134,r+.095,1.367,.113,.368,'oak','9d7548')
     g.glow(0,1.783,r+.237,2.493,.973)
     for i in range(3):shrub(g,-.422+i*.41,1.171,r+.189,.469,'poppy')
    if j in [1,11]:g.card('farmflag',0,1.035,r+.108,.877,1.335)
  g.card('barndoor',0,.129,r+.124,2.279,2.431)
  g.box(0,.078,r+.324,2.538,.17,.757,'step','d7bf9b')
  if walk:g.doorstep(0,.163,r+.324,2.538,.757)
  # Hand cut bands of thick straw, a flared eave and a staggered upward taper.
  for yy,r1,slope,r2 in [(0.,1.274,.31,1.21),(.304,1.221,.712,.838),(1.011,.882,.664,.551),(1.65,.578,.774,.119)]:
   g.cylinder(0,h+yy,0,r*r1,slope,'thatch','e7c997' if style%2 else 'daba87',r*r2,20)
   if yy>0 and yy!=.304:g.cylinder(0,h+yy,0,r*r1+.003,.047,'canvas','956e39',r*r1-.039,20)
  g.cylinder(0,h+2.36,0,.414,.356,'barnwood','d4b28b',.312,12)
  g.cylinder(0,h+2.711,0,.539,.239,'verdigris','b4b788',.098,12)
  g.ball(0,h+3.03,0,.119,'metal','ecb559')
  if style%2:
   g.pole((-.16,h+1.86,0),(-.16,h+3.87,0),.063,.038,'oak','6e482c')
   g.card('farmflag',.203,h+3.073,0,.724,.813)
  for s in [-1,1]:
   g.beam((0,2.959,r+.962),(s*1.469,2.42,r+.962),.155,.218,'cedar','a87748')
   g.face([(0,2.976,r-.044),(0,2.976,r+1.067),(s*1.496,2.489,r+1.067),(s*1.496,2.489,r-.044)],'thatch','e3c389')
   g.beam((s*1.291,2.391,r-.262),(s*1.291,2.391,r+.991),.111,.109,'oak','967557')
  g.glow(0,1.983,r+.338,2.58,1.044)
def barn(g,name,x,y,z,w=7.2,d=5.311,h=4.047,style=0,walk=True):
 with g.at(x,y,z),g.group('Barn_'+name,folder='Homesteads',double=True):
  g.info.setdefault('houses',[]).append([x,z])
  f=d*.5
  if walk:g.block(0,0,w+.172,d+.23)
  else:g.box(0,-1.749,0,w,3.52,d,'wall','9e8e7b')
  g.box(0,h*.5,0,w,h,d,'barnwood','ad8871' if style else 'e0bda4')
  for yy in [.141,2.874,h]:
   g.box(0,yy,0,w+.271,.207,d+.282,'cedar','deb984')
  g.card('barndoor',0,.064,f+.184,3.219,2.9)
  g.box(0,.059,f+.318,3.587,.133,.616,'step','bf9b73')
  if walk:g.doorstep(0,.126,f+.318,3.587,.616)
  for s in [-1,1]:
   for k in [.258,.476]:g.box(w*k*s,h*.5,f+.069,.182,h,.174,'cedar','d0a875')
   g.card('farmwin',s*w*.366,1.283,f+.183,w*.199,1.19)
   g.glow(s*w*.366,1.92,f+.258,2.221,.72)
   g.beam((w*.438*s,2.886,f+.151),(w*.234*s,h+.411,f+.151),.182,.144,'cedar','cfa975')
   g.beam((w*.471*s,h+.054,f+.151),(w*.07*s,h+.01,f+.151),.199,.206,'cedar','d8b57b')
   # Gambrel shoulders allow a second storey of stored seed.
   for lo,top,y1,y2 in [(.0,.371,2.991,1.621),(.371,.548,1.621,-.243)]:
    a=lo*s*w;b=top*s*w
    g.face([(a,h+y1,-f-.537),(a,h+y1,f+.537),(b,h+y2,f+.537),(b,h+y2,-f-.537)],'thatch' if style else 'cedar','c69864' if style else '806248',[(0,0),(2.303,0),(2.303,.991),(0,.991)])
    for c in [-1,1]:
     front=c*(f+.217)
     g.face([(a,h-.113,front),(b,h-.113,front),(b,h+y2,front),(a,h+y1,front)],'barnwood','ce9271')
     g.beam((a,h+y1,c*(f+.539)),(b,h+y2,c*(f+.539)),.208,.177,'cedar','e3c697')
   for j in [-1,0,1]:
    with g.at(w*.5*s,0,j*d*.339,s*pi/2):
     g.card('farmwin',0,1.647,.133,1.191,1.364)
     g.box(.71,h*.49,.08,.166,h,.17,'oak','c59871')
  g.card('farmflag',0,h+.053,f+.364,1.617,1.891)
  g.box(0,h+2.018,f+.401,2.011,.103,.148,'metal','c99849')
  g.box(0,h+3.013,0,.249,.201,d+1.323,'cedar','b89057')
  g.glow(0,2.138,f+.429,2.75,1.08)
def silo(g,x,y,z,rad=1.701,h=5.643,walk=True,vented=False):
 with g.at(x,y,z),g.group('Silo',folder='Homesteads',double=True):
  if walk:g.info.setdefault('silhouette',[]).append(['silo',x,z,rad]);g.block(0,0,rad*1.758,rad*1.78)
  for k in range(8):
   t=tau*k/8
   g.cylinder(rad*.753*sin(t),-.32,rad*.753*cos(t),.176,1.51,'wall','c7b99d',.147,8)
  g.cylinder(0,.963,0,rad*1.063,.31,'cedar','c69554',sides=14)
  g.cylinder(0,1.241,0,rad,h-1.24,'barnwood','c3a383',sides=14)
  for j in range(4):g.cylinder(0,1.411+j*(h-1.62)/3,0,rad+.041,.122,'metal','887e69',sides=14)
  if vented:
   # Slatted drying crown and a shallow copper hood over the warm grain.
   g.cylinder(0,h-.247,0,rad*1.163,.19,'cedar','d4a063',sides=16)
   g.cylinder(0,h-.094,0,rad*1.13,.943,'cedar','a47b48',rad*.443,16)
   for k in range(12):
    t=k*pi/6
    g.beam((rad*1.104*sin(t),h-.097,rad*1.104*cos(t)),(rad*.44*sin(t),h+.882,rad*.44*cos(t)),.069,.084,'metal','c6a164')
    g.box(.599*sin(t),h+1.17,.599*cos(t),.124,.719,.117,'cedar','c78c4e')
   g.cylinder(0,h+.871,0,.536,.617,'barnwood','735734',sides=12)
   g.cylinder(0,h+1.458,0,.931,.684,'copper','d49d59',.074,12)
   g.ball(0,h+2.112,0,.169,'metal','e5a852')
   for yy in [2.641,2.8]:
    g.cylinder(0,yy,0,rad*1.037,.051,'cedar','e0a863',sides=14)
   g.card('sheaf',0,h-1.947,rad+.157,1.079,1.269)
  else:
   g.cylinder(0,h,0,rad*1.214,rad*1.117,'thatch','efc88d',.123,16)
   g.ball(0,h+rad*1.13,0,.169,'metal','d39853')
   g.card('farmflag',0,h-2.193,rad+.123,1.152,1.674)
   # A gallery on the western reserve bin meets the top of the ladder.
   for j in range(16):
    t=j*pi/8;u=t+pi/8
    def gallery(a,h):return ((rad+.451)*sin(a),h,(rad+.451)*cos(a))
    g.face([gallery(t,2.695),gallery(u,2.695),(rad*.891*sin(u),2.695,rad*.891*cos(u)),(rad*.891*sin(t),2.695,rad*.891*cos(t))],'cedar','c89b65')
    g.beam(gallery(t,2.677),gallery(u,2.677),.161,.121,'cedar','c68d4d')
    if j not in (0,15):
     for H in [3.111,3.408]:g.beam(gallery(t,H),gallery(u,H),.061,.056,'cedar','ce975e')
    if j!=0:g.beam(gallery(t,2.691),gallery(t,3.439),.079,.082,'cedar','dcaa68')
    g.beam(gallery(t,2.632),(rad*.975*sin(t),2.143,rad*.975*cos(t)),.094,.09,'cedar','dca256')
  for s in [-1,1]:g.box(s*.41,1.416,rad+.227,.085,2.827,.091,'cedar','a48362')
  for i in range(9):g.box(0,.13+.321*i,rad+.226,.821,.069,.069,'oak','ae8c61')
def windmill(g,x,y,z,r=4.382,walk=True,h=6.448,direction=1):
 # Four articulated canvas sweeps and their actual longitudinal sail ribs rotate as one local assembly.
 with g.at(x,y,z):
  with g.group('Mill_Windhouse',folder='Windmills',double=True):
   if walk:g.info.setdefault('silhouette',[]).append(['mill',x,z,2.21]);g.block(0,0,4.128,4.181)
   g.cylinder(0,-.641,0,2.469,1.299,'wall','ccbea7',2.261,14)
   g.cylinder(0,.639,0,2.291,h-.59,'wash','eee2c0',1.536,14)
   for i in range(3):
    g.cylinder(0,.744+i*(h-.821)/2.,0,2.352-.347*i,.136,'cedar','ae8153',sides=14)
   g.cylinder(0,h-.112,0,1.943,.744,'barnwood','a98562',1.853,16)
   g.cylinder(0,h+.629,0,2.23,1.687,'thatch','eac180',.71,16)
   g.cylinder(0,h+2.284,0,.778,.383,'cedar','b58854',.391,12)
   g.cylinder(0,h+2.649,0,.089,1.288,'metal','b3934e')
   g.card('farmflag',.473,h+2.838,0,.956,1.091)
   for i in range(6):
    with g.at(0,0,0,tau*i/6):
     if i==0:g.card('barndoor',0,.106,2.39,1.882,2.201)
     else:g.card('farmwin',0,1.137,2.26,1.137,1.182)
     g.card('farmwin',0,3.734,1.983,.988,1.062)
     g.glow(0,1.671,2.32,2.147,.858)
   g.pole((0,h+.163,1.3),(0,h+.163,2.841),.174,.193,'oak','85613e',10)
   g.box(0,.064,2.466,2.105,.133,.674,'step','b1977e')
   if walk:g.doorstep(0,.131,2.466,2.105,.674)
  with g.group('Mill_Fans',(0,h+.163,2.716),role='wheel',speed=.399*direction,folder='Windmills',double=True):
   for i in range(4):
    t=i*pi*.5+.619+(.11*x if not walk else 0.)
    def q(length,width,depth=0.):return (length*cos(t)-width*sin(t),h+.163+length*sin(t)+width*cos(t),2.722+depth)
    g.beam(q(.091,0),q(r+.104,0),.163,.194,'cedar','916240')
    g.face([q(r*.261,.044),q(r,.044),q(r,r*.24,-.142),q(r*.261,r*.102,-.064)],'sunsail','f4dfb1',[(0,1),(1.3,1),(1.3,0),(0,0)])
    g.face([q(r*.844,.032,.012),q(r*.922,.032,.012),q(r*.922,r*.224,-.119),q(r*.844,r*.209,-.105)],'canvas','c76a47')
    for j in range(7):
     f=j/6
     L=r*mix(.251,1.,f)
     g.beam(q(L,-.077,.01),q(L,r*mix(.124,.25,f),-.149),.056,.061,'cedar','b88859')
    g.beam(q(r*.253,r*.118,-.069),q(r,r*.248,-.141),.067,.086,'cedar','bd8e5d')
   g.pole((0,h+.163,2.632),(0,h+.163,2.927),.416,.341,'metal','cc9249',14)
   g.card('cog',0,h-.337,2.967,.99,1.)


def reaper(g,x,y,z,a=.11):
 """A steam-assisted sickle bar driven by a brass drum. No invisible field walls."""
 with g.at(x,y,z,a),g.group('Auto_Harvester',folder='Implements',double=True):
  g.block(0,.46,3.96,2.824)
  g.box(0,.83,0,3.186,.374,1.686,'barnwood','d6a46b')
  g.box(-.773,1.371,0,1.453,.952,1.546,'rivets','96794e')
  g.cylinder(-1.051,1.722,-.139,.226,1.396,'rivets','7b8885',sides=8)
  g.cylinder(-1.051,3.027,-.139,.292,.16,'metal','d5a36a',sides=8)
  g.info['smoke'].append([*g.pos((-1.051,3.13,-.139)),.43])
  g.card('pressure',-.826,1.051,.861,.711,.711)
  for k in [1,-1]:
   xx=1.164*k
   g.pole((xx,.668,-1.029),(xx,.668,1.023),.706,.706,'cedar','9a6a44',14)
   for zz in [-1.043,1.036]:g.card('cog',xx,.062,zz,1.231,1.222)
  g.pole((-1.844,.693,1.437),(1.856,.693,1.437),.174,.147,'metal','986431')
  for k in range(16):
   xx=-1.764+k*.233
   g.beam((xx,.702,1.397),(xx,.118,2.041),.064,.091,'metal','d9be68')
  g.box(.543,1.416,-.433,.706,.171,.661,'cedar','b57b45')
  g.box(.543,1.723,-.734,.728,.712,.131,'cedar','b57b45')
def autumn_ridge(g):
 """Broad seas of grain and working silhouettes on the skyline."""
 r=g.r
 def hill(x,z):
  edge=sat((-z-22.)/11.)
  return 1.36+edge*(1.49+.89*cos(x*.183+z*.211)+.58*sin(x*.263-z*.076))+.122*max(0.,-z-26)
 field(g,'LongFields',-74.,-70.,74.,-23.8,1.26,'straw',False,1.55,'dcbc85',base=1.,custom=lambda x,z,h,b,a:(hill(x,z),1.,.936))
 fieldcrop(g,'SkyWheat',(-55.,-41.7,55.,-24.16),hill,1.01,far=True)
 for i,x in enumerate([-39.76,-22.67,3.17,26.75,42.3]):
  z=-30.03-r.uniform(2.4,9.1)
  windmill(g,x,hill(x,z)-.25,z,3.373+.266*(i%3),False,5.423+.338*(i%3),1 if i%3 else -1)
 # Let the silhouette of an occasional farm break the wheat. The far
 # buildings sit at different angles to the hedges of the neighbouring strips.
 for i,(x,z,rot) in enumerate([(-32.436,-31.26,.316),(-10.103,-37.23,-.138),(33.72,-31.72,-.325),(16.75,-35.174,.186)]):
  if i in (0,3):
   roundhut(g,'Shepherd',x,hill(x,z)-.18,z,2.606-.186*i,3.294-.205*i,rot,i,False)
  else:
   with g.at(x,hill(x,z)-.16,z,rot):barn(g,'Pasture',0.,0.,0.,6.412,4.22,3.619,0 if i==1 else 1,False)
  forest(g,'AshBelt',(x-6.08,z-4.92,x+6.944,z-2.815),hill,5,'gold',(3.672,6.244),gap=2.06)
 field_skirts(g)
 backdrop(g,'gold',-2.75,-43.6,33.,-51,51,side=False)
def combine(g,segments):
 with g.group('Grain_Fences',folder='Implements'):
  for x,z,u,v,h in segments:fence(g,x,z,u,v,h,.75,'timber')
def crop_road(g):
 # Only short transverse fences are used, so the player can wade into the heads of wheat.
 for name,rect,y in [('Lower',(-41.,-4.817,41.,32.71),0.),('Upper',(-41.,-24.011,41.,-4.817),1.76)]:
  ground(g,name,rect,y,'goldpath','e1c896',(-33.23,max(rect[1],-21.733),33.23,min(rect[3],21.547)),.016,.588)



def bakehouse(g,x,y,z):
 """Low hearth under a half-hip, a hot clay side oven and a long serving porch."""
 with g.at(x,y,z,-.052),g.group('Oven_HarvestBread',folder='Homesteads',double=True):
  w=5.584;d=4.335;h=2.893;f=d*.5
  g.info.setdefault('houses',[]).append([x,z])
  g.block(.0,0.,w+.147,d+.084)
  g.box(0,.223,0,w+.147,.615,d+.123,'wall','b9a783')
  g.box(0,h*.5+.202,0,w,h-.397,d,'adobe','f9ddae')
  for dx in [-2.727,-1.017,1.16,2.719]:
   g.box(dx,1.706,f+.053,.137,2.772,.174,'cedar','9b613f')
  for k in [-1,1]:
   g.box(0,2.887,k*f,w+.44,.241,.241,'cedar','b77d47')
   g.box(0,.687,k*f,w+.26,.139,.215,'cedar','966341')
   for t in [-.64,1.026]:
    with g.at(k*w*.5,1.06,t,k*pi/2):g.card('farmwin',0,0,.064,1.317,1.195)
  # Thatched half-hip with an eyebrow dormer and exposed gable timbers.
  for s in [-1,1]:
   g.face([(-3.186,2.916,s*2.764),(3.186,2.916,s*2.764),(2.23,4.759,0.),(-2.23,4.759,0.)],'thatch','ddbc81',[(0,1.3),(2.311,1.3),(2.133,.0),(.24,.0)])
   g.beam((-3.194,2.886,s*2.768),(3.194,2.886,s*2.768),.188,.103,'cedar','a37648')
   for j in range(9):
    dx=-2.679+j*.668
    g.beam((dx,2.667,s*2.194),(dx,2.913,s*2.789),.117,.117,'cedar','926136')
   g.face([(3.186*s,2.922,2.774),(3.186*s,2.922,-2.774),(2.229*s,4.759,0.)],'thatch','c6ae80')
   g.beam((s*2.236,4.771,0.),(s*3.196,2.911,2.771),.102,.099,'thatch','e3c08b')
  g.box(0,4.741,0,4.713,.157,.246,'thatch','efcf86')
  g.card('barndoor',-.006,.109,f+.139,1.891,2.192)
  g.box(-.01,.076,f+.343,2.186,.178,.794,'step','d2bc9b')
  g.doorstep(-.01,.165,f+.343,2.186,.794)
  for s in [-1,1]:
   g.card('farmwin',s*1.898,1.041,f+.136,1.337,1.223)
   g.glow(s*1.897,1.623,f+.254,2.589,1.091)
   g.box(s*1.881,.946,f+.12,1.545,.126,.336,'cedar','b78a5a')
   g.box(s*2.67,1.25,f+1.26,.155,2.484,.171,'cedar','aa835a')
   g.block(s*2.67,f+1.26,.21,.223)
   g.beam((s*2.67,1.818,f+1.25),(s*2.031,2.493,f+1.25),.113,.111,'cedar','ba8a53')
  g.box(0,2.499,f+1.26,5.833,.159,.187,'cedar','c2935b')
  for i in range(13):
   a=mix(-2.934,2.934,i/13);b=mix(-2.934,2.934,(i+1)/13)
   col='d27b36' if i%2==0 else 'f0dbad'
   g.face([(a,2.471,f+1.517),(b,2.471,f+1.517),(b,3.318,f-.319),(a,3.318,f-.319)],'canvas',col)
   g.box((a+b)/2,2.381,f+1.517,b-a,.177,.03,'canvas',col)
  g.card('farmflag',.0,3.004,f+.473,1.094,1.339)
  g.box(.0,4.353,f+.494,1.291,.104,.111,'metal','bd8b49')
  for dx,zz,hh in [(1.781,-.777,5.718),(2.263,-.811,5.337)]:
   g.box(dx,hh*.5,zz,.512,hh,.599,'saltbrick','c98f76')
   g.box(dx,hh,zz,.646,.176,.733,'ivory','e6c486')
  g.info['smoke'].append([*g.pos((1.778,5.796,-.776)),.377])
  with g.at(3.463,.0,-.737):
   g.block(0.,0.,1.67,1.91)
   g.cylinder(0,-.07,0,1.035,1.117,'saltbrick','c58d65',.947,12)
   g.cylinder(0,1.037,0,1.023,.43,'adobe','dfa364',.943,12)
   g.cylinder(0,1.458,0,.944,.451,'adobe','ebba78',.57,12)
   g.cylinder(0,1.888,0,.576,.147,'adobe','d69862',.308,12)
   g.box(0,.948,.965,.923,.689,.117,'rivets','6f4835')
   for i in range(7):
    a=pi*i/6
    g.ball(.489*cos(a),.993+.616*sin(a),1.023,.144,'granite','c38d5c')
   for i in range(4):g.box(-.298+i*.192,.896,1.046,.103,.19+sin(i*.85)*.128,.042,'ember','af4927')
   g.glow(0,.916,1.087,2.314,.863)
  with g.at(-1.941,.0,3.149):
   g.box(0,.417,0,1.196,.816,.699,'cedar','a77849')
   g.box(0,.836,0,1.312,.106,.746,'oak','e0a85b')
   carved_ear(g,0,.119,.363,1.133,.596,2)
   g.block(0,0,1.221,.721)
   for i in range(5):
    g.ball((i%3-1)*.396,.998+i//3*.146,.104*(i//3),.18,'adobe','e6aa5e',9,.659)
def hopper(g,x,y,z):
 """Winched grain sacks climb the front of the tall barn. A chute runs to a bagging station."""
 with g.at(x,y,z),g.group('Granary_Hoist',folder='Homesteads',double=True):
  g.box(0,5.41,3.758,2.649,2.071,.22,'cedar','865331')
  for s in [-1,1]:
   for t in [.088,1.301]:g.box(t*s,5.4,3.891,.113,2.143,.149,'cedar','dbab66')
   g.beam((.058*s,4.386,3.928),(1.304*s,6.369,3.928),.106,.105,'cedar','e2bc82')
   g.beam((s*1.423,4.432,3.263),(s*1.423,4.432,4.491),.179,.181,'cedar','dead6c')
   g.beam((s*1.423,3.581,3.307),(s*1.423,4.424,4.284),.131,.155,'cedar','b4905c')
  g.box(0,4.473,4.131,3.113,.152,1.013,'oak','906942')
  g.box(0,6.561,4.638,.242,.316,3.214,'cedar','cca56e')
  g.pole((-.194,6.264,5.763),(.183,6.264,5.763),.33,.332,'metal','997542',12)
  for s in [-1,1]:g.beam((0,6.271,5.763+s*.301),(0,4.933,5.763+s*.301),.054,.043,'canvas','7e613e')
  g.beam((0,4.93,5.463),(0,4.93,6.086),.062,.06,'canvas','bf9563')
  carved_ear(g,.0,4.999,4.028,1.187,1.169)
  g.cylinder(0,4.113,5.787,.302,.614,'canvas','d2ab6b',.383,9)
  g.cylinder(0,4.71,5.787,.383,.198,'canvas','cba56a',.087,9)
  g.cylinder(0,4.876,5.787,.113,.13,'canvas','946b40',.194,8)
  # West side chute, never across the entrance.
  for s in [-1,1]:
   g.beam((4.09,4.14,-.35+s*.451),(6.648,1.843,1.251+s*.451),.127,.41,'cedar','b6834e')
  g.face([(4.06,4.117,-.763),(4.06,4.117,.087),(6.632,1.826,1.724),(6.632,1.826,.837)],'oak','99734e')
  for s in [-1,1]:
   g.box(6.37+s*.462,.886,1.227,.152,1.972,.151,'cedar','a57554')
  g.block(6.137,.953,1.714,1.688)



def field_bound(g,seg,h,gaps):
 """Boundary between two farmers' strips. Stout hedge posts follow the plough furrow."""
 a,b,c,d=seg;r=g.r;length=hypot(c-a,d-b)
 n=ceil(length/2.126)
 with g.group('Hedge_Boundary',folder='Fields',double=True):
  for i in range(n):
   low=i/n;high=(i+1)/n
   x=mix(a,c,low);z=mix(b,d,low)
   u=mix(a,c,high);v=mix(b,d,high)
   if any(hypot((x+u)*.5-q,(z+v)*.5-t)<radius for q,t,radius in gaps):continue
   # Alternate runs of hurdle fencing and low dry stonework, with field flowers.
   if (i//5)%3!=1:
    fence(g,x,z,u,v,h,.91+.046*sin(i*1.94),'timber')
   else:
    for j in range(3):
     f=(j+.48)/3.
     xx=mix(x,u,f);zz=mix(z,v,f)
     rock(g,xx,h-.144,zz,r.uniform(.513,.766),r.uniform(.754,.925),.61,'c3aa7a',layers=2,moss=.143)
    with g.at((x+u)*.5,h,(z+v)*.5,-atan2(v-z,u-x)):g.block(0,0,hypot(v-z,u-x)+.051,.752)
   if i%3!=2:shrub(g,(x+u)*.5,h-.054,(z+v)*.5,r.uniform(.744,1.337),r.choice(['poppy','daisy','briar']))
def field_skirts(g):
 """Extend the stepped rows beyond the view and mark the old canal with pollards."""
 H=1.974 if g.key=='downs' else 1.76
 step=-7.224 if g.key=='downs' else -4.817
 r=g.r
 def slope(x,z):
  over=max(abs(x)-40.6,0.)
  return (H if z<step else 0.)-.11+min(over/5.,1.)*(.32*sin(x*.31-z*.21)+.57*cos(z*.31+x*.217))+.071*over
 for sign in [-1,1]:
  a,b=(-69.,-40.765) if sign<0 else (40.765,69.)
  for z,v in [(-23.908,step),(step,42.731)]:
   field(g,'NextStrip',a,z,b,v,0.,'straw',False,1.341,'d2b985',base=1.02,custom=lambda x,t,y,m,ao:(slope(x,t),1.,.926))
  def grain(x,z):
   if g.key=='downs' and x<0 and z<step:return False
   return abs(x)>40.18 or (z>step and abs(x)>39.146) or (z<step and x<0 and abs(x)>37.6)
  fieldcrop(g,'Foothill',(a if sign<0 else 37.66,-23.826,b if sign>0 else -37.66,35.44),slope,.891,limit=grain,far=True)
  forest(g,'Hedgerow',(a+2.,-22.9,b-2.,28.),slope,64,'gold',(2.616,6.441),avoid=1.23,gap=2.08)
  if g.key=='downs' and sign<0:
   forest(g,'TheOldOrchard',(-46.71,-22.9,-34.37,-7.39),H,38,'fen',(3.29,6.75),gap=1.73)
  xx=sign*36.752
  for i in range(11):
   zz=-21.93+i*4.248+r.uniform(-1.127,1.62)
   if g.closest(xx,zz)<1.94:continue
   with g.group('Gleaners_Stand',folder='Groves',double=True):
    h=r.uniform(2.99,5.426)
    g.card(r.choice(['ginkgo','maple','ginkgo']),xx+sin(i*.63)*.89,(H if zz<step else 0)-.067,zz,h*.932,h,'ddcaaf',flip=i%2==1)
 # Lower foreground: an uninterrupted continuation of the fields, never a square slice.
 for a,b in ([(-42.,-2.94),(4.72,42.)] if g.key=='downs' else [(-42.,42.)]):
  field(g,'Barley_Deep',a,30.31,b,59.,-.103,'straw',False,1.157,'d6af69',base=1.05)
  fieldcrop(g,'LowField',(a,30.31,b,42.598),-.122,.901,far=True)
  forest(g,'OuterWindbreak',(a,25.7,b,34.431),0.,int((b-a)*.53),'gold',(2.931,5.261),gap=2.61)
 with g.group('Harvest_Orchard',folder='Groves',double=True):
  for xx in [-30.76,-20.31,-13.85,-6.977,11.31,23.123,29.61]:
   s=r.uniform(3.26,5.413)
   g.card('ginkgo' if xx<0 else 'maple',xx,-.04,23.98+sin(xx)*.84,s*.92,s,'dbc6a6')



def carved_ear(g,x,y,z,w,h,count=1):
 """Mortised oak panels, with one complete ear of wheat per board."""
 g.face([(x-w*.5,y,z),(x+w*.5,y,z),(x+w*.5,y+h,z),(x-w*.5,y+h,z)],'sheafwood','f2c78d',[(.001,.665),(count/3.-.001,.665),(count/3.-.001,.335),(.001,.335)])
def grain_exchange(g,x,y,z):
 """Twin bins share one timber elevator. An enclosed gravity chute and a
 braced open inspection gallery bridge the gaps above the threshing floor."""
 g.info.setdefault('silhouette',[]).append(['hoist',x,z,1.521])
 with g.at(x,y,z),g.group('Harvest_Elevator',folder='Homesteads',double=True):
  g.block(.0,.0,2.956,3.068)
  g.box(0,.231,0,2.97,.528,3.067,'wall','c6b78f')
  g.box(0,3.234,-.262,2.582,5.627,2.094,'barnwood','b3865c')
  g.box(0,3.477,.831,1.505,5.425,.147,'cedar','422819')
  for sx in [-1,1]:
   for sz in [-1,1]:
    g.box(sx*1.273,3.154,sz*1.272,.216,5.921,.223,'cedar','d2a263')
    g.box(sx*1.273,.593,sz*1.272,.31,.293,.309,'metal','9d8561')
    g.beam((sx*1.287,4.24,sz*1.261),(sx*1.877,5.492,sz*1.654),.144,.142,'cedar','d3a467')
   for h in [.697,2.413,4.106,5.653]:
    g.box(sx*1.317,h,.018,.174,.137,2.869,'cedar','e2b472')
   for i in range(3):
    lo=.69+1.701*i
    g.beam((sx*1.346,lo,1.271),(sx*1.346,lo+1.673,-1.281),.112,.132,'cedar','dfb777')
    g.beam((sx*1.224,lo,1.307),(sx*.762,lo+1.651,1.306),.116,.107,'cedar','dfa665')
   g.box(.743*sx,3.14,1.281,.122,5.441,.172,'oak','cea369')
   g.box(.431*sx,3.275,1.124,.069,4.072,.131,'rivets','717374')
   g.box(sx*.522,.805,1.553,.111,.775,.141,'metal','ab8052')
  for sx in [-1,1]:
   g.box(sx*1.262,2.88,1.461,.434,.078,.336,'cedar','ac6c47')
   g.card('lamp',sx*1.264,2.367,1.563,.382,.502)
   g.glow(sx*1.273,2.628,1.719,2.564,1.007)
  # Sheaves are real revolving drums. The buckets share a continuous chain path.
  for shaft in [1.296,5.265]:
   g.pole((0,shaft,.814),(0,shaft,1.284),.445,.445,'metal','7d6b4e',14)
   with g.group('Elevator_Drive',(0,shaft,1.279),role='wheel',speed=-1.44,folder='Homesteads',double=True):
    g.card('cog',0,shaft-.517,1.296,1.033,1.034)
    g.pole((0,shaft,1.27),(0,shaft,1.434),.116,.11,'copper','c4a068',8)
  for k in range(8):
   # The editable scene should show the eight buckets in their starting places.
   r=.431;lo=1.296;hi=5.265;rise=hi-lo;arc=r*pi
   p=(k/8.)*2.*(rise+arc)
   if p<rise:dx,dy,rot=-r,lo+p,0.
   elif p<rise+arc:
    a=(p-rise)/r;dx,dy,rot=-r*cos(a),hi+r*sin(a),-a
   elif p<2.*rise+arc:dx,dy,rot=r,hi-(p-rise-arc),-pi
   else:
    a=(p-2.*rise-arc)/r;dx,dy,rot=r*cos(a),lo-r*sin(a),-pi-a
   with g.at(dx,dy,0.),g.group('Elevator_Cup',role='grainbucket',folder='Homesteads',double=True,anchor=[x,y,z],initial=rot,phase=k/8.,radius=r,lo=lo,hi=hi,drive=1.44):
    g.box(0,0,1.367,.41,.106,.192,'rivets','a5865e',bottom=True)
    g.box(0,.117,1.464,.441,.197,.061,'copper','ddb379',bottom=True)
    for s in [-1,1]:g.box(s*.195,.066,1.379,.071,.207,.19,'metal','af9261')
    g.box(0,.204,1.451,.466,.047,.116,'metal','d7b775')
  # Weighing bin at ground level. The apron stays inside the marked boundary.
  g.box(0,.671,1.186,1.39,.387,.769,'cedar','c69c6a')
  g.box(0,.872,1.201,1.467,.117,.812,'metal','ceac69')
  g.box(0,.929,1.32,1.193,.056,.477,'straw','f7c970')
  g.box(0,5.681,0,3.942,.224,3.548,'oak','b88551',bottom=True)
  g.box(0,6.564,.0,3.27,1.677,2.961,'adobe','ecdaaa')
  g.box(0,7.294,.0,3.731,.193,3.373,'cedar','a36738')
  for s in [-1,1]:
   for dx in [-1.505,-.611,.583,1.502]:
    g.box(dx,6.52,1.497*s,.137,1.698,.146,'cedar','b27640')
   g.card('farmwin',s*1.044,5.942,1.56,.771,1.132)
   g.glow(s*1.044,6.462,1.713,2.113,.78)
   g.beam((s*2.011,7.279,1.897),(0,8.486,1.897),.151,.154,'cedar','d5a763')
   g.face([(s*2.025,7.312,1.85),(s*2.025,7.312,-1.85),(0,8.504,-1.85),(0,8.504,1.85)],'thatch','c89144',[(0,1),(1.36,1),(1.36,.03),(.0,.03)])
   g.face([(-1.889,7.298,s*1.641),(1.889,7.298,s*1.641),(0,8.491,s*1.641)],'barnwood','bd7350')
   g.beam((s*1.714,7.334,1.641),(s*1.714,7.334,-1.641),.177,.165,'cedar','87552b')
  carved_ear(g,0,5.989,1.505,1.032,1.078)
  g.box(0,8.486,0,.169,.174,4.017,'cedar','e2af6e')
  g.card('farmflag',0,7.223,1.948,.926,1.227)
  g.cylinder(0,8.41,.0,.058,.923,'metal','bc905f',sides=7)
  g.pole((-.646,9.107,0),(.633,9.107,0),.037,.035,'metal','cf963f',6)
  g.face([(-.71,8.961,.0),(-.353,9.103,.0),(-.71,9.301,.0)],'metal','e3aa4a')
  g.ball(0,9.34,0,.107,'metal','e8b05c')
  # Grain flows downhill from a valve under the operator cabin into each silo.
  for sx,dx,dz,hh in [(-1,-4.879,1.979,5.217),(1,4.144,2.085,4.364)]:
   angle=-atan2(dz,dx);dist=hypot(dx,dz)
   with g.at(.0,.0,.0,angle):
    def node(t,h,edge):
     return (mix(1.426,dist-1.273,t),mix(5.467,hh,t)+h,edge)
    for s in [-1,1]:
     for height in [-.59,.228]:
      g.beam(node(0,height,s*.47),node(1,height,s*.47),.113,.111,'cedar','ca944e')
     for i in range(4):
      a=i/4.;b=a+.25
      g.beam(node(a,-.56 if i%2==0 else .218,s*.463),node(b,.218 if i%2==0 else -.56,s*.463),.083,.087,'cedar','e1b471')
     g.beam(node(0,-.077,s*.219),node(1,-.077,s*.219),.067,.394,'barnwood','b98352')
    g.beam(node(.0,-.343,0),node(1.,-.343,0),.941,.122,'cedar','a9753f',front=Y)
    for i in range(5):
     for side in [-1,1]:g.beam(node(i/4.,-.593,side*.463),node(i/4.,.227,side*.463),.067,.071,'metal','bf975f')



def wheelwright(g,x,y,z):
 """Open wain shed. A side bay for the wheelwright, a visible threshing cart,
 and the broken eave of a raised hayloft over the long clear-span bay."""
 g.info.setdefault('silhouette',[]).append(['wain',x,z,3.33])
 g.info.setdefault('houses',[]).append([x,z])
 with g.at(x,y,z),g.group('Coopers_Wainwright',folder='Homesteads',double=True):
  g.block(0,.0,6.792,5.536)
  g.box(0,.116,0,6.622,.267,5.401,'wall','b2a68f')
  g.box(0,.278,0,6.585,.072,5.416,'cedar','e2b371')
  g.box(0,1.551,-2.487,6.538,2.979,.298,'barnwood','915839')
  g.box(-3.121,1.116,0,.207,1.971,5.21,'cedar','b58056')
  g.box(2.082,1.538,.012,2.332,2.708,5.253,'adobe','edcd98')
  for xx in [-3.136,.871,3.177]:
   for zz in [-2.513,.051,2.477]:
    g.box(xx,.391,zz,.352,.499,.359,'granite','cdad72')
    g.box(xx,1.713,zz,.218,2.779,.241,'cedar','c79052')
    g.box(xx,2.774,zz,.273,.163,.271,'metal','a3784a')
  g.box(2.035,.666,2.661,2.318,.716,.175,'cedar','ac7544')
  g.box(2.029,1.017,2.711,2.478,.143,.306,'cedar','ca924f')
  g.card('farmwin',2.029,1.074,2.689,1.756,1.348)
  g.glow(2.03,1.643,2.982,2.541,.823)
  g.box(.0,2.986,2.571,6.827,.219,.294,'cedar','c59157')
  for xx,s in [(-3.136,1),(.871,-1)]:
   g.beam((xx,2.08,2.523),(xx+s*.924,3.063,2.529),.174,.171,'cedar','dfaf77')
   g.box(xx,2.628,2.693,.389,.088,.304,'metal','ad854c')
   g.card('lamp',xx,2.117,2.814,.372,.502)
   g.glow(xx,2.369,2.894,2.611,1.003)
  # Open gable over the wagon, with the entire second shed under a single slope.
  for xx,zz in [(-1.086,2.655),(-1.086,-2.673)]:
   for edge in [-3.656,1.301]:
    g.beam((xx,5.376,zz),(edge,3.38,zz),.191,.202,'cedar','d1a364')
    g.beam((xx,3.046,zz),(edge,3.354,zz),.164,.128,'cedar','b97b40')
    g.beam((xx,4.914,zz),((xx+edge)*.5,3.071,zz),.116,.144,'cedar','b5763a')
   g.box(xx,4.022,zz,.141,1.974,.196,'cedar','dcab68')
  for left,low,right,high in [(-3.689,3.158,-1.086,5.377),(1.128,3.659,-1.086,5.377),(3.759,3.112,1.128,3.659)]:
   g.face([(left,low,3.074),(right,high,3.074),(right,high,-3.06),(left,low,-3.06)],'thatch','ce9655',[(0,1.082),(0,.0),(2.421,.0),(2.421,1.082)])
   for s in [-1,1]:
    g.beam((left,low,s*3.078),(right,high,s*3.078),.192,.176,'cedar','f0ca82')
    if left>3.:
     g.face([(.919,2.851,2.65*s),(3.28,2.851,2.65*s),(3.28,3.191,2.65*s),(.919,3.685,2.65*s)],'adobe','e7ba7d')
   g.box(left,low-.049,.0,.196,.237,6.29,'cedar','a86d35')
  g.box(-1.076,5.386,0,.232,.237,6.393,'cedar','e3ac66')
  for xx in [-3.166,.89]:
   for zz in [1.558,-1.056,-2.43]:
    g.beam((xx,2.96,zz),(-1.076,5.24,zz),.16,.164,'cedar','b67c4d')
  g.box(-1.095,3.269,.181,3.976,.156,5.394,'cedar','ad7948',bottom=True)
  for dx,count in [(-2.481,2),(-1.856,3),(-.403,2),(.19,1)]:
   for j in range(count):
    g.box(dx,3.587+.412*j,2.144,.539,.389,1.27,'sackcloth','cfa260')
    g.box(dx,3.587+.412*j,2.148,.057,.399,1.307,'canvas','774b31')
  # Wheel shop sign hangs flat against the loft truss.
  g.pole((-1.086,3.803,2.658),(-1.086,3.803,2.846),.627,.626,'cedar','905333',14)
  g.card('cog',-1.086,3.247,2.864,1.128,1.121)
  g.box(-1.083,4.624,2.687,1.072,.11,.144,'cedar','e0ac61')
  # A low, side-on hay wain sits inside the open bay, its wheels on the planked floor.
  with g.at(-1.085,0,1.686,-.079):
   g.box(0,1.014,.0,3.058,.193,1.407,'oak','ae693b',bottom=True)
   for xx in [-.964,.964]:
    g.pole((xx,.829,-.936),(xx,.829,.911),.105,.109,'cedar','a56d45',8)
    for k in [-1,1]:
     with g.at(xx,.849,k*.8):
      for m in range(14):
       def p(theta,r=.513):return (r*cos(theta),r*sin(theta),0.)
       a=m*tau/14;b=a+tau/14
       g.beam(p(a),p(b),.088,.096,'metal','cda373')
       g.beam(p(a,.448),p(b,.448),.089,.089,'cedar','d3974c')
       if m%2==0:g.beam((0,0,0),p(a,.486),.071,.069,'cedar','d6ad6d')
      g.pole((0,0,-.11),(0,0,.104),.131,.136,'copper','be884d',8)
   for sign in [-1,1]:
    for h in [1.267,1.568]:
     g.box(.0,h,sign*.681,3.096,.202,.093,'barnwood','dcab72')
    for xx in [-1.354,-.502,.479,1.346]:
     g.box(xx,1.451,.694*sign,.103,.972,.116,'cedar','dfac65')
    g.box(1.448*sign,1.384,.0,.123,.617,1.353,'cedar','bc7b42')
   for i in range(4):
    xx=-.934+i*.621
    g.box(xx,1.763,.0,.602,.454,1.224,'sackcloth','eec984')
    g.box(xx,1.775,.0,.072,.461,1.251,'canvas','925f3a')
   for xx in [-.61,.158,.724]:
    g.ball(xx,2.076,.018,.395,'sackcloth','e6bc7a',9,.56)
  # A real sill, on the edge of the original shed foundation.
  g.box(-1.104,.072,2.969,3.485,.146,.664,'step','ccb285')
  g.doorstep(-1.104,.145,2.969,3.485,.664)

