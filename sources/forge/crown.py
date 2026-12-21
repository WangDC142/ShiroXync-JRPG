"""Viridian Court. The inhabited layer is suspended twelve metres above
the abandoned lower city. No unconnected upper buildings on traversable decks."""
from bower import *
from moonloom import moonloom,seedkeepers

def build():
 g=make('crown',12230,-13.49,(30.881,5.2),29.741,27.843,1.74)
 g.info['vista']=[0.,-11.107,22.71,2.694];g.info['vista_zoom']=.232
 r=g.r;high=2.283;low=0.;W=-19.687;E=19.641;A=-10.88;B=10.88;t=-6.733;b=-1.448
 # A loop across two different levels and a spur to the gardens.
 road(g,[(53.42,5.2),(32.523,5.2),(27.339,5.2),(23.366,4.3),(19.64,4.3),(10.88,4.3),(6.893,4.3),(3.091,4.98),(0.,5.23),(-4.47,4.344),(-10.88,4.344),(-19.687,4.344),(-24.747,4.344),(-29.336,6.98)],1.52)
 road(g,[(25.378,4.622),(26.085,.941),(27.628,-3.574),(25.082,-8.19),(23.54,-10.461)],1.266)
 for s in [-1,1]:
  road(g,[(6.971*s,4.32),(6.721*s,.23),(6.721*s,-7.419),(6.417*s,-9.671),(.0,-10.383)],1.463)
 road(g,[(-24.746,4.344),(-25.849,1.268),(-25.849,-7.622),(-24.584,-9.683),(-19.687,-9.683),(-10.88,-9.683),(-6.417,-9.671)],1.477)
 road(g,[(0.,5.23),(.0,10.916),(0.,15.823),(-3.85,17.411)],1.257)
 road(g,[(.0,-10.383),(0.,-11.757)],1.232)
 road(g,[(-25.06,-9.418),(-29.452,-11.711)],1.122)
 road(g,[(6.094,-9.91),(8.328,-14.224),(7.323,-17.612)],1.064)
 # Stairs and physical bridge profiles take precedence at every join.
 for x in [-25.849,-6.721,6.721]:
  with palette(g,wood='silkwood',oak='bark',basalt='bark'):
   stepway(g,'Lattice',x,t,b,3.544,0.,high,True)
 vine_span(g,'Orchid',B,E,0.,4.3,3.784,.473)
 vine_span(g,'Cicada',W,A,0.,4.344,3.734,.395)
 vine_span(g,'Moon',W,A,high,-9.683,3.603,.43)
 vine_span(g,'Approach',30.74,50.649,0.,5.2,4.294,.536)
 # Extend the eastern approach past the hand-over point, without allowing a step into the void.
 g.info['floors'][-1][2]=33.23
 g.info['floors'][-1][-1]['sag']=.536*((33.23-30.74)/(50.649-30.74))**2
 g.info['floors'][-1][5]=-.536*4*((33.23-30.74)/(50.649-30.74))*(1-(33.23-30.74)/(50.649-30.74))
 gallery(g,'GateWard',(E,-14.196,30.74,11.72),0.,[('E',5.2,4.294),('W',4.3,3.784)])
 gallery(g,'Market',(A,b,B,9.485),low,[('E',4.3,3.784),('W',4.344,3.734),('N',-6.721,3.63),('N',6.721,3.63),('S',0.,3.812)])
 gallery(g,'SunCourt',(A,-20.282,B,t),high,[('S',-6.721,3.63),('S',6.721,3.63),('W',-9.683,3.603)])
 gallery(g,'WestRow',(-32.187,b,W,10.582),low,[('E',4.344,3.734),('N',-25.849,3.621)])
 gallery(g,'Silkwalk',(-32.187,-18.793,W,t),high,[('S',-25.849,3.621),('E',-9.683,3.603)])
 gallery(g,'Nursery',(-6.323,13.841,6.323,20.196),low,[('N',0.,3.822)],True)
 gallery(g,'SeedlingLink',(-1.899,9.485,1.899,13.841),low,[('N',0.,3.85),('S',0.,3.85)],False)
 # Anchor tree and spoke roots behind the dais.
 for j,(x,z,w,h) in enumerate([(-34.5,-16.483,3.04,37.693),(-15.211,-20.892,3.67,35.886),(-.754,-26.783,5.544,52.387),(14.171,-18.744,3.716,36.273),(31.211,-18.93,3.796,34.233),(-40.477,-2.784,3.583,35.586),(40.358,-7.816,2.74,36.13)]):
  titan(g,'Main'+str(j),x,-12.57,z,w,h,False,r.uniform(-.84,.31),True,j in (0,1,3,5))
 for x,z,radius,y,base in [(-34.5,-16.483,4.592,14.717,-7.156),(14.167,-18.74,4.858,14.764,-9.325),(31.2,-18.93,5.106,14.54,-9.33)]:
  helix(g,x,0.,z,radius,y,1.311,base)
 # Each landmark is built on its own structural deck.
 roundhouse(g,'Dew_Palace',0.,high,-16.397,3.856,True,True,.0,2)
 moonloom(g,-25.74,high,-15.094)
 roundhouse(g,'Nightbloom',24.224,0.,-11.258,2.716,True,False,.127,1)
 seedkeepers(g,22.958,0.,-2.83)
 roundhouse(g,'OrchidCourt',-28.948,.0,1.493,2.286,True,False,.097,1)
 veil(g,'Dyery',-21.967,0.,.222,3.476,2.274)
 veil(g,'Grafting',-8.721,0.,7.492,3.234,2.041)
 veil(g,'Cloth',28.193,0.,10.151,3.54,2.057)
 waterheart(g,'Font',0.,0.,1.042,1.285)
 petal_inlay(g,.0,.0,1.042,3.308)
 petal_inlay(g,.0,high,-9.967,2.436)
 petal_inlay(g,-23.73,high,-9.752,2.261)
 petal_inlay(g,25.061,.0,4.311,2.661)
 # Chased brass and jewel lanterns lead all the way to the palace.
 for i,(x,y,z) in enumerate([(29.931,low,2.637),(29.931,low,7.812),(20.432,low,1.925),(20.432,low,6.71),(9.642,low,1.859),(9.642,low,6.874),(-9.642,low,1.743),(-20.416,low,1.79),(-20.416,low,6.862),(-28.01,low,-.794),(-23.641,low,-.751),(-23.597,high,-7.329),(-28.054,high,-7.482),(-20.465,high,-12.182),(-9.775,high,-12.427),(4.558,high,-7.641),(-4.558,high,-7.641),(4.59,low,-.733),(-4.59,low,-.733),(-2.47,low,8.813),(2.47,low,8.813),(-2.411,low,14.653),(2.411,low,14.681)]):budlight(g,str(i),x,y,z,2.34 if i%2 else 2.012)
 with g.group('Court_Furniture',folder='Guilds',double=True):
  with palette(g,oak='bark',wood='silkwood'):
   bench(g,-4.872,0.,7.759,-.044)
   bench(g,5.377,0.,7.719,.051)
   bench(g,28.063,0.,-6.142,.017)
   bench(g,-28.095,0.,8.99,.013)
  for x,y,z in [(-30.973,high,-7.96),(-21.048,high,-17.48),(4.523,high,-18.31),(-9.351,high,-17.944),(-30.816,0.,6.427),(20.822,0.,10.524),(29.391,0.,-2.346)]:
   rock(g,x,y-.062,z,.725,.367,.629,'93a06c',layers=2,mat='rootfire',moss=0.,block=True)
   for j in range(7):plant(g,x+r.uniform(-.58,.61),y+.08,z+r.uniform(-.51,.57),r.uniform(.751,1.559),'green')
  for x,y,z in [(28.387,0.,2.997),(-22.921,0.,6.995),(3.976,high,-13.533)]:
   g.pole((x,y,z),(x,y+2.916,z),.123,.091,'silkwood','9a8249')
   g.beam((x-.552,y+2.763,z),(x+.554,y+2.763,z),.057,.067,'metal','d5b060')
   g.card('leafflag',x,y+1.092,z+.116,1.056,1.759)
   g.block(x,z,.254,.261)
 for x,y,z,size,col in [(-7.96,high,-15.146,1.961,'ec8caf'),(6.121,high,-15.879,1.471,'c5a7ed'),(-21.066,high,-14.42,1.634,'e8b4cb'),(21.572,0.,8.75,2.144,'ed93c1'),(28.89,0.,-11.371,1.805,'96a7f3'),(-5.133,0.,15.783,1.587,'beb6f3'),(4.628,0.,15.964,1.434,'ec8aac'),(2.33,0.,18.727,1.687,'ffafba'),(-30.822,0.,7.86,1.28,'e695ac')]:
  bloom(g,x,y,z,size,col,True)
 # The city below. Distant roofs are seen through the bridges and between the courts.
 field(g,'Drowned_City',-86.7,-84.,85.,66.,-12.88,'duff',False,2.056,'609677',rough=.36,base=2.)
 for j,(x,z,w) in enumerate([(-13.084,-4.512,2.361),(15.446,-6.213,3.531),(-35.43,7.627,2.865),(13.02,12.21,3.523),(-13.47,13.347,3.786),(-3.322,23.354,2.926),(3.347,-28.336,2.967),(23.728,19.24,3.418),(-26.517,20.892,3.55)]):
  roundhouse(g,'OldQuarter'+str(j),x,-12.621,z,w,False,False,r.uniform(-.37,.39),j%3,True)
 for i in range(17):
  x=-62.+i*7.824
  titan(g,'Horizon'+str(i),x,-12.79,r.uniform(-44.1,-31.8),r.uniform(2.,4.789),r.uniform(26.473,44.62),False,.135,False,False,False)
 forest(g,'FarWilds',(-64.,-63.3,64.,-23.45),-12.826,252,'green',(14.7,27.413),(),False,0.,2.38)
 forest(g,'Groundcover',(-52.,-23.761,50.854,43.663),-13.068,413,'green',(5.676,10.274),(),False,.0,2.122)
 with g.group('OrchidScreens',folder='Flora',double=True,noshadow=True):
  for j in range(78):
   x=r.uniform(-54.,54.);z=r.uniform(-26.67,35.458)
   if g.closest(x,z)<4.101 or any(a-1.57<x<c+1.57 and b-1.6<z<d+1.86 for a,b,c,d,h in g.info['decks']):continue
   h=r.uniform(-3.84,-1.961);w=r.uniform(3.87,7.942)
   g.pole((x,-13.,z),(x+.231,h+.43,z),w*.122,w*.05,'bark','72956c')
   crest(g,x,h,z,w,'9ad2a0',True)
 from canopytrim import finish
 finish(g)
 gate(g,'root',32.48,-.172,5.2,'E',3.72,False)
 person(g,'crown_scout','guard','树梢哨卫 · 枝尺',27.349,3.364,0.,['啊，你是沿着旧道爬上来的？昨夜那条路还差一根藤桥才通。','我在桥头系了金线，明天就知道它又长了多远。'])
 person(g,'crown_morn','pilot','晚香居 · 弥夏',23.341,-7.783,0.,'住在上层的人，夜里都把床脚系在梁上。你睡前也记得系好。',action='shelter')
 person(g,'crown_raindrop','weaver','育种师 · 晴苔',-2.745,16.576,0.,['这朵花一天就长到了我肩膀那么高。','再过两天，这里能住下三户人家。再过十天，我们又得搬走。'])
 person(g,'crown_spindle','ceramist','染丝人 · 露罗',-21.831,1.548,0.,'树液能染出六种绿色。还有一种银色，只有你把丝线放到月光下才看得见。',action='trade')
 person(g,'crown_child','child','风芽',-3.566,3.41,0.,'你从地上来的吗？那里的雨是往下落，还是顺着树干往上爬？',scale=1.286)
 person(g,'crown_tale','scholar','记年人 · 望叶',-3.421,-10.976,high,['过去每逢丰年，我们在母树上刻一道痕。','如今我得每天刻一次。上个月的那些刻痕，已经被新皮盖过去了。'])
 person(g,'crown_flax','keeper','寻家人 · 夏栎',-26.859,-10.843,high,['南面旧织坊的窗还留着一盏灯。别怕，灯下已经没有人了。','我只是怕那些离家太久的人，回来时找不到路。'])
 visit(g,'crown_shuttle','post',-27.083,high,-12.569,'月织工房',['银梭不见人推，自己沿着经纬来回穿行。','织机旁的木牌记着每一匹布的去处。最近三匹写的都是「藤桥，修补用」。'])
 visit(g,'crown_baskets','post',24.219,0.,-.976,'悬种库',['不让一粒种子沾到泥土。','上回遗落的半颗果核，一夜之间就撑破了整座仓房。'])
 visit(g,'crown_dawn','shrine',0.,0.,2.301,'露水钟',['露水凝成的钟舌还在生长。钟声沿着树液，传往十几处不同的枝梢。'],'ring')
 visit(g,'crown_palace','post',.0,high,-11.97,'繁枝议院',['树皮上钉着第二十七张迁居告示。','「请各户天黑前带齐灯盏，沿西面的藤桥，迁入高处的新庭院。」'])
 visit(g,'crown_stargazer','view',.16,0.,19.681,'旧城区',['树叶的缝隙下，能看见一排瓦顶。曾经的街道已变成横卧的树根。'])
 stash(g,'crown_drop',7.462,high,-17.736,'初生露珠',101)
 stash(g,'crown_cord',-30.386,high,-11.931,'绕月长丝',84)
 stash(g,'crown_graft',23.58,0.,10.67,'翡翠接枝刀',71)
 point(g,'crown_court','繁枝议院',.0,-16.013,high,'point',0,-36)
 point(g,'crown_inn','晚香居',24.26,-11.47,0.,'inn')
 point(g,'crown_loom','月织工房',-25.743,-15.492,high)
 point(g,'crown_bins','悬种库',22.954,-2.832,.0,'point',-17,-28)
 point(g,'crown_market','露水钟',.0,1.08)
 point(g,'crown_seed','花托苗圃',.0,16.22,0.,'point',0,32)
 check(g)
if __name__=='__main__':build()
