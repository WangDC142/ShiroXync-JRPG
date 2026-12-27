extends SceneTree
## QA-only production camera and actor pass. No player save or game resource is written.
var j
var a
var n
var rig
var out
var checks=0
var failed=[]
var image_count=0
var rows=[]
var region:Rect2i
var pixel_log
func _initialize():call_deferred("run")
func check(value,text):
	checks+=1
	if not value:
		failed.append(text)
		printerr("FAIL ",text)
func assemble(zone):
	j.change_area(zone,true)
	a=load("res://voyage.tscn").instantiate()
	root.add_child(a)
	a.set_process(false)
	a.set_process_input(false)
	a.hud.visible=false
	rig=a.weather
	check(rig.lane_cam!=null and not rig.terrain_lane and rig.lane_cam.cull_mask==262147,zone+" 建筑透视镜头")
	check(rig.lens.shader.resource_path=="res://特效/环境特效/lens.gdshader" and is_equal_approx(rig.environment.get("cutaway_radius",rig.LANE_RADIUS),4.45625),zone+" 共享景深和遮挡半径")
	for lite in [false,true]:
		rig.set_quality(lite)
		for q in [0.,.75,1.,1.25]:
			rig.focus_ratio=q
			a._camera(.05,true)
			check(is_equal_approx(rig.lens.get_shader_parameter("focus_strength"),q*(.83 if lite else 1.)),zone+" 景深 "+str([q,lite]))
	rig.set_quality(false)
	rig.focus_ratio=1.
func dispose():
	a.music.stop_all()
	a.queue_free()
	a=null
	n=null
	rig=null
	for k in 8:await process_frame
func place(pt,room=-1,floor_id=0):
	if room!=n.inside or floor_id!=n.floor_index:
		n.inside=room
		n.floor_index=floor_id
		n.changed=true
	n.p=pt
	j.foot=n.flat(n.p)
	a.scenery._sync()
	a.player.position=pt+Vector3.UP*.024
	n.update(.0,true)
func settle():
	for k in 8:a._camera(.05,true)
func mark_actor():
	# Preserve all projection, alpha and depth behaviour, changing only the final ink.
	var shader=Shader.new()
	var src=a.player.ink.shader.code
	var original="ALBEDO=mix(c*pigment,haze,fog);"
	check(original in src,"角色标记入口")
	shader.code=src.replace(original,"ALBEDO=vec3(1.,0.,1.);")
	var mat=a.player.ink.duplicate()
	mat.shader=shader
	for key in ["sheet","frame","direction","npc"]:mat.set_shader_parameter(key,a.player.ink.get_shader_parameter(key))
	a.player.figure.material_override=mat
func count_actor(im):
	var center=rig.screen_point(a.player.position+Vector3.UP*.835)*Vector2(im.get_size())/root.get_visible_rect().size
	region=Rect2i(Vector2i(center)-Vector2i(40,56),Vector2i(80,112))
	var cut=im.get_region(region)
	var data=cut.get_data()
	var stride=data.size()/(cut.get_width()*cut.get_height())
	var count=0
	for i in range(0,data.size(),stride):
		if data[i]>175 and data[i+1]<100 and data[i+2]>165:count+=1
	return count
func rear(l):
	var base=l.org+Vector3(0,-.304,l.slabs[0][1])
	if int(l.building)==6:base.z=l.org.z-15.1
	for dz in [1.85,1.15,.7,2.4,3.]:
		for dx in [0.,1.,-1.,2.,-2.,3.,-3.]:
			var q=base+Vector3(dx,0.,-dz)
			var y=n.sample(n.flat(q),base.y)
			if absf(y-base.y)<.55:return Vector3(q.x,y,q.z)
	return Vector3.INF
func gather():
	for i in n.lots.size():
		var l=n.lots[i]
		var pt=rear(l)
		check(pt.is_finite(),"后街落脚点 "+l.id)
		if not pt.is_finite():continue
		rows.append([l.id,pt,-1,0])
		place(pt)
		settle()
		var first=a.scenery.art.simplified[i]
		var total=0
		var wrong=0
		check(rig.lane_parts.has(first) and is_equal_approx(rig.lane_blend,1.),l.id+" 背面触发")
		for mesh in rig.building_assemblies[first]:
			for k in mesh.mesh.get_surface_count():
				total+=1
				var mat=mesh.get_active_material(k)
				if not mat is ShaderMaterial or not mat.get_shader_parameter("lane_occluder") or not mat.get_shader_parameter("whole_building"):wrong+=1
		check(wrong==0,l.id+" 全部内外壳与独立件 "+str(wrong))
		for other in a.scenery.art.simplified:
			if rig.lane_parts.has(other):continue
			check(not other.get_active_material(0).get_shader_parameter("lane_occluder"),l.id+" 相邻同户型隔离")
		print("HOUSE ",l.id," ",l.title," ",pt," nodes=",rig.building_assemblies[first].size()," surfaces=",total," wrong=",wrong)
	for pt in [Vector3(-10.68,.66,6.2),Vector3(-10.68,.66,8.4),Vector3(14.75,3.6,8.4),Vector3(19.15,3.6,-8.8),Vector3(32.6,3.6,9.7),Vector3(-32.45,6.4,-31.5),Vector3(6,3.6,14.8)]:rows.append(["特写",pt,-1,0])
	for i in [1,4,0,3,2,5,6]:
		var lot=n.lots[i]
		for path in lot.model.passages:
			var z=int(path.floor)
			for xy in [path.points[-1],path.points[path.points.size()/2]]:
				var pt=lot.org+Vector3(xy[0],3.74*z,xy[1])
				if n.clear(i,z,n.flat(pt)):rows.append(["室内"+lot.id,pt,i,z])
		if lot.stair.is_empty():continue
		n.inside=i
		n.floor_index=0
		n.p=n.stair_end(false)
		n.begin_stairs()
		var tick=0
		while n.moving and tick<420:
			n.advance(.0166667)
			if tick%24==0:rows.append(["楼梯"+lot.id,n.p,i,n.floor_index])
			tick+=1
	for route in n.plan.routes:
		var h=3.6
		for i in range(1,route[1].size()):
			var first=route[1][i-1]
			var last=route[1][i]
			var start=Vector2(first[0],first[1])
			var end=Vector2(last[0],last[1])
			var steps=maxi(1,ceili(start.distance_to(end)/.17))
			for k in steps+1:
				var q=start.lerp(end,float(k)/steps)
				var y=n.sample(q,h)
				if y<-.5:continue
				h=y
				if k%13==0:rows.append(["路线",Vector3(q.x,h,q.y),-1,0])
func run():
	out=OS.get_cmdline_user_args()[-1]
	j=root.get_node("Journey")
	if not j.no_disk or DisplayServer.get_name()=="headless":quit(2);return
	for zone in ["lake","chimes"]:
		assemble(zone)
		check(rig.building_parts.size()>0 and rig.building_assemblies.is_empty(),"镜湖乡常规建筑 "+zone)
		print("REF ",zone," ",rig.building_parts.size()," buildings, focus=",rig.focus_ratio)
		await RenderingServer.frame_post_draw
		await dispose()
	assemble("snow")
	n=a.scenery.nav
	check(n.lots.size()==14 and rig.building_assemblies.size()>=14,"14 栋")
	var clear=Vector3(6.,3.6,14.8)
	place(clear)
	settle()
	check(rig.lane_parts.is_empty() and rig.lens.get_shader_parameter("lane_depth")<0.,"开阔钟庭")
	place(Vector3(14.75,3.6,8.4))
	a._camera(.05,true)
	check(is_equal_approx(rig.lane_blend,.05/.22),"淡入时间")
	settle()
	place(clear)
	a._camera(.05,true)
	check(is_equal_approx(rig.lane_blend,1.),"遮挡防抖")
	a._camera(.05,true)
	check(is_equal_approx(rig.lane_blend,1.-.05/.28),"淡出时间")
	place(Vector3(14.75,3.6,8.4))
	a._camera(.05,true)
	check(is_equal_approx(rig.lane_blend,1.),"反向连续")
	gather()
	place(clear)
	settle()
	check(a.scenery.art.active_groups.is_empty() and rig.lane_parts.is_empty(),"离开后完整恢复")
	mark_actor()
	pixel_log=FileAccess.open(out.path_join("可见率.csv"),FileAccess.WRITE)
	pixel_log.store_line("pitch,zoom,label,x,y,z,room,floor,groups,pixels,ratio")
	for mode in [[20,1.],[0,.77],[10,1.29],[20,.77],[0,1.29],[10,1.]]:
		j.pitch_step=mode[0]
		a.zoom=mode[1]
		place(clear)
		settle()
		for k in 3:await RenderingServer.frame_post_draw
		var ref=count_actor(root.get_texture().get_image())
		check(ref>160,"校准 "+str(ref))
		if ref<160:break
		var minimum=1.
		var below=0
		var low_homes=0
		for row in rows:
			place(row[1],row[2],row[3])
			settle()
			await RenderingServer.frame_post_draw
			var img=root.get_texture().get_image()
			var pixels=count_actor(img)
			var ratio=float(pixels)/ref
			minimum=minf(minimum,ratio)
			image_count+=1
			pixel_log.store_line("%.2f,%.2f,%s,%.2f,%.2f,%.2f,%d,%d,%d,%d,%.4f"%[a.walk_pitch(),a.zoom,row[0],n.p.x,n.p.y,n.p.z,n.inside,n.floor_index,rig.lane_parts.size(),pixels,ratio])
			if ratio<.88:
				below+=1
				if row[0]!="路线":low_homes+=1
				if below<=13:img.save_png(out.path_join("低可见%d_%d.png"%[mode[0],below]))
				if below<=24:print("LOW ",mode," ",row," ",ratio," groups ",rig.lane_parts.size())
		print("SCAN ",mode," sample=",rows.size()," ref=",ref," min=",minimum," low=",below," lowBuildings=",low_homes)
		check(below==0,"可见性 "+str(mode)+" "+str(below))
		pixel_log.flush()
	pixel_log.close()
	await dispose()
	print("END checks=",checks," samples=",image_count," failures=",failed)
	quit(1 if not failed.is_empty() else 0)
