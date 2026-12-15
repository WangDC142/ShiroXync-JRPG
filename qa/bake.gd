extends SceneTree
const Plans=preload("res://game/temple.gd")
func _initialize():
	for id in Plans.FILES.size():
		if "--sanctuary" in OS.get_cmdline_user_args() and id not in [2,3]:continue
		if "--nave" in OS.get_cmdline_user_args() and id!=2:continue
		if "--pine" in OS.get_cmdline_user_args() and id!=3:continue
		if "--mill" in OS.get_cmdline_user_args() and id not in [3,4]:continue
		if "--new" in OS.get_cmdline_user_args() and id in [1,2]:continue
		var root=Plans.new().build(id)
		if id<4:
			var nav=preload("res://game/streets.gd").new()
			nav.bind(root.get_meta("ground"),root.get_meta("walls"));nav.scan()
			root.set_meta("survey",nav.snapshot())
		var model=PackedScene.new()
		if model.pack(root)!=OK:
			printerr("MESH PACK FAILURE ",id);root.free();quit(1);return
		var path="res://sets/"+Plans.FILES[id]+".scn"
		if ResourceSaver.save(model,path,ResourceSaver.FLAG_COMPRESS)!=OK:
			printerr("BAKE FAILURE "+path);quit(1);return
		var loaded=ResourceLoader.load(path,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE).instantiate()
		var tris=0
		for n in loaded.get_children():
			if n is MeshInstance3D and n.mesh is ArrayMesh:
				tris+=int(n.mesh.surface_get_array_index_len(0)/3.)
		print("BAKED ",path," / children ",loaded.get_child_count()," triangles ",tris," lights ",loaded.get_meta("lights")," routes ",loaded.get_meta("ground").size()," objects ",loaded.get_meta("prompts").size())
		assert(tris==root.get_meta("triangles"))
		root.free();loaded.free()
	print("FROSTBELL MODELS VERIFIED")
	quit()
