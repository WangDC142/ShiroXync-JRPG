extends SceneTree
## Rebuild the two later wyrm forms and the actors' battle cels. The sources
## live under tools/.gdignore. No import of raw concept sheets into a build.
const SRC="res://tools/production/encore/"
const STANCES=["","_step","_wind","_alt","_stride","_hurt"]
const FLIGHT=["_soar","_flap","_land","_raise","_claw","_flinch"]
const DRAGON_WIDTHS=[
	[139,141,143,151,146,145,152,146,155,135,165,139],
	[145,147,145,157,150,149,158,148,157,137,169,144]
]
const CUTS={"dragon2_flight":[[0,512,1024,1536],[0,482,1024,1536]],
	"dragon3_flight":[[0,512,1003,1536],[0,488,1045,1536]]}
# Heights relative to a standing hero of 60 texels. Include weapons and plumes.
const H=[
	[51,60,73,58,53,48],[49,55,55,53,60,44],
	[54,69,61,58,57,66],[55,56,63,57,61,47],
	[52,61,73,58,54,49],[50,56,56,54,61,45],
	[54,70,61,58,57,66],[55,56,63,57,61,48]
]
const ICON=[158,112,100,166,150,137,129,141]
const BASE="101422 16172b 20253d 32354b 4c5169 6c718a 8a91a5 b8c1cd e1e7ec fff8e6 3e2b2e 614032 8e5b39 b58146 d09b55 f0bf73 f4db96 ffeabc"
const SCALE=["0d192a 11263c 193655 214968 2e5d80 376c92 568ca8 71a5bf 99c4d8 b2dce8 d8effb 174453 277482 4495a1 66c0cb a4edf2 d4fffc 424373 777db1 908fc6 bbc6e9",
	"130e1b 251824 312038 432742 62334a 7a3a4c 732139 a63340 c54148 e7584c fd8352 ffa865 ffeeb9 35203e 483352 66506e 7b5875 957693 c39a97 90254d d55269 ff8c8b eab993"]
var inks=[]
var errors=0
var exported=0

func _initialize():
	for phase in [2,3]:
		inks.clear()
		for token in (BASE+" "+SCALE[phase-2]).split(" "):
			var c=Color(token)
			inks.append(Vector3(c.r,c.g,c.b))
		for flight in [false,true]:
			var name="dragon%d"%phase+("_flight" if flight else "")
			var page=page_image(name)
			for i in 6:
				var img=cell(page,name,i,3,2)
				var w=DRAGON_WIDTHS[phase-2][i+(6 if flight else 0)]
				var filename="enemy/dragon%d"%phase+(FLIGHT[i] if flight else STANCES[i])
				save(filename,img,Vector2i(w,roundi(float(w)*img.get_height()/img.get_width())),0)
	for hero in 4:
		var name="hero%d"%hero
		var page=page_image(name)
		for i in 12:
			var img=cell(page,name,i,3,4)
			var idx=hero+(4 if i>=6 else 0)
			var h=H[idx][i%6]
			save("encore/p%d_%d"%[idx,i%6],img,Vector2i(roundi(float(h)*img.get_width()/img.get_height()),h),1)
	for k in 2:
		var name=["sigilA","sigilB"][k]
		var page=page_image(name)
		for i in 4:
			var img=cell(page,name,i,2,2)
			var span=ICON[k*4+i]
			var factor=float(span)/maxi(img.get_width(),img.get_height())
			save("encore/seal%d"%(k*4+i),img,Vector2i((Vector2(img.get_size())*factor).round()),2)
	print("Encore sprite compile • ",exported," written, ",errors," bounds or output errors")
	quit(1 if errors else 0)

func page_image(name):
	var a=Image.load_from_file(ProjectSettings.globalize_path(SRC+name+".png"))
	a.convert(Image.FORMAT_RGBA8)
	return a

func cell(page,name,i,cols,rows):
	var row=floori(float(i)/cols)
	var j=i%cols
	var w=page.get_width()/float(cols)
	var h=page.get_height()/float(rows)
	var rect=Rect2i(roundi(w*j),roundi(h*row),roundi(w*(j+1))-roundi(w*j),roundi(h*(row+1))-roundi(h*row))
	if CUTS.has(name):
		var borders=CUTS[name][row]
		rect.position.x=borders[j]
		rect.size.x=borders[j+1]-borders[j]
	var img=page.get_region(rect)
	var data=img.get_data()
	var lo=img.get_size()
	var hi=Vector2i.ZERO
	var threshold=103 if name.begins_with("sigil") else 135
	for y in rect.size.y:
		for x in rect.size.x:
			if data[(y*rect.size.x+x)*4+3]<threshold:continue
			lo.x=mini(lo.x,x);lo.y=mini(lo.y,y)
			hi.x=maxi(hi.x,x);hi.y=maxi(hi.y,y)
	if lo.x<=0 or lo.y<=0 or hi.x>=rect.size.x-1 or hi.y>=rect.size.y-1 or hi.x<=lo.x:
		printerr("Check source edge ",name," cel ",i," ",lo," / ",hi)
		errors+=1
	return img.get_region(Rect2i(lo,hi-lo+Vector2i.ONE))

func palette(v,mode):
	if mode>0:
		var raw=(v-Vector3.ONE*.47)*(1.11 if mode==1 else 1.06)+Vector3.ONE*.47
		var steps=29. if mode==1 else 24.
		raw=(raw*steps).round().clamp(Vector3.ZERO,Vector3.ONE*steps)/steps
		return Color(raw.x,raw.y,raw.z)
	var best=Vector3.ZERO
	var dist=100.
	for p in inks:
		var diff=p-v
		var d=diff.x*diff.x*.85+diff.y*diff.y+diff.z*diff.z*.75
		if d<dist:dist=d;best=p
	return Color(best.x,best.y,best.z)

func save(path,img,dims,mode):
	var dst=Image.create(dims.x+2,dims.y+2,false,Image.FORMAT_RGBA8)
	var step=Vector2(img.get_size())/Vector2(dims)
	for y in dims.y:
		for x in dims.x:
			var mid=Vector2(x+.5,y+.5)*step
			var rgb=Vector3.ZERO
			var weight=.0
			var brightest=Vector3.ZERO
			for sy in 4:
				for sx in 4:
					var uv=Vector2i(mid+Vector2(sx-1.5,sy-1.5)*step*.235)
					var sample=img.get_pixelv(uv)
					if sample.a<(.32 if mode==2 else .51):continue
					var v=Vector3(sample.r,sample.g,sample.b)
					var factor=2.2 if sx in [1,2] and sy in [1,2] else 1.
					rgb+=v*factor
					weight+=factor
					if v.length_squared()>brightest.length_squared():brightest=v
			if weight<(6.5 if mode==2 else 8.4):continue
			var tone=rgb/weight
			if mode==0 and brightest.length_squared()>1.66:tone=tone.lerp(brightest,.32)
			if mode==2:tone=tone.lerp(brightest,.32)
			dst.set_pixel(x+1,y+1,palette(tone,mode))
	if mode<2:
		var raw=dst.duplicate()
		for y in range(1,dims.y+1):
			for x in range(1,dims.x+1):
				var c=raw.get_pixel(x,y)
				if c.a<.5:continue
				if raw.get_pixel(x-1,y).a*raw.get_pixel(x+1,y).a*raw.get_pixel(x,y-1).a*raw.get_pixel(x,y+1).a<.5:
					if c.get_luminance()>.21:
						dst.set_pixel(x,y,palette(Vector3(.09,.092,.16)+Vector3(c.r,c.g,c.b)*(.25 if mode==1 else .2),mode))
	if dst.save_png("res://art/"+path+".png")!=OK:errors+=1
	else:exported+=1
