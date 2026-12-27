import bpy,bmesh,math,random,json,os,struct
from mathutils import Vector as V
from math import sin,cos,pi,tau,sqrt
from pathlib import Path
import numpy as np
D=Path(__file__).parent
W=Path(r'C:/Users/14225/Documents/ChatGPT/地图美术/work/herbal-blender-01')
pivot=json.loads((D/'pivots.json').read_text())
scene=bpy.data.scenes['Windford • Herbarium']
assert scene['project']=='Windford herbal Apothecary 01'
R=random.Random(528)
mats={};groups={};objects=[]
def rgb(s):return tuple(int(s[i:i+2],16)/255 for i in [0,2,4])
def material(c,t):
 if (c,t) not in mats:
  m=bpy.data.materials.new('WF_%02d_%s'%(t,c))
  m.use_nodes=True
  b=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
  b.inputs['Base Color'].default_value=(*[v**2.2 for v in rgb(c)],1)
  b.inputs['Roughness'].default_value=.26 if t in [2,13] else .73
  b.inputs['Metallic'].default_value=.64 if t==13 else 0.
  m.diffuse_color=b.inputs['Base Color'].default_value[:]
  m['tone']=c;m['family']=t
  mats[c,t]=m
 return mats[c,t]
def xyz(p):return V((p[0],-p[2],p[1]))
def start(name,title):
 global key,part,verts,faces,styles,smooth
 key=name;part=title;verts=[];faces=[];styles=[];smooth=[]
def face(ids,c,t,sm=False):
 faces.append(ids);styles.append((c,t));smooth.append(sm)
def rings(rows,c,t=10,sm=False,ends=True):
 n=len(rows[0]);a=len(verts)
 for j,row in enumerate(rows):
  verts.extend(row)
  if j:
   for i in range(n):
    u=a+(j-1)*n+i;v=a+(j-1)*n+(i+1)%n
    face((u,u+n,v+n,v),c if isinstance(c,str) else c[j-1],t,sm)
 if ends:
  face(tuple(range(a,a+n)),c if isinstance(c,str) else c[0],t)
  b=a+n*(len(rows)-1)
  face(tuple(range(b+n-1,b-1,-1)),c if isinstance(c,str) else c[-1],t)
def finish():
 if not faces:return
 off=xyz(pivot[key]);me=bpy.data.meshes.new('WF '+part)
 me.from_pydata([xyz(p)-off for p in verts],[],faces)
 slots=list(dict.fromkeys(styles))
 for st in slots:me.materials.append(material(*st))
 idx={k:i for i,k in enumerate(slots)}
 for f,st,sm in zip(me.polygons,styles,smooth):f.material_index=idx[st];f.use_smooth=sm
 me.update()
 uv=me.uv_layers.new(name='Oak_74_4')
 for f in me.polygons:
  n=f.normal;axis=V((0,0,1)) if slots[f.material_index][1]==12 else V((1,0,0))
  if abs(n.dot(axis))>.96:axis=V((0,1,0))
  v=n.cross(axis).normalized();u=v.cross(n)
  for l in f.loop_indices:
   p=me.vertices[me.loops[l].vertex_index].co
   uv.data[l].uv=(p.dot(u)*.465+.24,p.dot(v)*.465+.37)
 obj=bpy.data.objects.new('WF • '+part,me);obj.location=off;obj['socket']=key
 if key not in groups:
  groups[key]=bpy.data.collections.new('WF '+key);scene.collection.children.link(groups[key])
 groups[key].objects.link(obj);objects.append(obj)
wal='543023';oak='885031';ced='a5683c';edge='bf814b';dark='382323';cream='e7d3a2';green='285747';teal='387865';gold='c29750';old='886139';ink='433228';soil='392925'
def box(x,y,z,w,h,d,c=oak,t=10,b=.014,r=None,angle=0):
 b=0 if min(w,h,d)<.045 else min(w*.19,h*.26,d*.19,b);r=min(r or b*1.55,w*.46,d*.46)
 def row(yy,o):
  if b==0 and r<.09:
   return [(x+u*cos(angle)-v*sin(angle),yy,z+u*sin(angle)+v*cos(angle)) for u,v in [(w/2,d/2),(-w/2,d/2),(-w/2,-d/2),(w/2,-d/2)]]
  a=w/2-o;e=d/2-o;k=max(.0001,r-o)
  pts=[]
  for i,(sx,sz) in enumerate([(1,1),(-1,1),(-1,-1),(1,-1)]):
   N=6 if r>.09 else 1
   for j in range(N+1):
    A=(i+j/N)*pi*.5;u=sx*(a-k)+k*cos(A);v=sz*(e-k)+k*sin(A)
    pts.append((x+u*cos(angle)-v*sin(angle),yy,z+u*sin(angle)+v*cos(angle)))
  return pts
 rings([row(y-h/2,b),row(y-h/2+b,0),row(y+h/2-b,0),row(y+h/2,b)] if b else [row(y-h/2,0),row(y+h/2,0)],c,t)
def lathe(x,y,z,profile,c,t=1,N=14,aspect=1):
 rings([[(x+r*cos(tau*i/N),y+h,z+r*aspect*sin(tau*i/N)) for i in range(N)] for h,r in profile],c,t,True)
def rod(a,b,r,c=gold,t=13,n=7,end=None):
 a=V(a);b=V(b);d=(b-a).normalized();u=d.cross(V((0,0,1)) if abs(d.z)<.97 else V((1,0,0))).normalized();v=u.cross(d)
 rings([[p+(cos(i*tau/n)*u+sin(i*tau/n)*v)*k for i in range(n)] for p,k in [(a,r),(b,end or r)]],c,t,True)
def tube(points,r,c,t=13,n=6):
 pts=list(map(V,points));rows=[]
 for i,p in enumerate(pts):
  d=(pts[min(len(pts)-1,i+1)]-pts[max(0,i-1)]).normalized()
  if i==0:u=d.cross(V((0,0,1)) if abs(d.z)<.93 else V((1,0,0))).normalized()
  else:u=(u-d*u.dot(d)).normalized()
  v=u.cross(d)
  rows.append([p+r*(u*cos(j*tau/n)+v*sin(j*tau/n)) for j in range(n)])
 rings(rows,c,t,True,False)
def hoop(x,y,z,r,c=gold,width=.014,aspect=1):
 N=14 if r>.23 else 10
 tube([(x+r*cos(i*tau/N),y,z+aspect*r*sin(i*tau/N)) for i in range(N+1)],width,c,13,4)
def drawer(x,y,z,w,h,j):
 box(x,y,z,w-.016,h-.019,.121,[oak,'975a36','78462c','8d5637'][j%4],10,.011)
 box(x,y,z+.064,w-.074,h-.069,.021,'70432b' if j%4 else '78472b',10,.004)
 box(x,y+.031,z+.082,.149,.069,.021,old,13,.004)
 box(x,y+.034,z+.094,.102,.036,.006,'cfb77c',6,.001)
 for s in [-1,1]:rod((x+s*.055,y-.024,z+.073),(x+s*.055,y-.024,z+.115),.014,gold)
 tube([(x+.056*cos(a),y-.024-.044*sin(a),z+.113+.018*sin(a)) for a in np.linspace(0,pi,6)],.011,gold,13,4)
def vessel(x,y,z,h,k,tag=False):
 col=['216357','764220','416572','80512b','b9a474','416f54','602f28'][k]
 fat=k in [2,4,5]
 r=h*([.224,.205,.32,.26,.365,.316,.187][k]);neck=.63 if fat else .34
 profile=[(0,.76),(.035,.87),(.084,.96),(.54,1),(.65,.95),(.715,.8),(.78,neck+.05),(.81,neck),(.891,neck),(.899,neck+.093),(.949,neck+.086),(.959,neck)]
 lathe(x,y,z,[(a*h,b*r) for a,b in profile],col,2,14 if z>-.5 else 10)
 lathe(x,y,z,[(h*.957,r*neck*.86),(h*1.017,r*neck*.97),(h*1.037,r*neck*.88)],'bf905f',1,10)
 if k in [2,4,5]:hoop(x,y+.675*h,z,r*.912,'ceae6a',.009)
 if tag:
  a0=R.uniform(-.36,.32)
  for side in range(6):
   def label(i,v):
    a=a0+(i-3)*.236;return (x+r*1.013*sin(a),y+h*v,z+r*1.013*cos(a))
   a=len(verts);verts.extend([label(side,.244),label(side+1,.244),label(side+1,.506),label(side,.506)])
   face((a,a+1,a+2,a+3),cream,6)
  style=(round(abs(x)*11)+k)%3
  def mark(u,v):
   a=a0+u
   return (x+r*1.027*sin(a),y+h*v,z+r*1.027*cos(a))
  if style==0:
   for v,w in [(.307,.32),(.376,.217),(.437,.114)]:
    tube([mark(-w,v),mark(0,v+.006),mark(w,v)],.006,'986c39',1,4)
  else:
   rod(mark(-.146,.275),mark(.094,.443),.0046,green,1,4)
   for j in range(1 if style==1 else 3):
    sig=(-1)**j;u=-.108+.063*j;v=.306+.041*j
    a=len(verts);verts.extend([mark(u,v),mark(u+sig*.233,v+.003),mark(u+sig*.36,v+.069),mark(u+sig*.116,v+.057)])
    face((a,a+1,a+2,a+3),green if j!=2 else '9d6c3f',1)
def bag(x,y,z,s,col):
 lathe(x,y,z,[(a*s,b*s) for a,b in [(0,.137),(.053,.193),(.21,.18),(.326,.086),(.357,.069),(.41,.139),(.439,.116)]],col,4,11,.83)
 hoop(x,y+.335*s,z,.088*s,gold,.016,.82)
 for i in [-1,1]:
  tube([(x,y+.337*s,z+.068*s),(x+.065*s*i,y+.287*s,z+.111*s),(x+.104*s*i,y+(.174+.028*i)*s,z+.13*s)],.009,cream,1)
def basket(x,y,z,r,h):
 lathe(x,y,z,[(0,r*.78),(h*.965,r*.98),(h,.913*r),(h*.72,r*.81)],'86502d',1,16,.8)
 for i in range(6):
  f=(i+.5)/6
  hoop(x,y+f*h,z,(.79+.213*f)*r,('bf8850' if i%2 else 'a56f3b'),h*.049,.8)
 for a in np.arange(14)*tau/14:
  rod((x+.79*r*cos(a),y,z+.63*r*sin(a)),(x+r*cos(a),y+h,z+.8*r*sin(a)),.012,'d09d60',1,4)
 hoop(x,y+h,z,r,'d39e5a',.022,.8)
 tube([(x+.92*r*cos(a),y+h+.79*r*sin(a),z) for a in np.linspace(0,pi,13)],.026,'a46736',1)
def leaf(p,angle,L,H,w,color):
 p=V(p);d=V((cos(angle),0,sin(angle)));u=V((-sin(angle),.23,cos(angle)))
 a=len(verts);curl=R.uniform(-.22,.22)
 for j in range(6):
  t=j/5;v=p+d*L*t+V((0,H*t+.36*L*sin(pi*t),0))+u*curl*L*t*t
  width=w*max(.013,sin(pi*t**.86))**.78
  for k in [-1,0,1]:verts.append(v+k*u*width-V((0,abs(k)*width*.42,0)))
  if j:
   for k in [0,1]:
    b=a+(j-1)*3+k;face((b,b+1,b+4,b+3),color,8,True)
def bush(x,y,z,s,flower=0):
 for j in range(5):
  a=j*2.4+R.random();p=V((x,y,z));end=p+V((s*.27*cos(a),s*R.uniform(.28,.58),s*.27*sin(a)))
  rod(p,end,.012*s,'608147',1,4)
  for k in range(4):
   leaf(p.lerp(end,.24+.239*k),a+(-1)**k*1.18,.245*s,s*(.037+.029*k),s*.088,R.choice(['4c824d','69904c','387056','96a952','4a8344']))
 if flower:
  for j in range(4):
   a=j*2.4;tip=V((x+.205*s*cos(a),y+s*R.uniform(.59,.96),z+.22*s*sin(a)))
   p=V((x,y,z));rod(p,tip,.009*s,'72964b',1,4)
   for k in range(7):
    q=p.lerp(tip,.64+.057*k);ang=k*2.4;w=.059*s*(1-.07*k)
    rod(q,q+V((w*cos(ang),w*1.3,w*sin(ang))),.008,['ac84c7','ecc778','e6d6a3'][flower-1],1,5,w*.72)
def pot(x,y,z,s,flower=0,c='ae6343'):
 lathe(x,y,z,[(h*s,r*s) for h,r in [(0,.228),(.048,.235),(.315,.303),(.344,.343),(.403,.342),(.42,.291),(.355,.272)]],c,1,14)
 lathe(x,y,z,[(.352*s,.271*s),(.367*s,.27*s)],soil,1,14)
 hoop(x,y+.341*s,z,.329*s,'cf975c',.015*s)
 bush(x,y+.361*s,z,s,flower)
def vine(x,y,z,h,phase):
 pts=[(x+.103*sin(phase+j*.72),y-h*j/9,z+.061*cos(phase+j*.68)) for j in range(10)]
 tube(pts,.012,'50753b',1,4)
 for j,v in enumerate(pts[1:]):leaf(v,(j%2)*pi+phase*.39,.211-.009*j,-.149,.084-.004*j,R.choice(['47754b','749646','8fa64d']))
# Wall-apothecary, built around the existing 3.30 m rose.
for side,tag in [(-1,'L'),(1,'R')]:
 start('Dispensary_'+tag,'药斗与嵌墙格 '+tag)
 X=side*1.846
 box(X,1.68,-4.648,1.503,3.34,.148,dark,12)
 box(X,.16,-4.145,1.57,.235,.848,wal)
 for s in [-1,1]:
  x=X+s*.702
  box(x,1.485,-4.129,.105,2.716,.816,wal,12)
  box(x,1.53,-3.708,.071,2.59,.048,ced,12)
 for j in range(5):
  for i in range(3):drawer(X+(i-1)*.432,.421+j*.302,-3.812,.427,.294,i+j*2+side)
 box(X,1.85,-4.113,1.56,.134,.968,ced)
 for j in range(2):
  y=1.917+j*.551
  box(X,y+.5,-4.127,1.42,.102,.801,oak)
  for k in range(2 if j==0 else 1):
   x=X+(.065+k*.374)*side if not j else X+.329*side
   vessel(x,y,-3.996,.391+.039*k,(j+side+k+5)%7,k==0)
 # Fit the upper shelves to the circular reveal, keeping the glass unobstructed.
 box(side*2.47,3.642,-4.26,.184,2.113,.646,wal,12)
 box(side*2.443,3.621,-3.913,.089,2.035,.065,edge,12)
 box(side*2.139,3.707,-4.447,.576,1.844,.145,'43251f',12)
 for y in [2.988,3.627,4.229,4.746]:
  box(side*2.127,y,-4.24,.765,.091,.654,oak)
 for j in range(2):vessel(2.129*side,3.034+j*.638,-4.164,.473-j*.104,1 if j else 4,j==1)
 for y in [2.854,4.716]:box(side*2.468,y,-4.207,.263,.174,.757,ced)
 for rad,col,r in [(1.838,wal,.133),(1.765,ced,.046),(1.925,oak,.043),(1.732,gold,.015)]:
  tube([(side*rad*cos(a),3.82+rad*sin(a),-4.292) for a in np.linspace(-.503,pi/2,38)],r,col,10 if r>.02 else 13,8)
 finish()
start('Dispensary_L','中央联柜与拱顶锁石')
box(0,1.003,-4.323,2.29,1.91,.487,wal)
box(0,1.975,-4.256,2.33,.122,.667,ced)
for i in range(5):drawer((i-2)*.426,1.724,-4.038,.419,.31,i)
for j in range(3):box(0,5.565+j*.102,-4.276,.206+.055*j,.118,.362,ced if j==1 else oak)
finish()
# The counter is a single bullnose slab over a bowed, fielded front.
start('Service_Counter','弧端配药柜 · 厚沿与雕花嵌板')
box(.56,.496,-1.15,4.56,.854,1.028,wal,10,.021,.402)
for y,w,h,d,c in [(.097,4.64,.157,1.099,oak),(.201,4.61,.056,1.067,ced),(.893,4.665,.119,1.108,oak),(.96,4.73,.054,1.132,wal),(1.032,4.78,.116,1.17,'ad7548')]:
 box(.56,y,-1.15,w,h,d,c,10,.018,.412)
for i in range(3):
 x=.56+(i-1)*1.217
 box(x,.527,-.627,1.144,.558,.056,ced,10,.012)
 box(x,.526,-.592,1.042,.462,.021,green,4,.005)
 for s in [-1,1]:
  box(x+s*.473,.527,-.575,.034,.421,.021,'68916b',4,.006)
  box(x,.527+s*.19,-.574,.972,.026,.021,'68916b',4,.005)
 if i==1:
  for s in [-1,1]:
   for k in range(3):
    a=(x,.396+k*.078,-.563);b=(x+s*(.185-.039*k),.477+k*.084,-.563)
    tube([a,((a[0]+b[0])/2,a[1]+.073,-.563),b,((a[0]+b[0])/2,a[1]+.012,-.563),a],.011,gold)
  rod((x,.352,-.563),(x,.683,-.563),.011,gold)
for i in range(4):
 x=.56+(i-1.5)*1.217
 box(x,.513,-.629,.082,.652,.11,oak,12)
for side in [-1,1]:
 for a in np.linspace(.11,1.46,6):
  x=.56+side*(1.876+.407*sin(a));z=-1.15+.113+.402*cos(a)
  rod((x,.213,z),(x,.85,z),.021,ced,12,6)
box(.421,1.097,-1.129,1.305,.014,.774,'365f4e',4,.003,.064)
finish()
start('Cash_Box','黄铜天平 · 双托盘')
X=2.12;Z=-1.215
box(X,1.148,Z,1.104,.114,.53,wal,10,.019,.104)
box(X,1.213,Z,1.043,.041,.479,ced,10,.009,.088)
lathe(X,1.233,Z,[(0,.158),(.045,.144),(.091,.081),(.147,.052),(.772,.032),(.824,.075),(.89,.04),(.931,.012)],gold,13)
rod((X-.505,2.045,Z),(X+.505,2.083,Z),.023,gold)
for s in [-1,1]:
 x=X+s*.455;y=2.064+s*.017
 lathe(x,y-.486,Z,[(0,.044),(.028,.125),(.082,.215),(.092,.222),(.088,.19),(.036,.114)],gold,13,18)
 for j in range(3):
  a=j*tau/3;rod((x,y,Z),(x+.207*cos(a),y-.398,Z+.207*sin(a)),.007,'c9aa6b',13,4)
 rod((x,y-.027,Z),(x,y+.046,Z),.023,old)
for j in range(3):lathe(1.81+j*.118,1.237,-1.055,[(0,.044),(.063+.025*j,.037),(.084+.025*j,.021)],old,13,8)
finish()
start('Counter_Elixirs','刚系好的药囊与处方')
bag(1.277,1.09,-.985,.992,'a5a260');bag(1.507,1.09,-1.352,.816,'bc955a')
box(.282,1.11,-1.091,.553,.009,.385,cream,6,.002,.017,-.136)
for j in range(4):box(.227,1.116,-1.202+j*.054,.224+.042*(j%3),.002,.009,'886841',6,0,None,-.136)
rod((.668,1.126,-.88),(.917,1.126,-1.372),.017,'965438',1)
finish()
start('Mortar','青瓷研钵与杵')
lathe(-1.51,1.09,-1.1,[(0,.139),(.044,.152),(.074,.121),(.136,.188),(.25,.247),(.316,.249),(.328,.221),(.284,.203),(.157,.128),(.139,.066)],'809587',2,18)
rod((-1.496,1.24,-1.077),(-1.756,1.77,-1.148),.062,'b68c5e',10,10,.041)
hoop(-1.51,1.388,-1.1,.251,cream,.011)
finish()
def bench(x,z,w,d,h):
 for i in [-1,1]:
  for j in [-1,1]:
   X=x+i*(w/2-.121);Z=z+j*(d/2-.122)
   lathe(X,0,Z,[(0,.091),(.099,.094),(.141,.071),(.216,.089),(h-.278,.061),(h-.21,.094),(h-.118,.095)],oak,12,8)
  box(x,h-.204,z+i*(d/2-.133),w-.16,.174,.131,wal)
 box(x,.231,z,w-.172,.081,d-.204,oak)
 box(x,h-.064,z,w,.128,d,ced,10,.021,.063)
start('Window_Bench','猫卧窗台 · 裙板长凳')
bench(-4.21,-4.02,3.11,1.23,.79)
box(-4.05,.795,-3.88,1.608,.01,.967,'9a593c',4,.002,.123)
basket(-5.31,.79,-4.011,.357,.338);bush(-5.314,1.064,-4.024,.644,2)
finish()
start('Mint_Bench','窗边育苗与切药台')
bench(-4.82,1.45,3.18,1.35,.91)
for j in range(3):basket(-5.96+.589*j,.273,1.48,.257,.25)
box(-4.267,.944,1.632,1.37,.068,.782,'bd8757',10,.012,.065)
for i,(x,z,dx,dz) in enumerate([(-4.83,1.465,.452,.094),(-4.702,1.693,.472,-.198),(-4.735,1.714,.491,.125),(-4.679,1.847,.399,-.092)]):
 y=.989+.009*(i%2)
 rod((x,y,z),(x+dx,y,z+dz),.012,'99a15d',1,5)
 leaf((x+dx,y,z+dz),[.36,-.52,.16,-.24][i],.152+.015*i,.015,.048,'62874c')
finish()
start('Drying_Frame','弯撑晾晒架')
for s in [-1,1]:
 x=-4.82+s*1.403
 box(x,1.904,1.19,.108,2.011,.138,wal,12)
 box(x,1.026,1.19,.164,.226,.296,ced)
 tube([(x-s*.418*(1-cos(a)),2.434+.448*sin(a),1.19) for a in np.linspace(0,pi/2,9)],.043,oak,10)
 lathe(x,2.885,1.19,[(0,.093),(.08,.078),(.119,.051),(.153,.079),(.211,.018)],ced,12,9)
rod((-6.348,2.91,1.19),(-3.293,2.91,1.19),.049,oak,10,10)
finish()
for j in range(5):
 start('Mint_'+str(j),'动态薄荷 %d'%(j+1));x,y,z=pivot[key]
 knot=V((x,y-.16-.057*(j%3),z+.03))
 tube([(x,y-.067,z-.045),(x,y+.057,z-.035),(x,y+.063,z+.045),knot],.014,cream,1)
 for k in range(5):
  a=k*2.401+j;v=knot+V((.151*cos(a),-R.uniform(.418,.733),.158*sin(a)))
  rod(knot+V((.023*cos(a),.111,.021*sin(a))),v,.009,'9a9c57',1,4)
  for m in range(4):
   p=knot.lerp(v,.21+.245*m)
   leaf(p,a+.76*(-1)**m,.152,-.187,.071,R.choice(['738545','648347','497344','8ca150']))
 for l in range(3):hoop(*list(knot+V((0,l*.019,0))),.048,'d6b073',.011)
 finish()
for j in range(3):
 start('Planter_'+str(j),'青苗与种钵 %d'%j)
 if j==0:pot(-5.949,.91,1.673,.944,1)
 if j==1:pot(-5.339,.91,1.729,.643,0,'6d8470')
 if j==2:vessel(-3.827,.978,1.504,.49,4,False)
 finish()
# Tall open right hutch, low left washing station, no mirrored bottle towers.
start('Right_Display','阶梯陈列柜 · 弧角端板')
X=4.73;Z=1.67
for x in [3.438,5.981]:
 box(x,.462,Z,.217,.874,1.358,wal,12,.021)
box(X,.484,Z,2.615,.766,1.287,wal)
box(X,.125,Z,2.823,.16,1.397,oak)
box(X,.921,Z,2.984,.179,1.525,ced,10,.023,.196)
for k in range(3):
 for j in range(2):drawer(3.899+k*.825,.359+.302*j,2.301,.811,.288,k+j)
for j in range(2):
 w=1.894-j*.371;x=4.328-.137*j
 box(x,1.134+j*.245,1.415-j*.228,w,.248,.872-j*.444,wal,10,.014,.072)
 box(x,1.257+j*.245,1.415-j*.228,w+.035,.057,.894-j*.444,ced,10,.012,.062)
 box(x,1.184+j*.245,1.856-j*.455,w-.122,.052,.014,green,4,.003)
box(4.661,1.02,2.122,2.042,.019,.456,'346b58',4,.004,.046)
finish()
start('Stock_Elixirs','分层陈列 · 酊剂与蜜蜡')
for x,y,z,h,k,mark in [(3.76,1.531,1.171,.678,1,1),(4.122,1.531,1.149,.887,0,0),(4.55,1.531,1.173,.574,4,1),(4.98,1.286,1.652,.561,5,1),(4.439,1.286,1.644,.496,2,0),(3.727,1.286,1.626,.503,3,1),(3.999,1.286,1.647,.425,6,0),(4.798,1.03,2.171,.387,4,1),(5.122,1.03,2.129,.341,2,0)]:vessel(x,y,z,h,k,mark and x!=4.798)
basket(5.723,1.011,1.48,.396,.367)
for i in range(3):bag(5.519+i*.184,1.306,1.478+.078*(-1)**i,.713,['a78047','97aa60','577454'][i])
bag(4.023,1.03,2.135,1.06,'bf9a64')
finish()
start('Rear_Sideboard','后窗储药柜 · 一长两短')
bench(4.5,-4.05,3.35,1.21,1.06)
for i in range(4):
 drawer(3.36+i*.769,.656,-3.588,.754,.342,i)
for i in range(3):
 box(3.773+.037*i,.305+i*.061,-3.953,1.02-.081*i,.059,.654,[green,cream,'809059'][i],4,.012,.04)
finish()
start('Sill_Elixirs','浸液罐与药材篮')
pot(5.665,1.06,-4.044,1.064,2,'75866b')
for j in range(3):vessel(3.255+.446*j,1.06,-4.063+.107*(-1)**j,[.738,.495,.627][j],[1,4,0][j],j!=0)
basket(4.905,1.06,-4.033,.376,.288);bush(4.928,1.291,-4.063,.552)
finish()
start('Stock_R','右墙 · 高低两段储药壁架')
for j,h in enumerate([3.683,2.392]):
 z=-3.642+j*1.576
 box(7.121,h/2,z,.129,h,1.574,dark,12)
 for k in [-1,1]:box(6.81,h/2,z+k*.716,.812,h,.134,oak,12)
 for i in range(4 if j==0 else 2):
  y=.823+i*.676
  box(6.813,y,z,.841,.095,1.48,oak)
  if i==1:basket(6.795,y+.048,z,.382,.366)
  else:
   for k in range(2 if i else 3):vessel(6.745,y+.048,z-.393+.401*k,R.uniform(.425,.554),(k+i+j)%6,k==0)
 box(6.802,h,z,.932,.169,1.584,ced)
 box(6.797,.417,z,.735,.729,1.424,wal)
finish()
start('Trailing_R','右格垂蔓')
pot(6.761,2.477,-2.087,.871,1)
vine(6.419,2.798,-1.968,1.062,1.)
finish()
start('Stock_L','左墙 · 洗药池与挂架')
box(-6.817,.428,-2.874,.772,.856,3.022,wal)
box(-6.805,.891,-2.874,.857,.13,3.154,ced)
for j in range(4):
 box(-6.428,.457,-4.008+.761*j,.081,.617,.699,green,4)
 rod((-6.391,.618,-4.008+.761*j),(-6.319,.618,-4.008+.761*j),.035,gold)
lathe(-6.766,.956,-2.659,[(0,.243),(.085,.316),(.251,.401),(.266,.368),(.099,.26)],'78665b',1,18,1.36)
lathe(-6.766,1.099,-2.659,[(0,.28),(.008,.291)],'456564',2,18,1.36)
for z in [-4.094,-1.702]:box(-7.093,1.916,z,.118,1.99,.136,oak,12)
box(-6.923,2.812,-2.897,.526,.127,2.711,oak)
basket(-6.76,.957,-3.887,.356,.391)
finish()
start('Trailing_L','洗药池上方 · 垂叶蕨')
for j in range(2):
 pot(-6.905,2.876,-3.827+.601*j,.754,j)
 vine(-6.624,3.139,-3.727+.604*j,.937+.25*j,j+1)
vessel(-6.974,2.876,-1.966,.632,4,1)
finish()
for s in [-1,1]:
 start('Hanging_Pot_'+str(s),'绳结吊盆 '+str(s))
 x=3.27*s;z=-2.83
 pot(x,3.421,z,1.056,1 if s<0 else 0,'92603b' if s==1 else '66816b')
 for i in range(3):
  a=tau*i/3+.26
  tube([(x+.211*cos(a),3.426,z+.211*sin(a)),(x+.369*cos(a),3.843,z+.369*sin(a)),(x,4.741,z)],.014,'c09b64',1)
 rod((x,4.727,z),(x,6.868,z),.019,wal,1)
 for k in [-1,1]:vine(x+.213*k,3.893,z+.291,.818+.22*s*k,k)
 finish()
 start('Vine_Rail_'+str(s),'窗楣栽培槽 '+str(s))
 x=s*3.89
 box(x,4.851,-4.207,2.652,.153,.356,oak)
 box(x,4.936,-4.207,2.534,.047,.286,soil,1)
 for back in [-1,1]:box(x,4.937,-4.207+back*.163,2.658,.084,.051,ced)
 for end in [-1,1]:box(x+end*1.298,4.945,-4.207,.068,.069,.319,ced)
 for i in [-1,1]:box(x+1.022*i,4.758,-4.339,.098,.258,.436,oak,12)
 for j in range(4 if s<0 else 3):
  a=x+(-1.049+.532*j)*s
  bush(a,4.953,-4.201,.493+.20*R.random())
  if j!=1:
   tube([(a,4.952,-4.201),(a+.046,5.021,-4.023),(a+.103*sin(j),4.969,-3.947+.061*cos(j))],.013,'50753b',1,4)
   vine(a,4.969,-3.947,.514+.184*j,j)
 finish()
 start('Herb_Planter_'+str(s),'侧窗苗床 '+str(s))
 x=s*6.74
 box(x,.282,.522,.802,.56,2.596,wal)
 for j in range(3):
  z=-.33+.859*j;h=[.633,.736,.848][j if s==1 else 2-j]
  box(x,h-.116,z,.811,.233,.826,oak)
  box(x,h,z,.741,.042,.759,soil,1)
  bush(x,h+.022,z,1.02 if s<0 else .824,([0,2,1] if s<0 else [1,0,2])[j])
 finish()
for i in range(2):
 start('Herbal_Crate_'+str(i),'育苗筐 '+str(i))
 x=-5.66+i*1.11
 if i==0:
  box(x,.237,3.24,.978,.469,.772,wal)
  for y in [.107,.361]:box(x,y,3.624,1.002,.154,.049,ced)
  for s in [-1,1]:pot(x+.226*s,.474,3.223,.622,1 if s>0 else 0)
 else:
  basket(x,0,3.24,.484,.463);bush(x,.353,3.24,.912,2)
 finish()
start('Cask_L','高脚陶瓮 · 新采枝条')
lathe(-6.31,0,3.96,[(0,.241),(.094,.312),(.484,.441),(.706,.412),(.826,.293),(.95,.255),(.979,.308),(1.039,.305),(1.046,.26),(.935,.216)],'4c7263',2,20)
hoop(-6.31,.817,3.96,.308,cream,.021)
bush(-6.31,.954,3.96,1.335,1)
finish()
start('Tub_L','浅柳篓 · 金盏花')
basket(-5.34,0,4.19,.423,.331);bush(-5.34,.262,4.19,.81,2)
finish()
start('Cask_R','邮运木箱 · 皮带')
box(6.31,.372,3.96,.921,.737,.864,oak,10,.022)
box(6.31,.764,3.96,.963,.107,.902,ced)
for i in [-1,1]:
 x=6.31+i*.271
 box(x,.825,3.96,.079,.021,.912,wal,4)
 box(x,.431,4.416,.079,.793,.023,wal,4)
 box(x,.593,4.431,.109,.114,.016,gold,13)
basket(6.31,.819,3.96,.378,.277);bush(6.31,1.034,3.96,.687)
finish()
start('Tub_R','待交付包裹 · 棉绳')
for i in range(2):
 x=5.34+.049*i;y=.153+.304*i
 box(x,y,4.19,.833-.147*i,.302,.68-.117*i,['b5864b','cda575'][i],4,.031,.047)
 for s in [-1,1]:
  box(x+s*.209,y+.155,4.19,.025,.016,.684-.117*i,cream,1)
  box(x+s*.209,y,4.537-.0585*i,.024,.309,.015,cream,1)
box(5.364,.622,4.179,.171,.012,.251,cream,6,.002,None,.245)
finish()
# Reference shell: preserve game pivots and expose the original architecture for alignment.
ref=bpy.data.collections.new('Existing shell • alignment only')
scene.collection.children.link(ref)
with open(W/'before.bin','rb') as f:
 for row in (W/'before.tsv').read_text().splitlines():
  name,slot,shader,tex,width,n,k,_=row.split('\t');n=int(n);k=int(k)
  pts=np.fromfile(f,'<f4',3*n).reshape(-1,3);f.seek(n*28,1)
  ids=np.fromfile(f,'<i4',k).reshape(-1,3)
  if name in groups or name.startswith('Roof_'):continue
  if name in ['Lantern_LFront','Lantern_RFront'] and slot=='oak':
   pts[:,1]=np.minimum(pts[:,1],8.22-.34*np.abs(pts[:,0]+pivot[name][0])-pivot[name][1]-.002)
  data=bpy.data.meshes.new('Guide '+name);data.from_pydata(pts[:,[0,2,1]]*[1,-1,1],[],ids[:,::-1]);data.update()
  obj=bpy.data.objects.new('Guide '+name,data);obj.location=xyz(pivot[name]);ref.objects.link(obj)
  col={'oak':wal,'cedar':ced,'lime':'e3c79e','canvas':green,'granite':'777577','moonsilk':'82c4bd','metal':gold}.get(slot,'a67a53')
  data.materials.append(material(col,1))
# Preserve the editable file independently, never write the open main file.
scene['export_modules']=len(groups)
scene['artwork']='Botanical dispensary • Windford'
print('objects',len(objects),'sockets',len(groups),'faces',sum(len(o.data.polygons) for o in objects))
