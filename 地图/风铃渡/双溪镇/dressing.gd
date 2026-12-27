extends RefCounted
## Attachments share existing posts and lintels. They never enter the walk grid.
const BASKET=preload("res://地图/风铃渡/双溪镇/小品/垂花灯篮.glb")
const FLAGS=preload("res://地图/风铃渡/双溪镇/小品/悬铃彩绳.glb")
const SIGN=preload("res://地图/风铃渡/双溪镇/小品/鎏边店额.glb")
const SIGNS={"P03":Vector3(-2.46,3.53,4.27),"P12":Vector3(-2.46,3.53,4.27),
	"P06":Vector3(0.,2.68,5.12),"P15":Vector3(0.,2.68,5.12)}
static func install(host):
	var font=SystemFont.new()
	font.font_names=PackedStringArray(["Microsoft YaHei UI","Microsoft YaHei","Noto Sans CJK SC"])
	font.font_weight=650
	for id in SIGNS:
		var house=host.get_node("Houses/"+id)
		var board=SIGN.instantiate()
		house.get_node("Front").add_child(board)
		board.position=SIGNS[id]
		var nameplate=Label3D.new()
		nameplate.text=house.get_meta("title")
		nameplate.font=font
		nameplate.font_size=52
		nameplate.pixel_size=.0073
		nameplate.outline_size=5
		nameplate.modulate=Color("ffe5ac")
		nameplate.outline_modulate=Color("422518")
		nameplate.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
		nameplate.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		nameplate.position=Vector3(0,.007,.115)
		nameplate.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		board.add_child(nameplate)
	var posts={}
	for prop in host.get_node("Street/Furnishings").get_children():
		if not prop.name.begins_with("河灯_"):continue
		var number=int(prop.name.get_slice("_",1))
		posts[number]=prop
		if number in [44,46,48,50,52,54,56,58,59,60,61,62,63,64,65,66,67,68,69,75,78,80,81,82,83]:
			var basket=BASKET.instantiate()
			prop.add_child(basket)
			basket.position.y=2.23
			if number in [44,48,52,58,59,60,62,64,66,68,75,80,81]:basket.rotation.y=PI
	var ornaments=Node3D.new()
	ornaments.name="桥头铃索"
	host.get_node("Street").add_child(ornaments)
	for pair in [[44,46],[48,50],[52,54],[60,61],[68,69]]:
		var a=posts[pair[0]].position
		var b=posts[pair[1]].position
		var strand=FLAGS.instantiate()
		ornaments.add_child(strand)
		strand.position=(a+b)*.5+Vector3.UP*3.17
		strand.rotation.y=-atan2(b.z-a.z,b.x-a.x)
		strand.scale.x=a.distance_to(b)/8.
