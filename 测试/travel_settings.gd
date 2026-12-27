extends SceneTree
var w
var j
var out
var errors=0
func _initialize():call_deferred("run")
func check(b,msg):
	if not b:print("FAULT ",msg);errors+=1
func key(k):
	var e=InputEventKey.new();e.pressed=true;e.keycode=k;w.input_lock=0.;w._input(e)
func place(pos):
	j.foot=w.terrain.closest_safe(pos);w.player.position=w.terrain.location(j.foot);w._camera(.0,true)
func shot(label,ui=false):
	if DisplayServer.get_name()=="headless":return
	w.hud.visible=ui;w.hud.queue_redraw();w.fade=0.;w._camera(.0,true)
	for i in 6:await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(out+"/"+label+".png")==OK,label)
func setup():
	w=current_scene;w.set_process(false);w.set_process_input(false);w.fade=0.;w.input_lock=0.
func run():
	j=root.get_node("Journey")
	if not j.no_disk:quit(43);return
	out=OS.get_environment("OUT_DIR")+"/settings"+OS.get_environment("TAG")
	DirAccess.make_dir_recursive_absolute(out)
	j.fresh=false;j.story=2;j.silver=127;j.quiet=true;j.opened={"lake_salt":true}
	w=load("res://voyage.tscn").instantiate();root.add_child(w);current_scene=w;setup()
	place(Vector2(-2.,2.62));await shot("default")
	key(KEY_ESCAPE)
	for i in w.MENU.find("设置"):key(KEY_DOWN)
	key(KEY_E)
	for i in 4:key(KEY_DOWN)
	check(w.state=="settings" and w.selection==4,"settings")
	for i in 21:key(KEY_LEFT)
	check(w.walk_pitch()==12.,"floor")
	key(KEY_RIGHT);check(j.pitch_step==1,"increase");key(KEY_E)
	check(is_equal_approx(w.walk_pitch(),w.plan.camera[1]),"reset")
	for i in 12:key(KEY_LEFT)
	await shot("options",true)
	if DisplayServer.get_name()!="headless":
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_LEFT;click.position=Vector2(344.,w.hud.setting_row(4).get_center().y+18.);click.pressed=true
		w._input(click);check(j.pitch_step==0,"slider left")
		var motion=InputEventMouseMotion.new();motion.position=Vector2(516.,click.position.y);w._input(motion)
		check(j.pitch_step==20,"slider right")
		motion.position=Vector2(412.8,click.position.y);w._input(motion)
		click.pressed=false;w._input(click);check(not w.pitch_drag and j.pitch_step==8,"slider release")
	for i in 8:key(KEY_LEFT)
	j.default_path=out+"/prefs.cfg";j.no_disk=false;check(j.save_now(),"save");j.pitch_step=17;j.read_save();j.no_disk=true
	check(j.pitch_step==0,"saved pitch")
	key(KEY_ESCAPE);key(KEY_ESCAPE)
	await shot("low")
	place(Vector2(-2.5,-7.3));await shot("clock")
	place(Vector2(-7.,-6.));await shot("behind")
	place(Vector2(-2.,2.62))
	for zone in j.ROADS:
		key(KEY_ESCAPE);w.press_menu(w.MENU.find("设置"));w.press_menu(5)
		check(w.state=="warp","open warp")
		if zone=="town":
			# The independent visit is also a visible stop in the two-column menu.
			var first_right=ceili(j.WARP_STOPS.size()*.5)
			key(KEY_RIGHT);check(w.selection==first_right,"other column");key(KEY_LEFT)
			check(w.selection==0,"return to origin column")
			key(KEY_ESCAPE);check(w.state=="settings" and w.selection==5,"back")
			key(KEY_E);await shot("warp",true)
		while w.selection!=j.WARP_STOPS.find(zone):key(KEY_DOWN)
		if zone=="port":j.sailing=true;j.last_pier="port_crane"
		key(KEY_E)
		check(w.transitioning,"transition")
		for i in 11:
			if w._returning:break
			w._process(.066)
		for i in 6:await process_frame
		setup()
		check(j.area==zone and w.plan.key==zone and not j.sailing and j.last_pier=="","destination "+zone)
		check(w.terrain.free_at(j.foot,w.terrain.sample(j.foot)),"landing "+zone)
		check(j.story==2 and j.silver==127 and j.opened.has("lake_salt"),"progress")
		var low_angle=12.
		check(absf(rad_to_deg(w.cam.rotation.x)+low_angle)<.01,"angle "+zone)
		await shot(zone)
		print(zone," ",j.foot," pitch ",rad_to_deg(w.cam.rotation.x))
		if zone=="chimes":
			place(Vector2(.26,-14.94));await shot("tower")
			place(Vector2(.26,-30.));await shot("back")
		if zone=="town":
			place(Vector2(-2.4,-11.));await shot("edge")
	w.music.stop_all();await create_timer(.32).timeout
	print("SETTINGS ",j.ROADS.size()," destinations faults=",errors)
	quit(0 if errors==0 else 8)
