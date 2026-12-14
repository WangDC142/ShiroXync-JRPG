extends SceneTree
const Atlas=preload("res://scripts/field/atlas.gd")
func _init():
	var nav=Atlas.new()
	var problems=0
	var points=0
	for i in Atlas.NAMES.size():
		var t=Time.get_ticks_msec()
		nav.setup(i)
		var start=Atlas.HOMES[i]
		var total=0.
		print("ZONE ",i,"  build=",Time.get_ticks_msec()-t," ms  entry=",nav.walkable(start))
		if not nav.walkable(start):problems+=1
		for key in nav.next_id:
			var o=nav.next_id[key]
			var path=nav.path_between(start,o.pos)
			var end=path[-1] if path.size() else start
			var extent=o.get("radius",60.)
			if end.distance_to(o.pos)>extent or path.size()==0:
				print("FAIL ",i," ",key," final ",end," expected ",o.pos,"  route ",path.size()," distance ",end.distance_to(o.pos))
				problems+=1
			if not nav.walkable(o.pos):print("  OFFSET ",key," ",o.pos,"  snap ",end," dist ",end.distance_to(o.pos))
			for k in range(1,path.size()):
				if not nav.walkable((path[k-1]+path[k])*.5):print("  thin edge ",key," ",path[k])
			total+=path.size()*10
			points+=1
		for key in Atlas.PORTS:
			var port=Atlas.PORTS[key]
			if port[0]==i and not nav.walkable(port[1]):
				print("ERROR gate ",key," ",port[1])
				problems+=1
		print("  mean path length ",roundi(total/nav.next_id.size()))
	print("NAVIGATION ",points," points, issues=",problems)
	quit(problems)