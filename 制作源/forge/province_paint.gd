extends "res://制作源/forge/paint.gd"
## Extract the four new square environment sheets. All cuts are in atlas pixels.
const STONE=["powder","floe","rainset","bark","duff","straw","verdigris","ivory","rivets"]
const NORTH=["snowfir","lichenfir","bentpine","rye","oats","reedbed","holly","rime","poppy"]
const GREEN=["copse","canopy","wisteria","aroid","fiddle","heartvine","mushroom","pitcher","starlily"]
const ORNAMENT=["portal","glass","sunrose","pressure","cog","leafdoor","porthole","lotus","sailflag"]
func _initialize():
	var sheets=["province","wilds","bower","guilds"]
	for n in 4:
		var src=Image.load_from_file(A+sheets[n]+".png")
		var names=[STONE,NORTH,GREEN,ORNAMENT][n]
		var dims=[[160,160,160,178,160,160,160,160,160],[232,232,202,96,96,116,96,88,96],[164,164,155,142,138,152,116,136,118],[196,178,164,96,124,156,96,82,108]][n]
		var xx=[[0,418,836,1254],[0,419,835,1254],[0,420,836,1254],[0,418,836,1254]][n]
		var yy=[[0,418,836,1254],[0,425,835,1254],[0,380,780,1254],[0,418,832,1254]][n]
		for i in 9:
			var k=i%3;var j=int(i/3)
			var nm=names[i]
			var r=Rect2i(xx[k],yy[j],xx[k+1]-xx[k],yy[j+1]-yy[j])
			if n==0:r=r.grow(-5)
			if n==1 and i==5:r.position.y=416
			if n==1 and i==4:r.position.y=452
			if n==2 and i==7:r.position.x=399;r.size.x=437
			if n==2 and i==6:r.size.x=412
			var img:Image=src.get_region(r)
			var h:int=dims[i]
			if n>0:
				img.convert(Image.FORMAT_RGBA8)
				for y in img.get_height():
					for x in img.get_width():
						var px=img.get_pixel(x,y)
						var edge=mini(mini(x,img.get_width()-1-x),mini(y,img.get_height()-1-y))
						px.a=smoothstep(.26,.82,px.a)*smoothstep(.0,3.,edge)
						img.set_pixel(x,y,px)
				img=img.get_region(img.get_used_rect())
				img.fix_alpha_edges()
				img.resize(maxi(12,roundi(float(h*img.get_width())/img.get_height())),h,Image.INTERPOLATE_LANCZOS)
				img.fix_alpha_edges()
			else:
				img.resize(h,h,Image.INTERPOLATE_LANCZOS)
				periodic(img,6)
			img.save_png(preload("res://程序/系统/资源路径.gd").surface(nm+".png"))
			if n==0 or n==3:normal(img,nm,[.62,.57,1.29,1.32,.94,.9,.88,1.15,.78][i] if n==0 else .71)
			print(nm," ",img.get_size())
	quit()
