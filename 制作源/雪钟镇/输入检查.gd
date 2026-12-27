extends SceneTree
var scene
var res=[]
func _initialize():call_deferred("run")
func tap(k):
	var ev=InputEventKey.new()
	ev.keycode=k
	ev.pressed=true
	scene._unhandled_input(ev)
func must(ok,name):
	print("PASS " if ok else "FAIL ",name)
	if not ok:res.append(name)
func run():
	scene=load("res://地图/雪钟镇/永冬山城/雪钟镇.tscn").instantiate()
	root.add_child(scene)
	for f in 5:await RenderingServer.frame_post_draw
	tap(KEY_C)
	must(scene.panorama,"远眺")
	tap(KEY_C)
	tap(KEY_T)
	must(scene.art.night,"入夜")
	tap(KEY_T)
	tap(KEY_F4)
	must(scene.fixed_scale,"固定比例")
	tap(KEY_TAB)
	await RenderingServer.frame_post_draw
	must(scene.overview and scene.hud.hit(Vector2(1324.,164.))==0,"打开地图与首条名录")
	for i in 3:
		tap(KEY_H)
		await RenderingServer.frame_post_draw
		must(scene.layer==(i+1)%3,"切换显示 "+str(i))
	for j in 14:
		var l=scene.nav.lots[j]
		var t=scene.hud.hit(Vector2(1333.,163.+j*40.1))
		must(t==j,"门牌 "+l.title)
		var pt=scene.lens.unproject_position(scene.nav.gate(j,.73)+Vector3.UP*1.2)
		must(scene.hud.hit(pt-Vector2(0,23))==j,"地图标记 "+l.title)
	tap(KEY_TAB)
	for key in range(KEY_1,KEY_9+1):
		tap(key)
		must(scene.nav.p.distance_to(Vector3(scene.nav.plan.stops[key-KEY_1][1],scene.nav.plan.stops[key-KEY_1][2],scene.nav.plan.stops[key-KEY_1][3]))<.53,"数字定位 "+str(key-KEY_0))
	tap(KEY_0)
	must(scene.action_label()=="敲响报时钟","教堂钟庭")
	tap(KEY_E)
	must(scene.nav.rings==1,"敲钟")
	tap(KEY_R)
	must(not scene.overview and scene.nav.inside==-1,"复位")
	print("FINAL INPUT ",res.size())
	quit(0 if res.is_empty() else 1)
