extends SceneTree
## Offline art build. The atlas inputs are independent of the external atlas browser.
const A="res://地图/公共资源/原始图集/"
const TILES=["setts","wall","slate","tile","oak","lime","moss","soil","schist"]
const PLANTS=["maple","fir","ginkgo","briar","crown","fern","daisy","lupine","ivy"]
const DECOR=["door","lancet","shutter","dial","rose","standard","tankard","sheaf","lamp"]

func _initialize():
	var src=Image.load_from_file(A+"surfaces.png")
	for i in 9:
		var tile:Image=src.get_region(Rect2i(i%3*418+3,int(i/3)*418+3,412,412))
		# Choose coherent physical repeats at the ends of courses of masonry and roof tiles.
		var region=[Rect2i(0,13,410,382),Rect2i(0,0,412,391),Rect2i(15,12,387,388),Rect2i(6,15,399,355),Rect2i(3,1,404,388),Rect2i(0,0,412,412),Rect2i(0,0,412,412),Rect2i(0,0,412,412),Rect2i(0,0,412,412)][i]
		tile=tile.get_region(region)
		var size=[160,160,128,128,160,96,144,144,160][i]
		tile.resize(size,size,Image.INTERPOLATE_LANCZOS)
		periodic(tile,3 if i<5 else 7)
		# Short value terraces retain the clusters of brush marks when minified.
		for y in size:
			for x in size:
				var c=tile.get_pixel(x,y)
				var f=[.91,.97,.99,.96,1.0,.88,.91,.90,.96][i]
				var l=c.get_luminance()
				c=Color(l,l,l).lerp(c,f)
				c=Color(snappedf(c.r,1./51.),snappedf(c.g,1./51.),snappedf(c.b,1./51.))
				tile.set_pixel(x,y,c)
		tile.save_png(preload("res://程序/系统/资源路径.gd").surface(TILES[i]+".png"))
		normal(tile,TILES[i],[1.85,1.8,1.45,1.58,1.18,.62,1.34,1.38,1.99][i])
	for a in ["foliage","ornament"]:
		src=Image.load_from_file(A+a+".png")
		for i in 9:
			var cell=src.get_region(Rect2i(i%3*418,int(i/3)*418,418,418))
			var sx=418;var sy=418;var ex=0;var ey=0
			for y in 418:
				for x in 418:
					if cell.get_pixel(x,y).a>.48:
						sx=mini(sx,x);sy=mini(sy,y);ex=maxi(ex,x);ey=maxi(ey,y)
			var leaf=a=="foliage"
			var nm=PLANTS[i] if leaf else DECOR[i]
			var cut=cell.get_region(Rect2i(sx,sy,ex-sx+1,ey-sy+1))
			cut.fix_alpha_edges()
			var h=[204,220,200,96,128,96,72,72,116][i] if leaf else [100,84,78,92,96,100,64,60,64][i]
			cut.resize(maxi(4,roundi(float(h*cut.get_width())/cut.get_height())),h,Image.INTERPOLATE_LANCZOS)
			cut.fix_alpha_edges()
			cut.save_png(preload("res://程序/系统/资源路径.gd").surface(nm+".png"))
			if not leaf:normal(cut,nm,.88)
	var noise=Image.create(192,192,false,Image.FORMAT_RGB8)
	var fn=FastNoiseLite.new()
	fn.seed=604
	fn.frequency=.038
	fn.fractal_octaves=4
	fn.noise_type=FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	for y in 192:
		for x in 192:
			var a=TAU*x/192.
			var b=TAU*y/192.
			var nx=(49.+16.*cos(b))*cos(a);var ny=(49.+16.*cos(b))*sin(a)
			var z=16.*sin(b)
			var c1=fn.get_noise_3d(nx,ny,z)*.88+.5
			var c2=fn.get_noise_3d(nx*2.4,ny*2.4,z*3.)*.86+.5
			var c3=fn.get_noise_3d(nx*5.,ny*5.,z*7.)*.94+.5
			noise.set_pixel(x,y,Color(c1,c2,c3))
	noise.save_png(preload("res://程序/系统/资源路径.gd").surface("ripples.png"))
	print("Painted 9 surfaces / 18 cutouts / 18 relief maps / water noise")
	quit()

func periodic(im:Image,band:int):
	var s=im.get_width()
	for i in s:
		for k in band:
			var t=.45*pow(1.-float(k)/float(band),2.0)
			var a=im.get_pixel(k,i); var b=im.get_pixel(s-1-k,i)
			im.set_pixel(k,i,a.lerp(b,t)); im.set_pixel(s-1-k,i,b.lerp(a,t))
			a=im.get_pixel(i,k); b=im.get_pixel(i,s-1-k)
			im.set_pixel(i,k,a.lerp(b,t)); im.set_pixel(i,s-1-k,b.lerp(a,t))

func normal(im:Image,stem:String,strength:float):
	var w=im.get_width();var h=im.get_height()
	var out=Image.create(w,h,false,Image.FORMAT_RGB8)
	for y in h:
		for x in w:
			var gx=0.;var gy=0.
			for k in [-1,0,1]:
				var t=0.25 if k!=0 else 0.5
				gx+=(im.get_pixel((x+1)%w,posmod(y+k,h)).get_luminance()-im.get_pixel(posmod(x-1,w),posmod(y+k,h)).get_luminance())*t
				gy+=(im.get_pixel(posmod(x+k,w),(y+1)%h).get_luminance()-im.get_pixel(posmod(x+k,w),posmod(y-1,h)).get_luminance())*t
			var v=Vector3(-gx*strength,gy*strength,1.).normalized()
			out.set_pixel(x,y,Color(.5+.5*v.x,.5+.5*v.y,.5+.5*v.z))
	out.save_png(preload("res://程序/系统/资源路径.gd").surface(stem+"_n.png"))
