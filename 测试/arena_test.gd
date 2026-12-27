extends SceneTree
const R=preload("res://程序/战斗/roster.gd")
const Track=preload("res://程序/战斗/strike_track.gd")
var app
func _initialize():
	call_deferred("run")
func capture(label):
	app.intro=0.
	app.ui.queue_redraw()
	await process_frame
	await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("OUT_DIR")+"/"+label+".png")
func run():
	if not root.get_node("Journey").no_disk or OS.get_environment("OUT_DIR").is_empty():quit(2);return
	app=load("res://battle.tscn").instantiate()
	app.sound.ready.connect(func():app.sound.logic_only=true)
	root.add_child(app)
	app.set_process(false)
	app.sound.silent=true
	var r=app.roster
	for k in R.FOES:
		var idx=4+R.FOES.find(k)
		app.select_slot(idx,true)
		assert(r.valid() and r.foes==[k])
		if k in R.BOSSES:continue
		app.select_slot(idx)
		app.select_slot(idx)
		assert(r.valid() and r.foes==[k,k,k])
		assert(r.toggle(idx)!="")
		r.remove_one(idx)
		assert(r.foes==[k,k])
		app.select_slot(R.UNDO)
		assert(r.foes==[k])
	r.foes=["maple","maple","crab"]
	app.ui.queue_redraw()
	await capture("arena_select")
	assert(app.ui.item_at(Vector2(974,440))==["slot",11])
	r.foes.clear()
	var mouse=InputEventMouseButton.new()
	mouse.position=Vector2(974,440)
	mouse.pressed=true
	mouse.button_index=MOUSE_BUTTON_LEFT
	for j in 3:app._select_input(mouse)
	assert(r.foes==["maple","maple","maple"])
	mouse.button_index=MOUSE_BUTTON_RIGHT
	app._select_input(mouse)
	assert(r.foes==["maple","maple"])
	var key=InputEventKey.new()
	key.pressed=true
	for code in [KEY_RIGHT,KEY_RIGHT,KEY_RIGHT,KEY_ENTER,KEY_DELETE,KEY_ENTER]:
		key.keycode=code
		app._select_input(key)
	assert(r.foes==["maple","maple","crab"])
	assert(app.ui.item_at(Vector2(1310,816))==["slot",R.START])
	mouse.position=Vector2(1310,816)
	mouse.button_index=MOUSE_BUTTON_LEFT
	app._select_input(mouse)
	app._process(.01)
	await capture("arena_fight")
	assert(app.battle.units[4].name=="枫尾鼬·甲" and app.battle.units[5].name=="枫尾鼬·乙")
	r.foes=["ridge"]
	app.begin_match()
	var duel=app.battle
	var boss=duel.units[4]
	duel.actor=4
	boss.age=1
	duel._plan(boss)
	assert(duel.act().field_move=="grind" and boss.charged)
	boss.shield=1
	duel.actor=2
	duel.stance(1)
	var blow=duel.act(0,4)
	assert(blow.name=="杖击" and boss.broken and not boss.charged)
	print("Staff break cancelled charge")
	var count=0
	for k in app.Rules.FIELD_MOVES:
		r.foes=[k] if k in R.BOSSES else [k,k,k]
		app.begin_match()
		var sim=app.battle
		for j in app.Rules.FIELD_MOVES[k].size():
			var u=sim.units[4]
			sim.actor=4
			u.age=j
			sim._plan(u)
			var e=sim.act()
			var duration=Track.build(e)
			assert(e.frames.size()==e.track.size())
			assert(sim.units[5].age==0)
			for b in e.track:
				Track.advance(e,b.at,func(_b):pass,func(_b):pass)
				assert(e.landed==b.idx)
				app.stage.frame(.016,e.shown,4,[],e,e.time/duration,"fight")
				assert(app.stage.poses[4].begins_with(k+"_"+e.field_move))
			print(k," ",e.name," ",e.track.size()," beats ",e.hits.size()," hits")
			if e.field_move in ["scissor","rend"]:assert(e.track.size()==2 and e.track[0].hits.size()==1 and e.track[1].hits.size()==1)
			count+=1
		if k in R.BOSSES:continue
		sim.units[5].broken=true
		app.stage.frame(.016,sim.units,4,[],{},0.,"fight")
		assert(app.stage.poses[5].begins_with(k+"_broken") and app.stage.poses[6]==k)
	for k in R.FOES:
		r.foes=[k]
		app.begin_match()
		var u=app.battle.units[4]
		u.broken=true
		app.stage.cinema=""
		app.stage.frame(.01,app.battle.units,0,[],{},0.,"fight")
		var pose=app.stage.poses[4]
		var pos=app.stage.actors[4][0].position
		for step in 16:
			app.stage.frame(.19,app.battle.units,0,[],{},0.,"fight")
			assert(app.stage.poses[4]==pose)
			assert(app.stage.actors[4][0].position.is_equal_approx(pos))
		if k in app.Rules.FIELD_MOVES:assert(pose==k+"_broken0" and not app.stage.textures.has(k+"_broken1"))
	print("Static broken poses: ",R.FOES.size())
	print("OK ",count," actions, ",app.stage.field_motion.pivots.size()," frames")
	for wave in [["ridge"],["pine","pine","pine"],["bristle","bristle","bristle"],["pine","bristle","frog"],["maple","maple","maple"],["reed","frog","crab"],["frog","frog","frog"],["wolf","wolf","maple"],["jelly","jelly","jelly"]]:
		r.foes=wave
		app.begin_match()
		app.auto_play=true
		app.speed=2
		for tick in 4000:
			app._process(.064)
			if app.mode=="result":break
		assert(app.mode=="result")
		print("Complete: ",wave," ",app.battle.result)
	app.sound.stop_all()
	await create_timer(.35,true,false,true).timeout 
	app.queue_free()
	await process_frame
	await process_frame
	quit()



