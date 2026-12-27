extends SceneTree
## Run from this project with --headless --script 测试/剧情演出.gd -- --qa .
## Input, drawing and save tests use a private testing session, never the player's save.
var w
var j
var verified=0
var failures=[]
var trees=0
var ended=0
var last={}
var old_state
var book
var visited={}
var layer
var keymap={"lesson":"attention","moon":"method","letter":"care"}
var outcomes={"lesson":["water","letter"],"moon":["feel","touch"],"letter":["read","mend"]}

func _initialize():call_deferred("suite")
func expect(yes,why):
	verified+=1
	if not yes:
		failures.append(why)
		printerr("FAIL  ",why)
func frames(n):
	for i in n:w._process(.05)
func press(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	w._input(e)
func pick(i):
	for attempt in 6:
		if not w.theatre or w.theatre.selected==i:break
		press(KEY_DOWN)
	frames(3)
	press(KEY_E)
func mark(id,why,flags):
	ended+=1
	last={"id":id,"reason":why,"flags":flags}
func before():
	return [j.area,j.story,j.foot,j.room_foot,j.town_room,j.facing,j.herbs,j.silver,j.carried.duplicate(true),j.opened.duplicate(true),j.dusk,j.sailing,w.clock,w.player.global_transform,w.cam.global_transform,w.hud.visible,w.music.player.volume_db,w.music.water.volume_db,w.music.ambient.volume_db,w.weather.night,w.town.local_foot]
func prepare(id):
	old_state=before()
	ended=0
	last={}
	var ok=w.open_theatre(id)
	expect(ok,"mount "+id)
	if not ok:quit(3);return
	layer=w.theatre
	layer.finished.connect(mark)
	expect(w.state=="theatre" and not w.hud.visible,"exclusive HUD and input")
func after(why):
	expect(w.theatre==null and w.state=="walk","return to exploration "+str(last))
	expect(before()==old_state,"world unchanged "+str(last))
	expect(ended==1 and last.get("reason")==why,"exactly one terminal event "+str(last))
func full(id,option):
	var beat=[]
	var answered=false
	for i in 1450:
		if not w.theatre or layer.mode=="menu":break
		var r=layer.runner
		if not beat.has(r.last_mark):beat.append(r.last_mark)
		if r.gate=="choice":
			frames(5)
			press(KEY_1+option)
			answered=true
		elif r.gate=="line":
			if r.revealed<r.words.length():press(KEY_E)
			frames(3)
			press(KEY_E)
		else:frames(1)
	expect(answered and last.get("flags",{}).get(keymap[id])==outcomes[id][option],"branch "+id+" "+str(option))
	expect(last.get("reason")=="complete","finished "+id+" "+str(option))
	print("ROUTE ",id," ",option,"  ",beat," ",last.get("flags"))
	visited[id]=beat
func validate():
	var lib=load("res://程序/演出/repertoire.gd").new()
	expect(lib.reload_all() and lib.books.size()>=3,"valid catalog "+str(lib.errors))
	var seq=lib.Sequence.new()
	var base=lib.books.lesson.duplicate(true)
	var all=base.cues
	for bad in [ ["unknown",1], ["wait",-1], ["emotion","absent","?",1.], ["pose","luna","not_a_clip"], ["move","pupil",1,2,0,"idle"], ["face","luna","nobody"], ["set","","x"], ["goto","missing"], ["shot",[0,0,0,5,92,3],0], ["history",1,24], ["sfx","missing"], ["prop","flight",true], ["effect","other",1], ["light","bad",1], ["choice","one",[["one","a"]]], ["line","who",""], ["mark",null] ]:
		base.cues=[bad,["end"]]
		expect(seq.check(base,lib.Stage.Actor.CLIPS,lib.Stage.Props.NAMES,lib.Stage.SOUNDS)!="","reject invalid "+str(bad))
	base.cues=[["label","infinity"],["goto","infinity"],["end"]]
	seq.start(base)
	expect(seq.fault!="" and seq.gate=="done","zero duration jump guard")
	base.cues=[["wait",.25],["set","saved",true],["if","saved",true,"good"],["end"],["label","good"],["wait",.34],["line","老师","听得见吗？"],["end"]]
	seq.start(base)
	seq.automatic=false
	seq.tick(.6)
	expect(seq.gate=="line" and absf(seq.revealed-.28)<.0001,"wait boundary carries time")
	seq.tick(20.)
	expect(seq.gate=="line","manual hold")
	seq.next_line()
	expect(seq.gate=="done","manual confirm")
	base.cues=all
	var rack=load("res://程序/演出/rack.gd").new()
	rack.setup()
	var count=0
	for t in 4:
		rack.set_tab(t)
		for idx in rack.bank.size():
			rack.select(idx)
			expect(rack.texture!=null and rack.display.frames>0,"texture "+rack.display.id)
			for a in rack.display.dirs.size():
				rack.set_angle(a)
				for f in rack.display.frames:
					rack.step(f)
					var src=rack.source(f)
					expect(src.position.x>=0 and src.position.y>=0 and src.end.x<=rack.texture.get_width() and src.end.y<=rack.texture.get_height(),"atlas bounds "+rack.display.id)
					if t==0:count+=1
			rack.paused=false
			rack.tick(1.813)
			expect(rack.frame<rack.display.frames and rack.frame>=0,"rehearsal frame")
		print("ACTORS ",rack.ROLES[t]," ",rack.bank.size())
	expect(count==1128,"rig frame count "+str(count))
	print("RIG ",count)
func world_entry(spot,id):
	var life=w.town
	var target=life.spots.filter(func(item):return item.id==spot)[0]
	life.local_foot=target.pos
	life.current=life.nearest_in()
	life.interior.hero.position=life.floorplan.location(life.local_foot)
	j.room_foot=life.local_foot
	w.input_lock=0.
	expect(life.current.id==spot,"interior target "+spot)
	press(KEY_E)
	expect(w.state=="talk" and w.dialogue.options.size()==2 and w.line()==target.desc,"inspect "+spot)
	frames(3)
	press(KEY_E)
	frames(4)
	expect(w.choice_mode,"choice shown "+spot)
	press(KEY_E)
	expect(w.theatre!=null and w.theatre.current==id,"world link "+spot)
	if not w.theatre:return
	layer=w.theatre
	var fixed=life.interior.lens.global_transform
	var foot=life.local_foot
	frames(5)
	press(KEY_ESCAPE)
	pick(4)
	expect(not w.theatre and life.local_foot==foot and life.interior.lens.global_transform==fixed and life.interior.lens.current,"indoor return "+spot)
	print("INTERIOR ",spot," -> ",id,"  ",foot)
func suite():
	j=root.get_node("Journey")
	if not j.no_disk or not j.allow_qa:quit(2);return
	validate()
	j.area="town";j.dusk=false;j.fresh=false;j.quiet=true;j.lite=false
	j.foot=Vector2(-2.19,4.61);j.silver=153
	w=load("res://voyage.tscn").instantiate()
	root.add_child(w)
	current_scene=w
	w.set_process(false)
	w.set_process_input(false)
	for i in 3:await process_frame
	frames(4)
	var world_snapshot=before()
	press(KEY_F9)
	layer=w.theatre
	expect(layer!=null and layer.mode=="menu","F9 showcase")
	frames(2)
	var blocking=JSON.parse_string('{"id":"blocking","title":"把信交给我","place":"风铃渡  ·  走位练习","blurb":"从无杖白模的走位开始，练习双人交接。","set":"school","cast":{"hero":["rig",-3.15,3.54,1,"idle"],"friend":["rig",1.85,3.54,-1,"idle"]},"props":[],"ending":{"seen":true},"cues":[["mark","进场"],["shot",[-0.54,1.04,3.53,9.64,12,0],0],["move","hero",0.363,3.54,1.6,"walk"],["shot",[0.98,1.03,3.54,6.43,12,0],1.77],["wait",0.66],["pose","friend","nod"],["wait_move","hero"],["join"],["mark","交接"],["pose","hero","give"],["pose","friend","take"],["wait",0.28],["sfx","paper"],["wait_pose","friend"],["pose","hero","idle"],["pose","friend","read"],["caption","同门","绘茉的来信？",1.5],["wait",1.56],["mark","回应"],["pose","hero","nod"],["wait_pose","hero"],["pose","friend","idle"],["orient","hero","S"],["orient","friend","N"],["wait",0.75],["orient","hero","E"],["orient","friend","W"],["pose","friend","giggle"],["emotion","hero","？",1.1],["wait",1.3],["fade",1,0.45],["wait",0.46],["end"]]}')
	expect(layer.preview_text(JSON.stringify(blocking)),"custom Luna rig as live cast")
	layer.play("__preview__")
	frames(12)
	expect(layer.stage.actors.hero.clip=="walk" and layer.stage.actors.hero.portrait.vframes==4,"rig walking on set")
	frames(28)
	expect(layer.stage.actors.hero.clip=="give" and layer.stage.actors.friend.clip=="take","synchronized handoff")
	for wait_frame in 45:
		frames(2)
		if layer.stage.actors.hero.facing_row=="S":break
	expect(layer.stage.actors.hero.facing_row=="S" and layer.stage.actors.friend.facing_row=="N","front and rear views")
	frames(63)
	expect(layer.mode=="menu" and not j.known.has("performance/__preview__"),"draft isolated")
	var draft=layer.program.books.letter.duplicate(true)
	draft.id="qa";draft.title="试读"
	expect(layer.preview_text(JSON.stringify(draft)),"paste local draft")
	expect(layer.program.books.__preview__.original_id=="qa","draft namespace")
	expect(not layer.preview_text("{oops}") and layer.program.books.__preview__.original_id=="qa","failed paste leaves prior draft intact")
	pick(3)
	expect(layer.mode=="play" and layer.current=="__preview__","draft playable")
	frames(4)
	press(KEY_D)
	expect(layer.mode=="studio","director opened")
	var studio=layer.studio
	studio.seek(4)
	expect(layer.runner.last_mark=="最后一道折痕" and layer.stage.actors.luna.position.x<0.,"seek reconstructed actor position")
	var previous_lens=layer.stage._shot.duplicate()
	press(KEY_RIGHT);press(KEY_W)
	expect(layer.stage._shot!=previous_lens and JSON.parse_string(studio.line())[0]=="shot","audition camera + export")
	press(KEY_R)
	expect(layer.stage._shot==previous_lens,"undo camera")
	var prev_clock=layer.runner.elapsed
	press(KEY_PERIOD)
	expect(is_equal_approx(layer.runner.elapsed-prev_clock,1./30.),"transport frame step")
	press(KEY_TAB)
	press(KEY_SPACE)
	expect(layer.mode=="play" and layer.stage._shot==studio.base,"resume restores shot")
	press(KEY_ESCAPE);pick(4)
	layer.program.books.erase("__preview__")
	frames(4)
	press(KEY_R)
	expect(layer.mode=="rack" and layer.rack.compare,"R dual previews")
	frames(3)
	press(KEY_SPACE)
	var freeze=layer.rack.frame
	frames(6)
	expect(layer.rack.frame==freeze,"pause clip")
	press(KEY_R)
	expect(layer.rack.frame==(freeze+1)%8,"single frame")
	press(KEY_LEFT)
	expect(not layer.rack.compare,"unsupported directions never show false matches")
	press(KEY_ESCAPE)
	frames(3)
	press(KEY_Q)
	frames(3)
	expect(layer.stage.roll_left==0 and layer.runner.last_mark=="粉笔落下","short classroom entry")
	press(KEY_ESCAPE)
	pick(4)
	expect(layer.mode=="menu","abort showcase")
	for id in outcomes:
		layer.play(id)
		frames(4)
		var t=layer.runner.elapsed
		var p=layer.stage.clock
		press(KEY_ESCAPE)
		frames(14)
		expect(layer.runner.elapsed==t and layer.stage.clock==p and layer.stage.is_paused,"pause freezes all "+id)
		press(KEY_TAB)
		frames(10)
		expect(layer.mode=="log" and layer.stage.clock==p,"history is paused")
		press(KEY_ESCAPE);press(KEY_ESCAPE)
		frames(3)
		expect(layer.mode=="play" and layer.stage.clock>p,"resume")
		if id=="lesson":
			press(KEY_Q);frames(1)
			expect(layer.stage.roll_left==0. and layer.runner.last_mark=="粉笔落下","jump history only")
		press(KEY_D)
		for x in layer.studio.marks.size():
			layer.studio.seek(x)
			expect(layer.runner.last_mark==layer.studio.marks[x],"seek mark "+str(x)+" "+id)
		press(KEY_SPACE)
		layer.play(id)
		layer.finished.connect(mark,CONNECT_ONE_SHOT)
		full(id,1)
		expect(layer.mode=="menu" and not j.known.has("performance/"+id),"showcase nonpersistent")
		await process_frame
	press(KEY_ESCAPE)
	expect(w.theatre==null and before()==world_snapshot,"F9 restoration")
	await process_frame
	for id in outcomes:
		prepare(id)
		frames(5)
		press(KEY_ESCAPE)
		pick(4)
		after("abort")
		expect(not j.known.has("performance/"+id),"no mark on abort")
		await process_frame
		prepare(id)
		frames(5);press(KEY_ESCAPE);pick(3)
		after("skip")
		var key="performance/"+id
		expect(j.known[key].seen and not j.known[key].complete and not j.known[key].has(keymap[id]),"skip invents no choice")
		await process_frame
		prepare(id)
		full(id,0)
		after("complete")
		var recorded=j.known[key].duplicate(true)
		expect(recorded.complete and recorded[keymap[id]]==outcomes[id][0],"finish after skip")
		await process_frame
		prepare(id)
		full(id,1)
		after("complete")
		expect(j.known[key]==recorded,"choice immutable")
		await process_frame
	var data=j.known.duplicate(true)
	var destination=OS.get_environment("OUT_DIR")
	if destination!="" and DirAccess.dir_exists_absolute(destination):
		var original=j.default_path
		j.default_path=destination.path_join("test_story_"+str(OS.get_process_id())+".cfg")
		j.no_disk=false
		expect(j.save_now(),"write disposable save")
		j.known={}
		j.read_save()
		j.no_disk=true
		j.default_path=original
		expect(j.known==data and j.silver==153,"save roundtrip")
		print("SAVED ",data)
	for place in ["school","home"]:
		w.town.selected=place
		j.town_room=place
		w.town.enter(true)
		if place=="school":
			world_entry("paper","lesson")
			world_entry("class","moon")
		else:world_entry("letter","letter")
		w.town.leave()
		await process_frame
	expect(j.known==data,"aborted in-world entries preserved existing saves")
	print("SUMMARY  checks=",verified,"  failures=",failures.size(),"  scenes=",visited.size())
	w.music.stop_all()
	# Let the dummy mixer release the last short PCM and Vorbis playbacks.
	await create_timer(.23,true,false,true).timeout
	w.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures.size() else 0)
