extends Node
var app
var failures=0
func _ready():call_deferred("run")
func run():
	Engine.max_fps=0
	var direct="--direct" in OS.get_cmdline_user_args()
	if direct:RenderingServer.render_loop_enabled=false
	app.startup=.0
	for room in [1,0,2,3]:
		app.load_district(room,app.START[room],3)
		app.roam_locked=true
		for j in 14:
			app.simulate(1./60.)
			if direct:RenderingServer.force_draw(false)
			else:await get_tree().process_frame
		var samples=[]
		var frames=88 if direct else 180
		var start=Time.get_ticks_usec()
		var last=start
		var draws=Engine.get_frames_drawn()
		for j in frames:
			var input=Vector2.UP if j<=100 else Vector2.DOWN
			app.simulate(1./60.,input,false)
			await get_tree().process_frame
			if direct and j%12==11:RenderingServer.force_sync()
			var t=Time.get_ticks_usec()
			samples.append(float(t-last)*.001);last=t
		var rendered=Engine.get_frames_drawn()-draws
		samples.sort()
		print("VIEW ",room," frames=",rendered," CPU+GPU median_ms=",snappedf(samples[frames/2],.01)," p95_ms=",snappedf(samples[floori(frames*.95)],.01)," mean_fps=",snappedf(frames*1000000./(last-start),.01)," draws=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," memory_mb=",snappedf(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)/1048576.,.1))
		if not direct and rendered<frames-3:failures+=1
	if direct:RenderingServer.render_loop_enabled=true
	print("BENCH DONE errors=",failures)
	get_tree().quit(0 if failures==0 else 1)
