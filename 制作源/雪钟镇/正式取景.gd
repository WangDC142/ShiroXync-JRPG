extends SceneTree
var a
var n
var j
var out
func _initialize():call_deferred("run")
func shot(label):
	j.foot=n.flat(n.p)
	a.scenery._sync()
	a.player.position=n.p+Vector3.UP*.024
	a._camera(0.,true)
	a.near=a._nearest()
	a.hud.queue_redraw()
	for k in 5:await RenderingServer.frame_post_draw
	print("SHOT ",label," at ",n.p," cam=",a.camera_distance," pitch=",a.walk_pitch()," ",root.get_texture().get_image().save_png(out+"/"+label+".png"))
func run():
	out=OS.get_cmdline_user_args()[-1]
	j=root.get_node("Journey")
	j.change_area("snow",true)
	a=load("res://voyage.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.hud.visible=false
	n=a.scenery.nav
	print("START ",a.plan.key," ",n.lots.size()," ",a.actors.size())
	for i in [0,3,4,7,8,9,10,1,2,5,6,11]:
		n.locate(i)
		await shot("%02d_"%i+n.plan.stops[i][0])
	for i in [1,4,0,3,2]:
		n.visit(i)
		n.cross_gate()
		for t in 130:a.scenery.travel(Vector2.ZERO,.01667)
		print("ENTER ",i," ",n.inside)
		await shot("室内"+str(i))
		if i in [1,4]:
			n.p=n.stair_end(false)
			n.begin_stairs()
			for t in 340:a.scenery.travel(Vector2.ZERO,.01667)
			await shot("二楼"+str(i))
	n.locate(0)
	a.weather.night_goal=1.
	a.weather.step(3.,n.p,25.8)
	await shot("钟庭夜色")
	a.weather.night_goal=0.
	a.weather.step(3.,n.p,25.8)
	a.hud.visible=true
	a.location_t=2.4
	await shot("初到钟庭")
	a.open_map()
	await shot("区域图")
	a.music.stop_all()
	a.queue_free()
	a=null
	n=null
	for k in 5:await process_frame
	quit()


