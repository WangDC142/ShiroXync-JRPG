extends Node3D
## One light rig for exploration and the user's battle stage. Only the river
## draws a small reflected view. The reflection excludes water and all overlays.
const LENS=preload("res://world/shaders/lens.gdshader")
const GLINT=preload("res://world/shaders/glints.gdshader")
const AIR=preload("res://world/shaders/air.gdshader")
var sun:DirectionalLight3D
var cam:Camera3D
var sky:Environment
var glass:MeshInstance3D
var lens:ShaderMaterial
var view:SubViewport
var reflected:Camera3D
var river
var environment={}
var night=0.
var night_goal=0.
var reduced=false
var combat=false
var moving_parts=[]
var ember=[]
var chests={}
var small_bell:MeshInstance3D
var braid:MeshInstance3D
var tower_bell:MeshInstance3D
var toll_age=22.
var wind_chimes:ShaderMaterial
var clock=0.
var _mirror_age=99.
var _mirror_at=Vector3.INF
var _mirror_dir=Vector3.ZERO
var _previous=-1.
var _wave_phase=0.
var rng=RandomNumberGenerator.new()
var gleams={}
var water_level=-1.79
var focus_ratio=1.
var _disabled=false
var province=0
var lane_view:SubViewport
var lane_cam:Camera3D
var roofline=PackedByteArray()
var lane_hold=0.
const LANE_LAYER=1<<18
const LANE_RADIUS=2.59

var magnification=1.

func set_magnification(value:float):
	magnification=value
	RenderingServer.global_shader_parameter_set("travel_magnification",value)

func screen_point(point:Vector3)->Vector2:
	var middle=cam.get_viewport().get_visible_rect().size*.5
	return middle+(cam.unproject_position(point)-middle)*magnification

func install(scene:Node3D,lens_camera:Camera3D,plan:Dictionary,dusk:bool,in_fight=false,lite=false):
	environment=plan
	cam=lens_camera
	combat=in_fight
	set_magnification(1.)
	reduced=lite
	water_level=plan.get("water",-1.79)
	province=int(plan.get("climate",0))
	RenderingServer.global_shader_parameter_set("province",province)
	RenderingServer.global_shader_parameter_set("vessel",Vector4.ZERO)
	RenderingServer.global_shader_parameter_set("trip_focus",26.)
	night=1. if dusk else .0
	night_goal=night
	rng.seed=6371992
	RenderingServer.global_shader_parameter_set("surface_level",water_level)
	RenderingServer.global_shader_parameter_set("cutaway",0. if combat else 1.)
	RenderingServer.global_shader_parameter_set("environment_light",1.)
	var bg=WorldEnvironment.new()
	sky=Environment.new()
	bg.environment=sky
	sky.background_mode=Environment.BG_COLOR
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_DISABLED
	sky.reflected_light_source=Environment.REFLECTION_SOURCE_DISABLED
	add_child(bg)
	sun=DirectionalLight3D.new()
	add_child(sun)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=56.4
	sun.directional_shadow_blend_splits=true
	sun.directional_shadow_split_1=.27
	sun.directional_shadow_split_2=.57
	sun.directional_shadow_split_3=.80
	sun.directional_shadow_fade_start=.88
	sun.shadow_bias=.031
	sun.shadow_normal_bias=.74
	sun.shadow_blur=1.37
	sun.look_at_from_position(Vector3.ZERO,Vector3(.81,-1.,-.48).normalized(),Vector3.UP)
	_lighting()
	for assembly in scene.get_children():
		for m in assembly.get_children():
			if not m.has_meta("action"):continue
			var key=m.get_meta("action")
			var cfg=m.get_meta("params")
			match key:
				"windbell":
					wind_chimes=m.multimesh.mesh.surface_get_material(0).duplicate()
					m.material_override=wind_chimes
				"sail","gulls","boat","wheel","windshaft","bellswing","shuttle","dewdrop","dewecho","skip":moving_parts.append([m,key,cfg,m.position])
				"grainbucket":moving_parts.append([m,key,cfg,Vector3(cfg.anchor[0],cfg.anchor[1],cfg.anchor[2])])
				"lid":chests[cfg.tag]=m
				"smallbell":
					small_bell=m
					m.visible=Journey.story<3
				"braid":braid=m
				"towerbell":tower_bell=m
				"water":
					var original=m.mesh.surface_get_material(0)
					# Headwaters are higher than the reflecting gorge. They use their own flow.
					if original.get_shader_parameter("flow")!=0:continue
					if not river:river=original.duplicate()
					m.material_override=river
	# Geometry already carries the falloff of all stationary lights.
	for p in plan.get("lights",[]):
		if p[4]<1.0:continue
		var pos=Vector3(p[0],p[1],p[2])
		_halo(pos,p[3]*.768,p[4]*.29,Color(p[5]))
		_halo(pos,p[3]*.173,p[4]*.47,Color("ffdc8c"))
	_build_air()
	_build_lens()
	cam.cull_mask=cam.cull_mask & ~LANE_LAYER
	if not combat and DisplayServer.get_name()!="headless":_enable_lane()
	if river:
		if not reduced and DisplayServer.get_name()!="headless":_enable_mirror()
		else:river.set_shader_parameter("mirror_on",false)
	cam.make_current()

func _build_lens():
	glass=MeshInstance3D.new()
	glass.mesh=QuadMesh.new()
	glass.mesh.size=Vector2(2.,2.)
	glass.layers=4
	glass.extra_cull_margin=16384.
	glass.ignore_occlusion_culling=true
	glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lens=ShaderMaterial.new()
	lens.shader=LENS
	lens.render_priority=-124
	lens.set_shader_parameter("border",.185 if not combat else .224)
	lens.set_shader_parameter("focus_strength",1.0)
	glass.material_override=lens
	add_child(glass)

func _enable_lane():
	if environment.has("roofline"):roofline=Marshalls.base64_to_raw(environment.roofline)
	# Render only the small frustum under a nearby tree or eave, at the native pixel pitch.
	# Reusing the world keeps moving parts, characters, shadows, tide and weather in sync.
	lane_view=SubViewport.new()
	lane_view.name="BehindTheEaves"
	lane_view.world_3d=get_viewport().world_3d
	lane_view.gui_disable_input=true
	lane_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	lane_view.size=Vector2i(320,320)
	add_child(lane_view)
	lane_cam=Camera3D.new()
	lane_cam.cull_mask=LANE_LAYER|3
	lane_cam.current=true
	lane_view.add_child(lane_cam)
	lens.set_shader_parameter("lane",lane_view.get_texture())

func _overhung(anchor:Vector3):
	if roofline.size()!=12000:return true
	var ray=cam.global_position-anchor
	if ray.z<1.:return true
	var steps=mini(41,ceili(ray.z))
	var dx=ray.x/ray.z
	var dy=ray.y/ray.z
	for i in steps:
		var iz=floori(anchor.z+i+.21)+40
		var ix=floori(anchor.x+dx*(i+.36))+60
		if iz<0 or iz>=100 or ix<2 or ix>=118:return true
		var at=120*iz+ix
		var low=ceili((anchor.y-.833+dy*maxf(0.,i-.71)+4.)*8.)
		if roofline[at]>=low or roofline[at-1]>=low or roofline[at+1]>=low or roofline[at-2]>=low or roofline[at+2]>=low:return true
	return false

func _track_lane(anchor,dt):
	if not lane_cam:return
	if _overhung(anchor):lane_hold=.167
	elif lane_hold>0.:lane_hold-=dt
	else:
		lens.set_shader_parameter("lane_depth",-1.)
		return
	var px=cam.get_viewport().get_visible_rect().size
	var center=screen_point(anchor)/px
	var dist=-cam.to_local(anchor).z
	if dist<2. or center.x<-.33 or center.y<-.33 or center.x>1.33 or center.y>1.33:
		lens.set_shader_parameter("lane_depth",-1.)
		return
	var slope=tan(deg_to_rad(cam.fov)*.5)/magnification
	var radius=LANE_RADIUS
	if Journey.area=="chimes" and not combat:
		radius+=9.8*(1.-smoothstep(4.8,11.,absf(anchor.x-.26)))*(1.-smoothstep(-27.,-22.,anchor.z))
	var span=radius/(dist*slope)
	var span_xy=Vector2(span*px.y/px.x,span)
	var pixels=clampi(ceili(px.y*minf(1.4,.44*radius/LANE_RADIUS)/32.)*32,224,1152)
	if lane_view.size.x!=pixels:lane_view.size=Vector2i(pixels,pixels)
	lane_cam.global_transform=cam.global_transform
	var off=(center-Vector2(.5,.5))*Vector2(px.x/px.y,-1.)*(2.*cam.near*slope)
	lane_cam.set_frustum(2.*cam.near*slope*span,off,cam.near,cam.far)
	lens.set_shader_parameter("lane_window",Vector4(center.x,center.y,span_xy.x,span_xy.y))
	lens.set_shader_parameter("lane_depth",dist)
	lane_view.render_target_update_mode=SubViewport.UPDATE_ONCE

func _enable_mirror():
	if not view:
		view=SubViewport.new()
		view.name="WaterReflection"
		view.size=Vector2i(896,504)
		view.own_world_3d=false
		view.world_3d=get_viewport().world_3d
		view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		view.disable_3d=false
		view.use_hdr_2d=false
		view.audio_listener_enable_3d=false
		view.gui_disable_input=true
		add_child(view)
		reflected=Camera3D.new()
		reflected.cull_mask=1
		reflected.near=.16
		reflected.far=360. if province==2 else 67.
		reflected.current=true
		view.add_child(reflected)
		river.set_shader_parameter("reflection",view.get_texture())
	river.set_shader_parameter("mirror_on",true)
	_mirror_age=99.

func set_quality(lite):
	reduced=lite
	if river and DisplayServer.get_name()!="headless":
		if lite:river.set_shader_parameter("mirror_on",false)
		else:_enable_mirror()
	if sun:
		sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if lite else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS

func _halo(pos,radius,energy,col):
	var v=MeshInstance3D.new()
	v.mesh=QuadMesh.new()
	v.mesh.size=Vector2.ONE
	v.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	v.extra_cull_margin=1.25
	v.layers=8
	var key=str([radius,energy,col])
	if not gleams.has(key):
		var mat=ShaderMaterial.new()
		mat.shader=GLINT
		mat.render_priority=-51
		mat.set_shader_parameter("strength",energy)
		mat.set_shader_parameter("radius",radius)
		mat.set_shader_parameter("hue",col)
		gleams[key]=mat
	v.material_override=gleams[key]
	v.position=pos
	add_child(v)

func _lighting():
	RenderingServer.global_shader_parameter_set("night_mix",night)
	sun.light_color=Color("ffe4b9").lerp(Color("9ab9ec"),night)
	var town=environment.get("key","")=="town" and not combat
	sun.light_energy=lerpf(.945 if town else .757,.346,night)
	if town:
		sun.light_color=Color("ffedce").lerp(Color("9ab9ec"),night)
	RenderingServer.global_shader_parameter_set("environment_light",lerpf(1.105,1.,night) if town else 1.)
	sky.background_color=Color("b4c9cd").lerp(Color("1d374d"),night)
	if province>0:
		var day={1:"ffe5bc",2:"ffebcb",3:"bfdcda",4:"d6e4f3",5:"dae8ff",6:"c2d5df",7:"aecbdf",8:"ffda92",9:"d1f5c0",10:"a5dccc"}.get(province,"ffe5bc")
		var strength={1:.758,2:.795,3:.413,4:.79,5:.836,6:.512,7:.386,8:.895,9:.69,10:.481}.get(province,.76)
		sun.light_color=Color(day).lerp(Color("8aa9da"),night)
		sun.light_energy=lerpf(strength,.302 if province in [3,7,10] else .371,night)
		var mist={3:"abbfc0",4:"cadcee",5:"c8d8ef",6:"92aebc",7:"718c9e",8:"e7c99c",9:"88baa6",10:"68988a"}.get(province,"b4c9cd")
		sky.background_color=Color(mist).lerp(Color("193247"),night)
	if province==2:sky.background_color=Color("84cfff").lerp(Color("112748"),night)
	_previous=night

func _build_air():
	var leaves=[]
	var pollen=[]
	var smoke=[]
	var splash=[]
	for at in environment.get("leaf",[]):
		for j in 8:
			leaves.append(Vector3(at[0]+rng.randf_range(-at[3],at[3]),at[1]*.33+.3,at[2]+rng.randf_range(-at[3],at[3])))
	for i in (0 if province in [3,4,5,6,7,9,10] else (118 if combat else 415)):
		pollen.append(Vector3(rng.randf_range(-33.,33.),rng.randf_range(-.07,3.0),rng.randf_range(-22.,21.)))
	for p in environment.get("smoke",[]):
		for i in 7:smoke.append(Vector3(p[0]+rng.randf_range(-.21,.21),p[1],p[2]))
	for p in environment.get("mirrors",[]):
		for i in range(roundi(p[3]*28.)):splash.append(Vector3(p[0]+rng.randf_range(-p[3]*.5,p[3]*.5),p[1]+.022,p[2]))
	_particle_batch(leaves,0)
	_particle_batch(pollen,1)
	_particle_batch(smoke,2)
	_particle_batch(splash,3)
	var counts={3:[6,83],4:[4,1250],5:[4,4520],6:[5,4320],7:[5,10320],9:[7,549],10:[7,446]}
	if counts.has(province):
		var batch=counts[province]
		var storm=[]
		for i in int(batch[1]):
			var h=rng.randf_range(-.39,2.85) if int(batch[0]) in [6,7] else .0
			if province==9:h+=2.41
			if province==4:h=rng.randf_range(1.,5.)
			var x=rng.randf_range(-24.,24.)
			var z=rng.randf_range(-23.,23.)
			if province==3:h+=1.28 if z<-4. else .0
			storm.append(Vector3(x,h,z))
		_particle_batch(storm,batch[0])

func _particle_batch(pts,kind):
	if pts.is_empty():return
	var mm=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.use_custom_data=true
	mm.mesh=QuadMesh.new()
	mm.mesh.size=Vector2.ONE
	mm.instance_count=pts.size()
	for j in pts.size():
		mm.set_instance_transform(j,Transform3D(Basis.IDENTITY,pts[j]))
		mm.set_instance_custom_data(j,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	var obj=MultiMeshInstance3D.new()
	obj.multimesh=mm
	obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	obj.extra_cull_margin=95. if kind>=4 else 4.5
	obj.layers=8
	var m=ShaderMaterial.new()
	m.shader=AIR
	m.render_priority=-65
	m.set_shader_parameter("kind",kind)
	m.set_shader_parameter("noise_map",load("res://world/materials/ripples.png"))
	obj.material_override=m
	add_child(obj)
	ember.append(obj)

func step(dt:float,anchor:Vector3,focal:float,brightness=1.,flash=0.):
	clock+=dt
	night=move_toward(night,night_goal,dt*.684)
	if not is_equal_approx(night,_previous):_lighting()
	RenderingServer.global_shader_parameter_set("player_world",anchor)
	RenderingServer.global_shader_parameter_set("trip_focus",focal)
	if province==2:sun.directional_shadow_max_distance=maxf(56.4,focal*1.61)
	_track_lane(anchor,dt)
	lens.set_shader_parameter("focus",focal)
	lens.set_shader_parameter("focus_strength",focus_ratio*(.83 if reduced else 1.))
	lens.set_shader_parameter("tone",brightness)
	lens.set_shader_parameter("flash",flash)
	var swing=.041*sin(clock*1.87)+.012*sin(clock*3.49)
	if small_bell:small_bell.rotation.z=swing
	if braid:braid.rotation.z=swing
	toll_age+=dt
	if wind_chimes:wind_chimes.set_shader_parameter("toll_age",toll_age)
	if tower_bell:
		tower_bell.rotation.z=.346*sin(toll_age*5.63)*exp(-.72*toll_age)
	for item in moving_parts:
		var node=item[0]
		match item[1]:
			"wheel":
				if item[2].has("axis"):
					var axis=item[2].axis
					node.basis=Basis(Vector3(axis[0],axis[1],axis[2]).normalized(),clock*item[2].speed)
				else:node.rotation.z=clock*item[2].speed
			"windshaft":node.rotation.y=clock*item[2].speed
			"skip":
				var spec=item[2]
				var phase=spec.phase+clock*spec.speed
				var frac=.5+(.5-spec.near)*cos(phase)
				var cords=spec.wire
				var at=frac*(cords.size()-1)
				var k=clampi(floori(at),0,cords.size()-2)
				var p=cords[k]
				var q=cords[k+1]
				node.position=Vector3(p[0],p[1],p[2]).lerp(Vector3(q[0],q[1],q[2]),at-k)
				node.rotation.z=-.026*cos(phase)-.0044*sin(3.96*phase)
			"grainbucket":
				# Belt speed equals drive radius times angular velocity. Invert
				# the cup on the return run and tip it over the upper drum.
				var spec=item[2]
				var rise=float(spec.hi-spec.lo)
				var r=float(spec.radius)
				var arc=PI*r
				var loop=2.*(rise+arc)
				var dist=fposmod(spec.phase*loop+clock*r*spec.drive,loop)
				var point=Vector2(-r,spec.lo)
				var angle=0.
				if dist<rise:point.y+=dist
				elif dist<rise+arc:
					angle=(dist-rise)/r
					point=Vector2(-r*cos(angle),spec.hi+r*sin(angle))
				elif dist<2.*rise+arc:
					angle=PI
					point=Vector2(r,spec.hi-(dist-rise-arc))
				else:
					var turn=(dist-2.*rise-arc)/r
					angle=PI+turn
					point=Vector2(r*cos(turn),spec.lo-r*sin(turn))
				node.position=item[3]+Vector3(point.x,point.y,0.)
				node.rotation.z=-angle
			"shuttle":
				var phase=sin(clock*2.657)
				node.position=item[3]+Vector3(.713*phase*(1.5-.5*phase*phase),.019*absf(phase),.0)
			"dewdrop":
				var kick=sin(9.117*toll_age)*exp(-1.51*toll_age)
				node.position=item[3]+Vector3(0.,sin(1.772*clock)*.049+.253*kick,0.)
				node.scale=Vector3(1.-.143*kick,1.+.269*kick,1.-.143*kick)
			"dewecho":
				var ripple=clampf((toll_age-item[2].delay)/1.223,0.,1.)
				node.visible=ripple>.0 and ripple<1.
				if node.visible:
					var width=.081+.968*ripple
					node.scale=Vector3(width,1.,width)
					node.position=item[3]+Vector3.UP*(.033*sin(ripple*PI)-.083*smoothstep(.91,1.,ripple))
			"bellswing":
				var east=bool(item[2].side>0)
				var age=maxf(.0,toll_age-(.32 if east else .0))
				node.rotation.z=(-.307 if east else .35)*sin(age*(6.51 if east else 5.972))*exp(-.574*age)
			"sail":
				var theta=clock*item[2].rate+item[2].phase
				node.position=item[3]+Vector3(item[2].reach*sin(theta),sin(clock*1.21+theta)*.054,.96*cos(theta))
				node.rotation.z=.029*sin(clock*.86+theta)
			"gulls":
				var theta=clock*.138+item[2].phase
				node.position=item[3]+Vector3(14.*sin(theta),.763*cos(theta*3.),3.5*cos(theta))
				node.rotation.y=atan2(3.5*sin(theta),14.*cos(theta))
				node.rotation.z=.083*cos(theta)
			"boat":
				node.position=item[3]+Vector3(0.,sin(clock*1.27)*.039,0.)
				node.rotation.z=.022*sin(clock*.83)
	_mirror_age+=dt
	if view and not reduced and not _disabled:
		# Screen-space reflections must follow each moving frame, including rotation.
		var screen=cam.get_viewport().get_visible_rect().size
		var size=Vector2i(roundi(504.*screen.x/maxf(1.,screen.y)),504)
		var motion=cam.global_position.distance_squared_to(_mirror_at)>.00000025 or cam.global_basis.z.distance_squared_to(_mirror_dir)>.000000001
		var mirror_fov=rad_to_deg(2.*atan(tan(deg_to_rad(cam.fov)*.5)/magnification))
		if motion or _mirror_age>.12 or view.size!=size or not is_equal_approx(reflected.fov,mirror_fov):
			if view.size!=size:view.size=size
			_mirror_dir=cam.global_basis.z
			_mirror_age=0.
			_mirror_at=cam.global_position
			var cp=_mirror_at
			cp.y=water_level*2.-cp.y
			var dir=-cam.global_basis.z
			dir.y=-dir.y
			reflected.fov=mirror_fov
			reflected.look_at_from_position(cp,cp+dir,Vector3.UP)
			view.render_target_update_mode=SubViewport.UPDATE_ONCE

func open_chest(id,instant=true):
	if not chests.has(id):return
	var part=chests[id]
	if instant:part.rotation.x=-1.78
	else:create_tween().tween_property(part,"rotation:x",-1.78,.391).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _exit_tree():
	if lane_view and lens:lens.set_shader_parameter("lane",null)
	if river:
		river.set_shader_parameter("mirror_on",false)
		river.set_shader_parameter("reflection",null)
