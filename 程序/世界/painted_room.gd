extends Node3D
## Stage coordinates are in metres. Layout points use a 560 × 315 design grid.
## Cast rays through painted furniture to register the floor, masks and walking bounds.
const PITCH=24.5
const DIST=22.
const TARGET=Vector3(0.,1.42,0.)
const FOCAL=500.
const ROOM_ART="res://地图/风铃渡/风铃渡城镇/贴图/室内/"
const PROP_SHEETS={
	"home":["furniture"],"loft":["furniture"],"inn":["furniture"],
	"mill":["workshop"],"smith":["workshop"],"bakery":["workshop"],
	"herbal":["workshop","tabby"]
}
# Keep requests scoped to a single door animation. Nothing holds previous rooms in VRAM.
static func prepare(id):
	if id=="school":return []
	var pending=[]
	var names=[id]
	names.append_array(PROP_SHEETS.get(id,[]))
	for sheet in names:
		var path=ROOM_ART+sheet+".png"
		if ResourceLoader.load_threaded_request(path,"Texture2D")==OK:pending.append(path)
	return pending

static func collect(pending):
	var sheets={}
	for path in pending:
		var texture=ResourceLoader.load_threaded_get(path)
		if texture:sheets[path.get_file().get_basename()]=texture
	pending.clear()
	return sheets

var artwork={}
func sheet_texture(key):
	if artwork.has(key):return artwork[key]
	return load(ROOM_ART+key+".png")

var room_w=8.74
var room_d=7.4
var blocks=[]
var hero
var cast_ink=ShaderMaterial.new()
var lens=Camera3D.new()
var ink=ShaderMaterial.new()
var clock=0.
var twilight=0.
var view_settings=Vector3.ZERO
var axis=Vector3(0,sin(deg_to_rad(PITCH)),cos(deg_to_rad(PITCH)))
var eye=TARGET+DIST*axis
var room_key=""
var dust=ShaderMaterial.new()
var bulbs=[]
var drive
var chime
var waterwheel
var spray
var vapour=[]
var displays={}
var front_materials=[]
var host=Vector2(0.,-3.)
var service=Vector2.ZERO

func ray(x,y):
	return Vector3((x-280.)/FOCAL,0.,0.)+Vector3(0.,axis.z,-axis.y)*((157.5-y)/FOCAL)-axis

func ground(x,y):
	var v=ray(x,y)
	var p=eye-v*eye.y/v.y
	return Vector2(p.x,p.z)

func solid(x,z,w,d):
	blocks.append([x,z,w*.5,d*.5,0.])

func barrier(left,top,right,bottom):
	var a=ground(left,top)
	var b=ground(right,bottom)
	var mid=(a+b)*.5
	solid(mid.x,mid.y,absf(b.x-a.x),absf(b.y-a.y))

func surface(points):
	var mesh=ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(1,points.size()-1):
		for k in [0,i,i+1]:mesh.surface_add_vertex(points[k])
	mesh.surface_end()
	var panel=MeshInstance3D.new()
	panel.mesh=mesh
	panel.material_override=ink
	panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(panel)

func cutout(row,outline):
	var z=ground(280,row).y
	var points=[]
	for i in range(0,outline.size(),2):
		var v=ray(outline[i],outline[i+1])
		points.append(eye+v*((z-eye.z)/v.z))
	surface(points)

func furnish(id,prepared={}):
	artwork=prepared
	room_key=id
	add_child(lens)
	lens.far=58.
	lens.cull_mask=1
	lens.environment=Environment.new()
	lens.environment.background_mode=Environment.BG_COLOR
	lens.environment.background_color=Color("110c13")
	ink.shader=preload("res://特效/环境特效/painted_room.gdshader")
	ink.set_shader_parameter("paint",sheet_texture(id))
	ink.set_shader_parameter("mill",id=="mill")
	ink.set_shader_parameter("casement",id=="home")
	ink.set_shader_parameter("flames",id in ["inn","smith","bakery","home","herbal"])
	# The floor receives contact shadows. Upright slices independently hide passing actors.
	surface([Vector3(-24,-.012,-9),Vector3(24,-.012,-9),Vector3(24,-.012,10),Vector3(-24,-.012,10)])
	surface([Vector3(-24,-.012,-9),Vector3(24,-.012,-9),Vector3(24,18,-9),Vector3(-24,18,-9)])
	layout(id)
	artwork.clear()
	relight(1. if Journey.dusk else 0.)
	dust.shader=preload("res://特效/环境特效/room_dust.gdshader")
	var rng=RandomNumberGenerator.new()
	rng.seed=8117
	var cloud=MultiMeshInstance3D.new()
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=QuadMesh.new()
	batch.instance_count=14 if Journey.lite else 38
	for i in batch.instance_count:
		var extent=rng.randf_range(.018,.048)
		var pos=Vector3(rng.randf_range(-7.6,7.6),rng.randf_range(.3,5.6),rng.randf_range(-6.1,5.2))
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*extent),pos))
		batch.set_instance_custom_data(i,Color(.31+.024*(i%7),fmod(float(i)*2.399,TAU),extent,1.))
	cloud.multimesh=batch
	cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cloud.material_override=dust
	add_child(cloud)

func bind_hero():
	hero.ink.set_shader_parameter("floor_light",ink.get_shader_parameter("paint"))
	var cast=MeshInstance3D.new()
	cast.mesh=QuadMesh.new()
	cast.custom_aabb=AABB(Vector3(-2.,-.2,-2.),Vector3(4.,.4,4.))
	cast_ink.shader=preload("res://特效/环境特效/room_cast.gdshader")
	cast_ink.set_shader_parameter("sheet",hero.cloth["luna"])
	cast_ink.render_priority=-10
	cast.material_override=cast_ink
	cast.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hero.add_child(cast)

func shadow(at,w,d,density):
	var shade=MeshInstance3D.new()
	shade.mesh=PlaneMesh.new()
	shade.mesh.size=Vector2(w,d)
	shade.position=Vector3(at.x,.012,at.y)
	shade.material_override=ShaderMaterial.new()
	shade.material_override.shader=preload("res://特效/环境特效/footshade.gdshader")
	shade.material_override.set_shader_parameter("density",density)
	shade.material_override.render_priority=-11
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)

func prop(action,sheet,crop,x,z,w,d):
	displays[action]=Rect2(x-w*.45,z-d*.5,w*.9,d)
	var sprite=MeshInstance3D.new()
	var texture=sheet_texture(sheet)
	var h=w*crop.w/crop.z*.81
	sprite.mesh=QuadMesh.new()
	sprite.mesh.size=Vector2(w,h)
	sprite.material_override=ShaderMaterial.new()
	sprite.material_override.shader=preload("res://特效/环境特效/room_prop.gdshader")
	sprite.material_override.set_shader_parameter("atlas",texture)
	sprite.material_override.set_shader_parameter("region",crop/Vector4(texture.get_width(),texture.get_height(),texture.get_width(),texture.get_height()))
	front_materials.append(sprite.material_override)
	sprite.rotation.x=-.26
	sprite.position=Vector3(x,h*.484,z+d*.32-h*.129)
	sprite.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	solid(x,z,w*.9,d)
	shadow(Vector2(x,z),w*1.32,d*1.68,.81)
	shadow(Vector2(x+.27,z+.16),w*1.59,d*2.17,.33)

# Coordinates refer to the smaller lights at the near edge of each painted set.
const LANTERNS={
	"herbal":[Vector4(46,178,35,43),Vector4(435,138,33,47)],
	"inn":[Vector4(17,145,48,76),Vector4(541,144,48,76)],
	"smith":[Vector4(55,211,42,46),Vector4(524,216,42,46)],
	"home":[Vector4(31,259,49,55),Vector4(537,260,49,55)],
	"loft":[Vector4(508,264,31,30),Vector4(153,67,35,57)],
	"bakery":[Vector4(191,75,42,45),Vector4(333,75,40,53)],
	"mill":[Vector4(206,64,37,46),Vector4(358,64,37,46)]
}
const SUNBEAMS={
	"herbal":Vector4(64,99,122,155),
	"inn":Vector4(46,119,133,139),
	"mill":Vector4(125,76,97,134),
	"smith":Vector4(490,84,-127,163),
	"home":Vector4(268,68,34,126),
	"loft":Vector4(257,50,-106,174),
	"bakery":Vector4(54,103,122,157)
}
func lighting(a,b,c,d):
	ink.set_shader_parameter("sunbeam",SUNBEAMS.get(room_key,Vector4.ZERO))
	var extra=LANTERNS.get(room_key,[Vector4.ZERO,Vector4.ZERO])
	bulbs=[a,b,c,extra[0],extra[1]]
	ink.set_shader_parameter("near_a",extra[0])
	ink.set_shader_parameter("near_b",extra[1])
	ink.set_shader_parameter("loft",room_key=="loft")
	ink.set_shader_parameter("hearth",a)
	ink.set_shader_parameter("lamp_a",b)
	ink.set_shader_parameter("lamp_b",c)
	ink.set_shader_parameter("window_area",d)

func relight(value):
	twilight=value
	if chime:chime.relight(value)
	ink.set_shader_parameter("dusk",value)

func tick(dt,app):
	clock+=dt
	for i in vapour.size():vapour[i].set_shader_parameter("age",clock+2.75*i)
	if chime:chime.step(dt,clock)
	if drive:
		var turn=fmod(clock*.43,TAU)
		drive.wheel.rotation.z=turn
		waterwheel.wheel.rotation.z=turn
		spray.set_shader_parameter("flow",clock)
	var size=lens.get_viewport().get_visible_rect().size
	var settings=Vector3(app.walk_pitch(),app.zoom,size.aspect())
	if settings!=view_settings:
		view_settings=settings
		# Constrain the change in perspective to the painted set's overscan.
		var delta=deg_to_rad(settings.x-PITCH)
		rotation.x=-delta*.88
		lens.position=TARGET+axis.rotated(Vector3.RIGHT,-delta*.12)*DIST
		lens.rotation.x=-deg_to_rad(PITCH)-delta*.12
		var zoom=.968+(settings.y-1.)*.076
		lens.fov=rad_to_deg(2.*atan(.315*zoom*maxf(1.,(16./9.)/settings.z)))
	ink.set_shader_parameter("near_blur",2.27*Journey.lens)
	ink.set_shader_parameter("time_s",clock)
	if hero:ink.set_shader_parameter("exit_glow",smoothstep(4.5,6.65,hero.position.z)*(1.-smoothstep(.95,2.15,absf(hero.position.x))))
	if hero:
		var head=hero.to_global(Vector3(0.,1.22,-.25))
		for mat in front_materials:mat.set_shader_parameter("head_world",head)
		var foot=hero.position-eye
		var depth=-foot.dot(axis)
		var p=Vector2(280.,157.5)+Vector2(foot.x,-foot.y*axis.z+foot.z*axis.y)*FOCAL/depth
		var energy=0.
		for b in bulbs:
			if b.z>0.:
				var v=(p-Vector2(b.x,b.y))/Vector2(b.z,b.w)
				energy+=exp(-v.length_squared()*.62)
		var amber=clampf(energy,0.,1.)
		var lateral=clampf(-foot.x/6.,-1.,1.)
		hero.ink.set_shader_parameter("floor_projection",Vector4(p.x/560.,p.y/315.,FOCAL/depth,lateral))
		cast_ink.set_shader_parameter("frame",hero.ink.get_shader_parameter("frame"))
		cast_ink.set_shader_parameter("throw_dir",Vector2(.76*lateral+.14,.76+.24*amber))
		cast_ink.set_shader_parameter("weight",lerpf(.285,.19,twilight)+.12*amber)
		var fill=Color(1.,.975,.956).lerp(Color(.86,.9,.99),twilight)
		hero.ink.set_shader_parameter("pigment",fill.lerp(Color(1.19,1.02,.86),amber))
		hero.shade.material_override.set_shader_parameter("density",.71+.17*amber)
	dust.set_shader_parameter("elapsed",clock)

func counter(x,y,left,top,right,bottom):
	host=ground(x,y)
	service=ground(x,bottom+5.)
	cutout(bottom-1.,[left,top,right,top,right,bottom,left,bottom])

func race():
	waterwheel=preload("res://程序/世界/mill_drive.gd").new()
	add_child(waterwheel)
	waterwheel.position=eye+ray(149.5,110.2)*24.
	waterwheel.rotation.x=-deg_to_rad(PITCH)
	waterwheel.rotate_object_local(Vector3.UP,1.447)
	waterwheel.paddles()
	var n=MeshInstance3D.new()
	n.mesh=QuadMesh.new()
	n.mesh.size=Vector2(1.29,2.87)
	n.position=eye+ray(139.9,118.9)*21.35
	n.rotation.x=-deg_to_rad(PITCH)
	spray=ShaderMaterial.new()
	spray.shader=preload("res://特效/环境特效/mill_spray.gdshader")
	n.material_override=spray
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func steam(x,y,w,h,amount,depth=23.):
	# Bind the bottom of the plume to the rim of the pot or cup.
	var mist=MeshInstance3D.new()
	mist.mesh=QuadMesh.new()
	mist.mesh.size=Vector2(w,h)*depth/FOCAL
	mist.position=eye+ray(x,y-h*.5)*depth
	mist.rotation.x=-deg_to_rad(PITCH)
	var plume=ShaderMaterial.new()
	plume.shader=preload("res://特效/环境特效/room_steam.gdshader")
	plume.set_shader_parameter("density",amount)
	mist.material_override=plume
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	vapour.append(plume)
	add_child(mist)

func layout(id):
	# Taper the navigable apron between the two near cabinets.
	for side in [-1.,1.]:
		solid(side*8.8,5.22,3.62,1.55)
		solid(side*8.34,6.74,4.34,1.7)
		solid(side*8.89,3.94,2.48,1.15)
		solid(side*9.5,-6.6,4.36,2.31)
	match id:
		"loft":
			prop("chair","furniture",Vector4(641,46,599,572),-4.62,3.2,2.53,1.86)
			lighting(Vector4(198,112,42,36),Vector4(44,221,74,70),Vector4(512,220,69,84),Vector4(282,71,65,63))
			barrier(0,114,560,143)
			barrier(78,129,187,165)
			barrier(224,132,327,151)
			barrier(437,216,560,315)
			solid(6.64,5.56,2.45,2.99)
			displays["down"]=Rect2(5.84,3.02,2.33,4.27)
			barrier(0,242,105,315)
			cutout(163,[110,127,159,110,186,113,182,146,166,165,111,165])
			cutout(266,[443,217,512,202,558,251,558,313,484,304,443,259])
		"herbal":
			steam(396.,114.,19.,24.,.32)
			prop("cat","tabby",Vector4(201,91,836,1096),-3.98,-3.46,1.27,.76)
			prop("herb","workshop",Vector4(631,26,617,575),-4.85,1.76,2.72,1.44)
			lighting(Vector4(396,119,31,34),Vector4(278,49,56,98),Vector4(435,145,73,62),Vector4(197,115,55,43))
			barrier(0,112,560,151)
			barrier(360,142,560,166)
			barrier(0,142,216,158)
			counter(317,144,288,132,361,153)
		"bakery":
			steam(353.,114.,22.,18.,.3)
			steam(166.8,193.3,18.,16.,.23,18.8)
			prop("pie","workshop",Vector4(13,23,601,573),-4.48,2.58,3.04,1.62)
			lighting(Vector4(372,112,52,41),Vector4(104,54,70,93),Vector4(455,54,70,93),Vector4(189,99,51,48))
			barrier(0,111,560,151)
			barrier(0,136,165,162)
			barrier(373,136,560,162)
			counter(281,139,242,125,314,149)
		"mill":
			drive=preload("res://程序/世界/mill_drive.gd").new()
			add_child(drive)
			drive.position=eye+ray(214.9,110.8)*24.
			drive.rotation=Vector3(-deg_to_rad(PITCH),0.,0.)
			drive.rotate_object_local(Vector3.UP,1.175)
			drive.build()
			race()
			prop("flour","workshop",Vector4(10,634,610,600),4.6,2.04,2.81,1.64)
			lighting(Vector4.ZERO,Vector4(178,55,60,60),Vector4(390,55,59,65),Vector4(144,123,43,46))
			barrier(0,103,560,154)
			barrier(0,139,163,173)
			barrier(390,145,560,173)
		"inn":
			steam(411.6,191.4,9.,14.,.38,18.7)
			steam(419.5,192.6,8.,12.,.31,18.7)
			prop("dining","furniture",Vector4(9,12,598,614),4.76,3.13,3.09,2.12)
			lighting(Vector4(166,138,43,41),Vector4(188,57,63,73),Vector4(387,57,63,73),Vector4(96,117,51,66))
			barrier(0,112,560,155)
			barrier(374,139,560,172)
			barrier(88,169,184,203)
			cutout(198,[98,177,120,165,168,165,186,183,182,199,105,205])
			counter(290,147,234,136,330,155)
		"smith":
			prop("anvil","workshop",Vector4(657,665,580,556),-4.45,2.02,2.18,1.39)
			lighting(Vector4(179,123,47,41),Vector4(149,52,50,81),Vector4(413,52,50,81),Vector4(368,102,46,51))
			barrier(0,113,560,153)
			barrier(0,137,217,166)
			barrier(343,138,560,162)
			counter(290,143,238,130,327,152)
		"home":
			chime=preload("res://程序/世界/room_chime.gd").new()
			add_child(chime)
			chime.build(self)
			steam(126.,110.,16.,25.,.27)
			steam(194.,138.,9.,14.,.22)
			prop("boots","furniture",Vector4(656,736,591,491),4.9,4.12,2.19,1.35)
			# The boots lie in front of the left half. The satchel rests on the right.
			displays["pack"]=Rect2(4.97,3.47,.92,1.14)
			displays["boots"]=Rect2(3.91,3.86,1.04,.94)
			lighting(Vector4(126,123,50,45),Vector4(50,69,72,90),Vector4(508,69,72,90),Vector4(277,98,67,44))
			barrier(155,135,232,173)
			cutout(166,[154,132,231,132,232,170,158,175])
			barrier(319,131,385,161)
			cutout(157,[320,130,342,111,370,111,386,151,383,162,320,160])
			barrier(389,124,472,155)
			barrier(0,123,157,158)
			barrier(156,120,390,140)
			barrier(460,121,560,173)
		_:
			lighting(Vector4.ZERO,Vector4(66,79,72,85),Vector4(492,85,76,85),Vector4.ZERO)

