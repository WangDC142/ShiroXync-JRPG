extends Node3D
## Frostbell · camera, district lifetime, contact shadows and pixel actors.
const PLAN=preload("res://game/temple.gd")
const ACTOR=preload("res://shader/traveller.gdshader")
const SHADOW=preload("res://shader/contact.gdshader")
const VEIL=preload("res://shader/veil.gdshader")
const OPTICS=preload("res://shader/focus.gdshader")
const WEATHER=preload("res://shader/weather.gdshader")
const CitizenAtlas=preload("res://art/parish.png")
const Y=Vector3.UP
const X=Vector3.RIGHT
const Z=Vector3.BACK
const FRONT=Vector3(0.,.4539905,.8910065)
const UP=Vector3(0.,.8910065,-.4539905)
const ANGLE=.47123889804
const F=28.7
var lens_front=FRONT
var lens_up=UP
var inclination=ANGLE
var bias_angle=0.
var yaw=0.
var doors=[]
var door_light
var entry_angle=.0
var door_was_open=false
const C=Color("d4e9ff")
const START=[Vector3(.15,.028,4.55),Vector3(-.158,0.,8.98),Vector3(.0,.032,11.427),Vector3(-23.3,.025,8.48)]
const OPENINGS={"to_trail":[3,START[3],2],"from_trail":[0,Vector3(12.18,.034,5.06),1],"east":[0,Vector3(8.97,.025,5.008),2],"return":[1,Vector3(.031,3.62,-6.713),0],"camp":[3,Vector3(-20.6,.025,6.44),0],"to_lane":[0,Vector3(.0,.035,-7.236),0],"to_hill":[1,Vector3(.0,.03,13.845),3],"enter_church":[2,Vector3(0.,.031,14.9),3],"outside":[1,Vector3(.09,4.086,-10.755),0]}
var camera:Camera3D
var scene:Node3D
var environment
var effects=[]
var streams=[]
var rotors=[]
var cast=[]
var travellers=[]
var locals=[]
var sprites={}
var options=[]
var shelters=[]
var roofs=[]
var floors=[]
var stops=[]
var flames=[]
var room=1
var hero=Vector3.ZERO
var velocity=Vector2.ZERO
var direction=3
var moving=false
var running=false
var position_log=[]
var stride=0.
var clock=0.
var eye_pos=Vector3.ZERO
var eye_goal=Vector3.ZERO
var pan=Vector3.ZERO
var weather
var focus
var hero_mat
var interface
var fresh=true
var focal=F
var zoom=1.
var real_zoom=1.
var reduce=false
var camera_mode=false
var roof=-1
var celebration=0.
var warm=0.
var shelter_blend=.0
var startup=4.6
var closest=[]
var pause=false
var dialog=[]
var page=0
var elapsed=0.
var fade=0.
var jump_id=""
var click_path=[]
var click_after=""
var proof=false
var recording=false
var ambient
var lead=0
var snow=true
var lens_scale=1.
var arrival=0.
func setup_view():
	var args=OS.get_cmdline_user_args()
	proof="--trailqa" in args or "--wild-ui" in args or "--proof" in args or "--verify" in args or "--reel" in args or "--walktest" in args or "--idle" in args or "--bench" in args or "--controls" in args
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE;camera.keep_aspect=Camera3D.KEEP_WIDTH
	camera.near=.224;camera.far=166.;camera.rotation.x=-ANGLE;camera.current=true
	add_child(camera)
	for j in 4:
		for k in 12:sprites["%d_%d"%[j,k]]=load("res://art/field/walk/hero%d_%d.png"%[j,k])
		for k in 18:sprites["%d_run%d"%[j,k]]=load("res://art/field/run/hero%d_%d.png"%[j,k])
	var weather_layer=CanvasLayer.new();weather_layer.layer=2;add_child(weather_layer)
	weather=ColorRect.new();weather.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	weather.mouse_filter=Control.MOUSE_FILTER_IGNORE
	weather.material=ShaderMaterial.new();weather.material.shader=WEATHER
	weather_layer.add_child(weather)
	var hud_layer=CanvasLayer.new();hud_layer.layer=10;add_child(hud_layer)
	interface=preload("res://game/hud.gd").new()
	interface.app=self;hud_layer.add_child(interface)
func clear_district():
	if scene:
		remove_child(scene);scene.queue_free()
	streams.clear();rotors.clear()
	cast.clear();travellers.clear();locals.clear();effects.clear();roofs.clear();doors.clear()
	door_light=null;entry_angle=0.;door_was_open=false
	scene=null;environment=null
func load_district(which,where,face=3):
	clear_district()
	room=which;hero=where;direction=face
	roof=-1;warm=0.;shelter_blend=0.
	scene=Node3D.new();scene.name="District";add_child(scene)
	var path="res://sets/"+PLAN.FILES[room]+".scn"
	if ResourceLoader.exists(path) and "--live" not in OS.get_cmdline_user_args():
		environment=load(path).instantiate()
	else:environment=PLAN.new().build(room)
	scene.add_child(environment)
	floors=environment.get_meta("ground")
	stops=environment.get_meta("walls")
	options=environment.get_meta("prompts")
	shelters=environment.get_meta("shelters")
	flames=environment.get_meta("flames")
	var has_mat=false
	for prop in environment.get_children():
		if prop.has_meta("wheel"):rotors.append(prop)
		if prop.has_meta("current"):streams.append(prop.material_override)
		if prop.has_meta("lift_roof"):roofs.append(prop)
		if prop.has_meta("swing"):doors.append(prop)
		if prop.name=="DoorLight":door_light=prop
		if prop is MeshInstance3D:
			var m=prop.material_override
			if m and m.shader==VEIL:effects.append(m)
			elif m and m.shader==PLAN.STAGE and not has_mat:hero_mat=m;has_mat=true
	focus=MeshInstance3D.new();focus.mesh=QuadMesh.new();focus.mesh.size=Vector2(2.,2.)
	focus.extra_cull_margin=16384.;focus.ignore_occlusion_culling=true
	focus.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	focus.material_override=ShaderMaterial.new();focus.material_override.shader=OPTICS
	focus.material_override.render_priority=-126;scene.add_child(focus)
	focus.material_override.set_shader_parameter("nave",room==2)
	weather.material.set_shader_parameter("inside",room==2)
	for e in environment.get_meta("npcs"):
		var actor=make_card(true)
		actor.id=e[0];actor.pos=e[1];actor.flip=e[5];actor.name=e[3];actor.h=e[4];actor.frame=e[2]
		actor.mat.set_shader_parameter("art",CitizenAtlas)
		actor.mat.set_shader_parameter("source",Vector4((e[2]%4)*.25,floorf(e[2]*.25)*.5,.25,.5))
		actor.mat.set_shader_parameter("guest",true);actor.mat.set_shader_parameter("mirror",actor.flip)
		actor.quad.size=Vector2(e[4]*CitizenAtlas.get_width()*.5/CitizenAtlas.get_height(),e[4])
		locals.append(actor)
	for k in 4:
		var actor=make_card()
		actor.member=(k+lead)%4
		actor.mat.set_shader_parameter("cover",true)
		travellers.append(actor)
	reset_party()
	closest=[];click_path.clear();click_after="";jump_id="";elapsed=0.
	pan=Vector3.ZERO;fresh=true;arrival=3.28
	velocity=Vector2.ZERO;hero_mat.set_shader_parameter("hero",hero)
	redraw(0.)
func make_card(guest=false):
	var ob=MeshInstance3D.new()
	var q=QuadMesh.new();ob.mesh=q
	ob.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m=ShaderMaterial.new();m.shader=ACTOR;ob.material_override=m
	ob.rotation.x=-ANGLE
	scene.add_child(ob)
	var shade=MeshInstance3D.new();shade.mesh=PlaneMesh.new()
	shade.mesh.size=Vector2(.778,.416)
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shade.material_override=ShaderMaterial.new()
	shade.material_override.shader=SHADOW;shade.material_override.render_priority=-75
	scene.add_child(shade)
	var actor={"node":ob,"quad":q,"mat":m,"shadow":shade,"pos":hero,"dir":direction,"walk":false,"run":false,"member":-1,"id":"","flip":false,"name":"","frame":-1,"key":"","h":1.037,"step":0.,"rise":0.,"guest":guest,"opacity":1.,"front":0.}
	cast.append(actor)
	return actor
func ground(at:Vector2):
	for stop in stops:
		if stop.has_point(at):return -999.
	for k in range(floors.size()-1,-1,-1):
		var a=floors[k]
		var rect=a[0]
		if rect.has_point(at):
			var t=(at.x-rect.position.x)/rect.size.x if a.size()>3 else (at.y-rect.position.y)/rect.size.y
			return lerpf(a[1],a[2],clampf(t,0.,1.))
	return -999.
func flat(p):return Vector2(p.x,p.z)
func at_xy(v):return Vector3(v.x,ground(v),v.y)
func reset_party():
	position_log.clear();stride=0.;moving=false;running=false
	var v=[Vector2.UP,Vector2.RIGHT,Vector2.LEFT,Vector2.DOWN][direction]
	var q=flat(hero)
	var best=[]
	for d in [v,Vector2(-.979,.19),Vector2(.979,.19),Vector2.DOWN,Vector2.UP,Vector2.RIGHT,Vector2.LEFT]:
		var path=[hero]
		for n in range(1,91):
			var a=at_xy(q+d*n*.041)
			if a.y<-20. or absf(a.y-path[-1].y)>.13:break
			path.append(a)
		if path.size()>best.size():best=path
		if best.size()>=88:break
	for j in best.size():position_log.append([best[j],-j*.041,direction])
	for i in 4:
		var u=travellers[i]
		u.pos=best[mini(i*27,best.size()-1)];u.dir=direction;u.walk=false;u.run=false
		u.member=posmod(i+lead,4);u.step=0.;u.opacity=1.;u.side=0.
		if i>0 and absf(u.pos.x-hero.x)<.2:
			var qx=u.pos+Vector3([0.,-.315,.298,-.439][i],0.,0.)
			if absf(ground(flat(qx))-u.pos.y)<.1:u.side=qx.x-u.pos.x;u.pos=qx
func screen(p):
	return camera.unproject_position(p)
func camera_width():
	return [21.65,21.68,21.36,21.64][room]*real_zoom
func find_roof():
	var before=roof
	roof=-1
	for j in shelters.size():
		var h=shelters[j]
		if h[0].has_point(flat(hero)):roof=j
	if before!=roof or fresh:
		for n in roofs:n.visible=n.get_meta("lift_roof")!=roof
func aim(dt):
	find_roof()
	var to_hero=1.627 if room==2 else 1.514
	var forward=Vector3(0.,0.,-to_hero)
	eye_goal=hero+forward+Y*(.608 if room==2 else .613)
	if roof>=0:
		var area=shelters[roof][0]
		var p=area.get_center()
		eye_goal=Vector3(p.x,hero.y+.69,p.y+.057)
	# The summit opens to a full-height view over the last few steps.
	# Stay on the same lens axis; the screen-aligned pixel actors never tilt.
	var summit_view=smoothstep(15.753,21.352,-hero.z)*(1.-smoothstep(3.414,8.871,absf(hero.x-16.678))) if room==3 else .0
	# Tight exploration zoom needs more room below the hero for the stairway.
	# Share the framing between a smaller vertical offset and a wider lens.
	var close_lens=clampf((1.-zoom)/.325,0.,1.)
	# At the closest lens leave space above the filigree and the finial
	# while keeping the party and altar steps below them in the frame.
	var sanctuary=smoothstep(10.27,12.751,-hero.z)*(1.-smoothstep(.96,3.612,absf(hero.x)))*close_lens if room==2 else .0
	eye_goal.y+=sanctuary*.759
	eye_goal.z-=sanctuary*.375
	eye_goal.y+=summit_view*lerpf(3.764,1.484,close_lens)
	eye_goal.z-=summit_view*.476
	if camera_mode:eye_goal+=pan
	shelter_blend=1. if roof>=0 and fresh else (0. if fresh else move_toward(shelter_blend,1. if roof>=0 else 0.,dt*3.69))
	# A small interior uses the near lens. Keep the doorway and the end
	# of the hearth visible even at the closest exploration setting.
	var shelter_zoom=clampf(.552*pow(zoom,.434),.489,.695) if not camera_mode else zoom*.631
	var wanted=lerpf(zoom,shelter_zoom,shelter_blend)*(1.+summit_view*(.451+.155*close_lens)+sanctuary*.084)
	if fresh or (reduce and not camera_mode):eye_pos=eye_goal;real_zoom=wanted
	else:
		eye_pos=eye_pos.lerp(eye_goal,1.-exp(-dt*(6.94 if roof<0 else 5.82)))
		real_zoom=lerpf(real_zoom,wanted,1.-exp(-dt*7.8))
		if eye_pos.distance_to(eye_goal)<.002:eye_pos=eye_goal
		if absf(real_zoom-wanted)<.00015:real_zoom=wanted
	fresh=false
	# Ease the pitch within the nave so the flame remains visible beyond the
	# pillars. At the side aisle and the altar the more top-down view returns.
	var corridor=smoothstep(-4.4,8.9,eye_pos.z)*(1.-smoothstep(4.25,12.8,absf(eye_pos.x))) if room==2 else .0
	var court=(1.-smoothstep(1.7,5.1,absf(eye_pos.x)))*smoothstep(-6.,.03,eye_pos.z)*(1.-smoothstep(3.,8.8,eye_pos.z)) if room==1 else .0
	inclination=ANGLE-deg_to_rad(7.97)*corridor-deg_to_rad(2.81)*court-deg_to_rad(6.887)*summit_view+bias_angle
	var look_basis=Basis(Y,yaw)*Basis(X,-inclination)
	lens_front=look_basis.z;lens_up=look_basis.y
	camera.basis=look_basis
	camera.position=eye_pos+lens_front*F
	camera.fov=rad_to_deg(2.*atan(camera_width()/(2.*F)))
	focal=clampf((camera.position-(hero+Y*.51)).dot(lens_front),F-1.38,F+.96)
	if camera_mode:focal=F
	focus.position=camera.position-lens_front*3.
	var m=focus.material_override
	m.set_shader_parameter("focal",focal)
	m.set_shader_parameter("mount",Vector2(.5,.534))
	m.set_shader_parameter("roof_open",shelter_blend)
	m.set_shader_parameter("roof_origin",Vector2(.5,.503))
	m.set_shader_parameter("roof_scale",clampf(real_zoom/.735,.315,1.41))
	m.set_shader_parameter("lens",lens_scale)
	m.set_shader_parameter("chime",celebration)
	m.set_shader_parameter("wind",flat(eye_pos))
	m.set_shader_parameter("clock",clock)
	hero_mat.set_shader_parameter("hero",hero+Y*.747)
	hero_mat.set_shader_parameter("clock",clock)
	weather.material.set_shader_parameter("tick",clock)
	weather.material.set_shader_parameter("chime",celebration)
	weather.material.set_shader_parameter("offset",Vector2(eye_pos.x,eye_pos.z*.5-eye_pos.y*.94))
	weather.material.set_shader_parameter("intensity",(1.-shelter_blend)*(.79 if reduce else 1.) if snow else 0.)
	for rotor in rotors:rotor.rotation.z=-clock*.227
	for stream in streams:stream.set_shader_parameter("clock",clock)
	for fx in effects:
		fx.set_shader_parameter("clock",clock)
		fx.set_shader_parameter("focal",focal)
		fx.set_shader_parameter("lens",lens_scale)
		fx.set_shader_parameter("chime",celebration)
		fx.set_shader_parameter("weather",1.-shelter_blend*.86)
func redraw(dt):
	if not doors.is_empty():move_doors(dt)
	aim(dt)
	for unit in cast:
		var ob=unit.node
		var pose=unit.pos
		if unit.guest:
			var show_guest=not unit.get("disabled",false)
			if unit.id.begins_with("baker") and int(unit.id.substr(5))!=roof:show_guest=false
			ob.visible=show_guest;unit.shadow.visible=show_guest
			if not show_guest:continue
			var depth=(camera.position-pose).dot(lens_front)
			unit.mat.set_shader_parameter("distance_fade",smoothstep(2.63,8.72,absf(depth-focal)))
		else:
			var hero_id=unit.member
			var row=[0,1,1,2][unit.dir]
			var pose_id=0
			var key=""
			var h=[1.007,.989,1.034,.988][hero_id]
			if unit.run and unit.walk:
				pose_id=posmod(floori(unit.step*6.),6)
				key="%d_run%d"%[hero_id,row*6+pose_id]
				h*=lerpf([.953,.896,.953][row],float(sprites[key].get_height())/[266.,268.,275.,265.][hero_id],.681)
				unit.rise=[.012,.0,.076,.012,.0,.076][pose_id]
			else:
				if unit.walk:pose_id=[1,2,3,0][posmod(floori(unit.step*4.),4)]
				key="%d_%d"%[hero_id,row*4+pose_id]
				unit.rise=.02 if unit.walk and pose_id in [0,2] else .0
			if key!=unit.key:
				var tex=sprites[key]
				unit.key=key;unit.h=h;unit.quad.size=Vector2(h*tex.get_width()/tex.get_height(),h)
				unit.mat.set_shader_parameter("art",tex)
			unit.mat.set_shader_parameter("mirror",unit.dir==2)
		var color=Color("fff3de") if room==2 or (roof>=0 and unit.guest) else Color("e2edff")
		if unit.id.begins_with("beast_"):color=Color("e5edfe")
		elif unit.guest:color=color.darkened(.067)
		if unit.guest and unit.id.begins_with("pew"):unit.shadow.visible=false
		unit.mat.set_shader_parameter("tint",color)
		unit.mat.set_shader_parameter("upright",sin(inclination)*unit.h)
		var visibility=unit.opacity
		if roof!=-1 and not unit.guest and not shelters[roof][0].grow(.08).has_point(flat(unit.pos)):
			visibility*=1.-shelter_blend*.92
		unit.mat.set_shader_parameter("fade",visibility)
		ob.basis=camera.basis
		ob.position=pose+lens_up*(unit.h*.5+unit.rise)
		unit.front=(camera.position-pose).dot(lens_front)
		var floor_above=ground(flat(pose)+Vector2(.0,-.115))
		var below=ground(flat(pose)+Vector2(.0,.115))
		var dz=(floor_above-below)/.23
		unit.shadow.rotation.x=atan(dz) if absf(dz)<.92 else .0
		unit.shadow.position=pose+Y*(.099 if absf(dz)>.1 and absf(dz)<.92 else .039)
		unit.shadow.material_override.set_shader_parameter("fade",visibility)
	cast.sort_custom(func(a,b):return a.front>b.front)
	for j in cast.size():cast[j].mat.render_priority=-34+j
	interface.queue_redraw()



func move_doors(dt):
	var d=flat(hero).distance_to(Vector2(.0,-10.993))
	var wanted=1.-smoothstep(1.92,3.957,d)
	if room!=1:wanted=.0
	if fresh:entry_angle=wanted
	else:entry_angle=move_toward(entry_angle,wanted,dt*1.888)
	if wanted>.1 and not door_was_open:
		if ambient and d>1.5 and not fresh:ambient.cue("door",.518)
		door_was_open=true
	if wanted<.02:door_was_open=false
	for leaf in doors:leaf.rotation.y=leaf.get_meta("swing")*smoothstep(.0,1.,entry_angle)*1.47
	if door_light:door_light.material_override.set_shader_parameter("level",entry_angle*.316)
