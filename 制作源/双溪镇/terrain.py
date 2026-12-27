"""Import the prepared river valley without running the old project's build at import time.
Ground, roads and riverbank silhouettes are sampled from the supplied GLB. Keep only
the masonry, circulation structures and narrow seams that cannot be a height field.
"""
import json, struct, sys, math
from pathlib import Path
import numpy as np
import shapely as sh
from shapely.geometry import Polygon, box, Point
from scipy.ndimage import distance_transform_edt as edt, zoom
import mapbox_earcut as ear
from collections import defaultdict
src=Path(__file__).resolve().parent
out=src.parents[1]/'地图/风铃渡/双溪镇'
cache=src/'中间数据'
raw=Path(sys.argv[1] if len(sys.argv)>1 else 'E:/地图构建器/风铃渡')/'地形/Godot/data'
cache.mkdir(exist_ok=True)
# Apply the clock square to the supplied valley in memory. Never edit the asset library.
layout=json.loads((raw/'layout.json').read_text('utf8'))
lots={l['id']:l for l in layout['lots']}
walk=np.fromfile(raw/'walk.bin','<i2').reshape(2,layout['height'],layout['width'])
gx=layout['origin'][0]+np.arange(layout['width'])*layout['cell']
gz=layout['origin'][1]+np.arange(layout['height'])*layout['cell']
# Restore the ground and avatar margin underneath the three displaced lots.
for key in ['P07','P09','P10']:
    x,y,z=lots[key]['anchor']
    for a,b,c,d in lots[key]['slabs']:
        idx=(gx>=x+a-.41)&(gx<=x+c+.41)
        idz=(gz>=z+b-.41)&(gz<=z+d+.41)
        walk[0][np.ix_(idz,idx)]=round(100*(y+.028))
layout['lots']=[lot for lot in layout['lots'] if lot['id'] not in ('P07','P10')]
retired={'Academy_Ramp','B3_Market'}
links={r['id']:r for r in layout['links']}
market=links['B3_Market']
ramp=links['Academy_Ramp']
layout['links']=[r for r in layout['links'] if r['id'] not in retired]

# The lower sheet already holds the complete sunken waterfront walk and no river
# cells. Expose it on the main sheet, including the clearance at both former lips.
west,_,mid=market['start']
east=market['end'][0]
half_span=(market['width']+.55)*.5
cut=np.ix_(np.abs(gz-mid)<half_span+.4,(gx>west-.36)&(gx<east+.26))
walk[0][cut]=walk[1][cut]
layout['stops'][0]=['西岸早市',-18.35,14.25,3.03]
layout['stops'][3][0]='西岸水巷'

# Restore a level lower terrace. Keep the original upper path and the same
# wall clearance as on either side of the former ramp.
rx,base_y,foot_z=ramp['start']
_,top_y,wall_z=ramp['end']
rw=ramp['width']*.5
width=np.abs(gx-rx)<rw+.36
walk[0][np.ix_((gz>wall_z-.26)&(gz<wall_z+.36),width)]=-10000
walk[0][np.ix_((gz>=wall_z+.36)&(gz<foot_z+.15),width)]=round((base_y+.028)*100)
tower=lots['P09']
scale=1.22
half=2.64*scale
front=-17.2+half
tower.update(building=8,name='双溪钟楼',anchor=[0.,3.,-17.2],height=17.40*scale,scale=scale,
             slabs=[[-half,-half,half,half]],area=(2*half)**2,
             doors=[[0.,3.,front+.015]],approach=[[0.,front+1.48]],
             aperture=2.16*scale)
tower.pop('source',None)
walk[0][np.ix_(np.abs(gz+17.2)<half+.33,np.abs(gx)<half+.33)]=-10000
layout['plaza']={'center':[0.,3.,3.2],'scale':1.41,'number':10,'name':'四铃泉','stop':1}
layout['stops'][1]=['河心广场',0.,7.5,3.03]
(cache/'layout.json').write_text(json.dumps(layout,ensure_ascii=False,indent=1),'utf8')
walk.tofile(cache/'walk.bin')
b=(raw/'Windbell.glb').read_bytes()
n=struct.unpack_from('<I',b,12)[0]
g=json.loads(b[20:20+n])
def read(index):
    a=g['accessors'][index];v=g['bufferViews'][a['bufferView']]
    return np.frombuffer(b, '<f4' if a['componentType']==5126 else 'u1',offset=28+n+v['byteOffset'],count=a['count']*int(a['type'][-1])).reshape(a['count'],-1)
groups={};ground={};paving={}
def footprint(v):
    top=v[(np.ptp(v[:,:,1],axis=1)<.00001)&(v[:,0,1]>0)]
    return sh.union_all(sh.polygons(top[:,:,[0,2]]),grid_size=.00001).buffer(0)
def close_wall(v,c,axis,at,lo,hi,top,cap_only=False):
    # Extend matching courses from the straight return alongside this opening.
    # Each wall retains its original height, coping, stone colours and bevels.
    U,Y,W=v[:,:,axis],v[:,:,1],v[:,:,2-axis]
    pieces=[v];colours=[c]
    if not cap_only:
        keep=(np.abs(W-at).max(1)<.03)&np.isclose(U.max(1),lo)&(np.ptp(U,axis=1)>.1)
        if not np.any(keep & (Y.min(1)<top-1)):raise ValueError('Missing adjacent retaining wall')
        wall=v[keep].copy()
        wall[:,:,axis]=np.where(np.isclose(wall[:,:,axis],lo),hi,lo)
        pieces.append(wall);colours.append(c[keep])
    # Bevelled coping blocks and matching short vertical ribs. Use a full
    # neighbour as the pattern, preserving its normals and face shading.
    near=(np.abs(W-at).max(1)<.17)&(U.max(1)<lo)&(U.min(1)>lo-1.5)
    cap=near&(Y.min(1)>top-.13)&(Y.max(1)<top+.12)
    rib=near&(Y.min(1)>top-.80)&(Y.max(1)<top-.15)&(np.abs(W-at).max(1)<.08)
    for source,pitch in ([(cap,1.4)] if cap_only else [(cap,1.12),(rib,1.85)]):
        # The island's short return has only one stone. Trim longer sample
        # windows to the last connected block nearest the open end.
        indices=np.flatnonzero(source)
        if len(indices)<20:raise ValueError('Incomplete coping or corbel')
        block=indices[-20:]
        template=v[block]
        u=template[:,:,axis];a,b=u.min(),u.max()
        count=max(1,round((hi-lo)/pitch))
        step=(hi-lo)/count
        for i in range(count):
            part=template.copy()
            span=step*.982 if source is cap else b-a
            part[:,:,axis]=lo+(i+.5)*step+(u-(a+b)*.5)*span/(b-a)
            pieces.append(part);colours.append(c[block])
    return np.concatenate(pieces),np.concatenate(colours)

for m in g['meshes']:
    name=m['name'];attr=m['primitives'][0]['attributes']
    v=read(attr['POSITION']).reshape(-1,3,3).astype('float64')
    c=read(attr['COLOR_0'])[::3,:3]/255.
    if name in retired:continue
    if name=='IsletShore':
        v,c=close_wall(v,c,2,east,mid-half_span-.06,mid+half_span+.06,3.)
    elif name=='LowerWall':
        v,c=close_wall(v,c,2,west,mid-half_span-.06,mid+half_span+.06,3.,cap_only=True)
    elif name=='UpperSchool':
        v,c=close_wall(v,c,0,wall_z,rx-rw-.045,rx+rw+.045,top_y)
    if name.startswith('Ground_'):
        ground[name[7:]]=(footprint(v),float(v[:,:,1].max()))
        continue
    if name.startswith('Paving_'):
        paving[name[7:]]=footprint(v)
        continue
    if name.startswith('Lot_') or name in ['ParcelMarkers','WaterGlints','Shallows','PaverDetail','Meadow','Ridge','RiverBed','Water','RoadJoints','RoadEdges']:continue
    lum=np.sum(c*np.array([.28,.60,.12]),axis=1)
    col=lum[:,None]*np.array([1,.984,.965])+.007
    if name.startswith('Pier'):col=lum[:,None]*np.array([1.17,1.02,.906])+.02
    if name in ['BankRocks','Foothills','FallsRock']:col=lum[:,None]*np.array([.98,1.055,1.085])+.033
    if name=='Falls':col=lum[:,None]*np.array([.98,1.44,1.65])
    groups[name]=(v,col)
# The asset library cuts the ramp footprint out of the ground. Rejoin the
# lower lawn before deriving the edge skirts, height field and shoreline.
ramp_lawn=box(rx-rw,wall_z,rx+rw,foot_z)
ground['East']=(sh.union(ground['East'][0],ramp_lawn,grid_size=.00001),base_y)
# Close the east-west paving at the old ramp foot, leaving the upper lawn clear.
paving['East']=paving['East'].difference(box(rx-rw-.7,wall_z-.01,rx-rw+.01,wall_z+.75))
road_end=Polygon([(rx-rw,-10.92),(rx-1.8,-10.46),(rx-1.25,-10.25),
    (rx+1.55,-10.0),(rx+2.02,-10.15),(rx+rw,-10.42),(rx+rw,foot_z+.1),(rx-rw,foot_z+.1)])
paving['East']=sh.union(paving['East'],road_end,grid_size=.00001)
# Floor rings close the fractional cells along quays and staircase edges. They cover
# less than one metre of ground. Terrain3D is the playing surface throughout the town.
def triangulate(poly,h):
    verts=[]
    for pp in sh.get_parts(poly):
        if pp.geom_type!='Polygon' or pp.area<.0001:continue
        rings=[np.asarray(r.coords)[:-1] for r in [pp.exterior,*pp.interiors]]
        v=np.vstack(rings)
        idx=ear.triangulate_float64(v,np.cumsum([len(r) for r in rings],dtype=np.uint32))
        t=np.column_stack((v[:,0],np.full(len(v),h),v[:,1]))[idx].reshape(-1,3,3)
        flip=np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0])[:,1]<0
        t[flip]=t[flip,::-1]
        verts.append(t)
    return np.concatenate(verts)
for name,(poly,y) in ground.items():
    strip=poly.difference(poly.buffer(-.74,join_style=2))
    vs=[triangulate(strip,y-.002)]
    for pp in sh.get_parts(poly):
        for ring in [pp.exterior,*pp.interiors]:
            for a,c in zip(ring.coords,list(ring.coords)[1:]):
                x,z=a;X,Z=c
                # Offset the backup skirt slightly into the bank so it cannot z-fight the dressed retaining wall.
                from shapely.geometry import Point
                L=max(1e-6,math.hypot(Z-z,X-x));dx,dz=.048*(Z-z)/L,-.048*(X-x)/L
                if not pp.contains(Point((x+X)/2+dx,(z+Z)/2+dz)):dx,dz=-dx,-dz
                x+=dx;X+=dx;z+=dz;Z+=dz
                vs.append(np.array([[[x,y-.008,z],[X,y-.008,Z],[x,-1.53,z]],[[x,-1.53,z],[X,y-.008,Z],[X,-1.53,Z]]]))
    v=np.concatenate(vs)
    groups['Edge_'+name]=v,np.repeat([[.37,.397,.394]],len(v),axis=0)
# Build a compact, standard GLB with one named primitive per architectural part.
js={'asset':{'version':'2.0','generator':'Windbell / original valley trim'},'scene':0,'scenes':[{'nodes':[]}],'nodes':[],'meshes':[],'accessors':[],'bufferViews':[],'buffers':[],'materials':[{'name':'Limestone','doubleSided':True,'pbrMetallicRoughness':{'metallicFactor':0,'roughnessFactor':1}}]}
buf=bytearray()
def acc(ar):
    ix=len(js['accessors']);typ='VEC'+str(ar.shape[1]);ispos=ar.dtype.kind=='f'
    js['bufferViews'].append({'buffer':0,'byteOffset':len(buf),'byteLength':ar.nbytes})
    a={'bufferView':ix,'componentType':5126 if ispos else 5121,'count':len(ar),'type':typ}
    if ispos:a.update(min=ar.min(0).tolist(),max=ar.max(0).tolist())
    else:a['normalized']=True
    buf.extend(ar.tobytes());js['accessors'].append(a)
    return ix
for name,(v,col) in groups.items():
    ns=np.cross(v[:,1]-v[:,0],v[:,2]-v[:,0]);L=np.linalg.norm(ns,axis=1);ok=L>1e-8
    v=v[ok];ns=ns[ok]/L[ok,None];rgba=np.full((len(v),4),255,'uint8')
    rgba[:,:3]=np.rint(np.clip(col[ok],0,1)*255)
    at={'POSITION':acc(v.reshape(-1,3).astype('<f4')),'NORMAL':acc(np.repeat(ns,3,axis=0).astype('<f4')),'COLOR_0':acc(np.repeat(rgba,3,axis=0))}
    i=len(js['meshes']);js['meshes'].append({'name':name,'primitives':[{'attributes':at,'material':0}]})
    js['nodes'].append(dict(name=name,mesh=i));js['scenes'][0]['nodes'].append(i)
js['buffers']=[{'byteLength':len(buf)}]
j=json.dumps(js,separators=(',',':')).encode();j+=b' '*(-len(j)%4)
(out/'地形/桥阶与驳岸.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(j)+len(buf),len(j),b'JSON')+j+struct.pack('<I4s',len(buf),b'BIN\0')+buf)
# Sixteen 256x256 regions at 25 cm. Terraces from the real slab elevations.
N=1024
X,Z=np.meshgrid(np.arange(N)/4-128,np.arange(N)/4-128)
def mask(p):
    sh.prepare(p)
    return sh.intersects_xy(p,X,Z)
def sm(v):
    u=np.clip(v,0,1)
    return u*u*(3-2*u)
H=np.full_like(X,-1.69)
# Waterfall basin, new sculpted shoulders and ridges beyond the old playable boundary.
hills=np.maximum((np.abs(X)-48)*.104,(-Z-36)*.125)
noise=np.random.default_rng(1611)
# Nested, non-periodic bands give the high valley irregular ribs and rock shelves.
def detail(n):
    return zoom(noise.normal(size=(n,n)),N/n,order=3)
mass=detail(14)*2.45+detail(26)*1.39+detail(56)*.72+detail(108)*.34+detail(204)*.13
mount=6.6+mass+.38*np.sin(mass*2.35)+.08*detail(327)
rug=sm((np.abs(X)-4.8)/5.+np.maximum(0,-Z-50)*.25)*sm((49-Z)/18+np.maximum(0,np.abs(X)-57)*.04)
ridge=sm(hills)
H+=sm(hills+.3)*rug*(5.+mount*ridge+sm((hills-1.1)*.8)*5)
lawns=np.zeros_like(X,bool)
for label,(poly,y) in ground.items():
    m=mask(poly)
    # Retain 1:1 height through the walkable area, lowering the outer half-cell behind the kerb.
    usable=mask(poly.buffer(-.27,join_style=2))
    base=y-.012+np.zeros_like(H)
    base+=np.maximum(0,H-y+.012)*ridge
    H[usable]=base[usable];lawns|=m
for link in layout['links']:
    if link['kind']=='bridge':continue
    x,y,z=link['start'];u,v,w=link['end'];dx=u-x;dz=w-z;L=math.hypot(dx,dz)
    t=((X-x)*dx+(Z-z)*dz)/L
    m=(abs((X-x)*dz-(Z-z)*dx)/L<link['width']/2+.18)&(t>=-.25)&(t<=L+.25)
    H[m]=np.minimum(y+(v-y)*np.clip(t[m]/L,0,1)-.13, np.maximum(H[m],y+(v-y)*np.clip(t[m]/L,0,1)-.16))
    lawns|=m
# Pave the vacated shop and its thresholds. Keep grass at the shoreline.
island=ground['Island'][0]
court=sh.union_all([Point(0.,3.2).buffer(5.95,quad_segs=32),
    box(-3.48,-13.3,3.48,1.75).buffer(1.67,quad_segs=6),
    box(-2.67,-15.75,2.67,-13.6).buffer(.87),box(-4.71,4.12,-3.7,10.55).buffer(1.37)])
paving['Island']=paving['Island'].union(court.intersection(island.buffer(-.76))).buffer(.38).buffer(-.38)
street=mask(sh.union_all(list(paving.values())))
houses=sh.union_all([box(l['anchor'][0]+x,l['anchor'][2]+z,l['anchor'][0]+u,l['anchor'][2]+v) for l in layout['lots'] for x,z,u,v in l['slabs']])
dist_house=edt(~mask(houses))*.25
dist_st=edt(~street)*.25
# Relief is restricted to unpaved gardens and becomes level at the street and door sills.
H+=lawns*sm((dist_st-.4)/1.55)*sm((dist_house-.7)/1.8)*sm((edt(lawns)*.25-.9)/1.4)*(.09+.055*np.sin(X*1.03+Z*.3)+.04*np.cos(Z*1.2))
H.astype('<f4').tofile(cache/'高度.raw')
# Linear data texture packed into a Godot ImageTexture at bake time, no colour conversion.
# R road coverage, G edge, B wall contact and A shore distance.
N2=2048
X,Z=np.meshgrid(np.arange(N2)/16-64,np.arange(N2)/16-64)
m=mask(sh.union_all(list(paving.values())))
signed=(edt(m)-edt(~m))/16
shore=~mask(sh.union_all([g[0] for g in ground.values()]))
data=np.stack([sm(signed/.13+.5),np.maximum(0,1-np.abs(signed-.145)/.16),sm(edt(~mask(houses))/16/1.75),sm(edt(shore)/16/2.6)],axis=-1)
np.rint(data*255).astype('uint8').tofile(cache/'街区.raw')
print('Stonework',len(groups),'regions',H.shape,'range',H.min(),H.max())
print('land',[(k,round(v[0].area),v[1]) for k,v in ground.items()])
print('lot profiles',[round(H[round((v['anchor'][2]+128)*4),round((v['anchor'][0]+128)*4)],3) for v in layout['lots']])