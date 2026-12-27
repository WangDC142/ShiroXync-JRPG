extends Node3D
## Snowbell town — self-contained exploration study using existing player art. No campaign transitions or autosaves.
const Movement=preload("res://地图/雪钟镇/永冬山城/walk.gd")
const Styling=preload("res://地图/雪钟镇/永冬山城/style.gd")
const Walker=preload("res://程序/世界/walker.gd")
const Guide=preload("res://地图/雪钟镇/永冬山城/guide.gd")
const LENS=preload("res://地图/雪钟镇/永冬山城/材质/镜头.gdshader")
var nav
var art
var luna
var hud
var overview=false
var panorama=false
var pitch=20.
var yaw=0.
var zoom=1.
var pan=Vector2.ZERO
var trees=true
var layer=0
var mode=-1
var focus=Vector3.ZERO
var blend=0.
var vista=0.
var test=false
var dof=true
var guide=true
var msg=""
var timeout=0.
var fade
var lens_plane
var natural_mask
var clocked=false
var effects=[]
var indoor=false
var show_names=true
var hover=-1
var saved_eye=Vector3.INF
var breeze
var snowing=true
var fixed_scale=false
@onready var lens=$Lens
func _ready():
	get_tree().auto_accept_quit=true
	RenderingServer.global_shader_parameter_set("trip_focus",50.)
	RenderingServer.global_shader_parameter_set("night_mix",0.)
	RenderingServer.global_shader_parameter_set("province",5)
	nav=Movement.new(self)
	art=Styling.new()
	art.install(self)
	natural_mask=lens.cull_mask
	luna=Walker.new()
	luna.build("player","luna","露娜",1.70,0)
	add_child(luna)
	luna.pose(Vector2.ZERO,0.,0.)
	var frame=CanvasLayer.new()
	add_child(frame)
	hud=Guide.new()
	hud.world=self
	frame.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fade=ShaderMaterial.new()
	fade.shader=LENS
	fade.render_priority=110
	lens_plane=MeshInstance3D.new()
	lens_plane.mesh=QuadMesh.new()
	lens_plane.mesh.size=Vector2(2.,2.)
	lens_plane.material_override=fade
	lens_plane.extra_cull_margin=450.
	lens_plane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lens.add_child(lens_plane)
	lens_plane.position.z=-1.
	weather()
	start()
	print("雪钟镇 | 房屋 ",nav.lots.size(),"  活动门 ",nav.doors.size(),"  地形 ",$Terrain3D.data.get_region_count(),"  分组 ",art.world_rows[0].size(),"  独立白模")

func weather():
	breeze=CPUParticles3D.new()
	breeze.amount=645
	breeze.lifetime=8.2
	breeze.preprocess=8.1
	breeze.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	breeze.emission_box_extents=Vector3(22.,1.3,17.)
	breeze.direction=Vector3(-.188,-1.,.11)
	breeze.spread=13.
	breeze.gravity=Vector3(.011,-.038,.025)
	breeze.initial_velocity_min=1.58
	breeze.initial_velocity_max=2.29
	breeze.scale_amount_min=.45
	breeze.scale_amount_max=1.3
	breeze.mesh=QuadMesh.new()
	breeze.mesh.size=Vector2(.041,.047)
	var m=StandardMaterial3D.new()
	m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode=BaseMaterial3D.BILLBOARD_ENABLED
	m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color=Color(1,1,1,.77)
	breeze.mesh.material=m
	breeze.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(breeze)
func start():
	pitch=20.
	zoom=1.
	yaw=0.
	pan=Vector2.ZERO
	locate(0)
func locate(j):
	nav.locate(j)
	overview=false
	layer=0
	snap()
func visit(i):
	nav.visit(i)
	overview=false
	layer=0
	snap()
func snap():
	nav.changed=true
	mode=-9
	luna.face=3
	luna.pose(Vector2.ZERO,0.,0.)
	msg=""
	timeout=0.
	render_view(0.,true)
	if breeze:breeze.restart()
func toggle_map():
	overview=not overview
	hover=-1
	layer=0
	pan=Vector2.ZERO
	yaw=0.
	zoom=1.
	snap()
func change_layer(n):
	layer=n
	snap()
func lights(night):
	art.update_light(night)
	RenderingServer.global_shader_parameter_set("night_mix",1. if night else 0.)
func district():
	var p=nav.p
	if nav.inside>=0:
		var l=nav.lots[nav.inside]
		if nav.moving:return l.title+"　·　楼梯"
		var off=nav.flat(p-l.org)
		for r in l.model.rooms:
			var b=r.bounds
			if int(r.floor)==nav.floor_index and off.x>=b[0] and off.x<=b[2] and off.y>=b[1] and off.y<=b[3]:return l.title+"　·　"+str(r.name)
		return str(l.title)
	if p.y<1.03:
		if p.z<1.:return "冰封水车"
		if p.z<11.:return "桥下巡水道"
		return "封冻河低岸"
	if p.z>38.64:return "雾松林道　·　驿站"
	if p.z>26.:return "覆雪长桥"
	if p.x< -20.96:
		if p.y>5.98:return "暖棚台地"
		if p.z>12.:return "冬粮配给所"
		return "修表街"
	if p.x< -8.17:return "封冻河　·　报时桥"
	if p.y>7.75:return "长夜大教堂" if p.x<16. else "东坡回望台"
	if p.x>24.1:return "小太阳　·　炉心工场" if p.z>10. else "钟匠巷"
	if p.x>13.:return "雪松旅舍" if p.z<11. else "回信巷"
	if p.z<.95:return "朝钟阶"
	return "春祭钟庭"
func action_label():
	if nav.moving:return "折返"
	if nav.stairs_near():return "上楼" if nav.floor_index==0 else "下楼"
	var i=nav.nearest(3.14)
	if i>=0:return "出门" if nav.inside>=0 else "进入 "+nav.lots[i].title
	var p=nav.p
	if nav.inside==0 and nav.flat(p-nav.lots[0].org).distance_to(Vector2(-6.1,8.72))<3.9:return "拉动钟绳"
	if nav.inside>=0:return ""
	if nav.flat(p).distance_to(Vector2(6,-14.39))<2.64:return "敲响报时钟"
	if nav.flat(p).distance_to(Vector2(32.66,13.27))<4.16:return "查看供暖炉"
	if nav.flat(p).distance_to(Vector2(-.12,13.25))<3.03:return "查看纸花"
	if p.y<1.06 and p.z<.36:return "查看水车"
	if p.z>59.:return "查看山道"
	return ""
func interact():
	if nav.moving or nav.stairs_near():
		nav.begin_stairs()
		return
	if nav.nearest(3.14)>=0:
		nav.cross_gate()
		return
	match action_label():
		"拉动钟绳","敲响报时钟":
			nav.ring()
			msg="钟摆越过中线。三面钟盘同时往前走了五分钟。"
		"查看供暖炉":msg="四道铜管从炉心伸出。最细的一道去往河对岸的暖棚。"
		"查看纸花":msg="纸花的背面写着名字。最低的那枝，留给还没回镇的人。"
		"查看水车":msg="轮叶冻在河里，雪已经盖住了去年的水位刻痕。"
		"查看山道":msg="通往雾松林道。山谷外的路段留待下一张地图接通。"
	timeout=4.4
func panorama_view():
	luna.visible=true
	lens_plane.visible=false
	breeze.visible=false
	$Sky.environment.fog_enabled=true
	$Sky.environment.fog_depth_begin=82.
	$Sky.environment.fog_depth_end=174.
	$Sun.directional_shadow_max_distance=188.
	var ctr=Vector3(1.6,14.6,1.3)
	var a=deg_to_rad(19.)
	var b=deg_to_rad(-15.)
	lens.projection=Camera3D.PROJECTION_PERSPECTIVE
	lens.position=ctr+Vector3(sin(b)*cos(a),sin(a),cos(b)*cos(a))*83.
	lens.look_at(ctr)
	lens.fov=34.
	art.focus(Vector3(0,-220,0))
	saved_eye=Vector3.INF
func toggle_panorama():
	if overview or nav.inside>=0:return
	panorama=not panorama
	if not panorama:
		$Sky.environment.fog_depth_begin=59.7
		$Sky.environment.fog_depth_end=115.
		snap()
	else:panorama_view()
	hud.queue_redraw()

func _process(dt):
	if test:return
	if panorama:
		nav.update(dt)
		return
	dt=minf(.086,dt)
	timeout=maxf(0.,timeout-dt)
	var v=Vector2(float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))).normalized()
	var prev=nav.p
	var fast=Input.is_key_pressed(KEY_SHIFT)
	if overview:
		yaw+=dt*(float(Input.is_key_pressed(KEY_E))-float(Input.is_key_pressed(KEY_Q)))
		pan=(pan+v.rotated(-yaw)*dt*34.*zoom).clamp(Vector2(-57,-55),Vector2(58,69))
		hover=hud.hit(hud.get_local_mouse_position())
	elif nav.moving:nav.advance(dt)
	elif not nav.way.is_empty():nav.follow(dt)
	elif not v.is_zero_approx():nav.walk(v*(4.58 if nav.inside<0 else 2.91)*(1.62 if fast else 1.)*dt)
	var delta=nav.p-prev
	luna.pose(Vector2(delta.x,delta.z).normalized(),delta.length(),dt,fast)
	render_view(dt)

func render_view(dt,sudden=false):
	nav.update(dt,sudden)
	indoor=nav.inside>=0 and not overview
	var room=nav.inside if indoor else -1
	if mode!=layer or nav.changed:
		art.section(room,nav.floor_index,layer)
		nav.changed=false
		mode=layer
	var p=nav.p
	luna.visible=not overview
	luna.position=p+Vector3.UP*(.026 if not indoor else .014)
	lens.cull_mask=262147 if indoor and nav.moving else natural_mask
	blend=(1. if indoor else 0.) if sudden else lerpf(blend,1. if indoor else 0.,1.-exp(-dt*11.4))
	breeze.visible=snowing and not indoor and not overview
	breeze.position=p+Vector3(1.4,11.6,-1.2)
	lens_plane.visible=dof and not overview
	var env=$Sky.environment
	if overview:
		env.fog_enabled=false
		$Sun.directional_shadow_max_distance=294.
		lens.projection=Camera3D.PROJECTION_ORTHOGONAL
		lens.size=118.*zoom
		var e=deg_to_rad(77.5 if layer==1 else 58.71)
		var center=Vector3(10.+pan.x,5.2,6.+pan.y)
		lens.position=center+Vector3(sin(yaw)*cos(e),sin(e),cos(yaw)*cos(e))*181.
		lens.look_at(center)
	else:
		env.fog_enabled=true
		$Sun.directional_shadow_max_distance=126.
		lens.projection=Camera3D.PROJECTION_PERSPECTIVE
		var plaza=(1.-smoothstep(3.1,10.8,absf(p.x-6.)))*smoothstep(1.8,10.1,p.z)*(1.-smoothstep(19.3,27.,p.z))
		if indoor or fixed_scale:plaza=0.
		vista=plaza if sudden else lerpf(vista,plaza,1.-exp(-dt*5.3))
		var aim=lerpf(2.19,7.98,vista)
		var span=lerpf(1.7*cos(deg_to_rad(pitch))*900./83.2,28.6,vista)
		var back=Vector3(0,0,0)
		var size=11.8
		if indoor:
			var l=nav.lots[room]
			size=[10.1,10.69,10.65,12.17,10.96,15.9,13.2][int(l.building)-1]
		span=lerpf(span,size,blend)
		var up=lerpf(aim,1.08,blend)
		var at=p+Vector3(0,up,0)
		focus=at if sudden else focus.lerp(at,1.-exp(-dt*10.8))
		var a=deg_to_rad(lerpf(pitch,49.,blend))
		back=Vector3(0,sin(a),cos(a))
		lens.position=focus+back*50.
		lens.rotation=Vector3(-a,0.,0.)
		lens.fov=rad_to_deg(2.*atan(span/100.))
		luna.figure.rotation.x=-lerpf(.19,.53,blend)
		luna.figure.position.z=sin(luna.figure.rotation.x)*luna.figure.position.y
		fade.set_shader_parameter("vista",vista)
		fade.set_shader_parameter("indoors",blend)
		if indoor:
			var l=nav.lots[room]
			var a0=l.slabs[0]
			fade.set_shader_parameter("bounds",Vector4(l.org.x+a0[0],l.org.z+a0[1]-(4.1 if int(l.building)==6 else 0.),l.org.x+a0[2],l.org.z+a0[3]))
			fade.set_shader_parameter("two_parts",l.slabs.size()>1)
			if l.slabs.size()>1:
				a0=l.slabs[1]
				fade.set_shader_parameter("wing",Vector4(l.org.x+a0[0],l.org.z+a0[1],l.org.x+a0[2],l.org.z+a0[3]))
	var eye=Vector3(0,-220,0) if overview else p+Vector3.UP*.821
	if eye!=saved_eye:
		art.focus(eye)
		saved_eye=eye
	hud.queue_redraw()
func _unhandled_input(ev):
	if test:return
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_C:
			toggle_panorama()
			return
		if panorama:
			if ev.keycode in [KEY_F1,KEY_F2]:hud.visible=not hud.visible
			elif ev.keycode==KEY_T:lights(not art.night)
			else:toggle_panorama()
			return
		match ev.keycode:
			KEY_TAB,KEY_M:toggle_map()
			KEY_ESCAPE:
				if overview:toggle_map()
				elif nav.inside>=0:visit(nav.inside)
				else:get_tree().quit()
			KEY_E,KEY_ENTER,KEY_KP_ENTER:
				if not overview:interact()
			KEY_H:
				if overview:change_layer((layer+1)%3)
			KEY_R:start()
			KEY_T:lights(not art.night)
			KEY_V:
				trees=not trees
				$Trees.visible=trees and layer==0
			KEY_N:snowing=not snowing
			KEY_F1,KEY_F2:hud.visible=not hud.visible
			KEY_F3:dof=not dof
			KEY_F4:
				fixed_scale=not fixed_scale
				msg="固定游玩尺度" if fixed_scale else "钟庭自动拉远"
				timeout=2.1
			KEY_F11:
				var win=get_window()
				win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			_:
				if ev.keycode>=KEY_1 and ev.keycode<=KEY_9:locate(ev.keycode-KEY_1)
				elif ev.keycode==KEY_0:locate(9)
	if ev is InputEventMouseButton and ev.pressed and not panorama:
		if ev.button_index==MOUSE_BUTTON_WHEEL_UP or ev.button_index==MOUSE_BUTTON_WHEEL_DOWN:
			var add=1. if ev.button_index==MOUSE_BUTTON_WHEEL_UP else -1.
			if overview:zoom=clampf(zoom*pow(.89,add),.23,1.51)
			else:pitch=clampf(pitch+add*1.5,15.,35.)
		if ev.button_index==MOUSE_BUTTON_LEFT and overview:
			var i=hud.hit(hud.get_local_mouse_position())
			if i>=0 and i<100:visit(i)
			elif i>=100:locate(i-100)
			elif i==-2:change_layer((layer+1)%3)
			elif i==-3:toggle_map()
