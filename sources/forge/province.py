"""Land survey and shared craft for the western provinces. World metres, north is -Z."""
from crossings import *
from contextlib import contextmanager
AREAS={
 'town':('风铃渡','镜湖乡 · 南岸',0),'passage':('望雁古道','镜湖乡 · 雁归山',0),
 'fen':('芦湾水径·西','镜湖乡 · 柳岸与芦滩',1),'estuary':('芦湾水径·东','镜湖乡 · 外湖渡口',1),'lake':('镜湖乡·南','镜湖乡 · 南半岛',2),'chimes':('镜湖乡·北','镜湖乡 · 北半岛 · 千铃塔',2),
 'col':('北境山口','北境 · 分水岭',4),'mist':('雾松林道','北境 · 永雾',3),
 'snow':('雪钟镇','北境 · 永冬  Ⅲ',5),'levee':('潮痕海堤','西海岸 · 旧防线',6),
 'port':('白帆港','西海岸 · 永雨  Ⅳ',7),
 'downs':('风犁丘陵','金穗原 · 西丘',8),'gold':('金穗原','永秋 · 牧庄  Ⅰ',8),
 'root':('眠根幽谷','翠冠林 · 地面旧道',10),'crown':('翠冠森庭','翠冠林 · 生长异变  Ⅳ',9)}
def make(key,seed,water=-1.25,spawn=(0,12),distance=26.8,angle=25.4,yaw=2.1):
 g=World(key,seed)
 name,subt,zone=AREAS[key]
 g.info.update(title=name,subtitle=subt,climate=zone,spawn=list(spawn),camera=[distance,angle,yaw],bounds=[-34.,-22.3,34.,22.3],chart=[0.,0.,70.,46.],water=water,transits={},texts={},loot={},foes=[],crests=[],terrain=[],quays=[],boatblocks=[],no_spawn=[])
 return g

@contextmanager
def palette(g,**swap):
 old=getattr(g,'palette',{})
 g.palette={**old,**swap}
 try: yield
 finally: g.palette=old

def visit(g,key,kind,x,y,z,title,lines,action='',icon=''):
 g.info['events'].append([key,kind,x,y,z])
 g.info.setdefault('texts',{})[key]=[title,[lines] if isinstance(lines,str) else lines,action,icon]
def person(g,key,style,name,x,z,y,lines,face='front',scale=1.59,action=''):
 g.info['npcs'].append([key,style,x,z,y,scale,name,face])
 g.info['texts'][key]=[name,[lines] if isinstance(lines,str) else lines,action,'']
def stash(g,key,x,y,z,item,qty=42,a=-.15):
 chest(g,key,x,y,z,a)
 g.info['loot'][key]=[item,qty]
def foe(g,key,species,name,x,y,z,size,wave,desc,prize):
 if not (1 <= len(wave) <= 3 and wave[0]==species and len(set(wave))==len(wave) and (len(wave)==1 or not {'bear','dragon'}.intersection(wave))):
  raise ValueError('Invalid encounter roster: '+key+' '+repr(wave))
 g.info['foes'].append([key,species,x,y,z,size,wave])
 g.info.setdefault('hunt',{})[key]=[name,desc,prize]
def point(g,key,name,x,z,h=0,kind='point',dx=0,dy=-29):
 g.mark(key,name,x,z,h,kind)
 g.info.setdefault('offsets',{})[key]=[dx,dy]
def gate(g,dest,x,y,z,side='N',width=3.2,post=True,road='',offset=None,manual=False):
 key=g.key+'_to_'+dest
 name=AREAS[dest][0];dx,dz={'N':(0,-1),'S':(0,1),'W':(-1,0),'E':(1,0)}[side]
 back=1.71
 g.info.setdefault('transits',{})[key]=dict(to=dest,axis=side,width=width,at=[x,y,z],landing=[x-back*dx,z-back*dz],face={'N':0,'S':3,'W':2,'E':1}[side],manual=manual)
 visit(g,key,'exit',x,y,z,name,road or ('沿路前往'+name+'？'),'pass')
 off=offset or {'N':(0,32),'S':(0,-32),'E':(-58,-24),'W':(60,-24)}[side]
 point(g,key,name,x,z,y,'exit',*off)
 if post:
  with g.group('Waymark_'+key,folder='Roads'):
   sx=x+abs(dz)*(width*.5+.27);sz=z+abs(dx)*(width*.5+.16)
   signpost(g,sx,y,sz,.083)
   g.card('sailflag' if g.key in ('port','levee','lake','fen','estuary') else 'standard',sx,y+.41,sz+.15,.434,.716)
   if side in ['N','S']:lamp(g,x-width*.5-.36,y,z,1,False)
   else:lamp(g,x,y,z-width*.5-.3,1,False)
 return key

def stepway(g,name,x,z_top,z_base,width,lower,higher,wood=False,rail=True):
 stairs(g,name,x,z_top,z_base,width,lower,higher,wood,rail)
 for s in [-1,1]:g.block(x+s*(width*.5+.08),(z_top+z_base)/2,.26,z_base-z_top-.16)
def ground(g,name,box,y,mat='trail',color='d6d2bf',nav=True,rough=.019,unit=.55,blend=None):
 x0,z0,x1,z1=box
 g.info['terrain'].append([name,*box,y,mat])
 field(g,name,*box,y,mat,False,unit,color,rough=rough,custom=blend)
 if nav:
  o=box if nav==True else nav
  g.floor(*o,y,kind='earth' if mat in ['trail','pinepath','goldpath'] else 'ground')
def framed(g,box,y,depth=2.5,mat='wall',color='999790',lip=True):
 x,z,u,v=box
 g.box((x+u)*.5,y-depth*.5-.013,(z+v)*.5,u-x,depth,v-z,mat,color,.56,top=False)
 if lip:
  for a,b,c,d in [(x-.058,z-.06,u+.058,z+.08),(x-.058,v-.08,u+.058,v+.06),(x-.058,z,x+.076,v),(u-.076,z,u+.058,v)]:
   g.box((a+c)/2,y-.089,(b+d)/2,c-a,.16,d-b,'basalt','aca698')
def patch(g,key,box,y,mat='trail',c='d6caba',depth=2.72,base='schist',nav=True,rough=.016):
 ground(g,key,box,y,mat,c,nav,rough)
 with g.group('Shelf_'+key,folder='Terrain'):
  framed(g,box,y,depth,base,'a5a295',base!='schist')
def wharf(g,name,box,y,nav=True,style='oak',base=-3.,posts=True):
 x,z,u,v=box
 with g.group('Pier_'+name,folder='Quays'):
  width=u-x;depth=v-z;along=width>depth
  n=ceil((width if along else depth)/.342)
  for i in range(n):
   c=g.r.choice(['ad8866','b5916c','bc9673','bd9a7b','c79f7d'])
   if along:g.box(x+(i+.5)*width/n,y-.085,(v+z)*.5,width/n-.008,.17,depth,style,c)
   else:g.box((x+u)*.5,y-.085,z+(i+.5)*depth/n,width,.17,depth/n-.008,style,c)
  for sign in [-1,1]:
   if along:g.box((u+x)/2,y-.288,(z+v)/2+sign*(depth*.5-.19),width,.27,.216,'oak','86644d')
   else:g.box((u+x)/2+sign*(width*.5-.19),y-.288,(z+v)/2,.216,.27,depth,'oak','86644d')
   if posts:
    for j in range(0,n,8):
     t=(j+.46)/n
     a=mix(x,u,t) if along else (x+u)/2+sign*(width*.5-.146)
     b=mix(z,v,t) if not along else (z+v)/2+sign*(depth*.5-.146)
     g.cylinder(a,base,b,.124,y-base+.012,'oak','896d56',sides=8)
  if nav:g.floor(x,z,u,v,y,kind='pier')
def water_sheet(g,name,x0,z0,x1,z1,h,tint='ffffff',size=2.,foam=0.):
 with g.group('Water_'+name,role='water',folder='Water'):
  nx=ceil((x1-x0)/size);nz=ceil((z1-z0)/size)
  for i in range(nx):
   for j in range(nz):
    x=mix(x0,x1,i/nx);z=mix(z0,z1,j/nz)
    g.flat(x,z,mix(x0,x1,(i+1)/nx),mix(z0,z1,(j+1)/nz),h,'river',tint,3.,ao=foam)

def border(g,rect,h,style='autumn',gap=(),m=1.,name='Scree',taller=False):
 if style=='gold':
  from harvest import field_bound
  return field_bound(g,rect,h,gap)
 a,b,c,d=rect;l=hypot(c-a,d-b);n=max(1,int(l/m))
 r=g.r
 with g.group(name,folder='Ravine',double=True):
  for i in range(n):
   t=(i+r.uniform(.17,.81))/n
   x=mix(a,c,t);z=mix(b,d,t)
   if any(hypot(x-u,z-v)<s for u,v,s in gap):continue
   x+=r.uniform(-.25,.25);z+=r.uniform(-.34,.34)
   rx=m*r.uniform(.73,1.36);sz=m*r.uniform(.83,1.54)*(1.96 if taller else 1.)
   shade={'snow':'8f9aaa','fir':'939f96','sea':'94a2a7','green':'829385','gold':'c3ab84'}.get(style,'aca993')
   if g.closest(x,z)>.47 and not any(hypot(x-u,z-v)<s+.39 for u,v,s in gap):
    g.block(x,z,rx*1.367,rx*1.194)
   rock(g,x,h-.21,z,rx,sz,rx*.89,shade,layers=2,moss=.69 if style!='sea' else .13)
   if style=='snow':
    rock(g,x+.06,h+sz*.71-.22,z-.056,rx*.81,.39,rx*.67,'f2f6ff',layers=2,mat='powder',moss=0.)
   if i%3!=1:plant(g,x+.36,h,z+.47,r.uniform(.75,1.32),style)
def plant(g,x,y,z,h,style='autumn'):
 k=g.r.choice({'fir':['fiddle','fern','fern','lupine','briar'],'snow':['rime','holly','rime'],'green':['fiddle','aroid','fern','starlily','mushroom'],'sea':['reedbed','briar','fern'],'gold':['poppy','daisy','oats','briar'],'fen':['reedbed','reedbed','lupine','fern']}.get(style,['briar','lupine','daisy','fern']))
 shrub(g,x,y,z,h,k)
def forest(g,name,rect,y,n,style='autumn',height=(3.4,6.9),keep=(),shadow=False,avoid=0.,gap=.92):
 r=g.r;planted=[];a,b,c,d=rect
 with g.group(name,folder='Groves',double=True,noshadow=not shadow):
  for j in range(n*4):
   x=r.uniform(a,c);z=r.uniform(b,d)
   if len(planted)>=n:break
   if avoid>0. and g.closest(x,z)<avoid:continue
   if any((x-u)**2+(z-v)**2<radius**2 for u,v,radius in keep):continue
   if any((x-u)**2+(z-v)**2<gap**2 for u,v in planted):continue
   planted.append((x,z))
   h=r.uniform(*height);floor=y(x,z) if callable(y) else y
   if g.key=='fen' and floor<g.info['water']+.333:
    # Distant shallows support reeds, not full-grown trees.
    shrub(g,x,g.info['water']-.077,z,r.uniform(.766,1.81),'reedbed')
    continue
   k=r.choice({'fir':['lichenfir','lichenfir','fir','bentpine'],'snow':['snowfir','snowfir','snowfir','lichenfir'],'green':['canopy','copse'],'gold':['maple','ginkgo','ginkgo','bentpine'],'sea':['bentpine','lichenfir'],'fen':['maple','ginkgo','bentpine','fir']}.get(style,['maple','ginkgo','fir','maple','fir']))
   if k in ('canopy','copse'):
    g.pole((x,floor-.11,z-.093*h),(x+.046*h,floor+h*.609,z-.129*h),.052*h,.015*h,'bark','8a785c',7)
    for s in [-1,1]:
     g.pole((x+.019*h,floor+.331*h,z-.111*h),(x+.223*h*s,floor+.56*h,z-.09*h),.036*h,.011*h,'bark','807657',6)
    g.card(k,x,floor+h*.36,z,h*1.08,h*.75,'bdc8a2',a=r.uniform(-.34,.34),lean=.15*h,flip=j%2==0)
   else:
    w={'fir':.625,'lichenfir':.69,'snowfir':.689,'bentpine':.979}.get(k,1.0)
    g.card(k,x,floor-.106,z,h*w,h,'c9cbbd' if style!='snow' else 'ecf4ff',a=r.uniform(-.39,.39),lean=.102*h,flip=j%2==0,base=.61)
   if shadow and j%2:plant(g,x+.26,floor,z+.21,r.uniform(.74,1.64),style)
 return planted
def scatter_bank(g,rect,y,n,style='autumn',clear=.28,avoid=(),scale=1.):
 a,b,c,d=rect;r=g.r
 with g.group('Understory',folder='Groves',double=True):
  for i in range(n):
   x=r.uniform(a,c);z=r.uniform(b,d)
   if g.closest(x,z)<clear or any(hypot(x-u,z-v)<s for u,v,s in avoid):continue
   if any(abs(x-u)<w+.1 and abs(z-v)<l+.1 for u,v,w,l,t in g.info['blocks']):continue
   floor=y(x,z) if callable(y) else y
   if i%4==0:plant(g,x,floor,z,r.uniform(.51,1.26)*scale,style)
   elif style=='snow':
    if i%5==0:shrub(g,x,floor,z,r.uniform(.48,.79),'rime')
   elif style=='green' or style=='fir':shrub(g,x,floor,z,r.uniform(.33,.91)*scale,r.choice(['fern','fiddle','aroid']))
   else:grass(g,x,floor,z,r.uniform(.214,.57)*scale,style=='gold')
def backdrop(g,style='autumn',base=0.,north=-25.,south=23.,west=-36.,east=36.,openings=(),side=True):
 r=g.r
 def elevation(x,z):
  d=max(west-x,x-east,north-z,z-south,0.)
  s=sat(d/13.)
  if g.key=='fen':
   # The woods behind the reed islands stand on raised, scalloped mud banks,
   # not in the lagoon. Keep open water in all the inlets leading to the ferries.
   k=ramp(-2.97,1.37,d+.83*sin(.353*x+.19*z)-.49*cos(z*.58))
   if z<north: k=max(k,ramp(-29.71,-31.79,z))
   h=base-.35+k*(2.72+.22*sin(x*.35+z*.15))+max(0.,d-1.1)*.326+s*(1.37*sin(x*.44)+.68*cos(z*.39))
   if z< -25. and 7.41<x<26.7:
    path_x=11.371+5.53*ramp(-28.,-38.,z)
    h=mix(min(h,.793+2.051*ramp(-28.,-39.,z)),h,ramp(2.24,5.431,abs(x-path_x)))
   return h
  return base-.26+(.47+1.82*s)*sin(x*.27+z*.18)*s+1.24*s*cos(.467*z-.129*x)+min(12.,d*(.105 if z>south else .437))
 def topo(x,z,y,b,a):return elevation(x,z),1.,.94
 groundmat={'snow':'powder','green':'duff','fir':'duff','gold':'straw'}.get(style,'moss')
 field(g,'Basin',-89,-101,89,61,base,groundmat,False,2.48,'b1bfae' if style!='snow' else 'e1ecff',base=2.,custom=topo)
 spine(g,style,north,base)
 forest(g,'Escarpment',(west-22,north-27,east+23,north-.5),elevation,252,style,(4.7,11.43),openings,False,0.,1.75)
 if side:
  for f in [west,east]:
   forest(g,'Flanks',(f-(12 if f<0 else 0),north-3,f+(12 if f>0 else 0),south+1),elevation,104,style,(3.9,8.4),openings,False,0.,1.47)
def check(g):
 from outskirts import fringe
 fringe(g)
 for k,d in g.info['transits'].items():
  assert d['to'] in AREAS and d['to']!=g.key
 assert len({e[0] for e in g.info['events']})==len(g.info['events'])
 g.write()


def spine(g,style,north,base):
 r=g.r
 with g.group('Highlands',folder='Horizon',noshadow=True):
  for row in range(2):
   for i in range(26):
    x=-87+i*7.01+r.uniform(-1.8,1.9)
    z=north-18-row*18+r.uniform(-4.6,2.7)
    w=r.uniform(6.,14.)
    h=r.uniform(6.2,13.6)+row*7
    if style=='gold':h*=.55
    if style=='snow':h*=1.51
    c=r.choice(['85919d','8d9d9e','9baca9','9ca0a5'])
    rock(g,x,base-3.5,z,w,h,w*.812,c,layers=4,moss=.025 if style=='snow' else .34)
    if style=='snow':
     rock(g,x,base+h*.683-3.5,z,w*.687,h*.42,w*.544,'eef6ff',layers=3,mat='powder',moss=0.)
def shore(g,seg,water,top,reed=.5,skip=(),size=1.,style='fen'):
 """Knuckled banks with waterline stones, broken rushes and sedge."""
 x,z,u,v=seg;L=hypot(u-x,v-z);r=g.r
 nx=(z-v)/L;nz=(u-x)/L
 with g.group('Shoreline',folder='Waterworks',double=True):
  for i in range(max(2,int(L/.47))):
   t=r.uniform(0,1)
   xx=mix(x,u,t);zz=mix(z,v,t)
   if any(hypot(xx-a,zz-b)<c for a,b,c in skip):continue
   off=(.02+.22*r.random()+.61*(.5+.5*sin(t*L*.81)))*size
   s=r.uniform(.33,.88)*size
   rock(g,xx+nx*off,water-.19,zz+nz*off,s,(top-water+.25)*r.uniform(.37,.99),s*.828,r.choice(['86968c','aaa595','b2aa8f','7d8c83']),layers=2,moss=.52)
   if r.random()<reed:
    for _ in range(2):
     sedge=off+r.uniform(.25,.92)
     plant(g,xx+nx*sedge+r.uniform(-.38,.38),water-.078,zz+nz*sedge+r.uniform(-.38,.38),r.uniform(.74,1.79),style)
def lights(g,pts,post=True):
 with g.group('Evening_Lanterns',folder='Roads'):
  for data in pts:lamp(g,*data,stone=post)
def grove(g,name,points,style='fen'):
 with g.group('Stand_'+name,folder='Groves',double=True):
  for item in points:
   x,y,z,h,k=item[:5]
   if k in ['maple','ginkgo','fir']:
    g.info.setdefault('groves',[]).append([x,z,round(h*.23,3),k]);tree(g,x,y,z,h,k,True,True,'efe6d5')
   else:
    g.info.setdefault('groves',[]).append([x,z,round(h*.23,3),k])
    g.block(x,z,.123*h,.121*h)
    g.card(k,x,y-.073,z,h*(.734 if k!='bentpine' else 1.014),h,'e2e7df',lean=.067*h,flip=x<0)
   for t in range(5):
    a=t*1.24;plant(g,x+.74*cos(a),y,z+.54*sin(a),g.r.uniform(.47,1.14),style)
def travelboat(g,x,y,z,angle=.13,scale=1.,red=False):
 """Lateen-rigged coastal transport, curved plank strakes and a furled stern awning."""
 with g.at(x,y,z,angle),g.group('Lake_Tender',folder='Quays',role='boat',double=True):
  L=3.37*scale
  for s in [-1,1]:
   def node(t,r,h):
    return (L*(2*t-1),scale*(h+.61*(2*t-1)**4),s*scale*r*(max(0.,sin(t*pi))**.56))
   for i in range(16):
    a=i/16;b=(i+1)/16
    for low,high,r1,r2,mat,col in [(-.34,.312,.45,1.01,'oak','7a5540'),(.312,.64,1.01,1.12,'oak','b47e55'),(.64,.742,1.12,1.13,'canvas','b0523d' if red else '39788a')]:
     g.face([node(a,r1,low),node(b,r1,low),node(b,r2,high),node(a,r2,high)],mat,col)
    g.beam(node(a,1.13,.747),node(b,1.13,.747),.079,.094,'oak','e1b079')
    g.face([node(a,0,.48),node(b,0,.48),node(b,1.062,.48),node(a,1.062,.48)],'oak','a78361')
  g.cylinder(-.51*scale,.3*scale,0,.101*scale,5.46*scale,'oak','866047',.066)
  for s in [-1,1]:
   g.beam((-.5*scale,5.62*scale,0),(s*L*.922,1.*scale,0),.034,.042,'canvas','795634')
  def p(u,t):
   return mul((-.35+2.53*t*(.16+.84*u),5.24-3.85*u-.43*t+.43*t*u,.047+.448*sin(pi*t)*sin(pi*u)),scale)
  for j in range(8):
   for i in range(7):
    a=i/7;b=(i+1)/7;q=j/8;v=(j+1)/8
    g.face([p(a,v),p(b,v),p(b,q),p(a,q)],'sunsail',('bb5845' if red else '4b899e') if j==6 or i==0 else ('efe4c1' if i%3 else 'dbcdae'))
  g.beam(p(0,1),p(1,1),.086,.089,'oak','956a4c')
  g.card('sailflag',-.85*scale,5.09*scale,.08,.82*scale,.71*scale)
  barrel(g,-1.59*scale,.48*scale,.18,.93*scale)
  box_goods(g,-.92*scale,.48*scale,-.41,.54*scale,.51*scale,.45*scale)
def village_goods(g,places):
 with g.group('Trade_Stores',folder='Market'):
  for x,y,z,a in places:
   with g.at(x,y,z,a):
    box_goods(g,0,0,0,.81,.82,.749,0.,True)
    box_goods(g,-.075,.749,0,.681,.645,.551,.053)
    barrel(g,.87,0,.072,.906,True)
    shrub(g,-.61,.013,.056,.942,'daisy')
def road(g,nodes,half=1.62):
 g.path([list(pt) for pt in nodes],half)
def routeward(g,span,y,style,closed=(),factor=1.4):
 """Outcrop along the extent of the road. Leave the marked gates open."""
 border(g,span,y,style,closed,factor,'Rim')
def rural(g,name,box,y,style,count,clear=1.32,extra=(),isolated=True,heights=(3.42,7.41)):
 r=g.r;a,b,c,d=box
 plotted=[]
 for i in range(count*21):
  if len(plotted)>=count:break
  x=r.uniform(a,c);z=r.uniform(b,d)
  if g.closest(x,z)<clear:continue
  if any(hypot(x-p,z-q)<s for p,q,s in extra):continue
  if any(abs(x-p)<w+1.18 and abs(z-q)<h+1.13 for p,q,w,h,t in g.info['blocks']):continue
  if any(hypot(x-p,z-q)<2.31 for p,_,q,*rest in plotted):continue
  k=r.choice({'fir':['lichenfir','bentpine','lichenfir','fir'],'snow':['snowfir','snowfir','lichenfir'],'gold':['ginkgo','ginkgo','maple'],'sea':['bentpine','lichenfir']}.get(style,['ginkgo','maple','fir']))
  h=r.uniform(*heights)
  # Allow long views along the path in front of the fixed three-quarter camera.
  # Test the crown's projection, not just the trunk's collision radius.
  if style in ('fir','snow','sea'):
   hit=any(g.closest(x-.055*dist,z-dist)<(.65 if k=='bentpine' else .28) for dist in [h*.63,h*1.14,h*1.59])
   if hit and g.key=='mist' and r.random()<.73:h=min(h,r.uniform(2.12,3.31))
   if hit and g.key=='col' and h>4.:h*=.72
  plotted.append((x,y,z,h,k))
 grove(g,name,plotted,style)
def terrace_wall(g,x0,x1,z,y,base,gaps,stone=True):
 for a,b in zip([x0]+[p+w/2+.22 for p,w in gaps],[p-w/2-.22 for p,w in gaps]+[x1]):
  if b-a>.19:wall(g,'Terrace',a,z,b,z,y,base,stone,stone,True,.33)
def ward(g,name,x,y,z,rad=1.,color='5d9e9e',light='aether',block=True):
 """Magic trail marker with suspended core held by two bronze forks."""
 with g.at(x,y,z),g.group('Lantern_'+name,folder='Roads'):
  if block:g.block(0,0,.67*rad,.69*rad)
  for h,r,d,m,c in [(0,.51,.21,'basalt','afb7ad'),(.21,.361,.285,'wall','d3c8b5'),(.47,.252,.81,'metal',color),(1.24,.346,.128,'metal','dcaa55')]:
   g.cylinder(0,h*rad,0,r*rad,d*rad,m,c,sides=8)
  for s in [-1,1]:
   g.beam((s*.13*rad,1.31*rad,0),(s*.365*rad,1.74*rad,0),.063*rad,.076*rad,'metal','b79059')
   g.beam((s*.365*rad,1.74*rad,0),(0,2.16*rad,0),.063*rad,.076*rad,'metal','d3af63')
  g.ball(0,1.736*rad,0,.213*rad,light,'eddb9e',7,1.44)
  g.glow(0,1.71*rad,.087,2.68,1.35)

