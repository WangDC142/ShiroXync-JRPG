# SPDX-License-Identifier: CC0-1.0
# ShiroSync | Night shift. Original modular architecture, Blender 5
# blender -b --factory-startup -P build_library.py -- path/to/project path/to/export
# Coordinates are centimetres, x east / y up / z toward the near side in Godot.
# All meshes in the library are directly editable. Each asset has its own collection.
import bpy, bmesh, sys, math, os, random, struct, json
from math import sin,cos,atan2,pi,sqrt,tau
from mathutils import Vector,Matrix
from pathlib import Path
args=sys.argv[sys.argv.index('--')+1:]
game=Path(args[0]).resolve()
out=Path(args[1]).resolve()
out.mkdir(exist_ok=True,parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.unit_settings.system='METRIC'
scene.render.engine='BLENDER_EEVEE'
scene.world=bpy.data.worlds.new('Twilight')
scene.world.color=(.04,.07,.13)
r=random.Random(77)
X=Vector((1,0,0));Y=Vector((0,1,0));Z=Vector((0,0,1))
V=Vector
def ac(v):return (v[0]*.01,-v[2]*.01,v[1]*.01)
def col(a):
 if isinstance(a,str):return tuple(int(a[i:i+2],16)/255 for i in [0,2,4])
 return a
def lin(a):return tuple(x**2.2 for x in col(a))
def gaxis(k):return (k[0],k[2],-k[1])
axes=Matrix.Identity(3)
def rot(k,t):return Matrix.Rotation(t,3,k)
entries={}
mats={}
atlas={'metal':bpy.data.images.load(str(game/'art/field/materials/alloy.png')),'shops':bpy.data.images.load(str(game/'art/kits/shopfit.png')),'street':bpy.data.images.load(str(game/'art/kits/pavements.png'))}
def mat(kind,c,g):
 k=(kind,c,round(g,3))
 if k in mats:return mats[k]
 ink=lin(c)
 m=bpy.data.materials.new('M.%02d_%s_%0.2f'%(kind,c,g))
 m.diffuse_color=(*ink,1)
 m['map']=kind;m['srgb']=c;m['lamp']=g
 m.use_nodes=True
 nodes=m.node_tree.nodes; links=m.node_tree.links; base=nodes.get("Principled BSDF")
 base.inputs['Base Color'].default_value=(*ink,1)
 base.inputs['Roughness'].default_value=.54
 if g>.1:
  base.inputs['Emission Color'].default_value=(*ink,1)
  base.inputs['Emission Strength'].default_value=g
 if kind>=0:
  im=nodes.new('ShaderNodeTexImage')
  im.image=atlas['metal'] if kind<16 else (atlas['shops'] if kind<40 else atlas['street'])
  im.location=(-670,280)
  mul=nodes.new('ShaderNodeMixRGB');mul.blend_type='MULTIPLY';mul.inputs[0].default_value=1.
  mul.inputs[2].default_value=(*ink,1);mul.location=(-330,270)
  links.new(im.outputs['Color'],mul.inputs[1]);links.new(mul.outputs['Color'],base.inputs['Base Color'])
  if g>.1:links.new(mul.outputs['Color'],base.inputs['Emission Color'])
 mats[k]=m
 return m
def uvpoint(st,kind):
 if kind<0:return st
 i=kind if kind<16 else (kind-24 if kind<40 else kind-40)
 n=4 if kind<40 else 3
 return ((i%n+.02+.96*st[0])/n,1.-(i//n+.02+.96*st[1])/n)
def unpack(u,v,kind):
 if kind<0:return u,v
 i=kind if kind<16 else (kind-24 if kind<40 else kind-40)
 n=4 if kind<40 else 3
 return (u*n-i%n-.02)/.96, ((1.-v)*n-i//n-.02)/.96
def begin(label):
 global group,core,parts,points,faces,meta,offset
 i=len(entries)
 group=bpy.data.collections.new(label)
 scene.collection.children.link(group)
 core=bpy.data.objects.new(label+' | pivot',None);group.objects.link(core)
 core.empty_display_size=.15
 offset=((i%5-2)*6.7, -(i//5)*6.7,0.)
 core.location=offset
 parts=[]
 entries[label]=parts
 points=[];faces=[];meta=[]
def face(pts,t=-1,c="ffffff",g=0,uv=None):
 i=len(points)
 points.extend([ac(j) for j in pts])
 faces.append(list(range(i,i+len(pts))))
 if not uv:uv=[(0,0),(0,1),(1,1),(1,0)] if len(pts)==4 else [(0,0),(0,1),(1,1)]
 meta.append((t,c,g,uv))
def finish(name='Architecture',bevel=0.):
 global points,faces,meta
 if not points:return
 me=bpy.data.meshes.new(group.name+' | '+name)
 me.from_pydata(points,[],faces)
 ob=bpy.data.objects.new(name,me);group.objects.link(ob);ob.parent=core
 inds={}
 uv=me.uv_layers.new(name='Surface')
 for p,(kind,c,g,coords) in zip(me.polygons,meta):
  key=(kind,c,g)
  if key not in inds:
   inds[key]=len(inds);me.materials.append(mat(kind,c,g))
  p.material_index=inds[key]
  for j,st in zip(p.loop_indices,coords):uv.data[j].uv=uvpoint(st,kind)
 if bevel>0.:
  bm=bmesh.new();bm.from_mesh(me)
  bmesh.ops.remove_doubles(bm,verts=bm.verts,dist=.00002)
  bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
  bmesh.ops.bevel(bm,geom=list(bm.edges),offset=bevel*.01,segments=1,profile=.5,affect='EDGES',clamp_overlap=False)
  bm.to_mesh(me);bm.free()
 me.update()
 parts.append(ob);points=[];faces=[];meta=[]
def box(p,d,t=-1,c='ffffff',g=0,rotm=axes):
 a,b,h=[rotm.col[i]*d[i]*.5 for i in range(3)]
 p=V(p)
 for x,y,z in [(a,b,h),(-a,b,-h),(a,-h,b),(a,h,-b),(-h,b,a),(h,b,-a)]:
  q=p+z
  face([q-x+y,q-x-y,q+x-y,q+x+y],t,c,g)
def bar(a,b,w,t=-1,c='ffffff',g=0,deep=0):
 a=V(a);b=V(b)
 v=b-a
 if v.length<.01:return
 m=v.normalized()
 z=m.cross(Y if abs(m.y)<.99 else Z).normalized();y=z.cross(m)
 box((a+b)/2,(v.length,w,deep or w),t,c,g,Matrix([m,y,z]).transposed())
def cylinder(q,rad,high,t=-1,c='ffffff',g=0,n=12,top=None,ax=axes):
 if top==None:top=rad
 q=V(q)
 end=q+ax.col[1]*high
 for j in range(n):
  a=tau*j/n;b=tau*(j+1)/n
  m=ax@V((cos(a),0,sin(a)));k=ax@V((cos(b),0,sin(b)))
  face([end+m*top,end+k*top,q+k*rad,q+m*rad],t,c,g,[(0,0),(1,0),(1,1),(0,1)])
  if top>0:face([end,end+k*top,end+m*top],t,c,g)
  if rad>0:face([q,q+m*rad,q+k*rad],t,c,g)
def disc(q,rad,high,t=-1,c='ffffff',g=0,n=20):cylinder(q,rad,high,t,c,g,n,ax=rot(X,pi/2))
def arc(x,y,z,rx,ry,w,depth,t,c,g=0,a=0,b=pi,n=18):
 last=None
 for j in range(n+1):
  u=a+(b-a)*j/n;q=(x+rx*cos(u),y+ry*sin(u),z)
  if last:bar(last,q,w,t,c,g,depth)
  last=q
def textsign(txt,at,size,c,glow=.9,depth=.65,ft='NotoSansSC'):
 finish("Joinery")
 font=bpy.data.curves.new('Neon lettering','FONT')
 if ft not in facecache:facecache[ft]=bpy.data.fonts.load(str(game/'fonts'/(ft+'.ttf')))
 font.font=facecache[ft];font.body=txt;font.align_x='CENTER';font.align_y='CENTER'
 font.size=size*.01;font.extrude=depth*.01;font.bevel_depth=.0032;font.bevel_resolution=0
 font.resolution_u=3;font.space_character=1.12
 ob=bpy.data.objects.new(txt,font);group.objects.link(ob);ob.parent=core
 ob.location=ac(at);ob.rotation_euler=(pi/2,0.,0.)
 ob.data.materials.append(mat(-1,c,glow))
 parts.append(ob)
facecache={}
white='ffffff';ink='172332';dark='253348';mid='465568';iron='bac5cf';cream='ddd6bf';warm='ffcf79';milk='fff3bf'
mint='91f6f6';jade='476673';sign='e5885b';gold='e9b779';clay='9a5544';wine='692f38';coffee='432a26'
def trim(p,w,h,d=3.,c=gold,t=3,g=0):
 x,y,z=p
 for side in [-1,1]:
  box((x+side*w/2,y,z),(d,h+d,d*1.5),t,c,g)
  box((x,y+side*h/2,z),(w+d,d,d*1.5),t,c,g)
def ledge(x,y,z,w,deep=18):
 box((x,y,z),(w,7,deep),0,iron)
 box((x,y+2,z+deep*.5),(w+2,1.7,2),-1,gold,.14)
def archwin(x,y,z,w,h,col=milk,style=28):
 box((x,y,z),(w,h,6),style,white,.24)
 trim((x,y,z+4),w,h,4,iron,0)
 for i in [-1,1]:
  box((x+i*w*.25,y,z+4),(1.3,h-7,2),-1,col,.46)
 for j in range(3):
  box((x,y-h*.35+j*h*.275,z+5),(w-4,2.2,3),0)
 ledge(x,y-h*.5-3,z+5,w+12)
def pier(x,y,z,h,w=18.,t=0):
 box((x,y+h*.5,z),(w,h,w*1.25),t)
 for hh in [4.,h*.18,h-5]:
  box((x,y+hh,z),(w+5,7.,w*1.25+6),0)
  box((x,y+hh+3,z),(w+6,1.7,w*1.25+7),3)
 for s in [-1,1]:box((x+s*w*.32,y+h*.56,z+w*.63),(1.7,h*.66,2.),3,white,.14)
def roof(x,y,z,w,d,h,peak=False,tint=white):
 # front pitches slope up toward the ridge, real fascias on all four sides
 for s in [-1,1]:
  a=V((x-w/2,y,z+s*d/2));b=V((x-w/2,y+h,z))
  width=w/max(2,round(w/106)); bays=round(w/width)
  for j in range(bays):
   m=a+X*(j*width+width/2);k=b+X*(j*width+width/2)
   box((m+k)/2,(width+1.,7.,(m-k).length),34,tint,0,rot(X,atan2(s*h,d/2)))
   bar(m-X*width/2+Y*4,k-X*width/2+Y*4,3.7,0,iron)
  bar(a,a+X*w,8.,0,iron,0,10.)
  bar(a-Y*5,a+X*w-Y*5,1.9,3,white,.12)
  for v in [0,w]:bar(a+X*v,b+X*v,9.,0)
  for j in range(1,round(w/17)):
   p=a+X*j*17
   if s>0:disc(p+Z*4,3.4,2.,3,cream,0,6)
 for s in [-1,1]:
  q=V((x+s*(w/2-8),y-4,z))
  face([q-Z*d/2,q+Z*d/2,q+Y*h],13)
 bar((x-w/2-6,y+h,z),(x+w/2+6,y+h,z),12.,0,iron,0,13.)
 if peak:
  for s in [-1,1]:
   box((x+s*(w/2+1),y+h+8,z),(8,17,10),3,gold)
def aircon(x,y,z):
 box((x,y,z),(51,36,26),0,iron)
 box((x,y,z+14),(47,31,2.5),14)
 disc((x-6,y,z+16),13,3,-1,ink)
 for j in range(8):
  u=j*pi/4
  bar((x-6+2*cos(u),y+2*sin(u),z+19),(x-6+10*cos(u+.3),y+10*sin(u+.3),z+19),3.,0,cream)
 for y1 in range(-10,12,4):box((x+15,y+y1,z+16),(10,1,3),-1,iron)
def bulbs(x,y,z,w,clr):
 for j in range(6):box((x-w*.41+j*w*.164,y,z),(4.,3.,4.),-1,clr,.92)
# Shops: a street-level open bay with real depth and balcony, upper apartment, roof
for n,label,legend in [(0,'repair','青禾修配'),(1,'ramen','阿满面馆'),(2,'pharmacy','灯芯药局'),(3,'tenement','')]:
 begin(label)
 w=[309,313,230,234][n]; d=[190,224,175,205][n]
 h=[226,252,208,248][n]; shop=[26,25,27,24][n]
 c=[mint,warm,mint,milk][n]
 box((0,h/2,-d/2-28),(w,h,d-51),13,[iron,'ecd0b3','dfdfcb','c1c6ce'][n])
 box((0,25,-d/2+3),(w+6,48,d),4,iron)
 for s in [-1,1]:
  box((s*(w/2-8),h/2,-d/2),(18,h,d),32 if n==3 else 13,cream)
 finish('Masonry',1.3)
 for s in [-1,1]:
  for k in [0,1,2]:
   box((s*(w/2+2),h*.66,-d*.23-k*d*.27),(4,59,d*.21),[28,7,28,7][n],iron,.27)
  box((s*(w/2+3),h*.66,-d*.49),(3,3,d*.8),0)
  pier(s*(w/2-6),0,0,h,13 if n!=2 else 10,2 if n in [1,3] else 0)
 for yy in [46,121,h-26,h-6]:
  box((0,yy,-d/2+3),(w+17,8,d+14),0)
  box((0,yy+3,-d/2+3),(w+18,2,d+16),3)
 for side in [-1,1]:
  box((side*w*.346,68,-20),(w*.246,108,13),shop if side<0 else [31,27,30,24][n],white,.28)
  trim((side*w*.346,68,-12),w*.247,105,5,white,0)
  box((side*w*.35,23,1),(w*.26,35,40),[31,33,33,33][n])
  box((side*w*.35,42,1),(w*.28,6,48),2)
  for j in range(3):
   q=V((side*w*.345+(j-1)*17,45,1+j%2*7))
   cylinder(q,5+r.random()*2,6+j*2,3 if n==0 else 14,cream,n=7)
   cylinder(q+Y*(6+j*2),4.,4,-1,[c,cream,clay][j],.14,n=8)
 for k in range(4):
  x=(k-1.5)*w*.101
  box((x,56,-13),(w*.10,110,9.),[28,24,28,24][n] if k in [0,3] else [26,25,27,24][n],white,.32)
  box((x-w*.05,56,-7),(3.,110,4),2,iron)
 box((0,6,4),(w*.48,12,31),4)
 box((0,13,-1),(w*.44,5,23),2)
 for s in [-1,1]:
  pier(s*w*.216,0,-3,129,9,2)
  box((s*w*.214,80,3),(2,69,3),-1,c,.9)
  bar((s*(w*.5-5),74,3),(s*(w*.5-5),124,53),5,3)
 box((0,124,13),(w+28,8,99),0)
 for j in range(4):
  xx=(j-1.5)*(w+30)/4
  box((xx,135,21),((w+30)/4+.4,5,95),34 if n!=2 else 6,white,0,rot(X,.23))
  box((xx,114,65),((w+30)/4,15,3),6 if n in [1,2] else 0,white)
 box((0,123,67),(w+35,5,7),0)
 box((0,124,71),(w+35,1.5,2),-1,c,.9)
 for j in range(5):
  x=(j-2)*(w*.19)
  box((x,104,36),(5,15,5),3)
  cylinder((x,95,36),9.,10.,-1,c,.95,10,7.)
  cylinder((x,105,36),8.,6.,0,iron,0,10,4.)
 box((0,h-48,-22),(w-17,90,45),13,white)
 for j in range(3):
  x=(j-1)*w*.299
  archwin(x,h-42,3,w*.23,49 if n!=2 else 40,c,[28,7,24,28][n] if j!=0 else [31,24,28,7][n])
 for s in [-1,1]:
  box((s*w*.453,h-41,7),(7,79,13),2 if n%2 else 0)
 if legend:
  box((0,155,52),(w*.56+12,44,10),0,iron)
  box((0,155,59),(w*.56+6,40,4),-1,[ink,wine,'173235',ink][n])
  trim((0,155,62),w*.56+4,39,2,white,3,.11)
  textsign(legend,(0,155,65),33 if n!=2 else 27,c,1.)
 if n in [0,2,3]:
  aircon(-w*.346,h-63,26)
  for s in [1,-1]:
   bar((w*.46*s,2,12),(w*.46*s,h+2,12),5,1)
 else:
  for j in range(5):
   px=(j-2)*w*.16
   box((px,97,57),(w*.16-2,34,2),6,'ef9978')
   box((px,80,57),(w*.16-2,2,3),3)
 roof(0,h+4,-d*.5,w+32,d+60,74+11*n,True,[white,'d9ddfa','a2bcb5','acb8c9'][n])
 # Dormer, air stack and rooftop aerials at real depths
 if n!=2:
  x=w*.19
  box((x,h+45,-22),(67,50,61),13)
  archwin(x,h+44,10,48,33,c,7 if n==1 else 28)
  roof(x,h+72,-20,86,85,18)
 x=-w*.28
 box((x,h+76,-d*.65),(32,72,34),13)
 for k in [83,104,114]:box((x,h+k,-d*.65),(38,4,41),0)
 for j in [-1,1]:cylinder((x+8*j,h+114,-d*.65),6,13+6*j,0,n=8)
 bar((w*.38,h+28,-d*.73),(w*.38,h+148,-d*.73),2.3,0)
 for j in range(3):bar((w*.38-16,h+128+j*7,-d*.73),(w*.38+12,h+128+j*7,-d*.73),1.2,-1,iron)
 finish('Upper storey and sloped clay tile')
# Art deco elevated concourse - gate opens through the entire body
begin('clockgate')
for s in [-1,1]:
 x=s*154
 box((x,118,-66),(83,236,140),13,iron)
 box((x,258,-64),(67,60,126),0,iron)
 box((x,294,-66),(77,16,138),0)
 for hh,w in [(9,98),(28,91),(181,91),(221,94),(243,87)]:
  box((x,hh,-63),(w,9,154),4,iron)
  box((x,hh+4,-63),(w+3,2.5,156),3)
 finish('Stone pylons',1.4)
 for s2 in [-1,1]:pier(x+s2*31,25,14,192,11.)
 for hh in [93,145,263]:
  box((x,hh,10),(46,56 if hh!=263 else 36,12),29,iron,.18)
  for j in range(4):
   box((x-15+j*10,hh,18),(3,41 if hh!=263 else 24,3),-1,milk if j in [1,2] else warm,.92)
 box((x,300,-66),(54,8,107),3)
 cylinder((x,302,-66),25,38,0,iron,0,8,6)
 cylinder((x,340,-66),4,38,3)
 cylinder((x,377,-66),3,14,-1,sign,1.,8,1.)
 for z in [0,-68,-137]:
  pier(s*104,2,z,144,14)
for z in [-136,-98,-49,-1,12]:
 arc(0,132,z,108,103,17,14,0,white,n=24)
 arc(0,132,z+8,100,95,3,4,-1,mint,.87,n=22)
for j in range(20):
 a=pi*j/20;b=pi*(j+1)/20
 m=V((cos((a+b)*.5),sin((a+b)*.5),0))
 box(V((0,132,-64))+m*117,(20.,24.,144),4,cream,0,rot(Z,(a+b)*.5-pi/2))
 box(V((0,132,15))+m*118,(19.,23.,12),0 if j%2 else 3,iron,0,rot(Z,(a+b)*.5-pi/2))
box((0,258,-60),(232,52,139),13)
for i in range(9):box(((i-4)*23,261,13),(20,34,7),28,white,.33)
roof(0,289,-64,258,168,58,True)
box((0,258,34),(150,36,15),14)
trim((0,258,43),147,33,2,white,3)
textsign('旧环线  07',(0,258,45),27,milk)
for z in [0,3,6,8]:disc((0,193,25+z*2),[40,37,33,28][[0,3,6,8].index(z)],5,3 if z in [0,6] else -1,ink if z==3 else (milk if z==8 else white),.88 if z==8 else 0,n=32)
for j in range(12):
 v=V((cos(j*pi/6),sin(j*pi/6),0));p=V((0,193,47))
 bar(p+v*21,p+v*25,2,-1,ink)
bar((0,193,49),(-14,187,49),2.8,-1,ink);bar((0,193,49),(6,216,49),2,-1,ink)
finish('Open vault | fanlights | station dial')
# A modular maintenance tram. Vehicle body has rounded ends and a swept roof.
begin('tram')
for j,(h,d,w) in enumerate([(12,108,692),(29,125,711),(61,137,716),(113,138,717),(135,128,709),(145,103,695)]):
 box((0,h,0),(w,21 if j!=2 else 56,d),0 if j not in [2,3] else 1,white)
finish('Rolled steel coachwork',3.3)
for s in [-1,1]:
 for j in range(-5,6):
  x=j*61
  if abs(j)==4:
   box((x,80,s*70),(57,118,5),14)
   for side in [-1,1]:
    box((x+side*13.7,80,s*74),(25,110,2),0)
    box((x+side*13.7,101,s*76),(20,48,3),28,white,.22)
    box((x+side*2,65,s*78),(1.,68,1.),-1,warm,.65)
   box((x,138,s*69),(51,4.,4.),-1,milk,.96)
  else:
   box((x,96,s*69),(56,60,6),0)
   box((x,96,s*73),(49,46,3),28 if j%3 else 7,white,.42)
   box((x,106,s*76),(48,2,2),-1,dark)
   box((x-10,96,s*76),(2,46,2),-1,dark)
   box((x,58,s*69),(60,5,4),-1,gold,.28)
 for h in [29,129]:box((0,h,s*68),(683,3.8,5),3)
 for v in [-1,1]:
  disc((v*339,62,s*68),9,5,-1,sign,.9)
  disc((v*297,17,s*49),16,7,0,mid)
  disc((v*249,17,s*49),16,7,0,mid)
for j in [-1,1]:
 box((151*j,160,0),(106,18,78),14)
 for k in range(11):box((151*j+(k-5)*8,171,0),(4,4,59),0)
for v in [-1,1]:
 bar((0,155,v*17),(-47,200,v*17),3.,0)
 bar((-47,200,v*17),(0,231,v*17),3.,0)
box((0,231,0),(9,4,70),0)
textsign('07',(0,48,74),22,cream,.55,.4,'Rajdhani-Bold')
finish('Route plates and pantograph')
# Office, street and industrial props
begin('bureau')
box((0,29,0),(179,52,69),33,iron)
for s in [-1,1]:box((s*66,31,0),(44,61,72),2)
box((0,65,0),(194,8,84),2)
finish('Walnut counter',1.2)
for s in [-1,1]:
 for j in range(3):
  box((s*66,13+j*18,37),(42,16,4),14)
  box((s*66,15+j*18,40),(16,2,3),3)
for x in [-40,31]:
 box((x,88,-11),(5,38,5),0)
 box((x,98,-6),(63,38,6),0)
 box((x,98,-2),(57,33,2),10,white,.66)
 box((x,70,17),(43,3,17),11)
for j in range(4):
 box((76,70+j*3.5,2),(25,3,38),-1,[cream,wine,cream,jade][j],0,rot(Y,.075*j))
for s in [-1,1]:box((0,63+s*3,43),(190,1.3,1.7),3)
finish('Work surfaces')
begin('control')
box((0,118,-40),(145,234,78),14,iron)
finish('Shell',3)
for s in [-1,1]:pier(s*68,0,0,238,11)
for j in range(2):
 for k in [-1,1]:
  box((k*31,51+j*106,0),(58,93,6),[31,30,26,37][2*j+(1 if k>0 else 0)],white,.16)
  for m in range(4):box((k*31+(m-1.5)*11,96+j*106,6),(7,3,4),-1,[sign,mint,milk,mint][m],.91)
for j in range(6):box((0,212+j*4,1),(112,2,6),0)
finish('Terminal modules')
begin('archbay')
for s in [-1,1]:
 pier(98*s,0,-9,302,22,4)
 box((s*97,152,6),(9,192,6),3)
 box((s*97,145,11),(3,170,2),-1,warm,.63)
 for k in [37,182,216,296]:box((s*98,k,-9),(34,9,47),0)
box((0,36,-22),(194,71,14),14)
box((0,36,-11),(174,57,7),29)
for k in range(3):
 box((0,70+k*9,-5),(206,6,43),3 if k==0 else 0)
for n in range(5):box(((n-2)*33,177,-28),(4.6,197,9),0)
for k in [128,224,284]:box((0,k,-25),(187,5,8),0)
arc(0,213,-10,91,76,13,16,0,white,n=20)
arc(0,213,1,85,69,3,2,3,white,.3,n=20)
for j in range(9):
 u=(j+1)*pi/10
 bar((0,213,-1),(88*cos(u),213+70*sin(u),-1),3,3)
box((0,304,-8),(219,18,55),13)
ledge(0,318,-8,228,76)
finish('Glazed bay')
begin('indicator')
for j in range(8):
 h=[0,5,14,26,57,119,139,154][j]
 rr=[19,16,12,8,6,5,6,4][j]
 cylinder((0,h,0),rr,[5,9,12,31,62,20,15,11][j],3 if j in [1,3,6] else 0,n=10,top=rr*.84)
for s in [-1,1]:
 bar((0,106,0),(s*39,142,0),4,0)
 bar((0,139,0),(s*44,145,0),5,0)
 cylinder((s*38,134,0),14,12,0,iron,0,8,6)
 cylinder((s*38,109,0),8,25,-1,milk,1,8,12)
 cylinder((s*38,105,0),4,4,3,white,0,8,10)
 for a in [-1,1]:bar((s*38+a*8,108,2),(s*38+a*12,134,2),2.,0)
finish('Yoke lamps')
begin('chiller')
for a in range(16):
 u=a*tau/16
 m=V((cos(u),0,sin(u)));at=m*69
 box(at+Y*88,(27,144,5),31 if a%4==0 else 28,iron,.17,rot(Y,pi/2-u))
 bar(at+Y*28+m*4,at+Y*143+m*4,3.5,-1,mint,.9)
 if a%2==0:bar(at+Y*21+m*8,at+Y*154+m*8,7.,0)
for h,rr,hei,t in [(0,81,13,0),(13,78,11,3),(24,72,6,0),(147,74,11,0),(158,81,7,3),(165,78,12,0),(177,57,16,14),(192,36,9,11)]:cylinder((0,h,0),rr,hei,t,n=24)
for j in range(3):
 cylinder((0,177+7*j,0),60,2,-1,mint,.9,24)
finish('Cooling tower')
begin('ticket')
box((0,63,-14),(69,126,34),0,iron)
finish('Ticket kiosk',2)
box((0,65,5),(60,107,5),37,white,.42)
for s in [-1,1]:box((s*34,63,5),(2,116,2),3)
box((0,124,0),(77,7,47),0)
box((0,124,25),(60,3,3),-1,milk,1)
finish('Interface')
begin('shelter')
for s in [-1,1]:
 pier(106*s,0,-6,139,12)
 bar((s*106,77,-5),(s*106,141,64),6,0)
for j in range(4):
 x=(j-1.5)*48
 box((x,72,-11),(46,108,4),28 if j!=0 else 36,iron,.25)
 box((x-23,73,-7),(3,128,5),0)
box((0,140,25),(250,10,106),0)
box((0,148,25),(240,12,88),5)
box((0,141,80),(231,3,3),-1,milk,.95)
box((0,37,12),(182,9,39),2)
for x in [-74,74]:box((x,18,11),(9,36,29),0)
textsign('07    新九龙区',(0,112,1),21,milk,.95)
finish('Canopy')
# A civic sign made of backed channel lettering, readable from a low angle
for key,caption,lamp in [('bureau07','第七治安局',milk),('archives','冷存档案',mint),('rail07','旧环线    07',milk),('night','夜间营业',warm),('hall','牵引控制',warm),('sink','封锁区',sign)]:
 begin(key)
 box((0,0,0),(183,47,9),14)
 box((0,0,5),(174,39,3),-1,ink)
 trim((0,0,7),176,41,2,white,3,.25)
 textsign(caption,(0,0,10),29,lamp,.94,.45)
 finish('Transit signage')
# Serialize evaluated vertices. Units in m. UV2.x tracks tile, UV2.y tracks emission.
bpy.context.view_layer.update()
deps=bpy.context.evaluated_depsgraph_get()
with (out/'kit.bin').open('wb') as f:
 f.write(struct.pack('<I',len(entries)))
 for name,obs in entries.items():
  verts={};inds=[]
  for ob in obs:
   e=ob.evaluated_get(deps);me=e.to_mesh()
   me.calc_loop_triangles()
   tm=e.matrix_local
   nm=tm.to_3x3().inverted().transposed()
   uvl=me.uv_layers.active
   for tri in me.loop_triangles:
    material=me.materials[tri.material_index]
    kind=material['map'];ink=col(material['srgb']);light=material['lamp']
    normal=gaxis((nm@tri.normal).normalized())
    for i in reversed(tri.loops):
     pos=gaxis(tm@me.vertices[me.loops[i].vertex_index].co)
     u,v=unpack(*uvl.data[i].uv,kind) if uvl else (.5,.5)
     st=(min(1,max(0,u)),min(1,max(0,v)))
     key=(*pos,*normal,*st,float(kind),light,*ink,1.)
     if key not in verts:verts[key]=len(verts)
     inds.append(verts[key])
   e.to_mesh_clear()
  f.write(struct.pack('<I',len(name)));f.write(name.encode('ascii'));f.write(struct.pack('<II',len(verts),len(inds)))
  for values in verts:f.write(struct.pack('<14f',*values))
  f.write(struct.pack('<%dI'%len(inds),*inds))
  print("MODEL",name,len(verts),len(inds)//3,flush=True)
for im in atlas.values():im.pack()
# Freeze the sign shapes, avoiding any external file dependency on fonts.
bpy.ops.object.select_all(action='DESELECT')
letters=[o for o in bpy.data.objects if o.type=='FONT']
for o in letters:o.select_set(True)
if letters:
 bpy.context.view_layer.objects.active=letters[0]
 bpy.ops.object.convert(target='MESH')
for ft in list(bpy.data.fonts):
 if not ft.users:bpy.data.fonts.remove(ft)
bpy.ops.object.select_all(action='DESELECT')
for scr in bpy.data.screens:
 for area in scr.areas:
  if area.type=='VIEW_3D':
   area.spaces.active.region_3d.view_distance=11.
   area.spaces.active.region_3d.view_location=(0,-3,1.5)
   area.spaces.active.shading.color_type='TEXTURE'
   area.spaces.active.overlay.show_overlays=False
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'NightShift.blend'),compress=True)
print("SHIROSYNC KIT READY",len(entries))
