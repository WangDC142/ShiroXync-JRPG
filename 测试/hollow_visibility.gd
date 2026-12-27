extends SceneTree
# A QA-only false-colour pass. It uses Luna's actual quad and alpha frame.
# Count pixels at each pose against a clear, same-projection calibration.
var dir=OS.get_environment("OUT_DIR")
var w
var j
var faults=0
var frame=0
var points=[]
var region
var sample_log
func _initialize():call_deferred("go")
func paint():
	# Draw each sampled pose even when the test window is minimised.
	await process_frame
	RenderingServer.force_draw(false,1./60.)
func gather():
	var legs=JSON.parse_string(FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://测试/hollow_legs.json")))
	for s in w.plan.spans:
		legs.append([[s[0],s[1],s[2]],[s[3],s[4],s[5]]])
	var distance=.79
	if OS.get_environment("STRIDE")!="":distance=OS.get_environment("STRIDE").to_float()
	for leg in legs:
		for k in range(leg.size()-1):
			var a=Vector3(leg[k][0],leg[k][2],leg[k][1])
			var b=Vector3(leg[k+1][0],leg[k+1][2],leg[k+1][1])
			var n=ceili(a.distance_to(b)/distance)
			for m in n:points.append(a.lerp(b,float(m)/n))
		points.append(Vector3(leg[-1][0],leg[-1][2],leg[-1][1]))
	for pos in [[44.,11.,56.],[44.,-2.1,56.],[48.5,8.9,66.7],[48.5,-1.3,66.7],[71.,6.5,51.65],[71.,-6.5,51.65],[63.,-7.15,15.],[108.,-9.5,76.]]:
		points.append(Vector3(pos[0],pos[1],pos[2]))
	points.append(Vector3(32.,14.67,34.57143))
	if OS.get_environment("EDGES")!="0":
		# Stand just beyond the centre and edges of each tall placement.
		for row in JSON.parse_string(FileAccess.get_file_as_string(w.terrain.VESTIGES)):
			if row[0] not in ["Monolith","Lantern","Beacon","Shard0","Shard1","Shard2","Reliquary","Lintel"]:continue
			for angle in [0.,1.12,2.18,3.14,4.25,5.28]:
				var q=Vector2(row[1],row[3])+Vector2(sin(angle),cos(angle))*(1.05*row[5]+.25)
				var floor_y=w.terrain.level_at(q,row[2])
				if absf(floor_y-row[2])<1.75 and w.terrain.free_at(q,floor_y):points.append(Vector3(q.x,floor_y,q.y))
	var raw=OS.get_environment("EXTRA")
	if not raw.is_empty():
		for row in JSON.parse_string(raw):points.append(Vector3(row[0],row[1],row[2]))
func count_ink(im):
	var cut=im.get_region(region)
	var pixels=cut.get_data()
	var count=0
	var channels=pixels.size()/(cut.get_width()*cut.get_height())
	for k in range(0,pixels.size(),channels):
		if pixels[k]>175 and pixels[k+1]<93 and pixels[k+2]>165:count+=1
	return count
func image_at(pos):
	j.hollow_y=pos.y
	j.foot=w.terrain.closest_safe(Vector2(pos.x,pos.z))
	w.player.position=w.terrain.location(j.foot)
	w._camera(.05,true)
	await paint()
	frame+=1
	return root.get_texture().get_image()
func go():
	j=root.get_node("Journey")
	if not j.allow_qa or not j.no_disk or dir.is_empty() or DisplayServer.get_name()=="headless":quit(45);return
	j.fresh=false
	j.change_area("hollow",true)
	w=load("res://voyage.tscn").instantiate()
	root.add_child(w)
	current_scene=w
	w.set_process(false)
	w.set_process_input(false)
	w.location_t=0.
	w.tips=0.
	w.fade=0.
	w.hud.visible=false
	w.player.face=0
	w.player.pose(Vector2.ZERO,0.,0.)
	var sh=Shader.new()
	sh.code="""shader_type spatial;
render_mode unshaded,cull_disabled,fog_disabled;
uniform sampler2D sheet: filter_nearest,repeat_disable;
uniform vec4 frame;
void fragment(){
	if(texture(sheet,frame.xy+frame.zw*UV).a<.44)discard;
	ALBEDO=vec3(1.,0.,1.);
}"""
	var mat=ShaderMaterial.new()
	mat.shader=sh
	for key in ["sheet","frame"]:mat.set_shader_parameter(key,w.player.ink.get_shader_parameter(key))
	w.player.figure.material_override=mat
	for k in 5:await paint()
	gather()
	sample_log=FileAccess.open(dir.path_join("sight.csv"),FileAccess.WRITE)
	sample_log.store_line("step,zoom,i,x,y,z,coverage,camera_mask,pixels")
	var deviations=0
	var start=Time.get_ticks_msec()
	var modes=[[0,1.],[20,1.],[10,1.29],[0,.77],[20,.77],[0,1.29]]
	if OS.get_environment("MODES")!="":modes=JSON.parse_string(OS.get_environment("MODES"))
	for mode in modes:
		j.pitch_step=int(mode[0])
		w.zoom=mode[1]
		var best=0
		var smallest=2.
		var bad=0
		var hidden=0
		var clear=0
		# Calibrate without rocks. Even a bridge landing may be occluded.
		var normal_mask=w.cam.cull_mask
		w.scenery.visible=false
		for ref in [Vector3(31.,12.,55.),Vector3(57.75,8.5,57.75),Vector3(40.,8.5,75.)]:
			var im=await image_at(ref)
			var center=w.weather.screen_point(w.player.position+Vector3.UP*.835)*Vector2(im.get_size())/root.get_visible_rect().size
			region=Rect2i(Vector2i(center)-Vector2i(54,82),Vector2i(108,164))
			best=max(best,count_ink(im))
		w.scenery.visible=true
		if best<90:printerr("CALIBRATION FAILED ",best);quit(3);return
		for i in points.size():
			var pos=points[i]
			var im=await image_at(pos)
			var ink=count_ink(im)
			var ratio=float(ink)/best
			smallest=min(smallest,ratio)
			var loc=w.player.position
			if Vector2(pos.x,pos.z).distance_to(j.foot)>.4:deviations+=1
			sample_log.store_line("%d,%.3f,%d,%.3f,%.3f,%.3f,%.4f,%.2f,%d"%[j.pitch_step,w.zoom,i,loc.x,loc.y,loc.z,ratio,w.cam.cull_mask,ink])
			if ink==0:hidden+=1
			if ratio>=.88:clear+=1
			if ratio<.88:
				bad+=1
				if bad<=5:print("LOW ",i," ",loc," ",ratio," mask=",w.cam.cull_mask)
				if bad<=2:im.save_png(dir.path_join("low_%d_%d.png"%[j.pitch_step,i]))
		print("SCAN ",mode," fully_hidden=",hidden," clear=",clear," points=",points.size()," best=",best," minimum=",smallest," low=",bad," seconds=",(Time.get_ticks_msec()-start)*.001)
		sample_log.flush()
		faults+=bad
		if clear==0 or not w.scenery.visible or w.cam.cull_mask!=normal_mask or w.weather.lane_view!=null:
			printerr("INVALID SCAN ",mode)
			quit(4)
			return
	print("END scan frames=",frame," low=",faults," relocated=",deviations)
	sample_log.close()
	w.music.stop_all()
	# The dummy audio thread still needs real time to release playing streams.
	var shutdown=Time.get_ticks_msec()
	while Time.get_ticks_msec()-shutdown<350:
		OS.delay_msec(8)
		await process_frame
	w.queue_free()
	for i in 16:
		OS.delay_msec(8)
		await process_frame
	# Preserve the original visibility threshold when running a strict check.
	# Occlusion surveys can also record the natural foreground as data.
	quit(1 if faults and not OS.get_cmdline_user_args().has("--measure-occlusion") else 0)

