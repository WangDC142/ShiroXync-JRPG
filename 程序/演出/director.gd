extends CanvasLayer
## Owns the rehearsal/scene lifetime. Voyage feeds input and time exclusively while mounted.
## "showcase" never writes progress. World entries persist only their first completed choices.
const Sequence=preload("res://程序/演出/sequence.gd")
const Stage=preload("res://程序/演出/stage.gd")
const Catalog=preload("res://程序/演出/repertoire.gd")
const Screen=preload("res://程序/演出/screen.gd")
const Rack=preload("res://程序/演出/rack.gd")
const Studio=preload("res://程序/演出/studio.gd")
const RATES=[1.,1.5,2.,.5]
var app
var sheet
var view
var stage
var runner
var rack
var studio
var note=""
var note_left=.0
var program=Catalog.new()
var mode=""
var previous=""
var selected=0
var hovered=""
var log_offset=0
var pace=0
var automatic=true
var clock=0.
var showcase=false
var clean=false
var lock=.0
var closed=false
var current=""
var chapter=""
var reason=""
var result={}
var warning=""
var saved_hud=true
var saved_state="walk"
var _seen={}
var _was_choice=false
var _saved_volumes={}
var _last_gain=-1.
signal finished(id:String, ending:String, changes:Dictionary)

func mount(world,id:String=""):
	app=world
	layer=40
	name="剧情演出"
	saved_hud=app.hud.visible
	saved_state=app.state
	for track in [app.music.player,app.music.ambient,app.music.water,app.music.hour_voice]:
		if track:_saved_volumes[track]=track.volume_db
	app.hud.hide()
	app.state="theatre"
	app.velocity=Vector2.ZERO
	app.pitch_drag=false
	showcase=id==""
	program.reload_all()
	if not program.errors.is_empty():
		warning=program.errors[0]
		for err in program.errors:push_warning(err)
	view=SubViewport.new()
	view.name="演出空间"
	view.size=Vector2i(1600,900)
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.handle_input_locally=false
	view.gui_disable_input=true
	add_child(view)
	sheet=Screen.new()
	add_child(sheet)
	sheet.bind(self)
	rack=Rack.new()
	rack.setup()
	studio=Studio.new()
	studio.setup(self)
	if id!="" and not program.books.has(id):
		warning="未能载入演出  "+id+"　"+warning
		leave()
		return
	if showcase:menu()
	else:play(id)

func _destroy_stage():
	if is_instance_valid(stage):
		stage.quiet()
		view.remove_child(stage)
		stage.queue_free()
	stage=null
	runner=null

func _make_stage(data:Dictionary,track):
	_destroy_stage()
	runner=track
	stage=Stage.new()
	view.add_child(stage)
	stage.setup(data,runner)
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS

func _change(next:String,sel:int=0):
	mode=next
	sheet.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST if mode=="rack" else CanvasItem.TEXTURE_FILTER_LINEAR
	selected=sel
	hovered=""
	clean=false
	lock=.08
	sheet.hits.clear()
	sheet.queue_redraw()

func menu():
	var sel=maxi(program.books.keys().find(current),0)
	var data={"set":"school","props":["bird","quills"],"cast":{"luna":["luna",4.26,2.52,-1,"seated"],"pupil":["pupil",2.39,2.86,1,"idle"]}}
	_make_stage(data,null)
	stage.issue(["shot",[2.14,1.09,2.055,6.91,15,-10],0.])
	stage.step(.01)
	_change("menu",sel)
	reason=""
	result.clear()
	_duck(.64)

func preview_text(source:String):
	if not showcase or mode!="menu":return false
	if not program.import_draft(source):
		note=program.draft_error
		note_left=5.
		return false
	selected=program.books.size()-1
	hovered=""
	sheet.hits.clear()
	note="草稿已载入，按确定试演。返回旅程后自动清除。"
	note_left=3.65
	_seen.erase(program.DRAFT)
	return true

func play(id:String,start_mark:String=""):
	if not program.books.has(id):return
	current=id
	note_left=0.
	studio.reset()
	chapter=start_mark
	reason=""
	result={}
	_was_choice=false
	var data=program.books[id] if chapter.is_empty() else program.from_mark(id,chapter)
	_make_stage(data,Sequence.new())
	runner.automatic=automatic
	runner.ended.connect(_on_ended)
	_change("play")
	runner.start(data)
	stage.step(0.)
	_duck(stage.gain)

func _on_ended(why:String,changes:Dictionary):
	reason=why
	result=changes.duplicate(true)
	if why=="error":warning="剧本已停止  "+runner.fault
	if is_instance_valid(stage):stage.quiet()

func _settle():
	if reason=="":return
	var why=reason
	var changes=result.duplicate(true)
	reason=""
	if why=="complete":_seen[current]=true
	if not showcase and why in ["complete","skip"]:
		var key="performance/"+current
		var old=Journey.known.get(key,{})
		# A skipped performance has no invented choice. An eventual first full
		# viewing may fill it in. Replays cannot alter the original answer.
		if not old is Dictionary:old={}
		if old.is_empty() or (why=="complete" and not old.get("complete",false)):
			var record=changes.duplicate(true)
			record["complete"]=why=="complete"
			Journey.known[key]=record
			if not Journey.save_now():warning="演出记录暂未写入存档"
	finished.emit(current,why,changes)
	if showcase:menu()
	else:leave()

func seen(id):
	var v=Journey.known.get("performance/"+id,{})
	return _seen.has(id) or (v is Dictionary and v.get("complete",false))

func _duck(amount):
	if absf(_last_gain-amount)<.0001:return
	_last_gain=amount
	var attenuation=linear_to_db(maxf(.0001,amount))
	for voice in _saved_volumes:
		if is_instance_valid(voice):voice.volume_db=_saved_volumes[voice]+attenuation

func leave():
	if closed:return
	closed=true
	if runner and runner.gate!="done":runner.close("abort")
	_destroy_stage()
	_duck(1.)
	app.state=saved_state
	app.hud.visible=saved_hud
	app.hud.queue_redraw()
	app.input_lock=.19
	app.velocity=Vector2.ZERO
	if warning!="":app.toast(warning,4.2)
	app.theatre=null
	hide()
	queue_free()

func pause_play():
	if mode!="play" or reason!="":return
	stage.pause_audio(true)
	_change("pause")

func resume():
	stage.pause_audio(false)
	_change("play")

func history():
	if mode=="log":
		if previous=="pause":_change("pause")
		else:resume()
		return
	if mode not in ["play","pause"]:return
	previous=mode
	stage.pause_audio(true)
	log_offset=0
	_change("log")

func rate():
	pace=(pace+1)%RATES.size()
func _skip():
	runner.close("skip")
	_settle()

func tick(delta):
	if closed:return
	var dt=minf(.12,maxf(.0,delta))
	clock+=dt
	note_left=maxf(0.,note_left-dt)
	lock=maxf(.0,lock-dt)
	if mode=="menu":
		stage._shot[0]=2.14+.105*sin(clock*.35)
		stage._shot[3]=6.91+.18*sin(clock*.28)
		stage.step(dt)
	elif mode=="play":
		runner.tick(dt*RATES[pace])
		if reason!="":
			_settle()
			return
		_duck(stage.gain)
		var choosing=runner.gate=="choice"
		if choosing and not _was_choice:
			selected=0
			hovered=""
			lock=.19
			clean=false
		_was_choice=choosing
	elif mode=="rack":rack.tick(dt)
	elif mode=="studio":studio.tick(dt)
	sheet.queue_redraw()

func menu_count():return program.books.size()+2

func _activate(i):
	match mode:
		"menu":
			if i<program.books.size():play(program.books.keys()[i])
			elif i==program.books.size():
				_change("rack")
				view.render_target_update_mode=SubViewport.UPDATE_DISABLED
			else:leave()
		"pause":
			match i:
				0:resume()
				1:history()
				2:play(current,chapter)
				3:_skip()
				4:
					runner.close("abort")
					_settle()
		"play":
			if runner.gate=="choice":
				if runner.choose(i):selected=0;hovered="";lock=.12;_was_choice=false
			elif runner.gate=="line":runner.next_line()

func _button(id:String):
	if mode=="studio":studio.tap(id);return
	if id=="studio" and mode=="play" and showcase:studio.open();return
	if id=="draft" and mode=="menu" and showcase:preview_text(DisplayServer.clipboard_get());return
	if id.begins_with("item/"):
		_activate(int(id.get_slice("/",1)))
		return
	if mode=="rack" and id!="back":
		rack.tap(id)
		return
	match id:
		"back":_back()
		"pause":pause_play()
		"log":history()
		"auto":
			automatic=not automatic
			runner.automatic=automatic
			runner.hold=0.
		"rate":rate()
		"older":_scroll(1)
		"newer":_scroll(-1)
		"intro":
			if mode=="play" and stage.roll_left>0.:
				runner.tick(stage.roll_left+.0001)
				sheet.hits.clear()
				lock=.16
		"lesson":play("lesson","粉笔落下")
		"hide":clean=not clean

func _scroll(amount):
	if mode=="studio":studio.adjust(3,-.38*amount)
	elif mode=="log":log_offset=clampi(log_offset+amount,0,maxi(0,runner.transcript.size()-6))
	elif mode=="rack":rack.move(-amount)
	else:_move(-amount)

func _move(dir):
	var count=0
	if mode=="menu":count=menu_count()
	elif mode=="pause":count=5
	elif mode=="play" and runner.gate=="choice":count=runner.options.size()
	if count>0:
		selected=posmod(selected+dir,count)
		hovered=""

func _back():
	if clean:clean=false;return
	if mode=="studio":studio.resume();return
	match mode:
		"rack":
			menu()
			selected=program.books.size()
		"menu":leave()
		"play":pause_play()
		"pause":resume()
		"log":history()

func handle(event):
	if closed:return
	if event is InputEventMouseMotion:
		hovered=sheet.hit(event.position)
		if mode=="rack" and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) and hovered.begins_with("frame/"):
			rack.tap(hovered)
		if hovered.begins_with("item/"):selected=int(hovered.get_slice("/",1))
		return
	if event is InputEventMouseButton and event.pressed:
		match event.button_index:
			MOUSE_BUTTON_LEFT:
				if lock>0.:return
				if clean:clean=false;return
				var id=sheet.hit(event.position)
				if id!="":_button(id)
				elif mode=="play" and runner.gate=="line":_activate(0)
			MOUSE_BUTTON_RIGHT:_back()
			MOUSE_BUTTON_WHEEL_UP:_scroll(1)
			MOUSE_BUTTON_WHEEL_DOWN:_scroll(-1)
		return
	var code=-1
	if event is InputEventKey and event.pressed and not event.echo:
		code=event.keycode
		if mode=="menu" and code==KEY_V and event.ctrl_pressed:
			_button("draft");return
		if event.alt_pressed and code==KEY_ENTER:app.toggle_fullscreen();return
	elif event is InputEventJoypadButton and event.pressed:
		code={JOY_BUTTON_A:KEY_E,JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_X:KEY_A,JOY_BUTTON_Y:KEY_TAB,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_BACK:KEY_TAB,JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,JOY_BUTTON_LEFT_SHOULDER:KEY_Q,JOY_BUTTON_RIGHT_SHOULDER:KEY_R}.get(event.button_index,-1)
	if code<0:return
	if code==KEY_F11:app.toggle_fullscreen();return
	if code==KEY_F10:app._snap_photo();return
	if mode=="studio":studio.key(code);return
	if code==KEY_D and showcase and mode=="play":studio.open();return
	if code in [KEY_ESCAPE,KEY_X,KEY_BACKSPACE]:_back();return
	if code==KEY_F9:
		if mode=="menu":leave()
		elif mode=="rack":_back()
		elif mode=="play":pause_play()
		elif mode=="pause":resume()
		return
	if mode=="rack":rack.key(code);return
	if code==KEY_TAB:history();return
	if mode=="log":
		if code in [KEY_UP,KEY_PAGEUP,KEY_W]:_scroll(1 if code!=KEY_PAGEUP else 6)
		if code in [KEY_DOWN,KEY_PAGEDOWN,KEY_S]:_scroll(-1 if code!=KEY_PAGEDOWN else -6)
		if code in [KEY_E,KEY_SPACE,KEY_ENTER]:history()
		return
	if mode=="play":
		if code==KEY_H and runner.gate!="choice":clean=not clean;return
		if code==KEY_A:_button("auto");return
		if code in [KEY_R,KEY_T]:rate();return
		if code==KEY_Q and stage.roll_left>0.:_button("intro");return
	if code in [KEY_UP,KEY_W,KEY_LEFT]:_move(-1);return
	if code in [KEY_DOWN,KEY_S,KEY_RIGHT]:_move(1);return
	if lock>0.:return
	if mode=="menu" and code==KEY_Q and program.books.has("lesson"):_button("lesson");return
	if mode=="menu" and code==KEY_R:_activate(program.books.size());return
	if mode=="play" and runner.gate=="choice" and code>=KEY_1 and code<=KEY_4:
		_activate(code-KEY_1)
		return
	if code in [KEY_SPACE,KEY_ENTER,KEY_E,KEY_Z,KEY_KP_ENTER]:
		if clean:clean=false;return
		_activate(selected)
