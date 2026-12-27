extends SceneTree
## Run after terrain.py. Never imports the legacy all-in-one collider or lot proxies.
const SRC = "res://制作源/双溪镇/中间数据/"
const BASE = "res://地图/风铃渡/双溪镇/"
func _initialize():
	call_deferred("bake")

func bake():
	var host = Node3D.new()
	root.add_child(host)
	var t = Terrain3D.new()
	t.region_size = 256
	t.vertex_spacing = 0.25
	t.mesh_size = 128
	t.mesh_lods = 4
	t.material = Terrain3DMaterial.new()
	t.material.world_background = 0
	t.material.show_checkered = false
	t.material.show_grey = true
	t.assets = Terrain3DAssets.new()
	t.free_editor_textures = false
	host.add_child(Camera3D.new())
	host.add_child(t)
	await process_frame
	var img = Image.create_from_data(1024, 1024, false, Image.FORMAT_RF, FileAccess.get_file_as_bytes(SRC+"高度.raw"))
	var images: Array[Image] = [img, null, null]
	t.data.import_images(images, Vector3(-128,0,-128),0,1)
	t.data.save_directory(BASE+"地形/区域")
	print("Terrain3D ",t.version,"  regions ",t.data.get_region_count(),"  school ",t.data.get_height(Vector3(28,0,-30)),"  towpath ",t.data.get_height(Vector3(-15.7,0,10)))
	var data = Image.create_from_data(2048,2048,false,Image.FORMAT_RGBA8,FileAccess.get_file_as_bytes(SRC+"街区.raw"))
	data.generate_mipmaps()
	var flags=ResourceSaver.FLAG_COMPRESS
	var err=ResourceSaver.save(ImageTexture.create_from_image(data),BASE+"地形/街道分布.res",flags)
	var config=Resource.new()
	var plan=JSON.parse_string(FileAccess.get_file_as_string(SRC+"layout.json"))
	for lot in plan.lots:
		lot.erase("source")
		var key="%02d_%s" % [int(lot.building),lot.name]
		var assembly=JSON.parse_string(FileAccess.get_file_as_string(BASE+"房屋/"+key+"/装配清单.json"))
		lot["stair"]=assembly.get("stair",{})
		lot["rooms"]=assembly.get("rooms",[])
		lot["openings"]=assembly.openings.filter(func(x): return x.height>2.2)
	config.set_meta("valley",plan)
	config.set_meta("grid",FileAccess.get_file_as_bytes(SRC+"walk.bin"))
	err|=ResourceSaver.save(config,BASE+"地形/双层通行.res",flags)
	print("Bake result ",err)
	quit(err)