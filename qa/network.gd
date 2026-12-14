extends SceneTree
## Validate the baked field on its two halves. Requiring only one viable
## route per marker would miss a broken bridge or one side of a staircase.
const Paths=preload("res://game/streets.gd")
const START=Vector2(-23.30,8.48)
const LINKS=[
	["west steps",Vector2(-12.35,-6.48),Vector2(-12.35,.18)],
	["east steps",Vector2(15.12,-6.48),Vector2(15.12,.18)],
	["tower steps",Vector2(16.65,-21.39),Vector2(16.65,-14.79)],
	["stone bridge",Vector2(-7.18,8.56),Vector2(7.18,8.56)],
	["cable bridge",Vector2(-7.18,-9.26),Vector2(7.18,-9.26)]]
var nav=Paths.new()
var failed=0
var samples=0
func ground(p):
	return Vector3(p.x,nav.elevation(p),p.y)
func verify_link(label,a,b):
	var at=ground(a)
	var n=ceili(a.distance_to(b)/.055)
	for j in range(n+1):
		var centre=a.lerp(b,float(j)/n)
		var cell=nav.index(centre)
		var id=cell.x+cell.y*nav.W
		samples+=1
		if not nav.can_step(at,centre) or not nav.graph.has_point(id):
			printerr("BLOCKED ",label," at ",centre);failed+=1;return
		var corner=nav.graph.get_point_position(id)
		if at.distance_to(corner)>.24:
			printerr("BAD HEIGHT ",label," at ",centre);failed+=1;return
		at=ground(centre)
	var from=nav.nearest(ground(a));var to=nav.nearest(ground(b))
	var points=nav.graph.get_point_path(from,to)
	var distance=.0
	for j in range(1,points.size()):distance+=points[j-1].distance_to(points[j])
	if points.size()<2 or distance>a.distance_to(b)*1.35:
		printerr("DETOUR ",label," ",distance);failed+=1
func _initialize():
	var model=load("res://sets/snowtrail.scn").instantiate()
	nav.bind(model.get_meta("ground"),model.get_meta("walls"))
	nav.survey=model.get_meta("survey");nav.scan()
	var seen=PackedByteArray()
	seen.resize(nav.W*nav.H)
	var todo=[nav.nearest(ground(START))]
	seen[todo[0]]=1
	var visited=0
	while not todo.is_empty():
		var v=todo.pop_back();visited+=1
		for next in nav.graph.get_point_connections(v):
			if not seen[next]:
				todo.push_back(next);seen[next]=1
	print("REACHABLE ",visited," / ",nav.graph.get_point_count())
	if visited!=nav.graph.get_point_count():
		failed+=1
		for id in nav.graph.get_point_ids():
			if seen[id]:continue
			var region=AABB(nav.graph.get_point_position(id),Vector3.ZERO)
			todo.append(id);seen[id]=1
			var n=0
			while not todo.is_empty():
				var node=todo.pop_back();n+=1
				region=region.expand(nav.graph.get_point_position(node))
				for next in nav.graph.get_point_connections(node):
					if not seen[next]:todo.append(next);seen[next]=1
			printerr("ISLAND size=",n," ",region)
	for row in LINKS:
		var normal=(row[2]-row[1]).normalized().orthogonal()
		var issues=failed
		for k in [-.61,.0,.61]:
			for first in [1,2]:
				var offset=normal*k
				verify_link(row[0],row[first]+offset,row[3-first]+offset)
		if failed==issues:print("PASS ",row[0]," both directions and three lanes")
	for z in [-16.,-5.2,0.,4.11,12.07]:
		if nav.elevation(Vector2(.0,z))> -10.:
			printerr("Unexpected path over water ",z);failed+=1
	model.free()
	print("NETWORK DONE samples=",samples," errors=",failed)
	quit(1 if failed else 0)
