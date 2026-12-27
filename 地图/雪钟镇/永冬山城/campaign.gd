extends Node3D
## The same door, stair and two-sheet surface solver as the architectural study.
## The voyage scene owns the camera, audio, input, actors and post processing.
const Walking=preload("res://地图/雪钟镇/永冬山城/walk.gd")
const Style=preload("res://地图/雪钟镇/永冬山城/painted_style.gd")
var nav
var art
var overview=false
var trees=true
var persons=[]
var last_kind="ground"
var cases=[]
var foyer=-1
var level=-1
var lights=[]
var spawn=Vector2(6,14.8)
var bounds=Rect2(-56,-52,107,123)
var safe_point=Vector2.ZERO
func _ready():
	nav=Walking.new(self)
	art=Style.new()
	art.install(self)
	nav.locate(0)
	var q=Journey.foot
	var i=Journey.snow_room
	var f=Journey.snow_floor
	if i>=0 and i<nav.lots.size() and f>=0 and f<nav.lots[i].model.floors.size() and nav.clear(i,f,q):
		nav.inside=i
		nav.floor_index=f
		nav.p=Vector3(q.x,nav.lots[i].org.y+3.74*f,q.y)
	elif i>=0 and i<nav.lots.size():
		nav.visit(i)
	else:
		var h=nav.sample(q,Journey.snow_y if is_finite(Journey.snow_y) else 3.6)
		if h>-.5 and h<10.:nav.reset(Vector3(q.x,h,q.y))
	_sync()
	nav.update(0.,true)
	_decorate()
func _sync():
	if not nav.moving:
		safe_point=nav.flat(nav.p)
		Journey.snow_room=nav.inside
		Journey.snow_floor=nav.floor_index
		Journey.snow_y=nav.p.y
	if nav.changed or nav.inside!=foyer or nav.floor_index!=level:
		foyer=nav.inside
		level=nav.floor_index
		art.section(foyer,level,0)
		# Apply room visibility before the shared lens tests the sightline.
		$Land.visible=foyer<0
		$Terrain3D.visible=foyer<0
		if foyer>=0:
			$Village.visible=false
			$Trees.visible=false
			for i in nav.lots.size():get_node("Houses/"+nav.lots[i].id).visible=i==foyer
		nav.changed=false
func closest_safe(_p):return nav.flat(nav.p)
func sample(q,_visible=false,_record=false):
	if q.distance_squared_to(nav.flat(nav.p))<.00002:return nav.p.y
	return nav.sample(q,nav.p.y)
func location(q):return Vector3(q.x,sample(q)+.024,q.y)
func free_at(q,h,_people=true):
	var y=nav.sample(q,h)
	return y>-.5 and absf(h-y)<.27
func walk(old,delta,_assist=false):
	if old.distance_squared_to(nav.flat(nav.p))>.01:nav.reset(Vector3(old.x,nav.sample(old,nav.p.y),old.y))
	return travel(delta,.01667)
func travel(delta,dt):
	var old=nav.p
	if nav.moving:nav.advance(dt)
	elif not nav.way.is_empty():nav.follow(dt)
	elif delta.length_squared()>.0000001:
		nav.walk(delta)
		if nav.inside<0:
			for a in persons:
				if absf(a.position.y-nav.p.y)>.8:continue
				var d=nav.flat(nav.p-a.position)
				if d.length_squared()<.285 and d.length_squared()<nav.flat(old-a.position).length_squared():
					nav.p=old
					nav.walk(delta.slide(d.normalized()))
					break
			for c in cases:
				if absf(c.y-nav.p.y)<.65 and absf(c.x-nav.p.x)<.77 and absf(c.z-nav.p.z)<.595:
					nav.p=old
					break
	last_kind="wood" if nav.inside>=0 or (nav.p.z>26. and nav.p.z<39.) else "setts"
	_sync()
	return nav.flat(nav.p)
func prompt():
	var id=""
	var label=""
	var spot=nav.p
	if nav.moving or nav.stairs_near():
		id="snow_stair"
		label="折返" if nav.moving else ("上楼" if nav.floor_index==0 else "下楼")
	elif nav.nearest(2.86)>=0:
		var i=nav.nearest(2.86)
		id="snow_door"
		label="进入 · "+str(nav.lots[i].title) if nav.inside<0 else "出门"
		spot=nav.gate(i)
	elif nav.inside==0 and nav.flat(nav.p-nav.lots[0].org).distance_to(Vector2(-6.1,8.72))<3.9:
		id="snow_bell"
		label="拉动钟绳"
	elif nav.inside==1 and nav.floor_index==0:
		id="snow_bed"
		label="投宿"
	if id=="":return {}
	return {"id":id,"caption":label,"kind":"door","p":spot,"h":1.73,"radius":2.9}
func use(id,app):
	if id=="snow_stair":nav.begin_stairs()
	elif id=="snow_door":nav.cross_gate()
	else:return false
	app.velocity=Vector2.ZERO
	app.input_lock=.16
	return true
# Put the batched street mesh first for the common case. When a room is
# open, the same test uses its visible storey, door hinges and furnishings.
func cutaway_groups():
	var groups=[]
	for i in nav.lots.size():
		var home=$Houses.get_node(nav.lots[i].id)
		var pieces=home.find_children("*","MeshInstance3D",true,false)
		pieces.erase(art.simplified[i])
		pieces.push_front(art.simplified[i])
		groups.append(pieces)
	# Test tall silhouettes too, including the arch above the lower path.
	# Small details stay in focus or blur naturally with the street.
	for node in [$Land,$Village,$Trees]:
		for mesh in node.find_children("*","MeshInstance3D",true,false):
			if mesh.name=="FogpineBeyond":
				# The continuation south of the map is behind the play camera.
				# At low pitch it can enclose the eye on arrival from the pass.
				mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				continue
			if (node==$Trees and not mesh.name.begins_with("Massif_")) or mesh.name in [
				"ClockBridge","CaravanBridge","LittleSun","WinterErrands","PaperBlossoms",
				"LanternPost","HeatMain","Parapets","MillNorth","MillSouth","BellFlight",
				"EastAscent","GlassFlight","OrchardRise"]:
				groups.append([mesh])
	for pieces in groups:art.bind_group(pieces)
	return groups

func set_cutaway_group(first,enabled):
	art.set_group(first,enabled)

func follow(dt,weather):
	nav.update(dt)
	art.sync_glass(weather)
	for o in weather.ember:o.visible=nav.inside<0
	for o in lights:o.visible=nav.inside<0
	for a in persons:a.visible=nav.inside<0
	weather.sky.background_color=Color("171627") if nav.inside>=0 else Color("c8d8ef").lerp(Color("193247"),weather.night)
	weather.sun.light_energy=lerpf(.46 if nav.inside>=0 else .77,.371,weather.night)
func _piece(parent,pos,sz,tag):
	var m=MeshInstance3D.new()
	m.mesh=BoxMesh.new()
	m.mesh.size=sz
	m.position=pos
	m.material_override=art.paint(tag)
	parent.add_child(m)
	return m
func _decorate():
	var treasure=Node3D.new()
	treasure.name="Treasures"
	add_child(treasure)
	for e in Journey.surveys.snow.events:
		if e[1]!="chest":continue
		var c=Vector3(e[2],e[3],e[4])
		cases.append(c)
		_piece(treasure,c+Vector3.UP*.26,Vector3(.95,.51,.62),"Oak")
		var lid=Node3D.new()
		lid.position=c+Vector3(0,.5,-.306)
		lid.set_meta("action","lid")
		lid.set_meta("params",{"tag":e[0]})
		treasure.add_child(lid)
		_piece(lid,Vector3(0,.112,.31),Vector3(.99,.22,.65),"Banner")
		for x in [-.366,.366]:
			_piece(treasure,c+Vector3(x,.25,0),Vector3(.078,.51,.645),"Bronze")
			_piece(lid,Vector3(x,.116,.31),Vector3(.08,.24,.666),"Golden")
		_piece(lid,Vector3(0,.012,.657),Vector3(.168,.17,.045),"Golden")
	lights.append(treasure)



