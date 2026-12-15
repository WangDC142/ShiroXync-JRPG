extends RefCounted
## Surveyed surface graph. Each horizontal connection is verified against the
## same height/clearance test used by keyboard walking. One vertex per 0.145 m.
const STEP=.145
const ORIGIN=Vector2(-29.58,-29.0)
const W=410
const H=350
const RADIUS=.071
const PLAN_RADIUS=.106
var streets
var barriers
var graph=AStar3D.new()
var top=PackedFloat32Array()
var present=PackedByteArray()
var survey={}
const ATLAS_VERSION=2
func bind(ground,blocks):
	streets=ground;barriers=blocks
func elevation(pt):
	for b in barriers:
		if b.has_point(pt):return -999.
	for j in range(streets.size()-1,-1,-1):
		var a=streets[j];var r=a[0]
		if r.has_point(pt):
			var f=(pt.x-r.position.x)/r.size.x if a.size()>3 else (pt.y-r.position.y)/r.size.y
			return lerpf(a[1],a[2],clampf(f,0.,1.))
	return -999.
func ok(at,to):
	var y=elevation(to)
	return y> -10. and absf(at.y-y)<.163
func can_step(at,to,clearance=RADIUS):
	# Compare clearance to the surface at the new centre, not to last frame's
	# altitude. Otherwise the effective maximum slope depends on frame rate.
	var h=elevation(to)
	if h< -10. or absf(at.y-h)>.166:return false
	var center=Vector3(to.x,h,to.y)
	for offset in [Vector2(1.,1.),Vector2(-1.,1.),Vector2(1.,-1.),Vector2(-1.,-1.)]:
		if not ok(center,to+offset*clearance):return false
	return true
# A 6.3 save can be tucked under a new candlestand or the enlarged
# woodpile. Resolve that small overlap without snapping the player across
# the district. Only sample the local floor, never a graph under construction.
func clear_footing(saved):
	var origin=Vector2(saved.x,saved.z)
	var y=elevation(origin)
	var p=Vector3(saved.x,y,saved.z)
	if y> -10. and can_step(p,origin):return p
	for ring in range(1,19):
		for spoke in 24:
			var a=TAU*spoke/24.
			var q=origin+Vector2(sin(a),cos(a))*(ring*.061)
			var h=elevation(q)
			if h< -10. or absf(saved.y-h)>.257:continue
			var cell=Vector3(q.x,h,q.y)
			if can_step(cell,q,PLAN_RADIUS):return cell
	return Vector3.INF

func snapshot():
	return {"v":ATLAS_VERSION,"tile":STEP,"extent":Vector2i(W,H),"base":ORIGIN,"present":present,"top":top,"points":graph.get_point_count(),"chart":make_paper()}
func can_unpack():
	return survey.get("v",-1)==ATLAS_VERSION and survey.get("tile",0.)==STEP and survey.get("extent",Vector2i.ZERO)==Vector2i(W,H) and survey.get("base",Vector2.ZERO)==ORIGIN and survey.get("top",[]).size()==W*H and survey.get("present",[]).size()==W*H
func scan():
	if graph.get_point_count()>0:return
	if can_unpack():
		top=survey.top;present=survey.present
		graph.reserve_space(survey.points+32)
		for i in W*H:
			if present[i]:
				var p=ORIGIN+Vector2(i%W,i/W)*STEP
				graph.add_point(i,Vector3(p.x,top[i],p.y))
	else:_sample_surface()
	_link_graph()
func _sample_surface():
	var count=W*H
	graph.reserve_space(50000)
	top.resize(count);top.fill(-999.)
	present.resize(count);present.fill(0)
	# Populate just the union of the rectangles, outside the per-frame loop.
	for row in streets:
		var start=Vector2i(((row[0].position-ORIGIN)/STEP).ceil())
		var end=Vector2i(((row[0].end-ORIGIN)/STEP).ceil())
		for v in range(maxi(0,start.y),mini(end.y,H)):
			for u in range(maxi(0,start.x),mini(end.x,W)):
				var id=v*W+u
				if present[id]!=0:continue
				var p=ORIGIN+Vector2(u,v)*STEP
				var h=elevation(p)
				if h< -10.:continue
				var at=Vector3(p.x,h,p.y)
				if not can_step(at,p,PLAN_RADIUS):continue
				top[id]=h;present[id]=1;graph.add_point(id,at)
func _link_graph():
	for v in range(1,H-1):
		for u in range(1,W-1):
			var i=v*W+u
			if not present[i]:continue
			var a=_near(i,i-1)
			var b=_near(i,i-W)
			if a:graph.connect_points(i,i-1)
			if b:graph.connect_points(i,i-W)
			if a and b and _near(i,i-W-1):graph.connect_points(i,i-W-1)
			if b and _near(i,i+1) and _near(i,i-W+1):graph.connect_points(i,i-W+1)
func _near(i,j):
	return present[j] and absf(top[i]-top[j])<.13
func index(v):
	return Vector2i(((v-ORIGIN)/STEP).round())
func nearest(q,r=26):
	var mid=index(Vector2(q.x,q.z))
	var best=-1;var score=INF
	for rad in range(r+1):
		for v in range(-rad,rad+1):
			for u in range(-rad,rad+1):
				if abs(v)!=rad and abs(u)!=rad:continue
				var x=u+mid.x;var z=v+mid.y
				if x<=0 or x>=W or z<=0 or z>=H:continue
				var id=z*W+x
				if not present[id]:continue
				var p=graph.get_point_position(id)
				var value=(p-q).length_squared()
				if value<score:score=value;best=id
		if best>=0 and score<=(STEP*(rad+.26))**2:break
	return best
func straight(a,b):
	var steps=maxi(1,ceili(a.distance_to(b)/.044))
	var current=a
	for j in range(1,steps+1):
		var p=a.lerp(b,float(j)/steps)
		var xy=Vector2(p.x,p.z)
		if not can_step(current,xy,.093):return false
		current=Vector3(p.x,elevation(xy),p.z)
	return true
func path(a,b,reach=0.):
	scan()
	var start=nearest(a,8)
	var end=nearest(b,21 if reach<.01 else 15)
	if start<0 or end<0:return []
	var pts=graph.get_point_path(start,end)
	if pts.size()==0:return []
	if reach>0. and pts[-1].distance_to(b)>reach:
		return []
	var res=[];var i=0;var prev=a
	while i<pts.size():
		var j=mini(i+17,pts.size()-1)
		while j>i and not straight(prev,pts[j]):j-=1
		if prev.distance_to(pts[j])>.018:
			res.append(pts[j]);prev=pts[j]
		i=j+1
	if reach<=0. and b.distance_to(pts[-1])<.3 and straight(prev,b):res.append(b)
	return res
func select_surface(cam,point):
	# Intersect every navigable planar strip in front-to-back order; a roof
	# doesn't steal the target of the walk beneath the cutaway.
	var flat=cam.project_ray_origin(point)
	var ray=cam.project_ray_normal(point)
	var result=Vector3.INF
	var nearest_dist=INF
	for a in streets:
		var r=a[0]
		var axis=Vector3.RIGHT if a.size()>3 else Vector3.BACK
		var n=(a[2]-a[1])/(r.size.x if a.size()>3 else r.size.y)
		var pivot=r.position.x if a.size()>3 else r.position.y
		var denom=ray.y-axis.dot(ray)*n
		if absf(denom)<.00001:continue
		var distance=(a[1]+(flat.dot(axis)-pivot)*n-flat.y)/denom
		if distance<0. or distance>nearest_dist:continue
		var hit=flat+ray*distance
		var p=Vector2(hit.x,hit.z)
		if not r.has_point(p) or absf(elevation(p)-hit.y)>.1:continue
		nearest_dist=distance;result=hit
	return result

# An elevation print for the map and the small circular compass. Both use the
# same cell centres as walking and hit testing. No extra texture is imported.
func make_paper():
	var img=Image.create_empty(W,H,false,Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	for v in range(1,H-1):
		for u in range(1,W-1):
			var i=v*W+u
			if not present[i]:continue
			var edge=not (present[i-1] and present[i+1] and present[i-W] and present[i+W])
			var elev=top[i]
			var shade=Color("384d62").lerp(Color("7b98a3"),clampf(elev/4.48,.0,1.)*.797)
			var slope=absf(top[i-1]-top[i+1])>.035 or absf(top[i-W]-top[i+W])>.04
			if edge:shade=Color("a8c2c8")
			elif slope:
				var along=absf(top[i-1]-top[i+1])>.037
				if (u if along else v)%3==0:shade=Color("aabec5")
				else:shade=Color("4f6e79")
			elif posmod(u+v,11)==0:shade=shade.lightened(.042)
			img.set_pixel(u,v,shade)
	return img.get_data()

