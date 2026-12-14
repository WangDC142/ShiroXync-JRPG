extends "res://game/folio.gd"
func _draw():
	if practice_view and (not app or app.in_fight or app.panel!="practice"):practice_view.hide()
	if not app or app.in_fight:return
	time=app.clock+app.panel_age if app.panel!="" else app.clock
	buttons.clear();prompt_rect=Rect2();draw_mode=app.panel
	match app.panel:
		"menu":main_page()
		"settings":options_page()
		"map":chart()
		"help":tutorial_page()
		"journey":travel_page()
		"practice":practice_page()
		"camp","quit":short_choice()
		"ledger":ledger_page()
		_:
			if not app.dialog.is_empty():dialogue()
			elif app.camera_mode:
				if app.photo_hint>.0 and not app.hud_off:photo_caption()
			elif not app.hud_off:
				world_ink();dock()
				if app.guided:bearing()
				world_footer()
	if app.screenshot_flash>.0:draw_rect(DUMMY,alpha(RICE,app.screenshot_flash*2.7))
	var fade=maxf(smoothstep(.0,1.,app.fade),smoothstep(.0,.675,app.entrance))
	if fade>.0:draw_rect(DUMMY,alpha(Color("050a12"),fade))
