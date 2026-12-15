extends Node
## Exercises the same menu, walking, interaction, collision and victory code as play.
var app
var f
var out=""
var failed=0
var checks=0
var captures=0
var taps=0
var fast=false
func _ready():call_deferred("_run")
func check(ok,what):
	checks+=1
	if not ok:
		failed+=1
		printerr("TEST FAILED   ",what)
func snap(label,ticks=5):
	if fast:return
	for j in ticks:await get_tree().process_frame
	app.intro=0.
	app.ui.queue_redraw()
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	var img=get_viewport().get_texture().get_image()
	var code=img.save_png(out.path_join(label+".png"))
	check(code==OK,"png "+label)
	captures+=1
	print("SNAPSHOT ",label," ",img.get_size())
func press(k):
	var e=InputEventKey.new()
	e.keycode=k;e.pressed=true;app._input(e);taps+=1
func click_at(p):
	var m=InputEventMouseMotion.new()
	m.position=p;app._input(m)
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT;e.position=p;e.pressed=true
	app._input(e);taps+=1
func click_button(op,n=0):
	for interaction in app.ui.buttons:
		if interaction[1]==op and interaction[2]==n:
			var hit=interaction[0].get_center()
			check(app.ui.item_at(hit)==[op,n],"advertised hit region "+op+" "+str(n))
			click_at(hit)
			return
	check(false,"missing button "+op+" "+str(n))
func _run():
	f=app.field
	out=ProjectSettings.globalize_path("user://journey_qa")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	fast="--logic" in OS.get_cmdline_user_args()
	DirAccess.make_dir_recursive_absolute(out)
	await snap("title",8)
	press(KEY_ENTER)
	check(app.mode=="field","title opens field")
	f.spawn_time=0.
	f.busy=0.
	await snap("start",12)
	if "--gallery" in OS.get_cmdline_user_args():
		await gallery();await finish();return
	if "--edges" in OS.get_cmdline_user_args():
		await extras();await finish();return
	if "--look" in OS.get_cmdline_user_args():
		await look()
		await finish()
		return
	await complete_route()
	await finish()
func look():
	for i in f.Atlas.NAMES.size():
		f.book.d.step=11 if i==7 else 9
		if i==7:f.book.mark("spool_l");f.book.mark("spool_r")
		f.travel(i,f.Atlas.HOMES[i])
		f.spawn_time=0.
		await snap("area"+str(i))
		f.book.d.pos=[Vector2(672,555),Vector2(912,566),Vector2(1022,492),Vector2(638,568),Vector2(718,546),Vector2(806,553),Vector2(1368,401),Vector2(789,615),Vector2(450,525),Vector2(680,508)][i]
		f._reset_follow()
		f.scene.settle=true
		f.busy=.42;f.grace=1.7
		await snap("detail"+str(i))
func finish():
	print("FIELD QA DONE   checks=",checks,"   failures=",failed,"   shots=",captures,"  inputs=",taps)
	app.sound.stop_all()
	for j in 12:await get_tree().process_frame
	get_tree().quit(int(failed>0))
var proofs={}
var fought=[]
var steps_walked=0
func settled():
	app.intro=0.;app.toast_time=0.
	if app.mode=="field":
		f.busy=0.
		f.spawn_time=0.
		f.scene.settle=true
		f.scene.update_scene(.016,f)
	elif app.mode=="result":
		for i in 16:app.stage.frame(.04,app.battle.units,-1,[],{},0.,"result",app.reduce_motion)
	elif app.mode in ["ending","title","archive"]:app.stage.frame(.05,[],-1,[],{},0.,app.mode)
	app.ui.queue_redraw()
func picture(label):
	if label in proofs:return
	proofs[label]=true
	settled()
	await snap(label,2)
func close_speech():
	if f.panel=="talk":press(KEY_TAB)
func combat():
	var id=f.encounter.id
	if f.panel=="talk":
		f.line_time=9.
		await picture("before_"+id)
		close_speech()
	for j in 15:
		if f.panel!="contact":break
		f.tick(.05)
	check(app.mode=="fight" and app.field_battle,"collision triggered combat "+id)
	if app.mode!="fight":return
	check(app.battle.units[0].max_hp==f.book.stats(0).hp,"equipment reaches combat")
	check(app.battle.kits==f.book.count("kit"),"combat uses inventory")
	if id=="mimic":
		app.stage.frame(.05,app.battle.units,app.battle.actor,[4],{},0.,"fight")
		await picture("story_battle")
		check(app.battle.units[0].custom[0]=="回风刃","learned active move in command list")
		var orig=app.battle.units.duplicate(true)
		if app.battle.actor==0:
			var estimate=app.battle.forecast(1,4,1)
			check(not estimate.is_empty() and app.battle.units==orig,"forecast isolated")
			press(KEY_E);press(KEY_2)
			check(not app.ev.is_empty() and app.ev.name=="回风刃","equipped move cast")
			if not app.ev.is_empty():
				var totals={}
				for hit in app.ev.hits:totals[hit.id]=totals.get(hit.id,0)+hit.damage
				for k in totals:check(estimate[k].total==totals[k],"forecast matches damage "+str(k))
				app._advance_frame(5.)
		press(KEY_ESCAPE);check(app.overlay=="pause","combat pause")
		press(KEY_ESCAPE)
	if id in ["wyrm","lens","sentinel","custodian","scout","eastwing","sled","volt","motor","hoarfrost"]:
		app.stage.frame(.05,app.battle.units,app.battle.actor,[4],{},0.,"fight")
		await picture("encounter_"+id)
	if not app.auto_play:press(KEY_T)
	var guard=0
	while app.mode=="fight" and guard<470:
		app._advance_frame(5.)
		guard+=1
	print("COMBAT   ",id,"  result=",app.battle.result,"  turns=",app.battle.round_no,"  hp=",f.book.d.hp,"  level=",f.book.d.lv)
	check(app.battle.result=="win","auto run wins "+id)
	if app.mode!="result":return
	if id in ["mimic","wyrm"]:await picture("reward_"+id)
	var won=app.battle.result=="win"
	if not won:press(KEY_RIGHT)
	press(KEY_ENTER)
	check(app.mode=="field" and not app.field_battle,"returned to field")
	close_speech()
	if won:
		fought.append(id)
		check(id in f.book.d.defeated or id in f.book.d.patrol,"permanent contact resolved "+id)
	settled()
func go(id):
	if app.mode!="field" or f.panel!="":
		printerr("FAIL GO  ",id,"  modes ",app.mode,"/",f.panel)
		failed+=1
		return
	if not f.atlas.next_id.has(id):
		printerr("FAIL GO  unknown in ",f.atlas.area,"  ",id)
		failed+=1
		return
	var o=f.atlas.next_id[id]
	var initial=f.book.d.area
	var target_is_foe=o.role=="foe"
	var count=0
	var start_rev=f.book.d.rev
	var then=f.book.d.pos
	var last_kill=f.book.d.kills
	var attempts=0
	f.test_run=true
	var arrived=false
	while count<2200:
		count+=1
		if not f.encounter.is_empty():
			var current=f.encounter.id
			await combat()
			if current==id:
				arrived=true;break
			if f.book.d.kills==last_kill:break
			last_kill=f.book.d.kills
			continue
		if app.mode!="field" or initial!=f.book.d.area or f.panel!="":
			arrived=true;break
		if target_is_foe and not f.enemy_visible(o):arrived=true;break
		if f.want=="" and f.target_path.is_empty():
			if not target_is_foe and f.book.d.rev>start_rev and f._closeness(f.book.d.pos,o.pos)<f._interact_range(o) and count>1 and not id in f.Atlas.PORTS:
				f.interact(id);arrived=true;break
			attempts+=1
			if attempts>16:break
			if not f.set_path(o.pos,id):break
			if f.panel!="" or initial!=f.book.d.area:arrived=true;break
		f.tick(.055)
		steps_walked+=1
		if not target_is_foe and f.want=="" and f.panel=="" and f.encounter.is_empty() and f.book.d.rev>start_rev and f._closeness(f.book.d.pos,o.pos)<f._interact_range(o):
			arrived=true;break
		if app.mode=="field" and f.panel=="" and not f.atlas.walkable(f.book.d.pos):
			check(false,"walked through boundary "+id);break
		if count%90==0:await get_tree().process_frame
	check(arrived,"walk to "+id+" from "+str(then)+" now "+str(f.book.d.pos)+" target "+str(o.pos)+" / "+str(f.panel))
	print("GO  ",id,"   ticks=",count,"  reached=",arrived,"  map=",f.book.d.area,"  panel=",f.panel,"  step=",f.book.d.step)
	settled()
func warp(i):
	if i==f.book.d.area:return
	if f.panel=="talk":close_speech()
	if f.panel!="":f.cancel()
	press(KEY_M)
	var j=0
	while f.row!=i and j<10:press(KEY_DOWN);j+=1
	press(KEY_F)
	check(f.panel=="ask","warp prompt "+str(i))
	if f.panel=="ask":press(KEY_F)
	check(f.book.d.area==i and f.panel=="","warp "+str(i))
	settled()
func complete_route():
	app.set_process(false)
	var d=f.book.d
	var initial=d.pos
	f.simulated=Vector2(0,-1)
	for j in 92:f.tick(.05)
	f.simulated=Vector2.ZERO;f.tick(.016)
	check(d.pos.y>513. and d.pos.y<525.,"table collision")
	check(d.step==0 and app.mode=="field","no scripted step encounter")
	f._update_near()
	check(f.nearest=="leo","NPC range")
	press(KEY_F);f.line_time=20.
	await picture("chief")
	check(d.step==1 and f.panel=="talk","receive assignment")
	press(KEY_F);f.line_time=10.
	await picture("squad_dialogue")
	close_speech()
	press(KEY_TAB);await picture("roster")
	press(KEY_ESCAPE)
	press(KEY_K);await picture("skills")
	press(KEY_F)
	check(0 in d.skills[0] and d.panel[0]==0 and d.jp[0]==0,"learn active skill")
	press(KEY_F);check(d.panel[0]==-1,"restore original skill")
	press(KEY_F);check(d.jp[0]==0 and d.panel[0]==0,"re-equip skill at no cost")
	press(KEY_DOWN);press(KEY_F);check(not 1 in d.skills[0],"level requirement")
	press(KEY_ESCAPE)
	await go("supply");close_speech()
	check(f.panel=="shop" and f.book.count("kit")==5,"claim kit once")
	await picture("shop")
	var money=d.credits
	for i in 3:press(KEY_DOWN)
	press(KEY_F)
	check(f.book.count("c1")==1 and d.credits==money-145,"shop with wallet")
	press(KEY_DOWN);press(KEY_F)
	check(f.book.count("a1")==1,"buy armour")
	press(KEY_UP);press(KEY_F)
	check(f.book.count("c1")==1,"insufficient funds rejected")
	press(KEY_RIGHT);await picture("sell");press(KEY_ESCAPE)
	press(KEY_U);for i in 3:press(KEY_DOWN)
	await picture("gear")
	press(KEY_F);press(KEY_F)
	check(d.equipment[0].slice(0,2)==["c1","a1"] and f.book.stats(0).hp==617,"equip two items")
	check(f.book.stats(0).pow==12 and f.book.stats(0).def==5,"real bonuses")
	press(KEY_ESCAPE);press(KEY_I);await picture("bag")
	var num=f.book.count("kit")
	press(KEY_F);check(f.book.count("kit")==num,"no waste at full hp")
	press(KEY_ESCAPE)
	press(KEY_3);check(d.leader==2 and f.formation[0].hero==2,"change leader")
	press(KEY_1);press(KEY_F5)
	await go("box0");close_speech()
	check(d.cases.size()==1,"first chest")
	press(KEY_F9);press(KEY_ENTER)
	d=f.book.d
	check(d.cases.is_empty() and d.equipment[0][0]=="c1" and d.step==1,"restore manual save")
	await go("box0");close_speech()
	var before=d.credits
	await go("box0");close_speech()
	check(d.credits==before and d.cases.size()==1,"chest no duplicate")
	press(KEY_ESCAPE);await picture("system")
	press(KEY_ESCAPE);press(KEY_H);await picture("help");press(KEY_BACKSPACE)
	press(KEY_G);f.tick(.02);await picture("guide_on_map")
	await go("lift")
	await picture("market")
	await go("master");close_speech()
	check(d.step==2,"station unlocked")
	await go("cook");await picture("quest_offer");press(KEY_F);close_speech()
	await go("raincoat");press(KEY_F);close_speech()
	await go("postman");press(KEY_F);close_speech()
	await go("cat");close_speech()
	await go("tech");press(KEY_F);close_speech()
	check(d.tasks==[1,1,1,2,0,0],"four neighbourhood quests")
	press(KEY_J);await picture("journal")
	press(KEY_UP);press(KEY_F)
	press(KEY_M);await picture("map");press(KEY_ESCAPE)
	await go("eat_in")
	check(d.area==9 and app.sound.current=="supper","enter the diner on foot")
	await picture("diner")
	await go("umbrellas");await picture("borrow")
	press(KEY_F);close_speech()
	check(d.tasks[5]==1 and f.cases.target(5)==[2,"mimic"],"umbrella quest points to locked train prerequisite")
	await go("jukebox")
	check(app.sound.current=="night","change local music")
	await go("counter")
	check(f.panel=="shop" and f.merchant=="noodle","indoor takeout order")
	press(KEY_ESCAPE)
	var meals=f.book.count("meal")
	for i in 4:
		press(KEY_1+i);await go("table");f.line_time=99.
		if i==2:await picture("table")
		check(f.panel=="talk" and f.lines[0][0]==app.battle.NAMES[i],"four table conversations "+str(i))
		close_speech()
	check(f.book.count("meal")==meals+4 and f.book.has("family_table"),"tea table gift")
	press(KEY_1);await go("table");close_speech()
	check(f.book.count("meal")==meals+4,"no second table gift")
	d.hp[0]-=10
	before=d.credits
	await go("supper");press(KEY_F);close_speech()
	check(f.book.has("well_fed") and f.book.combat_config().team[0].sync==f.book.stats(0).sync+15 and d.hp[0]==f.book.stats(0).hp,"meal effects")
	check(d.credits==before-50,"meal paid")
	await go("supper");close_speech()
	check(d.credits==before-50,"no stacking")
	await go("to_row")
	check(d.area==1,"leave the diner")
	await go("metro")
	check(d.area==2,"entered station on foot")
	await picture("station")
	await go("porter");close_speech()
	await go("ticket");close_speech()
	await go("service")
	check(d.area==6,"service access")
	await picture("machine")
	await go("log6");close_speech()
	await go("fuse_l");close_speech()
	check(d.switches.is_empty(),"wrong fuse order reset")
	for key in ["fuse_r","fuse_l","fuse_m"]:
		await go(key);close_speech()
	check(f.book.has("repaired") and d.tasks[2]==2,"all switches")
	await go("to_track")
	if d.step==2:await go("mimic")
	check(d.step==3,"mimic cleared")
	await go("train_door");close_speech()
	check(d.step==4,"reported child missing")
	check(not f.book.has("well_fed"),"dinner consumed on a real field win")
	await go("train_door")
	check(d.area==8 and f.cases.target(5)==[8,"yellow"],"board train after rescue")
	await picture("carriage")
	await go("cab_audio");close_speech()
	check(not f.book.has("tape_played"),"investigation needs both clues")
	await go("crane");close_speech()
	await go("seat7");close_speech()
	await go("cab_audio");f.line_time=99.;await picture("radio");close_speech()
	check(f.book.has("tape_played"),"recording restored")
	before=d.credits
	await go("cab_audio");close_speech();check(d.credits==before,"recording paid once")
	await go("yellow");close_speech()
	check(d.tasks[5]==2 and f.cases.target(5)==[1,"umbrella"],"read loan card")
	await go("to_platform");check(d.area==2,"leave train")
	warp(1)
	if d.tasks[0]==2:await go("cook");close_speech()
	if d.tasks[1]==2:await go("raincoat");close_speech()
	if d.tasks[2]==2:await go("tech");close_speech()
	check(f.cases.completed()==3,"three optional payouts")
	await go("umbrella");close_speech()
	check(d.tasks[5]==3,"find moving umbrella owner")
	warp(9);await go("umbrellas");close_speech()
	check(f.cases.done(5) and f.book.count("r8")==1 and f.book.dinner_price()==45,"umbrella badge and meal discount")
	await go("umbrellas");close_speech()
	check(f.book.count("r8")==1,"no duplicate umbrella badge")
	press(KEY_J);await picture("diner_journal");press(KEY_ESCAPE)
	warp(2)
	await go("tunnel")
	await picture("canal")
	await go("repair");close_speech()
	await go("hermit");press(KEY_F);close_speech()
	await go("post_a");close_speech()
	await go("post_b");close_speech()
	check(d.step==6,"canal signals")
	await go("east")
	check(d.area==4,"reached ruins")
	await picture("ruins")
	if not "sentinel" in d.defeated:await go("sentinel")
	await go("tag");close_speech()
	if d.step==6:await go("lens")
	await go("relay");close_speech()
	check(d.step==8,"relay restored")
	warp(1)
	await go("postman");close_speech()
	warp(3)
	await go("hermit");close_speech()
	check(f.cases.completed()==6,"all side quests complete")
	warp(4)
	await go("rift")
	check(d.area==5,"entered echo well")
	await picture("well")
	await go("gate_e");close_speech()
	check(not f.book.has("gate_e"),"east rejects wrong order")
	await go("gate_w");close_speech()
	await go("gate_e");close_speech()
	check(d.step==9,"boss visible")
	await picture("star_gate")
	await go("wyrm")
	check(d.step==10,"final boss")
	warp(0)
	await go("leo");f.line_time=8.;await picture("report");close_speech()
	check(d.step==11 and app.mode=="ending","ending")
	await picture("ending")
	press(KEY_F)
	if app.mode=="ending":press(KEY_ENTER)
	check(app.mode=="field","free exploration after ending")
	d=f.book.d
	check(f.cases.target()==[7,"spool_l"],"epilogue target")
	await picture("return_lobby")
	await go("vault")
	check(d.area==7 and 7 in d.visited,"first arrival in archive")
	check(not f.enemy_visible(f.atlas.next_id.custodian),"sleeping boss absent")
	await picture("archive_welcome")
	await go("box12");close_speech()
	await go("spool_l");close_speech()
	check(f.book.has("spool_l") and not f.book.has("spool_r"),"west track")
	await picture("archive_west")
	await go("box13");close_speech()
	await go("spool_r");close_speech()
	check(f.enemy_visible(f.atlas.next_id.custodian),"physical boss visible after two tracks")
	await picture("archive_east")
	await go("custodian")
	check("custodian" in d.defeated,"optional boss defeated")
	await go("last_bell")
	f.line_time=12.
	await picture("last_bell");close_speech()
	check(f.book.has("bell_read") and f.book.count("r7")==1,"epilogue reward")
	await go("last_bell");close_speech()
	check(f.book.count("r7")==1 and f.cases.target().is_empty(),"epilogue unique")
	press(KEY_M);await picture("map_complete");press(KEY_ESCAPE)
	warp(0)
	check(f.book.d.visited.size()==f.Atlas.NAMES.size(),"all districts discovered")
	var cfg=ConfigFile.new()
	check(cfg.load(app.record_path)==OK,"autosave on disk")
	var rec=f.Records.new()
	check(rec.restore(cfg.get_value("journey","autosave",{})),"reconstruct record")
	check(rec.d.step==11 and rec.d.tasks==d.tasks and rec.d.equipment==d.equipment,"persist quest gear and ending")
	check(rec.d.jp==d.jp and rec.d.bag==d.bag and rec.d.credits==d.credits,"persist JP and items")
	await picture("after")
	app.title()
	press(KEY_DOWN);press(KEY_DOWN);press(KEY_ENTER)
	check(app.mode=="archive","open archive")
	press(KEY_TAB)
	for k in app.battle.BESTIARY.size():
		check(app.choice==k and app.left_tab,"bestiary index "+str(k))
		if k>=6:await picture("dossier"+str(k))
		press(KEY_RIGHT)
	check(app.choice==0,"wrap around bestiary")
	print("TRAVERSAL COMPLETE  steps=",steps_walked,"  defeated=",fought,"  missions=",f.cases.completed(),"  lv=",d.lv,"  saves=",d.rev)

func gallery():
	app.set_process(false)
	app.title()
	var prior=f.book.d.duplicate(true)
	press(KEY_S);press(KEY_S);press(KEY_ENTER)
	check(app.mode=="archive","collection from title")
	var s=app.stage
	for pass_id in 2:
		if pass_id==1:press(KEY_TAB)
		app._process(.02)
		await snap("archive_"+str(pass_id),1)
		press(KEY_F2)
		check(app.photo and s.inspecting,"enter display")
		for id in (4 if pass_id==0 else app.ui.KINDS.size()):
			var slot=id if pass_id==0 else 4
			app._process(.05)
			check(app.choice==id and s.archive_actor==slot,"model choice "+str(id))
			var shown=0
			for cols in s.actors:shown+=int(cols[0].visible)
			check(shown==1 and s.actors[slot][0].visible,"one model visible")
			if pass_id==0:
				for variant in 2:
					check(app.transformed==bool(variant),"model form")
					for pose in s.Heroes.titles(id).size():
						app._process(.025)
						var expected=(["h","w","a","r","g"][pose]+str(id+4*variant)) if pose<5 else "p%d_%d"%[id+4*variant,pose-5]
						if pose>=11:
							var k=pose-11
							var sheet=s.Heroes.COLLECTION[id][floori(k/6.)]
							expected="%s_%02d"%[sheet,k%6+variant*6]
							var center=s.at(slot)
							var h=s.height_at(slot)
							var half=.5*h*s.textures[expected].get_width()/s.textures[expected].get_height()
							check(center.x>=half and center.x+half<=1600. and center.y>=h and center.y<=900.,"equipped preview fits "+expected)
						check(s.poses[slot]==expected,"hero preview "+expected)
						if pose==0 or id==2 and variant==1:await snap("inspect_"+expected,1)
						press(KEY_R)
					press(KEY_TAB)
			else:
				var kind=app.ui.KINDS[id]
				for suffix in s.Beasts.poses_for(kind):
					app._process(.03)
					var key=kind+suffix
					check(s.poses[slot]==key,"collection pose "+key)
					var p=s.at(slot)
					var h=s.height_at(slot)
					var tex=s.textures[key]
					var half=.5*h*float(tex.get_width())/tex.get_height()
					check(p.x>=half and p.x+half<=1600. and p.y>=h and p.y<=900.,"frame "+key+" "+str(p)+" height "+str(h))
					if suffix=="" or kind=="bear" or "--all-poses" in OS.get_cmdline_user_args():await snap("inspect_"+key,1)
					press(KEY_R)
				app._process(.03)
				check(s.poses[slot]==kind,"collection pose wrap "+kind)
				if kind=="dragon":
					for phase in [2,3,1]:
						press(KEY_TAB)
						for suffix in s.Beasts.poses_for(kind):
							app._process(.03)
							var cel=["dragon","dragon2","dragon3"][phase-1]+suffix
							check(s.poses[4]==cel,"dragon archive pose "+cel)
							var foot=s.at(4)
							var tex=s.textures[cel]
							var radius=.5*s.height_at(4)*tex.get_width()/tex.get_height()
							check(foot.x>=radius and foot.x+radius<1600. and foot.y<900. and foot.y-s.height_at(4)>.0,"dragon collection frame "+cel)
							press(KEY_R)
			press(KEY_E)
		check(app.choice==0,"wrap collection")
		press(KEY_Q);app._process(.03)
		check(app.choice==(3 if pass_id==0 else 8),"reverse collection")
		press(KEY_SPACE)
		var old_clock=s.clock
		for tick in 24:app._process(.03)
		check(is_equal_approx(s.clock,old_clock),"freeze pose")
		press(KEY_HOME);press(KEY_F2);app._process(.03)
		check(not app.photo and s.archive_actor<0 and s.area==-1 and app.mode=="archive","close model")
		press(KEY_RIGHT)
	press(KEY_ESCAPE)
	check(app.mode=="title" and prior==f.book.d,"no state changes while browsing models")
	app.enter_battle(0)
	for i in 30:app._process(.02)
	for cols in s.actors:check(cols[0].visible,"actor restored in drill")
	await snap("after_gallery",2)
	print("GALLERY COMPLETE forms=8 enemies=9 enemy_poses=54")
func extras():
	app.set_process(false)
	f.test_run=false
	var d=f.book.d
	# Settings, static mode, and true field controls.
	press(KEY_ESCAPE)
	for i in 3:press(KEY_DOWN)
	press(KEY_ENTER)
	check(app.overlay=="settings","system settings open")
	for i in 5:press(KEY_DOWN)
	press(KEY_RIGHT)
	check(app.still_idle and app.stage.still_idle,"turn off idle globally")
	await picture("settings_still")
	press(KEY_RIGHT);press(KEY_ESCAPE);press(KEY_ESCAPE)
	check(not app.still_idle and f.panel=="","resume")
	var frozen_team=d.duplicate(true)
	var origin=f.scene.look
	var old_zoom=f.scene.zoom_factor
	press(KEY_F2)
	check(app.photo and f.scene.inspecting,"enter field viewfinder")
	var no_foe=f.encounter.is_empty()
	f.simulated=Vector2.RIGHT
	press(KEY_EQUAL);press(KEY_SPACE)
	for tick in 20:app._process(.025)
	f.simulated=Vector2.ZERO
	check(d==frozen_team and no_foe==f.encounter.is_empty(),"photo mode does not alter field record")
	check(f.scene.look.x>origin.x and f.scene.zoom_factor<old_zoom and app.photo_paused,"pan and zoom a stopped scene")
	if not fast:
		app.shots_path=out.path_join("photos")
		press(KEY_F10)
		for j in 6:await get_tree().process_frame
		check(not app.last_shot.is_empty() and FileAccess.file_exists(app.last_shot),"native photo saved")
		if FileAccess.file_exists(app.last_shot):
			var saved=Image.load_from_file(app.last_shot)
			check(saved!=null and saved.get_size()==get_viewport().get_texture().get_image().get_size(),"native-size still")
	press(KEY_ESCAPE)
	check(not app.photo and f.panel=="" and f.scene.zoom_factor==old_zoom,"return to original framing")
	await go("unit07")
	check(f.panel=="talk" and f.lines[0][0]=="伴随终端 07","moving drone approached")
	close_speech()
	press(KEY_1);press(KEY_R)
	check(f.scan_id=="box0" and f.scan_left>12. and d.field_cd[0]>0.,"scan a prop")
	var before=d.pos
	for j in 6:f.tick(.05)
	check(before==d.pos,"scan cannot move player")
	await picture("field_scan")
	press(KEY_2);press(KEY_R)
	check(f.dash_left>0 and d.field_cd[1]>0 and d.leader==1,"sprint")
	press(KEY_4);press(KEY_R)
	check(d.first_aid,"no charge spent when full")
	d.hp[1]-=221;d.sp[2]-=15
	press(KEY_R)
	check(not d.first_aid and d.hp[1]>f.book.stats(1).hp-221 and d.sp[2]==f.book.stats(2).sp-3,"field heal")
	var hp0=d.hp[1];press(KEY_R)
	check(d.hp[1]==hp0,"cannot repeat field heal")
	d.step=2
	f.travel(1,f.Atlas.HOMES[1])
	check(f.dash_left==0. and f.scan_id=="" and not d.first_aid,"cooldowns persist")
	check(app.sound.current=="night" and app.sound.current_air=="rain_city","night soundscape")
	await go("traveller");check(f.panel=="talk" and f.lines[0][0]=="赶车的上班族","moving commuter");close_speech()
	await go("umbrella");check(f.panel=="talk" and f.lines[0][0]=="撑伞的女孩","parasol");close_speech()
	await picture("living_market")
	press(KEY_M);await picture("pin_map")
	if not fast:
		click_at(f.map_rect.position+Vector2(464,610)*f.map_scale)
		check(f.marker_set and f.waypoint.distance_to(Vector2(464,610))<20.,"map sets custom pin")
		await picture("custom_pin")
		press(KEY_ESCAPE);await picture("custom_pin_route")
		press(KEY_G)
		check(not f.marker_set,"dismiss custom pin")
	else:press(KEY_ESCAPE)
	await go("cook")
	check(f.panel=="ask","offer visible")
	await picture("ask_offer")
	if not fast:click_button("f_answer",0)
	else:press(KEY_F)
	check(d.tasks[0]==1 and f.panel=="talk","accept via yes hit region")
	close_speech()
	await go("tech")
	await picture("tech_offer")
	press(KEY_D);press(KEY_F)
	check(f.panel=="shop" and f.merchant=="tech","alternate shop branch")
	if not fast:
		await picture("tech_shop")
		var cash=d.credits
		click_button("f_row",1)
		check(f.row==1 and d.credits==cash,"single row click only selects")
		await picture("tech_pick")
		click_button("f_accept")
		check(f.book.count("c2")==1 and d.credits==cash-260,"buy button")
		press(KEY_D)
		var i=f.list_data().find("c2")
		f.row=i
		press(KEY_ENTER);check(f.panel=="ask","confirm equipment sale")
		press(KEY_ESCAPE)
		check(f.book.count("c2")==1,"cancel sale")
		press(KEY_ENTER);press(KEY_ENTER)
		check(f.book.count("c2")==0 and d.credits==cash-130,"sale to shop")
	press(KEY_ESCAPE)
	# Test the sole contact trigger, including micro-distance and paused patrols.
	f.travel(2,Vector2(584,752))
	d=f.book.d
	f.grace=0.;f.busy=0.
	press(KEY_3);press(KEY_R)
	var foe=f.atlas.next_id.sparks
	var pos=foe.pos
	for j in 30:f.tick(.05)
	check(foe.pos==pos and f.ice_left>0.,"time freeze stops patrol")
	f._contact(foe)
	check(f.encounter.is_empty(),"remote request cannot start battle")
	d.pos=pos+Vector2(foe.radius+.75,0.)
	f._reset_follow()
	for j in 8:f.tick(.025)
	check(f.encounter.is_empty(),"no battle outside radius")
	await picture("close_no_contact")
	press(KEY_2)
	d.field_cd[1]=0.
	press(KEY_R)
	f.simulated=Vector2.LEFT
	f.tick(.03)
	f.simulated=Vector2.ZERO
	check(not f.encounter.is_empty() and f.encounter.id=="sparks" and f.encounter.preempt,"physical contact and sprint")
	for j in 6:f.tick(.05)
	await picture("transition")
	for j in 9:
		if app.mode=="field":f.tick(.05)
	check(app.mode=="fight" and app.sound.current_air=="","fight stops ambience")
	var snapshot_battle=app.battle.units.duplicate(true)
	var actual_actor=app.battle.actor
	press(KEY_F2);check(app.photo and app.stage.inspecting,"battle viewfinder")
	for j in 4:press(KEY_EQUAL)
	f.simulated=Vector2.LEFT
	for j in 18:app._process(.04)
	f.simulated=Vector2.ZERO
	press(KEY_H);await picture("battle_lens")
	check(app.stage.inspection_pan.x<0 and app.stage.inspection_zoom>1. and app.battle.units==snapshot_battle and app.battle.actor==actual_actor,"viewfinder cannot issue a command")
	var scope=app.stage
	for k in 10:press(KEY_EQUAL)
	for dir in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
		scope.inspection_pan=dir*Vector2(900.,540.)
		app._process(.02)
		var screen_center=Vector2(get_viewport().get_visible_rect().size)*.5
		var focus=scope._ground(Vector2(800,450)+scope.inspection_pan)
		var observed=scope.cam.unproject_position(focus)
		if not fast:check(screen_center.distance_to(observed)<1.5,"calibrated crop "+str(dir)+" observed "+str(observed)+" expected "+str(screen_center))
		if not fast and dir==Vector2(1,1):await picture("battle_corner")
	press(KEY_HOME);app._process(.02)
	check(scope.inspection_pan==Vector2.ZERO and scope.inspection_zoom==1.,"recentre optical crop")
	press(KEY_F2)
	app._process(.02)
	check(scope.cam.projection==Camera3D.PROJECTION_PERSPECTIVE and scope.cam.position.distance_to(scope.CAM)<.001,"perspective restored")
	check(not app.photo and is_equal_approx(app.stage.inspection_zoom,1.) and app.stage.inspection_pan.is_zero_approx(),"restore battle camera")
	var stats_before=f.book.d.duplicate(true)
	var b=app.battle
	# Defeat, retry, pause-retry and voluntary retreat must not duplicate items or rewards.
	for n in 4:b.units[n].hp=1
	b.kits=0
	var safe=0
	while app.mode=="fight" and safe<140:
		if app.ev.is_empty() and b.actor in [0,1,2,3]:app.execute(3,b.actor)
		app._advance_frame(4.);safe+=1
	check(app.mode=="result" and b.result=="lose","legitimate defeat")
	check(f.book.d.kills==stats_before.kills and d.bag==stats_before.bag,"defeat no settlement")
	app.stage.frame(.03,app.battle.units,-1,[],{},0.,"result")
	await picture("defeat")
	press(KEY_ENTER)
	check(app.mode=="fight" and b.round_no==1 and b.kits==f.book.count("kit") and b.units[0].hp==d.hp[0],"retry recreates team")
	press(KEY_ESCAPE)
	for i in 3:press(KEY_DOWN)
	press(KEY_ENTER);press(KEY_RIGHT);press(KEY_ENTER)
	check(app.mode=="fight" and app.field_battle and b.round_no==1,"pause retry")
	for n in 4:b.units[n].hp=1
	b.kits=0
	safe=0
	while app.mode=="fight" and safe<140:
		if app.ev.is_empty() and b.actor in [0,1,2,3]:app.execute(3,b.actor)
		app._advance_frame(4.);safe+=1
	press(KEY_RIGHT);press(KEY_ENTER)
	check(app.mode=="field" and f.encounter.is_empty() and f.grace>2. and d.pos==f.Atlas.HOMES[2],"retreat at safe entry")
	check(d.bag==stats_before.bag and d.hp==stats_before.hp and d.kills==0,"no combat leaks from retreat")
	# World test: walk well beyond a normal random encounter interval without touching any foe.
	f.travel(2,Vector2(423,738))
	f.grace=0.;f.busy=0.
	for j in 1800:
		f.simulated=Vector2.RIGHT if int(j/30)%2==0 else Vector2.LEFT
		f.tick(.026)
		if f.panel!="" or app.mode!="field":break
	f.simulated=Vector2.ZERO
	check(app.mode=="field" and f.panel=="" and f.encounter.is_empty() and d.stepcount>4400,"long walk no land mines")
	var snapshot=d.duplicate(true)
	f._save()
	var expected=f.book.d.duplicate(true)
	d.credits+=124;f._save()
	var damaged=ConfigFile.new()
	var fake=snapshot.duplicate(true);fake.tasks=[90];damaged.set_value("journey","autosave",fake)
	damaged.save(app.record_path)
	check(app._load_record() and app.recovered,"invalid current save loads backup")
	f.load_progress(app._save_cfg)
	check(f.book.d.credits==expected.credits and f.book.d.rev==expected.rev,"previous record restored")
	f._save()
	var good_save=ConfigFile.new()
	check(good_save.load(app.record_path+".bak")==OK and f.book.valid(good_save.get_value("journey","autosave",{})),"good backup retained")
	var settings_file=ConfigFile.new()
	check(settings_file.load(app.record_path)==OK,"read profile before preference fault")
	settings_file.set_value("settings","levels",["invalid",2])
	settings_file.set_value("settings","speed","two")
	settings_file.set_value("settings","full","invalid")
	settings_file.set_value("settings","still_idle",[])
	settings_file.set_value("record","best",["A",false,"X"])
	settings_file.set_value("record","cleared",{})
	settings_file.save(app.record_path)
	check(app._load_record() and not app.recovered,"repair individual settings without rolling back a valid journey")
	check(app._save_cfg.get_value("settings","speed")==1 and app._save_cfg.get_value("settings","levels")==[5,7],"safe preferences")
	check(app._save_cfg.get_value("record","best")==["A","—","—"] and app._save_cfg.get_value("record","cleared")==0,"safe scores")
	check(not app._save_cfg.get_value("settings","full") and not app._save_cfg.get_value("settings","still_idle"),"safe flags")
	check(app._save_cfg.get_value("journey","autosave").rev==f.book.d.rev,"preference repair retains latest revision")
	app.title();var before_drill=f.book.d.duplicate(true)
	app.enter_battle(2,true,true)
	press(KEY_T)
	for n in 340:
		if app.mode!="fight":break
		app._advance_frame(4.)
	check(app.mode=="result" and f.book.d==before_drill,"drill isolated")
	app.title()
	check(f.book.d==before_drill,"drill exit isolated")
	f.start();check(f.encounter.is_empty() and app.mode=="field","re-enter exploration")
	f.book.d.step=11
	f.travel(7,Vector2(791,575))
	f.book.mark("spool_l");f.book.mark("spool_r")
	f.scene.update_scene(.02,f)
	await picture("vault_boss")
	print("EDGE SUITE COMPLETE  steps=",d.stepcount,"  checks=",checks)
