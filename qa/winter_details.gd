extends "res://qa/snowreel.gd"
## A short series of location cuts, followed by the complete three-round
## break drill. Every shot uses the production render path and game clock.
func shot(r,x,z,face,lens,show_ui=true):
	app.halt()
	if app.room!=r:
		app.load_district(r,app.START[r],face)
		app.ambient.location(r)
	app.hero=app.at_xy(Vector2(x,z));app.direction=face
	app.interface.visible=show_ui;app.zoom=lens
	app.yaw=.0;app.bias_angle=.0;app.pan=Vector3.ZERO
	app.startup=0.;app.arrival=.0;app.objective_hint=.0;app.toast_time=.0;app.hide_prompt=.0
	app.entrance=.0;app.fade=.0;app.panel="";app.fresh=true;app.cursor=Vector2(10.,877.)
	app.reset_party();app.redraw(.0);app.update_near()
	check(app.hero.y> -10.,"standing on built geometry")
	note("camera "+str(app.room))
func move_for(sec,d,run=false):
	for j in roundi(sec*rate):await tick(d,run)
func look(sec,turn,pitch,zoom_end):
	# Traverse the same limits as the in-game photo controls.
	var start=app.zoom
	app.camera_mode=true;app.photo_hint=.0
	for i in roundi(sec*rate):
		var t=i/float(roundi(sec*rate)-1)
		var k=t*t*(3.-2.*t)
		app.zoom=lerpf(start,zoom_end,k)
		app.yaw=turn*k
		app.bias_angle=pitch*k
		await tick()
	app.camera_mode=false
func stage_drill():
	press(KEY_F6)
	await hold(.43)
	for j in 3:
		press(KEY_UP);await hold(.16)
	check(app.panel=="practice" and app.RIME_ROSTER[app.practice_row]=="vendor","station drill selected")
	await hold(.79)
	press(KEY_ENTER)
	if not await change(true):return
	var b=host.encounter
	var a=b.battle
	check(b.in_drill() and a.units[4].kind=="vendor","vendor drill")
	await hold(.8)
	var begin=frames
	var rounds={}
	var returned=false
	var other=0
	while frames-begin<rate*44:
		await tick()
		if not b.ev.is_empty():
			if b.ev.actor==4:
				check(b.ev.round==3 and b.ev.before[4].shield==4,"R+2 action and shield")
				if not returned:
					note("returned with full shield")
					returned=true
			continue
		if returned:break
		if not b._can_order():continue
		if a.round_no==1 and a.actor in [0,1]:
			button(b,KEY_DOWN)
			await hold(.434)
			button(b,KEY_ENTER)
			check(b.picking and b.active_skill==1 and b.selected_id==4,"preview")
			await hold(.741)
			button(b,KEY_ENTER)
			if a.actor!=1:
				check(a.units[4].broken and a.units[4].recover_round==3 and 4 not in a.order,"guard broken on real second strike")
				note("break sequence")
		else:
			var turn=a.round_no
			if not rounds.has(turn):
				rounds[turn]=true
				await hold(.32)
				if turn<=2:
					check(a.units[4].broken and 4 not in a.order and a.units[4].age==0,"inactive "+str(turn))
					check(a.units[4].shield==0,"still without guard")
				else:check(not a.units[4].broken and a.units[4].shield==4,"guard restored")
				note("turn "+str(turn)+" / "+a.intent_text(a.units[4]))
				button(b,KEY_ENTER)
				await hold(1.431)
				button(b,KEY_ESCAPE)
				await hold(.24)
				if b.speed==1 and turn==1:button(b,KEY_TAB)
			await hold(.13)
			# Guard to preserve the scene through the recovery. The shortcuts
			# resolve through the same menu as the initial multi-hit attacks.
			b.choose_skill(3)
			other+=1
	check(returned and rounds.size()==3 and other==10 and a.units[4].age==1,"complete drill")
	total_breaks=a.stats.breaks
	entered.append("vendor")
	await hold(1.14)
func run():
	Engine.max_fps=0
	host=app.get_parent();begun=Time.get_ticks_msec()
	app.clock=7.21;app.story=app.Night.new()
	check(app.save_file!=app.SAVE,"isolated")
	shot(0,1.391,5.021,1,.83);app.entrance=.631
	await move_for(.941,Vector2.LEFT)
	for i in rate*2:
		if not app.closest.is_empty() and app.closest[0]=="child":break
		await tick(Vector2.LEFT)
	await hold(.868)
	press(KEY_E)
	check(not app.dialog.is_empty() and app.focus_event=="child","talking to apprentice")
	note("conversation")
	await hold(2.511);press(KEY_E)
	await hold(.387)
	await move_for(.686,Vector2.RIGHT,true)
	shot(0,11.096,5.06,2,.978)
	for j in 3*rate:
		await tick(Vector2.RIGHT,j>rate*.329)
		if not app.closest.is_empty() and app.closest[0]=="to_trail":break
	await hold(.962)
	if app.fade_state==0 and app.room==0:press(KEY_E)
	while app.fade_state!=0:await tick()
	if app.room!=3:
		check(false,"normal forest exit")
		await end_reel();return
	note("trail")
	await hold(1.96)
	await move_for(.61,Vector2.RIGHT)
	if probe:await end_reel();return
	shot(3,-18.58,6.432,3,.81,false)
	await look(3.653,-.148,.043,.675)
	shot(3,-4.197,-9.237,2,.726,false)
	await move_for(.878,Vector2.RIGHT)
	await look(3.947,.199,.061,.795)
	shot(3,21.13,7.457,3,.746,true)
	await hold(.883);press(KEY_E);await hold(2.642)
	check(app.book.has("relay_e"),"east relay lit")
	if not app.dialog.is_empty():press(KEY_E)
	await hold(.373)
	shot(2,.0,-9.418,3,.886,false)
	await move_for(1.201,Vector2.UP)
	await look(3.432,.112,.027,.701)
	shot(0,2.797,7.408,2,.703,true)
	await move_for(.911,Vector2.RIGHT)
	await hold(.463)
	await stage_drill()
	await end_reel()
