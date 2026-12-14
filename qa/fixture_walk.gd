extends Node
## Matched, deterministic cameras. Same player positions are used with or
## without the new scenery. Interaction is driven through game input.
var app
var out=""
var only=[]
var checks=0
var fails=0
var args=[]
func _ready():call_deferred("run")
func check(ok,label):
	checks+=1
	if not ok:
		printerr("FIXTURE FAIL ",label)
		fails+=1
func frame(label):
	app.interface.queue_redraw()
	for j in 3:await get_tree().process_frame
	RenderingServer.force_draw(false)
	var image=get_viewport().get_texture().get_image()
	check(image.save_png(out.path_join(label+".png"))==OK,label)
	print("SHOT ",label," ",app.hero," ",app.zone_title()," ",app.closest[0] if app.closest else "-")
func place(r,x,z,d,zoom=1.,hud=false):
	if r!=app.room:app.load_district(r,app.START[r],3)
	app.interface.visible=hud
	app.zoom=zoom
	app.yaw=.214 if "--orbit" in args else 0.
	app.bias_angle=.063 if "--orbit" in args else .0
	app.clock=9.18;app.direction=d
	app.cursor=Vector2(8.,889.);app.pad=false
	app.hero=app.at_xy(Vector2(x,z))
	check(app.hero.y> -20.,"position "+str(app.hero))
	app.startup=.0;app.objective_hint=.0;app.toast_time=.0;app.hide_prompt=.0
	app.arrival=.0;app.dialog.clear();app.fade=.0;app.panel=""
	app.fresh=true;app.reset_party();app.redraw(.02);app.update_near()
func run():
	args=OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--only="):only=Array(arg.substr(7).split(","))
	DirAccess.make_dir_recursive_absolute(out)
	check(app.proof and app.save_file!=app.SAVE,"save isolation")
	if only.is_empty() or "ui" in only:
		place(0,-1.214,5.021,1,.872,true)
		await frame("approach")
		check(not app.closest.is_empty() and app.closest[0]=="child","apprentice")
		var hit=app.interface.prompt_rect
		check(hit.has_area() and app.interface.item_at(hit.get_center())==["event",0],"visible prompt hit test")
		app.click_at(hit.get_center())
		check(not app.dialog.is_empty() and app.focus_event=="child","click talks")
		app.reading=4.
		await frame("words")
		app.act_key(KEY_E)
		check(app.dialog.is_empty(),"leave dialogue")
		place(0,15.283,5.06,2,1.,true)
		await frame("exit")
		check(not app.closest.is_empty() and app.closest[0]=="to_trail","trail exit")
		app.pad=true
		await frame("pad")
		place(3,-23.3,8.48,2,1.,true);app.arrival=2.17
		await frame("arrival")
		place(1,.03,-10.292,3,.867,true)
		await frame("gate")
		place(2,.0,14.9,3,1.,true);app.arrival=2.77
		await frame("choir")
		place(0,-10.689,3.644,3,1.,true);app.arrival=2.7
		await frame("home")
		place(3,-21.292,4.78,3,.86,true)
		app.use_event(app.prompt_by_id("quarter"))
		app.reading=5.
		await frame("talk1")
		app.act_key(KEY_E)
		check(app.page==1 and app.reading==.0,"advance on E")
		app.act_key(KEY_E)
		check(app.reading>=1.,"reveal text")
		await frame("talk2")
		app.act_key(KEY_E)
		check(app.panel=="ledger","shop opens after conversation")
		app.panel=""
	for row in [["rail",0,2.797,7.408,2,.675],["street",0,6.51,5.13,2,1.],["market",0,-6.892,5.566,2,.757],
		["oldbell",0,-4.475,-7.059,3,.701],["lanes",0,11.143,5.106,2,.777],["door",1,.031,-6.713,0,.834],
		["braziers",1,.760,3.018,3,.675],["house",1,-7.741,1.597,3,1.],["hall",2,.0,4.174,3,.817],["nave",2,.0,11.405,3,1.],
		["altar",2,.0,-12.995,0,.675],["shrine",2,.0,-11.135,3,1.],["desk",2,-.638,-4.956,3,.765],
		["prayer",2,-14.196,9.061,3,.805],["camp",3,-20.44,6.48,3,1.],["cook",3,-17.806,6.071,3,.675],
		["lamp",3,-24.686,7.866,2,.675],["west",3,-20.138,-10.487,3,.675],["water",3,-3.208,-9.260,2,.675],
		["bridge",3,-2.063,-9.226,2,1.],["tower",3,16.41,-21.388,3,1.],["east",3,21.13,7.457,3,.733],
		["cache",3,-8.873,13.757,2,.675],["pine",3,-23.3,8.48,2,1.],["bear",3,13.38,-9.271,2,.891],
		["snowbridge",3,-1.34,8.537,2,.824]]:
		if not only.is_empty() and row[0] not in only:continue
		place(row[1],row[2],row[3],row[4],row[5])
		await frame(row[0])
		if row[0]=="east":
			app.book.mark("relay_e");app.refresh_wilds();app.redraw(.0);await frame("lit")
			check(app.signal_nodes.any(func(ob):return ob.get_meta("signal")=="relay_e" and ob.visible),"illuminated bell")
			app.interface.show();await frame("signal")
		if row[0]=="cache":
			test_cache("cache_w",false)
			app.book.mark("cache_w");app.refresh_wilds();app.redraw(.0);await frame("open")
			test_cache("cache_w",true)
			test_cache("cache_e",false)
			check(not app.eligible(app.prompt_by_id("cache_w")),"opened chest not repeatable")
		if row[0]=="water":
			check(app.rotors.size()>0,"turning wheel found")
			app.clock+=1.73;app.redraw(.0);await frame("spin")
	if only.is_empty() or "cache" in only:
		var snapshot=app.book.d.duplicate(true)
		app.load_district(0,app.START[0],2)
		app.book.fresh();app.book.restore(snapshot)
		app.load_district(3,app.START[3],2)
		test_cache("cache_w",true)
		test_cache("cache_e",false)
		check(not app.eligible(app.prompt_by_id("cache_w")),"opened lid after map reload")
		if only.is_empty() or "east" in only:
			check(app.signal_nodes.any(func(ob):return ob.get_meta("signal")=="relay_e" and ob.visible),"lit relay after map reload")
	print("FIXTURES DONE checks=",checks," failures=",fails)
	get_tree().quit(int(fails>0))
func test_cache(key,opened):
	var count=0
	var seen=0
	for node in app.treasure_nodes:
		if node.get_meta("cache")!=key:continue
		count+=1
		if node.visible:seen+=1
		check(node.visible==(node.get_meta("looted",false)==opened),key+" lid, body and glow")
	check(count==3 and seen==(1 if opened else 2),key+" visible state "+str(opened))
