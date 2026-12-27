extends RefCounted
## 风铃渡室外对照。使用场景实例材质，石板路使用原图及原法线，独立切换表面去斑。
const OUTPUT="res://地图/风铃渡/风铃渡城镇/贴图/32色/"
const SOURCE="res://地图/公共资源/贴图/"
const SLOTS=["paint","grass","outbound","surface","oak"]
var clean_road=true
var stable_paving=true
var roads=[]
var bindings=[]
var enabled=false

static func sources(mat):
	var slots={}
	if mat is ShaderMaterial:
		for key in SLOTS:
			var tex=mat.get_shader_parameter(key)
			if tex is Texture2D and tex.resource_path.begins_with(SOURCE):
				slots[key]=tex
	elif mat is StandardMaterial3D:
		for key in ["albedo_texture","emission_texture"]:
			var tex=mat.get(key)
			if tex is Texture2D and tex.resource_path.begins_with(SOURCE):
				slots[key]=tex
	return slots

static func target(tex):
	return OUTPUT+tex.resource_path.get_file().get_basename()+".res"

func mount(app):
	var local={}
	var variants={}
	for branch in [app.scenery,app.town]:
		for node in branch.find_children("*","MeshInstance3D",true,false):
			if not node.mesh:continue
			for i in node.mesh.get_surface_count():
				var mat=node.get_active_material(i)
				if not mat:continue
				if not local.has(mat):
					var slots=sources(mat)
					var use=mat
					if not slots.is_empty() and not mat.resource_path.is_empty():
						use=mat.duplicate()
					local[mat]=use
					for key in slots:
						var tex=slots[key]
						if not variants.has(tex):
							var path=target(tex)
							if not ResourceLoader.exists(path):
								push_warning("缺少风铃渡试点贴图 "+path)
								continue
							variants[tex]=load(path)
						bindings.append([use,key,tex,variants[tex]])
						if key=="paint" and tex.resource_path.ends_with("/setts.png"):
							roads.append(use)
				if local[mat]!=mat:
					if node.material_override:node.material_override=local[mat]
					else:node.set_surface_override_material(i,local[mat])
	set_enabled(false)

func set_enabled(value:bool):
	enabled=value
	for entry in bindings:
		var tex=entry[3 if value else 2]
		if entry[0] is ShaderMaterial:entry[0].set_shader_parameter(entry[1],tex)
		else:entry[0].set(entry[1],tex)

	apply_road()

func apply_road():
	for mat in roads:
		mat.set_shader_parameter("stable_paving",clean_road and stable_paving)
		mat.set_shader_parameter("soften_flecks",clean_road)
