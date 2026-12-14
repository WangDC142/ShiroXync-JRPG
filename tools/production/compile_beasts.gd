extends SceneTree
## Offline sprite importer. Read sources without texture import (tools/.gdignore).
## One physical scale per species. Crops may change, but a head or a wheel
## never fills more of the screen just because the actor crouched.
const SRC="res://tools/production/bestiary/"
const OUT="res://art/enemy/"
const FLIGHT=["_soar","_flap","_land","_raise","_claw","_flinch"]
const STANCES=["","_step","_wind","_alt","_stride","_hurt"]
# [source scale, canvas size, landmark x and y, six per-cel offsets].
# A shoulder, the centre of the vent, a pendant or a lamp loop stays fixed
# even when a paw reaches forward or a wing changes the outer bounds.
const GAITS={
	"wolf":[.185,90,56,55,-1,[293,293,293,294,292,293],[]],
	"bear":[.347,178,108,97,-1,[273,243,214,258,240,270],[]],
	"tortoise":[.185,90,69,31,34,[159,154,154,154,154,154],[180,180,180,180,180,180]],
	"gargoyle":[.179,89,82,56,44,[272,279,308,258,275,273],[236,187,136,136,144,183]],
	"jelly":[.129,61,60,34,5,[221,226,235,223,194,218],[28,28,28,28,28,28]]
}
const HEIGHT={"wolf":60,"bear":119,"tortoise":65,"jelly":56,"gargoyle":75,"dragon":125,"vendor":88,"spider":83,"mantis":62}
const BUFFERS={
	"dragon_flight":[[0,512,1024,1536],[0,479,1056,1536]],
	"mantis":[[0,512,1024,1536],[0,575,1024,1536]],
	"spider":[[0,512,1024,1536],[0,532,1024,1536]],
	"jelly":[[0,512,1024,1536],[0,520,1054,1536]],
	"tortoise":[[0,512,1024,1536],[0,517,1002,1536]]
}
const INK="161729 24293e 34384d 454b63 5a637e 75819a 98a4b8 bcc6cf dfe5e2 fbf4df 493345 6f4444 98584c b87350 d69b5d f6c578 ffdf9a 673337 983838 c95444 eabc82"
const GRAINS={
	"dragon":"0d1b25 122e33 233b37 264747 385852 506b55 6b815e 92a671 295c59 388173 6cbb9b 96e3be d0f9d8 826341 584127 544836 81765c ad946a",
	"vendor":"3e202c 662632 812932 973635 bd4439 d45943 e47457 f29d72 90344a bc4858 e87284 fac4a4 7db0c0 c8eff3 81a766 527b7d b89d84",
	"mantis":"192c34 2c423b 3e5644 536946 6d895a 8ea96c c4c487 41716e 61928b 85b1a5 aed6c6 d8efd6 795440 fba923",
	"spider":"261933 42223d 592543 823856 ac4c63 be6c7e 3b1026 671431 981431 c41f32 f03a38 c29366 624233 2e2d48 575774 78768d",
	"bear":"2e404e 405767 537184 8e8790 b7a89e d6c3b1 f0e0cd fbf0da 295564 288588 52babe a5f4ed 705338 947048 473532",
	"wolf":"302f44 524e67 77758b 9d97a7 bbb3b7 d3c6bf e8dac9 4a403c 685442 907053 b89565 fff0d9 8fbdc4 ffb538",
	"tortoise":"24353e 394d52 4c6365 728680 97a59a 977d52 6c503b 504047 423c56 56526b 6a6884 8986a1 abb1c8 c0b19d e8ddd2 ffaa21",
	"jelly":"292942 343651 444a6e 58618b 7892b6 496c81 638e98 91b6ad b4d9bb c9e3c7 e6f5ce ffa928 815745 b48444",
	"gargoyle":"27273c 36324d 4a4362 5f5472 786886 98829b b6a2ad e3c9b0 7c5253 9e6755 c18a70 e3ac87 ffbe3c",
}
var palette:Array[Vector3]=[]
var errors=0
func _initialize():
	var selected=OS.get_cmdline_user_args()
	for kind in HEIGHT:
		if not selected.is_empty() and kind not in selected and not (kind=="dragon" and "flight" in selected):continue
		if not FileAccess.file_exists(SRC+kind+".png"):continue
		palette.clear()
		for h in (INK+" "+GRAINS.get(kind,"")).split(" ",false):
			var tint=Color(h)
			palette.append(Vector3(tint.r,tint.g,tint.b))
		if kind=="dragon":compile(kind,false,true)
		if "flight" in selected:continue
		compile(kind)
		if kind in GAITS:compile(kind,true)
	quit(0 if errors==0 else 1)

func crop(kind,index,page):
	var img:Image
	var name=SRC+"slot/%s%d.png"%[kind,index]
	if FileAccess.file_exists(name):
		img=Image.load_from_file(name)
	else:
		var row=int(index>=3)
		var col=posmod(index,3)
		var w=page.get_width()
		var hh=page.get_height()
		var x=[0,roundi(w/3.),roundi(w*2./3.),w]
		if BUFFERS.has(kind):x=BUFFERS[kind][row]
		var y=[0,roundi(hh*.5),hh]
		var cell=Rect2i(x[col],y[row],x[col+1]-x[col],y[row+1]-y[row])
		img=page.get_region(cell)
		# The tip of the raised scythe overlaps the next column above the foot.
		if kind=="mantis" and index==3:img.fill_rect(Rect2i(451,282,124,230),Color.TRANSPARENT)
		if kind=="mantis" and index==4:
			img=page.get_region(Rect2i(503,512,521,512))
			img.fill_rect(Rect2i(0,0,70,281),Color.TRANSPARENT)
	img.convert(Image.FORMAT_RGBA8)
	var data=img.get_data()
	var width=img.get_width()
	var height=img.get_height()
	var lo=Vector2i(width,height)
	var hi=Vector2i.ZERO
	for y in height:
		for x in width:
			var off=(y*width+x)*4
			if data[off+3]<(186 if kind=="vendor" else 138):continue
			if kind=="wolf" and mini(data[off],mini(data[off+1],data[off+2]))>=245:continue
			lo.x=mini(lo.x,x);lo.y=mini(lo.y,y)
			hi.x=maxi(hi.x,x);hi.y=maxi(hi.y,y)
	if lo.x<=0 or hi.x>=width-1 or lo.y<=0 or hi.y>=height-1:
		printerr("Check cell edge ",kind,index," ",lo,"..",hi," of ",img.get_size());errors+=1
	return img.get_region(Rect2i(lo,hi-lo+Vector2i.ONE))

func match_ink(source:Vector3)->Color:
	var best=Vector3.ZERO
	var loss=10.
	for col in palette:
		var delta=col-source
		var score=delta.x*delta.x*.81+delta.y*delta.y+delta.z*delta.z*.72
		if score<loss:best=col;loss=score
	return Color(best.x,best.y,best.z,1.)

func compile(kind,gait=false,flight=false):
	var base=kind+"_flight" if flight else (kind+"_walk" if gait else kind)
	var page=Image.load_from_file(SRC+base+".png")
	var scale=1.
	var logline=base
	for i in STANCES.size():
		var img=crop(base,i,page)
		if i==0:scale=float(HEIGHT[kind])/img.get_height()
		if gait:scale=GAITS[kind][0]
		if flight:scale=.307
		var native=Vector2i((Vector2(img.get_size())*scale).round())
		var dst=Image.create(native.x+2,native.y+2,false,Image.FORMAT_RGBA8)
		var cell=Vector2(img.get_size())/Vector2(native)
		for y in native.y:
			for x in native.x:
				var center=Vector2(x+.5,y+.5)*cell
				var total=Vector3.ZERO
				var count=0.
				var max_warm=.0
				var gold=Vector3.ZERO
				for cy in 4:
					for cx in 4:
						var probe=Vector2i(center+Vector2(cx-1.5,cy-1.5)*cell*.235)
						var point=img.get_pixelv(probe)
						if point.a<(.716 if kind=="vendor" else .51) or ((kind=="wolf" or (gait and kind=="bear")) and minf(point.r,minf(point.g,point.b))>.943):continue
						# A nearly neutral matte remains in the enclosed parts of
						# the wings. The horns are warm ivory and stay intact.
						if base=="gargoyle_walk" and point.b>.615 and absf(point.g-point.r)<.059 and absf(point.b-point.g)<.067:continue
						var rgb=Vector3(point.r,point.g,point.b)
						var weight=1. if cx in [0,3] or cy in [0,3] else 2.2
						total+=rgb*weight
						count+=weight
						if rgb.x-rgb.z>max_warm and rgb.x>.89:
							gold=rgb;max_warm=rgb.x-rgb.z
				if count<8.6:continue
				var rgb=total/count
				if max_warm>.49:rgb=rgb.lerp(gold,.49)
				dst.set_pixel(x+1,y+1,match_ink(rgb))
		# Closed ink contour on the sprite itself, not a screen-space glow.
		var raw=dst.duplicate()
		for y in range(1,native.y+1):
			for x in range(1,native.x+1):
				var c=raw.get_pixel(x,y)
				if c.a<.5:continue
				if raw.get_pixel(x-1,y).a*raw.get_pixel(x+1,y).a*raw.get_pixel(x,y-1).a*raw.get_pixel(x,y+1).a<.5:
					if c.get_luminance()>.225:
						dst.set_pixel(x,y,match_ink(Vector3(.094,.104,.16)+Vector3(c.r,c.g,c.b)*.193))
		var file=OUT+kind+(FLIGHT[i] if flight else STANCES[i])+".png"
		if gait:
			var spec=GAITS[kind]
			var walk=Image.create(spec[1],spec[2],false,Image.FORMAT_RGBA8)
			var x0=spec[3]-roundi(spec[5][i]*scale)-1
			var y0=spec[2]-dst.get_height() if spec[4]<0 else spec[4]-roundi(spec[6][i]*scale)-1
			var size=dst.get_size()
			if x0<0 or x0+size.x>spec[1] or y0<0 or y0+size.y>spec[2]:
				printerr("Walk margin ",base,i," at ",Vector2i(x0,y0)," for ",size)
				errors+=1
			walk.blit_rect(dst,Rect2i(Vector2i.ZERO,size),Vector2i(x0,y0))

			dst=walk
			file=OUT+base+str(i)+".png"
		var err=dst.save_png(file)
		if err!=OK:printerr("write error ",file);errors+=1
		logline+=" %s"%str(dst.get_size())
	print(logline)
