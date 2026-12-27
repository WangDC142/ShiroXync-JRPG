extends SceneTree
# Reads the same Batch.write layout as 制作源/forge/assemble.gd.
func _initialize():
	var folder=OS.get_environment("OUT_DIR")
	var file=FileAccess.open(folder.path_join("modules.bin"),FileAccess.READ)
	var records=JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("modules.json")))
	var hall=load("res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/herbal.scn").instantiate()
	var craft=ShaderMaterial.new()
	craft.shader=load("res://特效/环境特效/herbal_craft.gdshader")
	craft.set_shader_parameter("paint",load("res://地图/公共资源/贴图/木材/oak.png"))
	var tris=0
	for e in records:
		var obj=hall.get_node(e.name)
		assert(obj.position.distance_to(Vector3(e.pos[0],e.pos[1],e.pos[2]))<.001)
		var mesh=ArrayMesh.new()
		for key in e.materials:
			var n=file.get_32()
			var k=file.get_32()
			var a=[]
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX]=file.get_buffer(n*12).to_vector3_array()
			a[Mesh.ARRAY_NORMAL]=file.get_buffer(n*12).to_vector3_array()
			a[Mesh.ARRAY_TANGENT]=file.get_buffer(n*16).to_float32_array()
			a[Mesh.ARRAY_TEX_UV]=file.get_buffer(n*8).to_vector2_array()
			a[Mesh.ARRAY_COLOR]=file.get_buffer(n*16).to_color_array()
			a[Mesh.ARRAY_TEX_UV2]=file.get_buffer(n*8).to_vector2_array()
			a[Mesh.ARRAY_INDEX]=file.get_buffer(k*4).to_int32_array()
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			var id=mesh.get_surface_count()-1
			mesh.surface_set_name(id,key)
			mesh.surface_set_material(id,craft)
			tris+=int(k/3.)
		obj.mesh=mesh
	assert(file.get_position()==file.get_length())
	# Keep existing collisions, transforms, script hooks and untouched surfaces.
	for obj in hall.get_children():
		if obj.name in ["Tabby","Botanical_Oculus","Runner"]:continue
		var src=obj.mesh
		if src.surface_get_material(0)==craft:continue
		var mesh=ArrayMesh.new()
		for i in src.get_surface_count():
			var key=src.surface_get_name(i)
			var a=src.surface_get_arrays(i)
			var scale={"oak":2.15,"cedar":2.15,"lime":2.6,"granite":168./75.5}.get(key,0.)
			if scale>0.:
				var uv=a[Mesh.ARRAY_TEX_UV]
				var t=a[Mesh.ARRAY_TANGENT]
				for k in uv.size():
					var n=a[Mesh.ARRAY_NORMAL][k].normalized()
					var axis=Vector3(t[4*k],t[4*k+1],t[4*k+2])
					if axis.length()<.4 or absf(n.dot(axis))>.95:axis=Vector3.RIGHT if absf(n.x)<.95 else Vector3.UP
					var v=n.cross(axis).normalized()
					var u=v.cross(n)
					var pt=a[Mesh.ARRAY_VERTEX][k]
					uv[k]=Vector2(pt.dot(u),pt.dot(v))/scale+Vector2(.217,.33)
					t[4*k]=u.x;t[4*k+1]=u.y;t[4*k+2]=u.z;t[4*k+3]=1.
				a[Mesh.ARRAY_TEX_UV]=uv
				a[Mesh.ARRAY_TANGENT]=t
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
			mesh.surface_set_name(i,key)
			mesh.surface_set_material(i,src.surface_get_material(i))
		obj.mesh=mesh
	var scene=PackedScene.new()
	assert(scene.pack(hall)==OK)
	var err=ResourceSaver.save(scene,"res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/herbal.scn",ResourceSaver.FLAG_COMPRESS)
	print("herbal modules ",records.size()," triangles ",tris," save ",err)
	hall.free();quit(err)
