extends SceneTree
## Isolated end-to-end tests for Western travel. Entrances are approached from the map side.
const ROUTE=["town","fen","estuary","lake","chimes","lake","col","mist","snow","mist","col","levee","port","levee","lake","levee","col","lake","estuary","fen","town","passage","hollow","passage","downs","gold","downs","passage","town","root","crown","town"]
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
func pad(code):
	w.input_lock=.0
	var ev=InputEventJoypadButton.new()
	ev.pressed=true;ev.button_index=code
	w._input(ev)
func click(p,btn=MOUSE_BUTTON_LEFT,twice=false):
	var ev=InputEventMouseButton.new()
	ev.position=p;ev.button_index=btn;ev.double_click=twice;ev.pressed=true
	w.input_lock=.0;w._input(ev)
func pose(pos):
	j.foot=pos;w.player.position=w.terrain.location(pos)
	w.velocity=Vector2.ZERO;w.near={}
	w.near=w._nearest()
	w._camera(.0,true)
func approach(id):
	var data=w.by_id(id)
	if data.is_empty():return false
	for k in [.79,1.094,1.29,.545,1.648,.303,.0]:
		for i in 32:
			var p=Vector2(data.p.x,data.p.z)+Vector2.DOWN.rotated(i*PI/16.)*k
			var y=w.terrain.sample(p)
			if absf(y-data.p.y)>.626 or not w.terrain.free_at(p,y):continue
			pose(p)
			if w.near.get("id","")==id:return true
	return false
func activate():
	key(KEY_E)
	for m in 10:
		if w.state!="talk":break
		key(KEY_E)
func record():
	var id=j.area
	var frozen=j.foot
	var old=j.default_path
	var sandbox=out.path_join("test_westland.cfg")
	j.default_path=sandbox;j.no_disk=false
	var oldmoney=j.silver;var oldcount=j.opened.size();var day=j.dusk
	var goal=j.waypoint;var seen=j.discoveries.size()
	check(j.save_now() and j.save_now(),"write and replace "+id)
	j.foot=Vector2(999.,999.);j.area="none";j.opened={};j.silver=0;j.waypoint=""
	j.discoveries={};j.dusk=not day
	j.read_save()
	j.no_disk=true;j.default_path=old
	check(j.area==id and j.foot.distance_to(frozen)<.001 and j.silver==oldmoney and j.opened.size()==oldcount and j.dusk==day and j.waypoint==goal and j.discoveries.size()==seen,"save roundtrip "+id)
func close_journal(code,opening_frames):
	# World processing is manual in this test. Exercise both the partial and full arc.
	for i in opening_frames:w._process(1./60.)
	var book=w.hud.book
	var before=j.foot
	var index=book.section
	key(code)
	check(w.state=="bag" and book.closing(),"cover closes before walking")
	var deadline=book.close_at
	key(KEY_RIGHT);key(KEY_ESCAPE)
	check(book.section==index and book.close_at==deadline,"ignore repeated input while closing")
	for i in 40:
		if w.state!="bag":break
		w._process(1./60.)
	check(w.state=="walk" and not book.closing() and j.foot==before,"resume after journal close")
	check(is_equal_approx(w.hud.self_modulate.a,1.),"restore exploration HUD opacity")

func ui():
	key(KEY_I);check(w.state=="bag" and w.hud.book.section==2,"I opens items")
	close_journal(KEY_I,9)
	key(KEY_TAB);check(w.state=="bag" and w.hud.book.section==0,"Tab opens character journal")
	close_journal(KEY_ESCAPE,28)
	key(KEY_ESCAPE)
	for i in w.MENU.find("区域地图"):key(KEY_DOWN)
	key(KEY_E)
	check(w.state=="map" and w.desk.mode==0,"pause map")
	key(KEY_ESCAPE);check(w.state=="pause" and w.selection==w.MENU.find("区域地图"),"pause selection")
	key(KEY_ESCAPE)
	key(KEY_M);check(w.desk.mode==0 and w.state=="map","M regional")
	key(KEY_M);check(w.state=="walk","M closes")
	key(KEY_G);check(w.desk.mode==1,"G itinerary")
	key(KEY_G);check(w.desk.mode==2,"G globe")
	click(Vector2(800,450),MOUSE_BUTTON_WHEEL_UP)
	check(w.desk.scale>1.1,"wheel zoom")
	click(Vector2(800,430))
	var e=InputEventMouseMotion.new()
	e.position=Vector2(877,482);e.relative=Vector2(77,52);w._input(e)
	check(w.desk.offset.length()>1.,"drag")
	click(Vector2(812,430),MOUSE_BUTTON_LEFT,true)
	check(w.desk.scale==1. and w.desk.offset==Vector2.ZERO,"double click resets")
	click(Vector2(100,160),MOUSE_BUTTON_RIGHT)
	check(w.state=="map" and w.desk.mode==1,"right click goes back one page")
	key(KEY_ESCAPE);check(w.state=="walk","back to field")
	pad(JOY_BUTTON_BACK);pad(JOY_BUTTON_Y)
	check(w.state=="map" and w.desk.mode==1,"controller field to itinerary")
	pad(JOY_BUTTON_RIGHT_SHOULDER);pad(JOY_BUTTON_A)
	check(w.state=="walk" and j.waypoint!="" and j.bearing()!="","controller pin")
	key(KEY_G);key(KEY_E)
	check(j.waypoint=="" and w.state=="walk","unpin")
func audit():
	var keyname=j.area
	if visits.has(keyname):return
	visits[keyname]=true
	var p=j.foot
	var a=w.music
	check(a.player.stream!=null and a.ambient.stream!=null and a.water.stream!=null and a.player.stream.loop and a.water.stream.loop,"score loops "+keyname)
	tracks[a.player.stream.resource_path]=true
	a.follow(1.6,w.player.position)
	check(a.player.volume_db> -13. and a.player.volume_db< -6. and a.water.volume_db< -11.,"terrain mix "+keyname)
	key(KEY_T);check(a.dusk==j.dusk,"dusk "+keyname)
	var before=j.silver
	var diff=0
	for item in w.points:
		if item.kind=="chest":
			if item.id=="bearcache":j.beaten["bear"]=true
			if not check(approach(item.id),"chest proximity "+item.id):continue
			var cash=j.silver
			key(KEY_E);key(KEY_E)
			diff+=int(j.SPOILS[item.id][1])
			check(j.opened.has(item.id) and j.carried.has(j.SPOILS[item.id][0]) and j.silver==cash+int(j.SPOILS[item.id][1]),"single reward "+item.id)
			total+=1
		elif item.kind in ["inn","npc","stone","post","foe","view","well","shrine"]:
			if not check(approach(item.id),"prompt "+item.id):continue
			key(KEY_E)
			check(w.state=="talk" and w.line()!="" and w.line()!="风吹过河谷。","dialogue "+item.id)
			if item.kind=="foe":
				var roster=load("res://程序/战斗/roster.gd").new()
				roster.foes=item.wave.duplicate()
				check(roster.valid(),"enemy data "+item.id)
			key(KEY_ESCAPE)
	if j.area=="passage":j.beaten.erase("bear")
	check(j.silver==before+diff,"coin sum "+keyname)
	pose(p)
	if keyname=="lake":
		check(approach("lake_gear"),"mill engineer")
		key(KEY_E);check(w.dialogue.title!="","mill dialogue");key(KEY_ESCAPE)
	if keyname=="port":
		j.waypoint="snow";j.last_pier="port_crane"
		check(j.bearing()=="port_crane","return to current mooring")
		j.sailing=true;check(j.bearing()=="port_west","navigation points to exchange")
		j.sailing=false;j.last_pier="";j.waypoint=""
		pose(p)
func go():
	j=root.get_node("Journey")
	if not check(j.no_disk and j.allow_qa,"isolated QA"):quit(45);return
	for src in j.surveys:
		for dst in j.surveys:
			var trip=j.itinerary(src,dst)
			# The grove can only be entered by warp. It still has a one-way forest exit.
			var isolated=src in ["root","crown"] or dst in ["root","crown"]
			if isolated and src!=dst and not (src=="root" and dst=="crown"):
				check(trip.is_empty(),"no spurious walking route "+src+" "+dst)
				continue
			if not check(trip.size()>0 and trip[0]==src and trip.back()==dst,"valid journey "+src+" "+dst):continue
			for i in range(1,trip.size()):
				check(j.links[trip[i-1]].has(trip[i]),"traversable link")
		if src in ["chimes","lake","town","port","gold","snow","crown"]:
			for other in j.links[src]:
				check((src in ["lake","chimes"] and other in ["lake","chimes"] and src!=other) or other not in ["chimes","lake","town","port","gold","snow","crown"],"no direct town shortcut")
	w=load("res://voyage.tscn").instantiate();root.add_child(w);current_scene=w;w.set_process(false)
	await frames(3);w.fade=.0
	ui()
	for n in range(ROUTE.size()-1):
		var now=ROUTE[n];var dest=ROUTE[n+1]
		var warp=(now=="town" and dest=="root") or (now=="crown" and dest=="town")
		var id="warp_"+dest if warp else j.links[now][dest]
		check(j.area==now and w.plan.key==now,"source "+now)
		audit()
		key(KEY_G)
		for i in j.ROADS.size():
			if w.map_stage==dest:break
			key(KEY_R)
		key(KEY_E)
		if warp:
			check(w.state=="warp" and w.selection==j.ROADS.find(dest) and j.waypoint.is_empty(),"map offers warp "+dest)
			if dest=="root":check(not j.change_area(dest) and j.area==now,"no ordinary entry to root")
			record()
			key(KEY_E)
		else:
			check(j.waypoint==dest and j.bearing()==id,"wayfinding "+now+" -> "+dest)
			record()
			if not check(approach(id),"can confirm "+id):break
			key(KEY_E);key(KEY_E);key(KEY_DOWN);key(KEY_E)
			check(w.state=="walk" and not w.transitioning,"stay on this side "+id)
			w.near=w._nearest();activate()
		if not check(w.transitioning,"depart "+id):break
		var previous=w.get_instance_id()
		for i in range(9):
			if w._returning:break
			w._process(.066)
		await frames(5)
		if not check(current_scene!=null and current_scene.get_instance_id()!=previous,"real scene reload "+id):break
		w=current_scene;w.set_process(false);w.fade=.0;w.input_lock=.0
		check(j.area==dest and j.last_zone==now and w.plan.key==dest,"arrive "+id)
		check(j.waypoint=="" and j.discoveries.has(dest),"clear pin "+id)
		var p=j.foot
		check(w.terrain.free_at(p,w.terrain.sample(p)),"open landing "+id)
		w.move_actor(Vector2.ZERO,false,.016)
		check(not w.transitioning,"no ping-pong "+id)
		if w.plan.get("transits",{}).has(dest+"_to_"+now):
			var landing=w.plan.transits[dest+"_to_"+now].landing
			check(p.distance_to(Vector2(landing[0],landing[1]))<.013,"reciprocal destination "+id)
		if not warp:legs[id]=true
		print("Crossed ",now," -> ",dest,"  ",j.foot,"  silver=",j.silver," faults=",faults)
	check(visits.size()==16 and tracks.size()==15,"16 landscapes, cave shares passage score")
	for origin in j.links:
		for exit_id in j.links[origin].values():check(legs.has(exit_id),"visited "+exit_id)
	check(legs.size()==29,"all 29 exits")
	check(total==j.SPOILS.size() and total==36,"all 36 chests")
	check(j.discoveries.size()==16 and j.story==0,"exploration independent of original quest")
	key(KEY_I)
	var book=w.hud.book
	var pages=book.count()
	check(book.section==2 and pages==ceili(j.carried.size()/8.),"inventory page count")
	for i in pages:
		check(book.leaf==i,"inventory pagination")
		key(KEY_R)
	check(book.leaf==0 and pages>=4,"inventory wraps")
	close_journal(KEY_ESCAPE,28)
	print("TRIP ", "PASSED" if faults==0 else "FAILED"," checks=",count," faults=",faults," towns and routes=",visits.size()," exits=",legs.size()," chests=",total," tracks=",tracks.size())
	if is_instance_valid(current_scene) and current_scene.has_method("speak"):
		current_scene.music.stop_all()
	await create_timer(.19,true,false,true).timeout
	quit(0 if faults==0 else 11)
