extends SceneTree
var errors=0
func check(ok,what):
	if not ok:
		errors+=1
		if errors<6:print("FAIL ",what)
func _initialize():call_deferred("go")
func go():
	var j=root.get_node("Journey")
	if not j.no_disk:quit(2);return
	j.area="town";j.fresh=false;j.quiet=true;j.foot=Vector2(-2.19,4.61)
	var w=load("res://voyage.tscn").instantiate()
	root.add_child(w);current_scene=w;w.set_process(false)
	var hero=w.player
	check(hero.label=="露娜" and hero.species=="luna","identity")
	for face in 4:
		var axis=[Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT,Vector2.UP][face]
		var view=[0,1,3,2][face]
		for rate in [30,60,90,144]:
			hero.face=face
			hero.pose(Vector2.ZERO,0.,0.)
			check(hero.ink.get_shader_parameter("frame").is_equal_approx(Vector4(view*.25,0.,.25,.2)),"idle")
			var elapsed=0
			for fps in [6,9,6]:
				for tick in range(1,rate+1):
					hero.pose(axis,.02,1./rate,fps==9)
					var col=(elapsed+floori(tick*float(fps)/rate))%4
					check(hero.face==face and hero.ink.get_shader_parameter("direction")==1.,"face")
					check(hero.ink.get_shader_parameter("frame").is_equal_approx(Vector4(col*.25,(view+1)*.2,.25,.2)),[face,rate,fps,tick])
				elapsed+=fps
				check(is_equal_approx(hero.walk_time,float(elapsed)),"timing")
	hero.pose(Vector2.ZERO,0.,0.)
	for fast in [false,true]:
		w.move_actor(Vector2.RIGHT,fast,.05)
		check(is_equal_approx(hero.walk_time,.45 if fast else .30),"movement")
		hero.pose(Vector2.ZERO,0.,0.)
	if DisplayServer.get_name()!="headless":
		hero.face=0
		hero.pose(Vector2.ZERO,0.,0.)
		w.location_t=0.;w.tips=0.
		for i in 8:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OS.get_environment("OUT_DIR")+"/town.png")
	print("LUNA errors=",errors)
	w.music.stop_all()
	current_scene=null;w.queue_free()
	for i in 12:await process_frame
	quit(1 if errors else 0)
