extends SceneTree
## Rebuild from the local kit and the authored valley. No operations on the campaign scene.
const SRC="res://制作源/雪钟镇/中间数据/"
const BASE="res://地图/雪钟镇/永冬山城/"
var failures=0

func _initialize():
	call_deferred("bake")

func import_mesh(source:String,output:String,tag:String):
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	var err=doc.append_from_file(source,state,8)
	if err!=OK:
		push_error("Cannot read "+source)
		failures+=1
		return
	var node=doc.generate_scene(state)
	node.name=tag
	var player=node.find_child("AnimationPlayer",true,false)
	if player!=null:
		player.active=false
	var scene=PackedScene.new()
	var a=scene.pack(node)
	var b=ResourceSaver.save(scene,BASE+output,ResourceSaver.FLAG_COMPRESS|ResourceSaver.FLAG_BUNDLE_RESOURCES)
	if a!=OK or b!=OK:failures+=1
	print("BAKED ",tag," meshes=",node.find_children("*","MeshInstance3D",true,false).size()," children=",node.get_children().map(func(x):return x.name)," mats=",state.get_materials().size())
	node.free()

func bake():
	var args=OS.get_cmdline_user_args()
	var all="--all" in args
	var info=JSON.parse_string(FileAccess.get_file_as_string(SRC+"雪钟镇.json"))
	var models=JSON.parse_string(FileAccess.get_file_as_string(SRC+"房型.json"))
	if all or "--land" in args:
		var host=Node3D.new()
		root.add_child(host)
		var t=Terrain3D.new()
		t.region_size=256
		t.vertex_spacing=.25
		t.mesh_size=128
		t.mesh_lods=4
		t.material=Terrain3DMaterial.new()
		t.material.world_background=0
		t.material.show_checkered=false
		t.material.show_grey=true
		t.assets=Terrain3DAssets.new()
		t.free_editor_textures=false
		host.add_child(Camera3D.new())
		host.add_child(t)
		await process_frame
		var img=Image.create_from_data(1024,1024,false,Image.FORMAT_RF,FileAccess.get_file_as_bytes(SRC+"雪谷高程.raw"))
		var images:Array[Image]=[img,null,null]
		t.data.import_images(images,Vector3(-128,0,-128),0,1)
		t.data.save_directory(BASE+"地形/区域")
		print("VALLEY regions=",t.data.get_region_count(),"  height=",t.data.get_height(Vector3(6,0,9)))
		if t.data.get_region_count()!=16:failures+=1
		host.queue_free()
		await process_frame
	for d in models:
		if all or "--houses" in args:
			import_mesh(d.filename,"房屋/"+d.folder+".scn","House%02d"%int(d.kind))
		d.erase("filename")
		for f in d.floors:
			f["cells"]=FileAccess.get_file_as_bytes(SRC+f.file)
			f.erase("file")
	for name in ["街道","林线","街具"]:
		if all or "--"+name in args:
			if FileAccess.file_exists(SRC+name+".glb"):import_mesh(ProjectSettings.globalize_path(SRC+name+".glb"),"街区/"+name+".scn",name)
	var res=Resource.new()
	res.set_meta("blocks",info)
	res.set_meta("models",models)
	res.set_meta("grid",FileAccess.get_file_as_bytes(SRC+"通行.bin"))
	var err=ResourceSaver.save(res,BASE+"地形/分层通行.res",ResourceSaver.FLAG_COMPRESS)
	if err!=OK:failures+=1
	print("BAKE END ",failures)
	quit(failures)
