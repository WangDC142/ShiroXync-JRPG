extends Node
## Continuous walkthrough using the standard movement and interaction routines.
## Movie Maker supplies the regular audio mix. RGB readback is optional so
## recordings are still usable when the Windows session obscures the window.
var app
var rate=60
var frames=0
var samples=0
var raw:FileAccess
var fail=0
var dry=false
var probe=false
var last=-1
var rescued=0
var output=""
var silent_ui=false
var monitor=false
var stage=""
var begun=0
var args=[]
var direct=false
var visual_count=0
var record_interval=0
func _ready():
	args=OS.get_cmdline_user_args()
	dry="--dry" in args
	probe="--probe" in args
	direct="--direct" in args
	for a in args:
		if a.begins_with("--rate="):rate=int(a.substr(7))
		if a.begins_with("--out="):output=a.substr(6)
		if a.begins_with("--still-rate="):record_interval=int(a.substr(13))
		if a.begins_with("--raw="):
			raw=FileAccess.open(a.substr(6),FileAccess.WRITE)
			if not raw:check(false,"open raw stream")
			elif not direct:RenderingServer.frame_post_draw.connect(output_frame)
	monitor=DisplayServer.get_name()!="headless"
	call_deferred("run")
func output_frame():
	if not raw:return
	var frame=get_viewport().get_texture().get_image()
	if samples==0:print("RAW actual ",frame.get_size())
	if frame.get_format()!=Image.FORMAT_RGB8:frame.convert(Image.FORMAT_RGB8)
	raw.store_buffer(frame.get_data())
	samples+=1
func check(ok,why):
	if ok:return
	fail+=1
	printerr("TOUR ERROR ",why," @",frames," room=",app.room," loc=",app.hero)
func note(s):
	stage=s
	print("CUE %07.3f   "%(float(frames)/rate),s,"  ",app.room," ",app.hero," / ",app.roof," / ",app.focus_event)
func tick(stick=Vector2.ZERO,rush=false):
	app.simulate(1./rate,stick,rush)
	if dry:
		if frames%48==0:await get_tree().process_frame
	elif direct:
		RenderingServer.force_draw(false)
		output_frame()
		if frames%48==0:await get_tree().process_frame
	else:
		await get_tree().process_frame
		if monitor and Engine.get_frames_drawn()<=last and frames>=2:
			RenderingServer.force_draw(false);rescued+=1
		last=Engine.get_frames_drawn()
	if record_interval>0 and frames%record_interval==0 and not dry and output!="":
		get_viewport().get_texture().get_image().save_png(output.path_join("point%04d.png"%visual_count))
		visual_count+=1
	frames+=1
func rest(t):
	for i in roundi(rate*t):await tick()
func press(k):
	var ev=InputEventKey.new()
	ev.pressed=true;ev.keycode=k
	app._input(ev);ev.pressed=false;app._input(ev)
func wait_move():
	for i in range(18*rate):
		if app.fade_state==0 and app.click_path.is_empty() and app.click_after=="":break
		await tick()
	check(app.fade_state==0 and app.click_after=="" and app.click_path.is_empty(),"path completion "+stage)
func travel(id,rush=false):
	var row=app.prompt_by_id(id)
	if row.is_empty():check(false,"missing "+id);return
	note("toward "+id)
	var start=app.handled
	check(app.go_to(row[1],id,rush),"route "+id)
	await wait_move()
	check(app.handled==start+1,"activate "+id)
	note("arrive "+id)
func to_ground(x,z,rush=false):
	var pt=app.at_xy(Vector2(x,z))
	check(pt.y> -40.,"walkable destination "+str(pt))
	var ok=app.go_to(pt,"",rush)
	check(ok,"path to "+str(pt));await wait_move()
	check(app.hero.distance_to(pt)<.272,"walk to "+str(pt))
func read(sec=3.14):
	if app.dialog.is_empty():check(false,"reading");return
	var n=app.dialog.size()
	for j in n:
		await rest(sec)
		press(KEY_E)
	check(app.dialog.is_empty(),"closing text")
func orbit(duration,amount,pitch=.0):
	press(KEY_F2)
	app.photo_hint=.0
	for i in roundi(rate*duration):
		var t=clampf(float(i)/maxf(1.,roundf(rate*duration)-1.),0.,1.)
		var w=sin(PI*t)
		app.yaw=amount*w*w
		app.bias_angle=pitch*w*w
		await tick()
	press(KEY_F2)
func sync_frame():
	if not monitor or dry:return
	for j in 5:await tick()
func run():
	Engine.max_fps=0
	if direct:RenderingServer.render_loop_enabled=false
	begun=Time.get_ticks_msec()
	app.story=app.Night.new()
	app.load_district(1,app.PORCH,0)
	app.startup=.0;app.cursor=Vector2.ZERO
	app.clock=3.97;app.entrance=.611
	app.interface.show();app.arrival=4.05
	note("porch")
	if probe:
		await rest(.82)
		await to_ground(-.221,-3.691,false)
		await rest(.33)
	else:
		await rest(2.39)
		await travel("guide")
		await read(3.55)
		await rest(.73)
		await travel("cabin0")
		check(app.roof==0,"keeper roof")
		await rest(1.62)
		await travel("baker0")
		await read(3.25)
		await rest(.34)
		await to_ground(-7.262,5.057)
		await rest(.41)
		await travel("to_lane",true)
		check(app.room==0,"lower street")
		await rest(.92)
		await to_ground(.147,4.79,false)
		await rest(.73)
		await to_ground(-4.72,1.94,true)
		await to_ground(-8.51,1.58,false)
		await rest(.45)
		await travel("westclock",true)
		await read(2.97)
		await rest(.633)
		await travel("to_hill",true)
		await rest(.676)
		await to_ground(.0,8.713)
		await rest(.684)
		await to_ground(.0,2.115)
		await rest(.42)
		await to_ground(.0,-6.517,false)
		await rest(.396)
		await orbit(3.69,.155,.045)
		await travel("enter_church")
		check(app.room==2,"doorway")
		await rest(.693)
		await to_ground(.0,11.511)
		await rest(1.366)
		await travel("votive",true)
		await read(2.927)
		await rest(.463)
		await to_ground(.0,11.637,true)
		await rest(.525)
		await to_ground(.0,1.426)
		await rest(.476)
		await travel("blue_flame")
		check(app.story.returned,"completed story")
		await read(3.163)
		await rest(1.046)
		press(KEY_H)
		await orbit(4.263,-.193,.027)
		await rest(1.06)
	note("finish")
	if raw:
		if not direct:RenderingServer.frame_post_draw.disconnect(output_frame)
		raw.close()
		check(absi(samples-frames)<=2,"RGB count")
	if direct:RenderingServer.render_loop_enabled=true
	print("REEL DONE frames=",frames," samples=",samples," seconds=",snappedf(float(frames)/rate,.001)," rescue=",rescued," fail=",fail," took_ms=",Time.get_ticks_msec()-begun)
	for j in 6:await get_tree().process_frame
	get_tree().quit(0 if fail==0 else 1)

