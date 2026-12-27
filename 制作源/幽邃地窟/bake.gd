extends SceneTree
const DIR="res://地图/幽邃地窟/探索场景/地形/"
var work=OS.get_environment("CAVE_WORK")
func _initialize():call_deferred("go")

func raw(file):
	return FileAccess.get_file_as_bytes(work.path_join(file))

func save_mesh(source,target):
	var data=raw(source).to_float32_array()
	assert(data.size()>0 and data.size()%24==0)
	var vertices=PackedVector3Array()
	var normals=PackedVector3Array()
	var uv=PackedVector2Array()
	for i in range(0,data.size(),8):
		vertices.append(Vector3(data[i],data[i+1],data[i+2]))
		normals.append(Vector3(data[i+3],data[i+4],data[i+5]))
		uv.append(Vector2(data[i+6],data[i+7]))
	var arrays=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_TEX_UV]=uv
	var stone=ArrayMesh.new()
	stone.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var err=ResourceSaver.save(stone,DIR+target,ResourceSaver.FLAG_COMPRESS)
	print(target," triangles ",vertices.size()/3," save ",error_string(err))
	return err

func go():
	if save_mesh("limestone.f32","formations.res")!=OK or save_mesh("spans.f32","spans.res")!=OK:
		quit(1)
		return
	var node=Node3D.new()
	node.name="Limestone"
	root.add_child(node)
	var terrain=Terrain3D.new()
	terrain.name="Terrain3D"
	terrain.region_size=256
	terrain.vertex_spacing=.25
	terrain.mesh_size=128
	terrain.mesh_lods=4
	terrain.material=Terrain3DMaterial.new()
	terrain.material.world_background=0
	terrain.material.show_checkered=false
	terrain.material.show_grey=true
	terrain.assets=Terrain3DAssets.new()
	terrain.free_editor_textures=false
	terrain.clipmap_target=node
	node.add_child(terrain)
	terrain.owner=node
	await process_frame
	var relief=Image.create_from_data(512,512,false,Image.FORMAT_RF,raw("cavern.rf"))
	var ao=Image.create_from_data(512,512,false,Image.FORMAT_RGBA8,raw("ambient.rgba"))
	var mask=Image.create_from_data(512,512,false,Image.FORMAT_L8,raw("floor.r8"))
	var images:Array[Image]=[relief,null,ao]
	terrain.data.import_images(images,Vector3.ZERO,0,1)
	terrain.data.save_directory(DIR+"data")
	
	var ok=ResourceSaver.save(mask,DIR+"walk.res",ResourceSaver.FLAG_COMPRESS)
	print("nav ",ok," regions ",terrain.data.get_region_count()," size ",terrain.region_size," version ",terrain.version)
	for p in [Vector3(60,0,100),Vector3(61,0,48),Vector3(63,0,22),Vector3(94,0,61)]:
		print("probe ",p," height ",terrain.data.get_height(p))
	var scene=PackedScene.new()
	scene.pack(node)
	print("Terrain3D scene ",ResourceSaver.save(scene,DIR+"limestone.tscn"))
	var scene_file=DIR+"limestone.tscn"
	var saved=FileAccess.get_file_as_string(scene_file).replace("show_checkered = true","show_checkered = false")
	if not saved.contains("data_directory ="):
		saved=saved.replace("vertex_spacing =","data_directory = \""+DIR+"data\"\nvertex_spacing =")
	var fd=FileAccess.open(scene_file,FileAccess.WRITE)
	fd.store_string(saved)
	fd.close()
	node.queue_free()
	await process_frame
	quit()

