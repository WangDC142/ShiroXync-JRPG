extends "res://game/ledger.gd"
func _ready():
	setup_view()
	var args=OS.get_cmdline_user_args()
	recording="--reel" in args
	ui_mode="--hud" in args
	ambient=Sound.new();add_child(ambient)
	var initial=[1,START[1],3]
	if not proof:
		get_tree().auto_accept_quit=false
		fit_screen()
		Engine.max_fps=120
		if "--linktest" in args:save_file="user://winter_link_"+str(OS.get_process_id())+".cfg"
		initial=read_progress(save_file)
		if "--fresh-view" in args:initial=NEW_START
		ambient.mute(muted)
		ambient.start(initial[0])
	else:
		save_file="user://proof_"+str(OS.get_process_id())+".cfg"
		if recording or "--audio-check" in args:ambient.start(initial[0])
	load_district(initial[0],initial[1],initial[2])
	entrance=.675 if not proof else .0
	if proof:
		set_process(false);set_process_input(false)
		var path="fixture_walk" if "--fixtures" in args else "field"
		if "--relief" in args:path="sculpture"
		if "--trailqa" in args:path="field_play" if "--full-trip" in args else "trailqa"
		if "--beasts" in args and "--trailqa" in args:path="beasts"
		if "--practice-qa" in args and "--trailqa" in args:path="practice"
		if "--break-qa" in args and "--trailqa" in args:path="break_play"
		if "--wild-ui" in args:path="wild_ui"
		if "--dragon-qa" in args and "--trailqa" in args:path="dragon_play"
		if "--encore-qa" in args and "--trailqa" in args:path="encore_play"
		if "--armory-qa" in args and "--trailqa" in args:path="armory_play"
		if "--walktest" in args or "--verify" in args:path="walktest"
		if recording:path="snowreel" if "--trail-film" in args else "reel"
		if recording and "--motion-showcase" in args:path="motion_showcase"
		if recording and "--winter-details" in args:path="winter_details"
		if recording and "--dragon-film" in args:path="dragon_reel"
		if recording and "--armory-film" in args:path="armory_reel"
		if "--idle" in args:path="idle"
		if "--bench" in args:path="bench"
		if "--controls" in args:path="controls"
		var runner=load("res://qa/"+path+".gd").new()
		runner.app=self;add_child(runner)

func fit_screen():
	if DisplayServer.get_name()=="headless" or DisplayServer.window_get_mode()!=DisplayServer.WINDOW_MODE_WINDOWED:return
	var bounds=DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
	var size=DisplayServer.window_get_size()
	if bounds.size.x<420 or bounds.size.y<270:return
	var available=bounds.size-Vector2i(36,62)
	if size.x>available.x or size.y>available.y:
		var s=minf(float(available.x)/1600.,float(available.y)/900.)
		var frame=Vector2i(16,9)*maxi(1,floori(s*100.))
		DisplayServer.window_set_size(frame)
		DisplayServer.window_set_position(bounds.position+(bounds.size-frame)/2)
func load_district(which,where,face=3):
	super(which,where,face)
	if room not in story.places:story.places.append(room)
	if ambient:ambient.location(room)
	if room==3 and not book.has("arrival"):
		book.mark("arrival");guide_mode=0;objective_hint=4.679
	preview_candle=environment.get_node_or_null("CandleAnswer")
	preview_bell=environment.get_node_or_null("BelfryAnswer")
	if preview_candle:preview_candle.visible=story.candle
	if preview_bell:preview_bell.visible=story.heard
	hide_prompt=0.;focus_event=""
	panel="";dialog.clear();page=0;elapsed=0.
	capture_marker()
	saved_at=hero

func _notification(what):
	if in_fight:return
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
		key_down.clear();pointer_hold=false;mouse_drag=false
		if not proof and not closing and is_node_ready() and scene:save_progress()
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not proof and is_node_ready():close_town()

func close_town():
	if closing:return
	closing=true
	set_process_input(false);set_process(false)
	save_progress()
	ambient.stop_all()
	# The audio mixer owns the last buffer on its own thread. Let it finish.
	await get_tree().create_timer(.154,true,false,true).timeout
	get_tree().quit()

func _input(ev):
	if in_fight:return
	if ev is InputEventMouseMotion:
		cursor=ev.position;pad=false
		chart_action=-1
		if camera_mode and mouse_drag:move_camera(-ev.relative*camera_width()/1600.*Vector2(1.,1.63))
		update_hover(cursor)
		return
	if ev is InputEventKey:
		if ev.echo:return
		var code=ev.keycode if ev.keycode!=KEY_NONE else ev.physical_keycode
		key_down[code]=ev.pressed
		if not ev.pressed:return
		pad=false
		chart_action=-1
		if ev.alt_pressed and code==KEY_F4:return
		act_key(code)
	elif ev is InputEventJoypadButton and ev.pressed:
		pad=true;gamepad_index=ev.device
		if camera_mode:
			var camera_keys={JOY_BUTTON_A:KEY_F12,JOY_BUTTON_X:KEY_P,JOY_BUTTON_Y:KEY_N,JOY_BUTTON_LEFT_STICK:KEY_HOME,JOY_BUTTON_BACK:KEY_V}
			if camera_keys.has(ev.button_index):
				act_key(camera_keys[ev.button_index]);return
		# Preserve the previous L3 run shortcut while moving. At rest it opens
		# the sparring list. The camera keeps its original reset shortcut.
		if ev.button_index==JOY_BUTTON_LEFT_STICK and panel=="" and axes().length()>.03:return
		if panel in ["menu","help"] and ev.button_index==JOY_BUTTON_Y:
			act_key(KEY_F1);return
		if panel=="map" and ev.button_index==JOY_BUTTON_Y:
			chart_action=0 if chart_action<0 else -1
			ambient.cue("tick",.77);return
		var buttons={JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_M,JOY_BUTTON_X:KEY_TAB,JOY_BUTTON_Y:KEY_G,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_RIGHT_SHOULDER:KEY_EQUAL,JOY_BUTTON_LEFT_SHOULDER:KEY_MINUS,JOY_BUTTON_RIGHT_STICK:KEY_F2,JOY_BUTTON_LEFT_STICK:KEY_F6}
		if buttons.has(ev.button_index):act_key(buttons[ev.button_index])
	elif ev is InputEventJoypadMotion and absf(ev.axis_value)>.24:
		pad=true;gamepad_index=ev.device
	elif ev is InputEventMouseButton:
		pad=false;cursor=ev.position
		chart_action=-1
		if not ev.pressed:
			if ev.button_index==MOUSE_BUTTON_LEFT:pointer_hold=false;mouse_drag=false
			return
		if ev.button_index==MOUSE_BUTTON_RIGHT:
			if panel!="" or not dialog.is_empty() or camera_mode:act_key(KEY_ESCAPE)
			else:chase_id="";halt()
		elif ev.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			if panel!="":act_key(KEY_UP if ev.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_DOWN)
			else:change_zoom(-.0625 if ev.button_index==MOUSE_BUTTON_WHEEL_UP else .0625)
		elif ev.button_index==MOUSE_BUTTON_LEFT:
			if camera_mode:mouse_drag=true
			else:click_at(ev.position,ev.double_click)

func down(key):return key_down.get(key,false)
func axes():
	var x=int(down(KEY_RIGHT) or down(KEY_D))-int(down(KEY_LEFT) or down(KEY_A))
	var y=int(down(KEY_DOWN) or down(KEY_S))-int(down(KEY_UP) or down(KEY_W))
	var v=Vector2(x,y)
	if gamepad_index<0 and not Input.get_connected_joypads().is_empty():gamepad_index=Input.get_connected_joypads()[0]
	if gamepad_index>=0 and v==Vector2.ZERO:
		v=Vector2(Input.get_joy_axis(gamepad_index,JOY_AXIS_LEFT_X),Input.get_joy_axis(gamepad_index,JOY_AXIS_LEFT_Y))
		if v.length()<.205:v=Vector2.ZERO
		else:v=v.normalized()*remap(clampf(v.length(),.205,1.),.205,1.,.0,1.)
		if panel=="":
			for pair in [[JOY_BUTTON_DPAD_LEFT,Vector2.LEFT],[JOY_BUTTON_DPAD_RIGHT,Vector2.RIGHT],[JOY_BUTTON_DPAD_DOWN,Vector2.DOWN],[JOY_BUTTON_DPAD_UP,Vector2.UP]]:
				if Input.is_joy_button_pressed(gamepad_index,pair[0]):v+=pair[1]
	return v.limit_length()

func dashing():
	if down(KEY_SHIFT):return true
	return gamepad_index>=0 and (Input.get_joy_axis(gamepad_index,JOY_AXIS_TRIGGER_RIGHT)>.4 or Input.is_joy_button_pressed(gamepad_index,JOY_BUTTON_LEFT_STICK))

func turn_member(index):
	rotate_leader(index)
	pending_save=true;notify(PARTY[lead]+"  领队",1.33)
func change_zoom(dx):
	if panel!="" or not dialog.is_empty():return
	zoom=clampf(zoom+dx,.34 if camera_mode else .675,1.44 if camera_mode else 1.32)
	if not camera_mode:pending_save=true

func act_key(code):
	if code==KEY_F11:
		if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		else:DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if fade_state!=0:return
	if code==KEY_F12:
		if not proof:take_photo()
		return
	var confirm=code in [KEY_E,KEY_F,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_Z]
	var back=code in [KEY_ESCAPE,KEY_X,KEY_BACKSPACE]
	if not dialog.is_empty():
		if confirm:next_page()
		elif back:close_text()
		return
	if panel!="":
		panel_key(code,confirm,back)
		return
	if code in [KEY_PLUS,KEY_EQUAL,KEY_KP_ADD]:change_zoom(-.0625);return
	if code in [KEY_MINUS,KEY_KP_SUBTRACT]:change_zoom(.0625);return
	if code==KEY_0 or code==KEY_HOME:zoom=1.;pan=Vector3.ZERO;yaw=0.;bias_angle=.0;return
	if code==KEY_F2 or (camera_mode and back):toggle_camera();return
	if code==KEY_H:
		hud_off=not hud_off
		if camera_mode:photo_hint=0.
		return
	if code==KEY_V:toggle_lens(1);return
	if camera_mode:
		if code==KEY_N:snow=not snow
		if code==KEY_P:photo_freeze=not photo_freeze
		return
	match code:
		KEY_ESCAPE,KEY_X,KEY_BACKSPACE:panel_to("menu")
		KEY_F1:panel_to("help")
		KEY_F6:panel_to("practice")
		KEY_M:panel_to("map")
		KEY_J:panel_to("journey")
		KEY_C,KEY_K,KEY_U,KEY_I:open_ledger(PAGE_KEYS.find(code))
		KEY_G:
			guided=not guided;pending_save=true
			if guided:objective_hint=3.45
		KEY_TAB,KEY_Q:turn_member(lead+1)
		KEY_1,KEY_2,KEY_3,KEY_4:turn_member(code-KEY_1)
		KEY_N:
			snow=not snow;pending_save=true
			notify("微尘与飘雪  ·  "+("开" if snow else "关"),1.6)
		KEY_B:
			muted=not muted;ambient.mute(muted);pending_save=true
			notify("声音  ·  "+("关" if muted else "开"),1.6)
		_:
			if confirm:
				update_near()
				if not closest.is_empty():use_event(closest)
				else:objective_hint=3.79

func toggle_lens(dir):
	var sizes=[.0,.59,1.,1.31]
	var i=sizes.find(lens_scale)
	if i<0:
		i=2
		for k in 4:
			if absf(sizes[k]-lens_scale)<.05:i=k
	lens_scale=sizes[posmod(i+dir,4)]
	pending_save=true
	if panel=="" and not camera_mode:notify("景深  ·  "+depth_label(),1.29)
func depth_label():
	if lens_scale<.1:return "关闭"
	if lens_scale<.8:return "轻柔"
	if lens_scale>1.1:return "浓郁"
	return "标准"

func menu_action(dir):
	match menu_item:
		0:close_panel()
		1:panel_to("map","menu")
		2,3,4,5:open_ledger(menu_item-2)
		6:panel_to("journey","menu")
		7:panel_to("settings","menu")
		8:
			if proof:return
			save_progress()
			if get_parent().has_method("cross_over"):get_parent().cross_over(true)
			else:get_tree().change_scene_to_file("res://main.tscn")
		9:panel_to("quit","menu")

func apply_setting(d=1):
	match setting_row:
		0:turn_member(lead+d)
		1:toggle_lens(d)
		2:snow=not snow
		3:muted=not muted;ambient.mute(muted)
		4:guided=not guided
		5:act_key(KEY_F11)
		6:panel_to("help","settings");return
		7:back_panel();return
	ambient.cue("tick");pending_save=true

func panel_key(code,confirm,back):
	if code==KEY_F6:
		if panel=="practice":back_panel()
		elif panel in ["menu","help","camp"]:panel_to("practice","menu" if panel=="menu" else "")
		return
	if panel=="map" and chart_action>=0 and pad:
		if back:chart_action=-1;ambient.cue("tick",.69);return
		if confirm:jump_to(chart_action);return
		if code in [KEY_UP,KEY_DOWN,KEY_LEFT,KEY_RIGHT]:
			chart_action=posmod(chart_action+(-1 if code in [KEY_UP,KEY_LEFT] else 1),travel_rows().size())
			ambient.cue("tick",.66);return
	if back:
		back_panel();return
	var d=-1 if code in [KEY_LEFT,KEY_A,KEY_UP,KEY_W] else 1
	var vert=code in [KEY_UP,KEY_W,KEY_S,KEY_DOWN]
	var horiz=code in [KEY_LEFT,KEY_A,KEY_D,KEY_RIGHT]
	if code==KEY_F1:
		if panel=="help":back_panel()
		else:panel_to("help",panel if panel in ["settings","menu"] else "")
		return
	if code==KEY_M:
		if panel=="map":close_panel()
		else:panel_to("map")
		return
	if code==KEY_J:
		if panel=="journey":back_panel()
		else:panel_to("journey")
		return
	if code in PAGE_KEYS and panel=="menu":open_ledger(PAGE_KEYS.find(code));return
	match panel:
		"menu":
			if vert:menu_item=posmod(menu_item+d,MENU.size());ambient.cue("tick",.75)
			elif horiz:turn_member(lead+d)
			elif confirm:menu_action(1)
		"help":
			if confirm:back_panel()
		"settings":
			if vert:setting_row=posmod(setting_row+d,SETTINGS.size());ambient.cue("tick",.74)
			elif horiz or confirm:apply_setting(d)
		"practice":
			if code==KEY_TAB:trial_arts=not trial_arts;ambient.cue("tick")
			elif horiz or vert:select_drill(d)
			elif confirm:begin_drill()
		"camp":
			if horiz or vert:camp_action=posmod(camp_action+d,TENTS.size());ambient.cue("tick")
			elif confirm:confirm_camp()
		"quit":
			if horiz or vert:quit_action=1-quit_action;ambient.cue("tick")
			elif confirm:
				if quit_action==0:back_panel()
				elif not proof:close_town()
		"ledger":ledger_input(code,confirm)
		"journey":
			if vert or horiz:journal_index=1-journal_index;ambient.cue("tick")
			elif confirm:track_task(journal_index)
		"map":
			if code in [KEY_1,KEY_2,KEY_3]:jump_to(code-KEY_1)
			elif vert or horiz or code==KEY_TAB:
				if chart_targets.is_empty():return
				chart_row=posmod(chart_row+d,chart_targets.size());map_highlight=true
				ambient.cue("tick",.639)
			elif confirm:
				if not chart_targets.is_empty():choose_map_point(chart_targets[chart_row],true)
				else:close_panel()

func ui_command(op,i):
	match op:
		"menu":menu_item=i;menu_action(1)
		"open_menu":panel_to("menu")
		"setting":setting_row=i;apply_setting(1)
		"minus":setting_row=i;apply_setting(-1)
		"open_map":panel_to("map")
		"open_journal":panel_to("journey")
		"open_help":panel_to("help",panel)
		"open_page":open_ledger(i)
		"tab":ledger_page(i)
		"row":
			if ledger_row!=i:select_ledger(i)
		"switch_hero":ledger_focus(i)
		"leader":turn_member(i)
		"teleport":jump_to(i)
		"task":journal_index=i
		"track":track_task(journal_index)
		"drills":panel_to("practice","menu" if panel=="menu" else "")
		"trial_arts":trial_arts=not trial_arts;ambient.cue("tick")
		"practice":practice_row=i;begin_drill()
		"camp":camp_action=i;confirm_camp()
		"quit":
			quit_action=i
			if i==0:back_panel()
			elif not proof:close_town()
		"event":use_event(closest)
		"back":back_panel()
		"accept":act_key(KEY_ENTER)
		"route":choose_map_point(chart_targets[chart_row],true)
		"cycle":ledger_focus(ledger_member+i)

func click_at(pos,dash=false):
	if fade_state!=0 or in_fight:return
	if not dialog.is_empty():next_page();return
	if (not hud_off or panel!="") and interface.draw_mode==panel:
		var hit=interface.item_at(pos)
		if not hit.is_empty():
			ui_command(hit[0],hit[1])
			if hit[0]=="row" and dash and panel=="ledger":ledger_accept()
			return
	if panel=="map":
		choose_map_point(interface.pick_map(pos),dash);return
	if panel=="help":back_panel();return
	if panel!="":return
	chase_id=""
	var beast=beast_under_mouse(pos)
	if beast:
		approach(beast,dash);return
	var picked=actor_pick(pos)
	if not picked.is_empty():
		if hero.distance_to(picked[1])<=picked[4]:use_event(picked)
		else:go_to(picked[1],picked[0],dash)
		return
	var where=nav.select_surface(camera,pos)
	if where!=Vector3.INF:
		go_to(where,"",dash);pointer_hold=true;press_time=.0
	else:
		halt()
func use_event(row):
	if row.is_empty() or not eligible(row):return
	chase_id="";halt();startup=0.;hide_prompt=.0
	handled+=1
	direction=face_at(flat(row[1])-flat(hero),direction);travellers[0].dir=direction
	if row[3]=="gate":begin_passage(row[0]);return
	if room==3 and trail_use(row):return
	if row[3]=="enter":
		var h=shelters[int(row[0].substr(5))]
		var door=h[1]
		var p=at_xy(Vector2(door.x,door.z-.856))
		go_to(p)
		return
	focus_event=row[0];page=0;reading=.0
	var old=story.goal()
	var was_returned=story.returned
	dialog=story.talk(row,room)
	if row[0]=="westclock":
		ambient.cue("bell",.92);sparkle=2.6
		if preview_bell:preview_bell.visible=true
	elif row[0]=="votive":
		ambient.cue("votive");sparkle=1.96
		if preview_candle:preview_candle.visible=true
	elif not was_returned and story.returned:
		ambient.cue("answer");celebration=1.;flame_echo=9.6;sparkle=4.1
	elif row[0]=="blue_flame":ambient.cue("votive",.7)
	else:ambient.cue("talk",.77)
	if story.goal()!=old:
		guide_mode=1 if not story.returned else 0
		pending_overview=true;capture_marker()
	ambient.conversation(true)
	save_progress()
func next_page():
	if dialog.is_empty():return
	var end=dialog[page][1].length()
	if reading*45.+3.<end:
		reading=10.;return
	if page<dialog.size()-1:
		page+=1;reading=0.;ambient.cue("tick",.78)
	else:close_text()
func close_text():
	dialog.clear();focus_event="";page=0;reading=0.;hide_prompt=.53
	ambient.conversation(false)
	if open_shop_after:
		open_shop_after=false;open_ledger(4);return
	if pending_overview:
		objective_hint=5.64;pending_overview=false
		ambient.cue("page",.81)
func transit(dt):
	if fade_state==1:
		fade=move_toward(fade,1.,dt/.256)
		if fade>=1.:
			var dest=OPENINGS.get(jump_id,NEW_START)
			load_district(dest[0],dest[1],dest[2])
			fade_state=2;fade=1.;grace=.77;save_progress()
	elif fade_state==2:
		fade=move_toward(fade,0.,dt/.394)
		if fade<=0.:fade_state=0

var photo_freeze=false
func toggle_camera():
	halt();camera_mode=not camera_mode;pan=Vector3.ZERO;photo_freeze=false;yaw=.0;bias_angle=.0
	if camera_mode:
		cached_zoom=zoom;photo_hint=4.3
	else:zoom=cached_zoom;photo_hint=.0
func move_camera(v):
	pan.x=clampf(pan.x+v.x,-4.79,4.79)
	pan.z=clampf(pan.z+v.y,-5.26,5.26)
func take_photo(path="user://photos"):
	if gallery:return
	gallery=true;interface.hide()
	await RenderingServer.frame_post_draw
	var img=get_viewport().get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(path)
	var target=path.path_join(Time.get_datetime_string_from_system().replace(":","-")+"-"+str(Time.get_ticks_msec()%1000)+".png")
	var err=img.save_png(target)
	interface.show();gallery=false
	if err==OK:screenshot_flash=.155;notify("已拍摄  ·  Rime64 / photos",2.1)
	else:notify("照片未保存，请检查文件夹权限。")

func _process(dt):
	simulate(minf(dt,.084),axes(),dashing())
func simulate(dt,v=Vector2.ZERO,rush=false):
	if in_fight:return
	page_in+=dt;save_anim=maxf(0.,save_anim-dt)
	join_graphs()
	panel_age+=dt;ledger_time=maxf(.0,ledger_time-dt)
	if ledger_time<=.0 and sale_confirm!="":sale_confirm="";ledger_hint=""
	manual_time+=dt;grace=maxf(.0,grace-dt);hide_prompt=maxf(.0,hide_prompt-dt)
	forward_time(dt)
	if fade_state!=0:transit(dt)
	elif panel!="":pass
	elif not dialog.is_empty():reading+=dt
	elif camera_mode:
		move_camera(v*dt*(6.2 if rush else 3.3))
		var orbit_input=Vector2(int(down(KEY_E))-int(down(KEY_Q)),int(down(KEY_R))-int(down(KEY_T)))
		if pad and gamepad_index>=0:
			var stick=Vector2(Input.get_joy_axis(gamepad_index,JOY_AXIS_RIGHT_X),-Input.get_joy_axis(gamepad_index,JOY_AXIS_RIGHT_Y))
			if stick.length()>.205:orbit_input+=stick.normalized()*clampf((stick.length()-.205)/.795,.0,1.)
		yaw=clampf(yaw+orbit_input.x*dt*.4,-.278,.278)
		bias_angle=clampf(bias_angle+orbit_input.y*dt*.2618,-.096,.223)
		photo_hint=maxf(0.,photo_hint-dt)
	else:
		elapsed+=dt
		if pointer_hold:
			press_time+=dt
			if press_time>.306:
				var target=nav.select_surface(camera,cursor)
				if target!=Vector3.INF and hero.distance_to(target)>.31 and (target.distance_to(last_route)>.46 or click_path.is_empty()):
					last_route=target;go_to(target,"",rush);pointer_hold=true
		var selected=stride_tick(dt,v,rush)
		if not selected.is_empty():use_event(selected)
		elif room==3:
			tick_patrols(dt,v)
			if not in_fight and guided:capture_marker()
		last_save+=dt
		if last_save>6. and (hero.distance_to(saved_at)>.12 or pending_save):save_progress()
	redraw(dt)
	ambient.update(dt,room,roof,hero,flames,story.returned)
func forward_time(dt):
	if not photo_freeze and panel=="":
		clock+=dt
		if flame_echo>0.:
			flame_echo=maxf(.0,flame_echo-dt);celebration=smoothstep(.0,5.7,flame_echo)
		melt_snow()
		toast_time=maxf(.0,toast_time-dt)
		sparkle=maxf(.0,sparkle-dt)
		arrival=maxf(.0,arrival-dt);startup=maxf(.0,startup-dt)
		objective_hint=maxf(.0,objective_hint-dt)
	entrance=maxf(.0,entrance-dt)
	screenshot_flash=maxf(.0,screenshot_flash-dt)
