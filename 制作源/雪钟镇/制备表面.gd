extends SceneTree
# Same nine-cell, Lanczos, value terrace and wrapped Sobel pipeline as forge/paint.gd.
const DEST="res://地图/雪钟镇/永冬山城/材质/纹理/"
const KEYS=["wind_snow","hearth_setts","deep_ice","ashlar","larch","chalk","shingle","oxblood","brass"]
const SIZE=[144,160,160,160,160,96,128,144,128]
const GAIN=[.83,1.72,1.07,1.85,1.22,.71,1.38,1.18,.92]
func _initialize():
	var im=Image.load_from_file("res://制作源/雪钟镇/永冬原画/永冬山城.png")
	var process=load("res://制作源/forge/paint.gd")
	var unit=im.get_width()/3
	assert(im.get_width()==1254)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	for i in 9:
		var r=[Rect2i(4,4,410,410),Rect2i(3,43,411,363),Rect2i(4,4,410,410),Rect2i(3,4,411,385),Rect2i(3,45,411,353),Rect2i(5,5,408,408),Rect2i(11,9,393,348),Rect2i(3,47,411,353),Rect2i(5,5,408,408)][i]
		r.position+=Vector2i(i%3*unit,i/3*unit)
		var tile=im.get_region(r)
		tile.resize(SIZE[i],SIZE[i],Image.INTERPOLATE_LANCZOS)
		periodic(tile,6 if i in [0,2,5,8] else 3)
		for y in SIZE[i]:
			for x in SIZE[i]:
				var c=tile.get_pixel(x,y)
				var l=c.get_luminance()
				c=Color(l,l,l).lerp(c,.93)
				tile.set_pixel(x,y,Color(snappedf(c.r,1./51.),snappedf(c.g,1./51.),snappedf(c.b,1./51.)))
		assert(tile.save_png(DEST+KEYS[i]+".png")==OK)
		normal(tile,KEYS[i],GAIN[i])
	print("Snowbell materials | ",KEYS.size()," albedos + wrapped relief")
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
	out.save_png(DEST+stem+"_n.png")

