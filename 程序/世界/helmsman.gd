extends RefCounted
## Navigation of the drowned lower town. Hull sweeps are separate from foot surfaces.
## -Z is the bow. Each mooring has one safe point on the jetty and one in the water.
var app
var hull
var berths={}
var rectangles=[]
var edges=[]
var last_stop=""
var wake=Vector2.ZERO
var idle=0.
var afloat=false
var bob=0.
var previous=Vector2.ZERO
var locked=false
var moored_position=Vector2.ZERO
const REACH=3.25
const RADIUS=.696

func _init(world):
	app=world
	edges=app.plan.sea
	for q in app.plan.quays:berths[q.key]=q
	for rect in app.plan.boatblocks:rectangles.append(Rect2(rect[0],rect[1],rect[2]-rect[0],rect[3]-rect[1]))
	for group in app.scenery.get_children():
		for m in group.get_children():
			if m.get_meta("action","")=="pilot":hull=m
	last_stop=Journey.last_pier if berths.has(Journey.last_pier) else "port_west"
	place_skiff(last_stop)
	if Journey.sailing:
		if not Journey.foot.is_finite() or not is_finite(Journey.heading) or not clear_at(Journey.foot,Journey.heading):
			Journey.foot=moored_position
			Journey.heading=PI
		apply_pose(.0)

func pair(values):return Vector2(values[0],values[1])

func place_skiff(which):
	last_stop=which
	var pier=berths[which]
	moored_position=pair(pier.wet)
	hull.position=Vector3(moored_position.x,.013,moored_position.y)
	hull.rotation.y=PI
	hull.visible=true
	RenderingServer.global_shader_parameter_set("vessel",Vector4.ZERO)

func cell_ok(p:Vector2):
	if p.x<edges[0]+RADIUS or p.x>edges[2]-RADIUS or p.y<edges[1]+RADIUS or p.y>edges[3]-RADIUS:return false
	for box in rectangles:
		var delta=p-p.clamp(box.position,box.end)
		if delta.length_squared()<RADIUS*RADIUS:return false
	return true

func clear_at(p:Vector2,angle:float):
	var f=Vector2(-sin(angle),-cos(angle))*1.017
	return cell_ok(p) and cell_ok(p+f) and cell_ok(p-f)

func nearest(p:Vector2):
	var best={}
	var d=INF
	for q in berths.values():
		var wet=pair(q.wet)
		var delta=p-wet
		if delta.y< -1.508 or absf(delta.x)>2.62:continue
		if delta.length()<minf(REACH,d):
			d=delta.length()
			best=app.by_id(q.key).duplicate()
			best.p=Vector3(q.shore[0],.58,q.shore[1])
	return best

func use(which):
	if not berths.has(which):return
	var q=berths[which]
	if Journey.sailing:
		if nearest(Journey.foot).get("id","")!=which:return
		Journey.sailing=false
		Journey.foot=pair(q.shore)
		place_skiff(which)
		app.player.position=app.terrain.location(Journey.foot)
		app.player.face=3
		app.player.shade.visible=true
		app.toast(q.title+"    ·    已靠岸",2.3)
	else:
		if pair(q.shore).distance_to(Journey.foot)>2.41:return
		Journey.heading=PI
		Journey.foot=pair(q.wet)
		Journey.sailing=true
		app.player.face=0
		app.toast("左摇杆　驾驶      A　蓝旗码头靠岸" if app.pad else "WASD　驾驶      Shift　加速      E　蓝旗码头靠岸",5.6)
		apply_pose(.0)
	Journey.last_pier=which
	Journey.facing=app.player.face
	app.velocity=Vector2.ZERO
	app.player.pose(Vector2.ZERO,.0,.0)
	app.input_lock=.417
	app.near=app._nearest()
	app.tips=.0;app.location_t=.0
	app.music.effect("travel")
	Journey.save_now()

func apply_pose(dt):
	bob+=dt
	var motion=app.velocity.length()
	var pos=Vector3(Journey.foot.x,.023+.042*sin(app.clock*2.04),Journey.foot.y)
	hull.position=pos
	hull.rotation=Vector3(.014*sin(app.clock*1.417)+.004*motion,Journey.heading,.018*sin(app.clock*1.663))
	app.player.position=pos+Vector3.UP*.405
	app.player.shade.visible=false
	RenderingServer.global_shader_parameter_set("vessel",Vector4(Journey.foot.x,Journey.foot.y,Journey.heading,.01+motion))

func step(axis:Vector2,fast:bool,dt:float):
	var p=Journey.foot
	var input=Vector2(axis.x,axis.y*1.081).limit_length(1.)
	var speed=6.137 if fast else 4.116
	app.velocity=app.velocity.move_toward(input*speed,(9.51 if input.length()>.043 else 13.61)*dt)
	var turn=Journey.heading
	if input.length()>.064:
		var desired=atan2(-input.x,-input.y)
		turn=rotate_toward(Journey.heading,desired,dt*4.62)
		if clear_at(p,turn):Journey.heading=turn
		elif clear_at(p,desired) and absf(angle_difference(Journey.heading,desired))>PI*.92:Journey.heading=desired
	var delta=app.velocity*dt
	var count=maxi(1,ceili(delta.length()/.079))
	for k in count:
		var v=delta/float(count)
		if clear_at(p+v,Journey.heading):
			p+=v
		elif clear_at(p+Vector2(v.x,0.),Journey.heading) and absf(v.x)>.0001:
			p.x+=v.x;app.velocity.y=.0
		elif clear_at(p+Vector2(0.,v.y),Journey.heading):
			p.y+=v.y;app.velocity.x=.0
		else:
			app.velocity=Vector2.ZERO
			break
	var dis=p.distance_to(Journey.foot)
	Journey.foot=p
	apply_pose(dt)
	if input.length()>.054:
		app.player.face=(1 if input.x<0. else 2) if absf(input.x)>absf(input.y) else (3 if input.y<0. else 0)
	app.player.pose(Vector2.ZERO,0.,dt)
	Journey.facing=app.player.face
	app.near=nearest(p)
	if dis>.001:
		app.music.row(dis)
		idle=.0
		app._walk_time+=dt
		if app._walk_time>7.91:app._walk_time=.0;Journey.save_now()
	elif idle<.98:
		idle+=dt
		if idle>=.98:Journey.save_now()

func rock_at_berth():
	if not Journey.sailing and hull:
		hull.position.y=.013+.032*sin(app.clock*1.75)
		hull.rotation.z=.022*sin(app.clock*1.39)
