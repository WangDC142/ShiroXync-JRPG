extends SceneTree
var w
var j
var life
var errs=0
var out
var draw=false
var exterior_corners=[]
var interior_corners=[]
var max_error=0.
var projection_samples=0
func _initialize():call_deferred("go")
func verify(ok,why):
	if not ok:
		errs+=1
		print("FAIL ",why)
func photo(key):
	if not draw:return
	if OS.get_environment("SCHOOL_ONLY")=="1" and not key.begins_with("school_"):return
	if OS.get_environment("BAKERY_ONLY")=="1" and not key.begins_with("bakery_"):return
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
	for i in n:
		w._process(1./60.)
		if life.cutaway and w.state=="door":check_projection()

func measure_walls():
	# Read plaster vertices from the actual rotated cottage, not SITES or the fit constants.
	var shell=life.cutaway.shell
	var school=life.room_id=="school"
	var frame=life.doors[life.room_id].pivot.get_parent()
	var plaster=[]
	for i in shell.mesh.get_surface_count():
		var material=shell.mesh.surface_get_material(i)
		if material.resource_name!="lime" and not material.resource_path.ends_with("/lime.tres"):continue
		for vertex in shell.mesh.surface_get_arrays(i)[Mesh.ARRAY_VERTEX]:
			plaster.append(frame.to_local(shell.to_global(vertex)))
	var height=0.
	var span=0.
	for pt in plaster:span=maxf(span,absf(pt.x))
	for pt in plaster:
		if absf(absf(pt.x)-span)<.001 and absf(pt.z)>1.:height=maxf(height,pt.y)
	var landing=-INF
	var steps=life.cutaway.steps
	for i in steps.mesh.get_surface_count():
		var arrays=steps.mesh.surface_get_arrays(i)
		for index in arrays[Mesh.ARRAY_INDEX]:
			landing=maxf(landing,frame.to_local(steps.to_global(arrays[Mesh.ARRAY_VERTEX][index])).y)
	verify(absf(landing-(.19 if school else .193))<.001,"stone tread height")
	verify(absf(height-(3.86 if school else 3.705))<.001,life.room_id+" measured height")
	for sx in [-1,1]:
		var side=life.interior.hall.get_node("SideWall_"+str(sx))
		var bounds=side.get_aabb()
		for sz in [-1,1]:
			var exterior=Vector3.ZERO
			for point in plaster:
				if point.x*sx>0. and point.z*sz>0. and absf(absf(point.x)-span)<.001 and absf(point.y-height)<.001:exterior=point
			verify(absf(absf(exterior.x)*2.-(10.54 if school else 5.72))<.001 and absf(absf(exterior.z)*2.-(5.01 if school else 4.50))<.001,"baked plaster corner")
			var wall=Vector3(bounds.end.x if sx>0 else bounds.position.x,bounds.end.y,bounds.end.z if sz>0 else bounds.position.z)
			if school and sz<0:
				var depth=side.global_basis.z.length()*bounds.size.z
				var ratio=depth/(absf(exterior.z)*2.)
				print("School wall width ",span*2.," exterior depth ",absf(exterior.z)*2.," interior depth ",depth," ratio ",ratio)
				verify(absf(ratio-1.15)<.001,"school extends only at rear")
				continue
			for lower in [false,true]:
				if lower:
					wall.y=bounds.position.y
					exterior.y=landing
				exterior_corners.append(frame.to_global(exterior))
				interior_corners.append(side.to_global(wall))
	print(life.room_id," measured corners ",exterior_corners)

func check_projection():
	if exterior_corners.is_empty():measure_walls()
	for i in exterior_corners.size():
		var delta=w.weather.screen_point(exterior_corners[i]).distance_to(life.interior.lens.unproject_position(interior_corners[i]))
		max_error=maxf(max_error,delta)
		projection_samples+=1
		verify(delta<.1,[life.room_id+" projection",i,delta])
	var actor=life.interior.hero
	var outside=w.player
	var a=actor.figure.global_basis.y.length()*actor.figure.mesh.size.y
	var b=outside.figure.global_basis.y.length()*outside.figure.mesh.size.y
	verify(absf(a-b)<.08,life.room_id+" street stature")
	if w.state=="walk":
		var foot=life.cutaway.anchor
		var top=foot+Vector3.UP*actor.stature
		var outdoors=w.weather.screen_point(foot).distance_to(w.weather.screen_point(top))
		var indoors=life.interior.lens.unproject_position(foot).distance_to(life.interior.lens.unproject_position(top))
		verify(absf(indoors-outdoors)<.01,"same projected height at sill")

func probe():
	var t=life.floorplan
	var step=.16
	var start=Vector2i((life.local_foot/step).round())
	var queue=[start]
	var seen={start:start}
	var origin=life.local_foot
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
				seen[q]=v
				queue.append(q)
	for spot in life.spots:verify(found.has(spot.id),[life.room_id,spot.id,"unreachable"])
	if life.room_id in ["mill","inn"]:
		var back=0.
		for cell in queue:back=minf(back,cell.y*step)
		print(life.room_id," rear reach ",back)
		verify(back < -6.7,life.room_id+" rear passage")
	var walked=0
	# Replay routes through the real indoor movement and interaction code.
	for action in found:
		if action=="exit":continue
		var path=[]
		var cell=Vector2i((found[action]/step).round())
		while cell!=start:
			path.push_front(Vector2(cell)*step)
			cell=seen[cell]
		path.push_front(Vector2(start)*step)
		for running in [false,true]:
			life.local_foot=origin
			life.move_in(Vector2.ZERO,running,0.)
			var speed=4.84 if running else 3.02
			for waypoint in path:
				var delta=waypoint-life.local_foot
				var frames=maxi(1,ceili(delta.length()*60./speed))
				for frame in frames:
					life.move_in(delta.normalized(),running,delta.length()/speed/frames)
				verify(life.local_foot.distance_to(waypoint)<.003,[life.interior.room_key,action,"blocked",waypoint])
			verify(life.current.get("id","")==action,[life.interior.room_key,action,"prompt on arrival",life.current])
			verify(w.state=="walk",[action,"unexpected transition"])
			walked+=1
	print(life.interior.room_key," routes walked ",walked)
	for key in life.interior.displays:
		var rect=life.interior.displays[key]
		for side in [Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT]:
			var point=rect.get_center()+side*(rect.size*.5+Vector2.ONE*.37)
			if not t.safe(point,0.):continue
			life.local_foot=point
			var option=life.nearest_in().get("id","")
			verify(option==key,[key,side,"adjacent interaction",option])
	life.local_foot=origin
	life.move_in(Vector2.ZERO,false,0.)
	print(life.interior.room_key," reachable=",queue.size()," spots=",found.keys())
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
	if life.cutaway and not fast:
		run_frames(20)
		await photo(life.room_id+"_exit")
		run_frames(70)
	else:run_frames(90)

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
		exterior_corners.clear();interior_corners.clear()
		projection_samples=0;max_error=0.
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
		verify(life.pending_art.is_empty()==(id in life.MODULAR),id+" modular interior skips backdrop queue")
		for frame in 26:
			run_frames(1)
			verify(w.player.position==origin and w.player.face==facing and not w.player.motion,id+" stationary")
		verify(d.leaf!=null and 0. < float(d.leaf.get_shader_parameter("leaf_angle")) and float(d.leaf.get_shader_parameter("leaf_angle"))<PI/4.,id+" swing")
		if id in ["home","bakery","school"]:await photo(id+"_open")
		run_frames(7)
		verify(w.fade==0. and is_equal_approx(d.leaf.get_shader_parameter("leaf_angle"),PI/4.),id+" open before fade")
		for frame in 21:
			run_frames(1)
			if id in life.CUTAWAYS:verify(is_zero_approx(w.fade),id+" no blackout")
			else:verify(w.player.position==origin and w.player.face==facing and not w.player.motion,id+" stationary fade")
		if id in life.CUTAWAYS:
			verify(w.fade==0. and life.room_id==id and life.cutaway!=null,id+" live reveal")
			run_frames(5)
			await photo(id+"_enter")
		else:verify(w.fade==1. and life.room_id==id,id+" black at switch")
		run_frames(33)
		verify(w.fade==0.,id+" fade in")
		verify(life.interior.clock>.4,id+" animation during fade")
		verify(life.room_id==id and w.state=="walk",id+" enter")
		if life.room_id!=id:continue
		if id=="home":check_house()
		verify(life.pending_art.is_empty(),id+" door queue drained")
		verify(life.floor_surface==("stone" if id=="smith" else "wood"),id+" floor surface")
		verify(life.at_exit(Vector2(0.,7.11)) and not life.at_exit(Vector2(.94,7.11)),id+" brass sill width")
		if id=="school":
			var hall=life.interior.hall
			verify(not ResourceLoader.has_cached("res://地图/风铃渡/风铃渡城镇/贴图/室内/school.png"),"no cached room plate")
			for required in ["Floor_Oak","Rear_Wall","Roof_Slope_1","Rose_Window","Tall_Window_L","Carpet","Lantern_LRear","Bookcase_R0","Lectern"]:
				verify(hall.has_node(required),"school module "+required)
			for index in 4:
				var table=hall.get_node("Desk_"+str(index))
				verify(not life.floorplan.safe(Vector2(table.position.x,table.position.z),0.),"desk footprint")
				for seat in ["_-1","_1"]:
					var stool=hall.get_node("Stool_"+str(index)+seat)
					verify(not life.floorplan.safe(Vector2(stool.position.x,stool.position.z),0.),"stool footprint")
			verify(hall.get_child_count()>=50 and life.interior.room_d==5.,"school modules and depth")
			for part in hall.get_children():
				verify(part is MeshInstance3D and part.mesh.get_surface_count()>0,"independent mesh "+str(part.name))
				for i in part.mesh.get_surface_count():
					var m=part.get_active_material(i)
					verify(m.shader.resource_path==("res://特效/环境特效/paint.gdshader" if m.get_shader_parameter("paint").resource_path.get_file() in ["ivy.png","lupine.png"] else "res://特效/环境特效/school_interior.gdshader") and m.get_shader_parameter("paint").resource_path.begins_with("res://地图/公共资源/贴图/"),"outdoor finish "+str(part.name))
		elif id in life.MODULAR:
			var hall=life.interior.hall
			verify(not ResourceLoader.has_cached("res://地图/风铃渡/风铃渡城镇/贴图/室内/"+id+".png"),id+" skips artwork")
			verify(hall.get_child_count()>=50 and life.interior.room_d==5. and life.interior.rear_depth==(8. if id in ["mill","inn"] else (7. if id=="home" else 5.)),id+" modules and depth")
			for required in [{"home":"Stairs","mill":"Race","inn":"Reception"}.get(id,"Service_Counter"),"Roof_UpperFloor" if id=="home" else "Roof_Slope_1","Rear_Wall","Side_Window_L",{"home":"Bell_Hook","herbal":"Tabby","bakery":"Apple_Pie_0","smith":"Anvil","mill":"Hopper_1","inn":"Stairs"}[id]]:
				verify(hall.has_node(required),id+" module "+required)
			for part in hall.get_children():
				verify(part is MeshInstance3D and part.mesh.get_surface_count()>0,id+" mesh "+str(part.name))
				if part.has_meta("footprint"):
					verify(not life.floorplan.safe(Vector2(part.position.x,part.position.z),0.),id+" collision "+str(part.name))
				for i in part.mesh.get_surface_count():
					var m=part.get_active_material(i)
					verify(m.get_shader_parameter("paint").resource_path.begins_with("res://地图/公共资源/贴图/"),id+" material "+str(part.name))
		else:
			verify(life.interior.ink.get_shader_parameter("paint") is Texture2D,id+" room artwork")
		if id in ["mill","inn"]:
			var room=life.interior
			var rear=room.hall.get_node("Rear_Floor")
			var threshold=room.hall.get_node("Threshold")
			verify(is_equal_approx(rear.position.z+rear.get_aabb().position.z,-8.) and is_equal_approx(threshold.position.z,4.81),id+" 13m shell and unchanged entry")
			if id=="mill":
				var prev=room.drive.wheel.rotation.z
				var stone=room.runners[0].rotation.y
				run_frames(17)
				verify(absf(room.drive.wheel.rotation.z-prev)>.05 and absf(room.runners[0].rotation.y-stone)>.1,"turning axle and millstone")
				verify(is_equal_approx(room.waterwheel.wheel.rotation.z,room.drive.wheel.rotation.z),"paddle and gear synchronized")
		if id in life.CUTAWAYS:
			verify(life.cutaway.steps.mesh.get_surface_count()>0,id+" retains doorstep")
			for part in life.interior.hall.get_children():
				if part.layers & life.interior.lens.cull_mask:
					verify((part.transform*part.get_aabb()).end.y<=5.631,id+" level top "+str(part.name))
			verify(life.interior.hall.get_node("Rear_Gable").layers==16,id+" no gable")
		else:verify(life.cutaway==null and life.interior.position.x==260.,id+" original room")
		await photo(id+"_room")
		if id in life.CUTAWAYS and draw:
			var v=life.cutaway
			v.visible=false;v.show_facade(0.)
			await photo(id+"_shell")
			v.visible=true;v.show_facade(1.)
		if id in life.CUTAWAYS and draw:
			var pose=w.cam.global_transform
			w.toggle_time(false);run_frames(96)
			verify(w.cam.global_transform==pose and life.interior.twilight==1.,id+" matched night")
			await photo(id+"_room_night")
			w.toggle_time(false);run_frames(96)
			var old_pitch=j.pitch_step
			var old_zoom=w.zoom
			for value in [0,20]:
				for scale in [.77,1.29]:
					j.pitch_step=value
					w.zoom=scale
					run_frames(3)
					await photo(id+"_pitch"+str(value)+"_zoom"+str(scale))
			j.pitch_step=old_pitch
			w.zoom=old_zoom
			run_frames(3)
		if id=="bakery":
			var entry=life.local_foot
			for key in ["counter","left","right"]:
				life.local_foot=Vector2(.53,.8) if key=="counter" else Vector2(0.,1.9)
				var direction={"counter":Vector2.UP,"left":Vector2.LEFT,"right":Vector2.RIGHT}[key]
				for i in 90:life.move_in(direction,false,1./60.)
				verify(life.floorplan.safe(life.local_foot,0.),key+" safe stop")
				verify(life.local_foot.y>-.1 if key=="counter" else absf(life.local_foot.x)<2.7,key+" contact")
				print("BAKERY ",key," contact ",life.local_foot)
				life.move_in(Vector2.ZERO,false,0.)
				run_frames(2)
				await photo("bakery_"+key)
			life.local_foot=entry
			life.move_in(Vector2.ZERO,false,0.)
		var spots=probe()
		if id=="home" and spots.has("chime"):
			life.local_foot=spots.chime
			life.move_in(Vector2.ZERO,false,0.)
			var bell=life.interior.chime
			var fixed=life.interior.lens.global_transform
			w.input_lock=0.;press(KEY_E);run_frames(6)
			verify(bell.age>0. and bell.age<.15 and absf(bell.sail.rotation.z)>.09,"chime impulse")
			var age=bell.age
			w.input_lock=0.;press(KEY_E)
			verify(bell.age==age,"chime cooldown")
			run_frames(54)
			w.input_lock=0.;press(KEY_E)
			verify(bell.age==0.,"chime repeat")
			run_frames(180)
			verify(absf(bell.sail.rotation.z)<.04,"chime settles")
			verify(w.state=="walk" and life.local_foot==spots.chime and fixed==life.interior.lens.global_transform,"chime steady camera and foot")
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
		if id=="home" and spots.has("stairs"):
			life.local_foot=spots.stairs
			life.move_in(Vector2.ZERO,false,0.)
			w.input_lock=0.;press(KEY_E);run_frames(64)
			verify(life.upstairs and j.town_room=="loft" and w.state=="walk","loft entry")
			verify(life.floorplan.safe(life.local_foot,0.),"loft landing")
			if out.is_absolute_path():
				var before_loft=j.default_path
				var landing=life.local_foot
				j.default_path=out.path_join("loft_"+str(OS.get_process_id())+".cfg")
				j.no_disk=false
				verify(j.save_now(),"save loft")
				j.no_disk=true
				w.music.stop_all()
				current_scene=null
				w.queue_free()
				for i in 6:await process_frame
				j.town_room="";j.room_foot=Vector2.ZERO
				j.read_save()
				j.default_path=before_loft
				w=load("res://voyage.tscn").instantiate()
				root.add_child(w);current_scene=w;w.set_process(false)
				life=w.town
				d=life.doors[id]
				run_frames(20)
				verify(life.upstairs and life.interior.room_key=="loft" and life.local_foot.distance_to(landing)<.001,"load loft")
				print("RESUME ",life.interior.room_key," at ",life.local_foot)
			verify(life.pending_art.is_empty() and not ResourceLoader.has_cached("res://地图/风铃渡/风铃渡城镇/贴图/室内/loft.png"),"loft skips artwork")
			for item in ["Moon_Window","Four_Poster","Stairwell","Journal","Armchair","Telescope","Roof_Slope_1"]:
				verify(life.interior.hall.has_node(item),"loft module "+item)
			check_house()
			await photo("loft_room")
			camera_checks("loft")
			var loft_spots=probe()
			verify(not loft_spots.has("exit"),"loft cannot exit straight to town")
			if not loft_spots.has("down"):quit(8);return
			life.local_foot=loft_spots.down
			life.move_in(Vector2.ZERO,false,0.)
			w.input_lock=0.;press(KEY_E);run_frames(64)
			verify(not life.upstairs and j.town_room=="home" and w.state=="walk","return downstairs")
			verify(life.floorplan.safe(life.local_foot,0.),"parlour landing")
			verify(life.interior.hero.face==0,"faces into parlour")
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
				verify(life.interior.twilight>0. and life.interior.twilight<1.,"inn twilight transition")
				run_frames(94)
				verify(is_equal_approx(life.interior.twilight,1.),"inn night")
				await photo("inn_night")
				w.toggle_time(false);run_frames(95)
				verify(is_zero_approx(life.interior.twilight),"inn daylight")
		if spots.has("view"):
			for key in ["class","friend","paper"]:
				life.local_foot=spots[key]
				life.move_in(Vector2.ZERO,false,0.)
				w.input_lock=0.;press(KEY_E);run_frames(100)
				verify(w.state=="talk" and life.current.id==key,"school interaction "+key)
				await photo("school_"+key)
				w._end_talk()
				run_frames(15)
			var classroom=w.cam.global_transform
			w.toggle_time(false);run_frames(12)
			life.local_foot=spots.view;life.move_in(Vector2.ZERO,false,0.)
			w.input_lock=0.;press(KEY_E)
			run_frames(128)
			verify(is_equal_approx(life.interior.twilight,1.),"school view stays in sync")
			await photo("school_view")
			run_frames(20);press(KEY_ESCAPE)
			verify(w.state=="walk" and life.cutaway.visible and classroom.is_equal_approx(w.cam.global_transform),"school window camera restored")
			await photo("school_return")
			w.toggle_time(false);run_frames(95)
			verify(is_zero_approx(life.interior.twilight),"school daylight restored")
		if not spots.has("exit"):quit(5);return
		camera_checks(id)
		await walk_out(false)
		await photo(id+"_back")
		verify(life.room_id=="" and w.state=="walk" and w.cam.current,id+" leave")
		verify(w.terrain.free_at(j.foot,w.terrain.sample(j.foot)),id+" landing")
		verify(d.leaf!=null and is_equal_approx(float(d.leaf.get_shader_parameter("leaf_angle")),PI/4.) and d.open,id+" held open")
		place(Vector2(p.x,p.z))
		press(KEY_E);run_frames(1)
		verify(is_equal_approx(d.leaf.get_shader_parameter("leaf_angle"),PI/4.),id+" stays open")
		run_frames(99)
		verify(life.room_id==id,id+" re-entry")
		if life.room_id!=id:quit(7);return
		await walk_out(true)
		if id in life.CUTAWAYS:print(id," projection samples ",projection_samples," max px ",max_error)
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

func camera_checks(id):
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
			if life.cutaway:life.cutaway.compose(w,room,1.,0.)
			var fixed=room.lens.global_transform
			var projection=room.lens.get_camera_projection()
			var viewport=room.lens.get_viewport().get_visible_rect()
			verify(is_equal_approx(fixed.basis.z.y,w.cam.global_basis.z.y),id+" outdoor pitch")
			if id in life.CUTAWAYS:
				check_projection()
				verify(fixed.is_equal_approx(w.cam.global_transform),id+" shared camera pose")
				verify(fixed.basis.x.is_equal_approx(life.doors[id].pivot.global_basis.x),"square frontage")
			else:
				verify(fixed.basis.x.is_equal_approx(Vector3.RIGHT),id+" level back wall")
				verify(is_zero_approx(room.lens.position.x),id+" centered camera")
			verify(room.lens.fov>previous_fov,id+" manual zoom")
			previous_fov=room.lens.fov
			for x in range(-8,9):
				for z in range(-7,8):
					var point=Vector2(x,z)
					if not life.floorplan.safe(point,0.):continue
					life.local_foot=point
					life.move_in(Vector2.ZERO,false,0.)
					room.tick(1./60.,w)
					verify(room.lens.global_transform==fixed,id+" fixed room camera")
					verify(room.lens.get_camera_projection()==projection,id+" fixed framing")
					for delta in [Vector3(-.6,1.84,-.37),Vector3(.6,1.84,-.37),Vector3(0.,0.,0.)]:
						var px=room.lens.unproject_position(room.hero.to_global(delta))
						verify(viewport.has_point(px),[id,"out of frame",point,value,scale,px])
					tests+=1
	print(id," matched camera samples ",tests)
	w.zoom=zoom;j.pitch_step=pitch
	life.local_foot=old_foot;life.move_in(Vector2.ZERO,false,0.)
	run_frames(1)


func check_house():
	var room=life.interior
	var boards=room.hall.get_node("Floor_Oak").get_aabb()
	var left=room.hall.get_node("SideWall_-1")
	var right=room.hall.get_node("SideWall_1")
	verify(is_equal_approx(room.room_w*2.,14.2) and is_equal_approx(room.room_d+room.rear_depth,12.),"house bounds")
	verify(is_equal_approx(boards.size.z,12.) and is_equal_approx(boards.position.z,-7.),"12m house deck")
	verify(is_equal_approx(right.position.x-left.position.x,14.4),"narrow walls")
	verify(not life.floorplan.safe(Vector2(5.25,-2.4),0.),"stairs protected")
	verify(life.floorplan.safe(Vector2(5.25,-5.356) if life.upstairs else Vector2(5.25,1.72),0.),"safe stair return")
	print(room.room_key," width=",room.room_w*2.," depth=",boards.size.z," modules=",room.hall.get_child_count())
