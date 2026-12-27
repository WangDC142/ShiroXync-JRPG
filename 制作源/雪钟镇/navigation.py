"""Build physical movement from the street footprints and the actual open-pose building triangles."""
from streets import *
from PIL import Image,ImageDraw
import scipy.ndimage as nd
import hashlib
def make_rooms():
 rooms=[]
 for k,(p,m) in enumerate(MS,1):
  g,c,v=verify.load(p.parent/'完整装配.glb')
  turns={}
  for name,t in c.items():
   if 'Open' in t:turns[name]=float(2*math.atan2(t['Open'][-1,1],t['Open'][-1,3]))
  chunks=list(v(0,opened=True))
  squares=[]
  for j in range(m['floorCount']):
   h=j*3.74
   footprint=sh.union_all([box(*f['rect']) for f in m['footprints'] if f['floor']==j])
   if k==6:footprint=footprint.union(Polygon([(-4.45,-9),(4.45,-9),(4.45,-12.95),(2.47,-14.81),(-2.47,-14.81),(-4.45,-12.95)]))
   if j==1 and k==4:footprint=footprint.union(box(-4.8,4.1,4.8,5.55))
   for o in m['openings']:
    if o['kind']!='door' or o['floor']!=j:continue
    x,_,z=o['centerBottom'];w=o['width']/2
    footprint=footprint.union(box(x-w,z-.86,x+w,z+.78))
   x0,z0,x1,z1=footprint.bounds;ox=math.floor(x0-1);oz=math.floor(z0-1);step=.025
   W=math.ceil((x1-ox+1)/step);H=math.ceil((z1-oz+1)/step)
   # A binary occupancy array indexed in metres, independent of the rendering camera.
   mask=Image.new('1',(W,H),0);draw=ImageDraw.Draw(mask)
   for t,_,_,name in chunks:
    if name=='Arrival' or name.startswith('Slab_'):continue
    if name.startswith('Stair') and 'Handrail' not in name and 'WellGuard' not in name:continue
    sel=(t[:,:,1].max(1)>h+.063)&(t[:,:,1].min(1)<h+1.70)
    if not sel.any():continue
    tris=np.rint((t[sel][:,:,[0,2]]-[ox,oz])/step).astype(int).reshape(-1,6)
    for tri in tris.tolist():draw.polygon(tri,1)
   walls=edt(~np.asarray(mask,dtype=bool))*step
   coords0=np.arange(W)*step+ox;coords1=np.arange(H)*step+oz
   ok=(walls>.267)&sh.intersects_xy(footprint.buffer(-.181),coords0[None,:],coords1[:,None])
   s=m.get('stair')
   if s:
    holes=[]
    if j==1:
     holes=[box(*a).buffer(.096) for a in s['wellRects']]
     exitline=s['flights'][1];u,v,dx,dz,n=exitline;u+=(n-1)*.23*dx;v+=(n-1)*.23*dz
     holes=[q.difference(box(u-.13-abs(dz)*.26,v-.13-abs(dx)*.26,u+.13+abs(dz)*.26,v+.13+abs(dx)*.26)) for q in holes]
    else:
     a,b,dx,dz,n=s['flights'][0];holes.append(cutline(a+dx*.055,b+dz*.055,a+dx*n*.23,b+dz*n*.23,1.035))
     holes.append(box(*s['landing']).buffer(.11))
    ok&=~sh.intersects_xy(sh.union_all(holes),coords0[None,:],coords1[:,None])
   # Validate the clear centre lines and both end positions of stair travel.
   for route in m['passages']:
    if route['floor']!=j:continue
    line=L(route['points']);pts=np.asarray([line.interpolate(d).coords[0] for d in np.arange(0,line.length,.045)])
    keep=sh.contains_xy(footprint.buffer(-.22),pts[:,0],pts[:,1])
    idx=np.rint((pts[keep]-[ox,oz])/step).astype(int)
    bad=~ok[idx[:,1],idx[:,0]]
    if bad.any():print('ROOM CLEARANCE',k,j,route['name'],int(bad.sum()),pts[keep][bad][0])
   name='房型%d_%d.bin'%(k,j);ok.astype('u1').tofile(OUT/name)
   squares.append(dict(w=W,h=H,x=ox,z=oz,cell=step,file=name))
  rooms.append(dict(name=m['name'],kind=k,folder=p.parent.name,filename=str(p.parent/'完整装配.glb'),floors=squares,stair=m.get('stair') or {},parts=[{**{key:p[key] for key in ['id','asset','type','floor','category','position','pivots']},'angles':[turns[n] for n in p['pivots']]} for p in m['parts']],rooms=m['rooms'],passages=m['passages'],bounds=m['files']['完整装配']['bounds']))
 write(OUT/'房型.json',rooms)
def heights():
 R=.29;ox=-60;oz=-57;cell=.0625;W=1840;H=2128
 xs=np.arange(W)*cell+ox;zs=np.arange(H)*cell+oz
 ground=np.full((H,W),-10000,dtype='<i2');bridge_grid=np.full_like(ground,-10000)
 def put(g,h,grid=ground,match=None):
  if g.is_empty:return
  x,z,X,Z=g.bounds
  i=max(0,math.floor((x-ox)/cell)-1);j=min(W,math.ceil((X-ox)/cell)+2)
  a=max(0,math.floor((z-oz)/cell)-1);b=min(H,math.ceil((Z-oz)/cell)+2)
  if j<=i or b<=a:return
  sh.prepare(g)
  mask=sh.intersects_xy(g,xs[None,i:j],zs[a:b,None])
  view=grid[a:b,i:j]
  if match is not None:mask&=(np.abs(view-match*100)<93)
  view[mask]=round(h*100)
 # Merge flat patches with the matching side of each staircase before insetting the guard line.
 for g,h in primary:
  put(g,h)
 for name,x,z,X,Z,w,lo,hi,n,pad in flights:
  put(cutline(x,z,X,Z,w-.19),lo)
 for g,h in paints:put(g.buffer(.003,cap_style='flat'),h)
 for g,h in side:put(g,h,bridge_grid)
 # Standing room at the two abutments, level selection handled by nearest height in game.
 put(box(-21.29,6.141,-20.97,10.659),MAIN,bridge_grid)
 put(box(-8.22,6.141,-7.86,10.659),MAIN,bridge_grid)
 # Physical edges of platforms. A straight route must not be severed at an internal material seam.
 free=ground>-9000;ground[edt(free)*cell<.286]=-10000
 for g,h in blocks:
  put(g.buffer(R,quad_segs=4),-100,match=h)
 for l in lots:
  h=l['y']-.304;x,z=l['front'];k=l['building'];a,b=l['x'],l['z']
  walls=sh.union_all([box(a+r[0],b+r[1],a+r[2],b+r[3]) for r in l['slabs']])
  if k==6:walls=walls.union(box(a-4.82,b-15.1,a+4.82,b-10.48))
  put(walls.buffer(.29),-100)
  topd=[0,1.483,.695,.819,.94,1.493,2.239,1.777][k]
  ww=[0,2.471,2.095,2.328,2.352,2.456,5.857,3.256][k]*.5
  put(box(x-ww-.13,z+topd,x+ww+.13,z+topd+.38),h+.152)
  put(box(x-ww,z+.29,x+ww,z+topd),h+.304)
  gap=l['gateWidth']/2-.286
  put(box(x-gap,z-.18,x+gap,z+topd),h+.304)
  l['topDepth']=topd
  # use the measured 3D silhouette near the pavement for porch posts and side equipment
  p=MS[k-1][0]
  for r in house_blocks[k]:
   u,v,w,t=r
   put(box(a+u,b+v,a+w,b+t).buffer(.253),-100,match=h)
 # Piers and handrails exist only below the clock bridge
 for u in [-20.91,-13.23,-8.3]:
  put(box(u-.54,5.43,u+.54,11.37).buffer(.16),-100,match=LOW)
 # Consistency check at all entrances, route centres, stops, and both travel directions.
 def sample(x,z,prev):
  i=int(round((x-ox)/cell));j=int(round((z-oz)/cell))
  return min([float(ground[j,i])*.01,float(bridge_grid[j,i])*.01],key=lambda h:abs(h-prev))
 failures=[]
 for l in lots:
  x,z=l['front']
  for t in np.arange(0,l['porch']+.62,.036):
   h=sample(x,z+t,l['y'])
   if abs(h-l['y'])>.35:
    failures.append((l['title'],'entrance',round(t,2),h));break
 for name,x,h,z in stops:
  if abs(sample(x,z,h)-h)>.53:failures.append((name,'stop'))
 for name,line in routes:
  line=L(line);prev=MAIN if name[:2]!='回望' else HIGH
  for d in np.arange(0,line.length,.034):
   x,z=line.interpolate(d).coords[0];h=sample(x,z,prev)
   if abs(h-prev)>.253:
    failures.append((name,round(x,2),round(z,2),round(prev,3),round(h,3)));break
   prev=h
 print('ROUTE CHECK',len(failures),failures)
 with open(OUT/'通行.bin','wb') as fp:ground.tofile(fp);bridge_grid.tofile(fp)
 # Data remains in integer centimetres; it is baked into a compressed Godot resource.
 plan=dict(origin=[ox,oz],cell=cell,width=W,height=H,lots=lots,stops=stops,routes=routes,flights=flights,
           levels=[[name,h,list(g.exterior.coords)] for name,g,h in levels],paving=paving,plazas=plazas,issues=failures)
 write(OUT/'雪钟镇.json',plan)
 return plan
house_blocks={}
def exterior_blocks():
 # Paired front posts, portico columns and protruding copper couplers.
 for k in range(1,8):
  p,m=MS[k-1];door=next(o for o in m['openings'] if o['kind']=='door' and o['floor']==0)
  cx,_,depth=door['centerBottom'];house_blocks[k]=[]
  g,c,v=verify.load(p.parent/'完整装配.glb')
  for tri,_,_,name in v(0,opened=True):
   if name=='Arrival' or 'Pivot' in name:continue
   foot=tri[(tri[:,:,1].min(1)<1.61)&(tri[:,:,1].max(1)>.11)&(tri[:,:,2].max(1)>depth+.245)]
   if not len(foot):continue
   for s in [-1,1]:
    col=foot[((foot[:,:,0]-cx)*s).min(1)>(door['width']/2-.04)]
    if not len(col):continue
    a,b=col[:,:,0].min(),col[:,:,2].min();d,e=col[:,:,0].max(),col[:,:,2].max()
    if d-a<1.12 and e-b<2.8 and e>depth+.23:house_blocks[k].append([float(a),float(b),float(d),float(e)])
def navigation(refresh=True):
 if refresh or not (OUT/'房型.json').exists():make_rooms()
 exterior_blocks()
 return heights()
if __name__=='__main__':
 surface();navigation()
