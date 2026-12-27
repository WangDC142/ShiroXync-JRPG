extends SceneTree
func _initialize():
	var path="res://制作源/academy/herbarium/"
	var hall=load("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/herbal.scn").instantiate()
	var f=FileAccess.open(path+"herbal.meshbin",FileAccess.READ)
	var mat=ShaderMaterial.new()
	mat.shader=load("res://特效/环境特效/herbal_blender.gdshader")
	mat.set_shader_parameter("paint",load("res://地图/公共资源/贴图/木材/oak.png"))
	var tris=0
	var names=JSON.parse_string(FileAccess.get_file_as_string(path+"herbal.json"))
	assert(names.size()==37)
	for key in names:
		var obj=hall.get_node(key)
		var n=f.get_32()
		var k=f.get_32()
		var a=[]
		a.resize(Mesh.ARRAY_MAX)
		a[0]=f.get_buffer(12*n).to_vector3_array()
		a[1]=f.get_buffer(12*n).to_vector3_array()
		a[4]=f.get_buffer(8*n).to_vector2_array()
		a[3]=f.get_buffer(16*n).to_color_array()
		a[5]=f.get_buffer(8*n).to_vector2_array()
		a[Mesh.ARRAY_INDEX]=f.get_buffer(4*k).to_int32_array()
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
		mesh.surface_set_name(0,"Herbarium")
		mesh.surface_set_material(0,mat)
		obj.mesh=mesh
		tris+=k/3
	assert(f.get_position()==f.get_length())
	# Seat the top of the two pendant sockets just under the pitched soffit.
	for key in ["Lantern_LFront","Lantern_RFront"]:
		var lamp=hall.get_node(key)
		var src=lamp.mesh
		var mesh=ArrayMesh.new()
		for i in src.get_surface_count():
			var a=src.surface_get_arrays(i)
			if src.surface_get_name(i)=="oak":
				var v=a[0]
				for j in v.size():
					v[j].y=minf(v[j].y,8.22-.34*absf(lamp.position.x+v[j].x)-lamp.position.y-.002)
				a[0]=v
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			mesh.surface_set_name(i,src.surface_get_name(i))
			mesh.surface_set_material(i,src.surface_get_material(i))
		lamp.mesh=mesh
	var scene=PackedScene.new()
	assert(scene.pack(hall)==OK)
	var err=ResourceSaver.save(scene,"res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/herbal.scn",ResourceSaver.FLAG_COMPRESS)
	print(names.size()," Blender sockets, triangles ",tris," save ",err)
	hall.free();quit(err)
