extends SceneTree
const Plan=preload("res://game/temple.gd")
const Paths=preload("res://game/streets.gd")
const App=preload("res://game/session.gd")
func _initialize():
	var failures=0
	var count=0
	for k in 4:
		var root=load("res://sets/"+Plan.FILES[k]+".scn").instantiate()
		var nav=Paths.new();nav.bind(root.get_meta("ground"),root.get_meta("walls"))
		var t=Time.get_ticks_msec()
		nav.scan()
		print("DISTRICT ",k," cells=",nav.graph.get_point_count()," generated ms=",Time.get_ticks_msec()-t)
		if root.has_meta("survey"):
			var cached=Paths.new();cached.bind(root.get_meta("ground"),root.get_meta("walls"))
			cached.survey=root.get_meta("survey")
			var t1=Time.get_ticks_msec()
			cached.scan()
			var valid=cached.can_unpack() and cached.present==nav.present and cached.top==nav.top and nav.graph.get_point_count()==cached.graph.get_point_count()
			if not valid:failures+=1
			print("CACHED ",k," exact=",valid," load_ms=",Time.get_ticks_msec()-t1)
			nav=cached
		var p=App.START[k]
		for event in root.get_meta("prompts"):
			var dest=event[1]
			var route=nav.path(p,dest,event[4])
			var code="OK"
			if route.is_empty() and p.distance_to(dest)>event[4]:code="NO PATH"
			var last=p;var length=0.
			for v in route:
				if not nav.straight(last,v):code="CORNER at "+str(last)+" to "+str(v)
				length+=last.distance_to(v);last=v
			if last.distance_to(dest)>event[4]:code="TOO FAR"
			if code!="OK":failures+=1
			print(code," ",event[0]," length=",snappedf(length,.1),"m  ",last," -> ",dest)
			count+=1
		root.free()
	print("ROUTES DONE ",count," errors=",failures)
	quit(0 if failures==0 else 1)
