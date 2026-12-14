extends Node3D
## Independent 3D exploration stage. Distances on the local drawing correspond
## to actual raised platforms and stairways. All cards use stable physical pivots.
const Atlas=preload("res://scripts/field/atlas.gd")
const DISTRICT=preload("res://shaders/district.gdshader")
const FOCUS=preload("res://shaders/shift_focus.gdshader")
const ACTOR=preload("res://shaders/field_actor.gdshader")
const FOOT=preload("res://shaders/footfall.gdshader")
const POOL=preload("res://shaders/field_pool.gdshader")
const GLOW=preload("res://shaders/field_glow.gdshader")
const REFLECT=preload("res://shaders/field_reflect.gdshader")
const BeastMotion=preload("res://scripts/beast_motion.gd")
const Lens=preload("res://scripts/field/lens.gd")
const DistrictSets=preload("res://scripts/field/district_sets.gd")
const RAD=Lens.ANGLE
const SIN=Lens.S
const COS=Lens.C
const UP=Vector3(0.,COS,-SIN)
const BACK=Vector3(0.,SIN,COS)
const SCALE=.01
const NATURAL=Color("fffafa")
var camera:Camera3D
var holder:Node3D
var atlas
var driver
var lens
var architecture
var focus_pass
var materials={}
var animated=[]
var cache={}
var residents={}
var beasts={}
var party=[]
var glows=[]
var footfalls=[]
var foot_cursor=0
var drone
var look=Vector2.ZERO
var view_width=1040.
var zoom_factor=1.
var phase=0.
var fields={}
var current=-1
var fade=0.0
var motion=1.
var speed_scale=1.
var settle=true
var inspecting=false
var inspection_target=Vector2.ZERO
var walk_color=Color("fffbfa")

var battle_only=false
func _ready():
	if battle_only:
		hide();return
	camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_PERSPECTIVE
	camera.keep_aspect=Camera3D.KEEP_WIDTH
	camera.rotation.x=-RAD
	camera.near=.48
	camera.far=145.
	add_child(camera)
	camera.current=false
	hide()
	for i in 4:
		for j in 12:
			cache["hero%d_%d"%[i,j]]=load("res://art/field/walk/hero%d_%d.png"%[i,j])
		for j in 18:
			cache["hero%d_run%d"%[i,j]]=load("res://art/field/run/hero%d_%d.png"%[i,j])
	for i in 24:
		cache["n"+str(i)]=load("res://art/field/people/n%d.png"%i)
	for i in 12:
		cache["p"+str(i)]=load("res://art/field/props/p%d.png"%i)

func _mesh(geometry,shader,priority=0):
	var node=MeshInstance3D.new()
	node.mesh=geometry
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat=ShaderMaterial.new()
	mat.shader=shader
	mat.render_priority=priority
	node.material_override=mat
	holder.add_child(node)
	return node
func _quad(shader,priority=0):
	var node=_mesh(QuadMesh.new(),shader,priority)
	node.rotation.x=-RAD
	return node
func world(p,altitude=0.):
	return (lens.foot(p)+Vector3.UP*altitude)*SCALE
func _order(y):
	return clampi(-103+floori(y*.197),-97,96)
func screen(p):
	return lens.screen(p)
func point(p):
	return lens.pick(p)
func screen_size(v):
	return float(v)*1600./view_width
func _terrain():
	lens=Lens.new(atlas)
	animated.clear();materials.clear()
	var path="res://sets/"+Atlas.FILES[current]+".scn"
	if ResourceLoader.exists(path) and "--live-sets" not in OS.get_cmdline_user_args():
		architecture=load(path).instantiate()
	else:architecture=DistrictSets.new().build(atlas)
	holder.add_child(architecture)
	for node in architecture.get_children():
		if node.has_meta("action"):
			animated.append([node,node.get_meta("action"),node.position,node.rotation,0.])
		if node is MeshInstance3D:
			var surface=node.material_override
			if not surface or materials.has(surface):continue
			materials[surface]=surface.shader
	# Optical pass runs on the opaque world. It never filters the transparent pixel cards.
	var aperture=QuadMesh.new()
	aperture.size=Vector2(2.,2.)
	focus_pass=_mesh(aperture,FOCUS,-127)
	focus_pass.extra_cull_margin=16384.
	focus_pass.ignore_occlusion_culling=true
	focus_pass.material_override.set_shader_parameter("veil",architecture.get_meta("air",Color("728399")))
	focus_pass.material_override.set_shader_parameter("fog",[.055,.094,.083,.16,.15,.18,.084,.125,.069,.057][current])
func _district_frame(dt,d,f):
	var now=phase*motion
	for mat in materials:
		var sh=materials[mat]
		if sh==GLOW:continue
		mat.set_shader_parameter("seconds",now)
		if sh==DISTRICT:
			mat.set_shader_parameter("motion",motion)
			mat.set_shader_parameter("evening",1. if d.time=="黄昏" else 0.)
	for item in animated:
		var mesh=item[0];var spec=item[1]
		var t=phase*(.36 if motion<.3 else 1.)
		match spec[0]:
			"rotate_y":mesh.rotation.y=item[3].y+t*spec[1]
			"rotate_z":mesh.rotation.z=item[3].z+t*spec[1]
			"rotate_x":mesh.rotation.x=item[3].x+t*spec[1]
			"sway":mesh.rotation.z=item[3].z+sin(t*spec[2]+spec[3])*spec[1]*motion
			"travel":mesh.position.x=item[2].x+fposmod(t*spec[1]+spec[2]*spec[3],spec[2])-spec[2]*.5
			"float":mesh.position.y=item[2].y+sin(t*spec[2]+spec[3])*spec[1]*motion
			"door":
				var near=d.pos.distance_to(Vector2(spec[1],spec[2]))
				var opening=1.-smoothstep(63.,163.,near)
				if dt>0.:item[4]=move_toward(item[4],opening,dt*2.65)
				mesh.position.x=item[2].x+item[4]*spec[3]*spec[4]
			"circuit":
				var engaged=true
				for flag in spec[1]:engaged=engaged and f.book.has(flag)
				mesh.visible=engaged==spec[2]
			"signal":
				var up=f.book.has(spec[1])
				mesh.visible=up==spec[2]
			"stop":
				mesh.visible=not f.book.has(spec[1])
			"curtain":
				var close=1.-smoothstep(48.,154.,d.pos.distance_to(Vector2(spec[1],spec[2])))
				mesh.rotation.z=item[3].z+(sin(t*1.1+spec[3])*.031+close*spec[4])*motion
	for j in glows.size():
		glows[j].material_override.set_shader_parameter("amount",.108+.019*sin(phase*(1.67+j*.42)+j*1.5)*motion)
func _make_card(shadow=true,reflect=true,ring=false):
	var ob=_quad(ACTOR,1)
	var shade=_mesh(PlaneMesh.new(),POOL,-108) if shadow else null
	var mirror=_quad(REFLECT,-113) if reflect else null
	var aura=_mesh(PlaneMesh.new(),POOL,-107) if ring else null
	if aura:aura.material_override.set_shader_parameter("kind",1.)
	ob.material_override.set_shader_parameter("rim",Atlas.SKIES[current])
	return {"mesh":ob,"shade":shade,"mirror":mirror,"aura":aura,"key":"","h":0.,"ground":Vector2.ZERO,"top":Vector2.ZERO,"frame":-1,"width":0.,"opacity":1.,"mirror_x":false}
func _show(ob,ok):
	for key in ["mesh","shade","aura","mirror"]:
		if ob[key]!=null:ob[key].visible=ok
func _art(ob,key,h,frame=0,flip=false):
	var body=ob.mesh
	var frames=1.
	if key!=ob.key or not is_equal_approx(ob.h,h):
		var tex=cache[key]
		var w=tex.get_width()*h/(frames*tex.get_height())
		ob.h=h
		ob.width=w
		ob.key=key
		body.mesh.size=Vector2(w,h)*SCALE
		var is_walk=key.begins_with("hero")
		body.material_override.set_shader_parameter("squad",is_walk)
		body.material_override.set_shader_parameter("prop",key.begins_with("p"))
		body.material_override.set_shader_parameter("art",tex)
		body.material_override.set_shader_parameter("backlight",.18 if is_walk else .09)
		body.material_override.set_shader_parameter("tint",walk_color)
		var w_sh=maxf(11.,h*.62 if is_walk else minf(w*.93,h*1.27))
		if ob.shade:ob.shade.mesh.size=Vector2(w_sh,w_sh*.59)*SCALE
		if ob.aura:ob.aura.mesh.size=Vector2(w_sh*1.57,w_sh*1.02)*SCALE
		if ob.mirror:
			ob.mirror.mesh.size=Vector2(w,h*.56)*SCALE
			ob.mirror.material_override.set_shader_parameter("art",tex)
		ob.frame=-1
	if ob.frame!=frame:
		ob.frame=frame
		var uv=Vector2(float(frame),frames)
		body.material_override.set_shader_parameter("frame",uv)
		if ob.mirror:ob.mirror.material_override.set_shader_parameter("frame",uv)
	if flip!=ob.mirror_x:
		ob.mirror_x=flip
		body.material_override.set_shader_parameter("flip_x",flip)
		if ob.mirror:ob.mirror.material_override.set_shader_parameter("flip_x",flip)
func _place(ob,p,lift=0.,alpha=1.,front=false):
	var pos=world(p)
	var h=ob.h
	var body=ob.mesh
	var units=clampf(lens.depth(pos/SCALE),.5,1.6)
	body.scale=Vector3.ONE*units
	body.position=pos+UP*(lift+h*.5)*SCALE*units
	if ob.shade:ob.shade.scale=Vector3.ONE*units
	if ob.aura:ob.aura.scale=Vector3.ONE*units
	if ob.mirror:ob.mirror.scale=Vector3.ONE*units
	body.material_override.render_priority=clampi(_order(p.y)+int(front),-96,100)
	ob.ground=p
	ob.top=p-Vector2(0,lift+h)
	if not is_equal_approx(ob.opacity,alpha):
		ob.opacity=alpha
		body.material_override.set_shader_parameter("opacity",alpha)
	if ob.shade:
		ob.shade.position=pos+Vector3.UP*.003
		ob.shade.material_override.set_shader_parameter("alpha",alpha*(.73 if lift<10 else .52))
	if ob.mirror:
		ob.mirror.position=pos-UP*(h*.28+lift*.35)*SCALE*units
		ob.mirror.material_override.set_shader_parameter("seconds",phase)
		ob.mirror.material_override.set_shader_parameter("power",alpha*[.155,.24,.145,.04,.19,.17,.055,.25,.105,.15][current])
	if ob.aura:
		ob.aura.visible=not inspecting
		ob.aura.position=pos+Vector3.UP*.004
		ob.aura.material_override.set_shader_parameter("seconds",phase)
func footprint(p,dir,foot,member):
	if motion<.3 or inspecting or footfalls.is_empty():return
	var item=footfalls[foot_cursor%footfalls.size()]
	foot_cursor+=1
	var n=item[0]
	var v=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][dir]
	var at=p+Atlas.SCALE[current]*(v.orthogonal()*(.09 if foot==0 else -.09)-v*.065)
	n.position=world(at)+Vector3.UP*.025
	n.material_override.set_shader_parameter("strength",.59 if member==0 else .31)
	item[1]=0.
	n.show()
func _init_steps():
	footfalls.clear()
	foot_cursor=0
	var wet=current in [1,3,4,7]
	for i in 7:
		var n=_mesh(PlaneMesh.new(),FOOT,-106)
		n.mesh.size=Vector2.ONE*Atlas.SCALE[current]*(.82 if wet else .51)*SCALE
		n.material_override.set_shader_parameter("tint",Color("b5e8ef") if wet else Color("cfbd9e"))
		n.material_override.set_shader_parameter("wet",1. if wet else 0.)
		n.hide()
		footfalls.append([n,1.])
func _lamp(row):
	var gl=_quad(GLOW,108)
	var pos=Vector2(row[0],row[1])
	gl.position=world(pos)
	gl.mesh.size=Vector2.ONE*float(row[2])*2.*SCALE
	gl.material_override.set_shader_parameter("tint",Color(row[3]))
	glows.append(gl)
func populate(data,squad):
	atlas=data
	current=atlas.area
	phase=0.
	settle=true
	if holder!=null:
		remove_child(holder)
		holder.queue_free()
	holder=Node3D.new()
	add_child(holder)
	residents.clear();party.clear();beasts.clear();glows.clear();fields.clear()
	walk_color=[Color("fffefa"),Color("fff2fc"),Color("fff6ec"),Color("fff9f0"),Color("e5edff"),Color("fff1ff"),Color("fff4e7"),Color("ebf8ff"),Color("fff5e0"),Color("ffefdf")][current]
	_terrain()
	_init_steps()
	for row in Atlas.LAMPS[current]:_lamp(row)
	for row in Atlas.DRESS[current]:
		if row[0] in [5,7,8,9]:continue
		var ob=_make_card(true,false)
		_art(ob,"p"+str(row[0]),float(row[3]))
		_place(ob,Vector2(row[1],row[2]))
		if row[0]==5:_lamp([row[1]+9,row[2]-row[3]*.78,row[3]*.57,"ffab52"])
	for e in atlas.objects:
		if str(e.art)=="":continue
		var ob=_make_card(true,true)
		residents[e.id]=ob
		var key="n"+str(e.art) if e.art is int else e.art
		var h=Atlas.SCALE[current]
		if e.art is int:
			if e.art in [10,15]:h*=.48
			elif e.art==11:h*=.4
			elif e.art==13:h*=.72
			elif e.art==20:h*=1.2
			elif e.art in [0,6,8]:h*=1.08
		else:h*=.52 if e.role=="chest" else .81
		_art(ob,key,h)
		_place(ob,e.pos)
		fields[e.id]=[key,h]
	for m in atlas.mobs:
		var kind=m.wave[0]
		var key=kind
		for pose in BeastMotion.POSES:cache[kind+pose]=squad.textures[kind+pose]
		if kind in BeastMotion.LOOPS:
			for j in 6:
				var cel=kind+"_walk"+str(j)
				cache[cel]=squad.textures[cel]
		var ob=_make_card(true,true,true)
		beasts[m.id]=ob
		var h=Atlas.SCALE[current]*{"dragon":1.85,"jelly":.79,"vendor":1.2,"mantis":.81,"spider":1.31,"gargoyle":.89,"tortoise":.89,"wolf":.75,"bear":1.58}[kind]
		if m.boss:h*=1.12
		ob.base_h=h;ob.last_point=m.pos;ob.walked=0.
		_art(ob,key,h)
		ob.aura.material_override.set_shader_parameter("tint",Color("ff6454") if m.boss else Color("ff9172"))
		_place(ob,m.pos)
	for i in 4:party.append(_make_card(true,true,i==0))
	drone=_make_card(false,false)
	_art(drone,"n10",Atlas.SCALE[current]*.316)
	view_width=Atlas.VIEW[current]*zoom_factor
	look=atlas.bounds*.5

func show_field():
	show()
	camera.make_current()
func hide_field():
	hide()
	camera.current=false
func _follow(dt,p,delta):
	var target_width=Atlas.VIEW[current]*zoom_factor
	if settle:view_width=target_width
	view_width=lerpf(view_width,target_width,1.-exp(-dt*8.))
	
	var center=Vector2(view_width*.5,view_width*.28125)
	var intent=inspection_target if inspecting else p+Vector2(0.,-Atlas.SCALE[current]*(1.36 if current==0 else 1.16))+delta*motion
	var limit=(atlas.bounds*.5-center-Vector2.ONE).max(Vector2.ZERO)
	# Follow the party beyond the old framing marks to reveal depth on both sides.
	var extent=limit*Vector2(.965,1.03)+Vector2(43.,40.)
	var next=intent.clamp(atlas.bounds*.5-extent,atlas.bounds*.5+extent)
	if not inspecting:next=lens.keep_visible(next,view_width,p,Atlas.SCALE[current])
	if settle or motion<.25:look=next
	else:look=look.lerp(next,1.-exp(-dt*7.5))
	if look.distance_to(next)<.05:look=next
	if not inspecting:look=lens.keep_visible(look,view_width,p,Atlas.SCALE[current]*.93)
	lens.camera_to(camera,look,view_width)
	if focus_pass:
		focus_pass.position=camera.position-BACK*3.
		var depth_at_hero=lens.depth(lens.foot(p))*Lens.F*SCALE
		var focal=23.7 if inspecting else clampf(depth_at_hero,22.91,24.72)
		focus_pass.material_override.set_shader_parameter("focus",focal)
	settle=false
func update_scene(dt,f):
	var d=f.book.d
	phase+=dt
	motion=.12 if f.app.reduce_motion else 1.
	var height=Atlas.SCALE[current]
	var pos=d.pos
	var delta=f.walk_dir*33.
	_follow(dt,pos,delta)
	for item in footfalls:
		if item[1]>=1.:continue
		item[1]+=dt/.34
		item[0].visible=item[1]<1. and not inspecting
		item[0].material_override.set_shader_parameter("elapsed",item[1])
	_district_frame(dt,d,f)
	for e in atlas.objects:
		if not residents.has(e.id):continue
		var ob=residents[e.id]
		var active=f.object_visible(e)
		_show(ob,active)
		if not active:continue
		var lift=0.
		var key=fields[e.id][0]
		var h=fields[e.id][1]
		if e.role=="chest" and e.id in d.cases:key="p1";h*=1.26
		if e.role=="relay" and f.book.has(e.id):key="p2"
		var face_right=e.art is int and pos.x>e.pos.x+5. and e.art not in [10,15]
		if e.art is int and e.art in [10,15]:lift=height*.47+(0. if f.app.still_idle else sin(phase*3.+e.pos.x*.01)*3.*motion)
		if e.art is int and e.art in [16,20]:
			var step=posmod(floori(e.distance/(height*.202)),4) if e.driving else 3
			key="n"+str(e.art+step)
			if e.driving:face_right=e.direction>0
			if step in [0,2]:lift=1.
		if e.id=="cat" and (f.panel=="talk" and f.nearest=="cat" or (not f.app.still_idle and fmod(phase,9.7)>8.32)):
			key="n14";h*=.94
		_art(ob,key,h,0,face_right)
		_place(ob,e.pos,lift)
	for m in atlas.mobs:
		var ob=beasts[m.id]
		var active=f.enemy_visible(m)
		_show(ob,active)
		if not active:continue
		var kind=m.wave[0]
		var hovering=kind in BeastMotion.FLOATERS
		var lift=height*.18+3.6*sin(phase*2.68+m.phase)*motion if hovering else roundf(maxf(0.,sin(phase*3.13+m.phase))*1.32)
		if f.app.still_idle:lift=height*.18 if hovering else 0.
		var flip=pos.x<m.pos.x-5. if not m.boss else false
		var travel=ob.last_point.distance_to(m.pos)/maxf(height,1.)
		ob.last_point=m.pos;ob.walked+=travel
		var key=BeastMotion.patrol(kind,phase+m.phase,ob.walked,travel>.00001,false,f.app.still_idle)
		var hh=ob.base_h*BeastMotion.ratio(cache,kind,key)
		_art(ob,key,hh,0,flip)
		_place(ob,m.pos,lift+((ob.base_h-hh)*.55 if hovering else 0.))
		ob.aura.material_override.set_shader_parameter("alpha",.98 if m.boss else .75)
		ob.aura.material_override.set_shader_parameter("tint",Color("8de4ff") if f.ice_left>0. and not m.boss else (Color("ff6454") if m.boss else Color("ff9172")))
	for i in 4:
		var unit=f.formation[i]
		var member=unit.hero
		var ob=party[i]
		var move=unit.walk and f.panel=="" and not inspecting
		var h=height*[1.,.99,1.04,.98][member]
		var anim=[1,2,3,0][posmod(floori(unit.stride*4.),4)] if move else 0
		var direction=[0,4,4,8][unit.dir]
		var key="hero%d_%d"%[member,direction+anim]
		var lift=1.35 if move and anim in [0,2] else 0.
		if move and unit.running:
			# One sheet-scale per actor. Don't stretch the compressed poses to full height.
			var beat=posmod(floori(unit.stride*6.),6)
			var row=[0,1,1,2][unit.dir]
			key="hero%d_run%d"%[member,row*6+beat]
			var ref=[266.,268.,275.,265.][member]
			var ratio=cache[key].get_height()/ref
			h*=lerpf([.958,.897,.955][row],ratio,.68)
			lift=height*[.009,.0,.078,.009,.0,.078][beat]
			if f.dash_left>0.:lift*=1.22
		_art(ob,key,h,0,unit.dir==2)
		var fade_member=1.
		if i>0:
			for j in i:
				var q=f.formation[j].pos
				var separation=(q-unit.pos)*Vector2(1.,.82)
				fade_member=minf(fade_member,lerpf(.17,1.,smoothstep(4.,height*.41,separation.length())))
			if f.panel=="talk":fade_member*=.76
		_place(ob,unit.pos,lift,fade_member,i==0)
		if i==0:
			ob.aura.material_override.set_shader_parameter("tint",Color("fcbd79") if f.dash_left>0. else Color("78fbe2"))
			ob.aura.material_override.set_shader_parameter("alpha",.82)
	var drone_pos=pos+Vector2(height*.49,-height*.03)
	_place(drone,drone_pos,height*(.82+(.0 if f.app.still_idle else .042*sin(phase*2.6)*motion)),.96,true)
	drone.mesh.material_override.render_priority=103
func head(id):
	if beasts.has(id):return screen(beasts[id].ground)-Vector2(0.,screen_size(beasts[id].ground.y-beasts[id].top.y))
	if residents.has(id):return screen(residents[id].ground)-Vector2(0.,screen_size(residents[id].ground.y-residents[id].top.y))
	return screen(atlas.next_id[id].pos-Vector2(0.,18.))
