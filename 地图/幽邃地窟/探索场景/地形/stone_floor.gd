extends "res://程序/世界/footpaths.gd"
## One Terrain3D surface, plus three narrow vaults above the winding floor.
## Only accepted movement commits the height used to resolve a crossing.
const WALK=preload("res://地图/幽邃地窟/探索场景/地形/walk.res")
var land:Terrain3D
var spans=[]
var bases={}
const VESTIGES="res://地图/幽邃地窟/探索场景/场景配置/vestiges.json"

func _init(plan,ground):
	super(plan)
	land=ground
	for row in plan.spans:
		var a=Vector2(row[0],row[1])
		var delta=Vector2(row[3],row[4])-a
		spans.append([a,delta.normalized(),delta.length(),row[2],row[5],row[6],row[7]])

	# Use the same transforms as the rendered library. A pillar's shoulder
	# and the hanging bells are overhead, so only its foot blocks movement.
	var pieces=JSON.parse_string(FileAccess.get_file_as_string(VESTIGES))
	for row in pieces:
		var id=str(row[0])
		var pivot=Vector2(row[1],row[3])
		var s=float(row[5])
		match id:
			"Lantern":_base(pivot,row[2],.45*s)
			"Monolith":_base(pivot,row[2],.68*s)
			"Beacon":_base(pivot,row[2],.31*s)
			"Shard0","Shard1","Shard2":_base(pivot,row[2],.60*s)
			"Lintel","Reliquary":
				for side in [-1.,1.]:
					var local=Vector2(3.06*side,.67) if id=="Lintel" else Vector2(4.33*side,-1.41)
					_base(pivot+local.rotated(-row[4])*s,row[2],(.52 if id=="Lintel" else 1.09)*s)

func _base(p:Vector2,y:float,radius:float):
	var r=radius+BODY
	for x in range(floori((p.x-r)*.25),floori((p.x+r)*.25)+1):
		for z in range(floori((p.y-r)*.25),floori((p.y+r)*.25)+1):
			var key=Vector2i(x,z)
			if not bases.has(key):bases[key]=[]
			bases[key].append([p,y,r*r])

func free_at(p:Vector2,h:float,with_people=true):
	if not super.free_at(p,h,with_people):return false
	var cell=Vector2i(floori(p.x*.25),floori(p.y*.25))
	if bases.has(cell):
		for b in bases[cell]:
			if absf(b[1]-h)<1.63 and p.distance_squared_to(b[0])<b[2]:return false
	return true

func lower(p:Vector2):
	if not bounds.has_point(p):return VOID
	# Terrain3D returns the vertex at the lower grid corner on this build.
	# Interpolate the four vertices to keep diagonal stair movement continuous.
	var pitch=land.vertex_spacing
	var grid=p/pitch
	if WALK.get_pixelv(Vector2i(grid.round())).r<.5:return VOID
	var corner=grid.floor()
	var uv=grid-corner
	var src=Vector3(corner.x*pitch,0.,corner.y*pitch)
	var east=Vector3.RIGHT*pitch
	var south=Vector3.BACK*pitch
	var data=land.data
	var a=lerpf(data.get_height(src),data.get_height(src+east),uv.x)
	var b=lerpf(data.get_height(src+south),data.get_height(src+east+south),uv.x)
	var h=lerpf(a,b,uv.y)
	return h if is_finite(h) else VOID

func upper(p:Vector2):
	for s in spans:
		var offset=p-s[0]
		var along=offset.dot(s[1])
		if along<0. or along>s[2] or absf(offset.cross(s[1]))>s[5]:continue
		# Same horizontal run-in, crown and end bevels as crossings.py.
		var t=clampf((along/s[2]-.135)/.73,0.,1.)
		var swell=sin(t*PI)
		return lerpf(s[3],s[4],t*t*(3.-2.*t))+s[6]*swell*swell+.028
	return VOID

func level_at(p:Vector2,reference:float):
	var low=lower(p)
	var high=upper(p)
	if high==VOID:return low
	if low==VOID or absf(high-low)<.235:return maxf(high,low)
	return high if absf(high-reference)<absf(low-reference) else low

func sample(p:Vector2,_visible=false,record=false):
	if record:last_kind="stone"
	return level_at(p,Journey.hollow_y)

func walk(start:Vector2,step:Vector2,assist:bool=false):
	var point=start
	var count=maxi(1,ceili(step.length()/.078))
	for i in count:
		point=super.walk(point,step/count,assist)
		Journey.hollow_y=sample(point)
	return point

func location(p:Vector2):
	var pos=super.location(p)
	if pos.y>VOID+1.:Journey.hollow_y=pos.y-.024
	return pos

func crossing_label(p:Vector2)->String:
	var high=upper(p)
	if high==VOID:return ""
	if absf(high-Journey.hollow_y)<.25:return "桥上"
	if lower(p)!=VOID:return "桥下"
	return ""
