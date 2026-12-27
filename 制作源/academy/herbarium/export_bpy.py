"""Blender background exporter. Uses the saved editable scene, without applying changes to it."""
import bpy,numpy as np,json,struct,math
from mathutils import Vector as V
from mathutils.bvhtree import BVHTree
from pathlib import Path
D=Path(__file__).parent
s=next(s for s in bpy.data.scenes if s.get('project')=='Windford herbal Apothecary 01')
bpy.context.window.scene=s
objects=[o for o in s.objects if 'socket' in o]
print('SCENE',s.name,'Objects',len(objects),flush=True)
piv=json.loads((D/'pivots.json').read_text())
verts=[];faces=[];batches={}
for o in objects:
 m=o.data;offset=len(verts)
 verts.extend([o.matrix_world@v.co for v in m.vertices])
 faces.extend([tuple(offset+i for i in p.vertices) for p in m.polygons])
 batches.setdefault(o['socket'],[]).append(o)
tree=BVHTree.FromPolygons(verts,faces)
dirs=[V(v).normalized() for v in [(.3,-.53,.93),(-.61,.45,1.),(.93,.38,.42),(-.76,-.59,.31),(.18,-.88,.35),(-.15,.96,.32)]]
def shade(p,n):
 if n.z<-.92:n=-n
 base=p+n*.004
 oc=0.
 for ray in dirs:
  if ray.dot(n)<-.08:continue
  dist=tree.ray_cast(base,ray,.37)[3]
  if dist is not None:oc+=1-dist/.37
 return max(.49,1.-oc*.091)
def convert(a):return np.array(a)[:,[0,2,1]]*[1,1,-1]
def layer(seq,k,n,dtype='f'):
 a=np.empty(len(seq)*n,dtype=dtype);seq.foreach_get(k,a);return a.reshape(-1,n)
with (D/'herbal.meshbin').open('wb') as file:
 for key,obs in batches.items():
  blocks=[];idx=[];off=0
  for o in obs:
   m=o.data;m.calc_loop_triangles()
   p=layer(m.vertices,'co',3);p+=np.array(o.location)
   ao=np.array([shade(V(v),m.vertices[i].normal) for i,v in enumerate(p)])
   vid=layer(m.loops,'vertex_index',1,'i').ravel()
   norm=layer(m.corner_normals,'vector',3)
   uv=layer(m.uv_layers.active.data,'uv',2)
   indices=layer(m.loop_triangles,'loops',3,'i')
   mid=np.repeat(layer(m.polygons,'material_index',1,'i').ravel(),layer(m.polygons,'loop_total',1,'i').ravel())
   color=np.array([[int(mat['tone'][i:i+2],16)/255 for i in [0,2,4]] for mat in m.materials])[mid]
   code=np.array([mat['family'] for mat in m.materials])[mid]
   points=convert(p)[vid]-np.array(piv[key])
   data=np.column_stack([points,convert(norm),uv,color,ao[vid],code,np.zeros(len(code))])
   blocks.append(data);idx.append(indices[:,::-1]+off);off+=len(data)
  buf=np.vstack(blocks).astype('<f4');ii=np.vstack(idx).astype('<i4')
  file.write(struct.pack('<II',len(buf),ii.size))
  for a,b in [(0,3),(3,6),(6,8),(8,12),(12,14)]:file.write(buf[:,a:b].tobytes())
  file.write(ii.tobytes())
(D/'herbal.json').write_text(json.dumps(list(batches)))
print('Baked',len(batches),'modules,',len(verts),'source vertices',flush=True)
for o in s.objects:o.select_set('socket' in o)
bpy.ops.export_scene.gltf(filepath=str(D/'Windford_Herbal.glb'),use_selection=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
