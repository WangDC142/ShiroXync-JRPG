extends "res://qa/field.gd"
func run():
	args=OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--out="):out=a.substr(6)
	DirAccess.make_dir_recursive_absolute(out)
	app.clock=6.7
	app.interface.show();app.cursor=Vector2(23.,22.)
	app.load_district(1,app.PORCH,0);app.redraw(0.)
	await save("opening")
	app.act_key(KEY_ESCAPE)
	await save("pause")
	app.act_key(KEY_F1)
	await save("help")
	app.act_key(KEY_ESCAPE)
	app.act_key(KEY_M)
	await save("hill_map")
	app.act_key(KEY_M)
	app.startup=0.;app.arrival=0.;app.hide_prompt=.0
	app.hero=app.at_xy(Vector2(.47,3.106));app.direction=3;app.fresh=true
	app.reset_party();app.redraw(.0);app.update_near()
	await save("near")
	app.act_key(KEY_E);app.reading=3.
	await save("talk")
	app.close_text();app.hide_prompt=0.;app.hero=app.at_xy(Vector2(.0,-6.65));app.reset_party()
	app.update_near();app.fresh=true;app.redraw(.0)
	await save("mission")
	app.objective_hint=.0;app.load_district(0,app.START[0])
	app.open_panel("map")
	await save("lane_map");app.close_panel()
	app.load_district(2,app.START[2])
	app.open_panel("map")
	await save("church_map");app.close_panel()
	app.hero=app.at_xy(Vector2(.0,-13.917));app.fresh=true
	app.reset_party();app.redraw(.0);app.update_near()
	app.arrival=0.;app.hide_prompt=0.
	await save("flame_near")
	app.story.heard=true;app.story.candle=true
	app.act_key(KEY_E);app.reading=5.;app.redraw(.01)
	await save("answered")
	print("CONTROLS DONE canvas=",app.get_viewport().get_visible_rect().size," screen=",get_viewport().get_texture().get_size())
	get_tree().quit()

