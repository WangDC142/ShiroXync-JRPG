extends SceneTree
const Atlas=preload("res://scripts/field/atlas.gd")
func _init():
	var issues={}
	var count=0
	var distance=0.
	var data=Atlas.new()
	for area in Atlas.NAMES.size():
		data.setup(area)
		var points={"home":Atlas.HOMES[area]}
		for id in data.next_id:points[id]=data.next_id[id].pos
		for source in points:
			var start=Vector2(data.nearest(points[source]))*data.GRID
			for goal in points:
				if goal==source:continue
				var path=data.path_between(start,points[goal],true)
				var prev=start
				count+=1
				for q in path:
					if not data.walkable(q) or not data.straight(prev,q):
						var key=str([area,prev.round(),q.round()])
						issues[key]=[area,source,goal,prev,q]
					distance+=q.distance_to(prev)
					prev=q
				if prev.distance_to(points[goal])>42.:
					issues[str([area,source,goal])]=[area,source,goal,"unreachable: ",prev,points[goal]]
	for key in issues:print("PROBLEM ",issues[key])
	print("WALK PAIRS  routes=",count," path_length=",roundi(distance)," issues=",issues.size())
	quit(int(not issues.is_empty()))
