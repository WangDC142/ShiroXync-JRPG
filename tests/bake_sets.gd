extends SceneTree
## Run this generator after adjusting field/*.gd model dimensions or paint.
## The game can also build all districts in memory with -- --live-sets.
const Atlas=preload("res://scripts/field/atlas.gd")
const Sets=preload("res://scripts/field/district_sets.gd")
func _initialize():
	var out_dir=ProjectSettings.globalize_path("res://sets")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var total_tris=0;var total_bodies=0;var total_live=0
	for i in Atlas.FILES.size():
		var a=Atlas.new();a.setup(i)
		var built=Sets.new().build(a)
		var file="res://sets/"+Atlas.FILES[i]+".scn"
		var packed=PackedScene.new()
		var ok=packed.pack(built)
		if ok==OK:ok=ResourceSaver.save(packed,file,ResourceSaver.FLAG_COMPRESS)
		if ok!=OK:
			printerr("SET FAILED ",file," ",error_string(ok))
			built.free();quit(1);return
		var read=ResourceLoader.load(file,"PackedScene",ResourceLoader.CACHE_MODE_IGNORE)
		var loaded=read.instantiate()
		var triangles=0;var live=0
		for node in loaded.get_children():
			if node is MeshInstance3D and node.mesh is ArrayMesh:
				for j in node.mesh.get_surface_count():
					var parts=node.mesh.surface_get_arrays(j)
					triangles+=int(parts[Mesh.ARRAY_INDEX].size()/3.)
			if node.has_meta("action"):live+=1
		var valid=(loaded.get_child_count()==built.get_child_count() and triangles==built.get_meta("triangles") and triangles>8000 and live>0)
		total_tris+=triangles
		total_bodies+=loaded.get_child_count()
		total_live+=live
		print("BAKED ",file," nodes=",loaded.get_child_count()," triangles=",triangles," animated=",live," valid=",valid)
		built.free();loaded.free()
		if not valid:quit(1);return
	print("DISTRiCTS ",Atlas.FILES.size()," nodes=",total_bodies," triangles=",total_tris," live=",total_live)
	quit()
