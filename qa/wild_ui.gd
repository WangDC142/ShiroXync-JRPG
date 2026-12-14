extends "res://qa/field.gd"
var only=[]
func shot(key):
	if only.size()>0 and not key in only:return
	app.panel_age=1.;app.page_in=1.
	app.cursor=Vector2.ZERO
	app.redraw(.0)
	await save(key)
	print("UI TEST ",key)
func place(x,z,d=2):
	app.hero=app.at_xy(Vector2(x,z));app.direction=d
	app.fresh=true;app.reset_party();app.redraw(.0);app.update_near()
var paper
func print_guide():
	app.interface.hide();app.weather.hide()
	paper=preload("res://qa/survey_preview.gd").new()
	paper.app=app;paper.adjust=Vector2(.0,-6.96);paper.map_scale=14.837
	app.interface.get_parent().add_child(paper)

	paper.queue_redraw()
	for n in 5:await get_tree().process_frame
	RenderingServer.force_draw(false)
	var full=get_viewport().get_texture().get_image()
	var s=float(full.get_width())/1600.
	var bounds=Rect2i(roundi(48*s),roundi(98*s),roundi(1000*s),roundi(734*s))
	var shot=full.get_region(bounds)
	shot.save_png(out.path_join("paper.png"))
	var rows=[]
	var home=app.START[3]
	for row in app.map_list():
		var points=[printed_point(home)]
		for p in app.nav.path(home,row[1],row[4]):points.append(printed_point(p))
		points.append(printed_point(row[1]))
		var entry={"id":row[0],"at":printed_point(row[1]),"title":row[2],"type":row[3],"steps":points}
		if row[3]=="beast":
			var beast=app.find_beast(row[0])
			entry.title=beast.pack.title
			entry.targets=[];entry.prize=beast.pack.reward
			for id in beast.pack.wave:
				var spec=app.Rules.BESTIARY[id]
				entry.targets.append([spec[0],spec[3],spec[4]])
		rows.append(entry)
	var file=FileAccess.open(out.path_join("pine_routes.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(rows));file.close()
	print("PAPER DONE ",rows.size()," points")
	paper.queue_free();app.interface.show();app.weather.show()
func printed_point(v):
	var p=paper.chart_space(v)-Vector2(48.,98.)
	return [snappedf(p.x,.1),snappedf(p.y,.1)]


func run():
	args=OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--out="):out=a.substr(6)
		if a.begins_with("--only="):only=Array(a.substr(7).split(","))
	DirAccess.make_dir_recursive_absolute(out)
	app.load_district(0,app.NEW_START[1],2)
	app.hero=app.at_xy(Vector2(.24236,1.2862));app.direction=3;app.rotate_leader(2)
	app.fresh=true;app.reset_party();app.update_near();app.entrance=0.;app.clock=5.22;app.startup=3.
	app.interface.show();app.lens_scale=.59
	await shot("loaded")
	place(14.766,5.216)
	app.startup=0.;app.arrival=0.
	await shot("to_pines")
	app.load_district(3,app.START[3],2)
	if "--print-guide" in args:
		await print_guide();get_tree().quit();return
	await shot("entrance")
	app.startup=.0;app.arrival=.0;app.objective_hint=.0
	place(-17.419,9.297);app.tick_patrols(.05,Vector2.ZERO)
	await shot("normal")
	app.encounter_safe=.0;app.grace=.0
	app.tick_patrols(.124,Vector2.ZERO)
	await shot("alert")
	app.act_key(KEY_ESCAPE);app.menu_item=3
	for i in 4:
		app.rotate_leader(i);await shot("menu"+str(i))
	app.menu_item=7;app.act_key(KEY_ENTER);app.setting_row=2;await shot("settings")
	app.act_key(KEY_F1);await shot("help")
	app.close_panel();app.menu_back=""
	app.act_key(KEY_M);await shot("map");app.act_key(KEY_TAB);await shot("map_v")
	for id in ["pine_wolf","sentinel"]:
		var marker=app.interface.chart_space(app.find_beast(id).unit.pos)
		app.cursor=marker;app.update_hover(marker)
		await shot("route_"+id)
	app.close_panel();app.act_key(KEY_J);await shot("tasks");app.journal_index=1;await shot("town_tasks")
	app.close_panel();app.menu_back="";app.rotate_leader(1)
	app.open_ledger(0);await shot("squad");app.ledger_page(1);await shot("skills")
	app.ledger_accept();app.ledger_time=.0;await shot("studied")
	app.book.add("a1");app.book.add("r3");app.book.add("c1");app.book.add("r6")
	app.ledger_page(2);app.select_ledger(3);await shot("gear")
	app.ledger_accept();app.ledger_time=.0;app.select_ledger(3);await shot("equipped")
	app.ledger_page(3);await shot("pack");app.close_panel()
	place(-21.791,4.927,3);await shot("vendor")
	app.act_key(KEY_E);app.reading=4.;await shot("talk")
	app.close_text();await shot("shop")
	for j in app.ledger_items().size():
		app.select_ledger(j)
		await shot("supply"+str(j))
	app.ledger_page(5);await shot("sell")
	if "--goods" in args:
		for name in app.Records.ITEMS:
			if not app.book.count(name):app.book.add(name)
		for j in app.ledger_items().size():
			app.select_ledger(j);await shot("goods_"+app.ledger_items()[j])
	app.close_panel();app.hide_prompt=.0
	place(-18.267,5.837,3);await shot("fire_near")
	app.act_key(KEY_E);await shot("camping")
	app.close_panel();app.hide_prompt=.0
	place(-2.634,-9.357,2);await shot("high")
	place(-20.865,-11.092,3)
	app.act_key(KEY_E);app.reading=5.;await shot("lit")
	app.close_text()
	place(16.222,-11.271,3);await shot("ridge")
	app.book.d.bag.clear();app.open_ledger(3);await shot("empty")
	app.close_panel()
	for j in 3:
		app.load_district(j,app.START[j],3)
		app.act_key(KEY_M)
		await shot("district"+str(j))
		app.close_panel()
	print("WILD UI DONE")
	get_tree().quit()
