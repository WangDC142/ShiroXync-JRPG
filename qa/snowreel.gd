extends "res://qa/reel.gd"
## This take is one uninterrupted game session. All movement goes through the
## production path follower or analog input. No teleports and no test rewards.
var host
var entered=[]
var witnessed={}
var first=true
var total_breaks=0
var film_ended=false
func tick(stick=Vector2.ZERO,rush=false):
	if host.changing:pass
	elif is_instance_valid(host.encounter):host.encounter._process(1./rate)
	else:app.simulate(1./rate,stick,rush)
	if dry:
		if host.changing or frames%76==0:await get_tree().process_frame
	else:
		await get_tree().process_frame
		if monitor and Engine.get_frames_drawn()<=last and frames>=2:
			RenderingServer.force_draw(false);rescued+=1
		last=Engine.get_frames_drawn()
	if record_interval>0 and frames%record_interval==0 and not dry and output!="":
		get_viewport().get_texture().get_image().save_png(output.path_join("point%04d.png"%visual_count))
		visual_count+=1
	frames+=1
func hold(seconds):
	for j in roundi(seconds*rate):
		await tick()
func button(b,k):
	var event=InputEventKey.new()
	event.pressed=true;event.keycode=k;b._input(event)
	event.pressed=false;b._input(event)
func change(wild):
	for j in 1200:
		if not host.changing and (host.encounter!=null)==wild:return true
		await tick()
	check(false,"transition to "+str(wild));return false
func fight():
	if not await change(true):return false
	var b=host.encounter
	var name=b.field.encounter.id
	note("battle "+name);entered.append(name)
	await hold(1.047 if first else .664)
	var boss=name=="sentinel"
	if boss and b.speed==2:
		button(b,KEY_TAB);await hold(.51)
	if not first and not boss:
		if b.speed==1:button(b,KEY_TAB)
		button(b,KEY_T)
	var start=frames
	var action=0
	while b.mode=="fight" and frames-start<rate*64:
		await tick()
		if not b.ev.is_empty() and b.ev.actor>=4 and b.ev.element=="侵蚀" and b.ev.landed>=0:
			var foe=b.battle.units[b.ev.actor].kind
			if not witnessed.has(foe):
				witnessed[foe]=frames
				note(foe+" impact "+b.ev.name)
		if boss and b.auto_play and b.battle.round_no>=3 and b.speed==1 and b.ev.is_empty():
			button(b,KEY_TAB)
		if (first or boss) and b._can_order():
			if boss and witnessed.has("bear"):
				await hold(.671)
				button(b,KEY_T)
				continue
			var plan=b.battle.recommend()
			var i=b.battle.actor
			# Use normal menu inputs. Spread the first volley across both enemies
			# so the wolf and the keeper have time to show their own attacks.
			if b.battle.round_no==1:
				if first:
					plan=[[1,4,1],[0,5,1],[2,5,0],[0,4,0]][i]
				elif boss:
					plan=[[1,4,1],[0,5,1],[0,5,1],[0,4,0]][i]
				if b.battle.units[plan[1]].hp<=0:plan[1]=4
			var skill=plan[0]
			var who=plan[1]
			var points=plan[2]
			await hold(.333 if action else .673)
			if b.active_skill!=skill:
				for j in 6:
					if b.active_skill==skill:break
					button(b,KEY_DOWN)
					await hold(.122)
			for j in points:
				button(b,KEY_E);await hold(.233)
			await hold(.357)
			button(b,KEY_ENTER)
			if b.picking:
				for j in 5:
					if b.selected_id==who:break
					button(b,KEY_RIGHT);await hold(.159)
				await hold(1.08 if action==0 else .557)
				button(b,KEY_ENTER)
			action+=1
			if action>=9 and not b.auto_play:button(b,KEY_T)
	if b.mode!="result" or b.battle.result!="win":check(false,"win "+name);return false
	var breaks=b.battle.stats.breaks
	total_breaks+=breaks
	note("cleared "+name+" breaks="+str(breaks))
	await hold(1.766 if first else .827)
	if first:
		button(b,KEY_RIGHT);await hold(.546)
	button(b,KEY_ENTER)
	if not await change(false):return false
	if first:
		check(app.panel=="ledger" and app.ledger_view==1,"open skills directly from result")
		await hold(1.041)
		press(KEY_ENTER);await hold(1.411)
		check(0 in app.book.d.skills[0],"equipped learned attack")
		press(KEY_D);await hold(.904)
		press(KEY_ESCAPE)
	first=false
	note("return to field")
	await hold(.466)
	return true
func walk_goal(id,rush=true,target=Vector3.INF):
	var activated=app.handled
	for attempts in 9:
		if app.in_fight and not await fight():return false
		var enemy=app.find_beast(id)
		if enemy and not enemy.alive:return true
		var pos=target
		if id!="" and not enemy:
			var point=app.prompt_by_id(id)
			if point.is_empty():check(false,"map "+id);return false
			pos=point[1]
		note("toward "+id+" "+str(pos))
		var ok=app.approach(enemy,rush) if enemy else app.go_to(pos,id,rush)
		if not ok:check(false,"path to "+id);return false
		for n in range(25*rate):
			await tick()
			if app.in_fight:break
			if app.handled>activated:
				while app.fade_state!=0:await tick()
				return true
			if app.click_path.is_empty() and app.click_after=="" and app.chase_id=="" and n>1:
				if id=="" and app.hero.distance_to(pos)<.27:return true
				break
		if app.in_fight:
			if not await fight():return false
			if enemy and not enemy.alive:return true
	check(false,"never reached "+id)
	return false
func land(x,z,rush=true):
	return await walk_goal("",rush,app.at_xy(Vector2(x,z)))
func pages():
	for k in 8:
		if app.dialog.is_empty():break
		await hold(2.33);press(KEY_E)
func end_reel():
	if film_ended:return
	film_ended=true
	note("finish")
	if raw:
		RenderingServer.frame_post_draw.disconnect(output_frame)
		raw.close()
		check(absi(samples-frames)<=2,"matching RGB frames")
	print("ENCOUNTERS ",entered," real breaks=",total_breaks)
	print("REEL DONE frames=",frames," samples=",samples," seconds=",snappedf(float(frames)/rate,.001)," rescue=",rescued," fail=",fail," took_ms=",Time.get_ticks_msec()-begun)
	app.ambient.stop_all()
	if dry:
		var end_ms=Time.get_ticks_msec()+220
		while Time.get_ticks_msec()<end_ms:await get_tree().process_frame
	else:
		for j in 13:await get_tree().process_frame
	get_tree().quit(0 if fail==0 else 1)
func run():
	Engine.max_fps=0
	host=app.get_parent()
	begun=Time.get_ticks_msec()
	app.story=app.Night.new()
	app.load_district(0,app.NEW_START[1],2)
	app.startup=.0;app.clock=6.536;app.entrance=.539
	app.cursor=Vector2.ZERO;app.interface.show();app.arrival=3.113
	note("east street");await hold(1.79)
	for j in range(rate*6):
		await tick(Vector2.RIGHT,j>rate*.68)
		if app.fade_state!=0:break
	while app.fade_state!=0:await tick()
	if app.room!=3:check(false,"walk into trail");await end_reel();return
	note("forest")
	await hold(2.36)
	if probe:
		await hold(.48)
		await end_reel();return
	press(KEY_M);await hold(2.547)
	press(KEY_ESCAPE);await hold(.484)
	if not await land(-18.518,9.283,false):await end_reel();return
	await hold(.262)
	if not await walk_goal("pine_wolf",true):await end_reel();return
	check(app.book.d.kills>=1,"contact cleared")
	if not await walk_goal("quarter"):await end_reel();return
	note("quartermaster")
	await pages()
	if app.panel!="ledger":check(false,"open shop");await end_reel();return
	await hold(.873)
	for j in 4:
		press(KEY_S);await hold(.163)
	press(KEY_ENTER);await hold(1.128);press(KEY_ESCAPE)
	press(KEY_U);await hold(.633);press(KEY_W);await hold(.694)
	press(KEY_ENTER);await hold(.951);press(KEY_ESCAPE)
	check(app.book.d.equipment[0][0]=="c1","buy & equip core")
	press(KEY_ESCAPE);await hold(1.103)
	press(KEY_D);await hold(.741)
	press(KEY_A);await hold(.665);press(KEY_ESCAPE)
	if not await walk_goal("relay_w"):await end_reel();return
	note("relay")
	await pages()
	press(KEY_J);await hold(1.666);press(KEY_ESCAPE)
	if not await land(-7.519,-9.334):await end_reel();return
	await hold(.283)
	if not await land(-.818,-9.261,false):await end_reel();return
	note("cable bridge")
	await orbit(3.46,.176,.032)
	await hold(.322)
	if not await land(8.496,-9.477):await end_reel();return
	if not await walk_goal("watch"):await end_reel();return
	if not await walk_goal("relay_e"):await end_reel();return
	note("east relay")
	await pages()
	check(app.both_lit(),"both bells connected")
	if not await walk_goal("sentinel"):await end_reel();return
	if not await walk_goal("summit"):await end_reel();return
	note("activation")
	await pages()
	check(app.book.has("summit") and app.book.count("r7")==1,"restore the tower and receive the bell")
	await hold(.666);press(KEY_H);await orbit(3.364,-.139,.014);await hold(.868)
	check(total_breaks>0,"break seen")
	check(witnessed.has("wolf") and witnessed.has("bear"),"wolf and bear impacts in real fights")
	await end_reel()
