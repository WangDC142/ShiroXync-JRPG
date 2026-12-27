extends SceneTree
# Reads the same Batch.write layout as 制作源/forge/assemble.gd.
func _initialize():
	var folder=OS.get_environment("OUT_DIR")
	var file=FileAccess.open(folder.path_join("modules.bin"),FileAccess.READ)
	var records=JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("modules.json")))
	var hall=Node3D.new()
	hall.name="Academy"
	var materials={}
	var tris=0
	for e in records:
		var mesh=ArrayMesh.new()
		var obj=MeshInstance3D.new()
		obj.name=e.name
		obj.position=Vector3(e.pos[0],e.pos[1],e.pos[2])
		if e.hit!=null:obj.set_meta("footprint",Vector2(e.hit[0],e.hit[1]))
		if e.has("foot_angle"):obj.set_meta("foot_angle",e.foot_angle)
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
			if not materials.has(key):
				var m=load(preload("res://程序/系统/资源路径.gd").surface(key+".tres")).duplicate()
				m.resource_name="Academy_"+key
				m.set_shader_parameter("academy",true)
				materials[key]=m
			mesh.surface_set_material(id,materials[key])
			tris+=int(k/3.)
		obj.mesh=mesh
		obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
		if e.name.begins_with("Roof_") or e.name.begins_with("SideWall_") or e.name=="Rear_Wall" or "Window" in e.name or e.name.begins_with("Ceiling_") or e.name=="Rear_Gable":
			obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		hall.add_child(obj)
		obj.owner=hall
	assert(file.get_position()==file.get_length())
	var scene=PackedScene.new()
	assert(scene.pack(hall)==OK)
	var kit=OS.get_environment("KIT_NAME")
	if kit.is_empty():kit="academy"
	var err=ResourceSaver.save(scene,"res://地图/风铃渡/风铃渡城镇/建模/房屋/室内/"+kit+".scn",ResourceSaver.FLAG_COMPRESS)
	print("ACADEMY ",hall.get_child_count()," modules, ",tris," triangles, ",materials.size()," shared finishes. save=",err)
	hall.free()
	quit(err)
