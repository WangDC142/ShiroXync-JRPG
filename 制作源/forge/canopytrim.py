"""Branch cradles and sealed seed vaults visible beyond the inhabited courts."""
from bower import *
def finish(g):
 r=g.r
 with g.group('Cradles',folder='Branches',double=True):
  for x,z,u,v,y in g.info['decks']:
   if u-x<6.:continue
   for side in (-1,1):
    xx=x+.167 if side<0 else u-.167
    mid=(z+v)/2
    strand(g,[(xx-side*1.3,y-2.88,mid,1.02),(xx+.6*side,y-1.413,mix(mid,v,.516),.745),(xx+.383*side,y-.511,v-.181,.432),(xx-side*.737,y-.224,v+.299,.231),(xx-side*2.366,y-.189,v+.211,.051)],'rootfire','a6b886',9,3,.097)
    for i in range(4):
     a=xx-side*r.uniform(-.1,1.31);d=v+.242+r.uniform(-.285,.173)
     shrub(g,a,y-.346,d,r.uniform(1.04,1.986),r.choice(['aroid','fiddle','starlily']))
    g.card('wisteria',xx+.12*side,y-2.363,v+.527,2.165,2.444,'e3d3de',lean=.126,flip=side>0)
    if v-z>9.:
     strand(g,[(xx-side*2.164,y-1.777,z+1.124,1.074),(xx+side*.12,y-.25,z,.696),(xx+side*.254,y+1.13,z+.24,.318),(xx-side*.146,y+2.251,z+.214,.117)],'rootfire','a1ac85',9,3,.142)
     crest(g,xx,y+2.11,z,2.914,'b2d092',True)
 for k,(x,z,w,dh,base) in enumerate([(-34.5,-16.483,4.592,14.717,-7.156),(14.167,-18.74,4.858,14.764,-9.325),(31.2,-18.93,5.106,14.54,-9.33)]):
  end=1.311*tau-.55;u=x+(w-.41)*sin(end);v=z+(w-.41)*cos(end)
  with g.at(u,base+dh,v),g.group('Hanging_Hive',folder='Homes',double=True):
   for y,r0,r1,h,m in [(-.857,.087,1.086,.717,'rootfire'),(-.14,1.18,1.18,.161,'metal'),(.022,.884,1.087,.913,'silkwood'),(.935,1.087,.87,.872,'silkwood'),(1.687,1.451,.243,1.247,'leafroof'),(2.893,.213,.044,.468,'metal')]:
    g.cylinder(0,y,0,r0,h,m,'dbcc9e',r1,sides=14)
   for side in (-1,1):
    g.card('budwin',side*.431,.247,.997,.601,1.386,a=.39*side)
   g.card('wisteria',0,-1.413,1.124,1.804,1.427)
   g.glow(0,1.111,1.061,2.12,1.)
