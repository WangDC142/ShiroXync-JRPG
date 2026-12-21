extends SceneTree
var w
var j
var life
var errs=0
var out
var draw=false
func _initialize():call_deferred("go")
func verify(ok,why):
	if not ok:
		errs+=1
		print("FAIL ",why)
func photo(key):
	if not draw:return
	w.hud.queue_redraw()
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/"+key+".png")
func place(p):
	j.foot=w.terrain.closest_safe(p)
	w.player.position=w.terrain.location(j.foot)
	w.aim=w.player.position
	w.near={}
	w.near=w._nearest()
	w._camera(.016,true)
	w.input_lock=0.
func press(code):
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	w._input(e)
func run_frames(n):
	for i in n:w._process(1./60.)
func probe():
	var t=life.floorplan
	var step=.16
	var start=Vector2i((life.local_foot/step).round())
	var queue=[start]
	var seen={start:true}
	var found={}
	var at=0
	while at<queue.size():
		var v=queue[at];at+=1
		var p=Vector2(v)*step
		life.local_foot=p
		if life.at_exit(p) and absf(p.x)<.1:found["exit"]=p
		var item=life.nearest_in()
		if not item.is_empty() and not found.has(item.id):found[item.id]=p
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q=v+d
			if not seen.has(q) and t.safe(Vector2(q)*step,0.) and t.safe(p+Vector2(d)*step*.5,0.):
				seen[q]=true
				queue.append(q)
	for spot in life.spots:verify(found.has(spot.id),[life.room_id,spot.id,"unreachable"])
	print(life.room_id," reachable=",queue.size()," spots=",found.keys())
	return found
func walk_out(fast):
	life.local_foot=Vector2(0,life.interior.room_d-1.1)
	life.move_in(Vector2.ZERO,false,0.)
	w.input_lock=0.
	press(KEY_E)
	verify(w.state=="walk","no exit interaction")
	for i in 60:
		life.move_in(Vector2.DOWN,fast,1./60.)
		if w.state=="door":break
	verify(life.phase=="leaving","automatic exit")
	run_frames(90)

func go():
	j=root.get_node("Journey")
	if not j.no_disk:quit(2);return
	out=OS.get_environment("OUT_DIR")
	draw=DisplayServer.get_name()!="headless"
	j.area="town";j.dusk=false;j.fresh=false;j.quiet=true;j.lite=false
	j.foot=Vector2(-2.19,4.61);j.silver=180
	w=load("res://voyage.tscn").instantiate()
	root.add_child(w);current_scene=w;w.set_process(false)
	life=w.town
	w.location_t=0.;w.tips=0.
	for i in 6:await process_frame
	# The old terrace house has no school trigger. The school is in the lower west lane.
	place(Vector2(-7.94,-8.60))
	verify(w.near.get("id","")!="school","former school is residential")
	var entrance=life.doors.school.entry
	verify(life.doors.school.pivot.global_basis.z.is_equal_approx(life.doors.herbal.pivot.global_basis.z),"school and herbal shop face the same way")
	verify(is_equal_approx(entrance.z,life.doors.herbal.entry.z),"aligned front steps")
	verify(entrance.x<life.doors.herbal.entry.x and absf(entrance.y)<.1,"school beside herbalist")
	var marks=w.plan.marks.filter(func(m):return m[0]=="school")
	verify(marks.size()==1 and Vector2(marks[0][2],marks[0][3]).distance_to(Vector2(entrance.x,entrance.z))<.1,"school chart marker")
	for id in life.SITES:
		var d=life.doors[id]
		var p=d.pivot.to_global(Vector3(0.,0.,1.097))
		place(Vector2(p.x,p.z))
		print("CHECK ",id," position ",j.foot," near ",w.near.get("id","none"))
		verify(w.near.get("id","")==id,id+" entry")
		await photo(id+"_street")
		if w.near.get("id","")!=id:continue
		var origin=w.player.position
		var facing=w.player.face
		press(KEY_E)
		for frame in 26:
			run_frames(1)
			verify(w.player.position==origin and w.player.face==facing and not w.player.motion,id+" stationary")
		verify(d.leaf!=null and 0. < float(d.leaf.get_shader_parameter("leaf_angle")) and float(d.leaf.get_shader_parameter("leaf_angle"))<PI/4.,id+" swing")
		if id=="home":await photo("home_open")
		run_frames(7)
		verify(w.fade==0. and is_equal_approx(d.leaf.get_shader_parameter("leaf_angle"),PI/4.),id+" open before fade")
		for frame in 21:
			run_frames(1)
			verify(w.player.position==origin and w.player.face==facing and not w.player.motion,id+" stationary fade")
		verify(w.fade==1. and life.room_id==id,id+" black at switch")
		run_frames(33)
		verify(w.fade==0.,id+" fade in")
		verify(life.room_id==id and w.state=="walk",id+" enter")
		if life.room_id!=id:continue
		await photo(id+"_room")
		var spots=probe()
		if id=="home" and out.is_absolute_path():
			life.local_foot=spots.letter
			life.move_in(Vector2.ZERO,false,0.)
			var saved=life.local_foot
			var original=j.default_path
			j.default_path=out.path_join("indoor_"+str(OS.get_process_id())+".cfg")
			j.no_disk=false
			var ok=j.save_now()
			j.no_disk=true
			verify(ok,"write indoor save")
			w.music.stop_all()
			current_scene=null
			w.queue_free()
			for i in 6:await process_frame
			j.town_room="";j.room_foot=Vector2.ZERO
			j.read_save()
			j.default_path=original
			w=load("res://voyage.tscn").instantiate()
			root.add_child(w);current_scene=w;w.set_process(false)
			life=w.town
			d=life.doors[id]
			run_frames(20)
			verify(life.room_id==id and life.local_foot.distance_to(saved)<.001 and life.interior.lens.current,"resume indoors")
			print("RESUME ",life.room_id," at ",life.local_foot)
			if life.room_id!=id:quit(6);return
		if spots.has("service"):
			life.local_foot=spots.service;life.move_in(Vector2.ZERO,false,0.)
			w.input_lock=0.;press(KEY_E)
			verify(w.state=="talk",id+" interaction")
			var before=j.silver
			run_frames(170)
			press(KEY_E)
			verify(w.state=="walk",id+" purchase")
			verify(j.silver==before-life.SHOP[id][4],id+" price")
			run_frames(22)
			if id=="inn":
				verify(j.rested and j.dusk,"rest")
				await photo("inn_night")
				w.toggle_time(false);run_frames(4)
		if spots.has("view"):
			life.local_foot=spots.view;life.move_in(Vector2.ZERO,false,0.)
			w.input_lock=0.;press(KEY_E)
			run_frames(128)
			await photo("school_view")
			run_frames(20);press(KEY_ESCAPE)
		if not spots.has("exit"):quit(5);return
		var pitch=j.pitch_step
		var zoom=w.zoom
		var old_foot=life.local_foot
		var tests=0
		for value in [0,10,20]:
			j.pitch_step=value
			var previous_fov=0.
			for scale in [.77,1.,1.29]:
				w.zoom=scale
				w._camera(0.,true)
				var room=life.interior
				room.tick(0.,w)
				var fixed=room.lens.global_transform
				var projection=room.lens.get_camera_projection()
				verify(is_equal_approx(fixed.basis.z.y,w.cam.global_basis.z.y),id+" outdoor pitch")
				verify(fixed.basis.x.is_equal_approx(Vector3.RIGHT),id+" level back wall")
				verify(is_zero_approx(room.lens.position.x),id+" centered camera")
				verify(room.lens.fov>previous_fov,id+" manual zoom")
				previous_fov=room.lens.fov
				for x in range(-6,7):
					for z in range(-4,5):
						var point=Vector2(x,z)
						if not life.floorplan.safe(point,0.):continue
						life.local_foot=point
						life.move_in(Vector2.ZERO,false,0.)
						room.tick(1./60.,w)
						verify(room.lens.global_transform==fixed,id+" fixed room camera")
						verify(room.lens.get_camera_projection()==projection,id+" fixed framing")
						tests+=1
		print(id," matched camera samples ",tests)
		w.zoom=zoom;j.pitch_step=pitch
		life.local_foot=old_foot;life.move_in(Vector2.ZERO,false,0.)
		run_frames(1)
		walk_out(false)
		verify(life.room_id=="" and w.state=="walk" and w.cam.current,id+" leave")
		verify(w.terrain.free_at(j.foot,w.terrain.sample(j.foot)),id+" landing")
		verify(d.leaf!=null and is_equal_approx(float(d.leaf.get_shader_parameter("leaf_angle")),PI/4.) and d.open,id+" held open")
		place(Vector2(p.x,p.z))
		press(KEY_E);run_frames(1)
		verify(is_equal_approx(d.leaf.get_shader_parameter("leaf_angle"),PI/4.),id+" stays open")
		run_frames(99)
		verify(life.room_id==id,id+" re-entry")
		if life.room_id!=id:quit(7);return
		walk_out(true)
		verify(life.room_id=="" and j.town_room=="" and w.cam.current and w.player.visible,id+" second exit")
		for i in 3:await process_frame
	verify(j.herbs==1 and j.carried.has("雁纹短剑") and j.carried.has("温麦饼"),"goods")
	place(Vector2(-7.71,3.349))
	verify(w.near.get("id","")=="fruit","fruit")
	await photo("market")
	press(KEY_E);run_frames(220);press(KEY_E);run_frames(15)
	verify(j.carried.has("秋苹果") and j.silver==106,"fruit sale and balance")
	w.notice_t=0.
	for id in ["granny","delivery","seal","lookout","postbag","millcache"]:
		var obj=w.by_id(id)
		place(Vector2(obj.p.x,obj.p.z+.61))
		print("PROP ",id," nearest ",w.near.get("id",""))
		verify(w.near.get("id","")==id,"prop "+id)
		if id=="granny":
			w.speak(id);run_frames(49);await photo("granny")
			w._end_talk()
		if id=="lookout":
			life.start("overlook");run_frames(71);await photo("outlook");run_frames(209)
	place(Vector2(-23.58,-7.24))
	w.toggle_time(false);run_frames(112);await photo("home_night")
	w.open_map();await photo("town_map")
	for id in life.doors:
		verify(life.doors[id].open and is_equal_approx(life.doors[id].leaf.get_shader_parameter("leaf_angle"),PI/4.),id+" still open")
	w.music.stop_all();current_scene=null;w.queue_free()
	for i in 12:await process_frame
	w=load("res://voyage.tscn").instantiate()
	root.add_child(w);current_scene=w;w.set_process(false)
	for id in w.town.doors:
		var door=w.town.doors[id]
		verify(not door.open and door.leaf.get_shader_parameter("leaf_angle")==0.,id+" closed on reload")
	print("ROOMS FINISHED ",errs)
	w.music.stop_all()
	current_scene=null;w.queue_free()
	for i in 12:await process_frame
	quit(0 if errs==0 else 3)
