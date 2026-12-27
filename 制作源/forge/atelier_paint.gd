extends "res://制作源/forge/paint.gd"
## Town craft finishes. Preserve the repeat on woven and glazed surfaces.
const CRAFT=["brocade","moonsilk","orchid","basket","heron","sackcloth","starlead","waveglaze","sheafwood"]
func _initialize():
	var src=Image.load_from_file(A+"atelier.png")
	if src==null or src.get_size()!=Vector2i(1254,1254):
		push_error("Missing or invalid atelier plate")
		quit(1)
		return
	for i in 9:
		var border=3 if i!=6 else 4
		var tile=src.get_region(Rect2i((i%3)*418,int(i/3)*418,418,418).grow(-border))
		var size=[152,132,168,146,166,128,154,164,168][i]
		tile.convert(Image.FORMAT_RGB8)
		tile.resize(size,size,Image.INTERPOLATE_LANCZOS)
		periodic(tile,3 if i in [4,5,6,7,8] else 5)
		var nm=CRAFT[i]
		if tile.save_png(preload("res://程序/系统/资源路径.gd").surface(nm+".png"))!=OK:
			quit(2)
			return
		normal(tile,nm,[.48,.38,.96,.87,.43,.47,.84,.79,1.1][i])
		print("Fitted ",nm," ",size,"px")
	quit()
