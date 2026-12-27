extends SceneTree
## Offline import of the nine original paintings. Find an irregular seam through
## the closest colours in a narrow overlap. Preserve chipped edges and masonry.
const NAMES=["phyllite","flagstone","silt","lichen","ashlar","dripstone","bronze","timber","brocade"]
const SIZES=[160,160,144,144,160,160,144,144,128]
const OUT="res://地图/幽邃地窟/探索场景/美术/"
func _initialize():
	var atlas=Image.load_from_file(ProjectSettings.globalize_path("res://制作源/幽邃地窟/幽邃地窟_材质原画.png"))
	if atlas==null:quit(1);return
	var d=atlas.get_width()/3
	print("Atlas ",atlas.get_size())
	for i in NAMES.size():
		var name=NAMES[i]
		var size=SIZES[i]
		var pad=16 if i!=4 else 7
		var im=atlas.get_region(Rect2i((i%3)*d+4,(i/3)*d+4,d-8,d-8))
		im.convert(Image.FORMAT_RGB8)
		im.resize(size+pad,size+pad,Image.INTERPOLATE_LANCZOS)
		im=stitch(stitch(im,pad),pad)
		if im.save_png(OUT+name+".png")!=OK:quit(2);return
		var n=Image.create(size,size,false,Image.FORMAT_RGB8)
		for y in size:
			for x in size:
				var dx=im.get_pixel(posmod(x-1,size),y).get_luminance()-im.get_pixel((x+1)%size,y).get_luminance()
				var dy=im.get_pixel(x,(y+1)%size).get_luminance()-im.get_pixel(x,posmod(y-1,size)).get_luminance()
				var v=Vector3(dx*1.65,dy*1.65,1.).normalized()*.5+Vector3.ONE*.5
				n.set_pixel(x,y,Color(v.x,v.y,v.z))
		if n.save_png(OUT+name+"_n.png")!=OK:quit(3);return
		print(name," ",im.get_size())
	quit()
func stitch(src:Image,pad:int):
	var w=src.get_width()-pad
	var h=src.get_height()
	var result=Image.create(h,w,false,Image.FORMAT_RGB8)
	var costs=PackedFloat32Array()
	var parent=PackedInt32Array()
	costs.resize(h*pad);parent.resize(h*pad)
	for y in h:
		for x in pad:
			var i=y*pad+x
			var e=src.get_pixel(x,y)-src.get_pixel(x+w,y)
			costs[i]=e.r*e.r+e.g*e.g+e.b*e.b+.008*pow((x+.5)/pad*2.-1.,4.)
			if y>0:
				var best=i-pad
				if x>0 and costs[i-pad-1]<costs[best]:best=i-pad-1
				if x+1<pad and costs[i-pad+1]<costs[best]:best=i-pad+1
				parent[i]=best
				costs[i]+=costs[best]
	var end=(h-1)*pad
	for k in pad:
		if costs[(h-1)*pad+k]<costs[end]:end=(h-1)*pad+k
	for k in h:
		var y=h-k-1
		var seam=end%pad
		for x in w:
			var a=src.get_pixel(x,y)
			if x<pad:a=src.get_pixel(x+w,y).lerp(a,smoothstep(float(seam)-1.2,float(seam)+1.2,float(x)))
			result.set_pixel(y,x,a)
		end=parent[end]
	return result

