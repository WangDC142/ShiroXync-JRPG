extends RefCounted
## Small inventory sprites plotted at 54 x 54. Ink coordinates are shared by
## the large inspection print, the 32 px list glyph and field pickups.
const SIZE=54
const BLACK=Color("0f1728")
const DEEP=Color("23314b")
const IRON=Color("4a637b")
const SILVER=Color("8eaac3")
const SNOW=Color("d8edf6")
const WHITE=Color("fff6dc")
const BRASS=Color("a56642")
const GOLD=Color("e8ac5c")
const LIT=Color("ffdf8d")
const ICE=Color("64d5e7")
const SEA=Color("34799d")
const INK=Color("152139")
const RED=Color("d84939")
const CORAL=Color("fe7852")
const RUST=Color("962e36")
const MOSS=Color("378074")
const TEA=Color("99d995")
const GLOW=Color("abffef")
const PINK=Color("db78ae")
const VIOLET=Color("694e91")
var image:Image
var icons={}
func fill(x,y,w,h,c):
	image.fill_rect(Rect2i(x,y,w,h),c)
func pixel(x,y,c):
	if x>=0 and x<SIZE and y>=0 and y<SIZE:image.set_pixel(x,y,c)
func line(x,y,bx,by,c,width=1):
	var n=maxi(1,maxi(absi(x-bx),absi(y-by)))
	for k in n+1:
		var f=float(k)/n
		var v=roundi(lerpf(x,bx,f));var u=roundi(lerpf(y,by,f))
		fill(v,u,width,width,c)
func path(values,c,w=1):
	for i in range(2,values.size(),2):line(values[i-2],values[i-1],values[i],values[i+1],c,w)
func poly(values,c):
	var pts=PackedVector2Array()
	var low=SIZE;var high=0;var left=SIZE;var right=0
	for j in range(0,values.size(),2):
		pts.append(Vector2(values[j],values[j+1]))
		left=mini(left,values[j]);right=maxi(right,values[j]);low=mini(low,values[j+1]);high=maxi(high,values[j+1])
	for y in range(low,high+1):
		for x in range(left,right+1):
			if Geometry2D.is_point_in_polygon(Vector2(x+.5,y+.5),pts):pixel(x,y,c)
func disk(x,y,rx,ry,c):
	for j in range(-ry,ry+1):
		var w=roundi(sqrt(maxf(.0,1.-pow(float(j)/ry,2.)))*rx)
		fill(x-w,y+j,w*2+1,1,c)
func sparkle(x,y,c=WHITE):
	fill(x-2,y,5,1,c);fill(x,y-3,1,7,c)
func texture(id):
	if icons.has(id):return icons[id]
	image=Image.create_empty(SIZE,SIZE,false,Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	match id:
		"kit":case_kit()
		"soda":drink()
		"gel":capsule()
		"meal":soup()
		"fragment":shard()
		_:
			if id.begins_with("r"):watch(id)
			elif id.begins_with("c"):core(id)
			elif id.begins_with("a"):coat(id)
			else:shard()
	var original=image.duplicate()
	for y in range(1,SIZE-1):
		for x in range(1,SIZE-1):
			if original.get_pixel(x,y).a>.0:continue
			for v in [Vector2i.UP,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.LEFT]:
				if original.get_pixel(x+v.x,y+v.y).a>.0:
					pixel(x,y,BLACK);break
	image.resize(SIZE*7,SIZE*7,Image.INTERPOLATE_NEAREST)
	image.generate_mipmaps()
	icons[id]=ImageTexture.create_from_image(image)
	return icons[id]
func case_kit():
	path([18,17,18,11,20,9,30,9,32,11,32,16],BLACK,4)
	path([19,16,19,11,21,10,30,10,33,11,33,15],SILVER,2)
	fill(22,10,8,2,SNOW)
	poly([6,19,10,15,43,15,48,19,48,39,43,44,10,44,6,40],RUST)
	poly([6,20,11,16,40,16,43,18,43,38,40,41,9,41,6,38],RED)
	poly([8,19,12,16,41,16,45,18,41,22,8,22],CORAL)
	fill(11,17,29,1,WHITE);fill(7,22,2,14,CORAL)
	fill(10,36,31,4,RUST);fill(8,29,35,2,DEEP)
	for x in [11,36]:
		fill(x,21,4,20,DEEP);fill(x+1,21,2,19,IRON)
		fill(x-1,25,6,8,INK);fill(x,26,4,5,SILVER);fill(x+1,26,2,3,SNOW)
		fill(x+1,29,2,2,IRON);fill(x,34,4,2,BRASS)
	fill(18,24,15,12,RUST);fill(19,24,13,10,RED)
	fill(23,23,5,13,SNOW);fill(19,27,13,5,SNOW)
	fill(23,23,4,12,WHITE);fill(19,27,12,4,WHITE)
	line(44,22,45,20,CORAL);fill(44,25,3,4,RED)
	fill(13,42,6,2,BLACK);fill(34,42,6,2,BLACK)
func drink():
	poly([21,10,33,10,34,16,40,22,40,42,37,47,17,47,14,42,14,22,21,16],SEA)
	poly([22,10,32,10,32,17,38,22,38,41,36,45,18,45,16,41,16,22,22,17],ICE)
	poly([22,11,30,11,30,17,35,22,35,42,18,42,18,22,23,16],GLOW)
	fill(20,7,14,6,DEEP);fill(21,7,12,4,GOLD)
	for i in range(22,34,3):fill(i,8,1,4,BRASS)
	fill(21,7,10,1,LIT);fill(23,15,8,2,SILVER)
	fill(16,25,22,17,MOSS);fill(17,24,18,17,TEA)
	poly([16,25,36,25,37,31,16,38],Color("dce3ac"))
	disk(27,32,7,7,MOSS);disk(27,32,6,6,WHITE);disk(27,32,5,5,GOLD)
	for d in [[0,4],[0,-4],[4,0],[-4,0],[3,3],[-3,-3],[3,-3],[-3,3]]:line(27,32,27+d[0],32+d[1],WHITE)
	path([18,24,18,21,22,17],WHITE,2)
	fill(18,26,2,12,GLOW);fill(17,41,6,1,SNOW);fill(35,19,2,2,WHITE)
func capsule():
	disk(21,38,10,10,IRON);disk(35,16,10,10,RED)
	poly([12,34,26,11,43,22,29,44],IRON)
	disk(20,37,9,9,SNOW)
	poly([12,33,22,19,36,29,28,43],SNOW)
	poly([19,23,27,10,43,22,36,33],RED)
	path([19,23,25,26,31,30,35,32],RUST,2)
	path([26,9,32,6,37,6,41,9],CORAL,2)
	path([15,32,20,25],WHITE,3);path([22,21,29,11,33,9,36,9],WHITE,2)
	path([13,39,17,43,22,44,26,43,32,34],SILVER,2)
	path([37,28,43,19,43,15],RUST,2)
	fill(33,13,3,9,WHITE);fill(30,16,9,3,WHITE)
func soup():
	path([15,18,13,15,16,11,15,8],SILVER,2)
	path([23,17,21,13,24,9,23,5],SNOW,2)
	path([29,17,28,13,30,11],SILVER,2)
	fill(18,42,18,5,RED);fill(20,44,14,2,RUST)
	poly([5,25,49,25,46,33,39,41,32,44,21,44,13,41,8,35],IRON)
	poly([5,24,46,24,44,32,37,40,29,42,20,42,12,38,7,31],SNOW)
	poly([6,26,47,26,45,32,39,37,14,37,9,33],RED)
	disk(27,25,22,7,SNOW);disk(27,25,20,5,BRASS)
	disk(26,25,18,4,GOLD)
	for k in range(4):
		var x=11+3*k
		path([x,26,x+2,23,x+7,28,x+9,23],LIT)
	disk(33,24,6,4,WHITE);disk(33,24,3,3,CORAL)
	fill(16,20,6,4,MOSS);fill(14,19,4,2,TEA)
	fill(23,24,5,2,MOSS)
	line(35,21,45,5,BRASS,2);line(38,21,50,8,GOLD,2)
	line(36,20,45,5,LIT);line(39,21,50,8,WHITE)
	path([8,28,12,30,20,31,30,31],WHITE);fill(13,32,2,3,CORAL)
	for x in [17,26,35]:
		path([x-3,34,x,36,x+3,34],LIT)
func core(id):
	var tint=ICE if id=="c1" else (PINK if id=="c2" else (CORAL if id=="c3" else TEA))
	var edge=SEA if id=="c1" else (VIOLET if id=="c2" else (RUST if id=="c3" else MOSS))
	for k in range(6):
		var q=11+k*6
		fill(q,4,3,46,BRASS);fill(q,4,2,44,GOLD)
		fill(4,q,46,3,BRASS);fill(4,q,44,2,GOLD)
		fill(4,q,7,1,LIT);fill(q,4,1,7,LIT)
	poly([9,13,13,9,41,9,45,13,45,41,41,45,13,45,9,41],BLACK)
	poly([10,13,13,10,40,10,44,14,44,39,40,43,13,43,10,40],IRON)
	fill(12,12,30,29,INK)
	fill(15,16,24,23,edge);fill(16,17,22,21,DEEP)
	for k in [13,39]:
		for j in [13,39]:fill(k,j,2,2,GOLD)
	poly([26,16,37,22,37,32,26,38,17,32,17,22],tint)
	poly([26,19,34,23,34,31,26,35,20,31,20,23],edge)
	poly([30,19,21,28,26,28,23,35,33,25,28,25],WHITE)
	path([11,17,11,12,14,11,31,11],SILVER)
	path([13,23,13,33,16,36,21,36],tint);path([40,32,40,21,38,18,35,18],tint)
	fill(19,20,3,2,WHITE)
func coat(id):
	var c=Color("627c91") if id=="a1" else (Color("c68b55") if id=="a2" else Color("415480"))
	var edge=Color("324459") if id!="a3" else Color("333350")
	poly([16,13,19,7,35,7,38,13,44,16,50,34,42,39,37,31,40,47,28,45,25,42,22,45,13,47,16,31,11,39,4,35,10,16],edge)
	poly([11,17,18,14,21,9,33,9,36,14,43,17,47,32,41,34,36,24,34,32,38,43,28,42,26,38,23,42,15,44,18,32,17,24,12,34,6,33],c)
	poly([19,12,26,17,35,11,30,39,25,43,22,31],DEEP)
	poly([18,8,24,6,33,6,37,10,31,15,26,16,21,15],SILVER)
	poly([21,9,31,8,34,10,29,13,25,14,20,12],DEEP)
	path([16,14,20,18,23,20,26,29,29,21,36,14],SNOW,2)
	path([10,20,15,16,17,16],SILVER,2);path([12,24,8,31],SILVER,2)
	path([39,19,44,29],IRON,2)
	fill(26,27,2,16,BLACK);fill(26,26,1,13,GOLD)
	fill(17,32,20,4,DEEP);fill(24,32,5,4,BRASS);fill(25,32,3,2,LIT)
	for x in [8,41]:fill(x,32,5,2,RED)
	fill(30,23,6,5,INK);line(31,26,34,24,ICE,2)
	path([15,43,22,41,24,39],SILVER);path([29,41,37,43],IRON)
func shard():
	poly([6,27,13,16,21,24,25,44,13,42],VIOLET)
	poly([6,27,13,16,13,32,21,44],PINK)
	poly([15,22,30,5,40,12,35,39,25,48],SEA)
	poly([15,22,30,5,26,27,24,45],ICE)
	poly([15,22,30,5,24,19],WHITE)
	poly([30,5,40,12,26,27],GLOW)
	poly([26,27,40,12,33,31],SEA)
	poly([25,47,33,31,39,22,48,22,43,37],VIOLET)
	poly([25,47,33,31,41,21,43,30],PINK)
	poly([34,31,41,21,48,22],SNOW)
	sparkle(20,14);sparkle(38,32);pixel(9,18,WHITE)
func watch(id):
	if id in ["r2","r8"]:
		for k in range(2):
			var x=16+k*20;var y=12+k*5
			disk(x,y,6,7,BRASS);disk(x,y-1,5,6,GOLD);disk(x,y,4,5,DEEP)
			fill(x-1,y+4,3,7,LIT)
			poly([x,y+8,x+8,y+18,x+5,y+26,x,y+30,x-6,y+25,x-8,y+18],SEA)
			poly([x,y+8,x+5,y+19,x-3,y+25,x-8,y+18],ICE)
			poly([x,y+8,x-3,y+22,x-7,y+18],GLOW)
			poly([x,y+8,x+8,y+18,x+3,y+16],SNOW)
			poly([x+4,y+20,x+6,y+24,x,y+30],VIOLET)
			sparkle(x-4,y+15)
		return
	if id=="r7":
		path([24,16,16,10,17,6,25,8,27,12,33,6,40,7,38,13,30,15],RED,3)
		disk(27,39,4,5,BRASS);disk(26,39,3,4,GOLD)
		poly([8,36,15,30,16,20,19,15,24,13,30,13,37,17,39,26,40,31,46,36,46,40,8,40],BRASS)
		poly([10,36,16,31,18,19,23,15,31,15,35,19,35,25,39,33,44,36],GOLD)
		fill(11,36,31,2,LIT);fill(10,39,34,1,DEEP)
		path([17,30,20,19,24,16],WHITE,2)
		path([18,28,25,30,35,29],BRASS,2)
		fill(24,20,5,8,SEA);fill(25,20,2,6,ICE);sparkle(25,21);return
	var rim=GOLD if id not in ["r3","r4"] else SILVER
	var face=Color("32475b") if id in ["r1","r6"] else VIOLET
	disk(27,10,6,7,BRASS);disk(27,9,5,6,rim);disk(27,9,3,4,INK)
	fill(22,11,10,6,BRASS);fill(23,11,8,3,LIT)
	disk(27,30,19,19,BRASS);disk(27,29,18,18,rim)
	disk(27,29,16,16,LIT);disk(27,29,15,15,INK);disk(27,29,13,13,face)
	for j in 12:
		var v=Vector2.UP.rotated(j*PI/6.)
		var q=Vector2(27.,29.)+v*12.
		var v2=q-v*(3. if j%3==0 else 1.)
		line(roundi(q.x),roundi(q.y),roundi(v2.x),roundi(v2.y),WHITE)
	if id in ["r1","r6"]:
		line(26,29,21,24,rim,2)
		line(27,29,33,21,WHITE,2)
		line(26,30,30,36,CORAL)
		disk(27,29,2,2,BRASS);pixel(27,28,WHITE)
	else:
		poly([27,19,31,26,36,29,31,32,27,40,24,32,17,29,24,26],GLOW)
		poly([27,19,27,40,24,32,17,29,24,26],ICE)
		disk(27,29,3,3,SEA);sparkle(27,29)
	path([11,25,14,19,20,14],WHITE)
	sparkle(14,19);sparkle(39,40)
