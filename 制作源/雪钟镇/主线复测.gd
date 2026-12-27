extends SceneTree
var failures=[]
var j
var a
var n
func _initialize():call_deferred("run")
func check(ok,label):
	if not ok:failures.append(label)
	print("PASS " if ok else "FAIL ",label)
func scene():
	a=load("res://voyage.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	n=a.scenery.nav
func dispose():
	a.music.stop_all()
	# Let the mixer release its streams before tearing down this test scene.
	await create_timer(.18,true,false,true).timeout
	a.queue_free()
	a=null
	n=null
	for k in 4:await process_frame
func run():
	j=root.get_node("Journey")
	check(j.no_disk,"隔离存档")
	j.change_area("mist",true)
	check(j.change_area("snow") and j.foot==Vector2(9.5,59),"雾松林道进入雪钟镇")
	scene()
	check(a.actors.size()==6 and a.weather.chests.size()==2,"居民和宝箱")
	for i in n.lots.size():
		n.visit(i)
		a.scenery._sync()
		j.foot=n.flat(n.p)
		a.player.position=n.p
		a.near=a._nearest()
		if a.near.get("id","")!="snow_door":
			for k in 7:a.move_actor(Vector2.UP,false,.01667)
			print("APPROACH ",i+1," ",n.flat(n.p-n.gate(i)).length())
		check(a.near.get("id","")=="snow_door","门牌 "+str(i+1))
		if a.near.get("id","")=="snow_door":a.speak(a.near.id)
		for k in 125:a.move_actor(Vector2.ZERO,false,.01667)
		check(n.inside==i,"进屋 "+str(i+1))
		if a.near.get("id","")=="snow_door":a.speak(a.near.id)
		for k in 125:a.move_actor(Vector2.ZERO,false,.01667)
		check(n.inside==-1,"出屋 "+str(i+1))
	for i in [1,4]:
		n.inside=i
		n.floor_index=0
		n.p=n.stair_end(false)
		for f in [1,0]:
			a.speak("snow_stair")
			for k in 350:a.move_actor(Vector2.ZERO,false,.01667)
			check(n.floor_index==f and not n.moving,"楼梯 "+str(i)+" 层 "+str(f))
	n.locate(0)
	for key in [0,10,20]:
		j.pitch_step=key
		var span=a.walk_pitch()
		check(is_equal_approx(span,12.+key*.625),"俯角 "+str(span))
	j.foot=n.flat(n.p)
	a.player.position=n.p
	a.zoom=.82
	a._camera(0.,true)
	check(is_equal_approx(a.camera_distance,25.8) and is_equal_approx(a.zoom,.82),"玩家镜头")
	n.reset(Vector3(10,3.6,62.96))
	j.foot=n.flat(n.p)
	a.player.position=n.p
	for k in 10:a.move_actor(Vector2.DOWN,false,.01667)
	check(a._change_pending=="route_mist","南口自动触发")
	await dispose()
	check(j.change_area("mist"),"原路回到雾松林道")
	check(j.change_area("snow",true) and j.foot==Vector2(6,14.8),"快捷传送落点")
	scene()
	check(n.p.distance_to(Vector3(6,3.6,14.8))<.1,"钟庭实际落点")
	await dispose()
	print("FAILURES ",failures)
	quit(failures.size())


