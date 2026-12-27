"""Blender 5. Build only the three non-colliding attachments in this file."""
from pathlib import Path
import math, random
import bpy, bmesh
from mathutils import Vector as V
from math import sin,cos,pi
bpy.ops.wm.read_factory_settings(use_empty=True)
out=Path(__file__).resolve().parents[2]/'地图/风铃渡/双溪镇/小品'
v=[]; faces=[]; ids=[]
def face(points,m):
    i=len(v);v.extend([(x,-z,y) for x,y,z in points])
    faces.append(tuple(range(i,len(v))));ids.append(m)
def link(a,b,m):
    for j in range(len(a)):face([a[j-1],b[j-1],b[j],a[j]],m)
def solid(a,b,m):
    link(a,b,m);face(a,m);face(b[::-1],m)
def ring(x,y,z,r,n=10):
    return [(x+cos(i*2*pi/n)*r,y,z+sin(i*2*pi/n)*r) for i in range(n)]
def cylinder(x,y,z,r,R,h,m,n=10):
    solid(ring(x,y,z,r,n),ring(x,y+h,z,R,n),m)
def bar(start,end,d,m,w=None):
    a,b=V(start),V(end);axis=(b-a).normalized()
    r=axis.cross(V((0,1,0) if abs(axis.y)<.95 else (1,0,0))).normalized()*d*.5
    s=axis.cross(r).normalized()*(w or d)*.5
    def section(p):return [p-r-s,p+r-s,p+r+s,p-r+s]
    solid(section(a),section(b),m)
def write(name):
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(v,[],faces)
    keys=list(dict.fromkeys(ids))
    for key in keys:mesh.materials.append(bpy.data.materials.get(key) or bpy.data.materials.new(key))
    for poly,key in zip(mesh.polygons,ids):poly.material_index=keys.index(key)
    bm=bmesh.new();bm.from_mesh(mesh)
    bmesh.ops.remove_doubles(bm,verts=bm.verts[:],dist=.00001)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:]);bm.to_mesh(mesh);bm.free();mesh.update()
    obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj)
    obj.select_set(True);bpy.context.view_layer.objects.active=obj
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),export_format='GLB',use_selection=True,export_animations=False,export_texcoords=False,export_yup=True,export_cameras=False,export_lights=False)
    bpy.data.objects.remove(obj,do_unlink=True);v.clear();faces.clear();ids.clear()
# A two-sided board with a recessed lacquer panel, pegs, gilt rules and end brackets.
bar((-1.31,0,0),(1.31,0,0),.15,'Frame',.615)
bar((-1.23,0,.077),(1.23,0,.077),.017,'SignFace',.471)
for k in (-1,1):
    bar((-1.36,.302*k,0),(1.36,.302*k,0),.192,'Oak',.074)
    bar((-1.26,.242*k,.094),(1.26,.242*k,.094),.019,'Brass',.025)
    bar((k*1.24,-.254,.095),(k*1.24,.254,.095),.022,'Brass',.035)
    bar((k*.87,0,0),(k*.87,0,-.32),.117,'Iron')
    for y in (-.151,.151):bar((k*1.14,y,.090),(k*1.14,y,.128),.047,'Gold')
write('鎏边店额')
# A real rope with folded pointed and forked pennants, small cast bells and clappers.
def sag(t):return ((t-.5)*8.,-1.89*t*(1.-t),.069*sin(t*pi))
for i in range(48):bar(sag(i/48),sag((i+1)/48),.029,'Oak')
for i in range(1,18):
    t=i/18;x,y,z=sag(t)
    if i in (5,9,13):
        bar((x,y,z),(x,y-.13,z),.022,'Iron')
        cylinder(x,y-.287,z,.095,.048,.163,'Brass')
        cylinder(x,y-.306,z,.111,.108,.029,'Gold')
        cylinder(x,y-.349,z,.024,.029,.052,'Iron')
    else:
        a=sag(t-.020);b=sag(t+.020)
        m=['Russet','Ochre','Accent','CanvasTrim','Violet'][i%5]
        point=(x+.031*sin(i*1.4),y-.372-.067*cos(i),z+.081*sin(i*.51))
        tip=(x,y-.164,z+.047)
        face([a,b,tip],m);face([a,tip,point],m);face([tip,b,point],m)
write('悬铃彩绳')
# Basket is attached to the lamp, above its existing foot; no free-standing posts.
bar((-.06,0,0),(.58,0,0),.061,'Iron')
bar((.07,-.35,0),(.385,0,0),.038,'Iron')
cylinder(.535,0,0,.06,.037,.073,'Brass')
for i in range(3):
    a=2*pi*i/3
    bar((.524,0,0),(.524+.243*cos(a),-.49,.243*sin(a)),.018,'Iron')
cylinder(.524,-.678,0,.14,.262,.197,'Basket',12)
for y,r in [(-.67,.157),(-.502,.269)]:cylinder(.524,y,0,r,r,.033,'Brass',12)
rng=random.Random(142)
for i in range(23):
    a=i*2.4;r=.236*(i/23)**.5
    x=.524+r*cos(a);z=r*sin(a);h=-.43+rng.uniform(-.015,.129)-.23*r
    bar((.524,-.54,0),(x,h,z),.031,'Leaf')
    cylinder(x,h-.074,z,.037,.086,.072,'Leaf',6)
    cylinder(x,h-.019,z,.064,.047,.073,['Petal','Violet','Ochre','Petal'][i%4],6)
for i in range(9):
    a=i*2*pi/9;x=.524+.272*cos(a);z=.272*sin(a)
    tail=rng.uniform(.204,.503)
    bar((x,-.455,z),(x,-.455-tail,z),.018,'Leaf')
    for j in range(5):
        y=-.473-j*tail*.20
        bar((x,y,z),(x+.076*(-1)**j,y-.085,z+.04),.035,'Leaf',.084)
write('垂花灯篮')
