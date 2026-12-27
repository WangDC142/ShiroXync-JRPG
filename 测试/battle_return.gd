extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var j=root.get_node("Journey")
	if not j.no_disk:quit(2);return
	j.quiet=true
	j.fresh=false
	j.area="fen"
	j.foot=Vector2(-12,17.7)
	var before=j.silver
	j.begin_encounter("practice")
	for frame in 12:await process_frame
	var app=current_scene
	assert(app.from_valley and not app.story_fight and app.mode=="select")
	assert(app.roster.FOES.size()==16)
	app.select_slot(app.Roster.EXIT)
	for frame in 16:await process_frame
	assert(current_scene.plan.key=="fen" and j.pending.is_empty() and j.silver==before)
	print("Practice returned without reward")
	var foe=j.surveys.fen.foes[0]
	j.begin_encounter(foe[0],foe[6])
	for frame in 12:await process_frame
	app=current_scene
	assert(app.story_fight and app.mode=="fight" and app.match_spec.wave==foe[6])
	app.set_process(false)
	app.speed=2
	app.auto_play=true
	for tick in 5000:
		app._process(.064)
		if tick%60==0:await process_frame
		if app.mode=="result":break
	assert(app.mode=="result" and app.battle.result=="win")
	assert(j.silver==before+j.PRIZES[foe[0]] and app.earned_silver==j.PRIZES[foe[0]])
	app.choice=0
	app.confirm()
	for frame in 16:await process_frame
	assert(current_scene.plan.key=="fen" and j.pending.is_empty() and j.beaten.has(foe[0]))
	print("Story win and return OK ",foe[0]," silver +",j.silver-before)
	current_scene.music.stop_all()
	current_scene.queue_free()
	await create_timer(.7).timeout
	quit()
