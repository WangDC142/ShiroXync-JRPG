extends Node3D
## All modules are local-space meshes. No reference artwork or camera-space room UVs.
const KIT=preload("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/academy.scn")
var optics
var hall
var lens=Camera3D.new()
var room_key="school"
var room_w=7.60
var room_d=5.
var rear_depth=5.
var blocks=[]
var displays={}
var hero
var clock=0.
var twilight=0.
var school_materials=[]
var teacher
var last_foot=Vector2.INF
var last_dusk=-1.
var quills
var leaf
var rings
var settings=Vector3.ZERO
var cast_ink=ShaderMaterial.new()
func solid(x,z,w,d):
	blocks.append([x,z,w*.5,d*.5,0.])

func furnish():
	assemble(KIT)
	optics.shader=preload("res://特效/环境特效/school_lens.gdshader")
	optics.set_shader_parameter("room_origin",global_position)
	optics.set_shader_parameter("border",.208)
	# furnish() is the school entry point. The other buildings call assemble() directly.
	var finishes={}
	for part in hall.get_children():
		var kind=2
		if part.name in ["Floor_Oak","Entry_Apron","Threshold"]:kind=1
		elif str(part.name).begins_with("Roof_") or str(part.name).begins_with("Truss_") or str(part.name).begins_with("SideWall_") or str(part.name).begins_with("Rear_") or str(part.name).begins_with("Ceiling_"):kind=3
		for i in part.mesh.get_surface_count():
			var source=part.get_active_material(i)
			var texture=source.get_shader_parameter("paint")
			var key=texture.resource_path.get_file().get_basename()
			if key in ["ivy","lupine"]:continue
			var timber=kind if key in ["cedar","oak"] else 0
			var page=str(part.name).begins_with("Manuscript_") or part.name=="Lectern"
			var floating=part.name=="Floating_Leaf"
			var id=[source,timber,page,floating]
			if not finishes.has(id):
				var m=ShaderMaterial.new()
				m.shader=preload("res://特效/环境特效/school_interior.gdshader")
				for param in ["paint","relief","noise_map","academy_origin","family","weight","grain","dye"]:
					var value=source.get_shader_parameter(param)
					if value!=null:m.set_shader_parameter(param,value)
				m.set_shader_parameter("timber",timber)
				m.set_shader_parameter("dark_oak",key=="oak")
				m.set_shader_parameter("page",page)
				m.set_shader_parameter("leaf_glow",floating)
				var table=hall.get_node("Desk_0").position
				m.set_shader_parameter("left_table",Vector2(table.x,table.z))
				school_materials.append(m)
				finishes[id]=m
			part.set_surface_override_material(i,finishes[id])


func assemble(kit):
	hall=kit.instantiate()
	add_child(hall)
	add_child(lens)
	lens.far=55.
	lens.cull_mask=9
	var glass=MeshInstance3D.new()
	glass.mesh=QuadMesh.new()
	glass.mesh.size=Vector2(2.,2.)
	glass.layers=8
	glass.extra_cull_margin=16384.
	glass.ignore_occlusion_culling=true
	glass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	optics=ShaderMaterial.new()
	optics.shader=preload("res://特效/环境特效/lens.gdshader")
	optics.render_priority=-124
	optics.set_shader_parameter("focus",19.45)
	optics.set_shader_parameter("border",.208)
	glass.material_override=optics
	add_child(glass)
	lens.environment=Environment.new()
	lens.environment.background_mode=Environment.BG_COLOR
	lens.environment.background_color=Color("21131d")
	# The shell is cut open on the game camera only. Inspection cameras can include layer 16.
	var bound={}
	for n in hall.get_children():
		for i in n.mesh.get_surface_count():
			var finish=n.mesh.surface_get_material(i)
			if not bound.has(finish):
				var material=finish.duplicate()
				material.set_shader_parameter("academy_origin",hall.global_position)
				material.set_shader_parameter("hearth",room_key in ["smith","bakery","inn","home"])
				bound[finish]=material
			n.set_surface_override_material(i,bound[finish])
		if n.has_meta("footprint"):
			var size=n.get_meta("footprint")
			solid(n.position.x,n.position.z,size.x,size.y)
			var shade=contact(n.position,size)
			if n.has_meta("foot_angle"):
				shade.position.y=.002
				shade.rotation.y=-n.get_meta("foot_angle")
				shade.mesh.size=Vector2(1.12,1.12)
				shade.material_override.shader=preload("res://特效/环境特效/school_stool_shadow.gdshader")
		if n.name.begins_with("Roof_"):n.layers=16
	install_details()
	solid(0,.20-rear_depth,2.*room_w,.56)
	install_lamps()

func install_details():
	leaf=hall.get_node("Floating_Leaf")
	rings=hall.get_node("Armillary_Rings")
	quills=preload("res://程序/世界/copy_quills.gd").new()
	hall.get_node("Manuscript_3").add_child(quills)
	quills.build()

func install_lamps():
	for x in [-5.55,5.55]:
		var lamp=OmniLight3D.new()
		lamp.position=Vector3(x,4.257,-2.974)
		lamp.light_color=Color("ffb159")
		lamp.omni_range=4.23
		lamp.light_energy=.56
		add_child(lamp)

func contact(p,size):
	var shade=MeshInstance3D.new()
	shade.mesh=PlaneMesh.new()
	shade.mesh.size=size*1.57+Vector2(.42,.39)
	shade.position=Vector3(p.x,.014,p.z)
	shade.material_override=ShaderMaterial.new()
	shade.material_override.shader=preload("res://特效/环境特效/footshade.gdshader")
	shade.material_override.set_shader_parameter("density",.77)
	shade.material_override.render_priority=-11
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shade)
	return shade

func bind_hero():
	var cast=MeshInstance3D.new()
	cast.mesh=QuadMesh.new()
	cast.custom_aabb=AABB(Vector3(-2.,-.2,-2.),Vector3(4.,.4,4.))
	cast_ink.shader=preload("res://特效/环境特效/room_cast.gdshader")
	cast_ink.set_shader_parameter("sheet",hero.cloth["luna"])
	cast_ink.render_priority=-10
	cast.material_override=cast_ink
	cast.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hero.add_child(cast)

func relight(value):
	twilight=value

func tick(dt,app):
	clock+=dt
	var view=Vector3(app.walk_pitch(),app.zoom,lens.get_viewport().get_visible_rect().size.aspect())
	if view!=settings:
		settings=view
		var angle=deg_to_rad(view.x)
		lens.position=Vector3(0.,1.67,(room_d-rear_depth)*.37)+Vector3(0,sin(angle),cos(angle))*(19.+(rear_depth-room_d)*.49)
		lens.rotation.x=-angle
		lens.fov=rad_to_deg(2.*atan(.291*(1.+(view.y-1.)*.16)*maxf(1.,(16./9.)/view.z)))
	optics.set_shader_parameter("focus_strength",Journey.lens*.64)
	animate_details()
	update_cast()

func animate_details():
	var foot=Vector2(hero.position.x,hero.position.z)
	if foot!=last_foot:
		last_foot=foot
		optics.set_shader_parameter("player_foot",foot)
		for m in school_materials:m.set_shader_parameter("traveller",foot)
	if not teacher:teacher=get_node_or_null("Walker_teacher")
	if teacher and last_dusk!=twilight:
		last_dusk=twilight
		teacher.ink.set_shader_parameter("pigment",Color.WHITE.lerp(Color(1.226,1.092,.955),twilight))
		quills.relight(twilight)
	quills.write(clock)
	leaf.position.y=2.31+.098*sin(clock*1.92)
	leaf.rotation.y=.46*sin(clock*1.36)
	rings.rotation.y=.36*sin(clock*.49)

func update_cast():
	cast_ink.set_shader_parameter("frame",hero.ink.get_shader_parameter("frame"))
	cast_ink.set_shader_parameter("throw_dir",Vector2(.69,-.42))
	cast_ink.set_shader_parameter("weight",lerpf(.33,.17,twilight))



