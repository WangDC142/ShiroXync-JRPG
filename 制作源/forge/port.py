"""Whitesail. The last four dry neighbourhoods are joined by boat, not a teleport."""
from marinework import *
from signal_quay import harbour_signal,old_quarter,flooded_roof,roof_hostel
def build():
 g=make('port',28241,0.,(29.71,8.39),28.46,27.67,2.64);r=g.r;H=2.16
 g.info.update(sea=[-33.67,-21.72,33.83,22.27],vista=[-13.84,-12.5,13.63,5.97],vista_zoom=.451,tide=6.42)
 water_sheet(g,'Estuary',-106,-92,106,77,0,size=1.473)
 # The east pier is connected to the emergency roof bridge. Both lie above the old third dyke.
 waterhouse(g,'HighBreakwater',20.48,2.1,50.2,14.51,H,True,-6.42,1)
 g.info['floors'][-1][2]=33.134
 waterhouse(g,'OldExchange',-6.48,3.49,15.19,8.64,H)
 waterhouse(g,'Pilots',-29.64,-4.78,11.87,11.61,H,True,-6.42,1)
 waterhouse(g,'Watch',-20.66,-23.83,16.05,12.9,H)
 g.info['floors'][-1][1]=-21.52
 waterhouse(g,'Quartermaster',9.97,-21.42,17.31,11.04,H,True,-6.42,1)
 timber_bridge(g,8.71,20.48,8.436,3.596,H,.312,'Rooftop',True)
 # The low bridge is closed to boats by a visible apron of tide-stained netting.
 sea_block(g,(8.622,6.712,20.53,10.237))
 with g.group('Net_Fenders',folder='Quays'):
  for j in range(9):
   x=mix(9.3,19.97,j/8.);z=10.117
   g.cylinder(x,-.56,z,.122,2.368,'cedar','795d41',sides=7)
   g.cylinder(x,1.19,z,.145,.296,'canvas','b79c6d',sides=7)
   if j%3==0:g.card('buoy',x,.384,z+.136,.637,.632)
   if j<8:
    for hh in [.653,1.398]:g.beam((x,hh,z),(x+1.337,hh,z),.073,.073,'canvas','ac926a')
  for s in [-1,1]:g.beam((8.64,1.55,8.43+s*1.37),(20.62,1.55,8.43+s*1.37),.274,.261,'oak','a38462')
 road(g,[(42.,8.33),(31.61,8.3),(26.18,8.77),(21.26,8.41),(8.23,8.42),(2.13,8.87),(.21,10.22),(.23,12.19)],1.793)
 road(g,[(-5.65,10.22),(1.19,9.84),(7.13,10.19)],1.1)
 road(g,[(-23.33,6.72),(-23.38,2.72),(-25.81,1.653),(-28.24,1.16)],1.136)
 road(g,[(-12.3,-10.964),(-12.89,-13.434),(-17.63,-14.8)],1.233)
 road(g,[(17.29,-10.38),(17.91,-13.53),(22.46,-14.05),(25.29,-12.783)],1.196)
 # Four separate moorings with unique safe water spawns. The three outer roofs have no dry route.
 quay(g,'port_west','交易所浮桥',.238,12.13,H)
 quay(g,'port_sail','引航人街',-23.418,6.83,H)
 quay(g,'port_beacon','灯塔台地',-12.469,-10.93,H)
 quay(g,'port_crane','船坞上层',17.203,-10.38,H)
 patrol(g)
 lighthouse(g,-13.49,H,-17.962)
 harbour_signal(g,27.5,H,4.387)
 g.info['outlooks']=[[27.19,8.55,9.36,2.94,.272,5.74,13.931]]
 sailors_hall(g,-25.603,H,-1.946)
 harbormaster(g,'DryLoft',14.119,H,-17.86,6.059,4.973,4.844,1)
 harbormaster(g,'Owner',22.739,H,-17.88,6.37,4.866,5.427,0)
 roof_hostel(g,-2.552,H,5.441)
 davit(g,21.69,H,4.177,-1)
 davit(g,-18.83,H,-12.362,-1)
 davit(g,26.08,H,-11.864,1)
 floodmarks(g,7.61,H,12.21)
 village_goods(g,[(21.49,H,13.973,-.033),(-6.812,H,-18.2,.043),(11.27,H,-12.53,.083)])
 wet_quays(g,H)
 with g.group('Emergency_Quays',folder='Quays',double=True):
  for x,z,u,v in [(-5.79,11.926,-1.728,11.926),(2.32,11.928,7.132,11.928),(-6.236,4.19,-6.236,10.434),(8.475,3.689,8.475,6.264),(4.08,3.692,8.37,3.692),(-29.37,-4.42,-29.37,6.56),(-29.314,6.586,-25.47,6.586),(-21.438,6.585,-18.02,6.585),(-18.03,6.46,-18.03,-4.2),(-20.225,-11.18,-14.448,-11.18),(-10.471,-11.18,-4.899,-11.18),(10.211,-10.654,15.168,-10.654),(19.171,-10.654,25.98,-10.654),(27.044,-11.21,27.044,-21.01),(20.771,10.55,20.771,16.353),(20.74,16.37,64.,16.37),(20.75,2.365,64.,2.365)]:
   fence(g,x,z,u,v,H,.838,'rope')
  for x,z in [(21.127,6.17),(21.18,10.832),(8.18,6.37),(8.,10.784),(-5.849,11.432),(-28.893,5.963),(-18.747,5.892),(-8.562,-11.805),(-16.416,-11.67),(10.671,-11.06),(21.661,-11.121),(31.034,6.683),(31.14,10.435)]:
   sea_light(g,x,H,z)
  for xx,zz in [(-4.443,11.723),(-21.012,6.541),(21.962,16.431),(23.318,-10.718),(-16.774,-11.271)]:
   g.card('buoy',xx,H+.072,zz+.072,.766,.754)
  for xx,zz,ss in [(1.682,5.151,.77),(23.459,3.744,1.13),(22.416,13.845,.914),(-19.115,.466,.904),(24.061,-11.911,.916)]:barrel(g,xx,H,zz,ss,True)
  for xx,zz in [(.59,3.848),(7.868,4.095),(-28.814,-4.261),(-18.709,-4.088)]:
   g.cylinder(xx,H,zz,.091,3.76,'oak','9e7554',sides=8);g.block(xx,zz,.203,.203)
  for xx,uu,zz in [(.59,7.868,3.91),(-28.814,-18.709,-4.1)]:
   for k in range(24):
    def p(t):return (mix(xx,uu,t),H+3.644-.813*sin(pi*t),zz+.104*sin(2*t*pi))
    g.beam(p(k/24),p((k+1)/24),.034,.041,'canvas','a98b69')
    if k%4==1:
     a,b,c=p(k/24);g.card('sailflag',a,b-.879,c,.55,.871)
 # Truncated buildings, lifting hooks and water stains establish that the navigable canals were once streets.
 for i,(x,z,width,depth,h) in enumerate([(-5.63,-6.94,5.881,5.145,.566),(6.813,-2.251,4.874,3.43,.426),(-30.26,-16.36,6.041,4.341,.927),(25.071,-4.746,6.33,4.376,.375),(-17.779,10.43,4.645,3.966,.579),(18.41,13.627,4.137,3.731,.458)]):
  waterhouse(g,'Drowned'+str(i),x,z,width,depth,h,False,-6.42,i%2)
  flooded_roof(g,x+width*.5,h,z+depth*.5,width,depth,i)
 # Unreachable maritime skyline recedes into the weather. The harbour mouth stays open behind the signal chain.
 for k in range(2):
  for j in range(12):
   x=-48.5+j*8.137+r.uniform(-1.,1.052);z=-31.785-k*8.669+r.uniform(-1.16,1.09)
   if -23.<x<-7.23 and not k:continue
   y=r.uniform(-4.72,-2.47);w=r.uniform(5.216,7.338);d=r.uniform(4.114,5.067);h=r.uniform(5.101,8.713)
   if j in ((0,3,7,10) if k==0 else (1,3,6,9,11)):
    harbormaster(g,'Submerged',x,y,z,w,d,h,j%3,False)
   else:
    old_quarter(g,x,y,z,w,d,h,((j*3+(1 if k else 0))%5),.114*sin(j*1.767+k*3.71))
 for i,z in enumerate([1.84,12.76,-11.49]):
  old_quarter(g,-41.31,-3.675,z,7.42,5.513,6.607,([4,2,0][i]),-.068+.113*i)
 steamer(g,-41.08,0.,-21.48,-.176,1.19)
 steamer(g,39.78,0,-12.68,1.31,.96)
 steamer(g,10.11,0,30.22,.037,.838)
 travelboat(g,-25.11,0,27.,.15,1.498)
 with g.group('TideLine',folder='Waterworks',double=True):
  for a,b,c,d in [(-34.341,-22.7,-34.341,22.87),(-34.34,22.87,34.64,22.87),(-34.34,-22.611,-20.67,-22.611),(-4.27,-22.61,33.879,-22.61),(34.62,-22.61,34.62,1.764),(34.62,16.92,34.62,22.86)]:
   count=max(1,round(hypot(c-a,d-b)/3.75))
   for i in range(count+1):
    t=i/count;xx=mix(a,c,t);zz=mix(b,d,t)
    g.cylinder(xx,-1.087,zz,.151,1.536,'oak','8c7158',sides=8)
    g.ball(xx,.348,zz,.317,'canvas','ea583e' if i%2==0 else 'dfd9ac',8,1.11)
    if i==count:continue
    g.beam((xx,.242,zz),(mix(a,c,(i+1)/count),.242,mix(b,d,(i+1)/count)),.082,.094,'canvas','b29567')
 # Dry emergency road recedes between the last two shipyards and the old sea wall.
 harbormaster(g,'UpperMirrors',43.32,H,4.036,6.31,3.23,3.193,1,False)
 harbormaster(g,'TideRecord',51.45,H,3.971,5.89,3.241,4.351,2,False)
 davit(g,41.7,H,14.972,-1)
 gate(g,'levee',32.49,H,8.331,'E',3.612,False,'沿旧堤回到海岸？')
 person(g,'port_old','sailor','卸货工 · 汀',4.41,10.28,H,['雨下了四百零七天。脚底这片瓦，以前可是交易所的屋顶。','去蓝旗下面借条船吧。往西北是引航人街，再往北是旧灯塔。'])
 person(g,'port_grand','pilot','引航员 · 艾珠',-23.87,1.85,H,['要是从舷窗往下看，兴许还能看见我家二楼的吊灯。','壁炉早就没用了。我把炉门拆下来，给孩子们挡雨。'])
 person(g,'port_kid','child','南南',-26.45,4.334,H,'以前我们跳房子。现在连着跳四条小船，就能到对面了。','left',1.247)
 person(g,'port_lamp','scholar','守塔人 · 里恩',-11.521,-14.038,H,['灯塔下的水深六米四。老航道全废了，新的浮标用的是红白两色。','昨晚我看到远处有人打灯。一个长闪，两个短闪，是返家的信号。'])
 person(g,'port_steam','miller','修船师 · 斯托',19.13,-12.374,H,'这批蒸汽泵只能保住船坞。等海堤那边的信号，才能把旧城的水往外抽。')
 person(g,'port_supplies','trader','避雨的船商',31.096,5.557,H,'药囊外裹了三层桐油布。放在船底也不会湿。','front',1.6,'trade')
 visit(g,'port_flags','stone',27.5,H,6.89,'港务信号所',['红球升起，旧港封航。白球升起，派船去接人。','两只信号球已经一道挂了四个月。下方的登记簿上，全是屋顶的地址。'])
 visit(g,'port_hall_memorial','stone',-25.6,H,.51,'倒船会馆','船底朝着天空，龙骨成了会馆的正梁。横梁上刻着七十三个姓氏，每一个都来自旧港里的一艘船。')
 visit(g,'port_pressure','stone',31.327,H,14.123,'三号排水泵','一枚旧怀表被塞进了压力表的外壳。表底刻着「别忘了回家」。')
 visit(g,'port_depth','stone',7.721,H,11.798,'第三道水尺','原街面以下的刻痕已经消失。铜牌指向水下六米四十二，背面还钉着一把门钥匙。')
 visit(g,'port_inn','inn',-2.54,H,7.951,'屋顶旅舍','洪水那夜，人们把渡轮的上层客舱吊到了屋顶。舱里刚换过干床单，隔着铁皮听雨，也许能睡个好觉。','shelter')
 visit(g,'port_fresnel','stone',-13.49,H,-14.872,'守望者灯塔','烧灯人的值夜簿已经换到第三本。整整一年，每天的天气都只有同一个字。')
 stash(g,'port_glass',-6.61,H,-13.583,'灯塔棱镜',128)
 stash(g,'port_anchor',-28.387,H,3.16,'旧港锚章',94)
 stash(g,'port_coal',24.912,H,-12.953,'蒸汽艇铭牌',96)
 point(g,'port_lights','白帆灯塔',-13.42,-17.85,H,'point',0,-30)
 point(g,'port_hall','旧交易所',-2.579,5.27,H,'point',-12,-40)
 point(g,'port_flood','沉没街区',-1.7,-3.41,0,'water',-4,-11)
 point(g,'port_steam','蒸汽船坞',19.,-17.84,H,'mill')
 check(g)
if __name__=='__main__':build()
