"""Six original combat dioramas on the fixed actor plane of the supplied game.
The caller sets rosters, camera, timings and rewards. All units are metres.
"""
from province import *
from col import gantry
from mist import aqueduct
from fen import sluice
from bower import titan,tendon,budlight,bloom,roundhouse
from harvest import fieldcrop,windmill,strawroll,barn
from marinework import steamer,davit,sea_light,pumpset
from outskirts import marsh_edge
from levee import sea_gate
from pathlib import Path
import sys
KEYS=('fen','col','mist','levee','downs','root','estuary')
def pad(g,mat,tint,edge=-5.24,end=15.91):
 g.path([[-23.,1.11],[-7.144,-.252],[-2.128,.441],[5.03,.141],[12.436,-.652],[20.91,.794]],4.816)
 field(g,'Parade',-32.1,edge,32.1,end,0.,mat,False,.571,tint,rough=.011)
def fringe(g,kind,base):
 """Never push a prop into the landing zone of a combat animation."""
 r=g.r
 with g.group('Wings',folder='Groves',double=True):
  for s in [-1,1]:
   for k in range(36):
    x=s*r.uniform(10.338,14.845);z=r.uniform(-5.,8.3)
    if k%5==0:rock(g,x,-.126,z,.817,r.uniform(.651,1.38),.681,'938e82',layers=2,moss=.56)
    else:plant(g,x,.014,z,r.uniform(.494,1.36),kind)
  for k in range(85):
   x=r.uniform(-13.382,13.26)
   z=r.uniform(7.96,10.732) if k%2 else r.uniform(-5.076,-4.369)
   if k%5:plant(g,x,.016,z,r.uniform(.437,1.043),kind)
   else:rock(g,x,-.061,z,.428,r.uniform(.174,.643),.413,'a39982',layers=2,moss=.49)
 forest(g,'FarBank',(-32.,-31.249,33.,-16.718),base,197,kind,(4.66,11.33),gap=1.589)
def wet(g,mat,color,style,base=.39):
 pad(g,mat,color)
 field(g,'LongBank',-38.,-42.,38.,-10.418,base,mat,False,.751,'c4c8b2')
 w=g.info['water']
 water_sheet(g,'Shallows',-54.,-46.,54.,22.,w,size=1.293)
 with g.group('Bank',folder='Waterworks',double=True):
  framed(g,(-32.1,-5.24,32.1,15.91),0.,4.193,'schist','9fa192',False)
  framed(g,(-38.,-42.,38.,-10.418),base,5.291,'schist','9fa192',False)
  marsh_edge(g,(23.541,-5.24,-23.61,-5.24),.0,w,style,.724)
  marsh_edge(g,(-24.,-10.418,22.,-10.418),base,w,style,.762)
def wetland(g):
 wet(g,'trail','d6c6a5','fen')
 fringe(g,'fen',.31)
 sluice(g,-3.77,-8.138)
 wharf(g,'Lockbar',(-13.915,-9.224,2.96,-7.334),.0,False,base=-1.512)
 wharf(g,'Stile',(-.076,-11.322,2.727,-5.244),.0,False,base=-1.279)
 with g.group('Watch_Bank',folder='Waterworks',double=True):
  for x in [-9.221,-.413,6.65]:
   lamp(g,x,.387,-10.967,1,False,False)
  fence(g,-12.366,-9.04,-6.558,-9.04,.0,.711,'rope',False)
  for i in range(59):
   x=g.r.uniform(5.676,13.728);z=g.r.uniform(-9.224,-6.731)
   if x<8.763 and z>-8.439:continue
   shrub(g,x,-1.092,z,g.r.uniform(1.232,1.941),'reedbed')
 skiff(g,4.117,-1.068,-7.784,-.476)
 for i,(x,h,k) in enumerate([(-11.,6.19,'ginkgo'),(-7.43,8.13,'maple'),(4.53,6.67,'ginkgo'),(10.134,6.26,'fir')]):
  with g.group('Fen_Autumn',folder='Groves',double=True):tree(g,x,.39,-12.718+.691*(i%2),h,k,False,True,'d9d2bf')
def tidal(g):
 # Raised plank arena with a low horizon behind the combatants.
 water_sheet(g,'Reach',-78,-85,78,47,-1.093,size=2.74)
 wharf(g,'Arena',(-28,-5.58,28,16),0,False,base=-1.4,posts=False)
 with g.group('Moorings',folder='Quays',double=True):
  for a,b in [(-17,-6.68),(-4.8,3.7),(6.3,17)]:fence(g,a,-5.31,b,-5.31,0,.78,'rope',False)
  for x in [-7.18,5.91]:lamp(g,x,0,-5.09,1,False,False)
  for i in range(260):
   x=g.r.uniform(-25,25);z=g.r.uniform(-23,-6.1)
   if abs(x-.24*z)<5.5:continue
   g.card('reedbed',x,-1.17,z,2.2,g.r.uniform(1.53,2.81),'fff0c5',g.r.uniform(-.81,.81))
 travelboat(g,6.2,-1.093,-13.5,.16,1.17)
 skiff(g,-6.4,-1.07,-9.73,-.37)
 spine(g,'fen',-33,-2.29)
def summit(g):
 pad(g,'pinepath','c3bdac',-26.)
 fringe(g,'fir',.0)
 field(g,'IceLine',-41.,-44.,44.,-11.482,1.375,'snowpath',False,.741,'dfeaf1')
 forest(g,'FrostPines',(-29.3,-19.283,28.8,-12.154),1.375,124,'snow',(4.61,11.34),gap=1.47)
 with g.group('Fellside',folder='Ravine',double=True):
  for i in range(23):
   x=-22.78+i*2.087;z=-11.569+g.r.uniform(-1.,.51)
   h=g.r.uniform(1.789,3.684)
   rock(g,x,-.367,z,1.716,h,1.711,'8b9399',layers=3,moss=.347)
   rock(g,x+.043,h*.79-.344,z-.043,1.319,.519,1.247,'e3eafd',layers=2,mat='powder',moss=.0)
  for x in [-9.37,-.56,9.816]:
   lamp(g,x,.0,-5.023,1,False,False)
  fence(g,-13.,-5.37,-1.34,-5.37,.0,.816,'rope',False)
  fence(g,2.965,-5.37,12.3,-5.37,.0,.816,'rope',False)
 gantry(g,-7.054,-.131,-8.814)
 gantry(g,8.294,-.131,-8.814)
 with g.group('Highwire',folder='Cableway',double=True):
  def path(k,z):return (-7.054+15.348*k,6.346-.93*sin(pi*k),z)
  for z in [-8.516,-9.112]:
   for k in range(20):g.beam(path(k/20,z),path((k+1)/20,z),.066,.059,'metal','73675e')
  for k in [.293,.761]:
   x,y,z=path(k,-8.814)
   g.box(x,y-1.773,z,1.716,.744,1.187,'rivets','a3674d')
   for s in [-1,1]:
    g.beam((x,y,z+s*.312),(x,y-1.432,z+s*.544),.111,.118,'metal','938975')
    g.box(x,y-1.414,z+.552*s,1.827,.126,.155,'metal','c39265')
    g.card('cog',x,y-.18,z+.394,.486,.473)
   for j in range(4):rock(g,x-.6+.381*j,y-1.481,z,.334,.45,.28,'646565',layers=2,moss=.0)
 old_arch(g,1.172,.0,-8.643,.14)
def fog(g):
 wet(g,'pinepath','b2c1ab','sea')
 fringe(g,'fir',.38)
 aqueduct(g,-23.,23.,-14.76,.327,6.15,8)
 old_arch(g,-4.489,.391,-11.777,-.14,True)
 for x in [-9.142,-.441,8.68]:ward(g,'Hearth',x,.0,-4.828,.947,block=False)
 for j in [0,1,2]:
  with g.group('Ferns',folder='Groves',double=True):
   for i in range(11):
    x=[-9.,.8,8.151][j]+g.r.uniform(-1.717,1.904)
    z=-11.946+g.r.uniform(-.94,.741)
    g.card('lichenfir',x,.36,z,g.r.uniform(3.628,6.5),g.r.uniform(4.731,10.18),'9fb8af')
 timber_bridge(g,-12.7,-1.175,-7.436,2.551,.155,.29,'Remote',True)
def breakers(g):
 pad(g,'seapath','cfc3b7',-5.841)
 water_sheet(g,'Bar',-74.,-61.,74.,33.,-1.783,size=1.417)
 with g.group('Quay_Apron',folder='Floodworks',double=True):
  framed(g,(-32.1,-5.841,32.1,15.91),.0,4.47,'wall','a1a6a6')
  for a,b in [(-23.24,-9.21),(-8.617,-2.49),(-1.363,6.4),(7.63,17.97)]:
   fence(g,a,-5.44,b,-5.44,.0,.819,'rope',False)
  for x in [-9.06,-1.971,7.02]:
   sea_light(g,x,.0,-5.429,solid=False)
   g.card('buoy',x-.686,.082,-5.273,.743,.754)
  for x in [-11.22,11.816]:
   for j in range(5):box_goods(g,x,.0,3.86-1.086*j,.934,.791,.863,.107*j)
  for x in [-8.61,-4.896,4.08,8.912]:
   g.cylinder(x,-.161,8.71,.173,1.33,'cedar','bd9272',sides=8)
   g.cylinder(x,.964,8.71,.181,.171,'metal','a99168',sides=9)
  for j in range(12):
   if j in [2,6,7]:continue
   x=-20.227+3.659*j
   g.box(x,-1.494,-21.,3.774,1.71,2.131,'granite','948f86')
   if j%2:sea_light(g,x,-.619,-21.13,solid=False)
 davit(g,9.571,.0,-4.857,-1)
 pumpset(g,-10.886,.0,-4.569)
 steamer(g,-4.763,-1.774,-13.467,.103,.893)
 travelboat(g,12.569,-1.784,-17.13,-.34,1.322)
def farm(g):
 pad(g,'goldpath','debf88',-30.)
 field(g,'Far_Hill',-58.,-51.,58.,-25.,-.05,'straw',False,1.164,'dfa655')
 fieldcrop(g,'Far_Gold',(-36.,-23.896,35.78,-5.067),.0,.579,far=True)
 fieldcrop(g,'Front_Crop',(-19.,7.844,18.,14.),.0,.58,far=True)
 for s in [-1,1]:
  a,b=(-22.,-10.31) if s<0 else (10.31,22.)
  fieldcrop(g,'Near_Barley',(a,-5.3,b,8.),.0,.55,far=True)
 from windworks import pump
 pump(g,-6.407,-.049,-12.716,False)
 barn(g,'Grange',7.847,-.024,-15.812,6.064,4.381,3.973,0,False)
 forest(g,'Windrow',(-38.12,-29.535,38.,-19.22),.0,88,'gold',(3.63,7.194),gap=1.876)
 with g.group('Wain',folder='Implements',double=True):
  fence(g,-13.,-5.22,-2.427,-5.22,.0,.881,'timber',False)
  fence(g,1.541,-5.22,14.763,-5.22,.0,.881,'timber',False)
  for x in [-9.534,6.277,7.937]:strawroll(g,x,.015,-5.003,.777,.03*x)
  for i in range(69):plant(g,g.r.uniform(-13.,13.),.0,g.r.uniform(-5.437,-4.467),g.r.uniform(.392,1.094),'gold')
def garden(g):
 pad(g,'grovepath','a2b597',-34.)
 fringe(g,'green',0.)
 for i,(x,z,r) in enumerate([(-11.7,-8.14,2.221),(-3.712,-13.289,2.096),(10.042,-10.87,2.459),(5.321,-16.547,1.462)]):
  titan(g,'Overgrown'+str(i),x,-.246,z,r,13.46,False,.641,True,True,False)
 tendon(g,'Fracture',[(-12.34,.17,-6.2,.683),(-6.181,1.782,-9.371,.958),(-1.613,.547,-8.293,.751),(4.877,.047,-6.144,.324)])
 roundhouse(g,'Abandoned',3.736,-.441,-10.683,2.311,True,False,.093,0,True)
 for x in [-8.627,.074,8.398]:budlight(g,'Dew',x,.0,-4.928,1.92,False)
 with g.group('MoonFlowers',folder='Groves',double=True):
  for xx,k in [(-6.226,1.16),(6.472,.947),(10.243,1.526)]:bloom(g,xx,.0,-5.827,k)
  for i in range(43):plant(g,g.r.uniform(-13.,13.),.0,g.r.uniform(-7.275,-5.586),g.r.uniform(.613,2.549),'green')
def build(key):
 g=World('fight_'+key,51482+KEYS.index(key)*922)
 g.info.update(title=AREAS[key][0],water={'estuary':-1.093,'fen':-1.093,'mist':-1.38,'levee':-1.783}.get(key,-7.35),climate=AREAS[key][2],terrain=[],no_spawn=[],boatblocks=[],quays=[])
 {'mist':fog,'root':garden,'col':summit,'fen':wetland,'estuary':tidal,'downs':farm,'levee':breakers}[key](g)
 g.write()
if __name__=='__main__':
 for key in (sys.argv[1:] or KEYS):build(key)
