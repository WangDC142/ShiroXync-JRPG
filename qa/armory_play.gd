extends "res://qa/practice.gd"
## Real input, shipped HUD, snowtrail stage, isolated run directory. No game
## console or forced actor to test the actual move and its discovery timing.
func beat_frames(b,total):
	for n in total:b._process(1./60.)

func show(label):
	if "--logic" not in args:await capture(label)
	elif graphic:
		if host.encounter:host.encounter.ui.queue_redraw()
		else:app.interface.queue_redraw()
		for i in 3:await get_tree().process_frame

func click_battle(b,pos):
	var m=InputEventMouseButton.new()
	m.button_index=MOUSE_BUTTON_LEFT
	m.position=pos;m.pressed=true;b._input(m)
	m.pressed=false;b._input(m)

func run():
	app.startup=0.;app.entrance=.0;app.interface.show()
	app.load_district(0,app.NEW_START[1],2)
	app.rotate_leader(0)
	key(app,KEY_K);frames(38)
	check(app.panel=="ledger" and app.ledger_view==1 and app.ledger_items().size()==6,"K opens the six-lesson list")
	key(app,KEY_UP);frames(18)
	check(app.ledger_row==5,"last advanced lesson reachable")
	key(app,KEY_ENTER)
	check(app.book.d.skills[0].is_empty() and app.book.d.jp[0]==2,"level lock does not spend JP")
	await show("ice_study")
	key(app,KEY_UP);frames(19);key(app,KEY_ENTER);frames(23)
	check(app.book.d.skills[0]==[4] and app.book.d.panel[0]==-1 and app.book.d.jp[0]==0,"learn primary research without replacing crosscut")
	await show("fire_study")
	for j in 3:
		key(app,KEY_RIGHT);frames(22)
		check(app.ledger_member==j+1 and app.ledger_row==4,"change pupil")
		await show("study"+str(j+1))
	key(app,KEY_ESCAPE)
	var original=app.book.d.duplicate(true)
	key(app,KEY_F6);key(app,KEY_UP);frames(20)
	check(app.panel=="practice" and app.practice_row==8 and not app.trial_arts,"trial off by default")
	key(app,KEY_TAB)
	check(app.trial_arts,"Tab enables trial")
	joy(app,JOY_BUTTON_X);check(not app.trial_arts,"X disables trial")
	app.ui_command("trial_arts",0)
	check(app.trial_arts,"click enables trial")
	await show("trial")
	key(app,KEY_ENTER)
	if not await settled(true):finish();return
	var b=host.encounter
	check(b.in_drill() and b.stage.plate_name=="snowtrail" and b.stage.wild_model.visible and b.battle.living(false)==[4],"real snowtrail combat")
	check(b.battle.units[0].learned==[4,5] and b.battle.units[3].learned==[4,5] and app.book.d==original,"all arts are temporary")
	key(b,KEY_ENTER)
	b.speed=2 if "--fast" in args else 1
	b.reduce_motion="--gentle" in args
	b._apply_settings()
	beat_frames(b,44)
	check(b._can_order() and b.battle.actor==0,"Ritsu has initiative")
	var c=b.battle
	var d=c.units[4]
	var u=c.units[0]
	var state=[c.order.duplicate(),u.sp,u.bp,u.sync,c.stats.duplicate(true),d.shield]
	for i in 3:key(b,KEY_DOWN)
	key(b,KEY_E)
	beat_frames(b,12)
	check(b.active_skill==6 and b.boost==1 and c.skills()[6].tags==["双刀","火焰"],"arrows select infusion")
	await show("fire")
	if graphic:
		check(b.ui.item_at(Vector2(1091.,379.))==["weapon",0] and b.ui.item_at(Vector2(1169.,379.))==["weapon",1],"two distinct mouse weapon tabs")
		check(b.ui.item_at(Vector2(1017.,379.))==["weapon",-1],"mouse weapon toggle hit area")
		check(b.ui.item_at(Vector2(1118.,548.))==["skill",6],"mouse infusion hit area")
	var f=b.predict()[4]
	check(f.pending and not f.weak and f.shield==12 and d.known.is_empty(),"hidden preview cannot expose answers")
	key(b,KEY_R);beat_frames(b,18)
	check(u.style==1 and b.boost==1 and c.skills()[6].name=="霜落断岳" and b.predict()[4].total!=f.total,"R changes art and recomputes damage")
	check(b.stage.poses[0]=="heavy_00","greatsword drawn before attack")
	await show("ice")
	joy(b,JOY_BUTTON_LEFT_STICK);check(u.style==0,"L3 changes loadout")
	beat_frames(b,9)
	if graphic:
		await show("pad")
		click_battle(b,Vector2(1091.,379.))
		check(u.style==0,"click active weapon stays on current page")
		click_battle(b,Vector2(1169.,379.))
		check(u.style==1,"click secondary weapon selects its own page")
		click_battle(b,Vector2(1169.,379.))
		check(u.style==1,"double click never flips back")
		click_battle(b,Vector2(1091.,379.))
		check(u.style==0,"click primary weapon")
		click_battle(b,Vector2(1017.,379.))
		check(u.style==1,"toggle icon switches weapon")
		key(b,KEY_R)
	check(state==[c.order,u.sp,u.bp,u.sync,c.stats,d.shield],"switches spend no time or resources")
	key(b,KEY_F1);key(b,KEY_DOWN)
	await show("guide")
	key(b,KEY_ESCAPE)
	key(b,KEY_7);beat_frames(b,7)
	check(b.picking and b.active_skill==6 and b.selected_id==4,"number 7 target mode")
	key(b,KEY_R);check(u.style==0,"cannot accidentally change weapon on confirmation")
	await show("pending")
	key(b,KEY_ENTER)
	var e=b.ev
	check(not e.is_empty() and e.name=="燎原双刃" and e.boost==1 and e.before[4].known.is_empty(),"cast legal fire attack")
	if e.is_empty():finish();return
	check(b.battle_log().is_empty() and c.retry_notes(e).is_empty(),"no unlanded clues in log or retry")
	check(e.track.size()==2 and e.hits[0].dual and e.hits[0].found==["双刀","火焰"] and e.hits[1].found.is_empty(),"found both at once")
	var at=0
	while not b.ev.is_empty() and at<200:
		b._process(1./60.)
		if e.landed<0:check(e.shown[4].known.is_empty() and e.shown[4].shield==12,"before first contact")
		if e.landed>=0 and e.time-e.track[e.landed].at<.06:
			check(e.shown[4].known==["双刀","火焰"] and e.shown[4].shield==10-2*e.landed,"result shown on strike")
		if e.time>=e.track[-1].at+.087 and e.time<e.track[-1].at+.087+b.speed/60.:await show("double")
		at+=1
	check(b.battle_log().size()==1 and "双弱点" in b.battle_log()[0],"log reveals on completed attack")
	check(e.launches==2 and e.landed==1 and d.shield==8 and c.notebook.dragon_1.size()==2,"exactly two impacts and four layers")
	for n in 390:
		if b._can_order():break
		b._process(1./60.)
	beat_frames(b,28)
	check(b._can_order() and c.actor==1,"flow resumes after boss attack")
	key(b,KEY_R);beat_frames(b,22)
	check(b.stage.poses[1]=="volley_00","machine gun visible at rest")
	await show("volley")
	key(b,KEY_L);await show("notes");key(b,KEY_ESCAPE)
	key(b,KEY_ESCAPE)
	for j in 3:key(b,KEY_DOWN)
	key(b,KEY_ENTER);key(b,KEY_RIGHT);key(b,KEY_ENTER)
	check(b.stage.cinema=="entry" and c.units[4].known==["双刀","火焰"] and c.units[4].shield==12 and c.stats.actions==0,"retry knows landed clues only and resets combat")
	check(app.book.d==original,"retry cannot alter the drill source")
	b.skip_entry();beat_frames(b,32)
	key(b,KEY_ESCAPE);key(b,KEY_UP);key(b,KEY_ENTER);key(b,KEY_RIGHT);key(b,KEY_ENTER)
	if not await settled(false):finish();return
	check(app.panel=="practice" and app.book.d==original,"trial writes no findings or skills")
	key(app,KEY_TAB);key(app,KEY_ENTER)
	if not await settled(true):finish();return
	b=host.encounter
	b.skip_entry();beat_frames(b,34)
	check(b.battle.units[4].known.is_empty(),"a separate drill receives no temporary clues")
	key(b,KEY_DOWN);key(b,KEY_DOWN);key(b,KEY_DOWN)
	key(b,KEY_R)
	check(b.battle.units[0].learned==[4] and b.active_skill==0 and b.battle.command_indices().size()==6,"switch to locked page safely falls back to basic attack")
	key(b,KEY_7);check(not b.picking and b.ev.is_empty(),"locked 7 shortcut cannot cast another skill")
	key(b,KEY_R);key(b,KEY_7)
	check(b.picking and b.battle.skills()[b.active_skill].name=="燎原双刃","learned art available without trial")
	print("ARMORY PLAY COMPLETE")
	finish()
