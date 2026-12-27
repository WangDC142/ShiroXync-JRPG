"""Snowbell valley • authoring coordinates in metres, +Y up and +Z towards the pass."""
from pathlib import Path
import math,json,sys,os
import numpy as np
from math import pi,sin,cos,atan2,sqrt
from shapely.geometry import Polygon,Point,LineString,box
from shapely.ops import unary_union
import shapely as sh
from scipy.ndimage import distance_transform_edt as edt,gaussian_filter
SRC=Path(__file__).resolve().parent
PROJ=SRC.parents[1]
BASE=PROJ/'地图'/'雪钟镇'/'永冬山城'
KIT=Path(os.environ.get('SNOWBELL_KIT','E:/地图构建器/雪钟镇'))
OUT=SRC/'中间数据';OUT.mkdir(parents=True,exist_ok=True)
sys.path.insert(0,str(KIT/'制作源'))
from geometry import Node,export,PALETTE,add,sub,mul,rot
import verify
def read(p):return json.loads(p.read_text('utf8'))
def write(p,obj):p.write_text(json.dumps(obj,ensure_ascii=False,indent=1),'utf8')
MS=[(p,read(p)) for p in sorted((KIT/'房屋').glob('*/装配清单.json'))]
assert len(MS)==7
MAIN=3.6
WEST=6.4
HIGH=8.1
LOW=.66
# Pinned ground planes. The streets terminate in landforms, not rectangular map edges.
core=Polygon([(-8.2,-11.4),(14,-12),(37,-10),(44,-8),(48,-3),(50,3),(49,11),(51,15),(48,21),(43,24),(35,25.4),(28,24),(21,25.5),(15,24.5),(10,26.2),(2,26.2),(-3,24),(-6.8,20),(-7.7,14),(-8.2,12),(-8.2,1),(-7.7,-1.8),(-8.2,-5)])
summit=Polygon([(-9.9,-42),(-4,-50),(6,-53),(17,-47),(31,-44),(44,-40),(47,-30),(44,-21),(45,-16),(41,-12),(35,-10),(29.7,-10),(23,-10),(15.5,-10),(12,-9.8),(10.2,-10.6),(1.8,-10.6),(-3,-10.1),(-8.2,-10.1),(-9.9,-17)])
# Close tiny seams between levels. The lower plateau runs partly under the retaining wall.
core=core.union(box(-8.16,-12.2,40.2,-7))
market=Polygon([(-53.5,-8.4),(-47,-10),(-28,-9.7),(-22,-8.2),(-20.8,-3.3),(-21.8,2.8),(-21,5),(-21,12),(-23,14.6),(-23.6,19),(-28.5,23.6),(-35,25.8),(-43.3,23.8),(-50.4,20.1),(-53,15),(-52.1,8.7),(-55.2,.3)])
garden=Polygon([(-55.4,-28),(-51.6,-34),(-42,-37),(-31,-35),(-24,-32),(-21.5,-26),(-20.3,-18),(-21.5,-10),(-25,-8.4),(-38,-8.4),(-43,-7.8),(-50,-7.8),(-53.5,-8.4)])
market=market.union(box(-52,-10,-22.5,-6))
garden=garden.union(box(-26.2,-10.5,-21.95,-8.4))
bank=Polygon([(-12.45,-9.4),(-10.8,-12.6),(-8.2,-10.1),(-7.5,-4.8),(-7.5,13),(-6,19),(-5.8,23),(-6.7,25.5),(-10.8,23.9),(-12.6,20),(-13.2,14),(-13.1,4),(-12.33,-2.1)])
gate=Polygon([(-14,49),(-6,41),(2,38.6),(10,38.6),(18,39.8),(23,45),(21,49),(15,54),(18,60),(15,69),(6,71),(3,61),(-6,60),(-12,55)])
# E edge of upper and W exit of market are connected by genuinely sloping paths.
def P(x,z):return Point(x,z)
def L(pts):return LineString(pts)
def circle(x,z,r,n=16):return P(x,z).buffer(r,quad_segs=n)
def road(pts,w):return L(pts).buffer(w*.5,cap_style=1,join_style=1)
levels=[('MillQuay',bank,LOW),('LowerWard',core,MAIN),('Market',market,MAIN),('PinePass',gate,MAIN),('WinterGarden',garden,WEST),('ChapterClose',summit,HIGH)]
# x,z on lower end, x,z on upper end, clear width, start, finish, steps and optional level break.
flights=[
 ('BellFlight',6,.75,6,-10.6,7.0,MAIN,HIGH,26,1.58),
 ('EastAscent',29.7,1.4,29.7,-10,4.05,MAIN,HIGH,26,1.32),
 ('GlassFlight',-24,-1.7,-24,-8.4,3.26,MAIN,WEST,16,.65),
 ('OrchardRise',-51.1,-.35,-51.1,-8.04,2.64,MAIN,WEST,16,1.15),
 ('MillSouth',-9.05,21.45,-2.65,21.45,3.1,LOW,MAIN,17,.76),
 ('MillNorth',-10.34,-5.7,-3.22,-5.7,2.85,LOW,MAIN,17,.78),
]
# Cut a notch into the middle terrace around the two lower landings.
core=core.difference(box(-14,-7.38,-3.22,-4.02)).difference(box(-15,19.69,-2.65,23.21))
levels[1]=('LowerWard',core,MAIN)
# Chapel plaza is offset from its tower. The tower never stands in the middle of the walking axis.
buildings=[
 (6,'长夜大教堂',6,-30.1,HIGH), (4,'停摆的怀表',19.15,-2.43,MAIN),
 (3,'湖街修表铺',-34.2,.15,MAIN), (7,'玻璃暖棚',-32.45,-23.35,WEST),
 (5,'高脊钟匠楼',38.25,-1.58,MAIN),(2,'双脊暖圃宅',-46.26,-20.55,WEST),
 (1,'松坡炉屋',-45.7,-.61,MAIN),(1,'巡更小屋',-2.65,-.1,MAIN),
 (2,'药草师的家',23.76,-23.12,HIGH),(1,'守钟人小屋',36.27,-21.01,HIGH),
 (1,'林道驿站',-3.92,47.1,MAIN),(2,'配给所',-40.2,14.76,MAIN),
 (1,'东堤仓房',44.35,13.28,MAIN),(1,'回信小屋',14.77,15.17,MAIN)]
# The south clock overlook, the quiet bank and the two upper wards each have a concrete purpose.
stops=[
 ['春祭钟庭',6,MAIN,14.8],['雾松林道',7.6,MAIN,53.2],['覆雪长桥',6,MAIN,32.4],
 ['修表街',-34.2,MAIN,7.65],['封冻河拱桥',-15.72,MAIN,8.4],['桥下巡水道',-10.68,LOW,14.3],
 ['冰封水车',-10.42,LOW,1.65],['暖棚台地',-32.45,WEST,-13.14],['小太阳',32.37,MAIN,16.4],
 ['长夜大教堂',6,HIGH,-13.68],['雪松旅舍',17.99,MAIN,5.8],['东坡回望台',38.14,HIGH,-13.72]]
routes=[
 ('雾松林道 · 运粮入镇',[(10,63),(9.5,59),(7.6,53.2),(6,46),(6,40),(6,32.4),(6,24),(6,14.8),(6,5)]),
 ('钟庭 · 正面朝圣阶',[(6,14.8),(6,2),(6,.75),(6,-10.6),(6,-14.5),(6,-16.9)]),
 ('旅舍 · 铜管街 · 东坡',[(6,8.4),(18,8.4),(26,8.4),(29.7,6),(29.7,1.4),(29.7,-10),(29.7,-13.1),(22,-13.8),(12,-13.8),(6,-14.5)]),
 ('拱桥 · 修表街',[(6,8.4),(-6,8.4),(-12,8.4),(-21,8.4),(-28,8.4),(-36,8.4),(-46,8.4),(-50.6,6.3)]),
 ('供暖管道 · 暖棚', [(-21,8.4),(-24,5),(-24,-1.7),(-24,-8.4),(-24,-12.8),(-32.45,-13.14),(-40,-13),(-48,-12),(-51.1,-10.1),(-51.1,-8.04),(-51.1,-.35),(-50.6,6.3)]),
 ('封冻河 · 从桥下走到水车',[(6,18),(1,21.45),(-2.65,21.45),(-9.05,21.45),(-10.68,19),(-10.68,12),(-10.68,8.4),(-10.68,3),(-11.27,-3),(-11.27,-5.7),(-3.22,-5.7),(.42,-5.7),(2,-2),(2,5.6),(6,8.4)]),
 ('东堤 · 炉心工场',[(23.5,8.4),(25.5,13.5),(25.5,18),(31,19),(38,19.7),(44,19.6)]),
 ('春祭 · 邮路',[(6,22.7),(12,22),(17.6,22),(25.5,18)]),
 ('配给所 · 手推雪橇道',[(-26,8.4),(-26,13),(-30,19.9),(-37,21.1),(-43,20.8),(-48.4,18.6),(-50,13),(-48,8.4)]),
 ('回望台 · 钟匠后巷',[(29.7,-13.1),(35,-13.7),(39,-13.72)])]
# regular roads (surface layer), not abstract guide markings
paving=[
 (MAIN,[(10,67),(9.5,59),(7.6,53.2),(6,46),(6,38.6)],4.45),
 (MAIN,[(6,26.2),(6,19),(6,8),(6,.9)],5.15),
 (MAIN,[(-8.2,8.4),(38.5,8.4),(44.1,7.3)],4.95),
 (MAIN,[(-20.7,8.4),(-45,8.4),(-50.6,6.3)],4.2),
 (MAIN,[(-24,8.4),(-24,-1.72)],3.22),
 (MAIN,[(-50.6,6.3),(-51.1,-.36)],2.48),
 (MAIN,[(29.7,8),(29.7,1.4)],3.9),
 (MAIN,[(25,8.4),(25.5,17.5),(31,19),(40,19.7),(44,19.6)],3.7),
 (MAIN,[(6,22.7),(16,22),(25.5,17.5)],2.8),
 (MAIN,[(-26,8.3),(-26.3,13.3),(-30,19.9),(-37.3,21.05),(-43,20.8),(-48.4,18.6),(-50,13),(-48,8.4)],2.6),
 (MAIN,[(-2.65,21.45),(.4,21.45),(6,18)],3.1),
 (MAIN,[(-3.22,-5.7),(.42,-5.7),(1.9,-2),(1.9,5.6),(6,8.4)],2.7),
 (HIGH,[(6,-10.6),(6,-18.5)],6.1),
 (HIGH,[(5,-13.8),(20,-13.8),(29.7,-13.1),(39,-13.72)],3.46),
 (HIGH,[(29.7,-10),(29.7,-13.1)],3.98),
 (WEST,[(-24,-8.4),(-24,-12.8),(-32.45,-13.14),(-40,-13),(-48,-12),(-51.1,-10.1),(-51.1,-7.95)],3.24),
 (LOW,[(-9.05,21.45),(-10.68,19),(-10.68,12),(-10.68,3),(-11.27,-3),(-11.27,-5.7),(-10.34,-5.7)],2.78)]
plazas=[(MAIN,6,9.35,8.18),(MAIN,33.13,13.62,6.52),(MAIN,-33.6,8.3,4.7),(MAIN,6,49.45,5.45),(WEST,-32.45,-13.52,3.97),(HIGH,6,-14.25,5.38)]
def make_lots():
 lots=[]
 for i,(k,title,x,z,h) in enumerate(buildings):
  path,m=MS[k-1];op=next(o for o in m['openings'] if o['kind']=='door' and not o['floor'])
  a,_,b=op['centerBottom']
  r=[f['rect'] for f in m['footprints'] if not f['floor']]
  tip=m['files']['完整装配']['bounds'][1][2]
  doorstep={1:1.66,2:1.6,3:1.59,4:2.11,5:1.76,6:2.98,7:2.58}[k]
  lots.append(dict(id='P%02d'%(i+1),building=k,title=title,x=x,z=z,y=h+.304,front=[x+a,z+b],porch=doorstep,gateWidth=op['width'],slabs=r))
 return lots
lots=make_lots()
for j,l in enumerate(lots):
 x,z=l['front'];k=l['building'];w=3.1 if k==7 else 4.95 if k==6 else 2.11
 # door aprons end on the nearest local lane
 dest=[-14.25,8.4,8.4,-13.14,8.4,-13,8.4,8.4,-13.8,-13.74,54,21.08,19.65,22][j]
 paving.append((round(l['y']-.304,2),[(x,z),(x,dest)],w))
