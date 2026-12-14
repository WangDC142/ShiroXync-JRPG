extends SceneTree
## Godot offline art compiler. The source sheets are preserved untouched.
## It crops each prop, weights subpixels by coverage, then fixes one shared
## palette per material group. No black under-matte is mixed into lit edges.
const Parts=preload("res://game/fixture_parts.gd")
const ROOT="res://tools/production/fixtures/"
const BOXES=[
	["wayside",[
		[16,0,418,620],[460,0,812,622],[908,0,1196,620],
		[1,649,439,1254],[442,645,802,1254],[817,624,1254,1254]]],
	["riverworks",[
		[0,0,511,512],[512,0,1024,512],[0,512,512,1024],
		[512,512,1024,1024],[0,1024,512,1536],[512,1024,1024,1536]]],
	["reliquary",[
		[0,0,1199,578],[10,586,224,1303],[272,732,630,1303],
		[639,590,974,1303],[992,579,1199,1303]]],
	["workshop",[
		[0,0,512,512],[512,0,1024,512],[1024,0,1536,512],
		[0,512,512,1024],[512,512,1024,1024],[1024,512,1536,1024]]]
]
# A limited range of shadow hues is shared with the old snowy pavement.
# Small clusters keep all their highlights even on a narrow iron railing.
const SWATCHES=[
	"110f1b","1b1928","242232","2e2c40","39364a","484358","57556a","6b697e","7e8199","9699ae","acb2ca","c3c8df","d6dff1","ebeff7","fff8e7",
	"201723","31222a","422d31","52393a","604442","755145","865d48","95684d","af7d59","c89165","daaa76","e6c18d","f1d69d","ffe0ad",
	"2b2b3e","363a4d","40485b","4c566c","5c6880","758196","8c9cb0","a1b5c8","bbd3dc","d4eaf1",
	"221e2a","382d32","4c3e3d","605051","765f56","8e735e","a5896e","c0a889","debc91","edd7b3","fff2ce",
	"462536","65303a","863940","a44e45","ca6550","d48149","f69042","ffb957","ffda7e","fff1a7","fff9e1",
	"232844","303663","3e4c7e","4a6090","5875a7","689bce","82c4d9","9ce3eb","b9f3f2","2d4446","4e6862","748371","94a28e"
]
var palette=PackedVector3Array()
var cube={}
func palette_color(c):
	var index=(clampi(int(c.x*63.),0,63)<<12)|(clampi(int(c.y*63.),0,63)<<6)|clampi(int(c.z*63.),0,63)
	if cube.has(index):return cube[index]
	var score=INF
	var closest=Vector3.ZERO
	for tone in palette:
		var d=(tone-c)*Vector3(.96,1.15,.93)
		if d.length_squared()<score:
			score=d.length_squared()
			closest=tone
	var color=Color(closest.x,closest.y,closest.z,1.)
	cube[index]=color
	return color
func bounds(source,raw):
	var l=raw[2];var r=raw[0];var t=raw[3];var b=raw[1]
	for y in range(raw[1],raw[3]):
		for x in range(raw[0],raw[2]):
			if source.get_pixel(x,y).a<.59:continue
			l=mini(x,l);t=mini(y,t);r=maxi(r,x);b=maxi(b,y)
	return Rect2i(l,t,r-l+1,b-t+1)
func sample(src,rect,size,ix):
	var dst=Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	var dl=Vector2(rect.size)/Vector2(size)
	var offset=Vector2(rect.position)
	for y in size.y:
		for x in size.x:
			var corner=offset+Vector2(x,y)*dl
			var weighted=Vector3.ZERO
			var center=Vector3.ZERO
			var total=.0
			var weight=.0
			var center_mass=.0
			for a in 5:
				for b in 5:
					var pos=corner+Vector2(b+.5,a+.5)*dl*.2
					var c=src.get_pixel(int(pos.x),int(pos.y))
					if c.a<.183:continue
					var color=Vector3(c.r,c.g,c.b)
					var opacity=smoothstep(.105,.892,c.a)
					var focus=opacity*(1.-float((a-2)*(a-2)+(b-2)*(b-2))*.104)
					weighted+=opacity*color
					total+=opacity
					center+=focus*color
					center_mass+=focus
			if total< (7.35 if ix in [2,7,15,16] else 10.17):continue
			var dye=weighted/total
			dye=dye.lerp(center/center_mass,1.26)
			# Restore the edge after area sampling without adding a light fringe.
			dye=(dye-Vector3.ONE*.409)*1.127+Vector3.ONE*.403
			if total<16.54:dye*=.825
			dst.set_pixel(x,y,palette_color(dye))
	return dst
# Original ledger, key, bread, earthenware, books and the old signal box.
# One character corresponds to one physical texel in the completed model.
const INKS={"#":"201723","d":"422d31","x":"604442","m":"865d48","b":"c89165","h":"e6c18d","w":"fff2ce","s":"8c9cb0","g":"4e6862","n":"242232","r":"863940","o":"d48149","c":"82c4d9","a":"9ce3eb","j":"3e4c7e","l":"c3c8df","i":"4c566c","p":"765f56"}
const INLAYS=[
	["..#####..","..#hbm#..","..dxmx#..","..#sln#..","..#sii#..",".nslsiid.","nllpsiign","nsppppmgn","nwhhhhbgn","nlbmbbbgn","nhhhhhmgn","nssiiiggn","nlsiiiggn",".niggggn.","..nnnnn.."],
	["......###......",".####.dhm#.nnn.","#hbmm#dbo#nlji#","#mbxx#drr#ngiin","#dddx#drr#nbhmn","#bhbm#dbb#ngiin","#mbxx#drr#nliin","#mbxx#drr#ngiin","#mmxx#dhb#ngiin","#mmxx#drr#nsjin","#mxxx#drr#ngjin","#bhbm#dhb#nbbmn","#dddx#drm#ngiin","#mmxx#dxx#ngggn","###############"],
	["....ddddd....","..ddbhhbmdd..",".dbohwombhb#.","dbhhbomhhbom#","dohobhhbobom#","dmobbboooxxx#",".dxmmmmxxdd#.","..#########.."],
	["..xxxxxxx.......xxxxxxx..",".xbwwwhhhbxx.xxbhhhwwwbx.","#bwhhhwhhhbbxbbhhwhhhwhb#","#bwmmmmhhhhbxhhhhmmmmwhb#","#bwhhhhhhbhbxhhhhhhhhwhb#","#bwhmmbmhhbbxbhmmbmhhwhb#","#bwhhhhhhhbbxbhhhhhhhwhb#","#bhhmbbhhhhbxhhhmmbbhhhb#","#bhhhhhhbbhbxhbbhhhhhhhb#","#mbbbbhhhhhbxhhhhhhbbbbm#","#rxddddxmbbmxmbbmxdxxdxr#","#drrrdddxdrrrddxdddrrrdd#",".#######################."],
	["..ddd..",".dbhb#.","dbwmbm#","dhx#xm#","dbm#xm#",".dxmm#.","..db#..","..dh#..","..db#..","..dhm#.","..dxbm#","..db#m#","..db##.","..###.."],
	["...nnnnnnnnnnnnnnnnnnnnnnnnnnn...","..nhmmmxmbhbbmbmhmbmbbhbmxxmmhn..",".nmhsiiiiggjjjjjjjjjjjggiiiishmn.","nhmiiiiinnnnnnnnnnnnnnnnniiixmmhn","nbidxxdnjbcgiijibgcgbijjndxxddibn","nmi#hm#njcwagigbcawacbgjn#mh#dimn","nxidoxdnijcgiijijgcgijijnxdxddixn","nmiinninnnnnnnnnnnnnnnnnnninniimn","nbohbmxmbmxmpmmxhxmmxmxbmxxmbhobn",".nrdxdddddxxmxxmbmxxmxxdddddxdrn.",".nnnnnnnnnnnnnnnnnnnnnnnnnnnnnnn.","..ndxxxdddddddxmpmxddddddxxxddn..","..nmhhmxxxxxxxxdxdxxxxxxxxmhhmn..","...nnnnnnnnnnnnnnnnnnnnnnnnnnn..."],
	["...xxxxx...","..xhbmbmx..","..dxmmbxd..",".dmmmmmmxd.","dmbhhhbmmxd","doxmmbmmxxd","dohmbmmmxxd","dmbhwhhbmxd","dmohhbhbmxd","dmmbbhbmmxd","dmoxmmxxdxd",".dmmxxxddd.",".dxddddddd.","..#######.."]
]
func _initialize():
	for swatch in SWATCHES:
		var c=Color(swatch)
		palette.append(Vector3(c.r,c.g,c.b))
	var rows=ceili(float(Parts.SIZE.size())/Parts.ACROSS)
	var atlas=Image.create(Parts.TILE*Parts.ACROSS,Parts.TILE*rows,false,Image.FORMAT_RGBA8)
	var i=0
	for group in BOXES:
		var sheet=Image.load_from_file(ProjectSettings.globalize_path(ROOT+group[0]+".png"))
		for raw in group[1]:
			var crop=bounds(sheet,raw)
			var tex=sample(sheet,crop,Parts.SIZE[i],i)
			var p=Parts.origin(i)
			atlas.blit_rect(tex,Rect2i(Vector2i.ZERO,tex.get_size()),p)
			print("FIXTURE ",i," ",Parts.Part.keys()[i]," ",crop," -> ",tex.get_size())
			i+=1
	for pattern in INLAYS:
		var origin=Parts.origin(i)
		assert(pattern.size()==Parts.SIZE[i].y)
		for y in pattern.size():
			var row=pattern[y]
			assert(row.length()==Parts.SIZE[i].x)
			for x in row.length():
				var code=row[x]
				if code!=".":atlas.set_pixelv(origin+Vector2i(x,y),Color(INKS[code]))
		print("INLAY ",i," ",Parts.Part.keys()[i]," ",Parts.SIZE[i])
		i+=1
	assert(i==Parts.SIZE.size())
	var save=atlas.save_png(ProjectSettings.globalize_path("res://art/joinery.png"))
	print("ATLAS ",i," palette=",palette.size()," write=",save)
	quit(save)
