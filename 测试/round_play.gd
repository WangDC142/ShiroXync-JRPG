extends SceneTree
const R=preload("res://程序/战斗/round_rules.gd")
func _initialize():call_deferred("run")
func snap(label):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("TEMP")+"/windbell_"+label+".png")
func click(p,x,y):
	var ev=InputEventMouseButton.new()
	ev.position=Vector2(x,y)
	ev.button_index=MOUSE_BUTTON_LEFT
	ev.pressed=true
	p.input(ev)
func run():
	var j=root.get_node("Journey")
	assert(j.no_disk)
	j.quiet=true
	j.fresh=false
	j.area="fen"
	var money=j.silver
	j.begin_encounter("practice")
	for i in 18:await process_frame
	var app=current_scene
	app.set_process(false)
	app.intro=0.
	app.ui.queue_redraw()
	await snap("selection")
	app.select_slot(102)
	var p=app.planner
	var start=p.snapshot.duplicate(true)
	for i in 7:app._process(.08)
	await snap("entrance")
	for i in 10:app._process(.08)
	await snap("glide")
	for i in 18:app._process(.08)
	await snap("vertical")
	var original_positions=app.stage.slots.duplicate()
	if DisplayServer.get_name()!="headless":
		click(p,369,47)
		assert(p.focus==1)
		app._process(.05)
		await RenderingServer.frame_post_draw
		click(p,900,389)
		assert(p.page=="skills")
		app._process(.05)
		await RenderingServer.frame_post_draw
		click(p,900,505)
		assert(p.draft[1].index==8)
		app._process(.05)
		await RenderingServer.frame_post_draw
		click(p,847,249)
		click(p,847,249)
	else:
		p.choose(1)
		p.choose(40)
		p.choose(18)
		p.choose(22)
	assert(p.display_order==[2,0,1,3,4,5])
	for i in 5:app._process(.08)
	assert(app.stage.slots==original_positions)
	await snap("skills")
	var mouse=InputEventMouseMotion.new()
	mouse.position=Vector2(239,47)
	p.input(mouse)
	app._process(.05)
	await snap("hero_tip")
	mouse.position=Vector2(369,47)
	p.input(mouse)
	app._process(.05)
	await snap("tooltip")
	if DisplayServer.get_name()!="headless":
		click(p,1400,39)
		assert(p.focus==0)
		app._process(.05)
		await RenderingServer.frame_post_draw
		var foot=app.stage.at(3)
		click(p,foot.x,foot.y-45)
		assert(p.focus==3)
	p.pointer=Vector2(-1,-1)
	p.choose(77)
	assert(p.display_order==start.order)
	p.choose(2)
	p.choose(40)
	p.choose(17)
	for i in 5:app._process(.06)
	await snap("magic")
	p.choose(77)
	p.choose(2)
	p.choose(17)
	p.choose(29)
	p.choose(30)
	assert(p.draft[2].index==7 and p.draft[2].spell==2 and p.draft[2].fallback)
	p.choose(70)
	assert(not p.draft[2].fallback)
	p.choose(77)
	assert(p.draft.is_empty())
	for kind in [1,2,3]:
		p.suggest(kind)
		assert(p.preview.errors.is_empty())
		var real=R.new().resolve(start,p.draft)
		assert(real.end_state.slots[5].status==3)
		assert(real.cancelled.has(4)==(kind!=3))
		assert(real.end_state.units[4].shield==[0,2,3][kind-1])
		assert(real.end_state.units[1].bp==[1,0,3][kind-1])
		print("PATH ",kind," ",real.log)
		assert(p.snapshot==start)
		if kind==1:
			for i in 22:app._process(.08)
			await snap("plan")
		if kind==3:
			app._process(.06)
			await snap("counter")
		var next=R.next_round(real)
		for speed in [1,2,0]:
			p.suggest(kind)
			p.commit()
			app.speed=maxi(1,speed)
			p.choose(80)
			app._process(.08)
			assert(p.cursor==0)
			if speed==0:p.choose(82)
			else:
				p.choose(80)
				for frame in 900:
					app._process(.08)
					if frame%8==0:await process_frame
					if p.phase!="play":break
			assert(p.phase=="plan" and p.snapshot==next and p.announce>0.)
			assert(app.battle.units==next.units and p.draft.is_empty() and p.result.is_empty())
			if kind==1 and speed==1:
				app._process(.06)
				await snap("auto_next")
			p.choose(99)
			app.select_slot(102)
			p=app.planner
			p.skip_intro()
			assert(p.snapshot==start)
	p.choose(77)
	p.choose(2)
	p.choose(19)
	for id in [0,1,3]:
		p.choose(id)
		p.choose(13)
	p.commit()
	for frame in 500:
		app._process(.08)
		if frame%5==0:await process_frame
		if p.phase!="play":break
	assert(p.phase=="plan" and p.field==2 and p.snapshot.round==3)
	p.choose(99)
	app.select_slot(101)
	p=app.planner
	var forms=[]
	for turn in 60:
		var form=p.snapshot.units[4].phase
		if form not in forms:forms.append(form)
		p.suggest()
		p.commit()
		assert(p.phase=="play")
		for i in 500:
			app._process(.08)
			if i%12==0:await process_frame
			if p.phase!="play":break
		assert(p.phase in ["plan","finished"])
		print("TURN ",turn+1," ",app.battle.units[4].hp," ",p.phase)
		if p.phase=="finished":break
		assert(p.snapshot.round==turn+2 and p.announce>0.)
	assert(forms==[1,2,3] and p.phase=="finished" and p.result.end_state.outcome=="win")
	app._process(.08)
	await snap("finished")
	p.choose(99)
	app.select_slot(102)
	p=app.planner
	for a in p.snapshot.units.slice(0,4):a.hp=1
	p.snapshot.order=[4,0,1,2,3,5]
	for id in 4:p.draft[id]=R.command(3)
	p.refresh()
	p.commit()
	p.choose(82)
	assert(p.result.end_state.outcome=="lose")
	assert(p.phase=="finished" and p.announce==0.)
	print("FORMS ",forms)
	p.choose(99)
	assert(app.mode=="select" and j.silver==money)
	app.sound.stop_all()
	app.queue_free()
	await create_timer(.3).timeout
	print("ROUND PLAY OK")
	quit()
