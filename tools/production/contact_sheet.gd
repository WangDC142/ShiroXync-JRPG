extends SceneTree
func _initialize():
	var keys=[]
	var output=ProjectSettings.globalize_path("user://bestiary-preview.png")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):output=arg.trim_prefix("--out=")
		else:keys.append(arg)
	if keys.is_empty():keys=["wolf","bear","jelly","tortoise","gargoyle","mantis","spider","dragon","vendor"]
	var dst=Image.create(190*3,169*ceili(keys.size()/3.),false,Image.FORMAT_RGBA8)
	for i in keys.size():
		var k=keys[i]
		var path="res://art/"+("party/" if k in ["h0","h1","h2","h3"] else "enemy/")+k+".png"
		var pic=Image.load_from_file(ProjectSettings.globalize_path(path))
		pic.convert(Image.FORMAT_RGBA8)
		if k in ["h0","h1","h2","h3"]:pic.resize(roundi(pic.get_width()*48./pic.get_height()),48,Image.INTERPOLATE_BILINEAR)
		var p=Vector2i((i%3)*190,floori(i/3.)*169)
		dst.fill_rect(Rect2i(p,Vector2i(189,168)),Color("646179") if i%2==0 else Color("8c96aa"))
		dst.blend_rect(pic,Rect2i(Vector2i.ZERO,pic.get_size()),p+Vector2i(95-pic.get_width()/2,157-pic.get_height()))
	dst.resize(dst.get_width()*2,dst.get_height()*2,Image.INTERPOLATE_NEAREST)
	dst.save_png(output)
	print("Preview ",output)
	quit()
