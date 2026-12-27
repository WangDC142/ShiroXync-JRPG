extends Node3D
## Fixed terrain and two independent walk levels. Lighting is evaluated on the
## world grid. The full height field also supplies the visible surface.
@onready var land:Terrain3D=$Limestone/Terrain3D
var textures={}
const ART="res://地图/幽邃地窟/探索场景/美术/"
const LIGHT=preload("res://地图/幽邃地窟/探索场景/地形/grotto_light.gdshaderinc")
const STONE=preload("res://地图/幽邃地窟/探索场景/地形/grotto_surface.gdshaderinc")
const RELICS=preload("res://地图/幽邃地窟/探索场景/美术/vestiges.glb")
const METAL=preload("res://地图/幽邃地窟/探索场景/地形/votive.gdshader")
const PAINT={"vigil_map":"vigils","strata_map":"strata","stone_normal":"flagstone_n","cliff_normal":"phyllite_n","step_normal":"ashlar_n","metal_normal":"bronze_n"}
func _ready():
	land.clipmap_target=$Center
	land.mesh_size=256
	land.mesh_lods=3
	land.show_checkered=false
	# Terrain3D's grey debug fragment is the injection point for our layered
	# material. Keep the native grid, sampling, LOD and height-field shader.
	land.show_grey=true
	if DisplayServer.get_name()=="headless":return
	for key in ["phyllite","dripstone","silt","flagstone","ashlar","lichen","bronze","timber","brocade"]+PAINT.keys():
		textures[key]=load(ART+str(PAINT.get(key,key))+".png")
	var rid=land.material.get_shader_rid()
	var code=RenderingServer.shader_get_code(rid)
	if not code.contains("void fragment() {") or not code.contains("ALBEDO = vec3(0.2);"):
		push_error("Hollow: Terrain3D material template changed")
		return
	# Only replace the debug colour. Terrain3D owns the entire vertex pass.
	code=code.replace("void fragment() {",LIGHT.code+"\n"+STONE.code+"\nvoid fragment() {")
	code=code.replace("ALBEDO = vec3(0.2);","""
	vec3 hollow_base;vec3 hollow_light;vec3 hollow_n;float hollow_rough;
	float hollow_shade=mix(.24,1.,smoothstep(.055,.94,color_map.r))*color_map.g;
	stone_surface(v_vertex,normalize(w_normal),0.,0.,hollow_shade,hollow_base,hollow_light,hollow_n,hollow_rough);
	ALBEDO=hollow_base;
	EMISSION=hollow_light*color_map.g;
	NORMAL=mat3(VIEW_MATRIX)*hollow_n;
	ROUGHNESS=hollow_rough;
	SPECULAR=.21;
	NORMAL_MAP=vec3(.5,.5,1.);
	NORMAL_MAP_DEPTH=0.;
	""")
	RenderingServer.shader_set_code(rid,code)
	var surface=land.material.get_material_rid()
	var mat=$Formations.material_override
	for key in textures:
		if key in ["bronze","timber","brocade","metal_normal"]:continue
		RenderingServer.material_set_param(surface,key,textures[key].get_rid())
		mat.set_shader_parameter(key,textures[key])
	$Vaults.material_override=mat
	_install_relics()
	preload("res://地图/幽邃地窟/探索场景/地形/backwall.gd").make(self,textures)

func _install_relics():
	var source=RELICS.instantiate()
	var material=ShaderMaterial.new()
	material.shader=METAL
	for key in ["vigil_map","ashlar","timber","bronze","brocade","phyllite","lichen","metal_normal"]:
		material.set_shader_parameter(key,textures[key])
	var batches={}
	var pieces=JSON.parse_string(FileAccess.get_file_as_string("res://地图/幽邃地窟/探索场景/场景配置/vestiges.json"))
	for row in pieces:
		var id=str(row[0])
		if not batches.has(id):batches[id]=[]
		batches[id].append(Transform3D(Basis(Vector3.UP,row[4])*Basis.from_scale(Vector3(row[5],row[6],row[7])),Vector3(row[1],row[2],row[3])))
	var display=Node3D.new()
	display.name="BellSanctuary"
	add_child(display)
	for id in batches:
		var mesh_node=source.find_child(id,true,false)
		if not mesh_node is MeshInstance3D:
			push_error("Missing relic mesh "+id)
			continue
		var group=MultiMeshInstance3D.new()
		group.name=id
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=mesh_node.mesh
		mm.instance_count=batches[id].size()
		var casts=id in ["Monolith","Lantern","Lintel","Reliquary","Beacon","Fetters"] or id.begins_with("Shard")
		for i in mm.instance_count:
			var xf=batches[id][i]*mesh_node.transform
			mm.set_instance_transform(i,xf)
		group.multimesh=mm
		group.layers=8
		group.material_override=material
		if not casts:group.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		display.add_child(group)
	source.free()
	_install_air(pieces)

func _install_air(pieces):
	var rng=RandomNumberGenerator.new()
	rng.seed=91773
	var sites=[]
	# Set the fog in the bowls and shafts, below the upper deck.
	for row in [[42.,-2.1,53.],[48.,-3.1,43.],[54.,-4.2,40.],[71.,-6.5,50.],
			[74.,-6.8,57.],[61.,-4.2,42.],[50.,-1.5,66.],[39.,-2.6,60.],
			[62.,-7.15,18.],[56.,-7.1,20.],[70.,-7.1,19.],[104.,-9.35,76.],
			[93.,-4.65,61.],[43.,1.2,61.],[62.,-2.8,48.],[68.,.9,62.]]:
		for i in 3:
			sites.append([Vector3(row[0]+rng.randf_range(-3.,3.),row[1]+rng.randf_range(.25,1.21),row[2]+rng.randf_range(-1.,1.)),.0])
	for row in pieces:
		var pos=Vector3(row[1],row[2],row[3])
		if row[0]=="Lantern" or row[0]=="Beacon":
			var height=1.64 if row[0]=="Lantern" else 1.08
			sites.append([pos+Vector3.UP*height*row[6],1.])
		elif str(row[0]).begins_with("Shard") or row[0]=="Reliquary":
			var bell=row[0]=="Reliquary"
			for i in (38 if bell else 6):
				var point=Vector3(rng.randf_range(-1.,1.),rng.randf_range(.17,2.),rng.randf_range(-.55,1.))
				if bell:point=point*Vector3(4.1,1.75,2.)+Vector3.BACK*1.7
				sites.append([pos+point,.5])
	var batch=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=QuadMesh.new()
	batch.mesh.size=Vector2.ONE
	batch.instance_count=sites.size()
	for i in sites.size():
		batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,sites[i][0]))
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),sites[i][1]))
	var air=MultiMeshInstance3D.new()
	air.name="BellMist"
	air.multimesh=batch
	air.layers=8
	air.extra_cull_margin=9.
	air.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var veil=ShaderMaterial.new()
	veil.shader=preload("res://地图/幽邃地窟/探索场景/地形/breath.gdshader")
	veil.set_shader_parameter("flecks",textures.silt)
	veil.render_priority=-62
	air.material_override=veil
	add_child(air)

func follow(_center,_cam,weather,focal):
	var env=weather.sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("859acc")
	env.ambient_light_energy=.42
	env.background_color=Color("111f31")
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_density=.90
	env.fog_light_color=Color("102538")
	env.fog_depth_begin=focal+2.6
	env.fog_depth_end=focal+48.
	env.fog_depth_curve=1.05
	weather.sun.light_color=Color("a9d9ec")
	weather.sun.light_energy=.61
	weather.sun.rotation_degrees=Vector3(-58,-49,0)
	weather.lens.set_shader_parameter("focus_strength",weather.focus_ratio*.64)

