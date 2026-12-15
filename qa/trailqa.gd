extends Node
## A real trip through the eastern arch. Simulated inputs, shipped world and
## combat owners. All writes use the process-specific test slot.
var app
var host
var out=""
var count=0
var errors=0
var args=[]
var graphic=false
var report=[]
func _ready():
	host=app.get_parent();args=OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--out="):out=arg.substr(6)
	graphic=out!="" and DisplayServer.get_name()!="headless"
	call_deferred("run")
func check(ok,what):
	count+=1
	if not ok:errors+=1;printerr("CHECK FAILED ",what)
	else:print("PASS ",what)
func capture(key):
	if not graphic:return
	if host.encounter:host.encounter.ui.queue_redraw()
	else:app.interface.queue_redraw()
	for k in 3:await get_tree().process_frame
	RenderingServer.force_draw(false)
	var pic=get_viewport().get_texture().get_image()
	check(pic.save_png(out.path_join(key+".png"))==OK,key)
func finish():
	for ext in ["",".next",".bak"]:
		if FileAccess.file_exists(app.save_file+ext) and app.save_file!=app.SAVE:DirAccess.remove_absolute(ProjectSettings.globalize_path(app.save_file+ext))
	print("TRAIL QA checks=",count," errors=",errors)
	get_tree().quit(1 if errors>0 else 0)
func settled(in_fight):
	var at=Time.get_ticks_msec()
	while (host.changing or (host.encounter!=null)!=in_fight) and Time.get_ticks_msec()-at<25000:
		await get_tree().process_frame
	check(not host.changing and (host.encounter!=null)==in_fight,"transition fight="+str(in_fight))
	return not host.changing and (host.encounter!=null)==in_fight
func frames(n,vec=Vector2.ZERO,dash=false):
	for i in n:app.simulate(1./60.,vec,dash)
func place(x,z,d=2):
	app.halt();app.hero=app.at_xy(Vector2(x,z));app.direction=d
	app.fresh=true;app.reset_party();app.redraw(.0);app.update_near()
func run():
	app.startup=0.;app.entrance=0.;app.clock=8.416
	app.interface.visible=true
	check(app.save_file!=app.SAVE,"private QA slot")
	app.load_district(0,app.NEW_START[1],2)
	app.arrival=.0
	frames(51,Vector2.RIGHT,true)
	await capture("east")
	frames(127,Vector2.RIGHT,true)
	check(app.room==3 and app.fade_state==0,"east walk into the forest")
	check(app.roamers.size()==6,"six visible patrols")
	if app.room!=3:finish();return
	frames(32);await capture("outpost")
	for m in app.roamers:
		for stop in m.route:
			check(stop.y> -20. and app.nav.can_step(stop,app.flat(stop),.133),m.id+" patrol point on ground")
	frames(214)
	check(not app.in_fight,"still at camp without a random fight")
	var wolf=app.find_beast("pine_wolf")
	place(-18.18,9.424);frames(12);await capture("seen")
	app.encounter_safe=.0;app.grace=.0
	check(app.approach(wolf,true),"click a visible patrol")
	for i in 420:
		app.simulate(1./60.)
		if app.in_fight:break
	check(app.in_fight and app.hero.distance_to(wolf.unit.pos)<=wolf.reach+.05,"physical overlap and no remote encounter")
	if not app.in_fight:finish();return
	var contact=app.hero
	if not await settled(true):finish();return
	var b=host.encounter
	check(b.mode=="fight" and b.stage.plate_name=="snowtrail" and b.field_battle,"direct field battle")
	check(b.battle.living(false).size()==2 and b.battle.units[4].kind=="wolf","correct encounter wave")
	check(not app.scene.visible and not app.interface.visible and b.stage.cam.current,"one active battle view")
	for i in 37:b._process(1./60.)
	await capture("battle")
	b.push_overlay("pause");await capture("pause");b.pop_overlay()
	b.push_overlay("settings");b.menu=2;await capture("settings");b.pop_overlay()
	b.push_overlay("guide");b.menu=3;await capture("guide");b.pop_overlay()
	b.push_overlay("leave");await capture("leave");b.pop_overlay()
	b.choose_skill(1)
	b._process(.012)
	await capture("select")
	if b.picking:b.confirm()
	var kit=app.book.count("kit")
	var credits=app.book.d.credits
	var breaks=0;var bursts=0;var combo=false
	var first=true
	for i in 9000:
		b._process(1./60.)
		if b.mode=="result":break
		if b.ev.is_empty() and b.battle.actor>=0 and b.battle.actor<4:
			var plan=b.battle.recommend(true)
			b.execute(plan[0],plan[1],plan[2])
		elif not b.ev.is_empty():
			if not combo and b.ev.track.size()>1 and b.progress>.383:
				combo=true;await capture("strike")
			if b.ev.break_time>=.0 and b.ev.time-b.ev.break_time>.073 and first:
				first=false;breaks+=1;await capture("break")
			if b.ev.burst and bursts==0 and b.ev_time>.44:bursts+=1;await capture("burst")
	check(b.mode=="result" and b.battle.result=="win","win contact battle")
	check(b.battle.stats.breaks>0 and combo,"real multi-strike and guard break")
	for i in 36:b._process(1./60.)
	await capture("result")
	b.push_overlay("log");await capture("log");b.pop_overlay()
	check(app.book.d.credits==credits+wolf.pack.reward[0] and not wolf.alive,"rewards on result, patrol removed")
	app.settle_trail(b.battle)
	check(app.book.d.credits==credits+wolf.pack.reward[0],"settlement idempotent")
	b.choice=0;b.confirm()
	if not await settled(false):finish();return
	frames(60);await capture("after")
	check(app.room==3 and app.hero.distance_to(contact)<.012 and not wolf.unit.node.visible,"victory returns to the contact point")
	check(app.camera.current and app.scene.visible and app.interface.visible,"exploration view restored")
	app.save_progress()
	var initial=app.read_progress(app.save_file)
	check(initial[0]==3 and initial[1].distance_to(contact)<.014 and app.book.d.kills==1,"save and reload in the wilderness")
	app.load_district(initial[0],initial[1],initial[2])
	check(not app.find_beast("pine_wolf").alive,"no respawn after reload")
	if "--quick" in args:finish();return
	await more_cases()
	finish()
func more_cases():
	var t=app.find_beast("stave")
	place(t.unit.pos.x,t.unit.pos.z)
	app.encounter_safe=.0;app.grace=.0
	frames(1)
	if not await settled(true):return
	var b=host.encounter
	b.cancel();b.menu=4;b.confirm();b.menu=1;b.confirm()
	if not await settled(false):return
	check(not app.in_fight and app.hero.distance_to(app.OPENINGS.camp[1])<.1 and app.book.d.kills==1,"pause retreat costs nothing")
	app.use_event(app.prompt_by_id("rest"));app.camp_action=0;app.confirm_camp()
	check(app.find_beast("pine_wolf").alive,"explicit rest respawns regular packs")
	for name in ["relay_w","relay_e"]:
		app.use_event(app.prompt_by_id(name));app.close_text()
	check(app.both_lit(),"both relays lit")
	var prior=app.book.d.credits
	app.use_event(app.prompt_by_id("relay_w"));app.close_text()
	check(app.book.d.credits==prior,"relay payout once")
	var m=app.find_beast("sentinel")
	place(m.unit.pos.x,m.unit.pos.z);app.encounter_safe=.0;app.grace=.0;frames(1)
	if not await settled(true):return
	b=host.encounter
	for i in 30:b._process(.022)
	await capture("sentinel")
	for i in range(4):b.battle.units[i].hp=0
	b.battle.result="lose";b._settle()
	b._process(.08);b._process(.08);b._process(.08)
	await capture("lost")
	b.choice=0;b.confirm()
	check(b.mode=="fight" and b.battle.living(true).size()==4 and app.book.d.credits==prior,"retry whole encounter without deductions")
	b._auto();b.speed=2
	for i in 7800:
		b._process(1./32.)
		if b.mode=="result":break
	check(b.battle.result=="win","guard encounter winnable")
	b.choice=1;b.confirm()
	if not await settled(false):return
	check(app.panel=="ledger" and app.ledger_view==1,"results link to learning")
	app.close_panel()
	app.use_event(app.prompt_by_id("summit"));app.close_text()
	check(app.book.has("summit") and app.book.count("r7")==1,"complete lookout and unique accessory")
	app.use_event(app.prompt_by_id("summit"));app.close_text()
	app.use_event(app.prompt_by_id("rest"));app.camp_action=0;app.confirm_camp()
	check(not app.find_beast("sentinel").alive and app.book.count("r7")==1,"boss and unique rewards stay cleared")
	app.load_district(3,app.START[3],1);frames(135,Vector2.LEFT,true)
	check(app.room==0 and app.fade_state==0,"walk back to lower ward")
