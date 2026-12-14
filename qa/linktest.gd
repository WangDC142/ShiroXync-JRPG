extends Node
## Run the actual chapter menus, using two private, throwaway save slots.
var host
var out=""
var count=0
var failures=0
func _ready():
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):out=arg.substr(6)
	call_deferred("run")
func check(ok,why):
	count+=1
	if ok:print("PASS ",why)
	else:printerr("CHECK FAILED ",why);failures+=1
func capture(file):
	if out=="" or DisplayServer.get_name()=="headless":return
	for i in 3:await get_tree().process_frame
	RenderingServer.force_draw(false)
	var img=get_viewport().get_texture().get_image()
	if file=="patrol":
		var count_white=0;var n=0
		for y in range(7,img.get_height(),17):
			for x in range(5,img.get_width(),17):
				if img.get_pixel(x,y).get_luminance()>.97:count_white+=1
				n+=1
		check(count_white*5<n,"exposed floor has a material")
	var e=img.save_png(out.path_join(file+".png"))
	check(e==OK,"frame "+file)
func wait_for(city):
	var started=Time.get_ticks_msec()
	while (host.changing or host.patrol!=city) and Time.get_ticks_msec()-started<13000:
		await get_tree().process_frame
	check(host.patrol==city and not host.changing,"changed chapter, patrol="+str(city))
	return not host.changing and host.patrol==city
func run():
	var a=host.chapter
	check(not host.patrol and a.room==0 and a.hero.distance_to(a.NEW_START[1])<.01,"new game is on the east street")
	check(a.ambient.assets.size()==18 and a.ambient.loops.size()==5,"snow-town sound streams")
	check(a.save_file!=a.SAVE,"isolated test save")
	if "--migration" in OS.get_cmdline_user_args():
		var migration=preload("res://qa/migration.gd").new()
		migration.winter(self,a)
		migration.snowtrail(self,a)
		migration.rime(self,a)
	if DisplayServer.get_name()!="headless" and out!="":
		await get_tree().create_timer(.74).timeout
		a.act_key(KEY_F2)
		a.act_key(KEY_P)
		var before=a.clock
		await a.take_photo(out)
		check(a.photo_freeze and is_equal_approx(a.clock,before),"photo mode freezes weather")
		check(a.interface.visible and not a.gallery and a.screenshot_flash>0.,"photo redraw restores interface")
		a.act_key(KEY_F2)
		check(not a.camera_mode and not a.photo_freeze,"leave photo mode")
		a.act_key(KEY_M)
		for i in 240:
			if not a.interface.map_ids.is_empty():break
			await get_tree().process_frame
		var point=a.interface.chart_space(a.prompt_by_id("to_trail")[1])
		var marker=a.interface.pick_map(point)
		check(not marker.is_empty() and marker[0]=="to_trail","clickable map pin")
		a.click_at(point,true)
		check(a.panel=="" and not a.click_path.is_empty() and a.auto_dash,"map click starts a running route")
		a.halt()
	a.act_key(KEY_3)
	a.story.heard=true;a.story.begun=true
	a.act_key(KEY_ESCAPE);a.act_key(KEY_UP);a.act_key(KEY_UP)
	check(a.menu_item==8,"select story from the game menu")
	await get_tree().create_timer(.82).timeout
	await capture("to_patrol")
	var w=a.save_file
	a.act_key(KEY_ENTER)
	if not await wait_for(true):get_tree().quit(1);return
	a=host.chapter
	check(a.mode=="title" and a.choice==0,"patrol title")
	check(not get_tree().auto_accept_quit and a.record_path!=a.SAVE,"city window and save ownership")
	if "--migration" in OS.get_cmdline_user_args():preload("res://qa/migration.gd").new().patrol(self,a)
	var c=a.record_path
	a._change_choice(1);a.confirm()
	check(a.mode=="chapters","select tactical simulation")
	a.confirm()
	check(a.mode=="fight" and a.drill,"enter a real battle")
	await get_tree().create_timer(.85).timeout
	await capture("combat")
	a.title();a.choice=0;a.confirm()
	check(a.mode=="field","start exploration")
	await get_tree().create_timer(.77).timeout
	await capture("patrol")
	if "--panels" in OS.get_cmdline_user_args():
		var e=a.field
		for page in ["squad","study","gear","bag","journal","map","system","help"]:
			e.open_panel(page)
			if page=="gear":e.move_row(-1)
			if page=="study":e.side(1)
			await capture(page)
			e.open_panel("")
		e.shop("supply");await capture("shop");e.cancel()
		e.talk("雷欧",["这条街有一段走不通。先去站台，听听大家的消息吧。"]);e.line_time=11.
		await capture("talk");e.advance(true)
		e.ask("在这里休息？","全员恢复体力与能量。巡逻的故障兽也会重新出现。","rest","休整","离开")
		await capture("ask");e.cancel()
		a.title();a.choice=2;a.confirm()
		await capture("archive")
		a.confirm();await capture("burst")
		a._switch_tab();a.choice=7;await capture("bestiary")
	a.title();a._change_choice(-1);a._change_choice(-1)
	check(a.choice==4,"select snow town from title")
	await get_tree().create_timer(.73).timeout
	await capture("to_town")
	a.confirm()
	if not await wait_for(false):get_tree().quit(1);return
	a=host.chapter
	check(not get_tree().auto_accept_quit and not a.closing,"snow town handles window close")
	check(a.lead==2 and a.story.heard and a.room==0 and a.hero.distance_to(a.NEW_START[1])<.01,"snow town resumed")
	check(c!=w and FileAccess.file_exists(c) and FileAccess.file_exists(w),"two independent saves")
	await get_tree().create_timer(.77).timeout
	await capture("returned")
	a.act_key(KEY_ESCAPE);a.menu_item=a.MENU.find("失响站台");a.act_key(KEY_ENTER)
	if not await wait_for(true):get_tree().quit(1);return
	a=host.chapter
	check(a.field.has_save,"patrol progress resumed")
	a.choice=4;a.confirm()
	if not await wait_for(false):get_tree().quit(1);return
	a=host.chapter
	check(host.switch_count==4 and a.ambient.loops.size()==5 and a.ambient.running,"four seamless transfers")
	a.ambient.stop_all()
	var time=Time.get_ticks_msec()
	while Time.get_ticks_msec()-time<186:await get_tree().process_frame
	for path in [w,c]:
		for ext in ["",".next",".bak"]:
			if FileAccess.file_exists(path+ext):DirAccess.remove_absolute(ProjectSettings.globalize_path(path+ext))
	print("LINK TEST DONE checks=",count," errors=",failures)
	get_tree().quit(0 if failures==0 else 1)
