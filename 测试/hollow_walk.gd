extends SceneTree
## Traverse the two road levels, each vault and underpass, and the six spurs.
## Save checks always use a private path in OUT_DIR and never change player data.
const SOUTH=[[60,99.5],[60,97],[56,92],[54,87],[56,83],[61,79]]
const WEST=[[61,79],[53,79],[51,79],[43.5,76],[40,75],[35,75],[30,69],[28,61],[31,55],[35.4,55.25],[53.65,56.75],[57.75,57.75],[60.9,56.2],[78.55,48.15],[81,47],[77,39],[72,35],[69,34.5],[61,34]]
const EAST=[[61,79],[68,78],[77,73],[85,74],[92,69],[94,61],[85,60],[77,59],[71,53],[67,46],[61,43],[60,38],[61,34]]
const NORTH=[[61,34],[61.5,32],[61.5,26],[63,22]]
const LINKS=[
	[[40,75],[39.2,73.6],[55.8,60.7],[57.75,57.75]],
	[[77,73],[70,69],[63,68],[55,69],[49,67],[44,62],[44,55],[44,48],[48,43],[54,41],[61,43]],
	[[94,61],[99,54],[101,47],[96,40],[89,37],[86,41],[81,47]]
]
const SPURS=[
	[[30,69],[24,71],[21,77],[16,81]],
	[[31,55],[31,51],[26,48],[24,41],[29,35],[36,34],[40,29],[39,25]],
	[[44,48],[39,45],[36,42.4]],
	[[94,61],[95,64.75],[100,65],[106,69],[108,76]],
	[[96,40],[103,35],[108,29],[105,24]],
	[[77,59],[76,64],[80,64.85]]
]
const CROSSINGS=[Vector2(44,56),Vector2(71,51.65),Vector2(48.5,66.7)]
var j
var w
var out
var checks=0
var faults=0
var steps=0
var longest_step=0.
var rendered=false
var arch_frames=0
var max_drift=0.
var max_fov_error=0.
var film
var shots=0
var seen_levels={}
var peak=-100.
var bottom=100.

func _initialize():call_deferred("go")
func check(ok,msg):
	checks+=1
	if not ok:
		faults+=1
		printerr("FAULT ",msg)
	return ok
func key(code):
	w.input_lock=0.
	var e=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	w._input(e)
func still(name):
	if not rendered:return
	w.hud.queue_redraw()
	for i in 5:await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(out.path_join(name+".png"))==OK,"save "+name)
func reload_scene(zone):
	var old=w.get_instance_id()
	for i in 10:
		if w._returning:break
		w._process(.06)
	for i in 5:await process_frame
	w=current_scene
	if not check(w!=null and w.get_instance_id()!=old and j.area==zone,"reload "+zone):return false
	w.set_process(false)
	w.fade=0.
	w.input_lock=0.
	return true
func place(pos):
	j.foot=pos
	w.velocity=Vector2.ZERO
	w.player.position=w.terrain.location(pos)
	w.near=w._nearest()
	w._camera(.0,true)

func traverse(route,reverse=false):
	var points=route.duplicate()
	if reverse:points.reverse()
	var good=true
	for row in points:
		var target=Vector2(row[0],row[1])
		var budget=ceili(j.foot.distance_to(target)*16)+45
		while j.foot.distance_to(target)>.115 and budget>0:
			budget-=1
			var v=target-j.foot
			var was=w.player.position
			var dt=1./40.
			var axis=Vector2(v.x,v.y/1.136).normalized()
			w.move_actor(axis,true,dt)
			w._camera(dt)
			steps+=1
			max_drift=maxf(max_drift,absf(w.camera_distance-25.8))
			max_fov_error=maxf(max_fov_error,absf(w.cam.fov-28.))
			longest_step=maxf(longest_step,absf(w.player.position.y-was.y))
			var y=w.player.position.y-.024
			var low=w.terrain.lower(j.foot)
			var high=w.terrain.upper(j.foot)
			peak=maxf(peak,y)
			bottom=minf(bottom,y)
			if not is_finite(y) or minf(absf(y-low),absf(y-high))>.003 or absf(y-j.hollow_y)>.003 or absf(was.y-w.player.position.y)>.235 or w.transitioning:
				check(false,"unsafe step at %s, %s to %s, beds %s / %s"%[j.foot,was.y,y,low,high])
				return false
			if high!=w.terrain.VOID and low!=w.terrain.VOID and high-low>6.:
				for i in CROSSINGS.size():
					if j.foot.distance_to(CROSSINGS[i])<2.3:
						seen_levels[str(i)+w.terrain.crossing_label(j.foot)]=true
			if rendered and high!=w.terrain.VOID and high-y>6. and w.weather.lane_view==null and not w.weather.terrain_lane and w.cam.cull_mask==15:
				arch_frames+=1
			if rendered and shots<4 and j.pitch_step==0 and not reverse and route==LINKS[1]:
				if j.foot.y<=[64.5,60.5,57.,53.][shots]:
					for i in 2:await RenderingServer.frame_post_draw
					var pic=root.get_texture().get_image()
					pic.resize(640,360,Image.INTERPOLATE_LANCZOS)
					pic.convert(Image.FORMAT_RGB8)
					film.blit_rect(pic,Rect2i(0,0,640,360),Vector2i(shots%2*640,shots/2*360))
					shots+=1
		if budget<=0:
			check(false,"stuck near %s toward %s"%[j.foot,target])
			return false
		# Each anchor is a new input segment. Brake before reversing direction.
		w.velocity=Vector2.ZERO
	check(good,"walked to "+str(points.back()))
	return good

func verify_crossings():
	var original=j.default_path
	var file=out.path_join("hollow_levels.cfg")
	for chart in ["hollow","hollow_lower"]:
		var texture=w.hud._load_chart(chart)
		check(texture!=null and texture.resource_path=="res://界面/地图图册/"+chart+".svg","chart available "+chart)
	for i in CROSSINGS.size():
		var p=CROSSINGS[i]
		var lo=w.terrain.lower(p)
		var hi=w.terrain.upper(p)
		check(lo>-15 and hi-lo>8.,"clearance at span "+str(i+1))
		print("Crossing ",i+1," at ",p," ground=",lo," deck=",hi," gap=",hi-lo)
		for y in [lo,hi]:
			j.hollow_y=y
			place(p)
			check(absf(w.player.position.y-y-.024)<.003,"level selection")
			var label="桥上" if y==hi else "桥下"
			check(w.terrain.crossing_label(p)==label,"indicator "+label)
			j.default_path=file
			j.no_disk=false
			check(j.save_now(),"write isolated save")
			j.foot=Vector2.ZERO
			j.hollow_y=lo if y==hi else hi
			j.read_save()
			j.no_disk=true
			j.default_path=original
			check(j.foot.distance_to(p)<.001 and absf(w.terrain.sample(j.foot)-y)<.003,"resume "+label)
			check(w.terrain.crossing_label(j.foot)==label and is_equal_approx(w.hud._valley_mix("hollow"),1. if y==lo else 0.),"map level after loading span %d %s"%[i+1,label])
			if y==hi:
				var s=w.terrain.spans[i]
				for side in [-1.,1.]:
					j.hollow_y=hi
					var stop=w.terrain.walk(p,s[1].orthogonal()*side*6.)
					# A diagonal impact can slide a little along the slope. Check
					# the deck at the final position, not the height at the start.
					var width=absf((stop-s[0]).cross(s[1]))
					check(absf(w.terrain.upper(stop)-j.hollow_y)<.003 and absf(j.hollow_y-hi)<.26 and absf(width-s[5])<.09,"no dropping through edge")
	var old=ConfigFile.new()
	check(old.load(file)==OK,"open isolated save")
	old.erase_section_key("crossing","hollow_layout")
	old.erase_section_key("crossing","hollow_y")
	check(old.save(file)==OK,"prepare previous blockout save")
	j.default_path=file
	j.read_save()
	j.default_path=original
	check(j.foot==Vector2(60,99.5) and is_equal_approx(j.hollow_y,6.45),"old layout returns to entrance")
	place(j.foot)

func verify_camera_and_art():
	check(w.plan.get("fixed_framing",false) and w.plan.camera==[25.8,24.5,2.8],"same camera as the pass")
	check(is_equal_approx(w.zoom,.844),"manual zoom survives entering the cave")
	for scale in [.77,1.,1.29]:
		w.zoom=scale
		for pitch in [0,10,20]:
			j.pitch_step=pitch
			for row in [[60.,99.5,6.45],[44.,56.,11.],[44.,56.,-2.1],[63.,22.,-7.15]]:
				j.hollow_y=row[2]
				place(Vector2(row[0],row[1]))
				var expected=rad_to_deg(2.*atan(tan(deg_to_rad(14.))*scale))
				check(absf(w.cam.fov-expected)<.001 and absf(w.camera_distance-25.8)<.001 and absf(w.aim.distance_to(w.cam.position)-25.8)<.001 and absf(-rad_to_deg(w.cam.rotation.x)-(12.+.625*pitch))<.002,"manual framing %s / %s at %s"%[scale,pitch,row])
	w.zoom=1.
	j.pitch_step=20
	j.hollow_y=6.45
	place(Vector2(60,99.5))
	for row in [[63.,15.,-7.16],[60.5,13.75,-6.78],[108.75,22.5,3.50]]:
		var p=Vector2(row[0],row[1])
		check(not w.terrain.free_at(p,row[2]),"relic footprint "+str(row))
	var foot=w.terrain.closest_safe(Vector2(63,15.4))
	check(foot.distance_to(Vector2(63,15.4))<1.3 and w.terrain.free_at(foot,w.terrain.sample(foot)),"unstick old save by altar on same floor")
	if rendered:
		var group=w.scenery.get_node_or_null("BellSanctuary")
		check(group!=null and group.get_child_count()>=20,"Blender prop library")
		for id in ["Reliquary","Lintel","Fetters","Monolith","Shard0","Caps0","Lantern"]:
			check(group.has_node(id) and group.get_node(id).multimesh.instance_count>0,"rendered prop "+id)
		for key in ["phyllite","dripstone","silt","flagstone","ashlar","lichen","bronze","timber","brocade"]:
			var tex=w.scenery.textures.get(key)
			check(tex!=null and tex.get_width()>=128 and tex.get_width()<=160 and tex.get_width()==tex.get_height(),"cave painting "+key)
		check(w.scenery.has_node("DrownedBelfryWalls") and w.scenery.get_node("Vaults").visible,"solid bridge and distant rim")
		check(w.weather.lane_cam==null and w.weather.lane_view==null and not w.weather.terrain_lane and w.weather.lane_blend==0.,"no cave cutaway camera")
		var terrain_shader=RenderingServer.shader_get_code(w.scenery.land.material.get_shader_rid())
		check(not terrain_shader.contains("hollow_cut") and not terrain_shader.contains("player_world") and terrain_shader.contains("stone_surface("),"unmodified terrain projection")
		for mesh in [w.scenery.get_node("Formations"),w.scenery.get_node("Vaults"),group.get_node("Lantern")]:
			var material=mesh.material_override.shader.code
			check(not material.contains("discard") and not material.contains("player_world"),"solid geometry "+str(mesh.name))

func cave():
	var ground=w.scenery.land
	check(ground is Terrain3D and ground.data.get_region_count()==4 and is_equal_approx(ground.vertex_spacing,.25),"four quarter-metre regions")
	check(w.plan.foes.is_empty() and w.points.size()==1,"art pass preserves encounters and exit")
	check(j.foot.distance_to(Vector2(60,99.5))<.005 and w.near.is_empty(),"south landing")
	check(absf(w.player.position.y-6.475)<.04,"spawn height")
	check(w.terrain.sample(Vector2(69,62))==w.terrain.VOID,"chasm closed")
	check(w.terrain.sample(Vector2(27.5,54))==w.terrain.VOID,"pillar closed")
	check(w.terrain.sample(Vector2(97.25,61.5))==w.terrain.VOID,"shelf closed")
	check(w.terrain.closest_safe(Vector2(69,62))==Vector2(60,99.5),"bad save recovery")
	var stopped=w.terrain.walk(Vector2(61,79),Vector2(0,-13))
	check(stopped.y>73 and stopped.y<76 and w.terrain.sample(stopped)>2.,"cannot walk over shaft")
	for row in w.plan.marks:
		var p=Vector2(row[2],row[3])
		check(absf(w.terrain.sample(p)-row[4])<.05,"map landmark "+row[0])
	verify_camera_and_art()
	for i in 21:
		j.pitch_step=i
		w._camera(0.,true)
		check(absf(-rad_to_deg(w.cam.rotation.x)-(12.+.625*i))<.002,"pitch "+str(i))
	check(w._views.is_empty(),"no automatic viewpoints")
	verify_crossings()
	await still("hollow_arrival")
	w.hud.visible=false
	for pitch in [0,10,20]:
		j.pitch_step=pitch
		w._camera(0.,true)
		for route in [SOUTH,WEST,NORTH]:
			if not await traverse(route):return
		check(absf(w.player.position.y+7.126)<.03,"deep chamber height")
		for route in [NORTH,EAST]:
			if not await traverse(route,true):return
		for route in [EAST,NORTH]:
			if not await traverse(route):return
		for route in [NORTH,WEST,SOUTH]:
			if not await traverse(route,true):return
		for link in LINKS:
			place(Vector2(link[0][0],link[0][1]))
			if not await traverse(link):return
			if not await traverse(link,true):return
		check(seen_levels.size()==6,"all three crossings on foot above and below "+str(seen_levels))
		seen_levels.clear()
		place(Vector2(60,99.5))
		print("Round trip ",w.walk_pitch()," degrees, both directions, steps=",steps)
	for spur in SPURS:
		place(Vector2(spur[0][0],spur[0][1]))
		if not await traverse(spur):return
		if not await traverse(spur,true):return
	if rendered:
		check(arch_frames>0 and shots==4,"normal depth rendering beneath bridges")
		check(film.save_png(out.path_join("qa_hollow_4frames.png"))==OK,"filmstrip")
	print("Camera drift=",max_drift," FOV error=",max_fov_error)
	check(max_drift<.001 and max_fov_error<.001,"constant walk framing")
	print("Traversed range ",bottom," to ",peak)
	check(peak-bottom>24.5,"high and low spurs reached")
	check(longest_step<.19,"maximum vertical step")
	place(Vector2(60,99.5))
	for i in 60:
		if w.transitioning:break
		w.move_actor(Vector2.DOWN,false,1./40.)
	if not check(w.transitioning and w._change_pending=="route_passage","return through south gate"):return
	w.zoom=1.208
	if not await reload_scene("passage"):return
	check(is_equal_approx(w.zoom,1.208),"manual zoom survives leaving cave")
	check(j.foot.distance_to(Vector2(62.4,33.6))<.02 and w.player.position.y<1.,"return below bridge")
	check(not w.transitioning,"no immediate bounce")

func go():
	j=root.get_node("Journey")
	if not j.no_disk or not j.allow_qa:quit(45);return
	out=OS.get_environment("OUT_DIR")
	if out.is_empty():quit(45);return
	DirAccess.make_dir_recursive_absolute(out)
	rendered=DisplayServer.get_name()!="headless"
	if rendered:
		film=Image.create(1280,720,false,Image.FORMAT_RGB8)
	j.fresh=false
	j.change_area("passage",true)
	w=load("res://voyage.tscn").instantiate()
	root.add_child(w)
	current_scene=w
	w.set_process(false)
	for i in 4:await process_frame
	j.passage_y=5.4
	place(Vector2(62.4,33))
	check(w.player.position.y>5. and w.near.get("id")!="passage_to_hollow","no entry from deck")
	j.passage_y=.55
	place(Vector2(62.4,33.6))
	check(w.player.position.y<1. and w.near.get("id")=="passage_to_hollow","entry under bridge")
	await still("bridge_prompt")
	w.zoom=.844
	w._camera(0.,true)
	key(KEY_E)
	check(w.state=="talk" and w.dialogue.title=="幽邃地窟","portal name")
	for i in 5:
		if w.state!="talk":break
		key(KEY_E)
	if check(w.transitioning and w._change_pending=="route_hollow","entrance event"):
		if await reload_scene("hollow"):await cave()
	print("HOLLOW ", "PASSED" if faults==0 else "FAILED"," checks=",checks," faults=",faults," steps=",steps," max_rise=",longest_step," underpass_steps=",arch_frames)
	if is_instance_valid(w):
		w.music.stop_all()
		w.queue_free()
	for i in 20:await process_frame
	quit(0 if faults==0 else 1)
