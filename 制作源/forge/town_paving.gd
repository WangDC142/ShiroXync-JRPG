extends SceneTree
## 风铃渡街面，错缝铺砌。面内只留大色块，法线只取自倒角。
const SIZE=160
const DEST="res://地图/风铃渡/风铃渡城镇/贴图/石板路/"
const ROWS=[
	[-7,22,57,85,125,153],
	[6,43,76,103,134,166],
	[-10,16,48,85,111,150],
	[4,40,72,99,133,164],
	[-12,20,55,79,116,148],
	[5,35,65,103,143,165],
	[-9,24,53,88,119,151],
	[6,39,74,106,138,166]]
const Y=[0,20,39,62,81,101,120,141,160]
const FACES=[
	["6b5b4d","867462","91806b","a49178","bba384"],
	["675446","826854","91775f","a78a6c","bda080"],
	["5e5046","756455","81705e","917f69","ac957b"],
	["67594c","807064","908072","a3917c","b4a28a"],
	["705948","886e57","987c61","ac9070","c3a783"],
	["594e45","726457","807061","918170","a69380"]]
const COLORS=[[1,0,3,2,4],[3,4,2,0,1],[0,2,1,3,5],[1,3,4,0,2],[2,0,5,1,3],[0,4,1,3,0],[3,2,0,1,5],[0,1,3,2,4]]
var heights=PackedFloat32Array()
func height_at(x,y):
	return heights[posmod(y,SIZE)*SIZE+posmod(x,SIZE)]
func _init():
	var paint=Image.create(SIZE,SIZE,false,Image.FORMAT_RGB8)
	var normal=Image.create(SIZE,SIZE,false,Image.FORMAT_RGB8)
	heights.resize(SIZE*SIZE)
	for y in SIZE:
		for x in SIZE:
			var u=x+.60*sin(TAU*y/40.0)+.44*sin(TAU*(x+y)/80.0)
			var v=y+1.30*sin(TAU*x/80.0)+.45*sin(TAU*(3*x-y)/80.0)
			v=fposmod(v,SIZE)
			if v>=SIZE:v=0.0
			var row=0
			while v>=Y[row+1]:row+=1
			var joints=ROWS[row]
			u=fposmod(u-joints[0],SIZE)+joints[0]
			if u>=joints[5]:u=joints[0]
			var col=0
			while u>=joints[col+1]:col+=1
			var seedval=row*5+col
			var left=u-joints[col]
			var right=joints[col+1]-u
			var top=v-Y[row]
			var bottom=Y[row+1]-v
			var side=minf(left,right)
			var end=minf(top,bottom)
			var cut=2.2+float((seedval*7)%4)*.64
			var edge=minf(minf(side,end),(side+end-cut)*.71)
			var color=Color("584c40") if edge>.22 else Color("493e34")
			if edge>.70:
				var face=FACES[COLORS[row][col]]
				var band=2
				var phase=seedval*2.79
				var facet=sin(u*.23+v*.12+phase)+.54*cos(v*.37-u*.08+phase)
				if facet>.90 and top<9.:band=3
				elif facet<-.80 and bottom<7.5:band=1
				if edge<2.1:
					band=4 if (top<2.12 or left<1.7) and facet>-.66 else 1
					if bottom<1.95 or right<1.48:band=0
				color=Color(face[band])
			paint.set_pixel(x,y,color)
			heights[y*SIZE+x]=smoothstep(.18,2.6,edge)
	for y in SIZE:
		for x in SIZE:
			var dx=height_at(x-1,y)-height_at(x+1,y)
			var dy=height_at(x,y-1)-height_at(x,y+1)
			var n=Vector3(dx*.40,dy*.40,1.).normalized()*.5+Vector3.ONE*.5
			normal.set_pixel(x,y,Color(n.x,n.y,n.z))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DEST))
	for pair in [[paint,"街道石板"],[normal,"街道石板法线"]]:
		pair[0].generate_mipmaps(pair[0]==normal)
		var result=ResourceSaver.save(ImageTexture.create_from_image(pair[0]),DEST+pair[1]+".res",ResourceSaver.FLAG_COMPRESS)
		if result!=OK:quit(1);return
	print("Paving baked")
	quit()
