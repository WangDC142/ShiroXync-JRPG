extends SceneTree
## Isolated end-to-end tests for Western travel. Entrances are approached from the map side.
const ROUTE=["town","fen","estuary","lake","chimes","lake","col","mist","snow","mist","col","levee","port","levee","lake","levee","col","lake","estuary","fen","town","passage","root","crown","root","passage","downs","gold","downs","passage","town"]
var j
var w
var out
var count=0
var faults=0
var visits={}
var legs={}
var plates={}
var tracks={}
var total=0
func _initialize():
	out=OS.get_environment("OUT_DIR")
	call_deferred("go")
func check(test,what):
	count+=1
	if not test:
		faults+=1
		print("FAULT ",what)
	return test
func frames(n):
	for i in n:await process_frame
func key(code):
	w.input_lock=.0
	var ev=InputEventKey.new()
	ev.pressed=true;ev.keycode=code
	w._input(ev)
func pose(pos):
	j.foot=pos;w.player.position=w.terrain.location(pos)
	w.velocity=Vector2.ZERO;w.near={}
	w.near=w._nearest()
	w._camera(.0,true)
func activate():
	key(KEY_E)
	for m in 10:
		if w.state!="talk":break
		key(KEY_E)

func go():
	j=root.get_node("Journey")
	if not check(j.no_disk and j.allow_qa,"isolated QA"):quit(45);return
	w=load("res://voyage.tscn").instantiate();root.add_child(w);current_scene=w
	w.set_process(false)
	await frames(3);w.fade=.0
	var directed=0;var ferries=0
	for n in range(ROUTE.size()-1):
		var now=ROUTE[n];var dest=ROUTE[n+1];var id=j.links[now][dest]
		var gate=w.plan.get("transits",{}).get(id,{})
		if id=="east":gate={"at":[23.047,0.,3.867],"axis":"E","manual":false,"width":3.61}
		elif id=="west":gate={"at":[-22.74,0.,5.81],"axis":"W","manual":false,"width":3.54}
		var dir={"N":Vector2.UP,"S":Vector2.DOWN,"E":Vector2.RIGHT,"W":Vector2.LEFT}[gate.axis]
		var mid=Vector2(gate.at[0],gate.at[2])
		var start=mid-dir*1.71
		if gate.manual:
			start=Vector2(gate.landing[0],gate.landing[1])
		check(w.terrain.free_at(start,w.terrain.sample(start)),"open start "+id)
		if dest in ["lake","chimes"]:w.zoom=.87
		pose(start)
		var ticks=0
		while not w.transitioning and ticks<90:
			w.move_actor(dir,n%2==0,1./64.)
			ticks+=1
			if gate.manual and (j.foot-mid).dot(dir)>-.26:break
		if gate.manual:
			check(not w.transitioning,"do not force ferry "+id)
			if not check(w.near.get("id","")==id,"near ferry "+id):
				print("STUCK ",id," p=",j.foot," expected=",mid," near=",w.near)
				break
			activate()
			ferries+=1
		else:
			directed+=1
		print(id," start=",start," end=",j.foot," ticks=",ticks," error=",(j.foot-mid).length()," prompt=",gate.manual)
		if not check(w.transitioning,"walk out "+id):break
		var previous=w.get_instance_id()
		for i in range(9):
			if w._returning:break
			w._process(.066)
		await frames(5)
		if not check(current_scene!=null and current_scene.get_instance_id()!=previous,"scene reload "+id):break
		w=current_scene;w.set_process(false);w.fade=.0;w.input_lock=.0
		check(j.area==dest and j.last_zone==now and w.plan.key==dest,"arrival "+id)
		if dest in ["lake","chimes"]:
			check(not w.lake_wide and w.lake_blend==0. and is_equal_approx(w.zoom,.87),"normal arrival "+id)
			if now in ["lake","chimes"]:
				check(is_equal_approx(tan(deg_to_rad(w.cam.fov*.5)),tan(deg_to_rad(14.))*w.CAMERA_MAX),"fixed shadow coverage "+id)
				check(is_equal_approx(w.camera_distance,31.36) and is_equal_approx(tan(deg_to_rad(w.cam.fov*.5))/w.weather.magnification,tan(deg_to_rad(14.))*.87),"same zoom "+id)
			for i in 50:w._process(.066)
			check(w.lake_blend==0.,"no automatic panorama "+id)
			key(KEY_V)
			for i in 16:w._process(.066)
			check(w.lake_wide and w.lake_blend==1. and w.cam.position.distance_to(w.player.position)>70.,"manual panorama "+id)
			key(KEY_V)
			for i in 30:w._process(.066)
			check(not w.lake_wide and w.lake_blend==0. and is_equal_approx(w.zoom,.87),"restore walk camera "+id)
		if not gate.manual:
			var back=w.plan.get("transits",{}).get(j.links[dest][now],{})
			if id=="east":back={"axis":"W","landing":[-20.277,5.731],"face":2}
			if id=="west":back={"axis":"E","landing":[20.527,3.841],"face":1}
			if not back.get("manual",false):
				check(back.axis=={"E":"W","W":"E","N":"S","S":"N"}[gate.axis],"opposite side "+id)
				check(j.foot.distance_to(Vector2(back.landing[0],back.landing[1]))<.06,"correct landing "+id)
				check(j.facing=={"E":2,"W":1,"N":3,"S":0}[gate.axis],"entry facing "+id)
		var p=j.foot
		check(w.terrain.free_at(p,w.terrain.sample(p)),"open landing "+id)
		for frame in 8:w.move_actor(Vector2.ZERO,false,.016)
		check(not w.transitioning and j.foot.distance_to(p)<.003,"stable landing "+id)
		legs[id]=true
	check(legs.size()==30 and ferries==6 and directed==24,"all directions")
	print("CROSSWALK ","PASSED" if faults==0 else "FAILED"," checks=",count," faults=",faults," walked=",directed," ferry=",ferries," actual exits=",legs.size())
	if is_instance_valid(current_scene) and current_scene.has_method("speak"):
		current_scene.music.stop_all()
	await create_timer(.19,true,false,true).timeout
	quit(0 if faults==0 else 7)
