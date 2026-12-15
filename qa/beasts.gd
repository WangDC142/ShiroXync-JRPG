extends "res://qa/trailqa.gd"
## Diagnostic arena. Uses production command input, AI, shaders, hit markers
## and reward flow, with a disposable slot. Normal player encounters are unmodified.
const Motion=preload("res://scripts/beast_motion.gd")
var b
var limit=[]
func snap(key):
	if not limit.is_empty() and not (key in limit):return
	await capture(key)
func tick(n=1):
	for j in n:b._process(1./60.)
func key(k):
	var e=InputEventKey.new();e.keycode=k;e.pressed=true;b._input(e)
func set_fight(wave,actor):
	b.field.encounter.wave=wave
	b.enter_battle(2 if wave[0] in ["dragon","bear"] else 0,false,false)
	b.skip_entry()
	b.battle.order.erase(actor)
	b.battle.order.push_front(actor);b.battle.actor=actor
	b.open_turn()
	b.intro=.0;b.speed=1;b.decision_wait=.99
	tick(38)
func inspect_actor(i,info):
	var pos=b.stage.at(i)
	var sprite=b.stage.textures[b.stage.poses[i]]
	var h=b.stage.height_at(i)
	var w=h*float(sprite.get_width())/sprite.get_height()
	if pos.x-w*.5<.0 or pos.x+w*.5>1600. or pos.y-h<.0 or pos.y>900.:
		check(false,"sprite out of bounds "+info+" "+str(pos)+" "+str(Vector2(w,h)))
func inspect_specials():
	for data in [["jelly",0],["spider",1],["vendor",1],["dragon",1],["tortoise",1],["bear",1],["spider",0]]:
		var kind=data[0]
		set_fight([kind],4)
		var actor=b.battle.units[4]
		actor.age=data[1]
		if actor.get("duel",false):actor.cycle=data[1]
		b.battle._plan(actor)
		var tag=kind+"_"+actor.mode
		b.execute()
		var event=b.ev
		var frames=[-.106,-.046,.006,.098,.192,.301]
		var n=0
		for j in 290:
			if b.ev.is_empty():break
			var age=b.ev.time-b.ev.track[0].at
			if n<frames.size() and age>=frames[n]:
				if kind in ["jelly","vendor","dragon","spider"] and n<3:check(b.stage.poses[4]==kind+"_alt","same emitting cel "+tag+" "+str(n))
				await snap(tag+str(n));n+=1
			tick()
		check(n==6 and event.landed==event.track.size()-1 and event.launches==event.track.size() and b.ev.is_empty(),"special playback "+tag)
func run():
	for arg in args:
		if arg.begins_with("--only="):limit=Array(arg.substr(7).split(","))
	app.load_district(3,app.START[3],2)
	var wolf=app.find_beast("pine_wolf")
	app.start_contact(wolf,true)
	if not await settled(true):finish();return
	b=host.encounter
	b.auto_play=false
	if graphic:
		for voice in b.sound.CREATURE_GAIN:
			var stream=b.sound.fx.get("foe_"+voice)
			check(stream!=null and stream.get_length()>.30 and stream.get_length()<.81,"one-shot audio "+voice)
	if "--effects" in args:
		await inspect_specials()
		print("SPECIALS DONE")
		finish();return
	for species in Motion.HEIGHTS:
		var atlas={}
		for suffix in Motion.POSES:
			var cel=b.stage.textures[species+suffix].get_image()
			atlas[cel.get_data().hex_encode().md5_text()]=1
		check(atlas.size()==6,"six distinct body cels for "+species)
		set_fight([species,"jelly"],4)
		await snap(species+"_ready")
		b.execute()
		var event=b.ev
		var found={};var hit_frame="";var advance=0.
		var until=0
		while not b.ev.is_empty() and until<165:
			var age=b.ev.time-b.ev.track[0].at
			inspect_actor(4,species+" / "+str(age))
			var k=b.stage.poses[4]
			advance=maxf(advance,b.stage.at(4).x-b.stage.anchor(4).x)
			if not found.has(k):
				found[k]=true
				if k.ends_with("_wind"):await snap(species+"_charge")
				if k.ends_with("_stride"):await snap(species+"_run")
			if age>=.0 and hit_frame=="":
				hit_frame=k
				await snap(species+"_hit")
			if until==roundi((event.track[0].at+.057)*60.):await snap(species+"_strike")
			tick();until+=1
		check(until<165 and hit_frame==species+"_alt","attack cel lands with hit "+species)
		check(found.has(species+"_wind") and found.size()>=5,"anticipation, action and recovery "+species)
		check(advance>29.,"world movement "+species+" "+str(advance))
		set_fight([species,"jelly"],0)
		b.battle.units[4].shield=1;b.battle.units[4].weak=["双刀"]
		b.execute(1,4,0)
		tick(30)
		check(b.stage.poses[4]==species+("_wind" if species=="wolf" else "_hurt"),"shield break cel "+species)
		tick(10);await snap(species+"_break")
	set_fight(["jelly","jelly","jelly"],1)
	await snap("three")
	key(KEY_DOWN);tick(9);check(b.active_skill==1,"down selects next skill")
	key(KEY_RIGHT);tick(10);check(b.selected_id==5,"right moves target")
	key(KEY_ENTER);tick(10);await snap("three_pick")
	check(b.picking and b.selected_id==5,"confirm keeps target")
	key(KEY_ESCAPE);tick();check(not b.picking and b.overlay=="","cancels selection")
	key(KEY_UP);tick();check(b.active_skill==0,"up returns to first skill")
	set_fight(["spider","mantis","mantis"],2)
	b.battle.units[2].sync=100
	b._set_skill(4);tick(14);await snap("burst")
	set_fight(["bear","jelly"],3)
	b.battle.units[0].hp=20;b._set_skill(1);tick(15);await snap("heal")
	b.choose_skill(1);tick(10);await snap("heal_pick")
	var face=b.stage.at(0,.47)
	check(b.ui.item_at(face)==["target",0] if graphic else true,"select ally by body")
	set_fight(["tortoise","jelly"],2)
	b._set_skill(1);tick(16);await snap("all")
	set_fight(["wolf","wolf"],2)
	b._set_skill(2);tick(12);await snap("icepack")
	set_fight(["gargoyle","mantis"],1)
	b._set_skill(1);tick(21);await snap("watch")
	set_fight(["bear","jelly"],0)
	b._set_skill(1);b._boost(1);tick(17);await snap("bear_boost")
	b.choose_skill(1);tick(10);await snap("bear_pick")
	set_fight(["wolf","jelly"],0)
	b.battle.units[4].shield=1
	b.battle.units[4].weak=["双刀"]
	b.execute(1,4)
	for j in 75:
		tick()
		if j in [25,33,40,45,56,64]:await snap("slash"+str(j))
	print("BEASTS DONE")
	finish()
