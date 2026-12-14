extends "res://qa/trailqa.gd"
## Continuous traversal from the released starting square. No teleporting,
## enemy freezing or grants: only map selection, walking and battle inputs.
var visits=[]
var encounters=[]
var travelled=.0
var last_room=0
var board
var elapsed=0.
func press(code):
	var ev=InputEventKey.new()
	ev.keycode=code;ev.pressed=true;app._input(ev)
	ev.pressed=false;app._input(ev)
func padpress(code,destination=null):
	var ev=InputEventJoypadButton.new()
	ev.button_index=code;ev.pressed=true;ev.device=0
	if destination:destination._input(ev)
	else:app._input(ev)
	ev.pressed=false
	if destination:destination._input(ev)
	else:app._input(ev)
func step(vec=Vector2.ZERO,run=true):
	var prev=app.hero;var room=app.room
	app.simulate(1./60.,vec,run)
	elapsed+=1./60.
	if room==app.room:travelled+=prev.distance_to(app.hero)
func run():
	app.clock=9.218;app.startup=.0;app.entrance=.0
	app.interface.show()
	check(app.save_file!=app.SAVE,"isolated full trip")
	app.load_district(0,app.NEW_START[1],2)
	app.join_graphs(true)
	for j in 177:step(Vector2.RIGHT)
	check(app.room==3 and app.fade_state==0,"walk out of the east street")
	if app.room!=3:finish();return
	app.join_graphs(true)
	board=app.book
	for j in 310:step()
	check(not app.in_fight and board.d.kills==0,"remain still at the lamp without a random encounter")
	var wolf=app.find_beast("pine_wolf")
	var pos=wolf.unit.pos
	press(KEY_M)
	for j in 176:step()
	check(app.panel=="map" and pos==wolf.unit.pos and not app.in_fight,"map suspends all patrols")
	padpress(JOY_BUTTON_Y);padpress(JOY_BUTTON_DPAD_UP)
	check(app.pad and app.chart_action==2 and app.panel=="map","controller selects the camp shortcut")
	await capture("padTravel")
	padpress(JOY_BUTTON_B)
	check(app.chart_action==-1 and app.panel=="map" and app.fade_state==0,"back cancels travel without leaving the map")
	if graphic:
		var pointer=InputEventMouseMotion.new()
		pointer.position=app.interface.chart_space(app.find_beast("sentinel").unit.pos)
		app._input(pointer)
		check(not app.pad and app.chart_targets[app.chart_row][0]=="sentinel","hover previews the same target as confirm")
		press(KEY_TAB)
		check(app.chart_targets[app.chart_row][0]!="sentinel","tab moves off a stationary pointer")
		pointer.position=app.interface.chart_space(wolf.unit.pos);app._input(pointer)
		press(KEY_ENTER)
		check(app.panel=="" and app.chase_id=="pine_wolf" and not app.in_fight,"enter begins a chase without starting a remote fight")
		var click=InputEventMouseButton.new()
		click.button_index=MOUSE_BUTTON_RIGHT;click.position=pointer.position;click.pressed=true
		app._input(click)
		check(app.chase_id=="" and app.click_path.is_empty(),"right click cancels map pursuit")
		click.button_index=MOUSE_BUTTON_LEFT
		click.position=app.screen(wolf.unit.pos+app.lens_up*(wolf.unit.h*.47+wolf.unit.rise))
		app._input(click)
		check(app.chase_id=="pine_wolf" and not app.in_fight,"world sprite is directly clickable")
		click.button_index=MOUSE_BUTTON_RIGHT;app._input(click)
		check(app.chase_id=="" and app.click_path.is_empty(),"world pursuit is cancellable")
	else:press(KEY_ESCAPE)
	padpress(JOY_BUTTON_START);padpress(JOY_BUTTON_Y)
	check(app.panel=="help" and app.pad,"controller shows its own help")
	await capture("padHelp")
	padpress(JOY_BUTTON_B);padpress(JOY_BUTTON_B)
	padpress(JOY_BUTTON_RIGHT_STICK);padpress(JOY_BUTTON_X)
	check(app.camera_mode and app.photo_freeze,"controller freezes a photo")
	padpress(JOY_BUTTON_LEFT_SHOULDER)
	check(app.zoom>1.,"controller zoom")
	padpress(JOY_BUTTON_LEFT_STICK);padpress(JOY_BUTTON_B)
	check(not app.photo_freeze and not app.camera_mode and is_equal_approx(app.zoom,1.),"controller restores the lens")
	if not await travel("quarter"):finish();return
	press(KEY_ESCAPE)
	check(app.panel=="ledger" and app.ledger_view==4 and board.count("kit")==4,"street trader opens shop once and shares supplies")
	await capture("vendor")
	var funds=board.d.credits
	var cost=board.price("c1",false)
	var slot=app.ledger_items().find("c1")
	check(slot>=0,"shop lists an affordable core")
	if graphic:
		var rect=find_button(app.interface,"row",slot)
		if rect.size.x>0:
			app.click_at(rect.get_center())
			check(app.ledger_row==slot and board.d.credits==funds,"click previews without spending")
	else:app.select_ledger(slot)
	press(KEY_ENTER)
	check(board.count("c1")==1 and board.d.credits==funds-cost,"purchase and exact charge")
	press(KEY_RIGHT);app.select_ledger(app.ledger_items().find("c1"))
	press(KEY_ENTER)
	check(app.sale_confirm=="c1" and board.count("c1")==1,"sale requires a second confirmation")
	press(KEY_ESCAPE)
	check(board.count("c1")==1 and app.panel=="ledger" and app.sale_confirm=="","back cancels only the sale")
	press(KEY_ESCAPE)
	padpress(JOY_BUTTON_START);padpress(JOY_BUTTON_DPAD_DOWN);padpress(JOY_BUTTON_DPAD_DOWN);padpress(JOY_BUTTON_A)
	check(app.panel=="ledger" and app.ledger_view==0 and app.pad,"controller opens party")
	padpress(JOY_BUTTON_RIGHT_SHOULDER);padpress(JOY_BUTTON_A)
	check(board.d.panel[0]==0 and board.d.jp[0]==0 and 0 in board.d.skills[0],"learn skill and spend JP exactly once")
	padpress(JOY_BUTTON_DPAD_DOWN);padpress(JOY_BUTTON_A)
	check(board.d.skills[0].size()==1,"level lock prevents buying another skill")
	padpress(JOY_BUTTON_RIGHT_SHOULDER);padpress(JOY_BUTTON_DPAD_UP);padpress(JOY_BUTTON_A)
	check(board.d.equipment[0][0]=="c1" and board.count("c1")==0,"equip the purchased core")
	padpress(JOY_BUTTON_B)
	check(app.panel=="menu" and app.menu_item==4,"back returns to the matching tab")
	press(KEY_ESCAPE);press(KEY_I)
	var kits=board.count("kit")
	press(KEY_ENTER)
	check(app.panel=="ledger" and board.count("kit")==kits,"no waste at full health")
	press(KEY_ESCAPE)
	if not await travel("rest"):finish();return
	press(KEY_ENTER)
	check(wolf.unit.pos.is_equal_approx(wolf.home) and not wolf.alert and not wolf.returning,"rest resets roaming state")
	# Deliberately skirt the camp-side pack via the upper fork.
	if not await travel("relay_w"):finish();return
	check("pine_wolf" not in encounters and app.signal_count()==1,"bypass the southern wolf via the staircase")
	await capture("westBell")
	close_lines()
	for id in ["tree_wisp","cache_ridge","watch","logbook","sentinel","relay_e","cache_e","icepack","stave","pine_wolf","cache_w","summit","cache_summit"]:
		if not await travel(id):finish();return
		if id=="summit":
			for k in 68:step()
			await capture("beacon")
		close_lines()
		if id=="summit":
			for k in 63:step()
			await capture("restored")
	check(board.has("summit") and board.count("r7")==1 and app.signal_count()==2,"tower completed and unique reward earned")
	check(board.d.kills==6 and encounters.size()==6,"six complete encounters on the same trip")
	check(board.d.lv>1 and board.d.jp[0]>0 and board.d.equipment[0][0]=="c1","earned growth and equipment persisted")
	for id in app.BOUNTY:check(board.has(id),"found "+id)
	var expected=board.d.duplicate(true)
	app.save_progress()
	board.fresh()
	var restore=app.read_progress(app.save_file)
	check(restore[0]==3 and restore[1].is_equal_approx(app.hero),"persistent position after full trip")
	check(board.d==expected,"all fields survive a save/load round trip")
	press(KEY_M);press(KEY_1)
	for k in 61:step()
	check(app.room==0 and app.fade_state==0 and board.has("summit"),"fast travel back after the full journey")
	padpress(JOY_BUTTON_BACK);padpress(JOY_BUTTON_Y);padpress(JOY_BUTTON_DPAD_UP);padpress(JOY_BUTTON_A)
	for k in 61:step()
	check(app.room==3 and app.fade_state==0 and board.d.kills==6 and not app.find_beast("pine_wolf").alive,"controller fast travel preserves cleared patrols")
	padpress(JOY_BUTTON_BACK);padpress(JOY_BUTTON_Y);padpress(JOY_BUTTON_A)
	for k in 61:step()
	check(app.room==0 and app.fade_state==0,"return to lower street by controller")
	print("FULL TRIP travelled=",snappedf(travelled,.1)," m  battles=",encounters," stops=",visits," level=",board.d.lv," credits=",board.d.credits)
	finish()
func close_lines():
	var n=0
	while not app.dialog.is_empty() and n<9:
		press(KEY_ENTER);n+=1
func find_button(ui,op,n):
	for b in ui.buttons:
		if b[1]==op and b[2]==n:return b[0]
	return Rect2()
func travel(id):
	var handled=app.handled
	print("TRIP GO ",id," from ",app.hero)
	for try_index in 9:
		if app.in_fight:
			if not await clear_contact():return false
		var m=app.find_beast(id)
		if m and not m.alive:return true
		var loc=m.unit.pos if m else app.prompt_by_id(id)[1]
		var action=app.approach(m,true) if m else app.go_to(loc,id,true)
		if not action:
			check(false,"no path to "+id+" at "+str(app.hero))
			return false
		for j in 3000:
			step()
			if app.in_fight:break
			if app.handled>handled:
				visits.append(id)
				check(app.hero.distance_to(loc)<=app.prompt_by_id(id)[4]+.05,"walk to "+id)
				return true
			if app.click_path.is_empty() and app.chase_id=="" and j>6:break
		if app.in_fight:
			if not await clear_contact():return false
			if m and not m.alive:return true
	check(false,"travel timeout to "+id+" at "+str(app.hero))
	return false
func clear_contact():
	var id=app.active_pack.id
	var m=app.find_beast(id)
	check(m!=null and m.unit.pos.distance_to(app.hero)<=m.reach+.031,"contact only at overlap "+id)
	if not await settled(true):return false
	var b=host.encounter
	var before=board.d.credits
	check(b.field.scene.cache.is_empty() and b.field.scene.camera==null,"no city view in "+id)
	for j in 40:b._process(1./60.)
	if encounters.is_empty():
		padpress(JOY_BUTTON_BACK,b);check(b.overlay=="guide","controller opens combat guide")
		padpress(JOY_BUTTON_B,b);padpress(JOY_BUTTON_RIGHT_STICK,b)
		check(b.overlay=="log","controller opens combat log")
		padpress(JOY_BUTTON_B,b);b._process(.016)
		await capture("pad")
	await capture("contact_"+id)
	padpress(JOY_BUTTON_X,b);padpress(JOY_BUTTON_Y,b)
	check(b.auto_play,"controller automatic battle")
	for j in 15030:
		b._process(1./57.)
		if b.mode=="result":break
	var won=b.mode=="result" and b.battle.result=="win"
	check(won,"win "+id+" with actual stats")
	if not won:
		print("STUCK hp=",board.d.hp," lv=",board.d.lv," overlay=",b.overlay," fight=",b.battle.result)
		return false
	encounters.append(id)
	check(board.d.credits==before+m.pack.reward[0] and not m.alive,"reward and removal "+id)
	print("CLEARED ",id," lv=",board.d.lv," hp=",board.d.hp)
	padpress(JOY_BUTTON_A,b)
	if not await settled(false):return false
	return true
