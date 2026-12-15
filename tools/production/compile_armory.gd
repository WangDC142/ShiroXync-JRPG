extends "res://tools/production/compile_encore.gd"
## Extracted by alpha gutters, not uniform crops. Original sheets never enter
## the runtime PCK. Run with --headless --script <this file> -- --inspect.
const PAGES=["twin","heavy","sidearm","volley","staff","dagger","medic"]
const RAW="res://tools/production/armory/"
const HEIGHTS={
	"twin":[60,53,57,62,58,51,61,54,58,63,59,52],
	"heavy":[64,56,68,63,54,56,65,57,69,64,55,57],
	"sidearm":[60,54,57,63,54,48,61,58,59,64,56,50],
	"volley":[60,52,54,57,47,52,60,52,54,57,47,52],
	"staff":[60,53,71,55,48,62,60,53,71,55,48,62],
	"dagger":[60,49,52,60,54,50,61,50,54,61,56,51],
	"medic":[25,24,26,26,26,25]
}
func cuts(img,start,end,axis,n):
	var length=img.get_size()[axis]
	var sums=PackedInt32Array()
	sums.resize(length)
	var pix=img.get_data()
	var width=img.get_width()
	for y in range(start,end):
		for x in length:
			if pix[(y*width+x if axis==0 else x*width+y)*4+3]>134:sums[x]+=1
	var out=[0]
	for i in range(1,n):
		var target=roundi(float(i)*length/n)
		var delta=roundi(.25*length/n)
		var cost=INF
		var best=target
		for j in range(target-delta,target+delta):
			var score=absf(float(target-j))*.03
			for t in range(-6,7):score+=sums[j+t]*(7-abs(t))
			if score<cost:
				cost=score
				best=j
		out.append(best)
	out.append(length)
	return out

func _initialize():
	var inspect="--inspect" in OS.get_cmdline_user_args()
	var board=Image.create(126*6,96*13,false,Image.FORMAT_RGBA8)
	board.fill(Color("59647b"))
	for group in PAGES.size():
		var key=PAGES[group]
		var page=Image.load_from_file(ProjectSettings.globalize_path(RAW+key+".png"))
		page.convert(Image.FORMAT_RGBA8)
		var rows=2 if key=="medic" else 4
		var v=cuts(page,0,page.get_width(),1,rows)
		for row in rows:
			var h=cuts(page,v[row],v[row+1],0,3)
			var desc=""
			for j in 3:
				var i=row*3+j
				var rect=Rect2i(h[j],v[row],h[j+1]-h[j],v[row+1]-v[row])
				var src=cell(page.get_region(rect),key+" "+str(i),0,1,1)
				var high=HEIGHTS[key][i]
				var dims=Vector2i(roundi(float(high)*src.get_width()/src.get_height()),high)
				desc+=" %s"%str(src.get_size())
				var filename="armory/%s_%02d"%[key,i]
				save(filename,src,dims,1)
				var sprite=Image.load_from_file(ProjectSettings.globalize_path("res://art/"+filename+".png"))
				var at=Vector2i(126*(i%6),96*(group*2+int(i>=6)))
				board.fill_rect(Rect2i(at,Vector2i(125,95)),Color("3d465b") if i%2 else Color("32394a"))
				board.fill_rect(Rect2i(at+Vector2i(5,86),Vector2i(115,1)),Color("70869c"))
				board.blend_rect(sprite,Rect2i(Vector2i.ZERO,sprite.get_size()),at+Vector2i(63-sprite.get_width()/2,87-sprite.get_height()))
			if inspect:print(key," ",v[row],"..",v[row+1],"  ",h,"   ",desc)
	if inspect:
		board.resize(board.get_width()*2,board.get_height()*2,Image.INTERPOLATE_NEAREST)
		board.save_png(ProjectSettings.globalize_path("res://../armory_review.png"))
	print("ARMORY compiled=",exported," errors=",errors)
	quit(int(errors>0 or exported!=78))
