extends SceneTree
var failures=0
var journey
var out
func _initialize():call_deferred("run")
func expect(ok,what):
	if not ok:
		printerr("FAIL ",what)
		failures+=1
func key(code):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	root.push_input(e,true)
	e.pressed=false
	root.push_input(e,true)
func mouse(button,pos,down=true):
	var e=InputEventMouseButton.new()
	e.position=pos
	e.global_position=pos
	e.button_index=button
	e.pressed=down
	root.push_input(e,true)
func shot(title):
	for n in 4:await RenderingServer.frame_post_draw
	expect(root.get_texture().get_image().save_png(out+"/"+title+".png")==OK,"snapshot")
func run():
	journey=root.get_node("Journey")
	out=OS.get_cmdline_user_args()[-1]
	if not journey.no_disk:quit(2);return
	change_scene_to_file("res://voyage.tscn")
	await scene_changed
	var a=current_scene
	a.zoom=.844
	journey.pitch_step=11
	a._camera(0.,true)
	var original=[journey.area,journey.foot,journey.story,journey.silver,journey.discoveries.duplicate(true),journey.waypoint]
	key(KEY_ESCAPE)
	a.press_menu(3)
	a.press_menu(5)
	expect(a.state=="warp","settings->warp")
	expect(not journey.surveys.has(journey.VISIT_ID) and not journey.ROADS.has(journey.VISIT_ID) and not a.hud.MAPKEY.has(journey.VISIT_ID),"detached")
	for i in 2:key(KEY_UP)
	expect(a.selection==journey.WARP_STOPS.find(journey.VISIT_ID),"warp index")
	await shot("主游戏快捷传送")
	print("WARP LIST ",journey.WARP_STOPS," choice ",a.selection)
	key(KEY_E)
	await scene_changed
	var t=current_scene
	expect(t.has_method("depart"),"entered town")
	print("ENTER ",t.name," pitch ",t.pitch," zoom ",t.walk_zoom)
	expect(is_equal_approx(t.walk_zoom,.844) and is_equal_approx(t.pitch,18.875),"incoming camera")
	expect(original==[journey.area,journey.foot,journey.story,journey.silver,journey.discoveries,journey.waypoint],"original state in town")
	var fov=t.lens.fov
	for i in 8:
		t.locate(i)
		expect(is_equal_approx(t.lens.fov,fov) and is_equal_approx(t.pitch,18.875),"landmark")
	for i in t.nav.lots.size():
		t.visit(i)
		t.interact()
		for j in 200:
			if t.gate_walk.is_empty():break
			t.step_gate(1./60.)
		t.snap()
		expect(t.nav.inside==i and is_equal_approx(t.lens.fov,fov) and is_equal_approx(t.pitch,18.875),"house "+str(i))
	t.start()
	key(KEY_TAB)
	key(KEY_TAB)
	expect(not t.overview and is_equal_approx(t.lens.fov,fov),"map zoom")
	key(KEY_P)
	await shot("镇内设置")
	mouse(MOUSE_BUTTON_LEFT,Vector2(430,380))
	mouse(MOUSE_BUTTON_LEFT,Vector2(430,380),false)
	expect(journey.pitch_step==10,"mouse pitch slider")
	mouse(MOUSE_BUTTON_LEFT,Vector2(344,359))
	mouse(MOUSE_BUTTON_LEFT,Vector2(344,359),false)
	expect(journey.pitch_step==9,"left arrow moves one step")
	mouse(MOUSE_BUTTON_LEFT,Vector2(516,359))
	mouse(MOUSE_BUTTON_LEFT,Vector2(516,359),false)
	expect(journey.pitch_step==10,"right arrow moves one step")
	mouse(MOUSE_BUTTON_WHEEL_UP,Vector2(430,359))
	expect(journey.pitch_step==11 and t.selection==1,"pitch wheel up")
	mouse(MOUSE_BUTTON_WHEEL_DOWN,Vector2(430,359))
	expect(journey.pitch_step==10 and t.selection==1,"pitch wheel down")
	mouse(MOUSE_BUTTON_LEFT,Vector2(344,381))
	var motion=InputEventMouseMotion.new()
	motion.position=Vector2(473,381)
	motion.global_position=motion.position
	motion.button_mask=MOUSE_BUTTON_MASK_LEFT
	root.push_input(motion,true)
	mouse(MOUSE_BUTTON_LEFT,motion.position,false)
	expect(journey.pitch_step==15 and not t.menu.dragging,"pitch drag and release")
	mouse(MOUSE_BUTTON_LEFT,Vector2(430,359))
	mouse(MOUSE_BUTTON_LEFT,Vector2(430,359),false)
	expect(journey.pitch_step==20 and is_equal_approx(t.lens.fov,fov),"reset pitch without zoom")
	print("PITCH arrows, wheel, drag, reset | failures=",failures)
	t.selection=1
	for i in 25:key(KEY_LEFT)
	expect(is_equal_approx(t.pitch,12.),"min pitch")
	for i in 25:key(KEY_RIGHT)
	expect(is_equal_approx(t.pitch,24.5),"max pitch")
	t.selection=2
	key(KEY_LEFT)
	expect(is_equal_approx(t.weather.focus_ratio,.64),"dof")
	t.selection=3
	key(KEY_RIGHT)
	expect(t.weather.reduced,"reflection off")
	key(KEY_LEFT)
	expect(not t.weather.reduced,"reflection on")
	key(KEY_ESCAPE)
	for i in 18:mouse(MOUSE_BUTTON_WHEEL_UP,Vector2(680,600))
	expect(is_equal_approx(t.walk_zoom,.77),"zoom minimum")
	for i in 18:mouse(MOUSE_BUTTON_WHEEL_DOWN,Vector2(680,600))
	expect(is_equal_approx(t.walk_zoom,1.29),"zoom maximum")
	key(KEY_0)
	for i in 3:mouse(MOUSE_BUTTON_WHEEL_UP,Vector2(680,600))
	expect(is_equal_approx(t.walk_zoom,.844),"zoom step")
	key(KEY_P)
	t.menu.choose(5)
	await scene_changed
	a=current_scene
	expect(original==[journey.area,journey.foot,journey.story,journey.silver,journey.discoveries,journey.waypoint],"return spot")
	expect(is_equal_approx(a.zoom,.844) and is_equal_approx(a.walk_pitch(),24.5) and is_equal_approx(a.weather.focus_ratio,.64),"return camera")
	print("RETURN ",journey.area," foot ",journey.foot," zoom ",a.zoom," pitch ",a.walk_pitch()," failures=",failures)
	key(KEY_ESCAPE)
	a.press_menu(3)
	a.press_menu(5)
	a.press_menu(journey.WARP_STOPS.find(journey.VISIT_ID))
	await scene_changed
	t=current_scene
	key(KEY_P)
	t.menu.choose(4)
	await shot("镇内快捷传送")
	t.menu.choose(journey.WARP_STOPS.find("fen"))
	await scene_changed
	a=current_scene
	expect(journey.area=="fen" and journey.story==original[2] and is_equal_approx(a.zoom,.844),"town to another region")
	expect(not journey.discoveries.has(journey.VISIT_ID),"no discovery")
	print("ONWARD ",journey.area," zoom ",a.zoom," failures=",failures)
	quit(failures)
