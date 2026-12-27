"""Blender 5 background build. Coordinates below are game X, height, Z in metres."""
from pathlib import Path
from math import pi,sin,cos
import bpy,bmesh,mathutils,random
V=mathutils.Vector
out=Path(__file__).resolve().parents[2]/'地图/风铃渡/双溪镇/小品'
out.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
palette={'Iron':'464e54','Oak':'807b73','Wood':'a9a298','Stone':'bebdb6','Cap':'e8e6dc','Panel':'949895','Cloth':'f2ede0','Accent':'738a8c','Brass':'ba9b6a','Water':'8ebcbd','Glass':'f4e2b9','Inside':'d4d4cd','Roof':'727a80','Leaf':'7b8f86','Paper':'e3dccc','Joint':'5f5f5a'}
mats={}
for key,c in palette.items():
    mat=bpy.data.materials.new(key)
    mat.diffuse_color=tuple((int(c[i:i+2],16)/255.)**2.2 for i in [0,2,4])+(1.,)
    mat.roughness=.93
    mats[key]=mat
v=[];f=[];mi=[];rng=random.Random(816)
def face(pts,m):
    i=len(v);v.extend([(x,-z,y) for x,y,z in pts]);f.append(list(range(i,len(v))));mi.append(m)
def connect(a,b,m):
    for j in range(len(a)):
        k=(j+1)%len(a)
        face([a[j],a[k],b[k],b[j]],m)
def frustum(a,b,m):
    connect(a,b,m);face(a[::-1],m);face(b,m)
def box(x,y,z,w,h,d,m,ang=0,bv=.008):
    def ring(Y,W,D):
        return [(x+a*cos(ang)+b*sin(ang),Y,z-a*sin(ang)+b*cos(ang)) for a,b in [(-W,-D),(-W,D),(W,D),(W,-D)]]
    bv=min(bv,h*.24,w*.16,d*.16)
    a=ring(y,w*.5,d*.5);b=ring(y+h-bv,w*.5,d*.5)
    face(a[::-1],m);connect(a,b,m)
    if bv:
        c=ring(y+h,w*.5-bv,d*.5-bv);connect(b,c,m);b=c
    face(b,m)
def cyl(x,y,z,r,h,m,r2=None,n=12):
    r2=r if r2 is None else r2
    def ring(y,r):return [(x+cos((j+.5)*2*pi/n)*r,y,z+sin((j+.5)*2*pi/n)*r) for j in range(n)]
    frustum(ring(y,r),ring(y+h,r2),m)
def bead(x,y,z,r,m,h=1,d=1,n=8):
    def ring(a):return [(x+cos(j*2*pi/n)*r*cos(a),y+sin(a)*h*r,z+sin(j*2*pi/n)*d*r*cos(a)) for j in range(n)]
    rings=[ring(a) for a in [-1.48,-.67,0,.67,1.48]]
    for a,b in zip(rings,rings[1:]):connect(a,b,m)
    face(rings[0][::-1],m);face(rings[-1],m)
def beam(p,q,w,m,depth=None):
    a,b=V(p),V(q);l=(b-a).normalized()
    x=l.cross(V((0,1,0)) if abs(l.y)<.99 else V((1,0,0))).normalized()*w*.5
    y=l.cross(x).normalized()*(depth or w)*.5
    def end(v):return [v-x-y,v+x-y,v+x+y,v-x+y]
    frustum(end(a),end(b),m)
def write(name):
    me=bpy.data.meshes.new(name)
    me.from_pydata(v,[],f)
    found=list(dict.fromkeys(mi))
    for m in found:me.materials.append(mats[m])
    for poly,m in zip(me.polygons,mi):poly.material_index=found.index(m)
    bm=bmesh.new();bm.from_mesh(me)
    bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=.00005)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.to_mesh(me);bm.free();me.update()
    obj=bpy.data.objects.new(name,me);bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj;obj.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',use_selection=True,export_animations=False,export_yup=True,export_texcoords=False,export_cameras=False,export_lights=False)
    bpy.data.objects.remove(obj,do_unlink=True);v.clear();f.clear();mi.clear()
def bell(x,y,z,r):
    for a,b,H,Y in [(1,.92,.22,0),(.86,.61,.39,.2),(.61,.54,.68,.59),(.54,.2,.22,1.26)]:
        cyl(x,y+r*Y,z,r*a,r*H,'Brass',r*b)
    bead(x,y-r*.12,z,r*.17,'Iron')
def vase(x,y,z,r,mat='Accent'):
    cyl(x,y,z,r*.64,.9*r,mat,r);cyl(x,y+.9*r,z,r,.43*r,mat,.44*r)
    cyl(x,y+1.33*r,z,.44*r,.54*r,mat);cyl(x,y+1.87*r,z,r*.54,r*.15,'Brass')
def barrel(x,y,z,r):
    cyl(x,y,z,r*.87,1.18*r,'Oak',r);cyl(x,y+1.18*r,z,r,1.18*r,'Wood',r*.87)
    for k in [.14,.64,1.72,2.2]:cyl(x,y+k*r,z,r*(1.015 if .4<k<2 else .945),.105*r,'Iron')
    cyl(x,y+2.36*r,z,.75*r,.025,'Panel')
def crate(x,y,z,l):
    box(x,y,z,l,l*.85,l*.85,'Wood')
    for s in [-1,1]:
        box(x,y+l*(.38+.35*s),z,l*1.06,.095*l,l*.91,'Oak')
        box(x+l*.445*s,y,z,.085*l,.85*l,l*.93,'Oak')
    beam((x-l*.42,y+.09*l,z+l*.44),(x+l*.42,y+l*.73,z+l*.44),l*.075,'Panel')
def legtable(x,y,z,w,d,h):
    box(x,y+h-.10,z,w,.1,d,'Wood',bv=.02)
    box(x,y+h-.21,z,w-.13,.11,d-.12,'Oak')
    for a in [-1,1]:
        for b in [-1,1]:
            X=x+a*(w*.5-.1);Z=z+b*(d*.5-.1)
            box(X,y,Z,.10,h-.14,.10,'Oak');box(X,y+.04,Z,.13,.095,.13,'Wood')
def stool(x,z):
    cyl(x,.42,z,.275,.085,'Wood')
    for angle in [0,pi*2/3,pi*4/3]:
        a,b=cos(angle),sin(angle);beam((x+a*.21,0,z+b*.21),(x+a*.13,.43,z+b*.13),.065,'Oak')
# Belfry fountain with fluted drum, four suspended bells and a four-way crown.
for r,r2,y,h,m in [(1.64,1.65,0,.12,'Stone'),(1.55,1.46,.12,.13,'Cap'),(1.35,1.39,.25,.36,'Stone'),(1.47,1.48,.6,.11,'Cap'),(1.28,1.28,.71,.016,'Water'),(.48,.36,.71,.28,'Cap'),(.32,.24,.98,1.22,'Stone'),(.37,.38,2.14,.16,'Oak'),(.33,.44,2.3,.14,'Cap'),(.43,.12,2.44,.66,'Roof'),(.12,.11,3.07,.17,'Brass')]:
    cyl(0,y,0,r,h,m,r2,12 if r>1 else 8)
bead(0,3.32,0,.136,'Brass')
for a in range(4):
    x,z=cos(a*pi/2),sin(a*pi/2)
    beam((0,2.30,0),(x*.93,2.30,z*.93),.11,'Oak')
    beam((x*.24,1.83,z*.24),(x*.65,2.27,z*.65),.08,'Wood')
    beam((x*.795,2.28,z*.795),(x*.795,2.08,z*.795),.046,'Iron')
    bell(x*.795,1.80,z*.795,.19)
    for j in range(7):
        def point(t):return x*(.25+t*.81),1.43+.34*t-1.04*t*t,z*(.25+t*.81)
        beam(point(j/7),point((j+1)/7),.047,'Water')
write('四铃泉')
# Glass and wrought-iron riverside lantern.
for r,r2,y,h,m in [(.25,.23,0,.18,'Stone'),(.18,.10,.18,.35,'Iron'),(.079,.055,.52,1.73,'Iron'),(.115,.115,2.16,.12,'Brass'),(.29,.22,2.27,.11,'Iron'),(.19,.265,2.38,.46,'Glass'),(.32,.34,2.84,.074,'Iron'),(.34,.05,2.91,.26,'Iron')]:
    cyl(0,y,0,r,h,m,r2,6)
for a in range(6):
    x,z=cos((a+.5)*pi/3),sin((a+.5)*pi/3);beam((x*.19,2.37,z*.19),(x*.28,2.86,z*.28),.033,'Iron')
bead(0,3.21,0,.072,'Brass');write('河灯')
for x in [-.75,.75]:
    box(x,0,0,.16,.46,.48,'Iron')
    beam((x,.31,-.17),(x,1.04,-.31),.075,'Iron')
for j in range(4):box(0,.452,-.225+j*.15,2.04,.075,.133,'Wood')
for j in range(2):box(0,.68+j*.17,-.25-j*.04,2.04,.14,.065,'Oak')
write('长椅')
crate(-.39,0,.0,.76);crate(.33,0,-.16,.61);crate(-.42,.646,.03,.52);write('行李箱')
barrel(-.29,0,.12,.34);barrel(.25,0,-.28,.38);write('酒桶')
for s in [-1,1]:
    for z in [-.53,.47]:box(s*1.41,0,z,.095,2.21 if z>0 else 2.56,.095,'Oak')
    beam((s*1.41,2.56,-.65),(s*1.41,2.18,.71),.092,'Oak')
    beam((s*1.41,1.67,.48),(s*1.41,2.32,-.12),.075,'Wood')
box(0,.05,.26,2.83,.8,.69,'Wood');box(0,.82,.26,3.05,.12,.83,'Oak')
for j in range(9):
    x=(j-4)*.36;col='Cloth' if j%2==0 else 'Accent'
    beam((x,2.63,-.85),(x,2.17,.88),.36,col,.05)
    box(x,1.98,.882,.356,.21,.056,col)
    bead(x,2.002,.88,.178,col,.55,.18)
for j in range(3):
    x=-.94+j*.94
    box(x,.94,.24,.865,.115,.63,'Panel')
    for k in range(4):
        for l in range(3):
            bead(x+(k-1.5)*.186,1.084+rng.uniform(0,.065),.25+(l-1)*.192,.112,['Cloth','Brass','Leaf'][j],.88,.77)
write('条篷果摊')
# Docked skiff, separate seats, gunwale and oars.
for i in range(10):
    def section(t,sg):
        w=.72*(1-(2*t-1)**2)**.68+.05
        return (t*4.25-2.125,.25+.38*(2*t-1)**4,sg*w)
    for sg in [-1,1]:
        a=section(i/10,sg);b=section((i+1)/10,sg)
        def lower(q):return (q[0]*.9,-.175,q[2]*.64)
        face([a,b,lower(b),lower(a)],'Wood')
        beam(a,b,.075,'Oak')
    face([lower(section(i/10,1)),lower(section((i+1)/10,1)),lower(section((i+1)/10,-1)),lower(section(i/10,-1))],'Oak')
for x in [-1.,0,1.]:box(x,.135,0,.29,.07,1.38-.2*abs(x),'Wood')
beam((-1,.34,-.47),(1.55,.4,.49),.067,'Brass')
write('渡船')
# Interior kits, all grounded at their foot point.
for kind in ['书柜','药架','铃架']:
    box(0,.09,-.18,1.8,1.98,.08,'Oak')
    for s in [-1,1]:box(s*.873,0,0,.112,2.12,.49,'Oak')
    for j in range(5):box(0,.10+j*.48,0,1.85,.075,.49,'Wood')
    box(0,2.09,0,1.98,.114,.58,'Oak',bv=.024)
    for j in range(4):
        y=.175+j*.48
        if kind=='书柜':
            x=-.81
            while x<.68:
                w=rng.uniform(.07,.147);h=rng.uniform(.24,.39)
                box(x+w*.5,y,.056,w-.009,h,.31,rng.choice(['Accent','Paper','Wood','Stone','Panel','Oak']))
                box(x+w*.5,y+.049,.215,w*.89,.025,.014,'Brass');x+=w
        elif kind=='药架':
            for k in range(6):vase((k-2.5)*.27,y,.08,rng.uniform(.08,.125),rng.choice(['Accent','Paper','Panel']))
        else:
            for k in range(4):bell((k-1.5)*.381,y+.075,.095,.15)
    write(kind)
legtable(0,0,0,1.66,.83,.83);vase(-.58,.83,0,.115);box(.25,.835,.09,.55,.056,.35,'Paper',-.13);write('书桌')
legtable(0,0,0,1.46,.81,.79);stool(0,.76);stool(0,-.76)
for x in [-.43,.43]:cyl(x,.79,0,.18,.043,'Cap')
vase(0,.79,0,.13);write('餐桌')
box(0,.05,0,2.18,.88,.72,'Oak');box(0,.91,0,2.31,.12,.86,'Wood',bv=.024)
for x in [-.7,0,.7]:
    box(x,.145,.366,.641,.64,.031,'Panel');box(x,.201,.389,.532,.528,.028,'Wood')
bell(.62,1.10,.09,.148);box(-.62,1.03,.07,.46,.052,.32,'Paper');write('接待柜')
for x in [-.61,.61]:
    for z in [-.99,.99]:
        box(x,0,z,.127,1.05 if z<0 else .59,.12,'Oak')
        bead(x,1.05 if z<0 else .59,z,.085,'Brass')
box(0,.36,-.99,1.2,.61,.105,'Wood');box(0,.21,0,1.3,.24,2.09,'Oak');box(0,.43,0,1.24,.22,1.98,'Cloth',bv=.055)
box(0,.63,.246,1.25,.106,1.5,'Accent',bv=.03);box(0,.69,-.36,1.245,.065,.21,'Paper');box(0,.635,-.699,.934,.137,.443,'Cloth',bv=.06)
write('客床')
# Apothecary bench, loom, oven, metalworking anvil.
legtable(0,0,0,1.95,.86,.86)
for i in range(5):vase((i-2)*.327,.86,rng.uniform(-.15,.18),rng.uniform(.1,.174),['Accent','Paper','Brass','Leaf','Cap'][i])
write('调药台')
for x in [-.76,.76]:
    box(x,0,0,.13,1.94,.14,'Oak');box(x,0,0,.175,.13,1.18,'Wood')
    beam((x,.1,.54),(x,1.24,0),.091,'Wood')
for y in [.25,1.14,1.84]:box(0,y,0,1.76,.14,.145,'Wood')
for x in range(19):beam(((x-9)*.067,.31,.083),((x-9)*.067,1.84,.083),.023,'Cloth')
box(0,.347,.105,1.23,.68,.04,'Accent')
for y in [.433,.54,.9]:box(0,y,.131,1.23,.05,.018,'Paper')
write('织机')
box(0,0,0,1.86,.87,1.24,'Stone');box(0,.79,0,1.99,.116,1.44,'Cap')
bead(0,.89,-.11,.9,'Stone',1.04,.78,12);box(0,1.54,-.36,.53,.57,.45,'Stone')
box(0,2.06,-.36,.664,.116,.53,'Cap');box(0,.9,.556,.85,.41,.095,'Joint')
for i in range(11):
    a=i*pi/10;beam((.47*cos(a),1.11+.46*sin(a),.62),(.624*cos(a),1.11+.615*sin(a),.62),.164,'Cap',.14)
write('石窑')
legtable(0,0,0,2.08,.8,.77)
for j in range(4):
    for k in range(2):bead((j-1.5)*.47,.89,(k-.5)*.36,.205,'Brass',.66,.72)
write('面包案')
cyl(0,0,0,.44,.625,'Oak',.37,9)
for y in [.12,.5]:cyl(0,y,0,.435 if y<.2 else .395,.075,'Iron',n=9)
box(0,.625,0,.73,.12,.47,'Iron');box(0,.7,0,.4,.31,.31,'Joint')
box(0,.971,0,.97,.18,.42,'Iron');beam((-.39,1.04,0),(-.81,1.113,0),.2,'Iron')
write('铁砧')
# Individual flower box, independent of the wall or window.
box(0,0,0,1.33,.215,.345,'Wood');box(0,.179,0,1.417,.081,.413,'Oak')
for i in range(11):
    x=(i-5)*.113;bead(x,rng.uniform(.24,.33),rng.uniform(-.068,.084),.14,'Leaf',.84,.96,6)
    bead(x+.04,rng.uniform(.3,.41),.086,.068,'Paper' if i%3 else 'Brass')
write('花槽')
print('DONE windbell street and room models')