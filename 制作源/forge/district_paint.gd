extends "res://制作源/forge/paint.gd"
## Build all district carpentry, roof covering, masonry, and openings.
## Distinct low-frequency height and higher-frequency detail for each class.
const COAST=["lacquer","wash","cedar","scaleice","granite","winlog","searoof","saltbrick","hull"]
const COUNTRY=["thatch","barnwood","adobe","leafroof","silkwood","rootfire","woven","fanset","copper"]
const DOORS=["lakedoor","lakewin","lakeflag","frostdoor","frostwin","frostflag","hatch","seawin","buoy"]
const TROPHIES=["barndoor","farmwin","farmflag","budwin","rosette","leafflag","clockface","bronzebell","waterlily"]
func _initialize():
	var sheets=["patina","harvest","access","canopycraft"]
	for n in 4:
		var src=Image.load_from_file(A+sheets[n]+".png")
		print(sheets[n]," ",src.get_size()," alpha ",src.detect_alpha())
		src.convert(Image.FORMAT_RGBA8)
		var ids=[COAST,COUNTRY,DOORS,TROPHIES][n]
		var sizes=[[168,120,160,156,168,152,164,168,166],[172,160,140,176,158,178,136,164,160],[136,104,108,146,110,122,148,112,106],[152,100,134,149,162,124,158,142,96]][n]
		for i in 9:
			var cell=Rect2i(i%3*418,int(i/3)*418,418,418)
			var stem=ids[i]
			var h=sizes[i]
			var im:Image
			var relief=1.0
			if n<2:
				cell=cell.grow(-5)
				im=src.get_region(cell)
				im.resize(h,h,Image.INTERPOLATE_LANCZOS)
				periodic(im,6)
				relief=[[1.14,.49,.92,.92,1.18,.86,.81,1.11,.87],[1.11,.73,.74,1.06,.8,1.21,.9,1.21,.64]][n][i]
				im.convert(Image.FORMAT_RGB8)
			else:
				if n==2:
					if i==7:cell=Rect2i(410,867,434,344)
					if i==3:cell=Rect2i(37,418,337,412)
					if i==5:cell=Rect2i(896,420,307,415)
					if i==2:cell=Rect2i(917,2,243,412)
					if i==1:cell=Rect2i(425,40,403,341)
					if i==4:cell=Rect2i(431,421,389,399)
				im=src.get_region(cell)
				print(stem,"  margin opacity ",im.get_pixel(5,5).a," ",im.get_pixel(10,im.get_height()/2).a)
				for y in im.get_height():
					for x in im.get_width():
						var px=im.get_pixel(x,y)
						var edge=mini(mini(x,im.get_width()-1-x),mini(y,im.get_height()-1-y))
						px.a=smoothstep(.60,.91,px.a)*smoothstep(.0,3.,edge)
						im.set_pixel(x,y,px)
				im=im.get_region(im.get_used_rect())
				im.fix_alpha_edges()
				im.resize(maxi(8,roundi(float(h*im.get_width())/im.get_height())),h,Image.INTERPOLATE_LANCZOS)
				im.fix_alpha_edges()
				relief=.66
			im.save_png(preload("res://程序/系统/资源路径.gd").surface(stem+".png"))
			normal(im,stem,relief)
			print(stem," ",im.get_size())
	quit()
