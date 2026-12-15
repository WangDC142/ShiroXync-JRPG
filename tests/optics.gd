extends Node
## Pixel audit on the actual Godot spatial renderers. A second test covers
## every field walk pose, all nine enemy designs and resident and commuter frames.
var app
var dst=""
var samples=0
var poses=0
var size_changes=0
var max_diff=0.
var errors=0
var non_identical=0
var raw_errors=0
var worst=0.
var sums=0.
var mobile=false
var debug_key=""
var original:Image
var audit_origin:Rect2i
var complete=0
const OFFSETS=[Vector2(0.,.0),Vector2(1.19,-1.33),Vector2(1.51,2.62),Vector2(-2.61,.74),Vector2(3.677,3.12),Vector2(-3.317,-5.52),Vector2(-3.991,4.301),Vector2(-.75,.32),Vector2(5.72,-2.91)]
func _ready():
	call_deferred("run")
func save_image(n):
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	var im=get_viewport().get_texture().get_image()
	im.save_png(dst.path_join(n+".png"))
func check(ok,msg):
	if not ok:
		errors+=1
		printerr("OPTICS FAILURE ",msg)
func compare(key,t):
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	var im=get_viewport().get_texture().get_image()
	var rect=im.get_used_rect()
	if rect.size.x<5 or rect.size.x>im.get_width()*.84 or rect.size.y<=3:
		printerr("Unexpected sprite bounds ",key," ",rect)
		errors+=1
		return false
	var crop=im.get_region(rect)
	if t==0:
		original=crop
		audit_origin=rect
		poses+=1
		if key in ["dragon_alt","field_hero0_1","bear","wolf","h0","h5","h7","field_dragon_alt"]:
			crop.save_png(dst.path_join(key+"_origin.png"))
		return true
	samples+=1
	if original==null or crop.get_size()!=original.get_size():
		size_changes+=1
		printerr("SIZE ",key," ",t," ",original.get_size() if original else null," -> ",crop.get_size())
		return true
	if rect.position!=audit_origin.position:complete+=1
	# Compare the entire aligned RGBA buffer first. If any byte changed, also
	# compute the engine's published image error metrics for investigation.
	if original.get_data()!=crop.get_data():
		non_identical+=1
		var scores=original.compute_image_metrics(crop,false)
		var d=float(scores.mean)
		worst=maxf(worst,d)
		max_diff=maxf(max_diff,scores.max)
		sums+=d
		if non_identical<5:
			crop.save_png(dst.path_join(key+"_offset"+str(t)+".png"))
			print("DIFF ",key," ",t," ",scores)
	return true
func run():
	dst=ProjectSettings.globalize_path("user://optics")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):dst=arg.substr(6)
	DirAccess.make_dir_recursive_absolute(dst)
	app.set_process(false)
	app.set_process_input(false)
	app.intro=0.
	var s=app.stage
	var fast="--fast" in OS.get_cmdline_user_args()
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	print("DISPLAY SIZE ",get_viewport().get_texture().get_image().get_size()," logical ",get_viewport().get_visible_rect())
	for j in [2,0,1]:
		app.enter_battle(j,false,true)
		app.intro=0
		for i in 4:
			app.battle.actor=i
			for t in 36:s.frame(.01667,app.battle.units,i,[4],{},0.,"fight",false)
			app.ui.queue_redraw()
			if not fast:await save_image("fight%d_%d"%[j,i])
			print("FORMATION area=",j," foreground=",i," projected=",s.locs)
			check(s.at(i).x<1070.,"acting member is out front")
			for n in 4:
				if n!=i:check(s.at(n).x>1150.,"other three remain back")
		for t in 29:s.frame(.01667,app.battle.units,4,[],{},0.,"fight",false)
		for n in 4:check(s.at(n).x>1150.,"enemy turn formed up")
	app.ui.hide()
	for parts in s.actors:
		for node in parts:node.hide()
	for node in s.room:node.hide()
	get_viewport().transparent_bg=true
	var keys=s.textures.keys()
	if fast:keys=["h0","h5","dragon_alt","spider","wolf","bear_alt","jelly","twin_03","heavy_04","volley_11","sidearm_10","dagger_02","staff_05","medic_05"]
	var beast_frames=preload("res://scripts/beast_motion.gd")
	for key in keys:
		var hh=139.
		var kind=key.get_slice("_",0)
		if kind.begins_with("dragon"):
			hh=411.*beast_frames.ratio(s.textures,"dragon",key)
		elif kind in ["twin","heavy","sidearm","volley","staff","dagger","medic"]:
			var scale={"twin":141.,"heavy":141.,"sidearm":132.,"volley":132.,"staff":146.,"dagger":135.,"medic":99.6}
			hh=scale[kind]*s.textures[key].get_height()/60.
		elif kind.begins_with("p"):
			hh=[141.,132.,146.,135.][int(kind.substr(1))%4]*s.textures[key].get_height()/60.
		elif s.HEIGHTS.has(kind):
			hh=s.HEIGHTS[kind]*beast_frames.ratio(s.textures,kind,key)
		else:
			var idx=int(key.substr(1))
			hh=[141.,132.,146.,135.][idx%4]
			if key[0]=="g":hh*=.92
			elif key[0]=="a":hh*=[.94,.94,.99,.93,.94,.94,.98,.93][idx]
			elif key[0]=="d" and idx>=4:hh*=.77
		var slot=4 if (kind.begins_with("dragon") or s.HEIGHTS.has(kind)) else 0
		for t in OFFSETS.size():
			s._place(slot,Vector2(815,585)+OFFSETS[t],hh,key,.4,Color("85e2e1"),0.,1.,false,false,0.,sin(t*.823)*3.2)
			s.actors[slot][1].hide();s.actors[slot][2].hide()
			if not await compare(key,t):break
		s.actors[slot][0].hide()
		print("BATTLE  ",key,"  h=",hh)
	print("BATTLE PASS poses=",poses,"  compared=",samples,"  size=",size_changes,"  non_identical=",non_identical)
	for k in s.HEIGHTS.keys()+["dragon2","dragon3"]:
		var down=k+("_wind" if k=="wolf" else "_hurt")
		var h=411.*beast_frames.ratio(s.textures,"dragon",down) if k.begins_with("dragon") else s.HEIGHTS[k]*beast_frames.ratio(s.textures,k,down)
		for t in OFFSETS.size():
			s._place(4,Vector2(820,550)+OFFSETS[t],h,down,.29,Color("eab083"),0.,1.,false,true,0.,0.)
			s.actors[4][1].hide();s.actors[4][2].hide()
			if not await compare("stun_"+k,t):break
	print("BREAK PASS additional=",s.HEIGHTS.size()+2,"  non_identical=",non_identical)
	s.hide()
	var f=app.field
	f.start(true)
	f.travel(3,Vector2(722,599),false)
	var field=f.scene
	for ob in field.holder.get_children():ob.hide()
	var test=field._make_card(false,false)
	var cards=[]
	for i in 4:
		for j in 12:
			if not fast or j in [0,6,9]:cards.append(["hero%d_%d"%[i,j],57.*[1.,.99,1.04,.98][i]])
		for j in 18:
			if not fast or j in [0,7,15]:cards.append(["hero%d_run%d"%[i,j],57.*[1.,.99,1.04,.98][i]*(.90 if j>=6 and j<12 else .95)])
	for i in 24:
		cards.append(["n"+str(i),57.*(.42 if i in [10,11,14,15] else 1.)])
	for name in s.HEIGHTS:
		var key=name
		field.cache[key]=s.textures[key]
		cards.append([key,57.*{"dragon":1.85,"jelly":.79,"vendor":1.2,"mantis":.81,"spider":1.31,"gargoyle":.89,"tortoise":.89,"wolf":.75,"bear":1.58}[name]])
	for q in cards:
		field._art(test,q[0],q[1],0,q[0].begins_with("hero") and int(q[0].get_slice("_",1)) in [5,7])
		for t in OFFSETS.size():
			field.settle=true
			field._follow(0.,Vector2(722.,599.)-OFFSETS[t]*.29,Vector2.ZERO)
			field._place(test,Vector2(722,599)+OFFSETS[t],3.2*sin(t*.91))
			if not await compare("field_"+q[0],t):break
	print("FIELD PASS poses=",cards.size(),"  compared=",cards.size()*8)
	print("OPTICS DONE  poses=",poses,"  samples=",samples,"  moved=",complete,"  size_changes=",size_changes,"  worst_mae=",worst,"  mean_mae=",sums/maxi(1,samples),"  different_rgba=",non_identical,"  errors=",errors)
	app.sound.stop_all()
	for t in 14:await get_tree().process_frame
	get_tree().quit(int(errors>0 or size_changes>0 or non_identical>0 or complete<samples*.70))
