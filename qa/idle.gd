extends Node
## GPU readback of every party pose and villager. Mounted on the actual
## gameplay quads, the image must stay byte-identical under translations in
## screen space once the integer displacement has been factored out.
var app
var baseline
var origin
var out=""
var errors=0
var moves=0
var samples=0
var poses=0
const OFFSETS=[Vector2.ZERO,Vector2(1.26,-.86),Vector2(-3.718,1.39),Vector2(.275,4.773),Vector2(-6.78,-3.162)]
func _ready():call_deferred("run")
func compare(key,frame):
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	var img=get_viewport().get_texture().get_image()
	var rect=img.get_used_rect()
	if rect.size.x<5 or rect.size.y<8 or rect.size.x>img.get_width()*.748:
		printerr("UNEXPECTED EXTENT ",key," ",rect);errors+=1;return false
	var cut=img.get_region(rect)
	if frame==0:
		poses+=1;baseline=cut;origin=rect.position
		if key in ["0_0","2_run8","npc3"] and out!="":cut.save_png(out.path_join(key+".png"))
	else:
		samples+=1
		if origin!=rect.position:moves+=1
		if baseline.get_size()!=cut.get_size() or baseline.get_data()!=cut.get_data():
			if errors<6:printerr("DIFF ",key," ",frame," ",rect)
			errors+=1
	return true
func run():
	var args=OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--out="):out=a.substr(6)
	var all="--all" in args
	app.environment.hide();app.weather.hide();app.focus.hide();app.interface.hide()
	get_viewport().transparent_bg=true
	var p=app.travellers[0]
	for u in app.cast:u.node.hide();u.shadow.hide()
	p.node.show();p.node.basis=app.camera.basis
	var base=app.eye_pos
	for j in 3:await get_tree().process_frame
	RenderingServer.force_draw(false)
	var actual=get_viewport().get_texture().get_image().get_size()
	var factor=app.camera_width()/actual.x
	print("PIXEL FIELD ",actual)
	var keys=app.sprites.keys()
	if not all:keys=["0_0","0_1","0_run7","1_0","1_4","1_run11","2_0","2_7","2_run8","3_0","3_8","3_run3"]
	for k in 8:keys.append("npc"+str(k))
	for key in keys:
		var guest=key.begins_with("npc")
		var tex=app.CitizenAtlas if guest else app.sprites[key]
		var src=Vector4(0.,0.,1.,1.)
		if guest:
			var index=int(key.substr(3))
			src=Vector4((index%4)*.25,floorf(index*.25)*.5,.25,.5)
		var h=1.041 if guest else [.998,.989,1.034,.988][int(key.substr(0,1))]
		if "run" in key:h*=.916
		p.quad.size=Vector2(h*tex.get_width()/tex.get_height()*src.z/src.w,h)
		p.mat.set_shader_parameter("art",tex)
		p.mat.set_shader_parameter("source",src)
		p.mat.set_shader_parameter("guest",guest)
		p.mat.set_shader_parameter("mirror",int(key.right(1))%2==1)
		for i in OFFSETS.size():
			var o=OFFSETS[i]
			p.node.position=base+(app.X*o.x+app.lens_up*o.y)*factor
			if not await compare(key,i):break
	# Re-use the real roaming cards with both orientations and at their own
	# in-world size. The idle offset must not create a moving screen pattern.
	if all:
		p.node.hide()
		app.load_district(3,app.START[3],2)
		app.environment.hide();app.weather.hide();app.focus.hide();app.interface.hide()
		for member in app.cast:member.node.hide();member.shadow.hide()
		for m in app.roamers:m.unit.node.hide();m.unit.shadow.hide()
		base=app.eye_pos
		factor=app.camera_width()/actual.x
		for m in app.roamers:
			var card=m.unit
			card.node.show();card.node.basis=app.camera.basis
			var sequence=[]
			for key in app.trail_cels:
				if key==m.kind or key.begins_with(m.kind+"_"):sequence.append(key)
			if sequence.size()<(12 if m.kind in app.BeastMotion.LOOPS else 6):printerr("MISSING CEL ",m.kind);errors+=1
			for key in sequence:
				var tex=app.trail_cels[key]
				var h=card.base_h*app.BeastMotion.ratio(app.trail_cels,m.kind,key)
				card.quad.size=Vector2(h*tex.get_width()/tex.get_height(),h)
				card.mat.set_shader_parameter("art",tex)
				for mirror in 2:
					card.mat.set_shader_parameter("mirror",mirror==1)
					for j in OFFSETS.size():
						var o=OFFSETS[j]
						card.node.position=base+(app.X*o.x+app.lens_up*o.y)*factor
						if not await compare("trail_"+m.id+"_"+key+"_"+str(mirror),j):break

			card.node.hide()
	if moves<poses*2:printerr("NO TRANSLATION");errors+=1
	print("PIXEL CHECK DONE poses=",poses," comparisons=",samples," shifted=",moves," errors=",errors)
	get_tree().quit(0 if errors==0 else 1)
