extends "res://qa/trailqa.gd"
## A separate field and party are used in the drill. Start in the cathedral,
## with a spent item and a cleared boss, matching a returning player's route.
func key(target,k):
	var e=InputEventKey.new();e.keycode=k;e.pressed=true;target._input(e)
	e.pressed=false;target._input(e)
func joy(target,k):
	var e=InputEventJoypadButton.new();e.button_index=k;e.pressed=true;target._input(e)
	e.pressed=false;target._input(e)
func run():
	app.startup=.0;app.entrance=.0;app.interface.show()
	app.load_district(2,Vector3(-.1588,.751,-11.003),3)
	app.book.d.defeated.append("sentinel");app.book.mark("summit")
	app.book.d.hp[0]=17;app.book.d.sp[0]=1;app.book.d.patrol.append("pine_wolf")
	app.book.add("kit",-app.book.count("kit"))
	var home=app.hero
	var saved=app.book.d.duplicate(true)
	var original_room=app.room
	key(app,KEY_F6);frames(20)
	check(app.panel=="practice","F6 opens sparring from the nave")
	await capture("practice")
	key(app,KEY_UP);frames(25);await capture("dragon")
	check(app.practice_row==8,"all opponents reachable")
	var kinds={}
	for i in app.RIME_ROSTER.size():
		for name in app.drill_info(i).wave:kinds[name]=true
	check(kinds.size()==9,"every species present")
	key(app,KEY_ESCAPE)
	app.key_down[KEY_RIGHT]=true
	joy(app,JOY_BUTTON_LEFT_STICK)
	check(app.panel=="","moving L3 keeps the run shortcut")
	app.key_down.clear()
	joy(app,JOY_BUTTON_LEFT_STICK)
	check(app.panel=="practice","gamepad drill shortcut")
	for j in 3:joy(app,JOY_BUTTON_DPAD_UP)
	frames(27);await capture("guard")
	check(app.practice_row==5,"select a defeated guard without respawning it")
	joy(app,JOY_BUTTON_A)
	if not await settled(true):finish();return
	var b=host.encounter
	check(b.in_drill() and b.trail_pack.boss and b.battle.units[4].kind=="bear","correct boss in practice")
	check(b.field.book!=app.book and b.battle.units[0].hp>17 and b.battle.kits>=3,"isolated, recovered party and supplies")
	for j in 54:b._process(1./60.)
	joy(b,JOY_BUTTON_DPAD_DOWN)
	joy(b,JOY_BUTTON_DPAD_RIGHT)
	joy(b,JOY_BUTTON_RIGHT_SHOULDER)
	check(b.active_skill==1 and b.boost==1 and b.selected_id==5,"gamepad skill, target and BP")
	joy(b,JOY_BUTTON_A);check(b.picking,"gamepad previews")
	joy(b,JOY_BUTTON_DPAD_LEFT);check(b.selected_id==4,"cycle after picking")
	joy(b,JOY_BUTTON_B);joy(b,JOY_BUTTON_START)
	check(b.overlay=="pause" and not b.picking,"cancel target, pause from controller")
	joy(b,JOY_BUTTON_DPAD_UP)
	joy(b,JOY_BUTTON_A)
	joy(b,JOY_BUTTON_DPAD_RIGHT)
	await capture("leave_practice")
	joy(b,JOY_BUTTON_A)
	if not await settled(false):finish();return
	check(app.hero==home and app.panel=="practice" and app.book.d==saved,"withdrawal restores the list, party and player position")
	app.ui_command("practice",0)
	if not await settled(true):finish();return
	b=host.encounter
	check(b.in_drill() and b.battle.units[4].kind=="wolf","mouse option starts correct encounter")
	for j in 60:b._process(1./60.)
	await capture("wolf")
	if graphic:
		check(b.ui.item_at(Vector2(1061.,489.))==["skill",1],"pointer can choose second skill")
		check(b.ui.item_at(Vector2(1208.,416.))==["boost",1],"pointer can add BP")
		for j in 5:check(b.ui.item_at(Vector2(1377.+46.*j,857.))==[b.ui.CONTROL_OPS[j],0],"tool icon hit "+str(j))
	key(b,KEY_DOWN);key(b,KEY_ENTER)
	await capture("forecast")
	if graphic:
		check(b.ui.item_at(Vector2(1113.-102.,489.))==["target_cycle",-1],"cycle left with pointer")
		check(b.ui.item_at(Vector2(1174.,564.))==["confirm",0],"confirm hit")
		check(b.ui.item_at(Vector2(1052.,564.))==["cancel",0],"back hit")
	key(b,KEY_ENTER);key(b,KEY_T)
	for j in 12000:
		b._process(1./60.)
		if b.mode=="result":break
	for j in 76:b._process(1./60.)
	check(b.mode=="result" and b.battle.result=="win","real battle won")
	await capture("drill_win")
	check(app.book.d==saved and app.hero==home and app.room==original_room,"no loot, no equipment, drop or mission changes")
	key(b,KEY_RIGHT);key(b,KEY_ENTER)
	check(b.mode=="fight" and b.battle.round_no==1 and b.in_drill(),"can repeat the same encounter")
	b.battle.result="lose";b._settle()
	key(b,KEY_LEFT);key(b,KEY_ENTER)
	if not await settled(false):finish();return
	check(app.room==original_room and app.hero==home and app.panel=="" and app.book.d==saved,"defeat returns to the original field with progress untouched")
	check(not app.in_fight and host.encounter==null and app.camera.current,"field owns the viewport again")
	finish()
