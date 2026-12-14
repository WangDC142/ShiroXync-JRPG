extends Node
var app
var f
var out=""
var failed=0
var checks=0
var args=[]
func _ready():call_deferred("run")
func check(ok,why):
	checks+=1
	if not ok:
		if failed<12:printerr("SET FAIL ",why)
		failed+=1
func take(tag):
	if "--logic" in args:return
	app.intro=0.
	app.ui.queue_redraw()
	for j in 3:await get_tree().process_frame
	RenderingServer.force_draw(false)
	var shot=get_viewport().get_texture().get_image()
	check(shot.save_png(out.path_join(tag+".png"))==OK,"capture "+tag)
func inspect(at,zoom=.9):
	f.scene.inspecting=true;f.scene.zoom_factor=zoom;f.scene.inspection_target=at
	f.scene.settle=true
	for j in 4:f.scene.update_scene(.034,f)
func run():
	args=OS.get_cmdline_user_args()
	var ids=range(10)
	for arg in args:
		if arg.begins_with("--out="):out=arg.substr(6)
		if arg.begins_with("--areas="):
			ids=[]
			for k in arg.substr(8).split(","):ids.append(int(k))
	if out=="":out=ProjectSettings.globalize_path("user://sets_qa")
	DirAccess.make_dir_recursive_absolute(out)
	app.set_process(false);app.set_process_input(false)
	app.intro=0.
	f=app.field
	f.start(true)
	f.book.d.step=11
	var positions=[
		[Vector2(824,562),Vector2(796,331),Vector2(1338,465),Vector2(283,582)],
		[Vector2(826,583),Vector2(1013,336),Vector2(1471,540),Vector2(392,576)],
		[Vector2(694,704),Vector2(751,287),Vector2(1281,488),Vector2(342,549)],
		[Vector2(502,574),Vector2(810,329),Vector2(1296,404),Vector2(719,704)],
		[Vector2(787,545),Vector2(777,282),Vector2(1358,335),Vector2(650,803)],
		[Vector2(794,642),Vector2(798,315),Vector2(1245,454),Vector2(342,449)],
		[Vector2(790,701),Vector2(784,329),Vector2(1292,464),Vector2(239,415)],
		[Vector2(757,670),Vector2(796,317),Vector2(1279,487),Vector2(454,592)],
		[Vector2(741,535),Vector2(793,300),Vector2(1221,435),Vector2(388,502)],
		[Vector2(783,563),Vector2(802,268),Vector2(1246,523),Vector2(342,545)]]
	for i in ids:
		app.ui.show()
		f.scene.inspecting=false;f.scene.zoom_factor=1.
		f.travel(i,f.Atlas.HOMES[i],false)
		f.spawn_time=0.;f.busy=0.;f.tip_left=0.
		var stage=f.scene
		stage.settle=true
		for j in 12:stage.update_scene(.026,f)
		var geo=stage.architecture
		# A mesh from an earlier build may still load but bind the old texture
		# names. Reject untextured ground before emitting map previews.
		var floors=0;var modules=0
		for mat in stage.materials:
			if mat.shader==stage.DISTRICT:
				floors+=1
				for key in ["paving","facades"]:
					check(mat.get_shader_parameter(key) is Texture2D,"ground atlas "+str(i)+" "+key)
			elif mat.shader==preload("res://shaders/module.gdshader"):
				modules+=1
				for key in ["tiles","leaves","frontages"]:
					check(mat.get_shader_parameter(key) is Texture2D,"prop atlas "+str(i)+" "+key)
		check(floors>0 and modules>0,"district has both material families "+str(i))
		print("DISTRICT ",i," nodes=",geo.get_child_count()," tris=",geo.get_meta("triangles")," anim=",stage.animated.size())
		if "--states" in args:
			states(i)
			continue
		if "--audit" in args:
			await audit(i)
			continue
		await take("play"+str(i))
		app.ui.hide()
		var diff=0.;var target=0.
		for j in 4:
			inspect(positions[i][j],.88 if j!=1 else .99)
			if "--brief" not in args or j==1:await take("angle"+str(i)+"_"+str(j))
			for o in f.atlas.objects+f.atlas.mobs:
				var pos=o.pos
				var xy=stage.screen(pos)
				var actual=stage.camera.unproject_position(stage.world(pos))
				var inverse=stage.point(xy)
				diff=maxf(diff,actual.distance_to(xy))
				target=maxf(target,inverse.distance_to(pos))
		print("  projection max error=",diff," inverse=",target)
		if "--logic" not in args:check(diff<.4,"camera projection "+str(i)+" "+str(diff))
		check(target<.4,"inverse "+str(i)+" "+str(target))
		if "--survey" in args:
			inspect(f.atlas.bounds*.5,.96)
			for ob in stage.holder.get_children():
				if ob!=geo:ob.hide()
			for ob in stage.holder.get_children():
				if ob!=geo:check(not ob.visible,"actor left in survey")
			var view=stage.get_viewport()
			stage.view_width=maxf(f.atlas.bounds.x,f.atlas.bounds.y*16./9.)
			stage.lens.camera_to(stage.camera,f.atlas.bounds*.5,stage.view_width)
			for k in 3:await get_tree().process_frame
			RenderingServer.force_draw(false)
			var im=view.get_texture().get_image()
			var dim=(f.atlas.bounds*im.get_width()/stage.view_width).round()
			var rect=Rect2i((Vector2(im.get_size())-dim)*.5,dim)
			var inset=im.get_region(rect)
			inset.resize(int(f.atlas.bounds.x),int(f.atlas.bounds.y),Image.INTERPOLATE_LANCZOS)
			inset.save_png(out.path_join(f.Atlas.FILES[i]+".png"))
	print("SETS DONE checks=",checks," failed=",failed)
	app.sound.stop_all()
	for k in 8:await get_tree().process_frame
	get_tree().quit(int(failed>0))


func audit(i):
	app.ui.hide()
	var stage=f.scene
	var viewport=get_viewport()
	var extreme={"w":[INF,null],"e":[INF,null],"n":[INF,null],"s":[INF,null]}
	var valid=0;var errors=0
	var worst=0.;var miss_pos=Vector2.ZERO
	for factor in [.76,1.,1.27]:
		stage.zoom_factor=factor
		stage.inspecting=false
		for y in range(11,int(f.atlas.bounds.y)-6,16):
			for x in range(8,int(f.atlas.bounds.x)-7,16):
				var q=Vector2(x,y)
				if not f.atlas.corridor(q,1.):continue
				stage.settle=true
				stage._follow(0.,q,Vector2.ZERO)
				var seen=stage.screen(q)
				valid+=1
				if seen.x<89. or seen.x>1512. or seen.y>767. or seen.y<stage.screen_size(f.Atlas.SCALE[i])+27.:errors+=1
				var inv=stage.point(seen).distance_to(q)
				if inv>worst:worst=inv;miss_pos=q
				if x<extreme.w[0]:extreme.w=[x,q]
				if -x<extreme.e[0]:extreme.e=[-x,q]
				if y<extreme.n[0]:extreme.n=[y,q]
				if -y<extreme.s[0]:extreme.s=[-y,q]
	print("SENSOR ",i," poses=",valid," out=",errors," inverse=",worst," at ",miss_pos)
	check(errors==0,"clipped actor "+str(i))
	check(worst<.4,"mouse terrain "+str(i))
	var tests=[]
	for k in extreme:tests.append([k,extreme[k][1],.84,false])
	if "--points" in args:
		for o in f.atlas.objects+f.atlas.mobs:tests.append([o.id,o.pos,.82,false])
	if "--extremes" in args:
		for xy in [Vector2.ZERO,Vector2(f.atlas.bounds.x,0.),Vector2(0.,f.atlas.bounds.y),f.atlas.bounds]:
			tests.append(["f"+str(tests.size()),xy,.59,true])
			tests.append(["far"+str(tests.size()),xy,1.27,true])
	if "--logic" in args:return
	viewport.transparent_bg=true
	var missing=0;var label=""
	for item in tests:
		f.book.d.pos=item[1]
		f._reset_follow()
		stage.zoom_factor=item[2]
		stage.inspection_target=item[1]
		stage.inspecting=item[3]
		stage.settle=true
		for k in 3:stage.update_scene(.13,f)
		for k in 2:await get_tree().process_frame
		RenderingServer.force_draw(false)
		var im=viewport.get_texture().get_image()
		var pixels=im.get_data()
		var w=im.get_width();var h=im.get_height()
		var bad=0
		if im.get_format()==Image.FORMAT_RGBA8:
			for y in range(1,h,7):
				for x in range(1,w,7):
					if pixels[(y*w+x)*4+3]<249:bad+=1
		else:check(false,"no alpha")
		var tag=str(i)+"_"+item[0]
		if bad>missing:missing=bad;label=tag
		if bad>0 or "--save-views" in args:
			im.save_png(out.path_join(tag+".png"))
		if bad>0:print("  OPEN ",tag," ",bad)
		check(bad==0,"background gap "+tag+" "+str(bad))
	viewport.transparent_bg=false
	print("COVERAGE ",i," views=",tests.size()," worst=",missing," ",label)


func states(i):
	var stage=f.scene
	var d=f.book.d
	var stock=d.flags.duplicate(true)
	var home=d.pos
	var tally={}
	var moving=0
	var previous={}
	for item in stage.animated:
		var kind=item[1][0]
		tally[kind]=1+tally.get(kind,0)
		previous[item[0]]=item[0].transform
		check(item[0].is_inside_tree() and item[0].mesh!=null,"detached animated object")
	stage.update_scene(.419,f)
	for item in stage.animated:
		var mesh=item[0]
		var spec=item[1]
		if spec[0] in ["rotate_x","rotate_y","rotate_z","float","travel","sway"]:
			check(not previous[mesh].is_equal_approx(mesh.transform),"motion "+str(i)+" "+str(mesh.name))
			moving+=1
	for item in stage.animated:
		var mesh=item[0]
		var spec=item[1]
		var context=str(i)+" "+str(mesh.name)
		d.flags=stock.duplicate(true)
		match spec[0]:
			"signal","stop":
				d.flags.erase(spec[1])
				stage._district_frame(.1,d,f)
				var start=mesh.visible
				check(start==(true if spec[0]=="stop" else not spec[2]),"initial signal "+context)
				f.book.mark(spec[1])
				stage._district_frame(.1,d,f)
				check(start!=mesh.visible,"signal on "+context)
				d.flags.erase(spec[1])
				stage._district_frame(.1,d,f)
				check(start==mesh.visible,"signal off "+context)
			"circuit":
				for id in spec[1]:d.flags.erase(id)
				for j in range(spec[1].size()+1):
					if j>0:f.book.mark(spec[1][j-1])
					stage._district_frame(.1,d,f)
					check(mesh.visible==((j==spec[1].size())==spec[2]),"circuit "+context+" stage "+str(j))
				d.flags.erase(spec[1][0])
				stage._district_frame(.1,d,f)
				check(mesh.visible!=spec[2],"circuit reset "+context)
			"door","curtain":
				var target=Vector2(spec[1],spec[2])
				d.pos=target+Vector2(232.,0.)
				stage._district_frame(.8,d,f)
				var rest=mesh.transform
				d.pos=target
				stage._district_frame(.125,d,f)
				var middle=mesh.transform
				stage._district_frame(.8,d,f)
				check(not rest.is_equal_approx(mesh.transform),"proximity "+context)
				if spec[0]=="door":
					check(not middle.is_equal_approx(rest) and not middle.is_equal_approx(mesh.transform),"interpolate "+context)
					check(is_equal_approx(mesh.position.x,item[2].x+spec[3]*spec[4]),"full aperture "+context)
				d.pos=target+Vector2(232.,0.)
				stage._district_frame(.8,d,f)
				check(rest.is_equal_approx(mesh.transform),"closes "+context)
			"rotate_x","rotate_y","rotate_z","float","travel","sway":pass
			_:check(false,"unknown channel "+context)
	d.pos=home;d.flags=stock
	stage._district_frame(.33,d,f)
	check(not tally.is_empty(),"no live geometry "+str(i))
	print("STATES ",i," animated=",moving," channels=",tally)
