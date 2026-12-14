extends Node
## Editor-only deterministic capture. Movie Maker samples ordinary game frames.
## Each cut starts from a named checkpoint, the controller then drives the game.
var app
var f
var fps=30
var clip="brief"
var elapsed=0
var failed=false
var last_drawn=0
var render_watch=false
var redraws=0
var actions=[]
var rgb_file:FileAccess
var samples=0
var raw_size=Vector2i.ZERO
func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--raw="):
			rgb_file=FileAccess.open(arg.substr(6),FileAccess.WRITE)
			if rgb_file:RenderingServer.frame_post_draw.connect(_write_rgb)
			else:expect(false,"unable to create RGB buffer")
	call_deferred("play")
func _write_rgb():
	if rgb_file==null:return
	var img=get_viewport().get_texture().get_image()
	if samples==0:
		raw_size=img.get_size()
		print("RAW RGB ",raw_size," src=",img.get_format())
	if img.get_format()!=Image.FORMAT_RGB8:img.convert(Image.FORMAT_RGB8)
	rgb_file.store_buffer(img.get_data())
	samples+=1
func tick(n):
	for i in int(n):
		await get_tree().process_frame
		elapsed+=1
		if render_watch:
			var now=Engine.get_frames_drawn()
			if now<=last_drawn and elapsed>3:
				RenderingServer.force_draw(false)
				redraws+=1
			last_drawn=Engine.get_frames_drawn()
func rest(seconds):await tick(roundi(seconds*fps))
func tap(k):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	app._input(ev)
func mark_event(note):
	print("SHOT %s  t=%.3f mode=%s panel=%s  %s"%[clip,float(elapsed)/fps,app.mode,f.panel,note])
func expect(cond,message):
	if cond:return
	failed=true
	printerr("TOUR ERROR: ",message," ",app.mode," panel ",f.panel," t=",elapsed)
func play():
	f=app.field
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--cut="):clip=arg.substr(6)
		if arg.begins_with("--rate="):fps=arg.substr(7).to_int()
	render_watch=DisplayServer.get_name()!="headless"
	Engine.max_fps=0
	f.test_run=true
	match clip:
		"lantern":await lanterns()
		"line07":await line07()
		"sluices":await sluices()
		"memory":await memory()
		"resonate":await resonate()
		"brief":await briefing()
		"market":await row()
		"rooms":await rooms()
		"contact":await contact()
		"lower":await lower_city()
		"abyss":await battleground()
		"collection":await collection()
		"probe":
			app.enter_battle(2)
			await rest(2.4)
		_:expect(false,"unknown cut")
	mark_event("END frames="+str(elapsed)+" redraws="+str(redraws))
	if rgb_file:
		RenderingServer.frame_post_draw.disconnect(_write_rgb)
		rgb_file.close()
		print("RAW FINISHED ",samples," frames")
		expect(absi(samples-elapsed)<=1,"frame count mismatch")
	app.sound.stop_all()
	app.set_process(false)
	await tick(20)
	get_tree().quit(int(failed))
func mission(step,zone,start,level=1):
	if app.mode!="field":f.start(true)
	f.book.d.step=step
	while f.book.d.lv<level:f.book.grant(110,f.book.need()-f.book.d.xp,2)
	f.travel(zone,start,false)
	f.test_run=true
	f.tip_left=0.
	f.last_save=0.
	f.scene.settle=true
	f.scene.update_scene(.0,f)
func go(id):
	if app.mode!="field" or f.panel!="":
		expect(false,"not on the street "+id)
		return
	var zone=f.book.d.area
	var point=f.atlas.next_id[id]
	var foe=point.role=="foe"
	var before=f.book.d.rev
	expect(f.set_path(point.pos,id),"route "+id)
	for j in fps*11:
		if app.mode!="field" or f.panel!="" or f.book.d.area!=zone or not f.encounter.is_empty():break
		if not foe and f.want=="" and f.target_path.is_empty() and f.book.d.rev!=before:break
		await tick(1)
	mark_event("reached "+id+" area="+str(f.book.d.area)+" point="+str(f.book.d.pos))
func walk(pos,limit=7.):
	expect(f.set_path(pos),"walk to "+str(pos))
	for j in roundi(limit*fps):
		if f.target_path.is_empty() or app.mode!="field" or f.panel!="":break
		await tick(1)
func collection():
	await rest(.5)
	tap(KEY_S);tap(KEY_S);tap(KEY_ENTER)
	expect(app.mode=="archive","action files opened")
	await rest(1.15)
	tap(KEY_F2)
	for i in 4:
		if i>0:tap(KEY_E)
		for v in 2:
			if v==1:tap(KEY_TAB)
			expect(app.photo and app.stage.archive_actor==i,"hero display")
			mark_event(app.collection_caption)
			await rest(3.55)
	tap(KEY_F2)
	tap(KEY_TAB)
	await rest(1.25)
	tap(KEY_F2)
	for i in app.ui.KINDS.size():
		if i>0:tap(KEY_E)
		expect(app.photo and app.stage.archive_actor==4 and app.choice==i,"bestiary display")
		mark_event(app.collection_caption)
		await rest(3.55)
	tap(KEY_F2)
	await rest(.87)
func briefing():
	await rest(2.1);tap(KEY_ENTER)
	await rest(1.45)
	await go("leo")
	expect(f.panel=="talk" and f.book.d.step==1,"squad briefing")
	await rest(2.28)
	tap(KEY_F);await rest(1.93);tap(KEY_TAB)
	await rest(.23);tap(KEY_K);await rest(1.32)
	tap(KEY_F);await rest(1.28)
	expect(f.book.d.panel[0]==0,"skill acquired")
	tap(KEY_ESCAPE);await rest(.18)
	await go("supply")
	await rest(1.64);tap(KEY_TAB)
	await rest(.72)
	for i in 3:tap(KEY_S);await rest(.19)
	await rest(.5);tap(KEY_F);await rest(1.18)
	tap(KEY_ESCAPE);await rest(.23);tap(KEY_U)
	for i in 3:await rest(.166);tap(KEY_S)
	await rest(.7);tap(KEY_F);await rest(1.17)
	expect(f.book.d.equipment[0][0]=="c1","buy and equip")
	tap(KEY_ESCAPE);await rest(.39)
	tap(KEY_2);await rest(.35);tap(KEY_R)
	await go("lift")
	expect(f.book.d.area==1,"reach lantern row")
	await rest(1.37)
func row():
	mission(1,1,Vector2(260,625))
	await rest(.5)
	await go("master")
	expect(f.book.d.step==2,"open turnstile")
	await rest(1.96);tap(KEY_TAB);await rest(.28)
	await go("cook")
	expect(f.panel=="ask","offer")
	await rest(1.83);tap(KEY_F);await rest(1.68);tap(KEY_TAB)
	await rest(.31);tap(KEY_J);await rest(1.71)
	tap(KEY_M);await rest(1.55);tap(KEY_ESCAPE)
	await rest(.36);await go("metro");await rest(1.26)
	expect(f.book.d.area==2,"walk through station gate")
func rooms():
	mission(4,9,Vector2(783,674),3)
	await rest(1.24);tap(KEY_3);await rest(.3);await go("table")
	await rest(1.58);tap(KEY_F);await rest(1.28);tap(KEY_F);await rest(2.07);tap(KEY_TAB)
	await rest(.33);await go("supper");await rest(1.4)
	tap(KEY_F);await rest(1.76);tap(KEY_TAB)
	await rest(.38)
	mark_event("carriage")
	mission(4,8,Vector2(800,672),3)
	await rest(.93)
	await go("crane");await rest(1.87);tap(KEY_TAB);await rest(.24)
	await go("seat7")
	await rest(1.55);tap(KEY_TAB)
	await rest(.21);await go("cab_audio")
	expect(f.book.has("tape_played"),"in-car recording")
	await rest(1.91)
func contact():
	mission(2,2,Vector2(340,748))
	f.book.learn(0,0)
	await rest(.73)
	tap(KEY_2);await rest(.42)
	tap(KEY_R)
	await go("sparks")
	expect(f.encounter.get("id","")=="sparks" and f.encounter.preempt,"visible collision")
	for i in fps*2:
		if app.mode=="fight":break
		await tick(1)
	await rest(1.48)
	tap(KEY_D);await rest(.47);tap(KEY_E);await rest(.62);tap(KEY_ENTER)
	await rest(1.37)
	for i in fps*14:
		if app.mode!="fight":break
		if app._can_order():
			await rest(.65)
			tap(KEY_3 if app.battle.actor==1 else KEY_1)
			if app.picking:tap(KEY_ENTER)
		await tick(1)
	expect(app.mode=="result" and app.battle.result=="win","field victory")
	await rest(1.94);tap(KEY_ENTER)
	await rest(.8)
	expect(app.mode=="field","return to platform")
	if app.mode=="field":await walk(Vector2(1192,720))
	await rest(.49)
func lower_city():
	mission(5,3,Vector2(626,579),4)
	await rest(1.)
	await go("post_a");await rest(1.67);tap(KEY_TAB);await rest(.3)
	mark_event("dynamo")
	mission(5,6,Vector2(758,822),4)
	await rest(.63);await walk(Vector2(310,810));await rest(.43)
	mark_event("undercity")
	mission(6,4,Vector2(218,910),5)
	await rest(.63);await walk(Vector2(464,886))
	await rest(.35)
	mark_event("archive")
	f.book.mark("spool_l");f.book.mark("spool_r")
	mission(11,7,Vector2(791,803),10)
	await rest(.69);await walk(Vector2(791,497))
	await rest(1.36)
	expect(app.mode=="field","environment tour no battle")
	mark_event("echo well")
	mission(9,5,Vector2(798,812),8)
	f.book.mark("gate_w");f.book.mark("gate_e")
	await rest(.72);await go("wyrm");await rest(1.97)
	expect(f.encounter.get("id","")=="wyrm","approach dragon on foot")
	tap(KEY_TAB);await rest(1.89)
	expect(app.mode=="fight","start of boss encounter")
func battleground():
	app.enter_battle(2,false,true)
	# Preserve several undisturbed seconds at normal speed for visual inspection.
	await rest(5.72)
	var burst=false
	var guard=0
	while not burst and app.mode=="fight" and guard<fps*35:
		guard+=1
		if app._can_order():
			var actor=app.battle.actor
			actions.append(actor)
			mark_event("turn "+str(actor)+" sync "+str(app.battle.units[actor].sync))
			if actions.size()>1:await rest(1.37)
			var skill=[1,1,1,0][actor]
			if app.battle.skills()[4].enabled and actions.size()>4:
				skill=4;burst=true
			if skill==1:
				tap(KEY_D);await rest(.44)
			if skill==4:
				tap(KEY_B)
			else:
				if actor in [0,1]:tap(KEY_E);await rest(.48)
				tap(KEY_ENTER)
			if app.picking:await rest(.51);tap(KEY_ENTER)
			expect(not app.ev.is_empty(),"execute move "+str(actor))
		await tick(1)
	if burst:await rest(4.93)
	expect(burst and app.battle.stats.bursts>0,"recorded burst")
	for i in 4:expect(i in actions,"hero "+str(i)+" took a command turn")
	print("COMMANDS ",actions," burst=",burst)


# 3.0 route film. Only travel checkpoints are positioned. Run, interact, open
# the carriage, choose battle skills and apply damage using the same game code.
func traverse(dir,seconds,run_now=true):
	f.test_run=run_now
	f.simulated=dir
	await rest(seconds)
	f.simulated=Vector2.ZERO
func lanterns():
	await rest(1.66)
	tap(KEY_ENTER)
	await rest(1.09)
	await go("leo")
	expect(f.panel=="talk" and f.book.d.step==1,"briefing")
	await rest(2.24)
	tap(KEY_TAB)
	await rest(.26)
	await go("lift")
	expect(f.book.d.area==1,"district lift")
	await rest(.82)
	mark_event("walk")
	await traverse(Vector2.RIGHT,1.03,false)
	mark_event("sprint")
	await traverse(Vector2.RIGHT,3.43)
	mark_event("stand "+str(f.book.d.pos))
	await rest(.48)
	await go("eat_in")
	expect(f.book.d.area==9,"diner")
	await rest(.76)
	await go("table")
	expect(f.panel=="talk","table dialogue")
	await rest(2.17)
func line07():
	mission(4,2,Vector2(313,738),3)
	f.book.d.defeated.append("mimic")
	f.book.d.patrol.append_array(["lost","sparks"])
	await rest(.8)
	await walk(Vector2(1107,722))
	await rest(.32)
	await walk(Vector2(1143,361))
	expect(f.book.d.pos.distance_to(Vector2(1143,361))<12.,"approach doorway")
	await rest(.98)
	mark_event("open train doors")
	await go("train_door")
	expect(f.book.d.area==8,"board train")
	await rest(.73)
	await go("crane")
	expect(f.panel=="talk","origami")
	await rest(2.05)
	tap(KEY_TAB)
	await rest(.18)
	await go("seat7")
	await rest(1.79)
func sluices():
	mission(5,3,Vector2(141,584),4)
	f.book.d.patrol.append_array(["cross","mist"])
	await rest(.68)
	await go("post_a")
	expect(f.book.has("post_a"),"north signal")
	await rest(1.85)
	tap(KEY_TAB)
	await rest(.32)
	mark_event("dynamo")
	mission(5,6,Vector2(787,884),4)
	await rest(.77)
	await walk(Vector2(285,698))
	await rest(.75)
	mark_event("sink")
	mission(6,4,Vector2(132,542),5)
	f.book.d.patrol.append("loop")
	await rest(.77)
	await traverse(Vector2.RIGHT,2.94)
	await rest(.62)
	expect(app.mode=="field" and f.panel=="","district walk")
func memory():
	mission(11,7,Vector2(791,909),9)
	f.book.mark("spool_l");f.book.mark("spool_r")
	await rest(.72)
	await walk(Vector2(795,505))
	await rest(1.08)
	mark_event("well")
	mission(9,5,Vector2(798,890),8)
	f.book.mark("gate_w");f.book.mark("gate_e")
	await rest(.76)
	await go("wyrm")
	expect(f.encounter.get("id","")=="wyrm","dragon")
	await rest(2.56)
	tap(KEY_TAB)
	await rest(2.42)
	expect(app.mode=="fight","boss encounter")
func resonate():
	app.enter_battle(0,false,true)
	await rest(1.45)
	var hero_turns=0;var finished=false;var limit=elapsed+fps*34
	var totals=[0,0,0]
	while app.mode=="fight" and not finished and elapsed<limit:
		if not app._can_order():
			await tick(1)
			continue
		var actor=app.battle.actor
		var burst=hero_turns>=4 and actor==1 and app.battle.skills()[4].enabled
		if hero_turns>0:await rest(.74)
		var skill=4 if burst else (1 if hero_turns<3 else 0)
		if skill==1:
			tap(KEY_D)
			await rest(.61)
		if skill==4:tap(KEY_B)
		else:tap(KEY_ENTER)
		if app.picking:await rest(.38);tap(KEY_ENTER)
		if app.ev.is_empty():
			expect(false,"command "+str(actor))
			return
		var action=app.ev
		mark_event("actor=%d command=%d round=%d time=%.3f"%( [actor,skill,app.battle.round_no,app.ev_span+app.cut] ))
		for beat in action.track:
			if beat.crack:print("SHATTER TIME ",float(elapsed)/fps+app.cut+beat.at)
		while app.mode=="fight" and not app.ev.is_empty() and elapsed<limit:await tick(1)
		mark_event("strokes=%d breaks=%d cue=%d"%( [action.launches,action.break_count,action.break_sounds] ))
		totals[0]+=action.launches;totals[1]+=action.break_count;totals[2]+=action.break_sounds
		hero_turns+=1
		finished=burst and action.launches==5
	await rest(.68)
	expect(finished and totals[1]>=3 and totals[2]>=2,"five hit burst and group break")
	print("PERFORMANCE strokes=",totals[0]," enemies broken=",totals[1]," shatter cues=",totals[2])
