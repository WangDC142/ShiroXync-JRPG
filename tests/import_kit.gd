extends SceneTree
## Blender's evaluated scene to native Godot meshes. Usage:
## godot --headless --path <project> --script res://tests/import_kit.gd -- <kit.bin>
func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.is_empty() or not FileAccess.file_exists(args[0]):
		printerr("Expected the absolute path to kit.bin");quit(1);return
	var f=FileAccess.open(args[0],FileAccess.READ)
	var all=0
	for j in f.get_32():
		var key=f.get_buffer(f.get_32()).get_string_from_ascii()
		var n=f.get_32();var m=f.get_32()
		var values=f.get_buffer(n*56).to_float32_array()
		var vs=PackedVector3Array();var ns=PackedVector3Array()
		var uv=PackedVector2Array();var channel=PackedVector2Array();var c=PackedColorArray()
		vs.resize(n);ns.resize(n);uv.resize(n);channel.resize(n);c.resize(n)
		for i in n:
			var k=i*14
			vs[i]=Vector3(values[k],values[k+1],values[k+2])
			ns[i]=Vector3(values[k+3],values[k+4],values[k+5])
			uv[i]=Vector2(values[k+6],values[k+7])
			channel[i]=Vector2(values[k+8],values[k+9])
			c[i]=Color(values[k+10],values[k+11],values[k+12],values[k+13])
		var ids=f.get_buffer(m*4).to_int32_array()
		var arr=[];arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX]=vs;arr[Mesh.ARRAY_NORMAL]=ns;arr[Mesh.ARRAY_TEX_UV]=uv;arr[Mesh.ARRAY_TEX_UV2]=channel
		arr[Mesh.ARRAY_INDEX]=ids;arr[Mesh.ARRAY_COLOR]=c
		var mesh=ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr,[],{},0)
		mesh.resource_name=key
		mesh.set_meta("tris",m/3)
		var code=ResourceSaver.save(mesh,"res://art/kits/"+key+".res",ResourceSaver.FLAG_COMPRESS)
		if code!=OK:printerr("Could not save ",key);quit(1);return
		all+=m/3;print("IMPORTED ",key," triangles=",m/3," bounds=",mesh.get_aabb())
	assert(f.get_position()==f.get_length())
	print("KIT READY tris=",all);quit()
