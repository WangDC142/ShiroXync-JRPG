extends RefCounted
var app
var berths={"roadboat":true}
var bank=PackedVector2Array()
const MOOR=Vector2(37.75,42.3)
const PIER=Vector2(35.55,42.3)
const LEVEL=-1.43
func _init(world):
	app=world
	for v in JSON.parse_string(FileAccess.get_file_as_string("res://地图/望雁古道/探索场景/古道/water.json")):
		bank.append(Vector2(v[0],v[1]))
	if Journey.sailing:
		if not can_sail(Journey.foot):Journey.foot=MOOR
		place()

func nearest(p):
	return app.by_id("roadboat") if p.distance_to(MOOR)<1.95 else {}

func use(_id):
	if Journey.sailing and nearest(Journey.foot).is_empty():return
	app.velocity=Vector2.ZERO
	Journey.sailing=not Journey.sailing
	Journey.heading=0.
	if Journey.sailing:
		Journey.foot=MOOR
		place()
		app.toast("沿河划行，返回渡口可上岸")
	else:
		Journey.passage_y=-.65
		Journey.foot=PIER
		app.player.position=app.terrain.location(PIER)
		app.scenery.boat.position=Vector3(MOOR.x,LEVEL,MOOR.y)
		app.scenery.boat.rotation.y=0.
		app.toast("已靠岸")
	app.near=app._nearest()
	app.input_lock=.28
	Journey.save_now()

func can_sail(at):
	var p=(at-Vector2(38.4,38.4))/1.2
	if p.y>11.7 or p.y< -9.4:return false
	for i in 10:
		var q=p+Vector2.RIGHT.rotated(i*TAU/10.)*.73
		if not Geometry2D.is_point_in_polygon(q,bank):return false
		if app.scenery.land.data.get_height(Vector3(38.4+1.2*q.x,0.,38.4+1.2*q.y))> -1.46:return false
		for rock in [Vector3(3.7,1.3,1.12),Vector3(3.05,2.5,.76),Vector3(4.05,.05,.7),Vector3(-.85,8,.59)]:
			if Vector2(q.x-rock.x,(q.y-rock.y)/1.26).length()<rock.z:return false
	return true

func place():
	app.scenery.boat.position=Vector3(Journey.foot.x,LEVEL,Journey.foot.y)
	app.scenery.boat.rotation.y=Journey.heading
	app.player.position=app.scenery.boat.position+Vector3.UP*.41

func step(axis,running,dt):
	if axis.length_squared()>.01:
		var p=Journey.foot+axis*dt*(5.1 if running else 3.9)
		if can_sail(p):Journey.foot=p
		Journey.heading=lerp_angle(Journey.heading,atan2(-axis.x,-axis.y),minf(dt*9.,1.))
	place()
	app.player.pose(axis,0.,dt)
	app.near=nearest(Journey.foot)
	app._walk_time+=dt
	if app._walk_time>9.5:
		app._walk_time=0.
		Journey.save_now()

func rock_at_berth():
	if not Journey.sailing:app.scenery.boat.position.y=LEVEL+.025*sin(app.clock*1.7)

