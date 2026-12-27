extends SceneTree
## Replay map, directory, E and landmark input in viewport coordinates. Optional --shots=DIR.
var town
var nav
var errors=0
var map_hits=0
var passed=0
var out_dir=""
func _initialize():call_deferred("run")
func expect(ok,label):
	if ok:return
	errors+=1
	if errors<20:print("FAIL ",label, " loc ",nav.p," inside ",nav.inside)
func press(code):
	var key=InputEventKey.new()
	key.pressed=true
	key.keycode=code
	root.push_input(key,true)
	key.pressed=false
	root.push_input(key,true)
func click(p):
	var motion=InputEventMouseMotion.new()
	motion.position=p
	motion.global_position=p
	root.push_input(motion,true)
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=p
	e.global_position=p
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func tick_gate():
	for f in 130:
		if town.gate_walk.is_empty():break
		town._process(1./60.)
func shot(file):
	if out_dir.is_empty() or DisplayServer.get_name()=="headless":return
	for f in 5:await RenderingServer.frame_post_draw
	var frame=root.get_texture().get_image()
	expect(frame.save_png(out_dir+"/"+file+".png")==OK,"save "+file)
	print("Captured ",file)
func run():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):out_dir=arg.trim_prefix("--shots=")
	town=load("res://地图/风铃渡/双溪镇/双溪镇.tscn").instantiate()
	root.add_child(town)
	nav=town.nav
	await process_frame
	town.set_process(false)
	expect(town.directory.size()==15 and nav.lots.size()==14,"14 houses and the fountain")
	var numbers=[]
	for entry in town.directory:
		numbers.append(entry.number)
		if entry.building<0:expect(entry.number==10 and entry.title=="四铃泉","fountain ID")
		else:expect(nav.lots[entry.building].id=="P%02d"%entry.number,"house ID")
	expect(numbers==[1,2,3,4,5,6,8,9,10,11,12,13,14,15,16],"stable street numbers")
	await shot("01_河心广场")
	for mode in 3:
		for i in town.directory.size():
			var lot=town.directory[i].building
			var dest=nav.gate(lot,0,1.52) if lot>=0 else Vector3(0,3.03,7.5)
			press(KEY_TAB)
			for j in mode:press(KEY_H)
			town.refresh(.016,true)
			if i==0:
				expect(town.hud.hit(Vector2(1400,786))==-1,"no retired row")
				await shot(["02_双溪镇导览","03_首层布局","04_地形与桥阶"][mode])
			var pin=town.hud.pin(i)
			expect(town.overview and town.hud.hit(pin)==i,"pin "+str([mode,i,pin]))
			click(pin)
			if town.overview:
				print("click rejected ",i," ",pin," mouse ",town.hud.get_local_mouse_position())
				quit(2)
				return
			expect(nav.p.distance_to(dest)<.005 and town.layer_view==0,"pin arrival "+str([mode,i]))
			press(KEY_E)
			tick_gate()
			expect(nav.inside==lot,"entry "+str([mode,i]))
			if nav.inside==lot:passed+=1
			if mode==0 and i==0:
				town.snap()
				await shot("05_学舍大厅")
			press(KEY_TAB)
			click(Vector2(1400,156+i*42))
			if nav.p.distance_to(dest)<.005 and not town.overview:map_hits+=1
			else:expect(false,"directory arrival "+str([mode,i]))
	for hot in 8:
		press(KEY_1+hot)
		var loc=nav.plan.stops[hot]
		expect(nav.p.distance_to(Vector3(loc[1],loc[3],loc[2]))<.005,"stop "+str(hot))
		if hot in [0,3]:expect(town.district()==loc[0],"waterfront label")
		if hot==0:await shot("06_西岸早市")
		if hot==3:await shot("07_西岸水巷")
	press(KEY_R)
	expect(nav.inside==-1 and not town.overview and nav.p.distance_to(Vector3(0.,3.03,11.7))<.005,"reset")
	expect(map_hits==45 and passed==45,"15 destinations x 3 views")
	print("MAP PINS + E ",passed," / 45  DIRECTORY ",map_hits," / 45  HOTKEYS 8  FAILURES ",errors)
	quit(mini(errors,128))