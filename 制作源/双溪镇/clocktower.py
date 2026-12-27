"""Blender background build for the north-island civic clock. Local +Y up, +Z toward the plaza."""
from math import pi, cos, sin, sqrt
from pathlib import Path
import json
import bpy, bmesh
from mathutils import Vector as V
bpy.ops.wm.read_factory_settings(use_empty=True)
town=Path(__file__).resolve().parents[2]/'地图/风铃渡/双溪镇'
dst=town/'房屋/08_双溪钟楼'
dst.mkdir(exist_ok=True)
colors=dict(Stone='bbbcb9',Cap='f0ede0',Lime='e5e3db',Inside='dedbd0',Plaster='d0cdbc',
            Lead='68747b',Joint='797b77',Oak='88847f',Wood='b0aaa0',Floor='c9c2b7',Glass='62747b',
            Iron='485059',Brass='bc9f75',Lantern='ffdc84',Enamel='193145',Slate='425e70',
            Ridge='6b8490',Gold='e8b45b',Ivory='fff0bd',Bronze='a86f37',Shade='343942',Teal='527c82')
mats={}
for key,value in colors.items():
    mat=bpy.data.materials.new(key)
    mat.diffuse_color=tuple((int(value[i:i+2],16)/255.)**2.2 for i in (0,2,4))+(1.,)
    mat.roughness=.84
    mats[key]=mat
C=bpy.context.collection
verts=[];faces=[];tags=[]
quarter=0
def rot(p):
    x,y,z=p
    return ((x,y,z),(z,y,-x),(-x,y,-z),(-z,y,x))[quarter%4]
def xyz(v):return (v[0],-v[2],v[1])
def group(name,parent=None,translation=(0,0,0),turn=0):
    obj=bpy.data.objects.new(name,None)
    C.objects.link(obj);obj.parent=parent;obj.location=xyz(translation);obj.rotation_euler.z=turn*pi/2
    return obj
def solid(a,b,mat):
    n=len(a);i=len(verts)
    verts.extend(xyz(rot(v)) for v in list(a)+list(b))
    faces.extend([tuple(range(i+n-1,i-1,-1)),tuple(range(i+n,i+2*n))])
    for k in range(n):
        j=(k+1)%n
        faces.append((i+k,i+j,i+n+j,i+n+k))
    tags.extend([mat]*(n+2))
def finish(name,parent=None,translation=(0,0,0),turn=0):
    me=bpy.data.meshes.new(name)
    me.from_pydata(verts,[],faces)
    swatch=list(dict.fromkeys(tags))
    for k in swatch:me.materials.append(mats[k])
    for poly,k in zip(me.polygons,tags):poly.material_index=swatch.index(k)
    bm=bmesh.new();bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.to_mesh(me);bm.free();me.update()
    obj=bpy.data.objects.new(name,me);C.objects.link(obj);obj.parent=parent
    obj.location=xyz(translation);obj.rotation_euler.z=turn*pi/2
    verts.clear();faces.clear();tags.clear()
    return obj
def save(path):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',use_selection=True,export_yup=True,export_animations=False,export_texcoords=False,export_cameras=False,export_lights=False)
    print('BUILT',path.name,len(C.objects),'nodes',sum(len(o.data.polygons) for o in C.objects if o.type=='MESH'),'faces')
    for o in list(C.objects):bpy.data.objects.remove(o,do_unlink=True)
    for me in list(bpy.data.meshes):
        if not me.users:bpy.data.meshes.remove(me)
def box(x,y,z,w,h,d,m,top=None):
    def rect(k,a,b):return [(x+u*a/2,k,z+v*b/2) for u,v in [(-1,-1),(1,-1),(1,1),(-1,1)]]
    W,D=top if top else (w,d)
    solid(rect(y,w,d),rect(y+h,W,D),m)
def plate(p,z,d,m):
    solid([(x,y,z) for x,y in p],[(x,y,z+d) for x,y in p],m)
def beam(p,q,w,m,dep=None):
    a=V(p);b=V(q);u=(b-a).normalized()
    v=u.cross(V((0,0,1)) if abs(u.z)<.95 else V((0,1,0))).normalized()*(w*.5)
    t=u.cross(v).normalized()*((dep or w)*.5)
    def sec(c):return [c-v-t,c+v-t,c+v+t,c-v+t]
    solid(sec(a),sec(b),m)
def drum(x,y,z,a,h,m,b=None,n=16):
    def ring(r,H):return [(x+r*cos((j+.5)*2*pi/n),H,z+r*sin((j+.5)*2*pi/n)) for j in range(n)]
    solid(ring(a,y),ring(b if b is not None else a,y+h),m)
def ball(x,y,z,r,m):
    angles=(-1.53,-.83,-.31,.31,.83,1.53)
    for u,v in zip(angles,angles[1:]):
        drum(x,y+r*sin(u),z,r*cos(u),r*(sin(v)-sin(u)),m,r*cos(v),12)
def disk(x,y,z,r,d,m,n=60):
    plate([(x+r*cos(i*2*pi/n),y+r*sin(i*2*pi/n)) for i in range(n)],z,d,m)
def arc(x,y,z,r,R,d,m,start=0,end=2*pi,n=48,gap=0):
    for j in range(n):
        a=start+j*(end-start)/n+gap;b=start+(j+1)*(end-start)/n-gap
        plate([(x+l*cos(t),y+l*sin(t)) for l,t in [(r,a),(R,a),(R,b),(r,b)]],z,d,m)
def lozenge(x,y,z,w,h,m,d=.04):
    plate([(x-w/2,y),(x,y-h/2),(x+w/2,y),(x,y+h/2)],z,d,m)
def cornice(y,w,h,mat,b=None):
    box(0,y,0,w,h,w,mat,(b,b) if b else None)
def belt(y,w,h,m):
    for sg in [-1,1]:
        box(0,y,sg*(w/2-.065),w,h,.13,m)
        box(sg*(w/2-.065),y,0,.13,h,w-.26,m)
# The entrance stays on the axis. The open wall bay matches the shared articulated door.
DOOR_R=1.08
SPRING=2.035
def wall(which,z,thick,width,mat):
    front=which==0
    low,high,gap=(0.,SPRING,2*DOOR_R) if front else (.865,2.415,1.12)
    for sg in (-1,1):
        box(sg*(width+gap)/4,0,z,(width-gap)/2,3.65,thick,mat)
    if not front:
        box(0,0,z,gap,low,thick,mat)
        box(0,high,z,gap,3.65-high,thick,mat)
        return
    # Both shells have the same true arch. There is no rectangular lintel behind the moving leaves.
    for j in range(32):
        x0=DOOR_R*cos(j*pi/32);x1=DOOR_R*cos((j+1)*pi/32)
        y0=SPRING+DOOR_R*sin(j*pi/32);y1=SPRING+DOOR_R*sin((j+1)*pi/32)
        plate([(x0,y0),(x0,3.65),(x1,3.65),(x1,y1)],z-thick/2,thick,mat)
def foundation():
    global quarter
    inside=group('Inner');base=group('Floor_00',inside)
    box(0,-.32,0,5.28,.29,5.28,'Stone');box(0,-.03,0,4.98,.03,4.98,'Floor')
    finish('Slab_00_BellRoom',base)
    box(0,-.29,3.006,2.89,.24,.776,'Stone')
    box(0,-.259,3.513,3.19,.136,.311,'Stone')
    box(0,-.142,3.514,3.23,.041,.332,'Cap')
    box(0,-.05,3.017,3.013,.05,.796,'Cap')
    finish('EntryApron',base)
    for quarter,side in enumerate(('Front','East','Back','West')):
        wall(quarter,2.435,.23,5.10 if quarter%2==0 else 4.64,'Inside')
        for sg in [-1,1]:
            box(sg*(1.73 if not quarter else 1.47),0,2.302,1.18 if not quarter else 1.65,.138,.044,'Oak')
            box(sg*2.23,0,2.292,.14,3.60,.14,'Wood')
        if quarter:
            box(0,.799,2.27,1.4,.076,.22,'Wood')
            box(0,0,2.305,1.35,.138,.045,'Oak')
        finish('Hall'+side+'_Inside',base)
    quarter=0
    save(dst/'内壳.glb')
def lower():
    global quarter
    outer=group('Outer');floor=group('Floor_00',outer);roof=group('Roof',outer)
    for quarter,side in enumerate(('Front','East','Back','West')):
        wall(quarter,2.595,.09,5.28 if quarter%2==0 else 5.10,'Lime')
        for s in [-1,1]:
            for j in range(9):
                w=.51 if j%2 else .67
                box(s*(2.696-w*.5),j*.395,2.655,w,.378,.115,'Stone' if j%3 else 'Plaster')
            w=1.409 if not quarter else 2.67
            x=1.958 if not quarter else 1.335
            box(s*x,0,2.671,w,.36,.164,'Stone')
            box(s*x,.366,2.675,w+.018,.092,.188,'Cap')
        if quarter==0:
            # Splayed keystone, cut voussoirs, dark soffit and concentric fillets.
            arc(0,SPRING,2.59,1.071,1.139,.196,'Lead',0,pi,32)
            arc(0,SPRING,2.781,1.085,1.132,.054,'Brass',0,pi,32)
            arc(0,SPRING,2.632,1.136,1.441,.235,'Stone',0,pi,17,.008)
            arc(0,SPRING,2.695,1.429,1.494,.179,'Cap',0,pi,32)
            plate([(-.107,3.126),(.107,3.126),(.166,3.576),(-.166,3.576)],2.85,.117,'Cap')
            lozenge(0,3.363,2.966,.207,.292,'Teal')
            lozenge(0,3.363,3.006,.108,.175,'Gold')
            for s in [-1,1]:
                box(s*1.107,0,2.716,.071,SPRING,.195,'Lead')
                box(s*1.118,0,2.838,.046,SPRING,.034,'Brass')
                for k in range(5):
                    box(s*1.291,k*.405,2.749,.302,.396,.237,'Stone')
                box(s*1.457,.005,2.792,.075,SPRING,.162,'Cap')
                for y in [.0,1.915]:box(s*1.311,y,2.764,.456,.16,.33,'Cap')
                X=1.813*s
                box(X,1.57,2.705,.161,.82,.148,'Iron')
                beam((X,2.26,2.725),(X,2.26,3.05),.065,'Iron')
                beam((X,1.99,2.72),(X,2.26,3.025),.048,'Brass')
                drum(X,2.2,3.047,.045,.14,'Gold')
                drum(X,2.048,3.047,.266,.18,'Slate',.067,6)
                drum(X,1.58,3.047,.14,.468,'Lantern',.205,6)
                drum(X,1.49,3.047,.116,.104,'Iron',.197,6)
                for k in range(6):
                    a=(k+.5)*pi/3
                    beam((X+.148*cos(a),1.575,3.047+.148*sin(a)),(X+.213*cos(a),2.055,3.047+.213*sin(a)),.026,'Iron')
                ball(X,1.455,3.047,.065,'Gold')
        else:
            box(0,2.54,2.713,1.68,.123,.23,'Cap')
            box(0,.754,2.72,1.71,.098,.224,'Stone')
            lozenge(0,3.02,2.65,.45,.6,'Teal')
            lozenge(0,3.02,2.7,.27,.39,'Gold')
        finish('L0_'+side+'_Stone',floor)
    quarter=0
    return outer,roof
def dial():
    cy=6.18
    disk(0,cy,2.163,1.968,.155,'Stone',72)
    disk(0,cy,2.315,1.852,.065,'Shade',72)
    disk(0,cy,2.375,1.796,.031,'Enamel',72)
    arc(0,cy,2.355,1.756,1.838,.094,'Gold',n=72)
    arc(0,cy,2.411,1.618,1.642,.041,'Brass',n=72)
    arc(0,cy,2.409,1.116,1.154,.045,'Gold',n=72)
    arc(0,cy,2.406,1.002,1.018,.026,'Ridge',n=64)
    for j in range(60):
        a=j*2*pi/60
        def polar(r,z):return (r*sin(a),cy+r*cos(a),z)
        if j%5:beam(polar(1.655,2.426),polar(1.721,2.426),.025,'Ivory',.028)
        else:
            beam(polar(1.641,2.432),polar(1.743,2.432),.063,'Gold',.034)
            p=[(r*sin(a)+side*cos(a),cy+r*cos(a)-side*sin(a)) for r,side in [(.39,0),(.61,.048),(.957,0),(.61,-.048)]]
            plate(p,2.409,.012,'Teal')
    # Roman figures are individual raised strokes, legible against midnight blue enamel.
    for j,s in enumerate(['XII','I','II','III','IV','V','VI','VII','VIII','IX','X','XI']):
        a=j*pi/6
        def pos(x,y):
            return ((1.38+y)*sin(a)+x*cos(a),cy+(1.38+y)*cos(a)-x*sin(a),2.445)
        widths=[.064 if c=='I' else .17 for c in s]
        left=-(sum(widths)+.043*(len(s)-1))/2
        for c,w in zip(s,widths):
            cx=left+w*.5
            if c=='I':
                beam(pos(cx,-.154),pos(cx,.154),.049,'Ivory',.035)
                for dy in [-.151,.151]:beam(pos(cx-.04,dy),pos(cx+.04,dy),.029,'Gold',.036)
            else:
                for sign in (-1,1):beam(pos(cx+sign*w*.5,.16),pos(cx if c=='V' else cx-sign*w*.5,-.16),.044,'Ivory',.035)
            left+=w+.043
    for sx in [-1,1]:
        for sy in [-1,1]:
            lozenge(sx*1.805,cy+sy*1.785,2.208,.45,.46,'Ridge')
            lozenge(sx*1.805,cy+sy*1.785,2.256,.23,.26,'Gold')
def hand(name,length,w,parent,which):
    global quarter
    quarter=which
    pivot=rot((0,6.18,2.505 if name=='Hour' else 2.586))
    quarter=0
    plate([(-w*.5,-.25),(-w*.61,.18),(-w*.41,length*.57),(-w*.94,length*.68),(0,length),(w*.94,length*.68),(w*.41,length*.57),(w*.61,.18),(w*.5,-.25)],0,.052,'Gold')
    lozenge(0,length*.686,.052,w*.74,length*.214,'Ivory',.021)
    ball(0,-.23,.02,w*.54,'Brass')
    if name=='Minute':
        disk(0,0,.048,.158,.075,'Gold',24)
        disk(0,0,.122,.069,.028,'Enamel',20)
    finish(name+'_'+str(which),parent,pivot,which)

def bell_tier():
    global quarter
    # Deep open arcade, a bell hung from an oak yoke, and a walk-around iron gallery.
    cornice(8.275,4.67,.27,'Stone',5.24)
    cornice(8.537,5.37,.129,'Cap')
    cornice(8.67,5.02,.105,'Slate')
    cornice(8.77,4.43,.137,'Plaster')
    for quarter in range(4):
        for s in [-1,1]:
            if s>0:
                box(s*1.64,8.88,1.64,.674,2.77,.674,'Lime')
                for y,w,h,m in [(8.893,.813,.204,'Stone'),(9.1,.745,.118,'Cap'),(10.53,.76,.102,'Stone'),(10.64,.829,.111,'Cap')]:
                    box(s*1.64,y,1.64,w,h,w,m)
            box(s*1.64,9.22,1.991,.143,1.31,.11,'Plaster')
        # Voussoirs and wedge infill leave a genuine, unglazed opening.
        for j in range(16):
            a=j*pi/16;b=(j+1)*pi/16
            p=[(1.33*cos(a),10.59+1.33*sin(a)),(1.33*cos(b),10.59+1.33*sin(b))]
            plate(p+[(p[1][0],12.026),(p[0][0],12.026)],1.37,.594,'Lime')
        for s in [-1,1]:box(1.65*s,11.65,1.662,.661,.376,.61,'Lime')
        arc(0,10.59,1.94,1.221,1.437,.144,'Stone',0,pi,15,.008)
        arc(0,10.59,2.078,1.192,1.235,.05,'Cap',0,pi,20)
        plate([(-.083,11.728),(.083,11.728),(.145,12.017),(-.145,12.017)],2.068,.106,'Brass')
        for y,h in [(8.80,.051),(9.23,.048),(9.33,.065)]:
            box(0,y,2.461,4.945,h,.068,'Iron')
        for j in range(19):
            x=(j-9)*.2735
            box(x,8.64,2.455,.05,.72,.052,'Iron')
            if j%3==0:
                box(x,8.65,2.45,.073,.78,.081,'Iron')
                ball(x,9.439,2.45,.071,'Gold')
        for j in [-2,-1,0,1,2]:
            x=j*.82
            for s in [-1,1]:beam((x-.4,9.026+.182*s,2.464),(x+.4,9.026-.182*s,2.464),.03,'Brass')
    quarter=0
    box(0,11.31,0,3.34,.295,.363,'Oak')
    for x in [-.28,.28]:
        box(x,10.91,0,.119,.73,.231,'Iron')
        box(x,11.27,0,.15,.375,.438,'Brass')
    profile=[(9.217,1.003),(9.36,1.004),(9.40,.915),(9.56,.782),(9.91,.638),(10.45,.567),(10.658,.522),(10.832,.355),(10.89,.184)]
    for (y,r),(Y,R) in zip(profile,profile[1:]):drum(0,y,0,r,Y-y,'Bronze',R,24)
    for y,r,h in [(9.24,1.033,.094),(9.433,.93,.042),(9.58,.798,.051),(10.39,.598,.038),(10.51,.585,.067),(10.621,.549,.036)]:
        drum(0,y,0,r,h,'Gold',n=24)
    drum(0,8.95,0,.065,.33,'Iron')
    ball(0,9.034,0,.141,'Gold')
def cap():
    global quarter
    cornice(12.014,4.18,.187,'Cap',4.41)
    cornice(12.201,4.52,.146,'Lead')
    cornice(12.34,4.94,.108,'Gold')
    # Two swept eaves, slender dormers and gilded hip seams.
    profile=[(12.445,2.64),(12.633,2.535),(12.938,1.917),(13.457,1.385),(14.684,.84),(15.688,.31),(15.87,.19)]
    for j,((y,r),(Y,R)) in enumerate(zip(profile,profile[1:])):
        cornice(y,2*r,Y-y,'Slate' if j else 'Shade',2*R)
        for q in range(1,1+int((Y-y)/.205)):
            u=.194*q/(Y-y)
            if u>=.99:continue
            w=2*(r+(R-r)*u)
            cornice(y+.194*q,w+.035,.035,'Ridge',w-.027)
        for sx in [-1,1]:
            for sz in [-1,1]:beam((sx*r,y+.041,sz*r),(sx*R,Y+.041,sz*R),.068,'Brass')
    for quarter in range(4):
        # Little gabled louvres break the slate roof silhouette.
        plate([(-.406,12.93),(.406,12.93),(.406,13.48),(0,13.965),(-.406,13.48)],1.02,.847,'Lime')
        plate([(-.268,13.012),(.268,13.012),(.268,13.433),(0,13.765),(-.268,13.433)],1.864,.047,'Shade')
        for i in range(4):box(0,13.048+.116*i,1.927,.518,.042,.076,'Ridge')
        for sx in [-1,1]:beam((sx*.514,13.407,1.534),(0,14.024,1.534),.135,'Slate',1.025)
        lozenge(0,13.602,1.922,.168,.206,'Gold')
        x=z=2.08
        drum(x,12.16,z,.185,.378,'Cap',.185,8)
        drum(x,12.537,z,.243,.118,'Brass',.25,8)
        drum(x,12.65,z,.242,.607,'Slate',.061,8)
        ball(x,13.306,z,.093,'Gold')
    quarter=0
    drum(0,15.81,0,.265,.176,'Gold',.22,12)
    ball(0,16.119,0,.232,'Gold')
    drum(0,16.266,0,.046,1.021,'Gold',.032,10)
    ball(0,17.311,0,.086,'Gold')
    # Cut swallowtail weather vane and counterweight.
    beam((-1.00,16.664,0),(.96,16.664,0),.055,'Gold')
    plate([(-1.203,16.664),(-.806,16.86),(-.884,16.664),(-.806,16.468)],-.052,.104,'Gold')
    plate([(.122,16.567),(1.078,16.647),(.834,16.87),(1.092,17.063),(.122,17.009)],-.05,.098,'Gold')
    lozenge(.474,16.809,.05,.247,.263,'Teal')
def tower():
    global quarter
    outer,roof=lower()
    cornice(3.557,5.41,.127,'Lead')
    cornice(3.675,5.535,.147,'Cap')
    cornice(3.824,5.431,.245,'Slate',4.55)
    cornice(4.058,4.738,.12,'Cap')
    cornice(4.178,4.408,4.11,'Plaster')
    for quarter in range(4):
        for sx in [-1,1]:
            box(2.076*sx,4.18,2.235,.268,4.067,.178,'Lime')
            box(2.081*sx,4.197,2.276,.336,.19,.19,'Cap')
            box(2.081*sx,8.036,2.276,.336,.191,.19,'Cap')
        for x in [-1.92,-1.28,-.64,0,.64,1.28,1.92]:
            box(x,8.167,2.283,.23,.251,.316,'Cap')
        dial()
    quarter=0
    finish('ClockFaces',roof)
    for j in range(4):
        hand('Hour',.915,.138,roof,j)
        hand('Minute',1.316,.091,roof,j)
    bell_tier()
    finish('BellAndLoggia',roof)
    cap()
    finish('SpireAndWindVane',roof)
    save(dst/'外壳.glb')
def paving():
    # Flush circular limestone setting with a narrow double ring and eight compass points.
    global quarter
    def stone(r,R,a,b,y,m):
        p=[(l*cos(t),y,l*sin(t)) for l,t in [(r,a),(R,a),(R,b),(r,b)]]
        solid([(x,h-.031,z) for x,h,z in p],p,m)
    for r,R,m,n in [(2.255,2.457,'Lead',48),(2.457,2.511,'Brass',48),(2.514,2.955,'Plaster',48),
                     (2.965,3.063,'Stone',48),(3.068,3.127,'Ridge',48),(3.13,3.192,'Cap',48)]:
        for j in range(n):stone(r,R,2*pi*j/n+.0018,2*pi*(j+1)/n-.0018,-.006,m)
    for j in range(8):
        a=j*pi/4
        def point(u,v,y):return (u*cos(a)-v*sin(a),y,u*sin(a)+v*cos(a))
        for sgn in [-1,1]:
            v=[(2.524,0),(2.722,.149*sgn),(2.954,0)]
            solid([point(u,w,-.024) for u,w in v],[point(u,w,-.002) for u,w in v],'Teal' if sgn<0 else 'Brass')
    finish('FountainPaving')
    save(town/'小品/泉池环石.glb')
foundation();tower();paving()
manifest=dict(version=1,id='Belfry08',units='m',up='+Y',front='+Z',floorCount=1,floorHeight=3.74,doorHeight=SPRING+DOOR_R,parts=[],openings=[])
for k,tag in enumerate(['Front','East','Back','West']):
    kind='Window' if k else 'Door'
    pos=[(0.,0.,2.64),(2.64,.865,0.),(0.,.865,-2.64),(-2.64,.865,0.)][k]
    uid='L0_'+tag+'_'+kind
    manifest['parts'].append(dict(id=uid,type=kind,file='../../装饰/双扇窗.glb' if k else '双开圆拱门.tscn',position=pos,rotationY=k*pi/2,floor=0))
    manifest['openings'].append(dict(id=uid,centerBottom=pos,rotationY=k*pi/2,width=1.12 if k else 2*DOOR_R,height=1.55 if k else SPRING+DOOR_R,floor=0))
(dst/'装配清单.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),'utf8')


def portal_leaf(s):
    # Each panel is a quarter-circle above the spring line. The hinges sit just inside the reveal.
    # Work in a leaf's local space, with its own pivot at the jamb.
    radius=DOOR_R-.014
    h=SPRING
    hinge=s*radius
    def x(u):return s*u-hinge
    def top(u):return h+sqrt(max(0,radius*radius-u*u))
    def curved(lo,hi,bot,m,z,depth):
        edge=[(x(lo+(hi-lo)*i/12),top(lo+(hi-lo)*i/12)) for i in range(12,-1,-1)]
        plate([(x(lo),bot),(x(hi),bot)]+edge,z,depth,m)
    curved(.009,radius,.012,'Shade',-.046,.087)
    for j in range(7):
        lo=.02+j*(radius-.021)/7
        hi=lo+(radius-.021)/7-.013
        curved(lo,hi,.032,'GateTimber' if j%2 else 'GateDark',.041,.018)
    a=0 if s>0 else pi/2
    arc(-hinge,h,.061,.943,1.055,.046,'GateDark',a,a+pi/2,20)
    arc(-hinge,h,.104,.924,.969,.031,'Brass',a,a+pi/2,20)
    arc(-hinge,h,.061,.617,.645,.042,'Gold',a,a+pi/2,18)
    for j in range(1,5):
        k=j*pi/10
        beam((x(.258*cos(k)),h+.258*sin(k),.079),(x(.927*cos(k)),h+.927*sin(k),.079),.031,'Brass',.025)
    for u,w in [(.054,.087),(.996,.112)]:box(x(u),.025,.087,w,h-.013,.056,'GateDark')
    box(x(.057),.045,.123,.028,h+.858,.036,'Brass')
    for y in [.104,.504,1.806,2.017]:
        box(x(.536),y-.044,.078,1.028,.084,.056,'GateDark')
    # Iron strap hinges, two hanging brass rings and little pyramid studs.
    for y in [.384,1.733]:
        box(x(.69),y-.042,.117,.733,.084,.044,'Shade')
        lozenge(x(.319),y,.096,.232,.185,'Shade',.046)
        for u in [.319,.63,.941]:
            disk(x(u),y,.133,.036,.035,'Gold',10)
    for u in [.159,.911]:
        for y in [.143,.592,1.551,1.942]:
            lozenge(x(u),y,.11,.066,.066,'Gold',.03)
    disk(x(.254),1.191,.061,.123,.047,'Shade',16)
    disk(x(.254),1.201,.104,.083,.061,'Gold',16)
    arc(x(.254),1.064,.145,.107,.154,.064,'Gold',n=20)
    for y in [.37,1.74]:box(x(.563),y,-.068,.902,.109,.045,'Oak')
    finish('LeftPanel' if s<0 else 'RightPanel')
    save(dst/('左扇.glb' if s<0 else '右扇.glb'))
for key,hexcolor in [('GateTimber','76513c'),('GateDark','543c31')]:
    m=bpy.data.materials.new(key)
    m.diffuse_color=tuple((int(hexcolor[i:i+2],16)/255.)**2.2 for i in (0,2,4))+(1.,)
    mats[key]=m
for s in [-1,1]:portal_leaf(s)
# Godot drives the hinges with the same Open / Close actions as the other doors.
ts=['[gd_scene format=3]']
for i,side in enumerate(('左','右'),1):
    ts.append(f'[ext_resource type="PackedScene" path="res://地图/风铃渡/双溪镇/房屋/08_双溪钟楼/{side}扇.glb" id="{i}"]')
for action in ['Open','Close']:
    ts.append(f'[sub_resource type="Animation" id="{action}"]\nresource_name = "{action}"\nlength = 0.68')
    for i,node in enumerate(('Left','Right')):
        ang=1.57 if not i else -1.57
        poses=(0.,.19*ang,.81*ang,ang)
        if action=='Close':poses=poses[::-1]
        nums=', '.join(str(round(k,5)) for k in poses)
        ts.append(f'''tracks/{i}/type = "value"
tracks/{i}/imported = false
tracks/{i}/enabled = true
tracks/{i}/path = NodePath("{node}:rotation:y")
tracks/{i}/interp = 2
tracks/{i}/loop_wrap = false
tracks/{i}/keys = {{
"times": PackedFloat32Array(0, 0.17, 0.51, 0.68),
"transitions": PackedFloat32Array(1, 1, 1, 1),
"update": 0,
"values": [{nums}]
}}''')
ts.extend(['[sub_resource type="AnimationLibrary" id="Both"]\n_data = {&"Open": SubResource("Open"), &"Close": SubResource("Close")}',
           '[node name="RoundGate" type="Node3D"]',
           '[node name="Left" parent="." instance=ExtResource("1")]\nposition = Vector3(-1.066, 0, -0.372)',
           '[node name="Right" parent="." instance=ExtResource("2")]\nposition = Vector3(1.066, 0, -0.372)',
           '[node name="AnimationPlayer" type="AnimationPlayer" parent="."]\nlibraries = {&"": SubResource("Both")}'])
(dst/'双开圆拱门.tscn').write_text('\n\n'.join(ts)+'\n','utf8')

