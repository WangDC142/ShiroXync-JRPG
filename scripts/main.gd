extends Node
## Scene director and input. Campaign progress is deliberately kept separate from drills.
const Dragon=preload("res://scripts/dragon.gd")
const Strike=preload("res://scripts/strike_track.gd")
const Rules=preload("res://scripts/combat.gd")
const Story=preload("res://scripts/story.gd")
const World=preload("res://scripts/stage.gd")
const Sound=preload("res://scripts/sound.gd")
const Interface=preload("res://scripts/hud.gd")
const SAVE="user://districts.cfg"
const Expedition=preload("res://scripts/field/expedition.gd")
var field=Expedition.new()
var realtime=false
var field_battle=false
var route_test=false
var capture_mode=false
var battle=Rules.new()
var stage=World.new()
var sound=Sound.new()
var ui=Interface.new()
var mode="title"
var overlay=""
var return_overlay=""
var choice=0
var menu=0
var stage_id=0
var hard=false
var drill=false
var cleared=0
var best=["—","—","—"]
var sound_levels=[5,7]
var speed=1
var reduce_motion=false
var still_idle=false
var recovered=false
var can_backup=true
var auto_play=false
var active_skill=0
var selected_id=4
var boost=0
var picking=false
var left_tab=false
var transformed=false
var dialogue_no=0
var scene_no=0
var dialogue_time=0.0
var toast=""
var toast_time=0.0
var ev={}
var ev_time=0.0
var ev_span=1.0
var cut=0.0
var portraits_seen={}
var progress=0.0
var decision_wait=0.0
var start_clock=0.0
var global_time=0.0
var play_time=0.0
var last_hover=""
var muted=false
var intro=0.0
var test=false
var preview_units=[]
var special=false
var paused_from=""
var fullscreen=false
var _save_cfg=ConfigFile.new()
var popup_stack=[]
var anim_paused=false
var forecast_cache={}
var forecast_key=""
var record_path=SAVE
var reel_mode=false
var closing=false
var photo=false
var photo_paused=false
var photo_help=0.
var photo_feedback=""
var photo_feedback_time=0.
var before_zoom=1.
var writing_photo=false
var shots_path="user://captures"
var last_shot=""
var collection_units=[]
var collection_zoom=1.
var collection_caption=""
var using_pad=false
var trail_owner=null
var trail_pack={}
func in_drill():
	return trail_owner!=null and trail_pack.get("practice",false)
func _start_trail_battle():
	var state=trail_owner.fight_info
	speed=state.speed;reduce_motion=state.slow;still_idle=state.idle
	sound_levels=state.levels.duplicate()
	test=trail_owner.proof
	reel_mode=trail_owner.recording
	fullscreen=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	muted=trail_owner.muted;using_pad=trail_owner.pad
	stage.wild_depth=trail_owner.lens_scale;stage.snow_enabled=trail_owner.snow
	add_child(stage);add_child(sound);add_child(field)
	var source_record=trail_owner.book
	if in_drill():
		source_record=trail_owner.Records.new()
		source_record.restore(trail_owner.book.d.duplicate(true))
		if trail_pack.get("trial_arts",false):
			for known in source_record.d.skills:
				for idx in [4,5]:
					if idx not in known:known.append(idx)
		source_record.recover()
		if source_record.count("kit")<3:source_record.add("kit",3-source_record.count("kit"))
	field.bind_encounter(self,source_record,trail_pack)
	field_battle=true
	var canvas=CanvasLayer.new()
	canvas.layer=10;add_child(canvas)
	ui.app=self;canvas.add_child(ui)
	if muted:sound.mute()
	_apply_settings()
	enter_battle(2 if trail_pack.boss else (1 if in_drill() and trail_pack.id=="spider" else 0),false,false)
	stage.clock=trail_owner.clock
	intro=.111
func finish_contact(outcome):
	if not trail_owner:return
	get_parent().end_contact(outcome)


func _ready():
	if trail_owner:
		_start_trail_battle();return
	Engine.max_fps=60
	var full_idle="--idle-check" in OS.get_cmdline_user_args()
	var optics="--optics" in OS.get_cmdline_user_args() or full_idle or "--motion-qa" in OS.get_cmdline_user_args() or "--sets-qa" in OS.get_cmdline_user_args()
	route_test="--fieldqa" in OS.get_cmdline_user_args() or "--qa" in OS.get_cmdline_user_args()
	capture_mode=("--tour" in OS.get_cmdline_user_args() or "--reel" in OS.get_cmdline_user_args()) and OS.has_feature("editor")
	test=optics or route_test or capture_mode
	reel_mode=capture_mode
	if test:record_path="user://test_restore_"+str(OS.get_process_id())+".cfg"
	else:
		get_tree().auto_accept_quit=false
		_fit_window()
	if "--linktest" in OS.get_cmdline_user_args():record_path="user://patrol_link_"+str(OS.get_process_id())+".cfg"
	var loaded=not test and not reel_mode and _load_record()
	if loaded:
		cleared=clampi(_save_cfg.get_value("record","cleared",0),0,3)
		best=_save_cfg.get_value("record","best",best)
		sound_levels=_save_cfg.get_value("settings","levels",sound_levels)
		reduce_motion=_save_cfg.get_value("settings","gentle",false)
		still_idle=_save_cfg.get_value("settings","still_idle",false)
		speed=clampi(_save_cfg.get_value("settings","speed",1),1,2)
		fullscreen=_save_cfg.get_value("settings","full",false)
	add_child(stage)
	add_child(sound)
	add_child(field)
	field.bind(self)
	if loaded:field.load_progress(_save_cfg)
	var canvas=CanvasLayer.new()
	add_child(canvas)
	ui.app=self
	canvas.add_child(ui)
	if fullscreen and not test:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	_apply_settings()
	sound.music("base")
	intro=.54
	if recovered:say("已从上一份备份恢复巡逻进度。")
	if test:
		var path="res://tests/field_qa.gd"
		if optics:path="res://tests/optics.gd"
		if full_idle:path="res://tests/idle_motion.gd"
		if "--motion-qa" in OS.get_cmdline_user_args():path="res://tests/motion_qa.gd"
		if "--sets-qa" in OS.get_cmdline_user_args():path="res://tests/sets_qa.gd"
		if capture_mode:path="res://tests/tour.gd"
		var runner=load(path).new()
		runner.app=self
		add_child(runner)

func _fit_window():
	if DisplayServer.get_name()=="headless" or DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_WINDOWED:return
	var room=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	if room.size.x<360 or room.size.y<260:return
	var target=DisplayServer.window_get_size()
	var limit=room.size-Vector2i(38,66)
	if target.x<=limit.x and target.y<=limit.y:return
	var scale=minf(float(limit.x)/1600.,float(limit.y)/900.)
	var extent=Vector2i(16,9)*maxi(1,floori(scale*100.))
	DisplayServer.window_set_size(extent)
	DisplayServer.window_set_position(room.position+(room.size-extent)/2)

func _close_game():
	if closing:return
	closing=true
	set_process_input(false)
	set_process(false)
	save()
	sound.stop_all()
	# Let the audio mixer release the outstanding voices before destroying the tree.
	await get_tree().create_timer(.16,true,false,true).timeout
	get_tree().quit()

func _load_record(legacy="",standard=SAVE):
	recovered=false
	can_backup=true
	for path in preload("res://game/legacy.gd").paths(record_path,standard,legacy):
		var tmp=ConfigFile.new()
		if not FileAccess.file_exists(path) or tmp.load(path)!=OK:continue
		if tmp.has_section_key("journey","autosave") and not field.book.valid(tmp.get_value("journey","autosave")):continue
		if not tmp.has_section("record") and not tmp.has_section("journey"):continue
		# A damaged preference should not cost a player a complete mission.
		# Validate the journey strictly, but repair settings individually.
		var vol=tmp.get_value("settings","levels",[5,7])
		if not vol is Array or vol.size()!=2 or not vol[0] is int or not vol[1] is int:vol=[5,7]
		tmp.set_value("settings","levels",[clampi(vol[0],0,10),clampi(vol[1],0,10)])
		for option in ["gentle","still_idle","full"]:
			if not tmp.get_value("settings",option,false) is bool:tmp.set_value("settings",option,false)
		var rate=tmp.get_value("settings","speed",1)
		if not rate is int or rate not in [1,2]:tmp.set_value("settings","speed",1)
		var done=tmp.get_value("record","cleared",0)
		if not done is int or done not in range(4):tmp.set_value("record","cleared",0)
		var scores=tmp.get_value("record","best",["—","—","—"])
		if not scores is Array or scores.size()!=3:scores=["—","—","—"]
		for i in 3:
			if not scores[i] is String or scores[i] not in ["S","A","B","—"]:scores[i]="—"
		tmp.set_value("record","best",scores)
		recovered=path==record_path+".bak"
		can_backup=path==record_path
		_save_cfg=tmp
		return true
	can_backup=false
	return false

func save():
	if trail_owner:
		trail_owner.fight_info={"speed":speed,"levels":sound_levels.duplicate(),"slow":reduce_motion,"idle":still_idle}
		trail_owner.muted=muted;trail_owner.ambient.mute(muted)
		trail_owner.save_progress()
		return
	if reel_mode:return
	_save_cfg.set_value("record","cleared",cleared)
	_save_cfg.set_value("record","best",best)
	_save_cfg.set_value("settings","levels",sound_levels)
	_save_cfg.set_value("settings","gentle",reduce_motion)
	_save_cfg.set_value("settings","still_idle",still_idle)
	_save_cfg.set_value("settings","speed",speed)
	_save_cfg.set_value("settings","full",fullscreen)
	field.store_progress(_save_cfg)
	var absolute=ProjectSettings.globalize_path(record_path)
	if _save_cfg.save(record_path+".next")!=OK:
		say("无法写入存档，请检查可用空间。");return
	if can_backup and FileAccess.file_exists(record_path):
		DirAccess.copy_absolute(absolute,absolute+".bak")
	if DirAccess.rename_absolute(absolute+".next",absolute)!=OK:
		if _save_cfg.save(record_path)!=OK:say("无法写入存档，请检查可用空间。");return
	can_backup=true

func _apply_settings():
	sound.set_levels(sound_levels[0]/10.0,sound_levels[1]/10.0)
	stage.still_idle=still_idle
	stage.move_amount=.12 if reduce_motion else 1.0
	stage.haze=.08 if reduce_motion else .16

func _toggle_fullscreen():
	fullscreen=not fullscreen
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	save()

func say(text):
	toast=text
	toast_time=2.15

func page(page_name):
	stage.cinema=""
	stage.cinema_time=.0
	if photo:_viewfinder(false)
	if page_name!="fight":sound.cancel_scene()
	mode=page_name
	overlay=""
	popup_stack.clear()
	choice=0
	start_clock=0.
	last_hover=""
	toast_time=0.
	intro=.22
	ui.reset_focus()

func title():
	if trail_owner:
		finish_contact("victory" if battle.result=="win" else "flee");return
	if realtime:field.leave()
	field.encounter={}
	stage.show()
	stage.cam.make_current()
	ev={}
	auto_play=false
	hard=false
	drill=false
	preview_units=[]
	stage.set_room(-1)
	sound.music("base")
	page("title")

func start_story(n):
	drill=false
	hard=false
	auto_play=false
	scene_no=n
	stage_id=mini(n,2)
	dialogue_no=0
	page("dialogue")
	ev={}
	_set_line()

func line_now():
	return Story.SCRIPT[scene_no][dialogue_no]

func _set_line():
	dialogue_time=0.
	var line=line_now()
	stage.set_room(line[0])
	preview_units=[]
	if line[0]>=0:
		var preview=Rules.new()
		preview.start(line[0])
		preview_units=preview.units.slice(0,4)
	sound.music("base")
	intro=.13

func step_story(skip=false):
	if not skip and dialogue_time*34.<line_now()[3].length():
		dialogue_time=100.
		return
	if skip or dialogue_no+1>=Story.SCRIPT[scene_no].size():
		if scene_no<3:enter_battle(scene_no,false,false)
		else:
			page("ending")
			stage.set_room(-1)
			sound.music("base")
		return
	dialogue_no+=1
	_set_line()

func battle_log():
	# No combat log spoilers while an attack is still in flight.
	if not ev.is_empty() and ev.landed<ev.track.size()-1:return battle.history.slice(1)
	return battle.history

func enter_battle(n,advanced=false,practice=true,retrying=false):
	var discoveries=battle.retry_notes(ev) if retrying else {}
	page("fight")
	stage_id=n
	hard=advanced
	drill=practice
	auto_play=false
	if not practice and field_battle:
		battle.start(stage_id,hard,field.book.combat_config(),field.encounter,discoveries)
	else:
		field_battle=false
		battle.start(stage_id,hard,{},{},discoveries)
	var plate={3:"canal",4:"yard",6:"plant",7:"ice"}.get(field.book.d.area,"") if field_battle else ""
	stage.set_room(n,"snowtrail" if trail_owner else plate)
	for enemy_id in battle.living(false):
		if battle.units[enemy_id].kind=="dragon":ui.prepare_breath()
	stage.slots.clear()
	stage.shake=.0;stage.blink=.0
	sound.cancel_scene()
	sound.music("boss" if n==2 else "battle","river_bank" if trail_owner else "")
	ev={}
	play_time=0.
	portraits_seen.clear()
	open_turn()
	decision_wait=.7
	intro=.4
	if battle.units[4].get("duel",false):
		sound.prepare_dragon()
		start_cue("entry")

# A cue suspends the resolution clock and all command input. It never adds a
# fake action or changes status/initiative. Opening is skippable on the first run.
func start_cue(which):
	stage.cinema=which;stage.cinema_time=.0
	picking=false
	ui.reset_focus()
	if which=="entry":
		intro=.18;decision_wait=.42
	sound.dragon(which,speed)

func end_cue():
	var old=stage.cinema
	stage.cinema="";stage.cinema_time=.0
	if old=="defeat":
		_settle()
		return
	open_turn()

func skip_entry():
	if stage.cinema!="entry" or overlay!="":return
	sound.cancel_scene()
	stage.shake=.0;stage.blink=.0;stage.zoom=1.;stage.look=Vector2.ZERO;stage.dark=1.
	end_cue()

func _cue_step(dt):
	var before=stage.cinema_time
	stage.cinema_time+=dt*speed
	var now=stage.cinema_time
	if stage.cinema=="entry":
		if before<2.05 and now>=2.05:stage.shake=.85
		if before<2.64 and now>=2.64:stage.shake=.51
	if stage.cinema=="shift" and before<.56 and now>=.56:stage.shake=.51
	if now>=Dragon.CUES[stage.cinema]:end_cue()

func open_turn():
	forecast_key=""
	forecast_cache={}
	progress=0.
	boost=0
	picking=false
	active_skill=0
	if battle.result!="":
		_settle()
		return
	decision_wait=.32 if battle.actor>=4 else .45
	if selected_id not in battle.living(false):selected_id=battle.living(false)[0]
	last_hover=""
	ui.reset_focus()

func selection():
	if mode!="fight" or stage.cinema!="" or battle.actor<0 or battle.actor>=4 or not ev.is_empty() or auto_play:return []
	var m=battle.skills()[active_skill]
	if m.scope in ["allies","enemies"]:return battle.targets(active_skill)
	return [selected_id] if selected_id in battle.targets(active_skill) else []

func _switch_weapon(page=-1):
	if not _can_order() or picking:return
	if not battle.stance(page):return
	forecast_key=""
	forecast_cache={}
	last_hover=""
	_set_skill(active_skill if active_skill in battle.command_indices() else 0)
	sound.play("move",.77)

func _set_skill(n):
	if battle.actor<0 or battle.actor>=4 or not ev.is_empty():return
	if n not in battle.command_indices():return
	var old=active_skill
	active_skill=n
	var m=battle.skills()[n]
	if not m.boostable:boost=0
	var v=battle.targets(n)
	if selected_id not in v:
		selected_id=v[0]
		if m.scope=="ally":
			for j in v:
				var t=battle.units[j]
				var u=battle.units[selected_id]
				if float(t.hp)/t.max_hp<float(u.hp)/u.max_hp:selected_id=j
	if old!=n:picking=false

func choose_skill(n):
	if not _can_order():return
	if n not in battle.command_indices():return
	var was=picking and n==active_skill
	_set_skill(n)
	var m=battle.skills()[active_skill]
	if not m.enabled:
		say(m.reason)
		sound.play("cancel")
		return
	if was or m.scope in ["self","enemies","allies"]:
		execute(active_skill,selected_id,boost)
	else:
		picking=true
		sound.play("confirm")

func _can_order():
	return mode=="fight" and stage.cinema=="" and overlay=="" and ev.is_empty() and battle.actor>=0 and battle.actor<4 and not auto_play

func _boost(d):
	if not _can_order():return
	if not battle.skills()[active_skill].boostable:
		say("此指令不消耗增幅点。")
		return
	var v=clampi(boost+d,0,mini(3,battle.units[battle.actor].bp))
	if v==boost:
		sound.play("cancel",.55)
		if d>0:say("可分配的增幅点已用完。")
		return
	boost=v
	sound.play("boost" if d>0 else "move")

func cycle_target(step):
	var ids=battle.targets(active_skill)
	if ids.is_empty():return
	selected_id=ids[posmod(ids.find(selected_id)+step,ids.size())]
	sound.play("move")

func execute(si=0,target_id=-1,amount=0):
	if stage.cinema!="" or not ev.is_empty():return
	var out=battle.act(si,target_id,amount)
	if out.is_empty():return
	ev=out
	picking=false
	toast_time=0.
	ev_time=0.
	progress=0.
	cut=.0
	if ev.burst:
		# First reveal gets the full hold. On repeat casts, compress only
		# the announcing portrait, never a strike or the final spectacle.
		cut=.744 if portraits_seen.has(ev.actor) else 1.12
		portraits_seen[ev.actor]=true
	ev_span=Strike.build(ev)
	if ev.has("dragon_move"):sound.dragon(ev.dragon_move,speed)
	elif ev.burst:sound.note("burst",.93,1. if cut>1. else 1.217)
	else:_cast_audio()

func _cast_audio():
	if ev.burst:sound.ultimate(ev.actor,speed)
	elif ev.name=="防御":sound.note("guard",.93)
	elif ev.name=="急救包":sound.note("heal",.81)
	elif ev.element=="破防":sound.play("cancel",.46)

func _launch(beat):
	if ev.has("dragon_move"):return
	if ev.actor<4:
		sound.release(ev,beat,speed)
		return
	if ev.element in ["治疗","防御","破防"]:return
	var enemy=ev.before[ev.actor]
	sound.creature(enemy.kind,enemy.mode=="feed",speed>1)

func _impact(beat):
	if ev.element in ["治疗","防御","破防"]:return
	var finish=beat.idx==ev.track.size()-1
	stage.shake=1.08 if beat.crack else (.65 if ev.burst and finish else (.42 if finish else .30))
	stage.blink=.61 if beat.crack else ((.27 if finish else .145) if ev.burst else .108)
	if ev.has("dragon_move"):
		var heavy=Dragon.heavy(ev.dragon_move)
		stage.shake=(.84 if heavy else .54) if finish else .35
		stage.blink=.095 if heavy else .04
		sound.play("hit",.59 if finish else .45,.79 if finish else .94)
		return
	if beat.crack:
		# The sub and glass share a single stereo recording, even on group breaks.
		sound.fracture()
	elif ev.actor<4:
		sound.contact(ev,beat)
	else:sound.play("hit",.8)

func _settle():
	ev={}
	page("result")
	auto_play=false
	if battle.result=="win":
		sound.music("")
		sound.play("victory")
		if trail_owner:
			trail_owner.settle_trail(battle)
			if field.book.last_loot.get("up",0)>0:sound.play("rank",.6)
		elif field_battle:field.settle_win()
		elif not drill:cleared=maxi(cleared,stage_id+1)
		var grade=battle.rank_letter()
		if (not field_battle or field.encounter.id in ["mimic","lens","wyrm"]) and ["S","A","B","—"].find(grade)<["S","A","B","—"].find(best[stage_id]):best[stage_id]=grade
		save()
	else:
		sound.music("")
		sound.play("defeat")

func _advance_frame(dt):
	if mode=="dialogue":dialogue_time+=dt
	if mode!="fight":return
	play_time+=dt
	if stage.cinema!="":
		_cue_step(dt)
		return
	if ev.is_empty():
		decision_wait-=dt*speed
		if decision_wait<=0.:
			if battle.actor>=4:execute()
			elif auto_play and battle.actor>=0:
				var plan=battle.recommend(true)
				execute(plan[0],plan[1],plan[2])
	else:
		var prev=ev_time
		ev_time+=dt*speed
		if prev<cut and ev_time>=cut:_cast_audio()
		progress=clampf((ev_time-cut)/ev_span,0.,1.)
		Strike.advance(ev,ev_time-cut,_launch,_impact)
		if ev.has("audio_end"):sound.finish_combo(ev.time,ev.audio_end)
		if progress>=1.:
			var shift=ev.has("phase_shift")
			if shift:stage.previous_form=ev.before[4].phase
			ev={}
			if battle.units[4].get("duel",false) and battle.result=="win":start_cue("defeat")
			elif shift and battle.result=="":start_cue("shift")
			else:open_turn()

func _process(delta):
	var dt=minf(delta,.08)
	if photo:
		_update_viewfinder(dt)
		return
	global_time+=dt
	if not anim_paused:
		intro=maxf(0.,intro-dt)
		toast_time=maxf(0.,toast_time-dt)
		if overlay=="":
			start_clock+=dt
			_advance_frame(dt)
	if mode=="field":
		if not anim_paused:field.tick(dt)
		ui.queue_redraw()
		return
	var view_units=preview_units if mode=="dialogue" else battle.units
	var who=battle.actor if mode=="fight" else -1
	if not ev.is_empty():
		view_units=ev.shown
		who=ev.actor
	if stage.cinema!="":who=-1
	var focus="archive" if mode in ["chapters","archive"] else mode
	stage.frame(0. if anim_paused or overlay!="" else dt,view_units,who,selection(),ev,progress,focus,reduce_motion)
	ui.queue_redraw()

func push_overlay(name):
	if mode=="fight":sound.pause_scene(true)
	if overlay!="":popup_stack.append([overlay,menu])
	else:popup_stack.clear()
	overlay=name
	menu=0
	last_hover=""
	ui.reset_focus()
	sound.play("confirm",.7)

func pop_overlay():
	if overlay=="settings":save()
	if not popup_stack.is_empty():
		var last=popup_stack.pop_back()
		overlay=last[0]
		menu=last[1]
	else:
		overlay=""
		sound.pause_scene(false)
	last_hover=""
	ui.reset_focus()
	sound.play("cancel",.66)

func _change_choice(amount):
	if overlay!="":
		var limit={"pause":5,"settings":7,"guide":5,"log":maxi(1,battle_log().size()-8),"leave":2,"quit":2,"retry":2}[overlay]
		menu=posmod(menu+amount,limit)
		sound.play("move")
		return
	var max_count={"title":6,"chapters":3,"result":3,"archive":Rules.BESTIARY.size() if left_tab else 4,"ending":1}.get(mode,1)
	if in_drill() and mode=="result":max_count=3
	elif trail_owner and mode=="result" and battle.result=="lose":max_count=2
	choice=posmod(choice+amount,max_count)
	sound.play("move")

func _menu_confirm():
	match overlay:
		"pause":
			match menu:
				0:pop_overlay()
				1:push_overlay("guide")
				2:push_overlay("settings")
				3:push_overlay("retry")
				4:push_overlay("leave")
		"guide":
			if menu==4:pop_overlay()
			else:_change_choice(1)
		"log":pop_overlay()
		"settings":
			if menu==6:pop_overlay()
			else:_adjust(1)
		"quit","leave","retry":
			if menu==0:pop_overlay()
			else:
				if overlay=="quit":_close_game()
				elif overlay=="retry":enter_battle(stage_id,hard,drill,true)
				elif in_drill():finish_contact("drills")
				elif trail_owner:finish_contact("flee")
				else:title()

func _adjust(d):
	if menu in [0,1]:
		sound_levels[menu]=clampi(sound_levels[menu]+d,0,10)
		_apply_settings()
	elif menu==2:speed=3-speed;sound.scene_rate(speed)
	elif menu==3:reduce_motion=not reduce_motion;_apply_settings()
	elif menu==4:_toggle_fullscreen()
	elif menu==5:still_idle=not still_idle;_apply_settings()
	sound.play("move")
	save()

func confirm():
	if overlay!="":_menu_confirm();return
	if mode=="fight" and stage.cinema!="":skip_entry();return
	if mode=="field":field.confirm();return
	if mode!="fight":sound.play("confirm",.71)
	match mode:
		"title":
			match choice:
				0:field.start()
				1:page("chapters");hard=false
				2:page("archive");left_tab=false;transformed=false
				3:push_overlay("settings")
				4:
					save()
					if get_parent().has_method("cross_over"):get_parent().cross_over(false)
					else:
						get_tree().auto_accept_quit=true
						get_tree().change_scene_to_file("res://winter.tscn")
				5:push_overlay("quit")
		"dialogue":step_story()
		"chapters":enter_battle(choice,hard,true)
		"archive":
			if not left_tab:transformed=not transformed
			else:_change_choice(1)
		"fight":choose_skill(active_skill)
		"result":
			if in_drill():
				if choice==0:finish_contact("drills")
				elif choice==1:enter_battle(stage_id,hard,false,true)
				else:finish_contact("resume")
				return
			if trail_owner:
				if battle.result=="win":finish_contact(["victory","learn","camp"][choice])
				elif choice==0:enter_battle(stage_id,hard,false,true)
				else:finish_contact("flee")
				return
			if field_battle:
				if choice==2:title()
				elif battle.result=="lose" and choice==0:field.enter_current(true)
				elif battle.result=="lose":field.after_battle(true)
				else:field.after_battle(false,choice==1)
				return
			if choice==2:title()
			elif choice==1 or battle.result=="lose" and choice==0:
				if choice==1 and battle.result=="lose":title();page("chapters");choice=stage_id
				else:enter_battle(stage_id,hard,drill,true)
			elif drill:
				var n=stage_id
				var h=hard
				title()
				page("chapters")
				choice=n
				hard=h
			else:start_story(stage_id+1)
		"ending":
			if realtime:field.start()
			else:title()

func cancel():
	if overlay!="":pop_overlay();return
	match mode:
		"title":push_overlay("quit")
		"field":field.cancel()
		"result":
			if in_drill():finish_contact("resume")
			elif trail_owner:finish_contact("victory" if battle.result=="win" else "flee")
			elif field_battle:field.after_battle(battle.result!="win")
			else:title()
		"fight":
			if picking:picking=false;sound.play("cancel")
			elif auto_play:auto_play=false;sound.play("cancel");say("已切换为手动指挥")
			else:push_overlay("pause")
		"dialogue":push_overlay("leave")
		_:sound.play("cancel");title()

func _auto():
	if mode!="fight":return
	auto_play=not auto_play
	picking=false
	boost=0
	decision_wait=.6
	sound.play("confirm",.6)
	say("自动指挥已开启" if auto_play else "已切换为手动指挥")

func _speed():
	speed=3-speed
	sound.scene_rate(speed)
	save()
	sound.play("move")

func _switch_tab():
	if mode=="archive":
		left_tab=not left_tab
		choice=0
		transformed=false
	elif mode=="chapters":hard=not hard
	sound.play("move")

func _navigate(d,vert):
	if overlay!="":
		if overlay=="settings" and not vert:_adjust(d)
		else:_change_choice(d)
	elif mode=="fight":
		if not _can_order():return
		if picking or not vert:cycle_target(d)
		else:
			var line=battle.command_indices()
			_set_skill(line[posmod(line.find(active_skill)+d,line.size())])
			sound.play("move")
	elif mode=="dialogue":
		if d>0:step_story()
		elif dialogue_no>0:dialogue_no-=1;_set_line()
	elif mode in ["chapters","archive"] and vert:_switch_tab()
	else:_change_choice(d)


func handle_area(op:String,n:int,pressed:bool):
	if not pressed:
		if op=="option" and choice!=n:choice=n;sound.play("move")
		elif op=="menu" and menu!=n:menu=n;sound.play("move")
		elif op=="skill" and _can_order() and not picking and n!=active_skill:
			_set_skill(n)
			sound.play("move")
		elif op=="target" and _can_order() and n!=selected_id and n in battle.targets(active_skill):
			selected_id=n
			sound.play("move")
		return
	match op:
		"option":choice=n;confirm()
		"menu":menu=n;_menu_confirm()
		"choose":choice=n;sound.play("move")
		"set_menu":menu=n;sound.play("move")
		"confirm":confirm()
		"cancel":cancel()
		"skip":step_story(true)
		"entry_skip":skip_entry()
		"prev":
			if dialogue_no>0:dialogue_no-=1;_set_line()
		"switch":_switch_tab()
		"variant":transformed=not transformed;sound.play("confirm")
		"showcase":_viewfinder(true)
		"weapon":_switch_weapon(n)
		"skill":choose_skill(n)
		"target":
			if _can_order() and n in battle.targets(active_skill):
				selected_id=n
				var data=battle.skills()[active_skill]
				if data.enabled:execute(active_skill,n,boost)
				else:say(data.reason);sound.play("cancel")
		"adjust_down","adjust_up":
			menu=n
			_adjust(1 if op=="adjust_up" else -1)
		"boost":_boost(n)
		"pause","guide","log","settings":push_overlay(op)
		"auto":_auto()
		"speed":_speed()
		"mute":sound.mute();muted=sound.silent
		"browse":_change_choice(n)
		"target_cycle":cycle_target(n)
		"resume":pop_overlay()

func _input(event):
	if event is InputEventJoypadButton:using_pad=true
	elif event is InputEventKey or event is InputEventMouseButton:using_pad=false
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode==KEY_F2:
			_viewfinder(not photo)
			return
		if event.keycode==KEY_F10:
			if not writing_photo:_photograph()
			return
	if photo:
		_inspect_input(event)
		return
	if (reel_mode or capture_mode) and (event is InputEventMouseMotion or event is InputEventMouseButton):return
	if mode=="field" and overlay=="" and field.handle(event):return
	if event is InputEventMouseMotion:
		var a=ui.item_at(event.position)
		var key=str(a)
		if key!=last_hover:
			last_hover=key
			ui.hover=key
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if not a.is_empty() else Input.CURSOR_ARROW)
			if not a.is_empty():handle_area(a[0],a[1],false)
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_RIGHT:cancel()
		elif event.button_index==MOUSE_BUTTON_LEFT:
			var a=ui.item_at(event.position)
			if not a.is_empty():handle_area(a[0],a[1],true)
			elif mode=="dialogue" and overlay=="":step_story()
		elif event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var d=1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -1
			if _can_order():_boost(d)
			elif overlay!="":_change_choice(-d)
		return
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_A:confirm()
			JOY_BUTTON_B:cancel()
			JOY_BUTTON_DPAD_LEFT:_navigate(-1,false)
			JOY_BUTTON_DPAD_RIGHT:_navigate(1,false)
			JOY_BUTTON_DPAD_UP:_navigate(-1,true)
			JOY_BUTTON_DPAD_DOWN:_navigate(1,true)
			JOY_BUTTON_LEFT_SHOULDER:
				if overlay=="":_boost(-1)
			JOY_BUTTON_RIGHT_SHOULDER:
				if overlay=="":_boost(1)
			JOY_BUTTON_BACK:
				if overlay=="guide":pop_overlay()
				elif overlay=="" and mode in ["fight","title","chapters"]:push_overlay("guide")
			JOY_BUTTON_LEFT_STICK:_switch_weapon()
			JOY_BUTTON_RIGHT_STICK:
				if overlay=="log":pop_overlay()
				elif overlay=="" and mode=="fight":push_overlay("log")
			JOY_BUTTON_START:
				if overlay!="":pop_overlay()
				elif mode=="fight":push_overlay("pause")
				elif mode=="dialogue":step_story(true)
			JOY_BUTTON_X:
				if overlay!="":return
				if mode=="fight":_speed()
				else:_switch_tab()
			JOY_BUTTON_Y:
				if overlay!="":return
				if mode=="fight":_auto()
				else:confirm()
		return
	if not (event is InputEventKey and event.pressed and not event.echo):return
	var k=event.keycode
	if k==KEY_F11 or (k==KEY_ENTER and event.alt_pressed):_toggle_fullscreen();return
	if k==KEY_M:sound.mute();muted=sound.silent;say("已静音" if muted else "声音已恢复");return
	match k:
		KEY_ESCAPE,KEY_BACKSPACE,KEY_X:cancel();return
		KEY_ENTER,KEY_KP_ENTER,KEY_SPACE,KEY_Z:confirm();return
		KEY_A,KEY_LEFT:_navigate(-1,false);return
		KEY_D,KEY_RIGHT:_navigate(1,false);return
		KEY_W,KEY_UP:_navigate(-1,true);return
		KEY_S,KEY_DOWN:_navigate(1,true);return
	if overlay!="":
		if k in [KEY_F1,KEY_H,KEY_L,KEY_P]:pop_overlay()
		return
	if k in [KEY_H,KEY_F1] and mode in ["title","fight","chapters"]:push_overlay("guide");return
	if k==KEY_TAB:
		if mode=="fight":_speed()
		elif mode=="dialogue":step_story(true)
		else:_switch_tab()
		return
	if mode=="fight":
		match k:
			KEY_L:push_overlay("log")
			KEY_P:push_overlay("pause")
			KEY_T:_auto()
			KEY_Q:_boost(-1)
			KEY_E:_boost(1)
			KEY_R:_switch_weapon()
			KEY_B:choose_skill(4)
		if k>=KEY_1 and k<=KEY_7:choose_skill(k-KEY_1)
	elif mode=="archive" and k==KEY_E:_switch_tab()
	elif mode=="chapters" and k in [KEY_Q,KEY_E]:_switch_tab()


func predict():
	if not _can_order():return {}
	var key=str([battle.actor,battle.round_no,active_skill,selected_id,boost,battle.stage,battle.kits,battle.units[battle.actor].style])
	if key!=forecast_key:
		forecast_key=key
		forecast_cache=battle.forecast(active_skill,selected_id,boost,true)
	return forecast_cache

func _exit_tree():
	if not trail_owner and test and record_path!=SAVE:
		for suffix in ["",".next",".bak"]:
			if FileAccess.file_exists(record_path+suffix):DirAccess.remove_absolute(ProjectSettings.globalize_path(record_path+suffix))

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not test:
		_close_game()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and mode=="field" and not test and not closing:
		field.clear_path()
		save()


# The viewfinder uses the live 3D cameras. It never writes an edited game state.
func _viewfinder(on):
	if photo==on or writing_photo:return
	if on:
		if overlay!="" or mode not in ["title","field","fight","archive"] or (mode=="field" and field.panel!=""):
			say("返回标题、档案、探索或战斗指令界面后，按 F2 取景。")
			return
		if mode=="fight" and not _can_order():
			say("请在手动选择指令时按 F2 取景。")
			return
		if mode=="field":
			field.clear_path()
			field.walk_dir=Vector2.ZERO
			for q in field.formation:q.walk=false
		before_zoom=field.scene.zoom_factor
		field.scene.inspection_target=field.scene.look
		photo_help=3.1
	else:
		field.scene.zoom_factor=before_zoom
		field.scene.settle=true
		photo_help=0.
	photo=on
	photo_feedback=""
	photo_feedback_time=0.
	photo_paused=false
	_reset_lens()
	if mode=="archive":
		if on:_show_model()
		else:
			stage.archive_actor=-1
			stage.archive_pose=0
			collection_units.clear()
			stage.set_room(-1)
	ui.reset_focus()
	last_hover=""
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN if photo else Input.MOUSE_MODE_VISIBLE)
	ui.queue_redraw()
func _reset_lens():
	field.scene.inspecting=photo and mode=="field"
	stage.inspecting=photo
	stage.inspection_zoom=1.
	stage.inspection_pan=Vector2.ZERO
func _lens_zoom(step):
	if mode=="field":
		field.scene.zoom_factor=clampf(field.scene.zoom_factor-.075*step,.59,1.27)
		field.scene.settle=true
	else:stage.inspection_zoom=clampf(stage.inspection_zoom+.125*step,1.,5.25 if mode=="archive" else 2.75)
func _inspect_input(event):
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP:_lens_zoom(1)
			MOUSE_BUTTON_WHEEL_DOWN:_lens_zoom(-1)
			MOUSE_BUTTON_RIGHT:_viewfinder(false)
			MOUSE_BUTTON_LEFT:
				if not writing_photo:_photograph()
		return
	if event is InputEventJoypadButton and event.pressed:
		match event.button_index:
			JOY_BUTTON_B:_viewfinder(false)
			JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT:
				if mode=="archive":_cycle_model(-1 if event.button_index==JOY_BUTTON_DPAD_LEFT else 1)
			JOY_BUTTON_X:
				if mode=="archive":_cycle_pose()
			JOY_BUTTON_Y:
				if mode=="archive":_cycle_form()
			JOY_BUTTON_RIGHT_SHOULDER:_lens_zoom(1)
			JOY_BUTTON_LEFT_SHOULDER:_lens_zoom(-1)
			JOY_BUTTON_A:
				if not writing_photo:_photograph()
		return
	if not (event is InputEventKey and event.pressed):return
	var key=event.keycode
	if key in [KEY_EQUAL,KEY_KP_ADD]:_lens_zoom(1);return
	if key in [KEY_MINUS,KEY_KP_SUBTRACT]:_lens_zoom(-1);return
	if event.echo:return
	if mode=="archive":
		match key:
			KEY_Q:_cycle_model(-1);return
			KEY_E:_cycle_model(1);return
			KEY_R:_cycle_pose();return
			KEY_TAB,KEY_ENTER:_cycle_form();return
	match key:
		KEY_ESCAPE,KEY_BACKSPACE,KEY_X:_viewfinder(false)
		KEY_H,KEY_F1:photo_help=0. if photo_help>.0 else 4.2
		KEY_SPACE:photo_paused=not photo_paused
		KEY_HOME:
			stage.inspection_zoom=collection_zoom if mode=="archive" else 1.
			stage.inspection_pan=Vector2.ZERO
			field.scene.zoom_factor=before_zoom
			field.scene.inspection_target=field.book.d.pos+Vector2(0.,-field.Atlas.SCALE[field.book.d.area]*.85)
			field.scene.settle=true
		KEY_F11:_toggle_fullscreen()
func _update_viewfinder(dt):
	photo_help=maxf(0.,photo_help-dt)
	photo_feedback_time=maxf(0.,photo_feedback_time-dt)
	var delta=0. if photo_paused else dt
	global_time+=delta
	intro=0.
	toast_time=0.
	var direction=field._read_direction()
	if mode=="field":
		var sc=field.scene
		sc.inspection_target+=direction*430.*sc.zoom_factor*dt
		var pad=Vector2(.5,.28125)*field.Atlas.VIEW[sc.current]*sc.zoom_factor+Vector2.ONE
		sc.inspection_target=sc.inspection_target.clamp(pad,field.atlas.bounds-pad)
		if photo_paused:sc.settle=true
		sc.update_scene(delta,field)
	else:
		var fence=Vector2(758,410)*(1.-1./stage.inspection_zoom)
		stage.inspection_pan=(stage.inspection_pan+direction*540.*dt/stage.inspection_zoom).clamp(-fence,fence)
		if mode=="archive":stage.frame(delta,collection_units,-1,[],{},0.,"display",reduce_motion)
		else:stage.frame(delta,battle.units,battle.actor if mode=="fight" else -1,[],{},0.,mode,reduce_motion)
	ui.queue_redraw()
func _show_model():
	var sample=Rules.new()
	var kind=ui.KINDS[choice] if left_tab else "jelly"
	var arena=[0,0,1,1,1,2,1,1,2][choice] if left_tab else [0,1,2,0][choice]
	var plate=["","","yard","canal","yard","","plant","yard","ice"][choice] if left_tab else ["","canal","","ice"][choice]
	sample.start(arena,false,{},{"wave":[kind]})
	collection_units=sample.units
	stage.set_room(arena,plate)
	stage.dark=1.
	stage.archive_actor=4 if left_tab else choice
	stage.archive_pose=0
	stage.inspection_pan=Vector2.ZERO
	collection_zoom=clampf(433./float(stage.HEIGHTS[kind]),1.58,3.68) if left_tab else 3.18
	stage.inspection_zoom=collection_zoom
	_refresh_model()
func _refresh_model():
	if not left_tab:collection_units[choice].burst=2 if transformed else 0
	var name=Rules.BESTIARY[ui.KINDS[choice]][0] if left_tab else Rules.NAMES[choice]
	var version="" if left_tab else ("　·　同步爆发" if transformed else "　·　常态")
	if left_tab and ui.KINDS[choice]=="dragon":version="　·　"+Dragon.PHASES[collection_units[4].phase-1]
	var poses=stage.Beasts.titles_for(ui.KINDS[choice]) if left_tab else stage.Heroes.titles(choice)
	collection_caption=name+version+"　/　"+poses[stage.archive_pose]
	photo_help=4.5
	photo_feedback_time=0.
func _cycle_model(dir):
	choice=posmod(choice+dir,ui.KINDS.size() if left_tab else 4)
	_show_model()
	sound.play("move",.47)
func _cycle_pose():
	stage.archive_pose=posmod(stage.archive_pose+1,stage.Beasts.poses_for(ui.KINDS[choice]).size() if left_tab else stage.Heroes.titles(choice).size())
	_refresh_model()
	sound.play("turn",.4)
func _cycle_form():
	if left_tab:
		if ui.KINDS[choice]!="dragon":_cycle_pose();return
		collection_units[4].phase=collection_units[4].phase%3+1
		_refresh_model()
		sound.play("chime",.42)
		return
	transformed=not transformed
	_refresh_model()
	sound.play("chime",.42)
func _photograph():
	if DisplayServer.get_name()=="headless" or closing:return
	writing_photo=true
	photo_help=0.
	photo_feedback_time=0.
	ui.queue_redraw()
	await get_tree().process_frame
	RenderingServer.force_draw(false)
	var img=get_viewport().get_texture().get_image()
	var path=ProjectSettings.globalize_path(shots_path)
	var name="ShiroSync_"+Time.get_datetime_string_from_system(false,true).replace(":","-").replace(" ","_")+"_"+str(Time.get_ticks_msec())+".png"
	var file=path.path_join(name)
	var ok=DirAccess.make_dir_recursive_absolute(path)==OK and img.save_png(file)==OK
	if ok:last_shot=file
	var note="已保存 %d × %d 原图　·　存档目录下的 captures 文件夹"%[img.get_width(),img.get_height()] if ok else "无法保存图片，请检查磁盘空间。"
	writing_photo=false
	if photo:
		photo_feedback=note
		photo_feedback_time=2.1
	else:say(note)
	sound.play("turn" if ok else "cancel",.55)
