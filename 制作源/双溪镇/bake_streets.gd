extends SceneTree
func _initialize():
	var raw=FileAccess.get_file_as_bytes("res://制作源/双溪镇/中间数据/街巷铺装.raw")
	if raw.size()!=2048*2048*4:
		quit(1)
		return
	var im=Image.create_from_data(2048,2048,false,Image.FORMAT_RGBA8,raw)
	im.generate_mipmaps()
	quit(ResourceSaver.save(ImageTexture.create_from_image(im),"res://地图/风铃渡/双溪镇/地形/街巷铺装.res",ResourceSaver.FLAG_COMPRESS))
