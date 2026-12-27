extends SceneTree
const SRC="res://制作源/雪钟镇/中间数据/"
const BASE="res://地图/雪钟镇/永冬山城/"
func _initialize():
	var doc=GLTFDocument.new()
	var state=GLTFState.new()
	if doc.append_from_file(SRC+"庭院雪松.glb",state,8)!=OK:quit(1);return
	var node=doc.generate_scene(state)
	var m=node if node is MeshInstance3D else node.find_children("*","MeshInstance3D",true,false)[0]
	print(m.transform," ",m.mesh.get_aabb())
	for i in m.mesh.get_surface_count():print(m.mesh.surface_get_material(i).resource_name)
	var err=ResourceSaver.save(m.mesh,BASE+"街区/庭院雪松.res",ResourceSaver.FLAG_COMPRESS|ResourceSaver.FLAG_BUNDLE_RESOURCES)
	var img=Image.load_from_file(SRC+"valley_field.png")
	img.generate_mipmaps()
	var tex=ImageTexture.create_from_image(img)
	var b=ResourceSaver.save(tex,BASE+"材质/积雪分布.res",ResourceSaver.FLAG_COMPRESS)
	node.free()
	quit(err+b)
