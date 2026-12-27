"""Tideline, last of three sea defences. The high defile and the lake shore meet here."""
from maritime import *
def sea_gate(g,x,y,z):
 with g.at(x,y,z),g.group('StormGate_Piers',folder='Floodworks',double=True):
  for s in [-1,1]:
   edge=s*3.315
   g.box(0,.772,edge,2.16,6.72,1.7,'granite','acb5b1')
   g.block(0,edge,2.267,1.826)
   for h in [-.063,1.103,3.797,4.175]:
    g.box(0,h,edge,2.394,.213,1.926,'ivory','ccc6b7')
   g.box(0,4.597,edge,.829,.911,.914,'rivets','847962')
   g.card('cog',0,3.929,edge+.608,1.529,1.533)
   g.card('pressure',0,4.206,edge+.626,.806,.806)
   g.card('sailflag',-.839,1.264,edge+.962,.723,1.46)
   if s==1:g.card('buoy',.296,.671,edge+.993,.927,.927)
   for k in [-1,1]:
    g.box(k*.788,2.077,edge+.929,.107,4.071,.107,'copper','c8995d')
    g.beam((k*.973,4.422,edge),(k*.973,5.971,0),.218,.204,'rivets','a49b7f')
   g.cylinder(0,4.992,edge,.133,1.661,'rivets','82775d',sides=8)
   g.card('lamp',0,6.184,edge+.198,.631,.952)
   g.glow(0,6.593,edge+.327,3.371,1.44)
  g.box(0,4.442,0,2.164,.374,6.922,'rivets','b6ab98',bottom=True)
  for s in [-1,1]:
   g.beam((s*1.071,4.623,-3.43),(s*1.071,4.623,3.43),.146,.226,'metal','c79455')
   g.beam((s*1.071,5.56,-3.43),(s*1.071,5.56,3.43),.093,.153,'metal','c79455')
   for j in range(8):
    g.box(s*1.081,5.022,-3.36+.958*j,.053,1.03,.079,'copper','b69361')
def build():
 g=make('levee',50576,0.,(30.82,10.26),28.13,27.23,-2.71);r=g.r;H=1.84;T=3.89
 water_sheet(g,'Sound',-116,-98,125,72,0,size=1.644)
 road(g,[(-45,7.8),(-27.1,7.8),(-18.2,7.39),(-11,8.03),(-.78,8.03),(3.21,7.885),(9.71,8.674),(16.29,10.3),(23.,9.161),(31.4,10.214),(39.6,10.103)],1.841)
 road(g,[(4.231,8.387),(5.1,4.676),(4.564,-1.763),(4.488,-6.56),(8.531,-10.279),(15.588,-12.34),(19.361,-15.77),(23.76,-16.18),(27.21,-14.22),(32.31,-13.48),(38.3,-13.5)],1.518)
 road(g,[(-21.936,7.69),(-22.121,1.61),(-23.71,-3.36),(-22.926,-7.319),(-17.219,-10.196),(-10.901,-10.15),(-3.61,-10.19),(4.87,-9.146),(9.,-10.561)],1.291)
 road(g,[(17.46,10.1),(19.54,15.966),(24.11,17.658),(27.83,16.423)],1.151)
 road(g,[(17.22,-14.42),(24.5,-9.41),(28.125,-8.447)],1.053)
 stepway(g,'NorthBank',4.539,-6.54,-1.17,3.463,H,T)
 stepway(g,'SeaWall',-23.395,-7.17,-2.46,3.301,H,T,True)
 arch_bridge(g,-12.08,-1.84,H,8.03,4.189,.434,2.34,'LastSpillway')
 timber_bridge(g,-13.61,-3.81,-10.19,3.134,T,.708,'Hoist',True)
 for name,rect,y,mat,nav in [
  ('Embankment',(-74.,2.34,-12.08,13.35),H,'seapath',(-33.,2.34,-12.08,13.35)),('Bypass',(-28.16,-2.46,-18.471,2.34),H,'seapath',True),('CraneYard',(-28.94,-14.512,-13.61,-7.17),T,'seapath',True),
  ('Lockhouse',(-1.84,1.12,13.58,14.013),H,'seapath',True),('Flume',(.73,-1.17,9.24,1.12),H,'seapath',True),
  ('Reach',(13.58,1.12,42.4,24.683),H,'trail',(13.58,1.12,33.16,21.758)),('Haul',(-3.81,-17.03,11.43,-6.54),T,'pinepath',True),('HighShelf',(11.43,-28.62,38.321,-6.54),T,'pinepath',(11.43,-21.767,32.8,-6.54))]:
  patch(g,name,rect,y,mat,'bbbdb2' if mat=='seapath' else 'cec6b6',y+2.14,'wall' if mat=='seapath' else 'schist',nav)
  if mat!='seapath':scatter_bank(g,rect,y,526,'sea',.03)
 sea_gate(g,-18.151,H,7.634)
 davit(g,-16.132,T,-8.457,-1)
 floodmarks(g,-1.465,H,11.572)
 with g.group('Breakwater_Valve',folder='Floodworks'):
  for sx in [-11.5,-1.733]:
   g.box(sx,1.273,3.919,1.422,4.947,1.39,'ivory','b5b6af')
   g.box(sx,3.61,3.919,1.768,.289,1.741,'granite','a9a8a1')
   g.card('cog',sx,2.96,4.913,1.649,1.631)
   g.card('pressure',sx,3.451,4.967,.637,.632)
  for i in range(6):
   g.box(-6.57,.182+i*.459,3.916,9.741,.431,.494,'hull','9b9187')
   for sx in [-9.54,-6.54,-3.54]:g.box(sx,1.237,4.26,.208,3.28,.174,'metal','ae8c59')
  for sx in [-11.54,-1.716]:g.cylinder(sx,2.281,3.86,.094,2.518,'copper',BRASS,sides=7)
  pipe(g,[(-11.51,4.424,3.811),(-10.76,4.998,3.811),(-2.609,4.998,3.811),(-1.683,4.356,3.811)],.138)
  for a,b,c,d,y in [(-57,2.66,-28.318,2.66,H),(-18.24,2.662,-12.43,2.662,H),(-58.,13.014,-12.49,13.014,H),(-12.424,2.755,-12.424,5.731,H),(-12.45,10.458,-12.45,12.978,H),(-1.572,10.516,-1.572,13.692,H),(-1.429,13.71,13.387,13.71,H),(-28.61,-7.452,-25.48,-7.452,T),(-21.38,-7.451,-14.1,-7.451,T),(-3.427,-6.826,2.58,-6.826,T),(6.563,-6.826,15.41,-6.826,T),(10.189,1.426,21.134,1.426,H)]:
   fence(g,a,b,c,d,y,.772,'rope')
  for x,y,z in [(-28.28,H,5.44),(-26.316,H,11.162),(-12.645,H,5.613),(-12.64,H,10.493),(-1.126,H,5.622),(3.41,H,12.617),(2.199,H,-.828),(6.711,H,-.795),(-26.05,H,-2.24),(-20.762,H,-2.26),(11.468,T,-13.214)]:
   sea_light(g,x,y,z)
  for x in [2.2,6.97]:g.card('buoy',x,H+.152,13.861,.756,.755)
  signpost(g,7.64,H,5.716,-.08)
  for x,z in [(-22.53,11.63),(-20.48,11.46),(-15.,3.891),(1.41,2.569)]:barrel(g,x,H,z,1.,True)
 # The first two failed breakwaters and their storm-broken signal masts are still visible.
 for z in [-19.4,18.741]:
  with g.group('Abandoned_Seawall',folder='Floodworks'):
   for i in range(14):
    x=-44.722+i*3.734
    if i in [3,4,9,11]:continue
    h=r.uniform(.196,.923)
    g.box(x,h*.5-.68,z,3.891,h+1.36,2.13,'granite','a5bcb8')
    g.box(x,h,z,3.91,.183,2.29,'ivory','babbb4')
    if i%3==1:sea_light(g,x,h,z,False,False)
    for s in [-1,1]:
     rock(g,x+s*1.24,-.475,z+1.171,1.11,r.uniform(.89,1.72),.886,'82979a',moss=.21)
     g.info['mirrors'].append([x+s*1.11,.042,z+1.53,.73])
 for x,z in [(15.71,2.46),(24.13,1.641),(19.232,-8.52),(29.87,-16.81)]:grove(g,'SaltWind',[(x,H if z>0 else T,z,5.26,'bentpine')],'sea')
 rural(g,'HighMarsh',(11.9,-21.63,32.43,-7.33),T,'sea',18,1.29,[(28.,-8.7,2.7),(30.3,-11.6,4.91),(25.1,-12.67,3.16)],heights=(3.11,6.18))
 rural(g,'LowMarsh',(15.,2.12,32.72,20.41),H,'sea',12,1.729,[(27.74,16.4,3.17)],heights=(2.63,4.84))
 for seg,top in [((13.52,1.12,36.24,1.12),H),((13.62,13.92,13.62,23.34),H),((14.,-6.54,35.,-6.54),T),((-28.72,-14.52,-13.61,-14.52),T)]:shore(g,seg,0.,top,.35,[],1.45,'sea')
 for seg,top,keep in [((13.62,21.79,33.14,21.79),H,[]),((33.79,1.12,33.89,21.18),H,[(33.71,10.262,3.66)]),((11.593,-21.9,33.27,-21.9),T,[]),((33.19,-21.24,33.3,-6.876),T,[(33.27,-13.48,3.45)])]:border(g,seg,top,'sea',keep,1.361)
 backdrop(g,'sea',-4.122,-38.4,29.,-49.,41.,side=False)
 steamer(g,-37.8,0,-6.86,.197,.936)
 travelboat(g,5.47,.014,16.35,.086,1.17)
 from marinework import pumpset,rainshade
 # Place emergency fittings along walls, leaving the spillway crossing unobstructed.
 pumpset(g,9.971,H,12.738)
 rainshade(g,-25.04,H,4.122,4.626,2.011,'558886',-.049,False)
 harbormaster(g,'LockOffice',-40.61,H,4.22,5.84,3.24,3.52,1,False)
 harbormaster(g,'WatchPort',-49.1,H,4.28,5.238,3.42,4.14,0,False)
 with g.group('Western_Floodline',folder='Floodworks',double=True):
  for xx in [-49.35,-43.7,-38.05,-32.71]:
   for z in [5.991,9.744]:
    g.box(xx,H+.426,z,.467,.941,.527,'granite','9ca6a3')
    g.box(xx,H+.889,z,.59,.163,.641,'ivory','cdbb96')
    if xx>-34.:g.block(xx,z,.478,.521)
    else:g.beam((xx,H+.672,z),(xx+5.486,H+.672,z),.138,.119,'metal','9f957f')
  for x,z,u,v in [(-28.64,-14.181,-14.068,-14.181),(-28.603,-14.087,-28.603,-7.622),(-13.891,-14.043,-13.891,-12.023)]:fence(g,x,z,u,v,T,.94,'rope')
  for xx,zz in [(-28.328,-13.784),(-15.366,-13.785)]:
   sea_light(g,xx,T,zz)
  for xx in [-4.46,-2.697]:
   xx-=17.99
   g.box(xx,T+.508,-13.67,1.349,1.086,.857,'rivets','7c8991')
   g.block(xx,-13.67,1.36,.896)
   g.card('pressure',xx,T+.374,-13.137,.481,.514)
   pipe(g,[(xx,T+.744,-13.621),(xx,T+1.572,-13.621),(xx,T+1.572,-14.97),(xx,-.423,-14.97)],.098)
 gate(g,'port',-32.43,H,7.89,'W',3.681)
 gate(g,'col',32.31,T,-13.48,'E',3.419)
 gate(g,'lake',32.626,H,10.234,'E',3.612)
 person(g,'levee_oiler','burgher','闸工 · 小简',1.276,10.827,H,'你站的是第三道防线。往海里再看两排石头，那儿原来能并行六辆马车。')
 visit(g,'levee_cross','post',7.673,H,5.716,'退潮路线','往西过闸就是白帆港。东边的低路回镜湖乡。北上高坡，再往东走通往北境山口。')
 visit(g,'levee_bar','stone',-18.842,H,5.448,'闭闸记录','最后一行写着「已尽力」。墨水被雨冲淡了，依然看得出落笔时用了很大的力气。')
 stash(g,'levee_key',-27.46,T,-12.457,'第三防线的钥匙',73)
 stash(g,'levee_tin',27.631,H,16.738,'防水锡盒',67)
 foe(g,'levee_fang','mantis','噬铁潮螳',24.139,T,-10.391,1.678,['mantis','jelly'],'半只钢钳卡在排水沟里。潮水一涨，另一只突然挥了过来。',83)
 point(g,'levee_lift','旧起重机',-16.18,-8.49,T,'mill')
 point(g,'levee_wall','第三道闸',-18.173,7.413,H)
 point(g,'levee_plate','分水台',4.992,7.13,H)
 check(g)
if __name__=='__main__':build()
