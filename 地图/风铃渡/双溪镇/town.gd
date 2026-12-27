extends Node3D
## A quick-travel visit. Keep the original Journey location until a real destination is chosen.
const Walk = preload("res://地图/风铃渡/双溪镇/walk.gd")
const Style = preload("res://地图/风铃渡/双溪镇/model_style.gd")
const Walker = preload("res://程序/世界/walker.gd")
const HUD = preload("res://地图/风铃渡/双溪镇/hud.gd")
var nav
var art
var luna
var hud
var focus=Vector3.ZERO
const EYE=Vector3(.489,1.116,-.741)
const LIGHT=preload("res://程序/世界/valley_light.gd")
var pitch=24.5
var walk_zoom=1.
var optical_zoom=1.
var lead=Vector2.ZERO
var motion=Vector2.ZERO
var weather
var cover_bounds:Array[AABB]=[]
var lamp_positions:Array[Vector3]=[]
var local_lights:Array[OmniLight3D]=[]
var last_light_cell=Vector2i(999,999)
var menu
var state="walk"
var selection=0
var pad=false
var clock=0.
var returning=false
var camera_plan=[]
var min_pitch=12.
func walk_pitch():
	return lerpf(min_pitch,float(camera_plan[1]),Journey.pitch_step/20.)
var overview=false
var zoom=1.
var yaw=.0
var shown=-1
var shown_floor=-1
var gate_walk=[]
var test_mode=false
var has_scenery=true
var layer_view=0
var was_focus=Vector3.INF
var hovered=-1
var map_pan=Vector2.ZERO
# House IDs are permanent. The fountain now uses the vacated register number.
var directory=[]

# Same indoor actor pass as the shared walker shader. Keep it local to the stair crossing.
const STAIR_MASK = 262147
var normal_mask: int
@onready var lens=$Lens

func _ready():
	get_tree().auto_accept_quit=true
	set_meta("warp_zone",Journey.VISIT_ID)
	camera_plan=Journey.surveys.town.camera
	min_pitch=Journey.surveys.town.get("min_pitch",12.)
	pitch=walk_pitch()
	walk_zoom=clampf(Journey.arrival_zoom,.77,1.29)
	Journey.arrival_zoom=1.
	nav=Walk.new(self)
	for i in nav.lots.size():
		var entry=nav.lots[i]
		directory.append({"number":int(entry.id.trim_prefix("P")),"building":i,"title":entry.title,"upstairs":not entry.stair.is_empty()})
	var square=nav.plan.plaza
	directory.append({"number":int(square.number),"building":-1,"title":square.name,"upstairs":false})
	directory.sort_custom(func(a,b):return a.number<b.number)
	preload("res://地图/风铃渡/双溪镇/dressing.gd").install(self)
	art=Style.new()
	art.install(self)
	_setup_lens()
	normal_mask=lens.cull_mask
	for i in nav.lots.size():
		var lot=nav.lots[i]
		var house=$Houses.get_node(lot.id)
		house.get_node("Room0").visible=false
		house.get_node("Room1").visible=false
		for part in house.get_node("House/Accessories").get_children():
			if part.get_meta("kit") in ["Stair","StairRail","OfficeDesk","LessonDesk","Lectern","MagicBench","InteriorDoor"]:part.visible=false
	luna=Walker.new()
	luna.build("player","luna","露娜",1.755,0)
	add_child(luna)
	luna.pose(Vector2.ZERO,0.,0.)
	var canvas=CanvasLayer.new()
	add_child(canvas)
	hud=HUD.new()
	hud.world=self
	canvas.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu=preload("res://地图/风铃渡/双溪镇/visit_menu.gd").new()
	menu.app=self
	menu.visible=false
	canvas.add_child(menu)
	start()
	print("TWIN BROOKS | ",nav.lots.size()," lots, ",nav.door_nodes.size()," doors; Terrain3D regions ",$Terrain3D.data.get_region_count())

func _setup_lens():
	# A native FOV is necessary for Terrain3D, as in the project's road and cave.
	# This is the same effective projection as the town's scaled vertex pass.
	lens.near=.105
	lens.far=129.
	$Sky.environment=null
	$Sun.visible=false
	weather=LIGHT.new()
	weather.name="ValleyLight"
	add_child(weather)
	var plan={"key":"town","water":0.,"climate":0,"leaf":[],"smoke":[],"lights":[]}
	for r in preload("res://地图/风铃渡/双溪镇/街区/植被.tres").get_meta("cards"):
		if r[0] in ["maple","ginkgo"] and absf(r[1])<49.5 and r[3]>-37.5:
			plan.leaf.append([r[1],(r[2]+r[4]*.7)*3.,r[3],1.65])
	for lamp in $Street/Furnishings.get_children():
		if lamp.name.begins_with("河灯"):
			var pt=lamp.position
			plan.lights.append([pt.x,pt.y+2.61,pt.z,.96,1.3,"ffbd6b"])
			lamp_positions.append(pt+Vector3.UP*2.53)
	# Cull the same sub-frustum as the road. Only candidate boxes are tested
	# here, the main lens uses per-pixel depth to apply its soft cutout.
	for lot in nav.lots:
		for r in lot.slabs:
			var corner=lot.origin3+Vector3(r[0],-.28,r[1])
			cover_bounds.append(AABB(corner,Vector3(r[2]-r[0],lot.height+.4,r[3]-r[1])).grow(1.1))
	for item in $Street/Furnishings.get_children():
		if item.name.begins_with("渡船"):continue
		var size=item.get_meta("footprint",Vector2.ZERO)
		var height=3.4 if item.name.begins_with("河灯") else (4.9 if item.get_meta("landmark",false) else (2.55 if item.name.begins_with("条篷果摊") else 1.2))
		cover_bounds.append(AABB(item.position-Vector3(size.x*.5,0.,size.y*.5),Vector3(size.x,height,size.y)).grow(.54))
	for item in $Crossings.find_children("*","MeshInstance3D",true,false):
		if str(item.name) in ["B1_Orchard","B2_Scholars","B4_Lake"]:
			cover_bounds.append((item.global_transform*item.get_aabb()).grow(.53))
	plan.cutaway_radius=5.45
	weather.install(self,lens,plan,Journey.dusk,false,Journey.lite)
	if DisplayServer.get_name()!="headless":
		for i in 8:
			var light=OmniLight3D.new()
			light.name="RiverLight"+str(i)
			light.visible=false
			light.light_color=Color("ffb65f")
			light.omni_range=5.35
			light.omni_attenuation=1.52
			light.light_specular=.05
			add_child(light)
			local_lights.append(light)
	weather.river=$Brook.mesh.material.duplicate()
	$Brook.material_override=weather.river
	$Brook.layers=2
	weather.set_quality(Journey.lite)
	weather.focus_ratio=Journey.lens
	weather.set_magnification(1.)
	weather.sky.fog_enabled=true
	weather.sky.fog_mode=Environment.FOG_MODE_DEPTH
	weather.sky.fog_depth_begin=32.
	weather.sky.fog_depth_end=73.
	weather.sky.fog_density=.92
	weather.sky.fog_light_energy=.72
	weather.sky.fog_light_color=Color("a3b6c0")
	weather.sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	weather.sky.ambient_light_color=Color("abbad3")
	weather.sky.ambient_light_energy=.54

func terrain_occludes(anchor:Vector3,eye:Vector3)->bool:
	if overview or nav.moving_stairs:return false
	var start=anchor.lerp(eye,.014)
	for box in cover_bounds:
		if box.end.z<start.z or box.position.x>maxf(start.x,eye.x) or box.end.x<minf(start.x,eye.x):continue
		if box.intersects_segment(start,eye)!=null:return true
	return false

func follow_lights():
	# Terrain3D is a small set of large meshes. Respect the Compatibility
	# renderer's eight local lights per mesh, with distance fade at the rim.
	if local_lights.is_empty():return
	var on=weather.night>.03 and not overview
	if not on:
		for light in local_lights:light.visible=false
		return
	var cell=Vector2i(Vector2(nav.p.x,nav.p.z).floor())
	if last_light_cell!=cell:
		last_light_cell=cell
		var center=Vector3(cell.x+.5,nav.p.y,cell.y-1.5)
		lamp_positions.sort_custom(func(a,b):return a.distance_squared_to(center)<b.distance_squared_to(center))
		for i in local_lights.size():local_lights[i].position=lamp_positions[i]
	for light in local_lights:
		var amount=1.-smoothstep(8.,16.,light.position.distance_to(nav.p))
		light.visible=amount>.005
		light.light_energy=2.35*amount*smoothstep(.12,.9,weather.night)

func set_layers(mode):
	# The plan and relief views only affect presentation. Return to the same pawn and floor.
	layer_view=mode
	$Houses.visible=mode!=2
	$Street.visible=mode!=2
	$Foliage.visible=mode==0 and has_scenery
	for lot in nav.lots:
		var home=$Houses.get_node(lot.id)
		var block=home.get_node("House")
		var plan=mode==1
		block.get_node("Outer").visible=not plan
		home.get_node("Front").visible=not plan
		home.get_node("Room0").visible=plan
		var inside=block.get_node("Inner/Inner")
		if inside.has_node("Floor_01"):inside.get_node("Floor_01").visible=not plan
		for wall in inside.get_node("Floor_00").get_children():
			var label=str(wall.name)
			if "Front" in label or "Canal" in label or "Bend" in label or "Court_" in label or "GardenWing" in label:
				wall.visible=not plan
		for piece in block.get_node("Accessories").get_children():
			var kit=piece.get_meta("kit")
			var furniture=kit in ["Stair","StairRail","OfficeDesk","LessonDesk","Lectern","MagicBench","InteriorDoor"]
			piece.visible=furniture if plan else not furniture

func start():
	overview=false
	zoom=1.
	yaw=.0
	map_pan=Vector2.ZERO
	nav.reset(Vector3(0.,3.03,11.7))
	snap()

func snap():
	if not overview and layer_view!=0:set_layers(0)
	gate_walk.clear()
	focus=nav.p
	lead=Vector2.ZERO
	motion=Vector2.ZERO
	refresh(.0,true)

func locate(k):
	overview=false
	nav.locate(k)
	snap()

func visit(i):
	overview=false
	nav.reset(nav.gate(i,0,1.52))
	luna.face=3
	luna.pose(Vector2.ZERO,0.,0.)
	snap()

func visit_marker(slot):
	var building=directory[slot].building
	if building>=0:visit(building)
	else:
		locate(int(nav.plan.plaza.stop))
		luna.face=3
		luna.pose(Vector2.ZERO,0.,0.)

func switch_map():
	overview=not overview
	if overview:
		zoom=1.
		yaw=.0
		map_pan=Vector2.ZERO
	hovered=-1
	snap()

func interact():
	if nav.moving_stairs or nav.stair_near():
		nav.begin_stair()
		return
	if not gate_walk.is_empty():return
	var found=nav.nearest_gate(2.25)
	if found.is_empty():return
	var i=found[0]
	var door=found[1]
	var a=nav.gate(i,door,0.)
	var side=1. if nav.inside<0 else -1.
	var z=nav.p.z-a.z
	var free_width=nav.clear_half_width(nav.lots[i])
	if absf(nav.p.x-a.x)>free_width-.005:
		var inset=side*maxf(.78,absf(z))
		if side<0. and nav.lots[i].has("aperture"):inset=minf(-2.16,inset)
		gate_walk.append(Vector2(nav.p.x,a.z+inset))
		gate_walk.append(Vector2(a.x,a.z+inset))
	gate_walk.append(Vector2(a.x,a.z-side*(1.19 if nav.inside<0 else 1.46)))

func step_gate(dt):
	if gate_walk.is_empty():return
	var before=Vector2(nav.p.x,nav.p.z)
	var target=gate_walk[0]
	var move=before.direction_to(target)*minf(3.12*dt,before.distance_to(target))
	nav.walk(move)
	var pos=Vector2(nav.p.x,nav.p.z)
	if pos.distance_to(target)<.038:gate_walk.pop_front()
	elif before.distance_to(pos)<.0001:gate_walk.clear()

func _process(dt):
	if test_mode:return
	clock+=dt
	if state!="walk":
		menu.queue_redraw()
		return
	dt=minf(dt,.085)
	var dir=Vector2(float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))).normalized()
	var run=Input.is_key_pressed(KEY_SHIFT)
	var old=nav.p
	if overview:
		yaw+=dt*(float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q)))
		map_pan=(map_pan+dir*dt*22.).clamp(Vector2(-40,-24),Vector2(40,24))
		hovered=hud.hit(hud.get_local_mouse_position())
	elif nav.moving_stairs:
		nav.advance_stair(dt)
	elif not gate_walk.is_empty():
		step_gate(dt)
	elif not dir.is_zero_approx():
		var rate=4.48 if nav.inside<0 else 2.86
		nav.walk(dir*rate*(1.68 if run else 1.)*dt)
	var move=nav.p-old
	motion=Vector2(move.x,move.z)/maxf(dt,.001)
	luna.pose(Vector2(move.x,move.z).normalized(),move.length(),dt,run)
	refresh(dt)

func refresh(dt,immediate=false):
	nav.update_doors()
	var indoor=nav.inside>=0 and not overview
	var idx=nav.inside if indoor else -1
	if shown!=idx or shown_floor!=nav.floor_index or nav.changed:
		if shown>=0 and shown!=idx:
			var old=nav.lots[shown]
			art.section(old,$Houses.get_node(old.id),shown_floor,false)
		shown=idx
		shown_floor=nav.floor_index
		if shown>=0:
			var lot=nav.lots[shown]
			art.section(lot,$Houses.get_node(lot.id),shown_floor,true)
		nav.changed=false
		was_focus=Vector3.INF
	luna.visible=not overview
	luna.position=nav.p+Vector3.UP*.019
	var p=nav.p
	lens.cull_mask=STAIR_MASK if indoor and nav.moving_stairs else normal_mask
	weather.glass.visible=not overview
	weather.sky.fog_enabled=not overview
	weather.river.set_shader_parameter("mirror_on",not overview and not Journey.lite and weather.view!=null)
	weather.sun.directional_shadow_max_distance=248. if overview else 56.4
	if overview:
		lens.projection=Camera3D.PROJECTION_ORTHOGONAL
		lens.size=99.*zoom
		lens.far=369.
		var center=Vector3(10.+map_pan.x,2.5,.4+map_pan.y)
		var elevation=deg_to_rad(74. if layer_view==1 else 60.)
		lens.position=center+Vector3(sin(yaw)*cos(elevation),sin(elevation),cos(yaw)*cos(elevation))*155.
		lens.look_at(center)
	else:
		lens.projection=Camera3D.PROJECTION_PERSPECTIVE
		lens.far=129.
		lead=lead.lerp(Vector2(motion.x*.124,motion.y*.122),1.-exp(-dt*3.58))
		var target=luna.position+EYE+Vector3(lead.x,0.,lead.y)
		if immediate:focus=target
		else:
			focus.x=lerpf(focus.x,target.x,1.-exp(-dt*9.6))
			focus.y=lerpf(focus.y,target.y,1.-exp(-dt*5.94))
			focus.z=lerpf(focus.z,target.z,1.-exp(-dt*9.4))
		var ang=deg_to_rad(pitch)
		var az=deg_to_rad(float(camera_plan[2]))
		var axis=Vector3(sin(az)*cos(ang),sin(ang),cos(az)*cos(ang))
		optical_zoom=walk_zoom if immediate else lerpf(optical_zoom,walk_zoom,1.-exp(-dt*8.99))
		lens.fov=rad_to_deg(2.*atan(tan(deg_to_rad(14.))*optical_zoom))
		lens.look_at_from_position(focus+axis*float(camera_plan[0]),focus,Vector3.UP)
		var center=luna.position+Vector3.UP*.835
		if immediate and weather.lane_cam:
			weather.lane_blend=1. if terrain_occludes(center,lens.position) else 0.
			weather.lane_hold=0.
		weather.step(dt,center,lens.position.distance_to(center))
		weather.sky.ambient_light_energy=lerpf(.54,.21,weather.night)
		weather.sky.ambient_light_color=Color("abbad3").lerp(Color("6284b8"),weather.night)
		weather.sky.fog_light_color=Color("a3b6c0").lerp(Color("20304c"),weather.night)
	follow_lights()
	var at_focus=Vector3(0,-200,0) if overview else p+Vector3.UP*.87
	if was_focus!=at_focus:
		art.focus(at_focus)
		was_focus=at_focus
	hud.queue_redraw()

func district():
	if nav.inside>=0:
		var l=nav.lots[nav.inside]
		var tag=""
		if int(l.building)==7:
			var x=nav.p.x-l.origin3.x
			tag="教室" if x>3.11 else ("办公室" if x< -3.11 else "大厅")
		elif not l.stair.is_empty():tag="二楼" if nav.floor_index==1 else "一楼"
		return str(l.title)+("  ·  "+tag if tag!="" else "")
	var p=nav.p
	if p.x> -17.45 and p.x< -13.9 and p.z>.5 and p.z<19.5:return "西岸水巷"
	if p.x>=-16. and p.x< -7.5 and absf(p.z+12.)<2.18:return "果园桥"
	if p.x< -13.:
		if p.z>23.:return "南岸码头"
		return "北街台地" if p.y>3.8 else "西岸早市"
	if p.x>=17.:
		if p.z< -15.:return "学舍前庭"
		return "湖岸食街" if p.z>16. else "东岸书街"
	if p.x>7.51:return "湖口桥" if p.z>0. else "学舍桥"
	if absf(p.x)<6. and p.z< -10.8:return "钟楼前庭"
	return "河心广场" if p.z> -5.4 else "河心北巷"

func _unhandled_input(e):
	if test_mode or returning:return
	if e is InputEventJoypadButton and e.pressed and e.button_index==JOY_BUTTON_START:
		if state=="walk":menu.open_menu()
		else:menu.back()
		return
	if state!="walk":
		menu.handle(e)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.keycode:
			KEY_TAB,KEY_M:switch_map()
			KEY_ESCAPE:
				if overview:switch_map()
				elif nav.inside>=0:visit(nav.inside)
				else:menu.open_menu()
			KEY_E,KEY_ENTER,KEY_KP_ENTER:
				if not overview:interact()
			KEY_R:start()
			KEY_0:walk_zoom=1.
			KEY_T:weather.night_goal=1.-weather.night_goal
			KEY_P:menu.open_menu()
			KEY_BRACKETLEFT,KEY_BRACKETRIGHT:
				Journey.pitch_step=clampi(Journey.pitch_step+(1 if e.keycode==KEY_BRACKETRIGHT else -1),0,20)
				pitch=walk_pitch()
			KEY_F1,KEY_F2:hud.visible=not hud.visible
			KEY_F11:
				var win=get_window()
				win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			KEY_H:
				if overview:set_layers((layer_view+1)%3)
			KEY_V:
				has_scenery=not has_scenery
				$Foliage.visible=has_scenery and layer_view==0
			_:
				if e.keycode>=KEY_1 and e.keycode<=KEY_8:locate(e.keycode-KEY_1)
	if e is InputEventMouseButton and e.pressed:
		if overview and e.button_index==MOUSE_BUTTON_LEFT and hud.visible:
			# Use the position recorded at button-down, in the same canvas as the pins.
			var target=hud.hit(hud.make_input_local(e).position)
			if target>=0:visit_marker(target)
			return
		var change=int(e.button_index==MOUSE_BUTTON_WHEEL_UP)-int(e.button_index==MOUSE_BUTTON_WHEEL_DOWN)
		if overview:zoom=clampf(zoom-.082*change,.55,1.28)
		elif change!=0:walk_zoom=clampf(walk_zoom-.052*change,.77,1.29)

func depart(zone=""):
	if returning:return
	if zone==Journey.VISIT_ID:
		menu.close_menu()
		start()
		return
	if zone!="" and not Journey.change_area(zone,true):return
	returning=true
	Journey.arrival_zoom=walk_zoom
	get_tree().call_deferred("change_scene_to_file","res://voyage.tscn")

