"""Blender 5.x, batch only. Build a metric library of freestanding pieces.
The runtime uses UV.x as the hand-assigned surface ID and UV.y as local patina.
Author in Godot axes and convert once on the way to Blender and glTF."""
import bpy, os, math, random
from mathutils import Vector as V
from pathlib import Path
from math import pi, sin,cos,tau
home=Path(os.environ['GAME_ROOT'])/'制作源/幽邃地窟'
out=Path(os.environ['HOLLOW_ART'])
bpy.ops.wm.read_factory_settings(use_empty=True)
rng=random.Random(48309)
R=rng.uniform
STONE,METAL,GOLD,WOOD,RED,FIRE,TURQ,MINT,BONE,ROOT,LEAF,GLASS,DARK,SLATE,FROST=range(15)
def begin(n):
    global verts,faces,marks,name
    verts=[];faces=[];marks=[];name=n
def finish():
    m=bpy.data.meshes.new(name+'_Carved')
    m.from_pydata([(x,-z,y) for x,y,z in verts],[],faces)
    m.update()
    uv=m.uv_layers.new(name='Patina')
    for f,(t,q) in zip(m.polygons,marks):
        for i in f.loop_indices:uv.data[i].uv=((t+.35)/32,1.-min(.995,q))
    obj=bpy.data.objects.new(name,m)
    bpy.context.collection.objects.link(obj)
    print(name,len(m.polygons))
def poly(ids,t,q=.93):
    faces.append(ids);marks.append((t,q))
def points(v):
    i=len(verts);verts.extend(v);return list(range(i,i+len(v)))
def face(v,t,q=.93):poly(points(v),t,q)
def weld(a,b,t,q=.93):
    for j in range(len(a)):
        k=(j+1)%len(a);poly((a[j],a[k],b[k],b[j]),t,q)
def basis(v):
    a=V(v).normalized()
    b=V((0,0,1)) if abs(a.z)<.93 else V((0,1,0))
    u=a.cross(b).normalized();return u,a.cross(u).normalized(),a
def tube(a,b,r,s,t,n=7,q=.93,phase=0.):
    a=V(a);b=V(b)
    if (b-a).length<.0001:return
    u,v,f=basis(b-a)
    rim=[u*cos(i*tau/n+phase)+v*sin(i*tau/n+phase) for i in range(n)]
    l=points([a+i*r for i in rim]);h=points([b+i*max(.0005,s) for i in rim]);weld(l,h,t,q)
    poly(tuple(reversed(l)),t,q*.74);poly(h,t,min(q*1.05,.99))
def band(x,y,z,r,s,h,t,n=10,q=.93):tube((x,y,z),(x,y+h,z),r,s,t,n,q,pi/n)
def box(x,y,z,w,h,d,t,q=.93):
    a=points([(x+i*w/2,y+j*h/2,z+k*d/2) for j in [-1,1] for i,k in [(-1,-1),(-1,1),(1,1),(1,-1)]])
    weld(a[:4],a[4:],t,q);poly(a[:4][::-1],t,q*.72);poly(a[4:],t,min(q*1.08,.99))
def chain(path,r,t,n=5,shrink=.77):
    for a,b in zip(path,path[1:]):
        tube(a,b,r,r*shrink,t,n);r*=shrink
def loop(center,rx,ry,r,t,n=22,axis=0,start=0.,end=tau):
    x,y,z=center
    prev=None
    for k in range(n+1):
        a=start+((end-start)*k/n)
        at=V((x+cos(axis)*rx*cos(a),y+ry*sin(a),z+sin(axis)*rx*cos(a)))
        ax=V((cos(axis)*cos(a),sin(a),sin(axis)*cos(a)))
        az=V((-sin(axis),0,cos(axis)))
        cur=points([at+r*(ax*cos(i*tau/5)+az*sin(i*tau/5)) for i in range(5)])
        if prev!=None:weld(prev,cur,t)
        prev=cur
def link(x,y,z,length,scale=.12):
    for i in range(length):
        loop((x,y-i*scale*2.14,z),scale*.88,scale*1.40,scale*.24,METAL,9,i*pi/2+.35)
def sash(x,y,z,w,h,seed=0,t=RED):
    prev=None
    for i in range(10):
        v=i/9;cx=x+w*.21*sin(v*7+seed)+w*.32*v*v
        cur=points([(cx+(u/6.-.5)*w*(1-.16*v),y-h*v+(.082*h*R(0,1) if i==9 else 0),z+.10*sin(u*2.4+v*4+seed)*w+.09*h*sin(v*4)*v) for u in range(7)])
        if prev!=None:
            for j in range(6):
                if i==9 and (j+seed)%4==0:continue
                poly((prev[j],cur[j],cur[j+1],prev[j+1]),GOLD if i in [1,8] and j in [0,1,4,5] else t,.83+.16*cos(j*2.3))
        prev=cur
def bell(x,y,z,s,main=False):
    # y is the suspension point, mouth is at -1.23 * scale.
    for a,b,lo,hi,t in [(0,.14,.15,.21,METAL),(.14,.23,.26,.38,GOLD),(.23,.38,.38,.46,METAL),(.38,.44,.48,.49,GOLD),(.44,.92,.46,.56,METAL),(.92,1.06,.56,.65,METAL),(1.06,1.14,.65,.75,GOLD),(1.14,1.22,.76,.75,METAL),(1.22,1.25,.76,.75,GOLD)]:
        band(x,y-b*s,z,hi*s,lo*s,(b-a)*s,t,24 if main else 9)
    tube((x,y-1.19*s,z),(x,y-1.55*s,z),.041*s,.063*s,DARK)
    band(x,y-1.57*s,z,.097*s,.14*s,.16*s,TURQ if main else GOLD,8)
    if main:
        for i in range(16):
            a=i*tau/16
            px=x+sin(a)*.49*s;pz=z+cos(a)*.49*s
            tube((px,y-.43*s,pz),(px+.065*s*sin(a),y-.93*s,pz+.065*s*cos(a)),.021*s,.025*s,GOLD,5)
        for i in [-1,1]:
            loop((x+i*.18*s,y-.068*s,z),.15*s,.16*s,.035*s,GOLD,14)
        loop((x,y-.707*s,z+.523*s),.165*s,.19*s,.028*s,GOLD,16)
        tube((x,y-.88*s,z+.558*s),(x,y-.61*s,z+.51*s),.056*s,.003*s,TURQ,5)
def lamp(x,y,z,s=1.):
    for yy,r0,r1,d,t in [(0,.27,.3,.09,METAL),(.09,.28,.18,.13,GOLD),(.22,.185,.217,.48,FIRE),(.7,.245,.27,.055,GOLD),(.755,.39,.164,.19,METAL),(.945,.165,.075,.065,GOLD),(1.01,.075,.013,.18,METAL)]:
        band(x,y+yy*s,z,r0*s,r1*s,d*s,t,6)
    for i in range(6):
        a=tau*(i+.5)/6
        tube((x+.188*s*cos(a),y+.16*s,z+.188*s*sin(a)),(x+.23*s*cos(a),y+.74*s,z+.23*s*sin(a)),.031*s,.023*s,DARK,5)
    band(x,y+.36*s,z,.212*s,.212*s,.03*s,METAL,6)
def stonebase(y,w,h,x=0.,z=0.):
    for d0,d1,a,b,t in [(0,.16,1.,1.,STONE),(.16,.27,.98,.68,SLATE),(.27,.71,.62,.50,STONE),(.71,.81,.66,.69,METAL),(.81,1.,.85,.7,STONE)]:
        band(x,y+h*d0,z,w*a,w*b,(d1-d0)*h,t,8)
begin("Lantern")
stonebase(-.21,.48,1.31);lamp(0,1.08,0,1.24)
for i in [-1,1]:
    tube((i*.17,1.,0),(i*.58,1.09,0),.039,.02,GOLD)
    sash(i*.435,1.065,0,.118,.53 if i<0 else .73,1+i)
finish()
begin("Beacon")
stonebase(-.37,.34,1.01);lamp(0,.63,0,.97);finish()
begin("Monolith")
stonebase(-.2,.75,.78)
box(0,1.41,0,.77,1.9,.5,STONE)
band(0,2.3,0,.63,.31,.53,STONE,4)
for i in [-1,1]:
    box(i*.306,1.49,.253,.037,1.59,.041,METAL)
    tube((i*.306,2.28,.25),(0,2.67,.25),.038,.019,GOLD)
loop((0,1.82,.27),.18,.27,.042,GOLD,10)
tube((0,.87,.265),(0,1.93,.265),.024,.038,TURQ,5)
sash(-.23,1.47,.335,.14,.76,4)
finish()
begin("Lintel")
for side in [-1,1]:
    x=side*3.06
    stonebase(-.22,.52,1.1,x,.67)
    tube((x,.61,.67),(x,4.07,.58),.262,.217,WOOD,8)
    for h0 in [.88,2.79,3.58,3.86]:band(x,h0,.63,.31,.32,.12,GOLD,8)
    tube((x,2.66,.69),(x-side*1.35,3.88,.64),.125,.158,WOOD,6)
    lamp(side*2.58,2.32,.91,.93)
    tube((side*2.58,3.35,.91),(side*2.58,3.99,.79),.032,.032,METAL)
    sash(side*2.86,3.60,.95,.32,2.27,side)
    sash(side*2.12,3.71,.85,.26,1.07,side+3)
box(0,3.97,.66,7.28,.32,.5,WOOD)
box(0,4.21,.655,7.56,.154,.65,METAL)
box(0,3.78,.94,6.58,.08,.07,GOLD)
for side in [-1,1]:
    tube((side*2.85,4.19,.65),(side*4.06,4.54,.65),.165,.074,GOLD,6)
chain([(x*.38,3.40+.009*x*x,1.03) for x in range(-8,9)],.05,METAL,6,1.)
for k in [-4,-3,-2,-1,1,2,3,4]:
    x=k*.467;y=3.4+.009*(x/.38)**2
    if k%2:sash(x,y,1.055,.135,.42+(k%3)*.105,k)
    else:bell(x,y,1.045,.24)
loop((0,4.01,.99),.46,.46,.064,GOLD)
loop((0,4.01,1.),.33,.33,.025,TURQ)
bell(0,3.56,1.015,.57)
finish()
begin("Reliquary")
# Broken astronomical dial with a suspended, embossed temple bell.
for sign in [-1,1]:
    x=sign*4.33
    stonebase(-.73,1.09,1.76,x,-1.41)
    tube((x,.84,-1.41),(x,7.11,-1.41),.69,.47,SLATE,8)
    for a in [1.29,5.28,6.78]:band(x,a,-1.41,.71,.77,.22,METAL,8)
    band(x,7.01,-1.41,.74,.06,1.54,GOLD,6)
    sash(sign*3.49,6.73,-.56,1.,5.33,sign+1)
    sash(sign*2.66,6.34,-.62,.39,2.82,sign+3)
    link(sign*2.03,7.96,-.44,14,.15)
    bell(sign*2.03,3.44,-.44,.72)
    for k in range(4):
        tube((sign*(3.22+k*.33),.05,-1.41),(sign*(3.22+k*.34),1.25+k*.22,-1.41),.17,.035,METAL)
for rr,thick,t in [(4.01,.32,STONE),(3.81,.087,GOLD),(3.43,.102,METAL),(3.24,.032,TURQ),(2.95,.046,GOLD)]:
    loop((0,4.12,-1.59),rr,rr,thick,t,64)
for k in range(32):
    a=tau*k/32
    def rad(r):return (r*cos(a),4.12+r*sin(a),-1.36)
    tube(rad(3.38),rad(4.46 if k%4 else 5.23),.105 if k%4 else .226,.018,GOLD,5)
    if not k%4:loop(rad(3.61),.19,.19,.052,TURQ,12)
box(0,7.08,-1.1,9.7,.43,.59,WOOD)
box(0,7.31,-1.1,10.,.15,.62,GOLD)
link(0,8.03,-.31,4,.135)
bell(0,6.72,-.29,2.89,True)
for side in [-1,1]:
    tube((side*4.36,7.18,-1.22),(side*.40,6.55,-.39),.066,.052,METAL)
    sash(side*.68,3.35,.70,.34,1.59,side)
finish()
begin("Fetters")
chain([(k*.334,-.91+.009*k*k,0.) for k in range(-10,11)],.041,METAL,5,1.)
for k in [-3,-2,-1,0,2,3]:
    y=-.91+.009*(k*2.6)**2
    if k%2:sash(k*.858,y,0,.22,R(.48,1.46),k)
    else:
        link(k*.858,y,0,3,.08)
        bell(k*.858,y-.49,0,.33 if k else .52)
finish()
for v in range(3):
    begin('Shard'+str(v))
    for j in range(8):
        a=R(0,tau);d=R(.08,.52);r=R(.09,.245);height=R(.42,1.56)*(1.45 if j==0 else 1.)
        b=V((cos(a)*d,-.16,sin(a)*d));top=b+V((cos(a)*d*.78,height,sin(a)*d*.78))
        tube(b,top,r,r*.72,GLASS if j%3 else FROST,5,R(.65,.97))
        tube(top,top+V((.09,r*1.63,.06)),r*.72,.001,TURQ if j%2 else GLASS,5)
    finish()
    begin('Caps'+str(v))
    for j in range(4+v):
        a=R(0,tau);d=R(.03,.51);x=d*cos(a);z=d*sin(a);s=R(.44,1.1);ht=R(.25,.48)*s
        tube((x*.76,-.09,z*.72),(x,ht,z),.046*s,.025*s,BONE,5)
        band(x,ht-.026*s,z,.075*s,.196*s,.042*s,MINT,8)
        band(x,ht+.016*s,z,.195*s,.1*s,.092*s,GLASS,8)
        band(x,ht+.108*s,z,.10*s,.031*s,.029*s,MINT,8)
    finish()
    begin('Talus'+str(v))
    for k in range(6):
        a=R(0,tau);d=R(.05,.52);x=d*cos(a);z=d*sin(a);r=R(.062,.269)
        tube((x,-.08,z),(x+.05,r*R(.19,.94),z),r,r*R(.4,.82),SLATE if k%2 else STONE,5,R(.47,.89))
    finish()
    begin('Veil'+str(v))
    for k in range(8):
        x=R(-1.38,1.38);l=R(.69,3.54);jz=R(.35,.75)
        path=[(x,-.12,-.37),(x+.1,.04,.17),(x-.09,-.39,jz),(x+.12,-l*.59,jz+.08),(x-.16,-l,jz+.11)]
        chain(path,R(.047,.123),ROOT,5,.65)
        if k%2==0:
            for j in range(3):
                off=V(path[2]).lerp(V(path[3]),j*.3)
                tube(off,off+V(((-1)**j*.23,-.27,.13)),.088,.002,LEAF,4)
    finish()
begin('Spines')
for k in range(6):
    x=R(-.43,.43);z=R(-.32,.32)
    tube((x,-.1,z),(x*.94,R(.28,.89),z*.94),R(.085,.183),.008,SLATE,5)
finish()
begin('Bones')
for k in range(4):
    x=-.25+.146*k;r=.18+.062*sin(k)
    chain([(x+.10*cos(a),.034+r*sin(a),r*cos(a)) for a in [0,.56,1.1,1.7,2.18]],.035,BONE,4,.92)
tube((-.39,.06,-.13),(.38,.073,-.16),.051,.035,BONE)
finish()
for v in range(2):
    begin('Fern'+str(v))
    for k in range(10):
        a=R(0,tau);l=R(.23,.62);ht=R(.26,.76)
        u=V((cos(a),0,sin(a)));w=V((sin(a),0,-cos(a)))
        b=V((0,-.10,0));mid=b+V((0,ht*.77,0))+u*l*.35;tip=b+V((0,ht,0))+u*l
        for sign in [-1,1]:
            face([b,mid+w*.083*sign,tip,mid+V((0,.043,0))],LEAF,.67 if sign<0 else .95)
    finish()
bpy.context.scene.render.engine='CYCLES'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(home/'三桥遗物.blend'),compress=True)
bpy.ops.export_scene.gltf(filepath=str(out/'vestiges.glb'),export_format='GLB',export_yup=True,export_materials='NONE',export_texcoords=True,export_normals=True,export_cameras=False,export_lights=False,export_animations=False)

