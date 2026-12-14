extends Node
## Exercise the running controller. A route's endpoint alone cannot prove
## that a moving party actually fits through the same doorway.
var app
var count=0
var failures=0
var seen=0
var dt=1./60.
var output=""
func _ready():call_deferred("run")
func check(value,tag,quiet=false):
	count+=1
	if not value:failures+=1;printerr("CHECK FAILED ",tag,"  hero=",app.hero," room=",app.room," roof=",app.roof,"  prompt=",app.closest," route=",app.click_path.slice(0,2))
	elif not quiet:print("OK ",tag)
func press(code):
	var ev=InputEventKey.new()
	ev.keycode=code;ev.physical_keycode=code;ev.pressed=true;app._input(ev)
func release_key(code):
	var ev=InputEventKey.new()
	ev.keycode=code;ev.physical_keycode=code;ev.pressed=false;app._input(ev)
func hit(code):
	press(code);release_key(code)
func run_key(code,frames,rush=false):
	press(code)
	if rush:press(KEY_SHIFT)
	for j in roundi(frames/(60.*dt)):app.simulate(dt,app.axes(),app.dashing())
	if rush:release_key(KEY_SHIFT)
	release_key(code)
	app.simulate(dt)
func finish():
	for k in ceili(20./dt):
		if app.click_path.is_empty() and app.click_after=="" and app.fade_state==0:break
		app.simulate(dt)
	for j in 5:app.simulate(dt)
func close_text():
	for s in 6:
		if app.dialog.is_empty():break
		hit(KEY_E)
func go(id,dash=true):
	var item=app.prompt_by_id(id)
	if item.is_empty():check(false,"No prompt "+id);return false
	var good=app.go_to(item[1],id,dash)
	if not good:check(false,"Could not path "+id);return false
	finish()
	return true
func test_points():
	app.roam_locked=true
	for r in 4:
		app.load_district(r,app.START[r])
		var events=app.options.duplicate(true)
		app.auto_gate=false
		for row in events:
			var id=row[0]
			app.load_district(r,app.START[r])
			app.simulate(dt)
			var initial=app.handled
			if not go(id):continue
			var ok=app.handled>initial
			if row[3]=="gate":ok=ok and app.room==app.OPENINGS[id][0]
			elif row[3]=="enter":ok=ok and app.roof==int(id.substr(5))
			elif row[3]=="cache":ok=ok and app.book.has(id)
			elif row[3]=="camp":ok=ok and app.panel=="camp"
			else:ok=ok and app.dialog.size()>0 and app.focus_event==id
			check(ok,"interact "+str(r)+" "+id+" at "+str(app.hero))
			seen+=int(ok)
			close_text()
			await get_tree().process_frame
	app.auto_gate=true;app.roam_locked=false
func cold_start():
	# No game frame has joined the worker yet. Exercise input that arrives
	# while the first navigation build and a district handoff are pending.
	for r in [1,0,2]:
		if app.room!=r:app.load_district(r,app.START[r])
		var target=app.at_xy(app.flat(app.hero)+Vector2(.0,-.57))
		check(app.builders.has(r),"worker queued "+str(r))
		app.go_to(target,"",true)
		check(app.deferred_target!=Vector3.INF,"click queued "+str(r))
		app.halt()
		check(app.deferred_target==Vector3.INF and not app.auto_dash,"cancel while loading "+str(r))
		app.go_to(target,"",true)
		var began=Time.get_ticks_msec()
		while app.builders.has(r) and Time.get_ticks_msec()-began<9000:
			app.join_graphs()
			if app.builders.has(r):await get_tree().process_frame
		check(not app.builders.has(r) and app.auto_dash and not app.click_path.is_empty(),"deferred run "+str(r))
		finish()
		check(app.hero.distance_to(target)<.025,"deferred arrival "+str(r))
	app.load_district(1,app.START[1])

func run():
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):output=a.substr(6)
		if a.begins_with("--rate="):dt=1./float(a.substr(7))
	print("WINTER WALKTHROUGH  input / maps / events")
	if "--background" in OS.get_cmdline_user_args():
		await cold_start()
	app.startup=.0;app.hide_prompt=0.
	var start=app.hero
	run_key(KEY_W,35,true)
	check(app.hero.y>1. and app.hero.z<6.1,"real W+Shift, first flight")
	run_key(KEY_W,99,true)
	check(app.hero.y>=3.59 and app.room==1,"second landing")
	run_key(KEY_W,117,true);finish()
	check(app.room==2,"walk through the cathedral door")
	run_key(KEY_S,106,true);finish()
	check(app.room==1,"leave the cathedral")
	app.load_district(1,app.START[1])
	run_key(KEY_S,127,true)
	check(app.room==0,"enter Lower Ward")
	run_key(KEY_W,92,true)
	check(app.room==1,"return to stairs")
	for i in 4:
		app.load_district(i,app.START[i])
		for v in [app.hero,app.at_xy(app.flat(app.hero)+Vector2(.12,-.25))]:
			var at=app.screen(v)
			var hit_pos=app.nav.select_surface(app.camera,at)
			check(hit_pos!=Vector3.INF and hit_pos.distance_to(v)<.16,"raypick "+str(i)+" "+str(at))
	app.load_district(1,app.START[1])
	var g=app.prompt_by_id("guide")
	var p=app.screen(g[1]+app.UP*.54)
	app.click_at(p)
	finish()
	check(app.focus_event=="guide" and not app.dialog.is_empty(),"click on guard")
	close_text()
	hit(KEY_M);check(app.panel=="map","map shortcut")
	hit(KEY_ESCAPE);check(app.panel=="","escape")
	hit(KEY_TAB);check(app.lead==1 and app.travellers[3].member==0,"cycle leader")
	hit(KEY_F2);run_key(KEY_RIGHT,12);check(app.camera_mode and app.pan.x>0.,"pan")
	hit(KEY_F2);check(not app.camera_mode and app.pan==Vector3.ZERO,"photo close")
	app.load_district(1,app.START[1])
	app.story=app.Night.new();app.capture_marker()
	await test_points()
	check(seen==47,"47 active interactions")
	app.load_district(1,app.PORCH,0)
	check(app.doors.size()==2 and app.entry_angle<.001,"two closed hinged leaves")
	run_key(KEY_W,31,true)
	check(app.entry_angle>.35 and app.room==1,"approach opens door")
	run_key(KEY_W,72,true);finish()
	check(app.room==2,"arrival through open entrance")
	app.load_district(1,app.PORCH,0)
	hit(KEY_F2);run_key(KEY_Q,26);check(app.yaw<-.05,"orbit left")
	hit(KEY_F2);check(absf(app.yaw)<.001,"restore heading")
	var previous=app.zoom
	hit(KEY_EQUAL);check(app.zoom<previous,"zoom")
	hit(KEY_HOME)
	app.load_district(1,app.START[1],3)
	run_key(KEY_W,36,true)
	check(app.travellers[1].pos.distance_to(app.hero)>.73,"followers retain separation")
	var alt=app.travellers[0].pos.y;var rear=app.travellers[3].pos.y
	check(alt>rear+.4,"party spans multiple elevations")
	app.load_district(0,app.START[0],3)
	go("cabin1");check(app.roof==1,"enter inn")
	run_key(KEY_S,35);check(app.roof==-1,"walk back out of inn")
	app.load_district(1,app.START[1],3)
	go("cabin0");check(app.roof==0,"enter keeper house")
	run_key(KEY_S,37);check(app.roof==-1,"walk back out of hut")
	app.story=app.Night.new()
	app.load_district(1,app.START[1])
	for pair in [["guide",1],["to_lane",0],["westclock",0],["to_hill",1],["enter_church",2],["votive",2],["blue_flame",2],["outside",1]]:
		var ok=go(pair[0])
		check(ok and app.room==pair[1],"continuous route "+pair[0])
		close_text()
	check(app.story.heard and app.story.candle and app.story.returned,"quest completed in one walk")
	app.save_progress()
	var snapshot=app.story.snapshot()
	var last=app.hero;var r0=app.room
	app.story=app.Night.new()
	var res=app.read_progress(app.save_file)
	check(snapshot==app.story.snapshot() and res[0]==r0 and res[1].distance_to(last)<.001,"save/load")
	app.save_progress()
	check(app.save_file!=app.SAVE and FileAccess.file_exists(app.save_file+".bak"),"rolling recovery file")
	var damaged=FileAccess.open(app.save_file,FileAccess.WRITE)
	damaged.store_string("[game]\nformat=0\n");damaged.close()
	app.story=app.Night.new()
	res=app.read_progress(app.save_file)
	check(snapshot==app.story.snapshot() and res[0]==r0 and res[1].distance_to(last)<.001,"recover from incomplete primary")
	for ext in ["",".bak",".next"]:
		if FileAccess.file_exists(app.save_file+ext) and app.save_file!=app.SAVE:DirAccess.remove_absolute(ProjectSettings.globalize_path(app.save_file+ext))
	print("WINTER WALK DONE checks=",count," interacted=",seen," failures=",failures)
	get_tree().quit(0 if failures==0 else 1)
