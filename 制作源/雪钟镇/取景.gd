extends SceneTree
var game
var out
func _initialize():call_deferred("run")
func shot(key):
	game.snap()
	for t in 5:await RenderingServer.frame_post_draw
	var pic=root.get_texture().get_image()
	print("SHOT ",key,"  ",pic.save_png(out+"/"+key+".png")," at ",game.nav.p," draw calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
func point(x,y,z):
	game.nav.reset(Vector3(x,y,z))
	game.overview=false
	game.layer=0
func inside(i,f,x,z):
	game.visit(i)
	game.nav.p=game.nav.lots[i].org+Vector3(x,3.74*f,z)
	game.nav.inside=i
	game.nav.floor_index=f
func run():
	out=OS.get_cmdline_user_args()[-1]
	game=load("res://地图/雪钟镇/永冬山城/雪钟镇.tscn").instantiate()
	root.add_child(game)
	game.test=true
	for k in 9:await RenderingServer.frame_post_draw
	print("MATERIAL KEYS ",str(game.art.materials.keys()).left(320))
	for i in game.nav.lots.size():
		var l=game.nav.lots[i]
		print(l.title," lanes ",game.art.world_rows[i].size())
	await shot("01_春祭钟庭")
	game.hud.visible=false
	game.toggle_panorama()
	for i in 7:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/00_永冬山城.png")
	game.lights(true)
	for i in 5:await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(out+"/22_谷地入夜.png")
	game.lights(false)
	game.toggle_panorama()
	game.hud.visible=true
	game.toggle_map()
	await shot("02_全镇导览")
	game.hud.visible=false
	await shot("03_雪谷鸟瞰")
	game.layer=1
	await shot("04_首层剖面")
	game.layer=2
	await shot("05_地形桥阶")
	game.toggle_map()
	for i in [1,2,3,4,5,6,7,8,9,10,11]:
		game.locate(i)
		await shot("%02d_"%(i+5)+str(game.nav.plan.stops[i][0]))
	inside(0,0,0,7.)
	await shot("17_教堂中殿")
	inside(3,0,0,2.)
	await shot("18_玻璃暖棚")
	inside(1,0,-1.26,1.1)
	await shot("19_旅舍前厅")
	inside(1,1,-1.7,1.5)
	await shot("20_旅舍二层")
	game.start()
	game.lights(true)
	await shot("21_钟庭入夜")
	game.lights(false)
	game.dof=false
	game.fixed_scale=true
	game.snowing=false
	for a in [15.,20.,35.]:
		game.pitch=a
		for k in [[6.,3.6,23.7],[6.,3.6,3.16],[-10.68,.66,8.4],[-24.,3.6,2.49]]:
			point(k[0],k[1],k[2])
			await shot("A%d_%d_%d"%[int(a),int(k[0]),int(k[2])])
	quit()
