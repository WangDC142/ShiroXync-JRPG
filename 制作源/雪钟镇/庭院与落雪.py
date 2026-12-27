from valley import *
import valley
from detailing import furnish
from PIL import Image,ImageDraw
# Replay street placement without writing terrain or changing the navigation bake.
def heights():
 valley.field=np.fromfile(OUT/'雪谷高程.raw','<f4').reshape(1024,1024)
valley.terrain=heights
stands=[]
def capture(n,x,y,z,h,variant=0):
 if n.name=='GardenFirs':stands.append((x,y,z,h))
 pine(n,x,y,z,h,variant)
valley.pine=capture
surface();wilds();furnish()
assert len(stands)==37,len(stands)
def raster(shapes):
 im=Image.new('L',(1536,1536));pen=ImageDraw.Draw(im)
 def poly(ring,v):pen.polygon([((x+64)*12,(z+56)*12) for x,z in ring.coords],fill=v)
 for shape in shapes:
  for g in parts(shape):
   poly(g.exterior,255)
   for hole in g.interiors:poly(hole,0)
 return np.asarray(im,dtype='f')/255
houses=[box(l['x']+a,l['z']+b,l['x']+c,l['z']+d) for l in lots for a,b,c,d in l['slabs']]
objects=raster([g for g,y in blocks]+houses)
canopy=raster([P(x,z).buffer(h*.169) for x,y,z,h in stands])
streets=raster([road(p,w) for h,p,w in paving]+[circle(x,z,r) for h,x,z,r in plazas])
ao=.58*gaussian_filter(objects,2.6)+.49*gaussian_filter(objects,9)+.31*gaussian_filter(canopy,6)+.22*gaussian_filter(raster(houses),22)
border=.5+.5*(np.exp(-edt(1-streets)/6.4)-np.exp(-edt(streets)/4.5))
rng=np.random.default_rng(683)
variation=sum(zoom(rng.normal(size=(n,n)),1536/n)*k for n,k in [(16,.12),(64,.085),(192,.05),(512,.026)])
channels=np.stack([ao,border,.5+variation],axis=2)
Image.fromarray(np.clip(channels*255,0,255).astype('uint8')).save(OUT/'valley_field.png')
PALETTE.update(Leaf=.42,Golden=.7)
tree=Node('GardenFirs')
R=random.Random(185);u=R.uniform
for x,y,z,h in stands:
 tree.tube(x,y+h*.418,z,.038*h,.008*h,.90*h,'Bark',8)
 radius=u(.209,.248)*h
 for j in range(7):
  t=j/7; level=y+h*(.285+.71*t); length=radius*(1-.87*t)
  count=13-j
  for k in range(count):
   a=j*2.398+2*pi*(k+u(-.21,.21))/count
   rr=length*u(.74,1.16);wid=rr*u(.29,.48);drop=rr*u(.32,.62)
   def v(f,d,e):
    return x+cos(a)*rr*f-sin(a)*wid*d,level-drop*f+rr*e,z+sin(a)*rr*f+cos(a)*wid*d
   tone=R.choice(['Fir','Fir','Pine'])
   snow=R.choice(['HardSnow','Frost','Powder'])
   for f,w,b in [(.0,.79,.68),(.32,.91,.91),(.61,.54,1.1)]:
    mid=v(f,0,.14);tip=v(b,0,-.03)
    for sign in [-1,1]:
     left=v(f+.18,w*sign,-.091);end=v(b-.05,.56*w*sign,-.14)
     tree.face(tone,[mid,left,end,tip])
     tree.face('Fir',[left,v(f+.25,0,-.19),end])
     if R.random()<.82:
      pts=[v(f,0,.156),v(f+.19,w*sign*.89,-.025),v(b-.14,w*sign*.49,-.038),v(b-.095,0,.044)]
      tree.face(snow,pts if sign>0 else pts[::-1])
 tree.tube(x,y+h*.927,z,.041*h,.002*h,.154*h,'Frost',7)
# Small ground clusters stay clear of steps, entrances and paving.
paths=sh.union_all([road(p,w) for h,p,w in paving]+[circle(x,z,r) for h,x,z,r in plazas]+houses+[cutline(x,z,X,Z,w+.6) for key,x,z,X,Z,w,lo,hi,n,pad in flights])
sh.prepare(paths)
def tuft(x,y,z,s,berries):
 for j in range(13):
  a=j*2.4;dx,dz=cos(a),sin(a);length=s*u(.14,.41);height=s*u(.096,.36)
  def q(t,w,b):return (x+dx*t*length-dz*w*s,y+b*height,z+dz*t*length+dx*w*s)
  tone=R.choice(['Pine','Fir','Leaf','Golden' if j%4==0 else 'Pine'])
  tree.face(tone,[q(0,0,-.1),q(.54,.088,.75),q(1,0,1),q(.52,-.077,.63)])
  tree.face('Frost' if j%4==1 else tone,[q(.18,0,.31),q(.53,.05,.85),q(.97,0,1.01)])
 if berries:
  for j in range(4):
   a=j*2.4;dx,dz=cos(a)*s*.19,sin(a)*s*.19
   b=(x+dx,y+u(.29,.53)*s,z+dz)
   tree.beam((x,y,z),b,.025,.022,'Bark')
   for k in [-1,1]:tree.tube(b[0]+.041*s*k,b[1]+.029*s*k,b[2],.065*s,.047*s,.097*s,'Blossom' if k==1 else 'Banner',5)
for x,y,z,h in stands:
 for j in range(8):
  a=u(0,6.28);r=u(.105,.24)*h
  X,Z=x+r*cos(a),z+r*sin(a)
  if not paths.contains(P(X,Z)):tuft(X,y+.06,Z,u(.65,1.32),j%3==0)
for x,z,s in [(-.12,13.25,1.18),(11.08,5.44,.89),(-27.91,4.57,.78),(-43.36,-10.71,.64),(16.06,-14.98,.76)]:
 y=MAIN if z>0 else WEST if x<0 else HIGH
 for j in range(14):
  a=j*2.4;r=u(.44,.86)*s
  tuft(x+r*cos(a),y+.48,z+r*sin(a),u(.48,.95),j%3==1)
for name,g,y in levels:
 for line in parts(g.difference(paths.buffer(.18))):
  edge=line.exterior
  for j in range(int(edge.length/2.4)):
   point=edge.interpolate(u(0,1),normalized=True)
   if not line.buffer(-.04).is_empty and paths.distance(point)<.35 and objects[min(1535,int((point.y+56)*12)),min(1535,int((point.x+64)*12))]<.1:
    tuft(point.x,y,point.y,u(.38,.86),j%6==1)
print(export(tree,OUT/'庭院雪松.glb'))


