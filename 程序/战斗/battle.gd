extends Node
## Standalone roster selection, combat and rematches.
const Bear=preload("res://程序/战斗/white_bear.gd")
var cue_chain=[]
const Dragon=preload("res://程序/战斗/dragon.gd")
const Strike=preload("res://程序/战斗/strike_track.gd")
const Rules=preload("res://程序/战斗/combat.gd")
const World=preload("res://程序/战斗/stage.gd")
const Sound=preload("res://程序/战斗/sound.gd")
const Interface=preload("res://程序/战斗/hud.gd")
var battle=Rules.new()
var stage=World.new()
var sound=Sound.new()
var ui=Interface.new()
var mode="select"
var overlay=""
var choice=0
var menu=0
var stage_id=0
var sound_levels=[5,7,7]
var speed=1
var reduce_motion=false
var still_idle=false
var auto_play=false
var active_skill=0
var command_page="main"
var command_index=0

func town_orders():
	return from_valley and not story_fight and Journey.area=="town"

func command_list():
	match command_page:
		"skills":return battle.command_indices().filter(func(i):return i in [1,2,4,6])
		"items":return [5]
		"escape":return [-1,-1]
	return [0,-1,3,-1,-1]

func category_only():
	return town_orders() and (command_page=="escape" or (command_page=="main" and command_index in [1,3,4]))

func _focus_order(i):
	var entries=command_list()
	command_index=posmod(i,entries.size())
	var slot=entries[command_index]
	if slot>=0:_set_skill(slot)

func _open_orders(section,i=0):
	command_page=section
	last_hover=""
	ui.reset_focus()
	_focus_order(i)

func _order_confirm():
	if not _can_order():return
	if picking:choose_skill(active_skill);return
	if command_page=="escape":
		if command_index==0:cancel()
		else:_return_to_valley()
		return
	if category_only():
		_open_orders({1:"skills",3:"items",4:"escape"}[command_index])
		sound.play("ui_confirm")
		return
	choose_skill(active_skill)

func _quick_order(slot):
	if not _can_order() or slot not in battle.command_indices():return
	if town_orders():
		if command_page=="escape":return
		var section="main" if slot in [0,3] else ("items" if slot==5 else "skills")
		command_page=section
		_open_orders(section,command_list().find(slot))
	choose_skill(slot)

var selected_id=4
var boost=0
var picking=false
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
var fullscreen=false
var popup_stack=[]
var anim_paused=false
var forecast_cache={}
var forecast_key=""
var reel_mode=false
var closing=false
var photo=false
var photo_paused=false
var photo_help=0.
var photo_feedback=""
var photo_feedback_time=0.
var writing_photo=false
var shots_path="user://captures"
var last_shot=""
var using_pad=false
var from_valley=false
var story_fight=false
var earned_silver=0
var returning=false
const Roster=preload("res://程序/战斗/roster.gd")
var planner=null
var roster=Roster.new()
var match_title=""
var match_spec={}
var party_spec={}

func _ready():
	get_tree().auto_accept_quit=false
	fullscreen=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
	var settings=ConfigFile.new()
	if not Journey.no_disk and settings.load("user://arena.cfg")==OK:
		speed=clampi(int(settings.get_value("battle","speed",1)),1,2)
		reduce_motion=settings.get_value("battle","reduced",false)
		still_idle=settings.get_value("battle","still",false)
		sound_levels=[clampi(int(settings.get_value("battle","music",5)),0,10),clampi(int(settings.get_value("battle","fx",7)),0,10)]
		sound_levels.append(clampi(int(settings.get_value("battle","ambience",sound_levels[1])),0,10))
		muted=settings.get_value("battle","muted",false)
	add_child(stage)
	add_child(sound)
	var canvas=CanvasLayer.new()
	canvas.layer=10
	add_child(canvas)
	ui.app=self
	canvas.add_child(ui)
	if muted:sound.mute()
	from_valley=not Journey.pending.is_empty()
	story_fight=from_valley and not Journey.pending.free
	if from_valley and muted!=Journey.quiet:
		sound.mute()
		muted=Journey.quiet
	_apply_settings()
	if story_fight:
		roster.foes=Journey.pending.wave.duplicate()
		roster.heroes=[0,1,2,3]
		begin_match()
		# Prime projected cels before the first CanvasItem draw after a field encounter.
		_process(0.0)
	else:
		show_roster()
		if from_valley:say("ESC  返回"+Journey.NAMES[Journey.area])

func _return_to_valley():
	if returning:return
	returning=true
	closing=true
	set_process_input(false)
	set_process(false)
	sound.stop_all()
	Journey.quiet=muted
	Journey.save_now()
	Journey.call_deferred("return_from_battle")

func _roster_or_return():
	if story_fight:_return_to_valley()
	else:show_roster()

func show_roster():
	sound.pause_scene(false)
	sound.cancel_scene()
	sound.music("","river_bank")
	ev={}
	auto_play=false
	picking=false
	forecast_key=""
	cue_chain.clear()
	roster.focus=4 if roster.foes.is_empty() else 4+Roster.FOES.find(roster.foes[0])
	roster.keyboard=false
	page("select")
	stage.preview()
	ui.queue_redraw()

func begin_match():
	if not roster.valid():
		sound.play("ui_cancel")
		say("请选择至少一名队员和一个对手。")
		return
	match_spec=roster.encounter()
	match_title=roster.caption()
	party_spec=roster.party()
	if story_fight:
		party_spec.kits+=Journey.herbs
		if Journey.carried.has("温麦饼"):party_spec.kits+=1
		for member in party_spec.team:
			if Journey.carried.has("雁纹短剑"):member.pow+=2
			if Journey.carried.has("秋苹果"):member.sync+=5
		if Journey.rested:
			for member in party_spec.team:
				member.sync+=15
	selected_id=4
	sound.play("ui_confirm")
	enter_battle(match_spec.stage)

func select_slot(index,solo=false):
	if index in [101,102] and not story_fight:
		planner=preload("res://程序/战斗/round_session.gd").new()
		planner.start(self,index==102)
		return
	if index==Roster.START:
		begin_match()
		return
	if index==Roster.EXIT:
		if from_valley:_return_to_valley()
		else:_close_game()
		return
	if index==Roster.SOUND:
		sound.mute()
		muted=sound.silent
		save()
		return
	if index==Roster.SCREEN:
		_toggle_fullscreen()
		return
	if index==Roster.ALL:
		roster.heroes=[0,1,2,3]
		sound.play("ui_confirm",.71)
		return
	if index==Roster.CLEAR:
		roster.foes.clear()
		sound.play("ui_cancel",.72)
		return
	if index==Roster.UNDO:
		if not roster.foes.is_empty():roster.foes.pop_back()
		return
	if index<0 or index>=Roster.START:return
	roster.focus=index
	var error=roster.toggle(index,solo)
	toast_time=0.
	if error!="":
		say(error)
		sound.play("ui_cancel")
	else:sound.play("ui_confirm",.71)

func _select_input(event):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_P,KEY_T]:
		select_slot(101 if event.keycode==KEY_P else 102)
		return
	if event is InputEventMouseMotion:
		var a=ui.item_at(event.position)
		var key=str(a)
		roster.keyboard=false
		if key!=last_hover:
			last_hover=key
			ui.hover=key
			Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if not a.is_empty() else Input.CURSOR_ARROW)
			if not a.is_empty() and a[1]<=Roster.START:
				roster.focus=a[1]
				sound.play("ui_move",.47)
		return
	if event is InputEventMouseButton and event.pressed:
		var a=ui.item_at(event.position)
		if a.is_empty():return
		if event.button_index==MOUSE_BUTTON_LEFT:select_slot(a[1])
		elif event.button_index==MOUSE_BUTTON_RIGHT and a[1]<Roster.START:
			if a[1]<4:select_slot(a[1],true)
			else:roster.remove_one(a[1])
		return
	var code=-1
	if event is InputEventKey and event.pressed and not event.echo:
		code=event.keycode
		if code==KEY_ENTER and event.alt_pressed:_toggle_fullscreen();return
	elif event is InputEventJoypadButton and event.pressed:
		code={JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_X:KEY_R,JOY_BUTTON_START:KEY_SPACE,JOY_BUTTON_B:KEY_BACKSPACE,JOY_BUTTON_Y:KEY_TAB}.get(event.button_index,-1)
	if code<0:return
	roster.keyboard=true
	ui.hover=""
	last_hover=""
	match code:
		KEY_F11:_toggle_fullscreen()
		KEY_M:select_slot(Roster.SOUND)
		KEY_ESCAPE:_close_game()
		KEY_BACKSPACE:select_slot(Roster.UNDO)
		KEY_DELETE:roster.remove_one(roster.focus)
		KEY_SPACE:begin_match()
		KEY_ENTER,KEY_KP_ENTER,KEY_Z:select_slot(roster.focus)
		KEY_R:select_slot(roster.focus,true)
		KEY_A,KEY_LEFT:roster.navigate(-1,0)
		KEY_D,KEY_RIGHT:roster.navigate(1,0)
		KEY_W,KEY_UP:roster.navigate(0,-1)
		KEY_S,KEY_DOWN:roster.navigate(0,1)
		KEY_TAB:roster.focus=4 if roster.focus<4 else (Roster.START if roster.focus<Roster.START else 0)
	if code in [KEY_A,KEY_LEFT,KEY_D,KEY_RIGHT,KEY_W,KEY_UP,KEY_S,KEY_DOWN,KEY_TAB]:sound.play("ui_move",.58)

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

func save():
	if Journey.no_disk:return
	var cfg=ConfigFile.new()
	cfg.set_value("battle","speed",speed)
	cfg.set_value("battle","reduced",reduce_motion)
	cfg.set_value("battle","still",still_idle)
	cfg.set_value("battle","music",sound_levels[0])
	cfg.set_value("battle","fx",sound_levels[1])
	cfg.set_value("battle","ambience",sound_levels[2])
	cfg.set_value("battle","muted",muted)
	cfg.save("user://arena.cfg")

func _apply_settings():
	sound.set_levels(sound_levels[0]/10.0,sound_levels[1]/10.0,sound_levels[2]/10.0)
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

func battle_log():
	# No combat log spoilers while an attack is still in flight.
	if not ev.is_empty() and ev.landed<ev.track.size()-1:return battle.history.slice(1)
	return battle.history

func enter_battle(n,retrying=false):
	var discoveries=battle.retry_notes(ev) if retrying else {}
	page("fight")
	stage_id=n
	cue_chain.clear()
	auto_play=false
	battle.start(stage_id,false,party_spec,match_spec,discoveries)
	stage.team=battle.roster.duplicate()
	stage.enemy_count=match_spec.wave.size()
	stage.result_clock=.0
	ui.order_actor=-1
	sound.pause_scene(false)
	stage.set_room(n)
	for enemy_id in battle.living(false):
		if battle.units[enemy_id].kind=="dragon":ui.prepare_breath()
	stage.slots.clear()
	stage.shake=.0;stage.blink=.0
	sound.cancel_scene()
	sound.music("boss" if n==2 else "battle","" if battle.units[4].get("quarry",false) else "river_bank")
	ev={}
	play_time=0.
	portraits_seen.clear()
	open_turn()
	decision_wait=.7
	intro=.4
	if battle.units[4].get("duel",false):
		sound.prepare_dragon()
		start_cue("entry")
	elif battle.units[4].get("quarry",false):
		start_cue("bear_enter")

# A cue suspends the resolution clock and all command input. It never adds a
# fake action or changes status/initiative. Opening is skippable on the first run.
func start_cue(which):
	stage.cinema=which;stage.cinema_time=.0
	picking=false
	ui.reset_focus()
	if which=="entry":
		intro=.18;decision_wait=.42
	if which in Bear.CUES:sound.thaw(which,speed)
	else:sound.dragon(which,speed)

func end_cue():
	var old=stage.cinema
	stage.cinema="";stage.cinema_time=.0
	if not cue_chain.is_empty():
		start_cue(cue_chain.pop_front())
		return
	if old in ["defeat","bear_free"]:
		_settle()
		return
	open_turn()

func skip_entry():
	if overlay!="":return
	if stage.cinema!="entry" and (stage.cinema not in Bear.CUES or stage.cinema_time<.35):return
	sound.cancel_scene()
	stage.shake=.0;stage.blink=.0;stage.zoom=1.;stage.look=Vector2.ZERO;stage.dark=1.
	end_cue()

func _cue_step(dt):
	var before=stage.cinema_time
	stage.cinema_time+=dt*speed
	var now=stage.cinema_time
	if stage.cinema in Bear.CUES:
		var beat={"bear_enter":1.66,"bear_grass":.71,"bear_ice":.76,"bear_core":.87,"bear_free":.67}[stage.cinema]
		if before<beat and now>=beat:
			stage.shake=.07 if stage.cinema=="bear_grass" else .45
			stage.blink=.055 if stage.cinema=="bear_grass" else .17
		if now>=Bear.CUES[stage.cinema]:end_cue()
		return
	if stage.cinema=="entry":
		if before<2.05 and now>=2.05:stage.shake=.85
		if before<2.64 and now>=2.64:stage.shake=.51
	if stage.cinema=="shift" and before<.56 and now>=.56:stage.shake=.51
	if now>=Dragon.CUES[stage.cinema]:end_cue()

func open_turn():
	command_page="main";command_index=0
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
	if planner!=null:return []
	if category_only():return []
	if mode!="fight" or stage.cinema!="" or battle.actor<0 or battle.actor>=4 or not ev.is_empty() or auto_play:return []
	var m=battle.skills()[active_skill]
	if m.scope in ["allies","enemies"]:return battle.targets(active_skill)
	return [selected_id] if selected_id in battle.targets(active_skill) else []

func _switch_weapon(page=-1):
	if not _can_order() or picking:return
	if town_orders() and command_page in ["escape","items"]:return
	if not battle.stance(page):return
	forecast_key=""
	forecast_cache={}
	last_hover=""
	if town_orders() and command_page=="skills":
		_focus_order(maxi(0,command_list().find(active_skill)))
	else:_set_skill(active_skill if active_skill in battle.command_indices() else 0)
	sound.play("ui_move",.77)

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
		sound.play("ui_cancel")
		return
	if was or m.scope in ["self","enemies","allies"]:
		execute(active_skill,selected_id,boost)
	else:
		picking=true
		sound.play("ui_confirm")

func _can_order():
	return mode=="fight" and stage.cinema=="" and overlay=="" and ev.is_empty() and battle.actor>=0 and battle.actor<4 and not auto_play

func _boost(d):
	if category_only():return
	if not _can_order():return
	if not battle.skills()[active_skill].boostable:
		say("此指令不消耗增幅点。")
		return
	var v=clampi(boost+d,0,mini(3,battle.units[battle.actor].bp))
	if v==boost:
		sound.play("ui_cancel",.55)
		if d>0:say("可分配的增幅点已用完。")
		return
	boost=v
	sound.play("boost" if d>0 else "ui_move")

func cycle_target(step):
	var ids=battle.targets(active_skill)
	if ids.is_empty():return
	selected_id=ids[posmod(ids.find(selected_id)+step,ids.size())]
	sound.play("ui_move")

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
	elif ev.has("bear_move"):sound.thaw(ev.bear_move,speed)
	elif ev.burst:sound.note("burst",.93,1. if cut>1. else 1.217)
	else:_cast_audio()

func _cast_audio():
	if ev.burst:sound.ultimate(ev.actor,speed)
	elif ev.name=="防御":sound.note("guard",.93)
	elif ev.name=="急救包":sound.note("heal",.81)
	elif ev.element=="破防":sound.play("cancel",.46)

func _launch(beat):
	if ev.has("dragon_move") or ev.has("bear_move"):return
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
	if ev.has("bear_move"):
		stage.shake=.12 if beat.hits.is_empty() else (.84 if ev.bear_move=="crush" else .47)
		stage.blink=.075
		return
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
	earned_silver=0
	if story_fight and battle.result=="win":
		var before=Journey.silver
		Journey.victory()
		earned_silver=Journey.silver-before
	auto_play=false
	if battle.result=="win":
		sound.music("")
		if battle.units[4].get("quarry",false):sound.note("note_light",.67)
		else:sound.play("victory")
	else:
		sound.music("")
		sound.play("defeat")

func _advance_frame(dt):
	if planner!=null:
		planner.advance(dt)
		return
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
			if ev.get("rescue",false):
				ev={}
				auto_play=false
				sound.music("")
				start_cue("bear_free")
				return
			if ev.get("first_thaw",false) or ev.has("quarry_shift"):stage.previous_form=ev.before[4].phase
			if ev.get("first_thaw",false):cue_chain.append("bear_grass")
			if ev.has("quarry_shift"):cue_chain.append("bear_core" if ev.quarry_shift==3 else "bear_ice")
			if not cue_chain.is_empty():
				ev={}
				start_cue(cue_chain.pop_front())
				return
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
	if mode=="select":
		intro=maxf(0.,intro-dt)
		toast_time=maxf(0.,toast_time-dt)
		stage.clock+=dt
		stage.update_wild()
		ui.queue_redraw()
		return
	if not anim_paused:
		intro=maxf(0.,intro-dt)
		toast_time=maxf(0.,toast_time-dt)
		if overlay=="":
			start_clock+=dt
			_advance_frame(dt)
	var view_units=battle.units
	var who=battle.actor if mode=="fight" and planner==null else -1
	if not ev.is_empty():
		view_units=ev.shown
		who=ev.actor
	if stage.cinema!="":who=-1
	var focus=mode
	stage.frame(0. if anim_paused or overlay!="" or (planner!=null and planner.paused) else dt,view_units,who,selection(),ev,progress,focus,reduce_motion)
	ui.queue_redraw()

func push_overlay(name):
	if stage.cinema=="bear_free":return
	if mode=="fight":sound.pause_scene(true)
	if overlay!="":popup_stack.append([overlay,menu])
	else:popup_stack.clear()
	overlay=name
	menu=0
	last_hover=""
	ui.reset_focus()
	sound.play("ui_confirm",.7)

func pop_overlay():
	if overlay in ["settings","audio"]:save()
	if not popup_stack.is_empty():
		var last=popup_stack.pop_back()
		overlay=last[0]
		menu=last[1]
	else:
		overlay=""
		sound.pause_scene(false)
	last_hover=""
	ui.reset_focus()
	sound.play("ui_cancel",.66)

func _change_choice(amount):
	if overlay!="":
		var limit={"pause":5,"settings":6,"audio":5,"guide":5,"log":maxi(1,battle_log().size()-8),"leave":2,"retry":2}[overlay]
		menu=posmod(menu+amount,limit)
		sound.play("ui_move")
		return
	var max_count=2
	choice=posmod(choice+amount,max_count)
	sound.play("ui_move")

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
			if menu==5:pop_overlay()
			elif menu==0:push_overlay("audio")
			else:_adjust(1)
		"audio":
			if menu==4:pop_overlay()
			elif menu==0:_adjust(1)
			else:
				sound_levels[menu-1]=[5,7,7][menu-1]
				_apply_settings()
				save()
				sound.play("ui_move")
		"leave","retry":
			if menu==0:pop_overlay()
			else:
				if overlay=="retry":enter_battle(stage_id,true)
				else:_roster_or_return()

func _adjust(d):
	if overlay=="audio":
		if menu==0:
			sound.mute()
			muted=sound.silent
		elif menu in [1,2,3]:
			sound_levels[menu-1]=clampi(sound_levels[menu-1]+d,0,10)
			_apply_settings()
		else:return
	elif menu==1:speed=3-speed;sound.scene_rate(speed)
	elif menu==2:reduce_motion=not reduce_motion;_apply_settings()
	elif menu==3:_toggle_fullscreen()
	elif menu==4:still_idle=not still_idle;_apply_settings()
	else:return
	sound.play("ui_move")
	save()

func confirm():
	if overlay!="":_menu_confirm();return
	if mode=="fight" and stage.cinema!="":skip_entry();return
	if mode!="fight":sound.play("ui_confirm",.71)
	match mode:
		"fight":
			if town_orders():_order_confirm()
			else:choose_skill(active_skill)
		"result":
			if choice==0:_roster_or_return()
			else:enter_battle(stage_id,true)

func cancel():
	if overlay!="":pop_overlay();return
	match mode:
		"result":_roster_or_return()
		"fight":
			if picking:picking=false;sound.play("ui_cancel")
			elif town_orders() and _can_order() and command_page!="main":
				_open_orders("main",{"skills":1,"items":3,"escape":4}[command_page])
				sound.play("ui_cancel")
			elif auto_play:auto_play=false;sound.play("ui_cancel");say("已切换为手动指挥")
			else:push_overlay("pause")

func _auto():
	if mode!="fight" or stage.cinema!="":return
	auto_play=not auto_play
	picking=false
	boost=0
	decision_wait=.6
	sound.play("ui_confirm",.6)
	say("自动指挥已开启" if auto_play else "已切换为手动指挥")

func _speed():
	speed=3-speed
	sound.scene_rate(speed)
	save()
	sound.play("ui_move")

func _navigate(d,vert):
	if overlay!="":
		if overlay in ["settings","audio"] and not vert:_adjust(d)
		else:_change_choice(d)
	elif mode=="fight":
		if not _can_order():return
		if town_orders() and not picking:
			_focus_order(command_index+d)
			sound.play("ui_move")
		elif picking or not vert:cycle_target(d)
		else:
			var line=battle.command_indices()
			_set_skill(line[posmod(line.find(active_skill)+d,line.size())])
			sound.play("ui_move")
	else:_change_choice(d)


func handle_area(op:String,n:int,pressed:bool):
	if not pressed:
		if op=="option" and choice!=n:choice=n;sound.play("ui_move")
		elif op=="menu" and menu!=n:menu=n;sound.play("ui_move")
		elif op=="order" and _can_order() and not picking and command_index!=n:
			_focus_order(n);sound.play("ui_move")
		elif op=="skill" and _can_order() and not picking and n!=active_skill:
			_set_skill(n)
			sound.play("ui_move")
		elif op=="target" and _can_order() and n!=selected_id and n in battle.targets(active_skill):
			selected_id=n
			sound.play("ui_move")
		return
	match op:
		"option":choice=n;confirm()
		"menu":menu=n;_menu_confirm()
		"choose":choice=n;sound.play("ui_move")
		"set_menu":menu=n;sound.play("ui_move")
		"confirm":confirm()
		"cancel":cancel()
		"entry_skip":skip_entry()
		"weapon":_switch_weapon(n)
		"order":
			if _can_order() and not picking:
				_focus_order(n);_order_confirm()
		"skill":choose_skill(n)
		"target":
			if _can_order() and (not town_orders() or picking) and n in battle.targets(active_skill):
				selected_id=n
				var data=battle.skills()[active_skill]
				if data.enabled:execute(active_skill,n,boost)
				else:say(data.reason);sound.play("ui_cancel")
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
	if closing:return
	if planner!=null:
		planner.input(event)
		return
	if from_valley and mode!="fight" and overlay=="" and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		_return_to_valley()
		return
	if event is InputEventJoypadButton:using_pad=true
	elif event is InputEventKey or event is InputEventMouseButton:using_pad=false
	if mode=="select":
		if from_valley and event is InputEventJoypadButton and event.pressed and event.button_index==JOY_BUTTON_B:
			_return_to_valley()
			return
		_select_input(event)
		return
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
	if reel_mode and (event is InputEventMouseMotion or event is InputEventMouseButton):return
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
				elif overlay=="" and mode=="fight":push_overlay("guide")
			JOY_BUTTON_LEFT_STICK:_switch_weapon()
			JOY_BUTTON_RIGHT_STICK:
				if overlay=="log":pop_overlay()
				elif overlay=="" and mode=="fight":push_overlay("log")
			JOY_BUTTON_START:
				if overlay!="":pop_overlay()
				elif mode=="fight":push_overlay("pause")
			JOY_BUTTON_X:
				if overlay!="":return
				if mode=="fight":_speed()
			JOY_BUTTON_Y:
				if overlay!="":return
				if mode=="fight":_auto()
				else:confirm()
		return
	if not (event is InputEventKey and event.pressed and not event.echo):return
	var k=event.keycode
	if k==KEY_F11 or (k==KEY_ENTER and event.alt_pressed):_toggle_fullscreen();return
	if k==KEY_M:sound.mute();muted=sound.silent;save();say("已静音" if muted else "声音已恢复");return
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
	if k in [KEY_H,KEY_F1] and mode=="fight":push_overlay("guide");return
	if k==KEY_TAB:
		if mode=="fight":_speed()
		return
	if mode=="fight":
		match k:
			KEY_L:push_overlay("log")
			KEY_P:push_overlay("pause")
			KEY_T:_auto()
			KEY_Q:_boost(-1)
			KEY_E:_boost(1)
			KEY_R:_switch_weapon()
			KEY_B:_quick_order(4)
		if k>=KEY_1 and k<=KEY_7:_quick_order(k-KEY_1)


func predict():
	if not _can_order():return {}
	var key=str([battle.actor,battle.round_no,active_skill,selected_id,boost,battle.stage,battle.kits,battle.units[battle.actor].style])
	if key!=forecast_key:
		forecast_key=key
		forecast_cache=battle.forecast(active_skill,selected_id,boost,true)
	return forecast_cache

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not test:
		_close_game()


# The viewfinder uses the live 3D cameras. It never writes an edited game state.
func _viewfinder(on):
	if photo==on or writing_photo:return
	if on:
		if not _can_order():
			say("请在手动选择指令时按 F2 取景。")
			return
		photo_help=3.1
	else:
		photo_help=0.
	photo=on
	photo_feedback=""
	photo_feedback_time=0.
	photo_paused=false
	_reset_lens()
	ui.reset_focus()
	last_hover=""
	Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN if photo else Input.MOUSE_MODE_VISIBLE)
	ui.queue_redraw()
func _reset_lens():
	stage.inspecting=photo
	stage.inspection_zoom=1.
	stage.inspection_pan=Vector2.ZERO
func _lens_zoom(step):
	stage.inspection_zoom=clampf(stage.inspection_zoom+.125*step,1.,2.75)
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
	match key:
		KEY_ESCAPE,KEY_BACKSPACE,KEY_X:_viewfinder(false)
		KEY_H,KEY_F1:photo_help=0. if photo_help>.0 else 4.2
		KEY_SPACE:photo_paused=not photo_paused
		KEY_HOME:
			stage.inspection_zoom=1.
			stage.inspection_pan=Vector2.ZERO
		KEY_F11:_toggle_fullscreen()
func _read_direction():
	if test or reel_mode:return Vector2.ZERO
	var dir=Vector2(int(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-int(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))-int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)))
	if dir.length_squared()<.01 and not Input.get_connected_joypads().is_empty():
		var id=Input.get_connected_joypads()[0]
		dir=Vector2(Input.get_joy_axis(id,JOY_AXIS_LEFT_X),Input.get_joy_axis(id,JOY_AXIS_LEFT_Y))
		if dir.length()<.19:dir=Vector2.ZERO
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_LEFT):dir.x=-1
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_RIGHT):dir.x=1
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_UP):dir.y=-1
		if Input.is_joy_button_pressed(id,JOY_BUTTON_DPAD_DOWN):dir.y=1
	return dir.limit_length()

func _update_viewfinder(dt):
	photo_help=maxf(0.,photo_help-dt)
	photo_feedback_time=maxf(0.,photo_feedback_time-dt)
	var delta=0. if photo_paused else dt
	global_time+=delta
	intro=0.
	toast_time=0.
	var direction=_read_direction()
	var fence=Vector2(758,410)*(1.-1./stage.inspection_zoom)
	stage.inspection_pan=(stage.inspection_pan+direction*540.*dt/stage.inspection_zoom).clamp(-fence,fence)
	stage.frame(delta,battle.units,battle.actor,[],{},0.,mode,reduce_motion)
	ui.queue_redraw()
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
