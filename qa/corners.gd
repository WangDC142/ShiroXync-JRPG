extends SceneTree
const Terrain=preload("res://world/scripts/footpaths.gd")
var errors=0
func _initialize():call_deferred("run")
func check(ok,detail):
	if not ok:
		errors+=1
		print("FAULT ",detail)

func run():
	var j=root.get_node("Journey")
	if not j.no_disk:quit(2);return
	# A square boardwalk lip with a sheer drop on the far side.
	var t=Terrain.new({"key":"test","spawn":[0,0],"bounds":[-3,-3,3,3],"blocks":[],
		"floors":[[-3,-3,0,3,0,0,"x","wood",{}],[0,0,3,3,0,0,"x","wood",{}],
		[0,-3,3,0,-1,-1,"x","ground",{}]]})
	for fps in [30,60,120]:
		for speed in [3.669,6.145]:
			var step=Vector2.RIGHT*speed/fps
			var p=Vector2(0,-.36)
			check(t.walk(p,step)==p,"unassisted")
			for i in int(fps*.4):
				var q=t.walk(p,step,true)
				check(q.distance_to(p)<=step.length()+.00001 and t.safe(q,0.),"speed or height")
				p=q
			check(p.x>.8 and p.y<.08,"lip "+str(p))
			for y in [-.44,-1.5]:
				var wall=Vector2(0,y)
				check(t.walk(wall,step,true)==wall,"long wall")
	j.fresh=false;j.quiet=true
	for zone in ["fen","estuary"]:
		j.area=zone
		var plan=j.surveys[zone]
		j.foot=Vector2(plan.spawn[0],plan.spawn[1])
		var w=load("res://voyage.tscn").instantiate()
		root.add_child(w);current_scene=w;w.set_process(false)
		for line in plan.ropes:
			var a=Vector2(line[0],line[1])
			var b=Vector2(line[2],line[3])
			var normal=(b-a).normalized().orthogonal()
			for fraction in [.1,.25,.5,.75,.9]:
				var center=a.lerp(b,fraction)
				for signum in [-1.,1.]:
					var edge=center+normal*signum*.45
					check(not w.terrain.free_at(edge,.027,false),[zone,"rope",edge])
					var start=center+normal*signum*.7
					if not w.terrain.free_at(start,w.terrain.sample(start)):continue
					var stop=w.terrain.walk(start,-normal*signum*1.4,true)
					check(stop.distance_to(Geometry2D.get_closest_point_to_segment(stop,a,b))>.44 and (stop-center).dot(normal)*signum>0.,[zone,"crossed",stop])
		var cases=[Vector2(-29.9887,5.769547),Vector2(-25.578,10.33909)] if zone=="fen" else [Vector2(-23.04978,1.665901),Vector2(-21.889,4.569547)]
		for i in 2:
			var d=Vector2.RIGHT if i==0 else Vector2.LEFT
			for fps in [30,60,120]:
				for fast in [false,true]:
					j.foot=w.terrain.closest_safe(cases[i])
					var start=j.foot
					check(start.distance_to(cases[i])<.65,"local recovery")
					w.velocity=d*(6.145 if fast else 3.669)
					for tick in int(fps*.4):w.move_actor(d,fast,1./fps)
					check((j.foot-start).dot(d)>.45,[zone,d,fps,fast,j.foot])
		w.music.stop_all();current_scene=null;w.queue_free()
		await create_timer(.25).timeout
	print("CORNERS errors=",errors)
	quit(0 if errors==0 else 1)
